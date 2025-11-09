<%@ Page Language="VB" AutoEventWireup="false" CodeFile="ClaimRoutingRules.aspx.vb"
    Inherits="Admin_ClaimRoutingRules" %>

<%@ Register Src="~/Tools/ucFindOrgainzationUsers.ascx" TagName="ucFindOrgainzationUsers"
    TagPrefix="UC" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmClaimRoutingRules" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmClaimRoutingRules" runat="server">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js" />
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js" />
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js" />
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpClaimRoutingRules" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="rampClaimRoutingRules" runat="server">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblClaimRoutingRules">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblClaimRoutingRules" LoadingPanelID="ralpClaimRoutingRules" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="btnComments">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblClaimRoutingRules" LoadingPanelID="ralpClaimRoutingRules" />
                        <telerik:AjaxUpdatedControl ControlID="tb1UserComm" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="btnOrganizationUser">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblClaimRoutingRules" LoadingPanelID="ralpClaimRoutingRules" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbClaimRoutingRules" runat="server">
            <script type="text/javascript" language="javascript">

                var alertFlag = "YES";
                $(document).ready(function () { $("input").attr("autocomplete", "off"); });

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

                function rbFind_OnClientClicked(sender) {
                    if ($find("<%= rgIncluClaim.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgIncluClaim.ClientID %>").get_masterTableView())) {
                        var result = confirm("There are Unsaved Changes. Are you sure want to continue?");
                        if (result == false)
                            return false;
                    }
                    else {
                        ucFindOrgainzationUsers();
                        return false;
                    }
                }

                function ReturnSelectedUser(orgusrID) {
                    var Ajax = "";
                    document.getElementById("<%=hfOrgUsrID.ClientID %>").value = orgusrID;
                    $find("<%= ralpClaimRoutingRules.ClientID %>").show(Ajax);
                    document.getElementById("<%= btnOrganizationUser.ClientID %>").click();
                    $find("<%= ralpClaimRoutingRules.ClientID %>").hide(Ajax);
                }

                function rgIncluClaim_GridCreated(sender, args) {
                    var otherCtrlHt = 510;
                    var decideHt = browserWinHeight - otherCtrlHt;

                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;

                    if (decideHt > dataHeight) {
                        scrollArea.style.height = dataHeight + 17 + "px";
                    }
                    else {
                        scrollArea.style.height = decideHt + "px";
                    }
                    //                    if ($find("rgIncluClaim").get_masterTableView().get_selectedItems().length > 0) {
                    //                        scrollArea.scrollTop = $find("rgIncluClaim").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                    //                    }
                }

                function rgIncluClaim_OnCommand(sender, args) {
                    if (args.get_commandName() == "Sort") {
                        if ($find("<%= rgIncluClaim.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgIncluClaim.ClientID %>").get_masterTableView())) {
                            var result = confirm("There are Unsaved Changes. Are you sure want to continue?");
                            if (result == false)
                                return false;
                        }
                    }
                }

                function ShowHideFilter_OnClientClick(sender) {
                    var grid = $find("<%=rgIncluClaim.ClientID%>");
                    if (grid.get_batchEditingManager().hasChanges(grid.get_masterTableView())) {
                        var result = confirm("There are Unsaved Changes. Are you sure want to continue?");
                        if (result == false)
                            return false;
                    }
                }

                //                function rgIncluClaim_OnCommand(sender, args) {
                //                    if (args.get_commandName() == "PerformInsert") {
                //                        if (!Page_ClientValidate("vgIncluClaim")) {
                //                            args.set_cancel(true);
                //                        }
                //                        else {
                //                            var rcbClaimCde = $telerik.findControl(sender.get_masterTableView().get_insertItem(), "rcbClaimCde").get_text();
                //                            var rcbOrgiClaimCde = $telerik.findControl(sender.get_masterTableView().get_insertItem(), "rcbOrgiClaimCde").get_text();
                //                            if (rcbClaimCde == "AUDIT") {
                //                                if (rcbOrgiClaimCde == "Select") {
                //                                    alert("For AUDIT Inbox - Please specify the Originating Status");
                //                                    args.set_cancel(true);
                //                                }
                //                                else if ((rcbOrgiClaimCde != "PRELOG") && (rcbOrgiClaimCde != "ADJUDICATE") && (rcbOrgiClaimCde != "REPRICE")) {
                //                                    alert("For AUDIT Inbox - Please select the corresponding Originating Status");
                //                                    args.set_cancel(true);
                //                                }
                //                            }
                //                            else if (rcbOrgiClaimCde != "") {
                //                                alert("Originating Status is applicable ONLY for AUDIT Inbox");
                //                                args.set_cancel(true);
                //                            }
                //                        }
                //                    }
                //                    else if (args.get_commandName() == "Update") {
                //                        if (!Page_ClientValidate("vgIncluClaim")) {
                //                            args.set_cancel(true);
                //                        }
                //                        else {
                //                            var rcbClaimCde = $find(sender.get_masterTableView().get_editItems()[0].get_element().cells[0].firstChild.id.replace("UpdateButton", "rcbClaimCde")).get_text();
                //                            var rcbOrgiClaimCde = $find(sender.get_masterTableView().get_editItems()[0].get_element().cells[0].firstChild.id.replace("UpdateButton", "rcbOrgiClaimCde")).get_text();

                //                            if (rcbClaimCde == "AUDIT") {
                //                                if (rcbOrgiClaimCde == "Select") {
                //                                    alert("For AUDIT Inbox - Please specify the Originating Status");
                //                                    args.set_cancel(true);
                //                                }
                //                                else if ((rcbOrgiClaimCde != "PRELOG") && (rcbOrgiClaimCde != "ADJUDICATE") && (rcbOrgiClaimCde != "REPRICE")) {
                //                                    alert("For AUDIT Inbox - Please select the corresponding Originating Status");
                //                                    args.set_cancel(true);
                //                                }
                //                            }
                //                            else if (rcbOrgiClaimCde != "") {
                //                                alert("Originating Status is applicable ONLY for AUDIT Inbox");
                //                                args.set_cancel(true);
                //                            }
                //                        }
                //                    }

                //                    else if ((args.get_commandName() == "CancelInsert") || (args.get_commandName() == "CancelUpdate")) {
                //                        Page_BlockSubmit = false;
                //                    }

                //                    else if (args.get_commandName() == "Edit") {
                //                        if (($find("<%= rgExcluRules.ClientID %>").get_masterTableView().get_insertItem() != null) || ($find("<%= rgExcluRules.ClientID %>").get_editItems().length > 0)) {
                //                            alert("Please save or cancel the changes");
                //                            args.set_cancel(true);
                //                        }
                //                        document.getElementById("<%= hfIncUsgGrpID.ClientID %>").value = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("GRP_ID");
                //                        document.getElementById("<%= hfOrgClmStaID.ClientID %>").value = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("ORIGINATING_CLM_STA_ID");
                //                    }
                //                }

                function rcbIncluGroup_OnClientItemsRequesting(sender, args) {
                    sender.trackChanges();
                    args.get_context()["match"] = sender.get_text();
                }

                function rcbIncluGroup_OnClientItemsRequested(sender, args) {
                    if (sender.get_items().get_count() != 0) {
                        if (sender.get_items().getItem(0).get_text() != "Error" && sender.get_items().getItem(0).get_text() != "Session Expired") {
                            sender.commitChanges();
                        }
                        else if (sender.get_items().getItem(0).get_text() == "Session Expired") {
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
                                    alert(sender.get_items().getItem(0).get_attributes().getAttribute("ErrMsg"));
                                    sender.get_items().clear();
                                    return false;
                                }
                            }
                        }
                    }
                }

                //                function rcbIncluGroup_OnClientSelectedIndexChanged(sender, args) {
                //                    if (sender.get_selectedItem() != null) {
                //                        document.getElementById(sender.get_id().replace("rcbIncluGroup", "lblGrpName")).innerHTML = sender.get_selectedItem().get_attributes().getAttribute("name");
                //                        document.getElementById("<%= hfIncUsgGrpID.clientID%>").value = sender.get_value();
                //                    }
                //                }

                function rcbIncluGroup_OnClientDropDownClosed(sender, args) {
                    var rtbGrpID = $find(sender.get_id().replace("GROUPS.GRP_NUM_rcbIncluGroup", "GRP_ID_rtbGrpID"));
                    var lblGroupName = document.getElementById(sender.get_id().replace("GROUPS.GRP_NUM_rcbIncluGroup", "GROUPS.NAME_lblGrpName"));
                    if (sender.get_highlightedItem() != null) {
                        lblGroupName.innerHTML = sender.get_highlightedItem().get_attributes().getAttribute("name");
                        rtbGrpID.set_value(sender.get_highlightedItem().get_value());
                        document.getElementById("<%= hfIncUsgGrpID.clientID%>").value = sender.get_value();
                    }
                    else {
                        lblGroupName.innerHTML = "";
                        rtbGrpID.set_value("");
                    }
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
                    }
                }

                //                function rcbIncluGroup_OnClientTextChange(sender, args) {
                //                    if (sender.get_value() == "") {
                //                        document.getElementById(sender.get_id().replace("rcbIncluGroup", "lblGrpName")).innerHTML = "";
                //                        document.getElementById("<%= hfIncUsgGrpID.clientID%>").value = "";
                //                    }
                //                }

                function rcbIncluGroup_OnClientDropDownOpened(sender, args) {
                    sender.requestItems(sender.get_text());
                }

                function rcbExcluGroup_OnClientItemsRequesting(sender, args) {
                    sender.trackChanges();
                    args.get_context()["match"] = sender.get_text();
                }

                function rcbExcluGroup_OnClientItemsRequested(sender, args) {
                    if (sender.get_items().get_count() != 0) {
                        if (sender.get_items().getItem(0).get_text() != "Error" && sender.get_items().getItem(0).get_text() != "Session Expired") {
                            sender.commitChanges();
                        }
                        else if (sender.get_items().getItem(0).get_text() == "Session Expired") {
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
                                    alert(sender.get_items().getItem(0).get_attributes().getAttribute("ErrMsg"));
                                    sender.get_items().clear();
                                    return false;
                                }
                            }
                        }
                    }
                }

                function rcbExcluGroup_OnClientSelectedIndexChanged(sender, args) {
                    if (sender.get_selectedItem() != null) {
                        document.getElementById(sender.get_id().replace("rcbExcluGroup", "lblExcluGrpName")).innerHTML = sender.get_selectedItem().get_attributes().getAttribute("name");
                        document.getElementById("<%= hfExcUsgGrpID.clientID%>").value = sender.get_value();
                    }
                }

                function rcbExcluGroup_OnClientTextChange(sender, args) {
                    if (sender.get_value() == "") {
                        document.getElementById(sender.get_id().replace("rcbExcluGroup", "lblExcluGrpName")).innerHTML = "";
                        document.getElementById("<%= hfExcUsgGrpID.clientID%>").value = "";
                    }
                }

                function rcbExcluGroup_OnClientDropDownOpened(sender, args) {
                    sender.requestItems(sender.get_text());
                }

                function rgExcluRules_GridCreated(sender, args) {
                    var otherCtrlHt = 510;
                    var decideHt = browserWinHeight - otherCtrlHt;

                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;

                    if (decideHt > dataHeight) {
                        scrollArea.style.height = dataHeight + 17 + "px";
                    }
                    else {
                        scrollArea.style.height = decideHt + "px";
                    }
                    if ($find("rgExcluRules").get_masterTableView().get_selectedItems().length > 0) {
                        scrollArea.scrollTop = $find("rgExcluRules").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                    }
                }

                function rgExcluRules_OnCommand(sender, args) {
                    if (args.get_commandName() == "Sort" || args.get_commandName() == "Edit") {
                        if ($find("<%=rgIncluClaim.ClientID%>").get_batchEditingManager().hasChanges($find("<%=rgIncluClaim.ClientID%>").get_masterTableView())) {
                            var result = confirm("There are Unsaved Changes. Are you sure want to continue?");
                            if (result == false)
                                args.set_cancel(true);
                        }
                    }
                    if (args.get_commandName() == "PerformInsert") {
                        if (!Page_ClientValidate("vgExcluClaim")) {
                            args.set_cancel(true);
                        }
                        else {
                            var rcbExcluClaimCde = $telerik.findControl(sender.get_masterTableView().get_insertItem(), "rcbExcluClaimCde").get_text();
                            var rcbExclOrgiClaimCde = $telerik.findControl(sender.get_masterTableView().get_insertItem(), "rcbExclOrgiClaimCde").get_text();
                            if (rcbExcluClaimCde == "AUDIT") {
                                if (rcbExclOrgiClaimCde == "Select") {
                                    alert("For AUDIT Inbox - Please specify the Originating Status");
                                    args.set_cancel(true);
                                }
                                else if ((rcbExclOrgiClaimCde != "PRELOG") && (rcbExclOrgiClaimCde != "ADJUDICATE") && (rcbExclOrgiClaimCde != "REPRICE")) {
                                    alert("For AUDIT Inbox - Please select the corresponding Originating Status");
                                    args.set_cancel(true);
                                }
                            }
                            else if (rcbExclOrgiClaimCde != "") {
                                alert("Originating Status is applicable ONLY for AUDIT Inbox");
                                args.set_cancel(true);
                            }
                        }
                    }
                    else if (args.get_commandName() == "Update") {
                        if (!Page_ClientValidate("vgExcluClaim")) {
                            args.set_cancel(true);
                        }
                        else {
                            var rcbExcluClaimCde = $find(sender.get_masterTableView().get_editItems()[0].get_element().cells[0].firstChild.id.replace("UpdateButton", "rcbExcluClaimCde")).get_text();
                            var rcbExclOrgiClaimCde = $find(sender.get_masterTableView().get_editItems()[0].get_element().cells[0].firstChild.id.replace("UpdateButton", "rcbExclOrgiClaimCde")).get_text();

                            if (rcbExcluClaimCde == "AUDIT") {
                                if (rcbExclOrgiClaimCde == "Select") {
                                    alert("For AUDIT Inbox - Please specify the Originating Status");
                                    args.set_cancel(true);
                                }
                                else if ((rcbExclOrgiClaimCde != "PRELOG") && (rcbExclOrgiClaimCde != "ADJUDICATE") && (rcbExclOrgiClaimCde != "REPRICE")) {
                                    alert("For AUDIT Inbox - Please select the corresponding Originating Status");
                                    args.set_cancel(true);
                                }
                            }
                            else if (rcbExclOrgiClaimCde != "") {
                                alert("Originating Status is applicable ONLY for AUDIT Inbox");
                                args.set_cancel(true);
                            }
                        }
                    }

                    else if ((args.get_commandName() == "CancelInsert") || (args.get_commandName() == "CancelUpdate")) {
                        Page_BlockSubmit = false;
                    }

                    else if (args.get_commandName() == "Edit") {
                        if (($find("<%= rgIncluClaim.ClientID %>").get_masterTableView().get_insertItem() != null) || ($find("<%= rgIncluClaim.ClientID %>").get_editItems().length > 0)) {
                            alert("Please save or cancel the changes");
                            args.set_cancel(true);
                        }
                        document.getElementById("<%= hfExcUsgGrpID.ClientID %>").value = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("GRP_ID");
                        document.getElementById("<%= hfExcluOrgClmStaID.ClientID %>").value = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("ORIGINATING_CLM_STA_ID");
                    }
                }

                function OnClientKeyPressing(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        if ((args.get_domEvent().keyCode == "9") || (args.get_domEvent().keyCode == "13")) {
                            sender.set_value(sender.get_highlightedItem().get_value());
                        }
                    }
                }

                function rcb_OnClientKeyPressing(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        if ((args.get_domEvent().keyCode == "9") || (args.get_domEvent().keyCode == "13")) {
                            sender.set_text(sender.get_highlightedItem().get_text());
                            sender.set_value(sender.get_highlightedItem().get_value());
                        }
                    }
                }

                function rbComments_OnClientClicked(sender, args) {
                    if (document.getElementById("<%= hfOrgUsrID.ClientID %>").value == "") {
                        alert("Please select User");
                        return false;
                    }
                    else {
                        var rtbHiddenComments = $telerik.findControl(document, "rtbHiddenComments").get_value();
                        $telerik.findControl(document, "rtbComments").set_value(rtbHiddenComments);
                        $telerik.findControl(document, "rtbComments").focus();
                        document.getElementById("<%= btnComments.ClientID %>").click();
                    }
                }

                function rwComments_OnClientShow(sender, args) {
                    $telerik.findControl(document, "rtbComments").focus();
                }

                function rwComments_OnClientClose(sender, args) {
                    $telerik.findControl(document, "rtbUserName").focus();
                }


                function imgAddIncluRecord_OnClientClick(sender) {
                    var lnkIncLnkFilter = $telerik.findElement($find("<%= rgIncluClaim.ClientID %>").get_element(), "lnkIncLnkFilter");
                    if (lnkIncLnkFilter.innerHTML == "Hide Filter") {
                        alert("Please hide the filter");
                        return false;
                    }
                    if (document.getElementById("<%= hfOrgUsrID.ClientID %>").value == "") {
                        alert("Please select User");
                    }
                    else if (($find("<%= rgExcluRules.ClientID %>").get_masterTableView().get_insertItem() != null) || ($find("<%= rgExcluRules.ClientID %>").get_editItems().length > 0)) {
                        alert("Please save or cancel the changes");
                    }
                    else {
                        var grid = $find("<%=rgIncluClaim.ClientID%>");
                        grid.get_masterTableView().fireCommand("InitInsert", "");
                    }
                    return false;
                }

                function imgAddExcluRecord_OnClientClick(sender) {
                    var grid = $find("<%=rgIncluClaim.ClientID%>");
                    if (document.getElementById("<%= hfOrgUsrID.ClientID %>").value == "") {
                        alert("Please select User");
                        return false;
                    }
                    else if (grid.get_batchEditingManager().hasChanges(grid.get_masterTableView())) {
                        var result = confirm("There are Unsaved Changes. Are you sure want to continue?");
                        if (result == false)
                            return false;
                    }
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

                function rcbOrgiClaimCde_OnClientItemsRequesting(sender, args) {
                    args.get_context()["clm_sta_code"] = $telerik.findControl(document, "rcbClaimCde").get_text();
                }

                function rcbOrgiClaimCde_OnClientItemsRequested(sender, args) {
                    if (sender.get_items().get_count() != 0) {
                        if (sender.get_items().getItem(0).get_text() != "Error" && sender.get_items().getItem(0).get_text() != "Session Expired") {
                            sender.commitChanges();
                        }

                        else if (sender.get_items().getItem(0).get_text() == "Session Expired") {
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
                                    alert(sender.get_items().getItem(0).get_attributes().getAttribute("ErrMsg"));
                                    sender.get_items().clear();
                                    return false;
                                }
                            }
                        }
                    }
                }

                function rcbOrgiClaimCde_OnClientDropDownOpened(sender, args) {
                    sender.requestItems();
                }

                function rcbExcluClaimCde_OnClientDropDownOpened(sender, args) {
                    sender.requestItems();
                }

                function rcbExcluClaimCde_OnClientItemsRequesting(sender, args) {
                    args.get_context()["clm_sta_code"] = $telerik.findControl(document, "rcbExcluClaimCde").get_text();
                }

                function rcbExcluClaimCde_OnClientItemsRequested(sender, args) {
                    if (sender.get_items().get_count() != 0) {
                        if (sender.get_items().getItem(0).get_text() != "Error" && sender.get_items().getItem(0).get_text() != "Session Expired") {
                            sender.commitChanges();
                        }

                        else if (sender.get_items().getItem(0).get_text() == "Session Expired") {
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
                                    alert(sender.get_items().getItem(0).get_attributes().getAttribute("ErrMsg"));
                                    sender.get_items().clear();
                                    return false;
                                }
                            }
                        }
                    }
                }

                function rcbOrgiClaimCde_OnClientDropDownClosed(sender, args) {
                    var rtbOrigStatusID = $find(sender.get_id().replace("CLAIM_STATUS1.clm_sta_code_rcbOrgiClaimCde", "ORIGINATING_CLM_STA_ID_rtbOrigStatusID"));
                    if (sender.get_highlightedItem() != null) {
                        rtbOrigStatusID.set_value(sender.get_highlightedItem().get_value());
                    }
                    else {
                        rtbOrigStatusID.set_value("");
                    }
                }

                function rcbExclOrgiClaimCde_OnClientSelectedIndexChanged(sender, args) {
                    if (sender.get_selectedItem() != null) {
                        document.getElementById("<%= hfExcluOrgClmStaID.ClientID %>").value = sender.get_value();
                    }
                }

                function rcbExclOrgiClaimCde_OnClientDropDownClosed(sender, args) {
                    if (sender.get_value() == "") {
                        document.getElementById("<%= hfExcluOrgClmStaID.ClientID %>").value = "";
                    }
                }

                function rcbClmFrmType_OnClientDropDownClosed(sender, args) {
                    var rtbFrmTypID = $find(sender.get_id().replace("CLAIM_FORM_TYPES.FRM_TYP_CODE_rcbClmFrmType", "FRM_TYP_ID_rtbFrmTypID"));
                    if (sender.get_highlightedItem() != null) {
                        rtbFrmTypID.set_value(sender.get_highlightedItem().get_value());
                        sender.clearItems();
                    }
                    else {
                        rtbFrmTypID.set_value("");                        
                        sender.clearItems();                    
                    }
                }


                function rcbClaimCde_OnClientDropDownClosed(sender, args) {
                    var rtbClmstaID = $find(sender.get_id().replace("CLAIM_STATUS.clm_sta_code_rcbClaimCde", "CLM_STA_ID_rtbClmstaID"));
                    if (sender.get_highlightedItem() != null) {
                        rtbClmstaID.set_value(sender.get_highlightedItem().get_value());
                    }                    
                }

                function rcbPlanTypeCode_OnClientDropDownClosed(sender, args) {
                    var rtbPlnTypId = $find(sender.get_id().replace("PLAN_TYPES.PLN_TYP_CODE_rcbPlanTypeCode", "PLN_TYP_ID_rtbPlnTypID"));
                    if (sender.get_highlightedItem() != null) {
                        rtbPlnTypId.set_value(sender.get_highlightedItem().get_value());
                        sender.clearItems();
                    }
                    else {
                        rtbPlnTypId.set_value("");
                        sender.clearItems();   
                    }
                }

                function rcbPlnFundTypes_OnClientDropDownClosed(sender, args) {
                    var rtbPlnFundId = $find(sender.get_id().replace("PLAN_FUNDING_TYPES.PLN_FND_TYP_CODE_rcbPlnFundTypes", "PLN_FND_ID_rtbPlnFundID"));
                    if (sender.get_highlightedItem() != null) {
                        rtbPlnFundId.set_value(sender.get_highlightedItem().get_value());
                        sender.clearItems();
                    }
                    else {
                        rtbPlnFundId.set_value("");
                        sender.clearItems();   
                    }
                }


                function ibSaveChanges_OnClientClick(sender) {
                    var grid = $find("<%=rgIncluClaim.ClientID %>");
                    if (grid.get_batchEditingManager().get_currentlyEditedRow() == null) {
                        if (!grid.get_batchEditingManager().hasChanges(grid.get_masterTableView())) {
                            alert("No changes to save.");
                            return false;
                        }
                        grid.get_batchEditingManager().saveChanges(grid.get_masterTableView());
                    }
                    return false;
                }

                function ibCancelChanges_OnClientClick(sender) {
                    var grid = $find("<%=rgIncluClaim.ClientID%>");
                    if (grid.get_batchEditingManager().hasChanges(grid.get_masterTableView())) {
                        var result = confirm("There are Unsaved Changes. Are you sure want to continue?");
                        if (result == false)
                            return false;
                    }
                    grid.get_batchEditingManager().cancelChanges(grid.get_masterTableView());
                    return false;
                }

                function rgIncluClaim_OnBatchEditOpened(sender, args) {
                    if (args.get_columnUniqueName() == "ROUTING_DOLLAR_START") {
                        rntbRouteStart = $telerik.findElement(args.get_cell(), "rntbRouteStart");
                        if ($find(rntbRouteStart.id).get_value() == "")
                            $find(rntbRouteStart.id).set_value("0");
                    }
                    if (args.get_columnUniqueName() == "ROUTING_DOLLAR_LIMIT") {
                        rntbRouteLimit = $telerik.findElement(args.get_cell(), "rntbRouteLimit");
                        if ($find(rntbRouteLimit.id).get_value() == "")
                            $find(rntbRouteLimit.id).set_value("0");
                    }
                    rgIncluClaim_GridCreated($find("<%= rgIncluClaim.ClientID %>"), '');
                }

                var batchCurrentEditRow;
                function rgIncluClaim_OnBatchEditClosed(sender, args) {
                    if (args.get_columnUniqueName() == "CLAIM_STATUS.clm_sta_code") {
                        batchCurrentEditRow = $find("<%= rgIncluClaim.ClientID%>").get_batchEditingManager().get_currentlyEditedRow();
                        var OrgClaimStatus = $telerik.findControl(args.get_row(), "rcbOrgiClaimCde").get_text();
                        if ($telerik.findControl(args.get_row(), "rcbClaimCde").get_text() == "AUDIT") {
                            if (OrgClaimStatus == "") {
                                alert("For AUDIT Inbox - Please specify the Originating Status");
                                setTimeout(function () {
                                    $find("<%= rgIncluClaim.ClientID%>").get_batchEditingManager().openRowForEdit(batchCurrentEditRow);
                                }, 100);
                                setTimeout(function () {
                                    $telerik.findControl(args.get_row(), "rcbOrgiClaimCde").get_inputDomElement().focus();
                                }, 500);
                            }
                            else if ((OrgClaimStatus != "PRELOG") && (OrgClaimStatus != "ADJUDICATE") && (OrgClaimStatus != "REPRICE")) {
                                alert("For AUDIT Inbox - Please select the corresponding Originating Status");
                                setTimeout(function () {
                                    $find("<%= rgIncluClaim.ClientID%>").get_batchEditingManager().openRowForEdit(batchCurrentEditRow);
                                }, 110);
                                setTimeout(function () {
                                    $telerik.findControl(args.get_row(), "rcbOrgiClaimCde").get_inputDomElement().focus();
                                }, 550);
                            }
                        }
                        if (($telerik.findControl(args.get_row(), "rcbClaimCde").get_text() != "AUDIT") && (OrgClaimStatus != "")) {
                            alert("Originating Status is applicable ONLY for AUDIT Inbox");
                            setTimeout(function () {
                                $find("<%= rgIncluClaim.ClientID%>").get_batchEditingManager().openRowForEdit(batchCurrentEditRow);
                            }, 140);
                            setTimeout(function () {
                                $telerik.findControl(args.get_row(), "rcbOrgiClaimCde").get_inputDomElement().focus();
                            }, 670);
                        }
                    }
                }

            </script>
        </telerik:RadScriptBlock>
        <table id="tblClaimRoutingRules" runat="server" width="100%" style="table-layout: fixed">
            <tr>
                <td>
                    <asp:HiddenField ID="hfOrgUsrID" runat="server" />
                    <asp:HiddenField ID="hfIncUsgGrpID" runat="server" />
                    <asp:HiddenField ID="hfExcUsgGrpID" runat="server" />
                    <asp:HiddenField ID="hfOrgClmStaID" runat="server" />
                    <asp:HiddenField ID="hfExcluOrgClmStaID" runat="server" />
                    <asp:Button ID="btnComments" runat="server" Style="display: none" />
                    <asp:Button ID="btnOrganizationUser" runat="server" Style="display: none" />
                </td>
            </tr>
            <tr>
                <td>
                    <table>
                        <tr>
                            <td>
                                <telerik:RadDataForm ID="rdfOrgUsers" runat="server" RenderMode="Classic" DataSourceCount="0"
                                    DataSourceID="edsOrganiztionUsers" DataKeyNames="ORG_USR_ID">
                                    <ItemTemplate>
                                    </ItemTemplate>
                                    <EditItemTemplate>
                                        <table>
                                            <tr>
                                                <td valign="top">
                                                    <asp:ImageButton ID="imgEditSearchUser" runat="server" Height="18px" Width="18px"
                                                        ImageUrl="~/Picture/FindImage.jpg" ToolTip="Enter value for Find" OnClientClick="return rbFind_OnClientClicked(this);" />&nbsp;&nbsp;&nbsp;
                                                </td>
                                                <td align="left" style="padding-left: 10px" valign="top">
                                                    <asp:Label ID="lblUserName" runat="server" Text="''Inbox'' Username"></asp:Label>
                                                </td>
                                                <td style="padding-left: 10px" valign="top">
                                                    <telerik:RadTextBox ID="rtbUserName" runat="server" Width="140px" Text='<%# Bind("USERNAME") %>'
                                                        TabIndex="1" ReadOnly="true" ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                                    </telerik:RadTextBox>
                                                </td>
                                                <td style="padding-left: 40px" valign="top">
                                                    <asp:Label ID="lblAudit" runat="server" Text="Audit %"></asp:Label>
                                                </td>
                                                <td style="padding-left: 10px" valign="top">
                                                    <telerik:RadNumericTextBox ID="rntbAuditPer" runat="server" MaxLength="3" NumberFormat-DecimalDigits="0"
                                                        TabIndex="2" Width="50px" Text='<%# Bind("AUDIT_PERCENT") %>' ClientEvents-OnKeyPress="RestrictEnterKey"
                                                        ToolTip="Percentage of completed work that is to be automatically audited" Style="text-align: right">
                                                    </telerik:RadNumericTextBox>
                                                    <asp:Label ID="lblrfvAudit" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                                    <asp:RequiredFieldValidator ID="rfvAudit" runat="server" ControlToValidate="rntbAuditPer"
                                                        Display="Dynamic" ErrorMessage="Please enter Audit %" ForeColor="Red" ValidationGroup="valOrgUsers"></asp:RequiredFieldValidator>
                                                </td>
                                                <td style="padding-left: 40px" valign="top">
                                                    <asp:Label ID="lblAuditThreshold" runat="server" Text="Audit $ Threshold"></asp:Label>
                                                </td>
                                                <td style="padding-left: 10px; width: 180px" valign="top">
                                                    <telerik:RadNumericTextBox ID="rntbAudThre" runat="server" MaxLength="7" NumberFormat-DecimalDigits="0"
                                                        ToolTip="Any Claim over this Dollar Amount will be automatically audited" TabIndex="3"
                                                        Width="100px" Text='<%# Bind("AUDIT_DOLLAR_THRESHOLD") %>' ClientEvents-OnKeyPress="RestrictEnterKey"
                                                        Style="text-align: right">
                                                    </telerik:RadNumericTextBox>
                                                    <asp:Label ID="lblrfvAuditThreshold" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                                    <asp:RequiredFieldValidator ID="rfvAuditThreshold" runat="server" ControlToValidate="rntbAudThre"
                                                        Display="Dynamic" ErrorMessage="Please enter Audit $ Threshold" ForeColor="Red"
                                                        ValidationGroup="valOrgUsers"></asp:RequiredFieldValidator>
                                                </td>
                                            </tr>
                                            <tr>
                                                <td style="padding-left: 43px" valign="top" colspan="2">
                                                    <asp:Label ID="lblLstname" runat="server" Text="Last Name"></asp:Label>
                                                </td>
                                                <td style="padding-left: 10px" valign="top">
                                                    <telerik:RadTextBox ID="rtbLastname" runat="server" Width="140px" Text='<%# Bind("LAST_NAME") %>'
                                                        TabIndex="4" ReadOnly="true" ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                                    </telerik:RadTextBox>
                                                </td>
                                                <td style="padding-left: 40px" valign="top">
                                                    <asp:Label ID="lblFirstNme" runat="server" Text="First Name"></asp:Label>
                                                </td>
                                                <td style="padding-left: 10px" valign="top">
                                                    <telerik:RadTextBox ID="rtbFirstName" runat="server" Width="140px" Text='<%# Bind("FIRST_NAME") %>'
                                                        TabIndex="5" ReadOnly="true" ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                                    </telerik:RadTextBox>
                                                </td>
                                                <td style="padding-left: 40px" valign="top">
                                                    <telerik:RadButton ID="rbComments" runat="server" Text="Comments" OnClientClicked="rbComments_OnClientClicked"
                                                        Width="78px" TabIndex="6" AutoPostBack="false" ToolTip="Enter value for Comments">
                                                    </telerik:RadButton>
                                                </td>
                                                <td style="display: none">
                                                    <telerik:RadTextBox ID="rtbHiddenComments" runat="server" Width="140px" Text='<%# Eval("COMMENTS") %>'
                                                        TabIndex="5" ReadOnly="true">
                                                    </telerik:RadTextBox>
                                                </td>
                                            </tr>
                                            <tr>
                                                <td align="center" colspan="8">
                                                    <telerik:RadButton ID="rbUpdate" runat="server" Text="Update" CommandName="Update"
                                                        TabIndex="7" ToolTip="Update" ValidationGroup="valOrgUsers">
                                                    </telerik:RadButton>
                                                    <telerik:RadButton ID="rbCancel" runat="server" Text="Cancel" CommandName="Cancel"
                                                        TabIndex="8" ToolTip="Cancel">
                                                    </telerik:RadButton>
                                                </td>
                                            </tr>
                                        </table>
                                    </EditItemTemplate>
                                    <EmptyDataTemplate>
                                        <table>
                                            <tr>
                                                <td valign="top">
                                                    <asp:ImageButton ID="imgEditSearchUser" runat="server" Height="18px" Width="18px"
                                                        ImageUrl="~/Picture/FindImage.jpg" ToolTip="Enter value for Find" OnClientClick="return rbFind_OnClientClicked(this);" />&nbsp;&nbsp;&nbsp;
                                                </td>
                                                <td align="left" style="padding-left: 10px" valign="top">
                                                    <asp:Label ID="lblUserName" runat="server" Text="''Inbox'' Username"></asp:Label>
                                                </td>
                                                <td style="padding-left: 10px" valign="top">
                                                    <telerik:RadTextBox ID="rtbUserName" runat="server" Width="140px" ReadOnly="true"
                                                        TabIndex="1" ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                                    </telerik:RadTextBox>
                                                </td>
                                                <td style="padding-left: 40px" valign="top">
                                                    <asp:Label ID="lblAudit" runat="server" Text="Audit %"></asp:Label>
                                                </td>
                                                <td style="padding-left: 10px" valign="top">
                                                    <telerik:RadNumericTextBox ID="rntbAuditPer" runat="server" MaxLength="3" NumberFormat-DecimalDigits="0"
                                                        ToolTip="Percentage of completed work that is to be automatically audited" TabIndex="2"
                                                        Width="50px" ClientEvents-OnKeyPress="RestrictEnterKey" Style="text-align: right">
                                                    </telerik:RadNumericTextBox>
                                                    <asp:Label ID="lblrfvAudit" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                                    <asp:RequiredFieldValidator ID="rfvAudit" runat="server" ControlToValidate="rntbAuditPer"
                                                        Display="Dynamic" ErrorMessage="Please enter Audit %" ForeColor="Red" ValidationGroup="valOrgUsers"></asp:RequiredFieldValidator>
                                                </td>
                                                <td style="padding-left: 40px" valign="top">
                                                    <asp:Label ID="lblAuditThreshold" runat="server" Text="Audit $ Threshold"></asp:Label>
                                                </td>
                                                <td style="padding-left: 10px; width: 180px" valign="top">
                                                    <telerik:RadNumericTextBox ID="rntbAudThre" runat="server" MaxLength="7" NumberFormat-DecimalDigits="0"
                                                        ToolTip="Any Claim over this Dollar Amount will be automatically audited" TabIndex="3"
                                                        Width="100px" ClientEvents-OnKeyPress="RestrictEnterKey" Style="text-align: right">
                                                    </telerik:RadNumericTextBox>
                                                    <asp:Label ID="lblrfvAuditThreshold" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                                    <asp:RequiredFieldValidator ID="rfvAuditThreshold" runat="server" ControlToValidate="rntbAudThre"
                                                        Display="Dynamic" ErrorMessage="Please enter Audit $ Threshold" ForeColor="Red"
                                                        ValidationGroup="valOrgUsers"></asp:RequiredFieldValidator>
                                                </td>
                                            </tr>
                                            <tr>
                                                <td style="padding-left: 43px" valign="top" colspan="2">
                                                    <asp:Label ID="lblLstname" runat="server" Text="Last Name"></asp:Label>
                                                </td>
                                                <td style="padding-left: 10px" valign="top">
                                                    <telerik:RadTextBox ID="rtbLastname" runat="server" Width="140px" ReadOnly="true"
                                                        TabIndex="4" ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                                    </telerik:RadTextBox>
                                                </td>
                                                <td style="padding-left: 40px" valign="top">
                                                    <asp:Label ID="lblFirstNme" runat="server" Text="First Name"></asp:Label>
                                                </td>
                                                <td style="padding-left: 10px" valign="top">
                                                    <telerik:RadTextBox ID="rtbFirstName" runat="server" Width="140px" ReadOnly="true"
                                                        TabIndex="5" onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                    </telerik:RadTextBox>
                                                </td>
                                                <td style="padding-left: 40px" valign="top">
                                                    <telerik:RadButton ID="rbComments" runat="server" Text="Comments" Width="78px" OnClientClicked="rbComments_OnClientClicked"
                                                        TabIndex="6" AutoPostBack="false" ToolTip="Enter value for Comments">
                                                    </telerik:RadButton>
                                                </td>
                                            </tr>
                                        </table>
                                    </EmptyDataTemplate>
                                </telerik:RadDataForm>
                                <asp:EntityDataSource ID="edsOrganiztionUsers" runat="server" DefaultContainerName="AdmClaimsEntities"
                                    EnableFlattening="False" EnableUpdate="True" EntitySetName="ORGANIZATION_USERS"
                                    OrderBy="it.USERNAME">
                                    <UpdateParameters>
                                        <asp:Parameter Name="COMMENTS" DbType="String" />
                                    </UpdateParameters>
                                </asp:EntityDataSource>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
            <tr>
                <td>
                    <table id="tb1InclClaim" runat="server" width="100%" style="table-layout: fixed">
                        <tr>
                            <td>
                                <asp:Label ID="lblInclu" runat="server" Text="Inclusion - Routing Rules"></asp:Label>
                            </td>
                        </tr>
                        <tr>
                            <td>
                                <telerik:RadGrid ID="rgIncluClaim" runat="server" AllowAutomaticDeletes="True" AllowAutomaticInserts="True"
                                    AllowAutomaticUpdates="True" DataSourceID="edsClaimRoutingRules" Width="100%"
                                    AllowFilteringByColumn="false" AllowSorting="True" GroupPanelPosition="Top" ResolvedRenderMode="Classic">
                                    <ValidationSettings ValidationGroup="vgIncluClaim" />
                                    <ClientSettings EnablePostBackOnRowClick="false">
                                        <Scrolling AllowScroll="true" UseStaticHeaders="true" FrozenColumnsCount="5" />
                                        <ClientEvents OnGridCreated="rgIncluClaim_GridCreated" OnCommand="rgIncluClaim_OnCommand"
                                            OnBatchEditOpened="rgIncluClaim_OnBatchEditOpened" OnBatchEditClosed="rgIncluClaim_OnBatchEditClosed" />
                                        <Selecting AllowRowSelect="true" />
                                    </ClientSettings>
                                    <MasterTableView AutoGenerateColumns="False" CommandItemDisplay="Top" DataKeyNames="CLM_ROU_ID,ORIGINATING_CLM_STA_ID,GRP_ID"
                                        AllowMultiColumnSorting="true" DataSourceID="edsClaimRoutingRules" EditMode="Batch"
                                        ClientDataKeyNames="ORIGINATING_CLM_STA_ID,GRP_ID" AllowAutomaticInserts="true"
                                        AllowAutomaticUpdates="true" AllowAutomaticDeletes="true">
                                        <BatchEditingSettings EditType="Row" OpenEditingEvent="Click" />
                                        <CommandItemSettings AddNewRecordText="Add Inclusion Routing Rule" />
                                        <CommandItemTemplate>
                                            <table id="tblCmdInclRules" runat="server" width="100%">
                                                <tr>
                                                    <td style="width: 20px">
                                                        <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                            ToolTip="Add Inclusion Routing Rule" OnClientClick=" return imgAddIncluRecord_OnClientClick(this);"
                                                            CommandName="InitInsert" />
                                                    </td>
                                                    <td style="width: 150px">
                                                        <asp:LinkButton ID="InitInsertButton" runat="server" OnClientClick="return imgAddIncluRecord_OnClientClick(this);"
                                                            CommandName="InitInsert" Text="Add Inclusion Routing Rule" SkinID="NoBold"></asp:LinkButton>
                                                    </td>
                                                    <td style="width: 20px">
                                                        <asp:ImageButton ID="ibSaveChanges" runat="server" ImageUrl="~\Picture\Save.gif"
                                                            OnClientClick="return ibSaveChanges_OnClientClick(this)" />
                                                    </td>
                                                    <td style="width: 75px">
                                                        <asp:LinkButton ID="lbSaveChanges" runat="server" Text="Save Changes" OnClientClick="return ibSaveChanges_OnClientClick(this)">
                                                        </asp:LinkButton>
                                                    </td>
                                                    <td style="width: 20px">
                                                        <asp:ImageButton ID="ibCancelChanges" runat="server" ImageUrl="~\Picture\Cancel.gif"
                                                            OnClientClick="return ibCancelChanges_OnClientClick(this)" />
                                                    </td>
                                                    <td style="white-space: nowrap;">
                                                        <asp:LinkButton ID="lbCancelChanges" runat="server" Text="Cancel Changes" OnClientClick="return ibCancelChanges_OnClientClick(this)">
                                                        </asp:LinkButton>
                                                    </td>
                                                    <td align="right" style="white-space: nowrap; width: 70px;">
                                                        <asp:LinkButton ID="lnkIncClearFilter" runat="server" Text="Clear Filter" CommandName="Filter"
                                                            OnClientClick="return ShowHideFilter_OnClientClick(this);">
                                                        </asp:LinkButton>
                                                    </td>
                                                    <td align="right" style="white-space: nowrap; width: 63px;">
                                                        <asp:LinkButton ID="lnkIncLnkFilter" runat="server" Text="Show Filter" CommandName="Filter"
                                                            OnClientClick="return ShowHideFilter_OnClientClick(this);">
                                                        </asp:LinkButton>
                                                    </td>
                                                    <td align="right" width="20px" style="white-space: nowrap;">
                                                        <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                            Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" OnClientClick="return ShowHideFilter_OnClientClick(this);" />
                                                    </td>
                                                </tr>
                                            </table>
                                        </CommandItemTemplate>
                                        <Columns>
                                            <%--     <telerik:GridEditCommandColumn ButtonType="ImageButton" InsertText="Save" UniqueName="InclRoutEdit">
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Width="50px" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Width="50px" />
                                            </telerik:GridEditCommandColumn>--%>
                                            <telerik:GridTemplateColumn DataField="CLAIM_STATUS.clm_sta_code" FilterControlAltText="Filter CLAIM_STATUS.clm_sta_code column"
                                                HeaderText="''Inbox'' Stage" SortExpression="CLAIM_STATUS.clm_sta_code" UniqueName="CLAIM_STATUS.clm_sta_code"
                                                AutoPostBackOnFilter="true" FilterControlWidth="80%">
                                                <EditItemTemplate>
                                                    <telerik:RadComboBox ID="rcbClaimCde" runat="server" DataSourceID="sdsClaimStatus"
                                                        HighlightTemplatedItems="true" EmptyMessage="Select" OnClientKeyPressing="OnClientKeyPressing"
                                                        Filter="StartsWith" ChangeTextOnKeyBoardNavigation="true" TabIndex="11" DataValueField="clm_sta_id"
                                                        DataTextField="ClmStaCode" MarkFirstMatch="true" AppendDataBoundItems="true"
                                                        OnClientDropDownClosed="rcbClaimCde_OnClientDropDownClosed" Width="90%">
                                                    </telerik:RadComboBox>
                                                    <asp:Label ID="lblMandClmCde" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                    </br>
                                                    <asp:RequiredFieldValidator ID="rfvClmCde" runat="server" ControlToValidate="rcbClaimCde"
                                                        Display="Dynamic" ErrorMessage="Please select ''Inbox'' Stage" ForeColor="Red"
                                                        ValidationGroup="vgIncluClaim"></asp:RequiredFieldValidator>
                                                </EditItemTemplate>
                                                <ItemTemplate>
                                                    <asp:Label ID="lblClaimCde" runat="server" Text='<%# Eval("CLAIM_STATUS.clm_sta_code") %>'
                                                        SkinID="NoBold"></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="150px" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="150px" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="CLM_STA_ID" FilterControlAltText="Filter CLM_STA_ID column"
                                                HeaderText="" UniqueName="CLM_STA_ID">
                                                <EditItemTemplate>
                                                    <telerik:RadTextBox ID="rtbClmstaID" runat="server" Text='<%# Bind("CLM_STA_ID") %>'>
                                                    </telerik:RadTextBox>
                                                </EditItemTemplate>
                                                <ItemTemplate>
                                                    <asp:Label ID="lblClmstaID" runat="server" Text='<%# Eval("CLM_STA_ID") %>' SkinID="NoBold"></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="0px" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="ROUTING_DOLLAR_START" FilterControlAltText="Filter ROUTING_DOLLAR_START column"
                                                HeaderText="Route $ Start" SortExpression="ROUTING_DOLLAR_START" UniqueName="ROUTING_DOLLAR_START"
                                                AutoPostBackOnFilter="true" DataType="System.Decimal" FilterControlWidth="80%">
                                                <EditItemTemplate>
                                                    <telerik:RadNumericTextBox ID="rntbRouteStart" runat="server" MaxLength="7" NumberFormat-DecimalDigits="0"
                                                        Text='<%# Bind("ROUTING_DOLLAR_START") %>' Width="80%" TabIndex="12" Style="text-align: right"
                                                        ClientEvents-OnKeyPress="RestrictEnterKey">
                                                    </telerik:RadNumericTextBox>
                                                    <asp:Label ID="lblMandRouteStart" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                    </br>
                                                    <asp:RequiredFieldValidator ID="rfvRouteStart" runat="server" ControlToValidate="rntbRouteStart"
                                                        Display="Dynamic" ErrorMessage="Please enter Route $ Start" ForeColor="Red" ValidationGroup="vgIncluClaim"></asp:RequiredFieldValidator>
                                                </EditItemTemplate>
                                                <ItemTemplate>
                                                    <asp:Label ID="lblRouteStart" runat="server" Text='<%#String.Format("{0:n0}",Eval("ROUTING_DOLLAR_START")) %>'
                                                        SkinID="NoBold"></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="130px" />
                                                <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="130px" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="ROUTING_DOLLAR_LIMIT" FilterControlAltText="Filter ROUTING_DOLLAR_LIMIT column"
                                                HeaderText="Route $ Limit" SortExpression="ROUTING_DOLLAR_LIMIT" UniqueName="ROUTING_DOLLAR_LIMIT"
                                                AutoPostBackOnFilter="true" DataType="System.Decimal" FilterControlWidth="80%">
                                                <EditItemTemplate>
                                                    <telerik:RadNumericTextBox ID="rntbRouteLimit" runat="server" MaxLength="7" NumberFormat-DecimalDigits="0"
                                                        ToolTip="Only Claims Below this Amount bill be routed to this User" Text='<%# Bind("ROUTING_DOLLAR_LIMIT") %>'
                                                        Width="80%" TabIndex="13" Style="text-align: right" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                    </telerik:RadNumericTextBox>
                                                    <asp:Label ID="lblMandRouteLimit" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                    </br>
                                                    <asp:RequiredFieldValidator ID="rfvRouteLimit" runat="server" ControlToValidate="rntbRouteLimit"
                                                        Display="Dynamic" ErrorMessage="Please enter Route $ Limit" ForeColor="Red" ValidationGroup="vgIncluClaim"></asp:RequiredFieldValidator>
                                                </EditItemTemplate>
                                                <ItemTemplate>
                                                    <asp:Label ID="lblRouteLimit" runat="server" Text='<%# String.Format("{0:n0}",Eval("ROUTING_DOLLAR_LIMIT"))%>'
                                                        SkinID="NoBold"></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="130px" />
                                                <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="130px" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="GROUPS.GRP_NUM" FilterControlAltText="Filter GROUPS.GRP_NUM column"
                                                FilterControlWidth="80%" HeaderText="Group" SortExpression="GROUPS.GRP_NUM" UniqueName="GROUPS.GRP_NUM"
                                                AutoPostBackOnFilter="true">
                                                <EditItemTemplate>
                                                    <telerik:RadComboBox ID="rcbIncluGroup" runat="server" AppendDataBoundItems="true"
                                                        EmptyMessage="" Filter="StartsWith" OnClientDropDownOpened="rcbIncluGroup_OnClientDropDownOpened"
                                                        Width="90%" DropDownWidth="400px" HighlightTemplatedItems="true" TabIndex="14"
                                                        EnableLoadOnDemand="true" MarkFirstMatch="true" OnClientItemsRequesting="rcbIncluGroup_OnClientItemsRequesting"
                                                        OnClientDropDownClosed="rcbIncluGroup_OnClientDropDownClosed" OnClientItemsRequested="rcbIncluGroup_OnClientItemsRequested"
                                                        OnClientKeyPressing="OnClientKeyPressing" ChangeTextOnKeyBoardNavigation="true">
                                                        <WebServiceSettings Path="ClaimRoutingRules.aspx" Method="GetGroups">
                                                        </WebServiceSettings>
                                                        <HeaderTemplate>
                                                            <table width="100%">
                                                                <tr>
                                                                    <td width="100px" align="left" valign="top">
                                                                        <asp:Label ID="lblGroupNum" runat="server" Text="Group Num"></asp:Label>
                                                                    </td>
                                                                    <td align="left" valign="top">
                                                                        <asp:Label ID="lblGroupName" runat="server" Text="Name">
                                                                        </asp:Label>
                                                                    </td>
                                                                </tr>
                                                            </table>
                                                        </HeaderTemplate>
                                                        <ClientItemTemplate>
                                                            <table  width="100%" >
                                                                <tr>
                                                                    <td width="100px" align="left" valign="top">
                                                                       #= Text #
                                                                    </td>
                                                                    <td  align="left" valign="top">
                                                                        #= Attributes.name #     
                                                                    </td>
                                                                </tr>
                                                            </table>
                                                        </ClientItemTemplate>
                                                    </telerik:RadComboBox>
                                                </EditItemTemplate>
                                                <ItemTemplate>
                                                    <asp:Label ID="lblGrpNum" runat="server" Text='<%# Eval("GROUPS.GRP_NUM") %>' SkinID="NoBold"></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="150px" VerticalAlign="Top" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="150px" Wrap="false" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="GRP_ID" FilterControlAltText="Filter GRP_ID column"
                                                HeaderText="" UniqueName="GRP_ID">
                                                <EditItemTemplate>
                                                    <telerik:RadTextBox ID="rtbGrpID" runat="server" Text='<%# Bind("GRP_ID") %>'>
                                                    </telerik:RadTextBox>
                                                </EditItemTemplate>
                                                <ItemTemplate>
                                                    <asp:Label ID="lblGrpID" runat="server" Text='<%# Eval("GRP_ID") %>' SkinID="NoBold"></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="0px" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="CLAIM_FORM_TYPES.FRM_TYP_CODE" FilterControlAltText="Filter CLAIM_FORM_TYPES.FRM_TYP_CODE column"
                                                HeaderText="Claim Form Type" SortExpression="CLAIM_FORM_TYPES.FRM_TYP_CODE" UniqueName="CLAIM_FORM_TYPES.FRM_TYP_CODE"
                                                AutoPostBackOnFilter="true" FilterControlWidth="75%">
                                                <EditItemTemplate>
                                                    <telerik:RadComboBox ID="rcbClmFrmType" runat="server" 
                                                        MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true" OnClientKeyPressing="rcb_OnClientKeyPressing"
                                                        EmptyMessage="" Filter="StartsWith" TabIndex="15" DataValueField="FRM_TYP_ID"  
                                                        DataTextField="FRM_TYP_CODE" AppendDataBoundItems="true" Width="90%" DropDownWidth="400px" OnClientItemsRequested="rcb_OnClientItemsRequested"
                                                        HighlightTemplatedItems="true" EnableLoadOnDemand="true" OnClientDropDownClosed="rcbClmFrmType_OnClientDropDownClosed">
                                                        <WebServiceSettings Path="ClaimRoutingRules.aspx" Method="GetClaimFormType">
                                                        </WebServiceSettings>
                                                        <HeaderTemplate>
                                                            <table>
                                                                <tr>
                                                                    <td style="width: 100px;" align="left" valign="top">
                                                                        <asp:Label ID="lblHdrFrmType" runat="server" Text="Form Type"></asp:Label>
                                                                    </td>
                                                                    <td align="left" valign="top">
                                                                        <asp:Label ID="lblHdrDescription" runat="server" Text="Description"></asp:Label>
                                                                    </td>
                                                                </tr>
                                                            </table>
                                                        </HeaderTemplate>
                                                         <ClientItemTemplate>
                                                        <table>
                                                        <tr>
                                                            <td style="width: 100px;">
                                                                #= Text #
                                                            </td>
                                                            <td style="width: 100px;">
                                                                #= Attributes.description #
                                                            </td>
                                                        </tr>
                                                    </table>
                                                     </ClientItemTemplate>
                                                    </telerik:RadComboBox>
                                                </EditItemTemplate>
                                                <ItemTemplate>
                                                    <asp:Label ID="lblClaimFrmType" runat="server" Text='<%# Eval("CLAIM_FORM_TYPES.FRM_TYP_CODE") %>'
                                                        SkinID="NoBold"></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="150px" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="150px" Wrap="false" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="FRM_TYP_ID" FilterControlAltText="Filter FRM_TYP_ID"
                                                HeaderText="" UniqueName="FRM_TYP_ID">
                                                <EditItemTemplate>
                                                    <telerik:RadTextBox ID="rtbFrmTypID" runat="server" Text='<%# Bind("FRM_TYP_ID") %>'>
                                                    </telerik:RadTextBox>
                                                </EditItemTemplate>
                                                <ItemTemplate>
                                                    <asp:Label ID="lblFrmTypId" runat="server" Text='<%# Eval("FRM_TYP_ID") %>' SkinID="NoBold"></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="0px" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="PLAN_TYPES.PLN_TYP_CODE" FilterControlAltText="Filter PLAN_TYPES.PLN_TYP_CODE column"
                                                HeaderText="Plan Type" SortExpression="PLAN_TYPES.PLN_TYP_CODE" UniqueName="PLAN_TYPES.PLN_TYP_CODE"
                                                AutoPostBackOnFilter="true" FilterControlWidth="80%">
                                                <EditItemTemplate>
                                                    <telerik:RadComboBox ID="rcbPlanTypeCode" runat="server"
                                                        MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true" EmptyMessage="" HighlightTemplatedItems="true"
                                                        Filter="StartsWith" TabIndex="16" DataValueField="PLN_TYP_ID" OnClientKeyPressing="rcb_OnClientKeyPressing" OnClientItemsRequested="rcb_OnClientItemsRequested"
                                                        DataTextField="PLN_TYP_CODE" AppendDataBoundItems="true" OnClientDropDownClosed="rcbPlanTypeCode_OnClientDropDownClosed"
                                                        EnableLoadOnDemand="true" Width="90%">
                                                        <WebServiceSettings Path="ClaimRoutingRules.aspx" Method="GetPlanType">
                                                        </WebServiceSettings>
                                                 <ClientItemTemplate>
                                                    <table>
                                                        <tr>
                                                            <td style="width: 100px;">
                                                                #= Text #
                                                            </td>
                                                        </tr>
                                                    </table>
                                               </ClientItemTemplate>
                                                </telerik:RadComboBox>
                                                </EditItemTemplate>
                                                <ItemTemplate>
                                                    <asp:Label ID="lblPlnType" runat="server" Text='<%# Eval("PLAN_TYPES.PLN_TYP_CODE") %>'
                                                        SkinID="NoBold"></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="160px" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="160px" Wrap="false" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="PLN_TYP_ID" FilterControlAltText="Filter PLN_TYP_ID column"
                                                HeaderText="" UniqueName="PLN_TYP_ID">
                                                <EditItemTemplate>
                                                    <telerik:RadTextBox ID="rtbPlnTypID" runat="server" Text='<%#Bind("PLN_TYP_ID") %>'>
                                                    </telerik:RadTextBox>
                                                </EditItemTemplate>
                                                <ItemTemplate>
                                                    <asp:Label ID="lblPlnTypID" runat="server" Text='<% #Eval("PLN_TYP_ID")%>' SkinID="NoBold">
                                                    </asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle Font-Bold="true" HorizontalAlign="Center" Width="0px" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="PLAN_FUNDING_TYPES.PLN_FND_TYP_CODE" FilterControlAltText="Filter PLAN_FUNDING_TYPES.PLN_FND_TYP_CODE column"
                                                HeaderText="Funding Type" SortExpression="PLAN_FUNDING_TYPES.PLN_FND_TYP_CODE"
                                                FilterControlWidth="75%" AutoPostBackOnFilter="true" UniqueName="PLAN_FUNDING_TYPES.PLN_FND_TYP_CODE">
                                                <EditItemTemplate>
                                                    <telerik:RadComboBox ID="rcbPlnFundTypes" runat="server" 
                                                        OnClientKeyPressing="rcb_OnClientKeyPressing" EmptyMessage="" Filter="StartsWith"
                                                        HighlightTemplatedItems="true" MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true"
                                                        TabIndex="17" DataValueField="PLN_FND_ID" EnableLoadOnDemand="true" DataTextField="PLN_FND_TYP_CODE"
                                                        OnClientDropDownClosed="rcbPlnFundTypes_OnClientDropDownClosed" OnClientItemsRequested="rcb_OnClientItemsRequested" AppendDataBoundItems="true"
                                                        Width="90%">
                                                        <WebServiceSettings Path="ClaimRoutingRules.aspx" Method="GetPlnFundType">
                                                        </WebServiceSettings>
                                                         <ClientItemTemplate>
                                                    <table>
                                                        <tr>
                                                            <td style="width: 100px;">
                                                                #= Text #
                                                            </td>
                                                        </tr>
                                                    </table>
                                                     </ClientItemTemplate>
                                                    </telerik:RadComboBox>
                                                </EditItemTemplate>
                                                <ItemTemplate>
                                                    <asp:Label ID="lblPLnFundType" runat="server" Text='<%# Eval("PLAN_FUNDING_TYPES.PLN_FND_TYP_CODE") %>'
                                                        SkinID="NoBold"></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="150px" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="150px" Wrap="false" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="PLN_FND_ID" FilterControlAltText="Filter PLN_FND_ID column"
                                                HeaderText="" UniqueName="PLN_FND_ID">
                                                <EditItemTemplate>
                                                    <telerik:RadTextBox ID="rtbPlnFundID" runat="server" Text='<%#Bind("PLN_FND_ID") %>' />
                                                </EditItemTemplate>
                                                <ItemTemplate>
                                                    <asp:Label ID="lblPlnFundId" runat="server" Text='<%#Eval("PLN_FND_ID") %>' SkinID="NoBold">
                                                    </asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle Font-Bold="true" HorizontalAlign="Center" Width="0px" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="CLAIM_STATUS1.clm_sta_code" FilterControlAltText="Filter CLAIM_STATUS1.clm_sta_code column"
                                                HeaderText="Originating Status" SortExpression="CLAIM_STATUS1.clm_sta_code" UniqueName="CLAIM_STATUS1.clm_sta_code"
                                                AutoPostBackOnFilter="true" FilterControlWidth="80%">
                                                <%--  <InsertItemTemplate>
                                                    <telerik:RadComboBox ID="rcbOrgiClaimCde" runat="server" AppendDataBoundItems="true"
                                                        MarkFirstMatch="true" EmptyMessage="" Width="90%" HighlightTemplatedItems="true"
                                                        TabIndex="18" OnClientKeyPressing="OnClientKeyPressing" OnClientDropDownOpened="rcbOrgiClaimCde_OnClientDropDownOpened"
                                                        OnClientItemsRequesting="rcbOrgiClaimCde_OnClientItemsRequesting" OnClientItemsRequested="rcbOrgiClaimCde_OnClientItemsRequested">
                                                        <ClientItemTemplate>
                                                          <table>
                                                               <tr>
                                                                   <td align="left" valign="top" >
                                                                        #= Text #     
                                                                   </td>
                                                              </tr>
                                                            </table>
                                                        </ClientItemTemplate>
                                                        <WebServiceSettings Path="ClaimRoutingRules.aspx" Method="GetOrginatingStatus">
                                                        </WebServiceSettings>
                                                    </telerik:RadComboBox>
                                                </InsertItemTemplate>--%>
                                                <EditItemTemplate>
                                                    <telerik:RadComboBox ID="rcbOrgiClaimCde" runat="server" AppendDataBoundItems="true"
                                                        EnableLoadOnDemand="true" MarkFirstMatch="true" EmptyMessage="" OnClientDropDownOpened="rcbOrgiClaimCde_OnClientDropDownOpened"
                                                        Width="90%" HighlightTemplatedItems="true" TabIndex="18" Text='<%# Eval("CLAIM_STATUS1.clm_sta_code") %>'
                                                        DataTextField="clm_sta_code" DataValueField="clm_sta_id" OnClientKeyPressing="OnClientKeyPressing"
                                                        OnClientItemsRequesting="rcbOrgiClaimCde_OnClientItemsRequesting" OnClientItemsRequested="rcbOrgiClaimCde_OnClientItemsRequested"
                                                        OnClientDropDownClosed="rcbOrgiClaimCde_OnClientDropDownClosed">
                                                        <ClientItemTemplate>
                                                          <table>
                                                               <tr>
                                                                   <td align="left" valign="top" >
                                                                        #= Text #     
                                                                   </td>
                                                              </tr>
                                                            </table>
                                                        </ClientItemTemplate>
                                                        <WebServiceSettings Path="ClaimRoutingRules.aspx" Method="GetOrginatingStatus">
                                                        </WebServiceSettings>
                                                    </telerik:RadComboBox>
                                                </EditItemTemplate>
                                                <ItemTemplate>
                                                    <asp:Label ID="lblOrgiClaimCde" runat="server" Text='<%# Eval("CLAIM_STATUS1.clm_sta_code") %>'
                                                        SkinID="NoBold"></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="150px" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="150px" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="ORIGINATING_CLM_STA_ID" FilterControlAltText="Filter ORIGINATING_CLM_STA_ID column"
                                                HeaderText="" UniqueName="ORIGINATING_CLM_STA_ID">
                                                <EditItemTemplate>
                                                    <telerik:RadTextBox ID="rtbOrigStatusID" runat="server" Text='<%#Bind("ORIGINATING_CLM_STA_ID") %>'>
                                                    </telerik:RadTextBox>
                                                </EditItemTemplate>
                                                <ItemTemplate>
                                                    <asp:Label ID="lblOrigStatusID" runat="server" Text='<%#Eval("ORIGINATING_CLM_STA_ID") %>'
                                                        SkinID="NoBold">
                                                    </asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle Font-Bold="true" HorizontalAlign="Center" Width="0px" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="GROUPS.NAME" FilterControlAltText="Filter GROUPS.NAME column"
                                                AutoPostBackOnFilter="true" HeaderText="Group Name" FilterControlWidth="80%"
                                                DataType="System.String" SortExpression="GROUPS.NAME" UniqueName="GROUPS.NAME">
                                                <%-- <InsertItemTemplate>
                                                    <asp:Label ID="lblGrpName" SkinID="NoBold" runat="server"></asp:Label>
                                                </InsertItemTemplate>--%>
                                                <EditItemTemplate>
                                                    <asp:Label ID="lblGrpName" SkinID="NoBold" runat="server"></asp:Label>
                                                </EditItemTemplate>
                                                <ItemTemplate>
                                                    <asp:Label ID="lblGrpName" SkinID="NoBold" runat="server" Text='<%# Eval("GROUPS.NAME") %>'></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle Wrap="False" Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top"
                                                    Width="270px" />
                                                <ItemStyle Wrap="False" VerticalAlign="Top" HorizontalAlign="Left" Width="270px" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" UniqueName="InclRoutDelete"
                                                ConfirmTextFormatString="Are you sure you want to delete the Inclusion Routing Rule - {0}?"
                                                ConfirmTextFields="CLAIM_STATUS.CLM_STA_CODE">
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="40px" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="40px" />
                                            </telerik:GridButtonColumn>
                                        </Columns>
                                    </MasterTableView>
                                </telerik:RadGrid>
                                <asp:EntityDataSource ID="edsClaimRoutingRules" runat="server" DefaultContainerName="AdmClaimsEntities"
                                    EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                                    EntitySetName="CLAIM_ROUTING_RULES" Include="CLAIM_STATUS,GROUPS,CLAIM_FORM_TYPES,PLAN_TYPES,PLAN_FUNDING_TYPES,CLAIM_STATUS1">
                                    <InsertParameters>
                                        <asp:ControlParameter ControlID="hfOrgUsrID" PropertyName="Value" DbType="Int32"
                                            Name="ORG_USR_ID" />
                                        <asp:Parameter Name="RULE_TYPE" DbType="String" DefaultValue="I" />
                                        <asp:Parameter Name="PROCESS_ORDER" DbType="Int16" DefaultValue="999" />
                                        <%--<asp:Parameter Name="ORIGINATING_CLM_STA_ID" DbType="String" />
                                        <asp:ControlParameter ControlID="hfIncUsgGrpID" Name="GRP_ID" DbType="Int32" PropertyName="Value" />--%>
                                    </InsertParameters>
                                    <%-- <UpdateParameters>--%>
                                    <%-- <asp:ControlParameter ControlID="hfIncUsgGrpID" Name="GRP_ID" DbType="Int32" PropertyName="Value" />
                                        <asp:Parameter Name="ORIGINATING_CLM_STA_ID" DbType="String" />--%>
                                    <%--  </UpdateParameters>--%>
                                </asp:EntityDataSource>
                                <asp:SqlDataSource ID="sdsClaimStatus" runat="server" ProviderName="System.Data.OracleClient"
                                    SelectCommand="SELECT 
                                                             cs.clm_sta_id
                                                            ,cs.clm_sta_code        ClmStaCode
                                                    FROM 
                                                            claim_status cs 
                                                    WHERE 
                                                            cs.clm_sta_code in ( 'ADJUDICATE', 'REPRICE',  'AUDIT', 'ESTIMATE' ) 
                                                    ORDER BY
                                                            ClmStaCode"></asp:SqlDataSource>
                            </td>
                           
                        </tr>
                    </table>
                </td>
            </tr>
            <tr>
                <td>
                    <table id="tblExclRule" runat="server" width="100%" style="table-layout: fixed">
                        <tr>
                            <td>
                                <asp:Label ID="lblExclRules" runat="server" Text="Exclusion - Routing Rules"></asp:Label>
                            </td>
                        </tr>
                        <tr>
                            <td>
                                <telerik:RadGrid ID="rgExcluRules" runat="server" AllowAutomaticDeletes="True" AllowAutomaticInserts="True"
                                    AllowAutomaticUpdates="True" DataSourceID="edsExcluClaimRoutingRules" Width="100%"
                                    AllowFilteringByColumn="false" AllowSorting="True" GroupPanelPosition="Top" ResolvedRenderMode="Classic">
                                    <ValidationSettings ValidationGroup="vgExcluClaim" />
                                    <ClientSettings>
                                        <Scrolling AllowScroll="true" UseStaticHeaders="true" FrozenColumnsCount="5" />
                                        <ClientEvents OnGridCreated="rgExcluRules_GridCreated" OnCommand="rgExcluRules_OnCommand" />
                                        <Selecting AllowRowSelect="true" />
                                    </ClientSettings>
                                    <MasterTableView AutoGenerateColumns="False" CommandItemDisplay="Top" DataKeyNames="CLM_ROU_ID,ORIGINATING_CLM_STA_ID"
                                        AllowMultiColumnSorting="true" DataSourceID="edsExcluClaimRoutingRules" EditMode="InPlace"
                                        ClientDataKeyNames="ORIGINATING_CLM_STA_ID,GRP_ID">
                                        <CommandItemSettings AddNewRecordText="Add Exclusion Routing Rule" />
                                        <CommandItemTemplate>
                                            <table id="tblPortLnkCmItmTmplte" runat="server" width="100%">
                                                <tr>
                                                    <td style="width: 20px">
                                                        <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                            ToolTip="Add Exclusion Routing Rule" OnClientClick=" return imgAddExcluRecord_OnClientClick(this);"
                                                            CommandName="InitInsert" />
                                                    </td>
                                                    <td style="white-space: nowrap;">
                                                        <asp:LinkButton ID="InitInsertButton" runat="server" OnClientClick="return imgAddExcluRecord_OnClientClick(this);"
                                                            CommandName="InitInsert" Text="Add Exclusion Routing Rule" SkinID="NoBold"></asp:LinkButton>
                                                    </td>
                                                    <td align="right" style="white-space: nowrap; width: 70px;">
                                                        <asp:LinkButton ID="lnkExcClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                            OnClientClick="return ShowHideFilter_OnClientClick(this);">
                                                        </asp:LinkButton>
                                                    </td>
                                                    <td align="right" style="white-space: nowrap; width: 63px;">
                                                        <asp:LinkButton ID="lnkExcLnkFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"
                                                            OnClientClick="return ShowHideFilter_OnClientClick(this);">
                                                        </asp:LinkButton>
                                                    </td>
                                                    <td align="right" width="20px" style="white-space: nowrap;">
                                                        <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                            Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" OnClientClick="return ShowHideFilter_OnClientClick(this);" />
                                                    </td>
                                                </tr>
                                            </table>
                                        </CommandItemTemplate>
                                        <Columns>
                                            <telerik:GridEditCommandColumn ButtonType="ImageButton" InsertText="Save" UniqueName="ExcluRoutEdit">
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Width="50px" />
                                            </telerik:GridEditCommandColumn>
                                            <telerik:GridTemplateColumn DataField="CLAIM_STATUS.clm_sta_code" FilterControlAltText="Filter CLAIM_STATUS.clm_sta_code column"
                                                HeaderText="''Inbox'' Stage" SortExpression="CLAIM_STATUS.clm_sta_code" UniqueName="CLAIM_STATUS.clm_sta_code"
                                                AutoPostBackOnFilter="true" FilterControlWidth="80%">
                                                <EditItemTemplate>
                                                    <telerik:RadComboBox ID="rcbExcluClaimCde" runat="server" DataSourceID="sdsExcClmStatus"
                                                        EmptyMessage="Select" OnClientKeyPressing="OnClientKeyPressing" Filter="StartsWith"
                                                        MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true" HighlightTemplatedItems="true"
                                                        TabIndex="31" DataValueField="clm_sta_id" DataTextField="ExcClmStaCode" AppendDataBoundItems="true"
                                                        SelectedValue='<%# Bind("CLM_STA_ID") %>' Width="90%">
                                                    </telerik:RadComboBox>
                                                    <asp:Label ID="lblMandClmCde" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                    </br>
                                                    <asp:RequiredFieldValidator ID="rfvClmCde" runat="server" ControlToValidate="rcbExcluClaimCde"
                                                        Display="Dynamic" ErrorMessage="Please select ''Inbox'' Stage" ForeColor="Red"
                                                        ValidationGroup="vgExcluClaim"></asp:RequiredFieldValidator>
                                                </EditItemTemplate>
                                                <ItemTemplate>
                                                    <asp:Label ID="lblExcluClaimCde" runat="server" Text='<%# Eval("CLAIM_STATUS.clm_sta_code") %>'
                                                        SkinID="NoBold"></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="150px" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="150px" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="ROUTING_DOLLAR_START" FilterControlAltText="Filter ROUTING_DOLLAR_START column"
                                                DataType="System.Decimal" HeaderText="Route $ Start" SortExpression="ROUTING_DOLLAR_START"
                                                UniqueName="ROUTING_DOLLAR_START" AutoPostBackOnFilter="true" FilterControlWidth="80%">
                                                <EditItemTemplate>
                                                    <telerik:RadNumericTextBox ID="rnbExcluRouteStart" runat="server" MaxLength="7" NumberFormat-DecimalDigits="0"
                                                        Text='<%# Bind("ROUTING_DOLLAR_START") %>' Width="80%" TabIndex="32" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                        Style="text-align: right">
                                                    </telerik:RadNumericTextBox>
                                                    <asp:Label ID="lblMandRouteStart" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                    </br>
                                                    <asp:RequiredFieldValidator ID="rfvRouteStart" runat="server" ControlToValidate="rnbExcluRouteStart"
                                                        Display="Dynamic" ErrorMessage="Please enter Route $ Start" ForeColor="Red" ValidationGroup="vgExcluClaim"></asp:RequiredFieldValidator>
                                                </EditItemTemplate>
                                                <ItemTemplate>
                                                    <asp:Label ID="lblExcluRouteStart" runat="server" Text='<%# Eval("ROUTING_DOLLAR_START") %>'
                                                        SkinID="NoBold"></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="130px" />
                                                <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="130px" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="ROUTING_DOLLAR_LIMIT" FilterControlAltText="Filter ROUTING_DOLLAR_LIMIT column"
                                                HeaderText="Route $ Limit" SortExpression="ROUTING_DOLLAR_LIMIT" UniqueName="ROUTING_DOLLAR_LIMIT"
                                                DataType="System.Decimal" AutoPostBackOnFilter="true" FilterControlWidth="80%">
                                                <EditItemTemplate>
                                                    <telerik:RadNumericTextBox ID="rnbExcluRouteLimit" runat="server" MaxLength="7" NumberFormat-DecimalDigits="0"
                                                        ToolTip="Only Claims Below this Amount bill be routed to this User" Text='<%# Bind("ROUTING_DOLLAR_LIMIT") %>'
                                                        Width="80%" TabIndex="33" ClientEvents-OnKeyPress="RestrictEnterKey" Style="text-align: right">
                                                    </telerik:RadNumericTextBox>
                                                    <asp:Label ID="lblMandRouteLimit" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                    </br>
                                                    <asp:RequiredFieldValidator ID="rfvRouteLimit" runat="server" ControlToValidate="rnbExcluRouteLimit"
                                                        Display="Dynamic" ErrorMessage="Please enter Route $ Limit" ForeColor="Red" ValidationGroup="vgExcluClaim"></asp:RequiredFieldValidator>
                                                </EditItemTemplate>
                                                <ItemTemplate>
                                                    <asp:Label ID="lblExcluRouteLimit" runat="server" Text='<%# Eval("ROUTING_DOLLAR_LIMIT") %>'
                                                        SkinID="NoBold"></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="130px" />
                                                <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="130px" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="GROUPS.GRP_NUM" FilterControlAltText="Filter GROUPS.GRP_NUM column"
                                                FilterControlWidth="80%" AutoPostBackOnFilter="true" HeaderText="Group" SortExpression="GROUPS.GRP_NUM"
                                                UniqueName="GROUPS.GRP_NUM">
                                                <EditItemTemplate>
                                                    <telerik:RadComboBox ID="rcbExcluGroup" runat="server" AppendDataBoundItems="true"
                                                        EmptyMessage="" OnClientTextChange="rcbExcluGroup_OnClientTextChange" Filter="StartsWith"
                                                        Width="90%" DropDownWidth="400px" HighlightTemplatedItems="true" TabIndex="33"
                                                        EnableLoadOnDemand="true" MarkFirstMatch="true" OnClientItemsRequesting="rcbExcluGroup_OnClientItemsRequesting"
                                                        OnClientItemsRequested="rcbExcluGroup_OnClientItemsRequested" OnClientKeyPressing="OnClientKeyPressing"
                                                        OnClientDropDownOpened="rcbExcluGroup_OnClientDropDownOpened" ChangeTextOnKeyBoardNavigation="true"
                                                        OnClientSelectedIndexChanged="rcbExcluGroup_OnClientSelectedIndexChanged">
                                                        <WebServiceSettings Path="ClaimRoutingRules.aspx" Method="GetGroups">
                                                        </WebServiceSettings>
                                                        <HeaderTemplate>
                                                            <table width="100%">
                                                                <tr>
                                                                    <td width="100px" align="left" valign="top">
                                                                        <asp:Label ID="lblGroupNum" runat="server" Text="Group Num"></asp:Label>
                                                                    </td>
                                                                    <td align="left" valign="top">
                                                                        <asp:Label ID="lblGroupName" runat="server" Text="Name">
                                                                        </asp:Label>
                                                                    </td>
                                                                </tr>
                                                            </table>
                                                        </HeaderTemplate>
                                                        <ClientItemTemplate>
                                                            <table  width="100%" >
                                                                <tr>
                                                                    <td width="100px" align="left" valign="top">
                                                                       #= Text #
                                                                    </td>
                                                                    <td  align="left" valign="top">
                                                                        #= Attributes.name #     
                                                                    </td>
                                                                </tr>
                                                            </table>
                                                        </ClientItemTemplate>
                                                    </telerik:RadComboBox>
                                                </EditItemTemplate>
                                                <ItemTemplate>
                                                    <asp:Label ID="lblExcluGrpNum" runat="server" Text='<%# Eval("GROUPS.GRP_NUM") %>'
                                                        SkinID="NoBold"></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="150px" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="150px" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="CLAIM_FORM_TYPES.FRM_TYP_CODE" FilterControlAltText="Filter CLAIM_FORM_TYPES.FRM_TYP_CODE column"
                                                HeaderText="Claim Form Type" SortExpression="CLAIM_FORM_TYPES.FRM_TYP_CODE" UniqueName="CLAIM_FORM_TYPES.FRM_TYP_CODE"
                                                AutoPostBackOnFilter="true" FilterControlWidth="80%">
                                                <EditItemTemplate>
                                                    <telerik:RadComboBox ID="rcbExcluCimFrmType" runat="server" DataSourceID="edsExcluClmFrmTypes"
                                                        OnClientKeyPressing="OnClientKeyPressing" Filter="StartsWith" MarkFirstMatch="true"
                                                        HighlightTemplatedItems="true" ChangeTextOnKeyBoardNavigation="true" TabIndex="35"
                                                        EmptyMessage="Select" DataValueField="FRM_TYP_ID" DataTextField="FRM_TYP_CODE"
                                                        AppendDataBoundItems="true" EnableLoadOnDemand="true" SelectedValue='<%# Bind("FRM_TYP_ID") %>'
                                                        DropDownWidth="400px" Width="90%">
                                                        <HeaderTemplate>
                                                            <table>
                                                                <tr>
                                                                    <td style="width: 100px;" align="left" valign="top">
                                                                        <asp:Label ID="lblHdrFrmType" runat="server" Text="Form Type"></asp:Label>
                                                                    </td>
                                                                    <td align="left" valign="top">
                                                                        <asp:Label ID="lblHdrDescription" runat="server" Text="Description"></asp:Label>
                                                                    </td>
                                                                </tr>
                                                            </table>
                                                        </HeaderTemplate>
                                                        <ItemTemplate>
                                                            <table>
                                                                <tr>
                                                                    <td valign="top" style="width: 100px;">
                                                                        <asp:Label ID="lblFrmType" runat="server" SkinID="NoBold" Text='<%# Eval("FRM_TYP_CODE") %>'></asp:Label>
                                                                    </td>
                                                                    <td valign="top">
                                                                        <asp:Label ID="lblDescription" runat="server" SkinID="NoBold" Text='<%# Eval("DESCRIPTION") %>'></asp:Label>
                                                                    </td>
                                                                    <td style="display: none;">
                                                                        <asp:Label ID="lblFrmTypID" runat="server" Text='<%# Eval("FRM_TYP_ID") %>'></asp:Label>
                                                                    </td>
                                                                </tr>
                                                            </table>
                                                        </ItemTemplate>
                                                    </telerik:RadComboBox>
                                                </EditItemTemplate>
                                                <ItemTemplate>
                                                    <asp:Label ID="lblExcluClaimFrmType" runat="server" Text='<%# Eval("CLAIM_FORM_TYPES.FRM_TYP_CODE") %>'
                                                        SkinID="NoBold"></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="150px" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="150px" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="PLAN_TYPES.PLN_TYP_CODE" FilterControlAltText="Filter PLAN_TYPES.PLN_TYP_CODE column"
                                                HeaderText="Plan Type" SortExpression="PLAN_TYPES.PLN_TYP_CODE" UniqueName="PLAN_TYPES.PLN_TYP_CODE"
                                                AutoPostBackOnFilter="true" FilterControlWidth="80%">
                                                <EditItemTemplate>
                                                    <telerik:RadComboBox ID="rcbExcluPlanTyCde" runat="server" DataSourceID="edsExcluPlnTypes"
                                                        MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true" HighlightTemplatedItems="true"
                                                        OnClientKeyPressing="OnClientKeyPressing" Filter="StartsWith" TabIndex="36" EmptyMessage="Select"
                                                        DataValueField="PLN_TYP_ID" DataTextField="PLN_TYP_CODE" AppendDataBoundItems="true"
                                                        EnableLoadOnDemand="true" SelectedValue='<%# Bind("PLN_TYP_ID") %>' Width="90%">
                                                    </telerik:RadComboBox>
                                                </EditItemTemplate>
                                                <ItemTemplate>
                                                    <asp:Label ID="lblExcluPlnType" runat="server" Text='<%# Eval("PLAN_TYPES.PLN_TYP_CODE") %>'
                                                        SkinID="NoBold"></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="160px" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="160px" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="PLAN_FUNDING_TYPES.PLN_FND_TYP_CODE" FilterControlAltText="Filter PLAN_FUNDING_TYPES.PLN_FND_TYP_CODE column"
                                                HeaderText="Funding Type" SortExpression="PLAN_FUNDING_TYPES.PLN_FND_TYP_CODE"
                                                AutoPostBackOnFilter="true" UniqueName="PLAN_FUNDING_TYPES.PLN_FND_TYP_CODE"
                                                FilterControlWidth="80%">
                                                <EditItemTemplate>
                                                    <telerik:RadComboBox ID="rcbExcluPlnFundTypes" runat="server" DataSourceID="edsExcluPlnFudTypes"
                                                        EmptyMessage="Select" Filter="StartsWith" MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true"
                                                        HighlightTemplatedItems="true" TabIndex="37" DataValueField="PLN_FND_ID" DataTextField="PLN_FND_TYP_CODE"
                                                        OnClientKeyPressing="OnClientKeyPressing" AppendDataBoundItems="true" EnableLoadOnDemand="true"
                                                        SelectedValue='<%# Bind("PLN_FND_ID") %>' Width="90%">
                                                    </telerik:RadComboBox>
                                                </EditItemTemplate>
                                                <ItemTemplate>
                                                    <asp:Label ID="lblExcluPLnFundType" runat="server" Text='<%# Eval("PLAN_FUNDING_TYPES.PLN_FND_TYP_CODE") %>'
                                                        SkinID="NoBold"></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="150px" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="150px" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="CLAIM_STATUS1.clm_sta_code" FilterControlAltText="Filter CLAIM_STATUS1.clm_sta_code column"
                                                HeaderText="Originating Status" SortExpression="CLAIM_STATUS1.clm_sta_code" UniqueName="CLAIM_STATUS1.clm_sta_code"
                                                AutoPostBackOnFilter="true" FilterControlWidth="80%">
                                                <InsertItemTemplate>
                                                    <telerik:RadComboBox ID="rcbExclOrgiClaimCde" runat="server" AppendDataBoundItems="true"
                                                        MarkFirstMatch="true" EmptyMessage="" Width="90%" HighlightTemplatedItems="true"
                                                        TabIndex="38" OnClientKeyPressing="OnClientKeyPressing" OnClientDropDownOpened="rcbExcluClaimCde_OnClientDropDownOpened"
                                                        OnClientItemsRequesting="rcbExcluClaimCde_OnClientItemsRequesting" OnClientItemsRequested="rcbExcluClaimCde_OnClientItemsRequested">
                                                        <ClientItemTemplate>
                                                          <table>
                                                               <tr>
                                                                   <td align="left" valign="top" >
                                                                        #= Text #     
                                                                   </td>
                                                              </tr>
                                                            </table>
                                                        </ClientItemTemplate>
                                                        <WebServiceSettings Path="ClaimRoutingRules.aspx" Method="GetOrginatingStatus">
                                                        </WebServiceSettings>
                                                    </telerik:RadComboBox>
                                                </InsertItemTemplate>
                                                <EditItemTemplate>
                                                    <telerik:RadComboBox ID="rcbExclOrgiClaimCde" runat="server" AppendDataBoundItems="true"
                                                        EnableLoadOnDemand="true" MarkFirstMatch="true" EmptyMessage="" OnClientDropDownOpened="rcbExcluClaimCde_OnClientDropDownOpened"
                                                        Width="90%" HighlightTemplatedItems="true" TabIndex="38" Text='<%# Eval("CLAIM_STATUS1.clm_sta_code") %>'
                                                        OnClientKeyPressing="OnClientKeyPressing" OnClientItemsRequesting="rcbExcluClaimCde_OnClientItemsRequesting"
                                                        OnClientItemsRequested="rcbExcluClaimCde_OnClientItemsRequested" OnClientSelectedIndexChanged="rcbExclOrgiClaimCde_OnClientSelectedIndexChanged"
                                                        OnClientDropDownClosed="rcbExclOrgiClaimCde_OnClientDropDownClosed">
                                                        <ClientItemTemplate>
                                                          <table>
                                                               <tr>
                                                                   <td align="left" valign="top">
                                                                        #= Text #     
                                                                   </td>
                                                              </tr>
                                                            </table>
                                                        </ClientItemTemplate>
                                                        <WebServiceSettings Path="ClaimRoutingRules.aspx" Method="GetOrginatingStatus">
                                                        </WebServiceSettings>
                                                    </telerik:RadComboBox>
                                                </EditItemTemplate>
                                                <ItemTemplate>
                                                    <asp:Label ID="lblExclOrgiClaimCde" runat="server" Text='<%# Eval("CLAIM_STATUS1.clm_sta_code") %>'
                                                        SkinID="NoBold"></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="150px" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="150px" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="GROUPS.NAME" FilterControlAltText="Filter GROUPS.NAME column"
                                                AutoPostBackOnFilter="true" HeaderText="Group Name" FilterControlWidth="80%"
                                                SortExpression="GROUPS.NAME" UniqueName="GROUPS.NAME">
                                                <InsertItemTemplate>
                                                    <asp:Label ID="lblExcluGrpName" SkinID="NoBold" runat="server"></asp:Label>
                                                </InsertItemTemplate>
                                                <EditItemTemplate>
                                                    <asp:Label ID="lblExcluGrpName" SkinID="NoBold" runat="server" Text='<%# Eval("GROUPS.NAME") %>'></asp:Label>
                                                </EditItemTemplate>
                                                <ItemTemplate>
                                                    <asp:Label ID="lblExcluGrpName" SkinID="NoBold" runat="server" Text='<%# Eval("GROUPS.NAME") %>'></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle Wrap="False" Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top"
                                                    Width="270px" />
                                                <ItemStyle Wrap="False" VerticalAlign="Top" HorizontalAlign="Left" Width="270px" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" FilterControlAltText="Filter GridPortLnkDelClmn column"
                                                UniqueName="ExcluRoutDelete" ConfirmTextFormatString="Are you sure you want to delete the Exclusion Routing Rule - {0}?"
                                                ConfirmTextFields="CLAIM_STATUS.CLM_STA_CODE">
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="50px" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" />
                                            </telerik:GridButtonColumn>
                                        </Columns>
                                    </MasterTableView>
                                </telerik:RadGrid>
                                <asp:EntityDataSource ID="edsExcluClaimRoutingRules" runat="server" DefaultContainerName="AdmClaimsEntities"
                                    EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                                    EntitySetName="CLAIM_ROUTING_RULES" Include="CLAIM_STATUS,GROUPS,CLAIM_FORM_TYPES,PLAN_TYPES,PLAN_FUNDING_TYPES,CLAIM_STATUS1">
                                    <InsertParameters>
                                        <asp:ControlParameter ControlID="hfOrgUsrID" PropertyName="Value" DbType="Int32"
                                            Name="ORG_USR_ID" />
                                        <asp:Parameter Name="RULE_TYPE" DbType="String" DefaultValue="E" />
                                        <asp:Parameter Name="PROCESS_ORDER" DbType="Int16" DefaultValue="999" />
                                        <asp:Parameter Name="ORIGINATING_CLM_STA_ID" DbType="String" />
                                        <asp:ControlParameter ControlID="hfExcUsgGrpID" Name="GRP_ID" DbType="Int32" PropertyName="Value" />
                                    </InsertParameters>
                                    <UpdateParameters>
                                        <asp:Parameter Name="ORIGINATING_CLM_STA_ID" DbType="String" />
                                        <asp:Parameter Name="PROCESS_ORDER" DbType="Int16" DefaultValue="999" />
                                        <asp:ControlParameter ControlID="hfExcUsgGrpID" Name="GRP_ID" DbType="Int32" PropertyName="Value" />
                                    </UpdateParameters>
                                </asp:EntityDataSource>
                                <asp:SqlDataSource ID="sdsExcClmStatus" runat="server" ProviderName="System.Data.OracleClient"
                                    SelectCommand="SELECT 
                                                                 cs.clm_sta_id
                                                                ,cs.clm_sta_code        ExcClmStaCode
                                                        FROM 
                                                                claim_status cs 
                                                        WHERE 
                                                                cs.clm_sta_code in ( 'ADJUDICATE', 'REPRICE',  'AUDIT', 'ESTIMATE' ) 
                                                        ORDER BY
                                                                ExcClmStaCode "></asp:SqlDataSource>
                                <asp:EntityDataSource ID="edsExcluClmFrmTypes" runat="server" DefaultContainerName="AdmClaimsEntities"
                                    EnableFlattening="False" EntitySetName="CLAIM_FORM_TYPES" OrderBy="it.FRM_TYP_CODE">
                                </asp:EntityDataSource>
                                <asp:EntityDataSource ID="edsExcluPlnTypes" runat="server" DefaultContainerName="AdmClaimsEntities"
                                    EnableFlattening="False" EntitySetName="PLAN_TYPES" OrderBy="it.PLN_TYP_CODE">
                                </asp:EntityDataSource>
                                <asp:EntityDataSource ID="edsExcluPlnFudTypes" runat="server" DefaultContainerName="AdmClaimsEntities"
                                    EnableFlattening="False" EntitySetName="PLAN_FUNDING_TYPES" OrderBy="it.PLN_FND_TYP_CODE">
                                </asp:EntityDataSource>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
        </table>
        <UC:ucFindOrgainzationUsers ID="ucFindOrgainzationUsers" runat="server" />
        <table id="tb1UserComm" runat="server" width="100%" style="table-layout: fixed">
            <tr>
                <td>
                    <telerik:RadWindow ID="rwComments" runat="server" Title="User - Routing Rule Comments"
                        VisibleOnPageLoad="false" Behaviors="Move,close,Resize" VisibleStatusbar="false"
                        Modal="true" Width="600px" Height="400px" OnClientShow="rwComments_OnClientShow"
                        OnClientClose="rwComments_OnClientClose">
                        <ContentTemplate>
                            <table id="tb1Comments" runat="server">
                                <tr>
                                    <td>
                                        <asp:Label ID="lblRWComments" runat="server" Text="Comments"></asp:Label>
                                    </td>
                                </tr>
                                <tr>
                                    <td>
                                        <telerik:RadTextBox ID="rtbComments" runat="server" Width="550px" TextMode="MultiLine"
                                            Height="300px">
                                        </telerik:RadTextBox>
                                    </td>
                                </tr>
                            </table>
                        </ContentTemplate>
                    </telerik:RadWindow>
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
