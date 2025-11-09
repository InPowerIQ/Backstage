<%@ Page Language="VB" AutoEventWireup="false" CodeFile="CopyBulkIDCard.aspx.vb" Inherits="Groups_CopyBulkIDCard" %>

<!DOCTYPE html PUBLIC "//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
    <style type="text/css">
        .lblIdCardExists
        {
          font-weight :normal !important;              
        }
    </style>
</head>
<body>
    <form id="frmCopyIdCard" runat="server">
        <telerik:RadScriptManager ID="rsmCopyIdCard" runat="server" EnablePageMethods="true" AsyncPostBackTimeout="9000">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js" />
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js" />
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js" />
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpIdCard" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="rampIDCard" runat="server">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="btnFrontHidden">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="divImage" LoadingPanelID="ralpIdCard" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
                <telerik:AjaxSetting AjaxControlID="btnBackHidden">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="divImage" LoadingPanelID="ralpIdCard" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbCopyIdCard" runat="server">
            <script type="text/javascript" language="javascript">
                var alertFlag = 'YES';
                var copy = "";

                function pageLoad() {
                    $(document).ready(function () { $("input").attr("autocomplete", "off"); });
                    $find("<%= rcbSourceGroup.ClientID %>").get_inputDomElement().focus();
                    if ($find("<%=rgSourceIDCard.ClientID%>") != null) {
                        if ($telerik.findElement($find("<%=rgSourceIDCard.ClientID%>").get_element(), "lnkSourceShowFilter").innerHTML == "Hide Filter") {
                            $telerik.findElement($find("<%=rgSourceIDCard.ClientID%>").get_element(), "lnkSourceShowFilter").click();
                        }
                    }
                    if ($find("<%=rgDestIDCard.ClientID%>") != null) {
                        if ($telerik.findElement($find("<%=rgDestIDCard.ClientID%>").get_element(), "lnkDestShowFilter").innerHTML == "Hide Filter") {
                            $telerik.findElement($find("<%=rgDestIDCard.ClientID%>").get_element(), "lnkDestShowFilter").click();
                        }
                    }
                    if ($find("<%= rwImage.ClientID%>").isVisible()) {
                        BindSourceCards();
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
                    if (args.get_keyCode() == 13 || args.get_keyCode() == 10) {
                        args.set_cancel(true);
                    }
                }

                function Group_OnClientItemsRequesting(sender, args) {
                    args.get_context()["matchStr"] = sender.get_text();
                }

                function Group_OnClientItemsRequested(sender, args) {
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
                                    alert(sender.get_items().getItem(0).get_attributes().getAttribute("ErrMsg"));
                                    sender.get_items().clear();
                                    return false;
                                }
                            }
                        }
                    }
                }

                function Group_OnClientKeyPressing(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        if (args.get_domEvent().keyCode == "9" || args.get_domEvent().keyCode == "13") {
                            sender.set_value(sender.get_highlightedItem().get_value());
                        }
                    }
                }

                function rcbSourceGroup_OnClientDropDownClosed(sender, args) {
                    if (sender.get_value() == "") {
                        $find("<%= rtbName.ClientID %>").set_value("");
                        $find("<%= rtbDestName.ClientID%>").set_value("");
                        $find("<%= rcbDestinationGroup.ClientID %>").clearSelection();
                        $find("<%= rcbDestinationGroup.ClientID %>").clearItems();
                        $find("<%= rcbSourcePlans.ClientID %>").clearSelection();
                        $find("<%= rcbSourcePlans.ClientID %>").clearItems();
                        $find("<%= rcbDestPlans.ClientID %>").clearSelection();
                        $find("<%= rcbDestPlans.ClientID %>").clearItems();
                        $find("<%= rcbEmployee.ClientID %>").clearSelection();
                        $find("<%= rcbEmployee.ClientID %>").clearItems();
                        BindEmptyDestCards();
                        BindEmptySourceCards();
                    }
                }

                function rcbSourceGroup_OnClientSelectedIndexChanged(sender, args) {
                    if (sender.get_value() != "") {
                        $find("<%= rtbName.ClientID%>").set_value(sender.get_selectedItem().get_attributes().getAttribute("name"));
                        $find("<%= rcbDestinationGroup.ClientID%>").set_text(sender.get_selectedItem().get_attributes().getAttribute("grp_num"));
                        $find("<%= rcbDestinationGroup.ClientID%>").set_value($find("<%=rcbSourceGroup.ClientID%>").get_value());
                        $find("<%= rtbDestName.ClientID%>").set_value(sender.get_selectedItem().get_attributes().getAttribute("name"));
                        $find("<%= rcbSourcePlans.ClientID %>").clearSelection();
                        $find("<%= rcbSourcePlans.ClientID %>").clearItems();
                        $find("<%= rcbDestPlans.ClientID %>").clearSelection();
                        $find("<%= rcbDestPlans.ClientID %>").clearItems();
                        $find("<%= rcbEmployee.ClientID %>").clearSelection();
                        $find("<%= rcbEmployee.ClientID %>").clearItems();
                        BindEmptySourceCards();
                        BindEmptyDestCards();
                    }
                }

                function rcbSourcePlans_OnClientItemsRequesting(sender, args) {
                    args.get_context()["matchStr"] = sender.get_text();
                    args.get_context()["grp_id"] = $find("<% = rcbSourceGroup.ClientID%>").get_value();
                }

                function rcbSourcePlans_OnClientDropDownOpening(sender, args) {
                    if ($find("<%= rcbSourceGroup.ClientID %>").get_value() == "") {
                        alert("Please select the Source Group");
                        args.set_cancel(true);
                    }
                }

                function rcbSourcePlans_OnClientSelectedIndexChanged(sender, args) {
                    if (sender.get_value() != "") {
                        $find("<%= rcbEmployee.ClientID %>").clearItems();
                        $find("<%= rcbEmployee.ClientID %>").clearSelection();
                        $find("<%= rcbEmployee.ClientID %>").set_text("");
                        $find("<%= rcbEmployee.ClientID %>").set_value("");
                        BindEmptySourceCards();
                    }
                }

                function rcbSourcePlans_OnClientDropDownClosed(sender, args) {
                    if (sender.get_value() == "") {
                        $find("<%= rcbEmployee.ClientID %>").clearSelection();
                        $find("<%= rcbEmployee.ClientID %>").clearItems();
                        $find("<%= rcbEmployee.ClientID %>").set_text("");
                        $find("<%= rcbEmployee.ClientID %>").set_value("");
                        BindEmptyDestCards();
                        BindEmptySourceCards();
                    }
                }

                function rcbEmployee_OnClientDropDownClosed(sender, args) {
                    if (sender.get_value() == "") {
                        BindEmptyDestCards();
                        BindEmptySourceCards();
                    }
                }

                function rcbEmployee_OnClientDropDownOpening(sender, args) {
                    if ($find("<%= rcbSourcePlans.ClientID %>").get_value() == "") {
                        alert("Please select the Source Plan");
                        args.set_cancel(true);
                    }
                }

                function rcbEmployee_OnClientItemsRequesting(sender, args) {
                    args.get_context()["matchStr"] = sender.get_text();
                    args.get_context()["grp_id"] = $find("<% = rcbSourceGroup.ClientID%>").get_value();
                    args.get_context()["pln_id"] = $find("<%=rcbSourcePlans.ClientID%>").get_value();
                }

                function rcbEmployee_OnClientSelectedIndexChanged(sender, args) {
                    if (sender.get_value() != "") {
                        document.getElementById("<%= hfEmpGrpInsId.ClientID%>").value = sender.get_selectedItem().get_attributes().getAttribute("grp_ins_id");
                        BindSourceCards();
                    }
                }

                function BindSourceCards() {
                    var masterTableView = $find("<%= rgSourceIDCard.ClientID %>").get_masterTableView();
                    $find("<%=ralpIdCard.ClientID %>").show("<%=tblCopyIdCard.ClientID %>");
                    PageMethods.GetAttachments(document.getElementById("<%= hfEmpGrpInsId.ClientID%>").value, masterTableView.get_currentPageIndex(), masterTableView.get_pageSize(), masterTableView.get_sortExpressions().toString(), masterTableView.get_filterExpressions().toList(), GetAttachmentsSuccess, GetAttachmentsFailure);
                }

                function GetAttachmentsSuccess(result) {
                    var rgSourceIDCard = $find("<%= rgSourceIDCard.ClientID %>").get_masterTableView();
                    if (result.length > 0) {
                        if (result[0].ErrMsg == "SUCCESS") {
                            rgSourceIDCard.set_virtualItemCount(result[0].RowCount);
                            rgSourceIDCard.set_dataSource(result);
                            rgSourceIDCard.dataBind();
                            rgSourceIDCard_OnGridCreated($find("<%= rgSourceIDCard.ClientID %>"), '');
                            $find("<%= rgSourceIDCard.ClientID %>").get_masterTableView().clearSelectedItems();
                            if (rgSourceIDCard.get_selectedItems().length == 0) {
                                rgSourceIDCard.selectItem(rgSourceIDCard.get_dataItems()[0].get_element());
                            }
                            if (copy == "COPY" || ($find("<%= rcbDestPlans.ClientID %>").get_value() != "")) {
                                BindDestCards();
                                copy = "";
                            }
                        }
                        else {
                            alert(result[0].ErrMsg);
                        }
                    }
                    else {
                        BindEmptySourceCards();
                        BindDestCards();
                        $find("<%=ralpIdCard.ClientID %>").hide("<%=tblCopyIdCard.ClientID %>");
                        return false;
                    }
                    $find("<%=ralpIdCard.ClientID %>").hide("<%=tblCopyIdCard.ClientID %>");
                    return false;
                }

                function GetAttachmentsFailure(result) {
                    $find("<%=ralpIdCard.ClientID %>").hide("<%=tblCopyIdCard.ClientID %>");
                    alert(result.get_message());
                }

                function rgSourceIDCard_OnGridCreated(sender, args) {
                    var browserWinHeight = document.body.clientHeight;
                    var decidedHt;
                    if (typeof (window.innerWidth) == 'number' && window.navigator.appName.indexOf("Microsoft") == -1) {
                        //Non-IE                              
                        browserWinHeight = window.innerHeight;
                    }
                    else if (document.documentElement && (document.documentElement.clientWidth || document.documentElement.clientHeight)) {
                        //IE 6+ in 'standards compliant mode'
                        browserWinHeight = document.documentElement.clientHeight;
                    }
                    else if (document.body && (document.body.clientWidth || document.body.clientHeight)) {
                        //IE 4 compatible 
                        browserWinHeight = document.body.clientHeight;
                    }

                    if ($telerik.findElement($find("<%= rgSourceIDCard.ClientID%>").get_element(), "lnkSourceShowFilter").innerHTML == "Show Filter") {
                        decidedHt = browserWinHeight * 0.75;
                    }
                    else {
                        decidedHt = browserWinHeight - 36;
                        decidedHt = decidedHt * 0.69;
                    }
                    if (decidedHt < 50)
                        decidedHt = 50;

                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                    if (scrollArea != null) {
                        if (decidedHt > dataHeight) {
                            scrollArea.style.height = dataHeight + 20 + "px";
                            $find("<%=rgSourceIDCard.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                            $find("<%= rgSourceIDCard.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }
                        else {
                            scrollArea.style.height = decidedHt + "px";
                            $find("<%= rgSourceIDCard.ClientID %>").GridHeaderDiv.style.marginRight = "17px";
                            $find("<%= rgSourceIDCard.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }
                    }
                }

                function rgSourceIDCard_OnCommand(sender, args) {
                    args.set_cancel(true);
                    if (args.get_commandName() == "Filter" || args.get_commandName() == "Sort" || args.get_commandName() == "Page" || args.get_commandName() == "PageSize") {
                        if ($find("<%= rcbSourceGroup.ClientID %>").get_value() == "") {
                            BindEmptySourceCards();
                        }
                        else {
                            BindSourceCards();
                        }
                    }
                }

                function rgSourceIDCard_OnRowDataBound(sender, args) {
                    var lnkFrontImage = args.get_item().findElement("lnkFrontImage");
                    var lnkBackImage = args.get_item().findElement("lnkBackImage");
                    if (args.get_item().get_dataItem().id_card_front[0] != "") {        // To display link FRONT when the source employee have front image
                        if (args.get_item().get_dataItem().id_card_front.length > 0) {
                            if (lnkFrontImage != null) {
                                lnkFrontImage.style.display = "";
                            }
                        }
                    }
                    else {
                        lnkFrontImage.style.display = "none";
                    }
                    if (args.get_item().get_dataItem().id_card_back[0] != "") {         // To display link BACK when the source employee have back image
                        if (args.get_item().get_dataItem().id_card_back.length > 0) {
                            if (lnkBackImage != null) {
                                lnkBackImage.style.display = "";
                            }
                        }
                    }
                    else {
                        lnkBackImage.style.display = "none";
                    }
                }

                function rgSourceIDCard_OnRowSelected(sender, args) {
                    if ($find("<%=rgSourceIDCard.ClientID %>").get_masterTableView().get_selectedItems().length == 1) {
                        $find("<%=ralpIdCard.ClientID %>").show("<%=tblCopyIdCard.ClientID %>");
                        if ($find("<%= rcbDestPlans.ClientID%>").get_value() == "") {
                            $find("<%=ralpIdCard.ClientID %>").hide("<%=tblCopyIdCard.ClientID %>");
                            BindEmptyDestCards();
                        }
                        else {
                            BindDestCards();
                        }
                    }
                }

                function BindEmptySourceCards() {
                    var rgSourceIDCard = $find("<%= rgSourceIDCard.ClientID %>").get_masterTableView();
                    rgSourceIDCard.clearSelectedItems();
                    rgSourceIDCard.set_virtualItemCount(0);
                    rgSourceIDCard.set_dataSource(new Array());
                    rgSourceIDCard.dataBind();
                    rgSourceIDCard_OnGridCreated($find("<%= rgSourceIDCard.ClientID %>"), '');
                    return false;
                }

                function lnkSourceClearFilter_OnClientClick(sender) {
                    ClearSourceFilter();
                    return false;
                }

                function ClearSourceFilter() {
                    var rgSourceIDCard = $find("<%= rgSourceIDCard.ClientID %>");
                    var filterRow = $telerik.$(rgSourceIDCard.get_element()).find(".rgFilterRow");
                    $telerik.findElement(filterRow[0], "description").value = "";
                    rgSourceIDCard.get_masterTableView().get_filterExpressions().clear();
                    if ($find("<%= rcbSourceGroup.ClientID %>").get_value() != "") {
                        BindSourceCards();
                    }
                    else {
                        BindEmptySourceCards();
                        BindEmptyDestCards();
                    }
                    return false;
                }

                function lnkSourceShowFilter_OnClientClick(sender) {
                    if (sender.innerHTML == "Show Filter") {
                        if ($find("<%= rcbSourceGroup.ClientID %>").get_value() == "") {
                            alert("Please select the Source Group")
                        }
                        else {
                            $find("<%= rgSourceIDCard.ClientID %>").get_masterTableView().showFilterItem();
                            sender.innerHTML = "Hide Filter";
                            $telerik.findElement($find("<%= rgSourceIDCard.ClientID %>").get_element(), "lnkSourceClearFilter").style.display = "";
                        }
                    }
                    else {
                        $find("<%= rgSourceIDCard.ClientID %>").get_masterTableView().hideFilterItem();
                        sender.innerHTML = "Show Filter";
                        $telerik.findElement($find("<%= rgSourceIDCard.ClientID %>").get_element(), "lnkSourceClearFilter").style.display = "none";
                        ClearSourceFilter();
                    }
                    rgSourceIDCard_OnGridCreated($find("<%= rgSourceIDCard.ClientID %>"), '');
                    return false;
                }

                function imgSourceRefresh_OnClientClick(sender, args) {
                    if ($find("<%= rcbSourceGroup.ClientID %>").get_value() == "") {
                        alert("Please select the Source Group");
                    }
                    else if ($find("<%= rcbSourcePlans.ClientID %>").get_value() == "") {
                        alert("Please select the Source Plan");
                    }
                    else if ($find("<%= rcbEmployee.ClientID %>").get_value() == "") {
                        alert("Please select the Employee");
                    }
                    else {
                        BindSourceCards();
                    }
                    return false;
                }

                function rcbDestinationGroup_OnClientDropDownClosed(sender, args) {
                    if (sender.get_value() == "") {
                        $find("<%= rtbDestName.ClientID %>").set_value("");
                        $find("<%= rcbDestPlans.ClientID %>").clearSelection();
                        $find("<%= rcbDestPlans.ClientID %>").clearItems();
                        $find("<%= rcbDestPlans.ClientID %>").set_text("");
                        $find("<%= rcbDestPlans.ClientID %>").set_value("");
                        BindEmptyDestCards();
                    }
                }

                function rcbDestinationGroup_OnClientSelectedIndexChanged(sender, args) {
                    if (sender.get_value() != "") {
                        $find("<%= rtbDestName.ClientID%>").set_value(sender.get_selectedItem().get_attributes().getAttribute("name"));
                        $find("<%= rcbDestPlans.ClientID %>").clearSelection();
                        $find("<%= rcbDestPlans.ClientID %>").clearItems();
                        $find("<%= rcbDestPlans.ClientID %>").set_text("");
                        $find("<%= rcbDestPlans.ClientID %>").set_value("");
                        BindEmptyDestCards();
                    }
                }

                function rcbDestPlans_OnClientDropDownOpening(sender, args) {
                    if ($find("<%= rcbDestinationGroup.ClientID %>").get_value() == "") {
                        alert("Please select the Destination Group");
                        args.set_cancel(true);
                    }
                    else if ($find("<%= rcbEmployee.ClientID %>").get_value() == "") {
                        alert("Please select the Employee");
                        args.set_cancel(true);
                    }
                }

                function rcbDestPlans_OnClientItemsRequesting(sender, args) {
                    args.get_context()["matchStr"] = sender.get_text();
                    args.get_context()["grp_id"] = $find("<% = rcbDestinationGroup.ClientID%>").get_value();
                }

                function rcbDestPlans_OnClientSelectedIndexChanged(sender, args) {
                    if (sender.get_value() != "") {
                        $find("<%=ralpIdCard.ClientID %>").show("<%=tblCopyIdCard.ClientID %>");
                        if ($find("<%= rgSourceIDCard.ClientID%>").get_masterTableView().get_selectedItems().length == 0) {
                            BindEmptyDestCards();
                        }
                        else {
                            BindDestCards();
                        }
                    }
                }

                function rcbDestPlans_OnClientDropDownClosed(sender, args) {
                    if (sender.get_value() == "") {
                        BindEmptyDestCards();
                    }
                }

                function BindDestCards() {
                    var selectAttCount = $find("<%=rgSourceIDCard.ClientID%>").get_masterTableView().get_selectedItems().length;
                    var selAttachId = "";
                    var sourceMasterTableView = $find("<%= rgSourceIDCard.ClientID%>").get_masterTableView();
                    if (selectAttCount != 0) {
                        for (i = 0; i < selectAttCount; i++) {
                            if (selAttachId == "")
                                selAttachId = sourceMasterTableView.get_selectedItems()[i].getDataKeyValue("dig_id_card_txn_id");
                            else
                                selAttachId = selAttachId + "|" + sourceMasterTableView.get_selectedItems()[i].getDataKeyValue("dig_id_card_txn_id");
                        }
                    }
                    var masterTableView = $find("<%= rgDestIDCard.ClientID %>").get_masterTableView();
                    if (selAttachId != "") {
                        PageMethods.GetActivePlanEmployee($find("<%= rcbDestPlans.ClientID %>").get_value(), $find("<%= rcbDestinationGroup.ClientID %>").get_value(), document.getElementById("<%= hfEmpGrpInsId.ClientID%>").value, selAttachId, masterTableView.get_currentPageIndex()
                            , masterTableView.get_pageSize(), masterTableView.get_sortExpressions().toString(), masterTableView.get_filterExpressions().toList(), GetActivePlanEmployeeSuccess, GetActivePlanEmployeeFailure);
                    }
                    else {
                        BindEmptyDestCards();
                        $find("<%= rcbDestPlans.ClientID %>").clearSelection();
                    }
                }

                function GetActivePlanEmployeeSuccess(result) {
                    var rgDestIDCard = $find("<%= rgDestIDCard.ClientID %>").get_masterTableView();
                    if (result.length > 0) {
                        if (result[0].ErrMsg == "SUCCESS") {
                            rgDestIDCard.set_dataSource(result);
                            rgDestIDCard.clearSelectedItems();
                            rgDestIDCard.dataBind();
                            rgDestIDCard_OnGridCreated($find("<%= rgDestIDCard.ClientID %>"), '');
                            if (rgDestIDCard.get_selectedItems().length == 0) {
                                rgDestIDCard.selectItem(rgDestIDCard.get_dataItems()[0].get_element());
                            }
                        }
                        else {
                            alert(result[0].ErrMsg);
                        }
                    }
                    else {
                        BindEmptyDestCards();
                        $find("<%=ralpIdCard.ClientID %>").hide("<%=tblCopyIdCard.ClientID %>");
                        return false;
                    }
                    $find("<%=ralpIdCard.ClientID %>").hide("<%=tblCopyIdCard.ClientID %>");
                    return false;
                }

                function GetActivePlanEmployeeFailure(result) {
                    $find("<%=ralpIdCard.ClientID %>").hide("<%=tblCopyIdCard.ClientID %>");
                    alert(result.get_message());
                }

                function rgDestIDCard_OnGridCreated(sender, args) {
                    var browserWinHeight = document.body.clientHeight;
                    var decidedHt;
                    if (typeof (window.innerWidth) == 'number' && window.navigator.appName.indexOf("Microsoft") == -1) {
                        //Non-IE                              
                        browserWinHeight = window.innerHeight;
                    }
                    else if (document.documentElement && (document.documentElement.clientWidth || document.documentElement.clientHeight)) {
                        //IE 6+ in 'standards compliant mode'
                        browserWinHeight = document.documentElement.clientHeight;
                    }
                    else if (document.body && (document.body.clientWidth || document.body.clientHeight)) {
                        //IE 4 compatible 
                        browserWinHeight = document.body.clientHeight;
                    }

                    if ($telerik.findElement($find("<%= rgDestIDCard.ClientID%>").get_element(), "lnkDestShowFilter").innerHTML == "Show Filter") {
                        decidedHt = browserWinHeight * 0.75;
                    }
                    else {
                        decidedHt = browserWinHeight - 36;
                        decidedHt = decidedHt * 0.69;
                    }
                    if (decidedHt < 50)
                        decidedHt = 50;

                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                    if (scrollArea != null) {
                        if (decidedHt > dataHeight) {
                            scrollArea.style.height = dataHeight + 20 + "px";
                            $find("<%= rgDestIDCard.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                            $find("<%= rgDestIDCard.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }
                        else {
                            scrollArea.style.height = decidedHt + "px";
                            $find("<%= rgDestIDCard.ClientID %>").GridHeaderDiv.style.marginRight = "17px";
                            $find("<%= rgDestIDCard.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }
                    }
                }

                function rgDestIDCard_OnCommand(sender, args) {
                    args.set_cancel(true);
                    if (args.get_commandName() == "Filter" || args.get_commandName() == "Sort" || args.get_commandName() == "Page" || args.get_commandName() == "PageSize") {
                        BindDestCards();
                    }
                }

                function rgDestIDCard_OnRowDataBound(sender, args) {
                    var lblIdCardExists = args.get_item().findElement("lblIdCardExists");
                    if (args.get_item().get_dataItem().id_card_exists.split("|")[0] == "BOTH") {   // If the destination employee has both front and back images, link FOUND will be visible. 
                        lblIdCardExists.style.display = "";
                    }
                    else {
                        lblIdCardExists.style.display = "none";
                    }
                }

                function BindEmptyDestCards() {
                    var rgDestIDCard = $find("<%= rgDestIDCard.ClientID %>").get_masterTableView();
                    rgDestIDCard.clearSelectedItems();
                    rgDestIDCard.set_virtualItemCount(0);
                    rgDestIDCard.set_dataSource(new Array());
                    rgDestIDCard.dataBind();
                    rgDestIDCard_OnGridCreated($find("<%= rgDestIDCard.ClientID %>"), '');
                    return false;
                }

                function lnkDestClearFilter_OnClientClick(sender) {
                    ClearDestFilter();
                    return false;
                }

                function ClearDestFilter() {
                    var rgDestIDCard = $find("<%= rgDestIDCard.ClientID %>");
                    var filterRow = $telerik.$(rgDestIDCard.get_element()).find(".rgFilterRow");
                    $telerik.findElement(filterRow[0], "last_name").value = "";
                    $telerik.findElement(filterRow[0], "first_name").value = "";
                    rgDestIDCard.get_masterTableView().get_filterExpressions().clear();
                    if ($find("<%= rcbSourceGroup.ClientID %>").get_value() != "") {
                        BindDestCards();
                    }
                    else {
                        BindEmptyDestCards();
                    }
                }

                function lnkDestShowFilter_OnClientClick(sender) {
                    if (sender.innerHTML == "Show Filter") {
                        if ($find("<%= rcbSourceGroup.ClientID %>").get_value() == "") {
                            alert("Please select the Source Group");
                        }
                        else {
                            $find("<%= rgDestIDCard.ClientID %>").get_masterTableView().showFilterItem();
                            sender.innerHTML = "Hide Filter";
                            $telerik.findElement($find("<%= rgDestIDCard.ClientID %>").get_element(), "lnkDestClearFilter").style.display = "";
                            rgDestIDCard_OnGridCreated($find("<%= rgDestIDCard.ClientID %>"), '');
                        }
                    }
                    else {
                        $find("<%= rgDestIDCard.ClientID %>").get_masterTableView().hideFilterItem();
                        sender.innerHTML = "Show Filter";
                        $telerik.findElement($find("<%= rgDestIDCard.ClientID %>").get_element(), "lnkDestClearFilter").style.display = "none";
                        ClearDestFilter();
                    }
                    rgDestIDCard_OnGridCreated($find("<%= rgDestIDCard.ClientID %>"), '');
                    return false;
                }

                function imgDestRefresh_OnClientClick(sender) {
                    if ($find("<%= rcbSourceGroup.ClientID %>").get_value() == "") {
                        alert("Please select the Source Group");
                    }
                    else {                        
                        BindDestCards();                        
                    }
                    return false;
                }

                function lnkFrontImage_OnClientClick(sender) {
                    var rgSourceIDCard = $find("<%= rgSourceIDCard.ClientID%>").get_masterTableView();
                    var rowindex = sender.parentElement.parentElement.rowIndex - 1;
                    rgSourceIDCard.clearSelectedItems();
                    rgSourceIDCard.get_dataItems()[rowindex].set_selected(true);
                    document.getElementById("<%= hfSelectedIdCard.ClientID%>").value = rgSourceIDCard.get_selectedItems()[0].getDataKeyValue("dig_id_card_txn_id");
                    $find("<%= rwImage.ClientID%>").show();
                    $find("<%=rwImage.ClientID%>").set_title("Attachment for " + rgSourceIDCard.get_selectedItems()[0].getDataKeyValue("description") + " - Front");
                    document.getElementById("<%=btnFrontHidden.ClientID%>").click();
                    return false;
                }

                function lnkBackImage_OnClientClick(sender) {
                    var rgSourceIDCard = $find("<%= rgSourceIDCard.ClientID%>").get_masterTableView();
                    var rowindex = sender.parentElement.parentElement.rowIndex - 1;
                    rgSourceIDCard.clearSelectedItems();
                    rgSourceIDCard.get_dataItems()[rowindex].set_selected(true);
                    document.getElementById("<%= hfSelectedIdCard.ClientID%>").value = rgSourceIDCard.get_selectedItems()[0].getDataKeyValue("dig_id_card_txn_id");
                    $find("<%= rwImage.ClientID%>").show();
                    $find("<%=rwImage.ClientID%>").set_title("Attachment for " + rgSourceIDCard.get_selectedItems()[0].getDataKeyValue("description") + " - Back");
                    document.getElementById("<%=btnBackHidden.ClientID%>").click();
                    return false;
                }

                function rbCopy_OnClientClicking(sender, args) {
                    var selectAttCount = $find("<%=rgSourceIDCard.ClientID%>").get_masterTableView().get_selectedItems().length;
                    var selectEmpCount = $find("<%=rgDestIDCard.ClientID%>").get_masterTableView().get_selectedItems().length;
                    if ($find("<%=rcbSourceGroup.ClientID %>").get_value() == "") {
                        alert("Please select Source Group");
                        args.set_cancel(true);
                    }
                    else if ($find("<%= rcbDestinationGroup.ClientID %>").get_value() == "") {
                        alert("Please select Destination group");
                        args.set_cancel(true);
                    }
                    else if ($find("<%= rcbSourcePlans.ClientID %>").get_value() == "") {
                        alert("Please select Source Plan");
                        args.set_cancel(true);
                    }
                    else if ($find("<%= rcbEmployee.ClientID %>").get_value() == "") {
                        alert("Please select Employee");
                        args.set_cancel(true);
                    }
                    else if ($find("<%= rcbDestPlans.ClientID %>").get_value() == "") {
                        alert("Please select Destination Plan");
                        args.set_cancel(true);
                    }
                    else if (selectAttCount == 0) {
                        alert("Please select the Attachment");
                        args.set_cancel(true);
                    }
                    else if (selectEmpCount == 0) {
                        alert("Please select Employee to copy the attachment");
                        args.set_cancel(true);
                    }
                }

                function rbCopy_OnClientClicked(sender, args) {
                    var selectAttCount = $find("<%=rgSourceIDCard.ClientID%>").get_masterTableView().get_selectedItems().length;
                    var selectEmpCount = $find("<%=rgDestIDCard.ClientID%>").get_masterTableView().get_selectedItems().length;
                    var selAttachId = "";
                    var DestGrpInsId = "";
                    var sourceMasterTableView = $find("<%= rgSourceIDCard.ClientID%>").get_masterTableView();
                    var destMasterTableView = $find("<%= rgDestIDCard.ClientID%>").get_masterTableView();

                    if (selectAttCount != 0) {
                        if (confirm("Selected Attachment from " + $find("<%= rcbSourcePlans.ClientID%>").get_text("description") + " for " + $find("<%= rcbEmployee.ClientID %>").get_text("name") + " will be copied to " + $find("<%= rcbDestPlans.ClientID%>").get_text("description") + ". After copying, it can not be reverted. Do you want to continue?")) {
                            $find("<%= ralpIdCard.ClientID %>").show("<%= tblCopyIdCard.ClientID %>");
                            for (i = 0; i < selectAttCount; i++) {                      // For Multiple Attachment Count
                                if (selAttachId == "")
                                    selAttachId = sourceMasterTableView.get_selectedItems()[i].getDataKeyValue("dig_id_card_txn_id");
                                else
                                    selAttachId = selAttachId + "," + sourceMasterTableView.get_selectedItems()[i].getDataKeyValue("dig_id_card_txn_id");
                            }
                            for (i = 0; i < selectEmpCount; i++) {                     // For Multiple Employee GrpInsId
                                if (DestGrpInsId == "")
                                    DestGrpInsId = destMasterTableView.get_selectedItems()[i].getDataKeyValue("grp_ins_id");
                                else
                                    DestGrpInsId = DestGrpInsId + "," + destMasterTableView.get_selectedItems()[i].getDataKeyValue("grp_ins_id");
                            }
                            PageMethods.CopyCardsButton(selAttachId, DestGrpInsId, $find("<%= rcbDestPlans.ClientID %>").get_value(), CopyCardsButtonSuccess, CopyCardsButtonFailure);
                        }
                    }
                }

                function CopyCardsButtonSuccess(result) {
                    if (result.split("|")[0] == "SUCCESS") {
                        alert("Attachment Copied Successfully");
                        copy = "COPY"
                        $find("<%= rgSourceIDCard.ClientID %>").get_masterTableView().clearSelectedItems();
                        $find("<%= rgDestIDCard.ClientID %>").get_masterTableView().clearSelectedItems();
                        BindSourceCards();
                    }
                    else {
                        $find("<%= ralpIdCard.ClientID %>").hide("<%= tblCopyIdCard.ClientID %>");
                        alert(result.split("|")[1]);
                    }
                    $find("<%= ralpIdCard.ClientID %>").hide("<%= tblCopyIdCard.ClientID %>");
                }

                function CopyCardsButtonFailure(result) {
                    $find("<%= ralpIdCard.ClientID %>").hide("<%= tblCopyIdCard.ClientID %>");
                    alert(result.get_message());
                }

            </script>
        </telerik:RadScriptBlock>
        <div>
            <table id="tblCopyIdCard" runat="server" width="100%" style="table-layout: fixed">
                <tr>
                    <td valign="middle" style="white-space: nowrap; width: 80px">
                        <asp:Label ID="lblSourceGroup" runat="server" Text="Source Group"></asp:Label>
                    </td>
                    <td width="280px">
                        <telerik:RadComboBox ID="rcbSourceGroup" runat="server" Width="170px" DropDownWidth="380px"
                            TabIndex="1" MarkFirstMatch="true" EnableLoadOnDemand="true" EmptyMessage="" ChangeTextOnKeyBoardNavigation="true"
                            AutoPostBack="false" DataTextField="grp_num" DataValueField="grp_id" AppendDataBoundItems="true" HighlightTemplatedItems="true"
                            Filter="StartsWith" OnClientItemsRequesting="Group_OnClientItemsRequesting" OnClientDropDownClosed="rcbSourceGroup_OnClientDropDownClosed"
                            OnClientItemsRequested="Group_OnClientItemsRequested" OnClientKeyPressing="Group_OnClientKeyPressing"
                            OnClientSelectedIndexChanged="rcbSourceGroup_OnClientSelectedIndexChanged">
                            <HeaderTemplate>
                                <table>
                                    <tr>
                                        <td align="left" style="width: 80px">
                                            <asp:Label ID="lblGrpNum" runat="server" Text="Group Num"></asp:Label>
                                        </td>
                                        <td align="left">
                                            <asp:Label ID="lblName" runat="server" Text="Name"></asp:Label>
                                        </td>
                                    </tr>
                                </table>
                            </HeaderTemplate>
                            <ClientItemTemplate>
                                        <table>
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
                            <WebServiceSettings Path="CopyBulkIDCard.aspx" Method="GetSourceGroup">
                            </WebServiceSettings>
                        </telerik:RadComboBox>
                    </td>
                    <td style="width: 60px; white-space: nowrap" valign="middle">
                        <asp:Label ID="lblName" runat="server" Text="Name"></asp:Label>
                    </td>
                    <td style="width: 320px">
                        <telerik:RadTextBox ID="rtbName" runat="server" ReadOnly="true" Width="290px"
                            ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                        </telerik:RadTextBox>
                    </td>
                    <td valign="middle" style="width: 110px; white-space: nowrap">
                        <asp:Label ID="lblDestGroup" runat="server" Text="Destination Group"></asp:Label>
                    </td>
                    <td width="280px">
                        <telerik:RadComboBox ID="rcbDestinationGroup" runat="server" Width="170px" ChangeTextOnKeyBoardNavigation="true"
                            AutoPostBack="false" Filter="StartsWith" DropDownWidth="400px" TabIndex="4" MarkFirstMatch="true" EnableLoadOnDemand="true"
                            EmptyMessage="" DataTextField="grp_num" DataValueField="grp_id" AppendDataBoundItems="true" HighlightTemplatedItems="true"
                            OnClientItemsRequesting="Group_OnClientItemsRequesting" OnClientDropDownClosed="rcbDestinationGroup_OnClientDropDownClosed"
                            OnClientItemsRequested="Group_OnClientItemsRequested" OnClientKeyPressing="Group_OnClientKeyPressing"
                            OnClientSelectedIndexChanged="rcbDestinationGroup_OnClientSelectedIndexChanged">
                            <HeaderTemplate>
                                <table>
                                    <tr>
                                        <td align="left" style="width: 80px">
                                            <asp:Label ID="lblDestGrpNum" runat="server" Text="Group Num"></asp:Label>
                                        </td>
                                        <td align="left">
                                            <asp:Label ID="lblDestName" runat="server" Text="Name"></asp:Label>
                                        </td>
                                    </tr>
                                </table>
                            </HeaderTemplate>
                            <ClientItemTemplate>
                                        <table>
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
                            <WebServiceSettings Path="CopyBulkIDCard.aspx" Method="GetSourceGroup">
                            </WebServiceSettings>
                        </telerik:RadComboBox>
                    </td>
                    <td style="width: 50px; white-space: nowrap" valign="middle">
                        <asp:Label ID="lblDestName" runat="server" Text="Name"></asp:Label>
                    </td>
                    <td>
                        <telerik:RadTextBox ID="rtbDestName" runat="server" ReadOnly="true" Width="300px"
                            ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                        </telerik:RadTextBox>
                    </td>
                </tr>
                <tr>
                    <td valign="middle" style="white-space: nowrap">
                        <asp:Label ID="lblPlan" runat="server" Text="Source Plan"></asp:Label>
                    </td>
                    <td width="280px">
                        <telerik:RadComboBox ID="rcbSourcePlans" runat="server" Width="270px" DropDownWidth="470px" HighlightTemplatedItems="true" Filter="StartsWith"
                            TabIndex="2" MarkFirstMatch="true" EmptyMessage="" ChangeTextOnKeyBoardNavigation="true" EnableLoadOnDemand="true"
                            AutoPostBack="false" DataTextField="description" DataValueField="pln_id" AppendDataBoundItems="true" OnClientItemsRequested="Group_OnClientItemsRequested"
                            OnClientKeyPressing="Group_OnClientKeyPressing" OnClientItemsRequesting="rcbSourcePlans_OnClientItemsRequesting" OnClientSelectedIndexChanged="rcbSourcePlans_OnClientSelectedIndexChanged"
                            OnClientDropDownOpening="rcbSourcePlans_OnClientDropDownOpening" OnClientDropDownClosed="rcbSourcePlans_OnClientDropDownClosed">
                            <HeaderTemplate>
                                <table>
                                    <tr>
                                        <td align="left" style="width: 80px;">
                                            <asp:Label ID="lblPlanNum" runat="server" Text="Plan Num">
                                            </asp:Label>
                                        </td>
                                        <td align="left" style="width: 220px;">
                                            <asp:Label ID="lblDescription" runat="server" Text="Description">
                                            </asp:Label>
                                        </td>
                                        <td align="left" style="width: 80px;">
                                            <asp:Label ID="lblEffDate" runat="server" Text="Eff Date">
                                            </asp:Label>
                                        </td>
                                        <td align="left" style="width: 80px;">
                                            <asp:Label ID="lblTermDate" runat="server" Text="Term Date">
                                            </asp:Label>
                                        </td>
                                    </tr>
                                </table>
                            </HeaderTemplate>
                            <ClientItemTemplate>
                                        <table>
                                            <tr>
                                                <td align="left" style="width: 80px;">
                                                    #= Attributes.pln_num #
                                                </td>
                                                <td align="left" style="width: 220px;" >
                                                    #= Text #     
                                                </td>
                                                <td align="left" style="width: 80px;">
                                                    #= Attributes.effective_date #
                                                </td>
                                                <td align="left" style="width: 80px;">
                                                    #= Attributes.termination_date #
                                                </td>
                                            </tr>
                                        </table>
                            </ClientItemTemplate>
                            <WebServiceSettings Path="CopyBulkIDCard.aspx" Method="GetPlans">
                            </WebServiceSettings>
                        </telerik:RadComboBox>
                    </td>
                    <td style="white-space: nowrap" valign="middle">
                        <asp:Label ID="lblEmployee" runat="server" Text="Employee"></asp:Label>
                    </td>
                    <td>
                        <telerik:RadComboBox ID="rcbEmployee" runat="server" Width="290px" DropDownWidth="300px"
                            TabIndex="3" MarkFirstMatch="true" EnableLoadOnDemand="true" EmptyMessage="" ChangeTextOnKeyBoardNavigation="true"
                            AutoPostBack="false" DataTextField="name" DataValueField="grp_ins_id" AppendDataBoundItems="true" HighlightTemplatedItems="true"
                            OnClientKeyPressing="Group_OnClientKeyPressing" Filter="StartsWith" OnClientItemsRequested="Group_OnClientItemsRequested"
                            OnClientItemsRequesting="rcbEmployee_OnClientItemsRequesting" OnClientSelectedIndexChanged="rcbEmployee_OnClientSelectedIndexChanged"
                            OnClientDropDownOpening="rcbEmployee_OnClientDropDownOpening" OnClientDropDownClosed="rcbEmployee_OnClientDropDownClosed">
                            <WebServiceSettings Path="CopyBulkIDCard.aspx" Method="GetEmployees">
                            </WebServiceSettings>
                        </telerik:RadComboBox>
                    </td>
                    <td valign="middle" style="white-space: nowrap">
                        <asp:Label ID="lblDesPlan" runat="server" Text="Destination Plan"></asp:Label>
                    </td>
                    <td>
                        <telerik:RadComboBox ID="rcbDestPlans" runat="server" Width="270px" DropDownWidth="400px" HighlightTemplatedItems="true" Filter="StartsWith"
                            TabIndex="5" MarkFirstMatch="true" EmptyMessage="" ChangeTextOnKeyBoardNavigation="true" EnableLoadOnDemand="true"
                            AutoPostBack="false" DataTextField="description" DataValueField="pln_id" AppendDataBoundItems="true" OnClientItemsRequested="Group_OnClientItemsRequested"
                            OnClientKeyPressing="Group_OnClientKeyPressing" OnClientItemsRequesting="rcbDestPlans_OnClientItemsRequesting" OnClientDropDownClosed="rcbDestPlans_OnClientDropDownClosed"
                            OnClientSelectedIndexChanged="rcbDestPlans_OnClientSelectedIndexChanged" OnClientDropDownOpening="rcbDestPlans_OnClientDropDownOpening">
                            <HeaderTemplate>
                                <table>
                                    <tr>
                                        <td align="left" style="width: 80px;">
                                            <asp:Label ID="lblDestPlanNum" runat="server" Text="Plan Num">
                                            </asp:Label>
                                        </td>
                                        <td align="left">
                                            <asp:Label ID="lblDestDescription" runat="server" Text="Description">
                                            </asp:Label>
                                        </td>
                                    </tr>
                                </table>
                            </HeaderTemplate>
                            <ClientItemTemplate>
                                <table>
                                      <tr>
                                            <td align="left" style="width: 80px;">
                                                #= Attributes.pln_num #
                                              </td>
                                              <td align="left" >
                                                    #= Text #     
                                              </td>
                                      </tr>
                                 </table>
                            </ClientItemTemplate>
                            <WebServiceSettings Path="CopyBulkIDCard.aspx" Method="GetPlans">
                            </WebServiceSettings>
                        </telerik:RadComboBox>
                    </td>
                </tr>
                <tr></tr>
                <tr></tr>
                <tr>
                    <td valign="top" colspan="4">
                        <telerik:RadGrid ID="rgSourceIDCard" runat="server" AllowPaging="true" AllowSorting="true" Width="720px" PagerStyle-AlwaysVisible="true"
                            AllowFilteringByColumn="true" AutoGenerateColumns="false" AllowCustomPaging="True" PageSize="100"
                            AllowMultiRowSelection="true">
                            <ClientSettings EnablePostBackOnRowClick="false">
                                <ClientEvents OnGridCreated="rgSourceIDCard_OnGridCreated" OnCommand="rgSourceIDCard_OnCommand" OnRowDataBound="rgSourceIDCard_OnRowDataBound"
                                    OnRowSelected="rgSourceIDCard_OnRowSelected" />
                                <Scrolling AllowScroll="True" UseStaticHeaders="True" />
                                <Selecting AllowRowSelect="true" />
                            </ClientSettings>
                            <GroupingSettings CaseSensitive="false" />
                            <MasterTableView AllowMultiColumnSorting="true" CommandItemDisplay="Top" ItemStyle-VerticalAlign="Top"
                                ClientDataKeyNames="dig_id_card_txn_id, description, id_card_front, id_card_back, grp_ins_id, pln_typ_id">
                                <NoRecordsTemplate>
                                    No records to display
                                </NoRecordsTemplate>
                                <CommandItemTemplate>
                                    <table id="tblIDCard" runat="server">
                                        <tr>
                                            <td style="width: 600px">
                                                <asp:Label runat="server" ID="Custom" Text="Attachments"></asp:Label>
                                            </td>
                                            <td align="right" width="90px" style="white-space: nowrap;">
                                                <asp:LinkButton ID="lnkSourceClearFilter" runat="server" Text="Clear Filter" ToolTip="ClearFilter"
                                                    CommandName="ClearFilter" OnClientClick="return lnkSourceClearFilter_OnClientClick(this);">
                                                </asp:LinkButton>
                                            </td>
                                            <td align="right" width="63px" style="white-space: nowrap;">
                                                <asp:LinkButton ID="lnkSourceShowFilter" runat="server" Text="Hide Filter" CommandName="ShowFilter"
                                                    OnClientClick="return lnkSourceShowFilter_OnClientClick(this);">
                                                </asp:LinkButton>
                                            </td>
                                            <td align="right" style="white-space: nowrap;" width="20px">
                                                <asp:ImageButton ID="imgSourceRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                    Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" OnClientClick="return imgSourceRefresh_OnClientClick(this);" />
                                            </td>
                                        </tr>
                                    </table>
                                </CommandItemTemplate>
                                <Columns>
                                    <telerik:GridClientSelectColumn UniqueName="Sel" HeaderStyle-HorizontalAlign="Center" ItemStyle-Width="60px"
                                        ItemStyle-HorizontalAlign="Center" HeaderStyle-Width="60px" ItemStyle-VerticalAlign="Top">
                                    </telerik:GridClientSelectColumn>
                                    <telerik:GridBoundColumn DataField="description" FilterControlAltText="description" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith"
                                        HeaderText="Attachments" FilterControlWidth="430px" SortExpression="description" UniqueName="description">
                                        <HeaderStyle Width="430px" HorizontalAlign="Center" Font-Bold="True" Wrap="false" />
                                        <ItemStyle Width="430px" HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridTemplateColumn DataField="id_card_front" UniqueName="id_card_front" AllowFiltering="false" AllowSorting="true">
                                        <ItemTemplate>
                                            <asp:LinkButton ID="lnkFrontImage" runat="server" ForeColor="Blue" Text="Front" OnClientClick="return lnkFrontImage_OnClientClick(this);"></asp:LinkButton>
                                        </ItemTemplate>
                                        <HeaderStyle Width="55px"></HeaderStyle>
                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Center"></ItemStyle>
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="id_card_back" UniqueName="id_card_back" AllowFiltering="false" AllowSorting="true">
                                        <ItemTemplate>
                                            <asp:LinkButton ID="lnkBackImage" runat="server" ForeColor="Blue" Text="Back" OnClientClick="return lnkBackImage_OnClientClick(this);"></asp:LinkButton>
                                        </ItemTemplate>
                                        <HeaderStyle Width="55px"></HeaderStyle>
                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Center"></ItemStyle>
                                    </telerik:GridTemplateColumn>
                                </Columns>
                            </MasterTableView>
                        </telerik:RadGrid>
                    </td>
                    <td colspan="4" valign="top">
                        <telerik:RadGrid ID="rgDestIDCard" runat="server" AllowPaging="true" AllowSorting="true" PageSize="100" AllowFilteringByColumn="true" AutoGenerateColumns="false"
                            AllowCustomPaging="True" PagerStyle-AlwaysVisible="true" AllowMultiRowSelection="true">
                            <ClientSettings EnablePostBackOnRowClick="false">
                                <ClientEvents OnGridCreated="rgDestIDCard_OnGridCreated" OnCommand="rgDestIDCard_OnCommand" OnRowDataBound="rgDestIDCard_OnRowDataBound" />
                                <Scrolling AllowScroll="True" UseStaticHeaders="True" />
                                <Selecting AllowRowSelect="true" />
                            </ClientSettings>
                            <GroupingSettings CaseSensitive="false" />
                            <MasterTableView AllowMultiColumnSorting="true" CommandItemDisplay="Top" ItemStyle-VerticalAlign="Top" ClientDataKeyNames="grp_ins_id,id_card_exists, first_name, last_name">
                                <NoRecordsTemplate>
                                    No records to display
                                </NoRecordsTemplate>
                                <CommandItemTemplate>
                                    <table id="tblIDCard" runat="server">
                                        <tr>
                                            <td style="width: 650px">
                                                <asp:Label runat="server" ID="lblDestEmployee" Text="Employee Name"></asp:Label>
                                            </td>
                                            <td align="right" width="90px" style="white-space: nowrap;">
                                                <asp:LinkButton ID="lnkDestClearFilter" runat="server" Text="Clear Filter" ToolTip="ClearFilter"
                                                    CommandName="ClearFilter" OnClientClick="return lnkDestClearFilter_OnClientClick(this);">
                                                </asp:LinkButton>
                                            </td>
                                            <td align="right" width="63px" style="white-space: nowrap;">
                                                <asp:LinkButton ID="lnkDestShowFilter" runat="server" Text="Hide Filter" CommandName="ShowFilter"
                                                    OnClientClick="return lnkDestShowFilter_OnClientClick(this);">
                                                </asp:LinkButton>
                                            </td>
                                            <td align="right" style="white-space: nowrap;" width="20px">
                                                <asp:ImageButton ID="imgDestRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                    Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" OnClientClick="return imgDestRefresh_OnClientClick(this);" />
                                            </td>
                                        </tr>
                                    </table>
                                </CommandItemTemplate>
                                <Columns>
                                    <telerik:GridClientSelectColumn UniqueName="Sel" HeaderStyle-HorizontalAlign="Center" ItemStyle-Width="60px"
                                        ItemStyle-HorizontalAlign="Center" HeaderStyle-Width="60px" ItemStyle-VerticalAlign="Top">
                                    </telerik:GridClientSelectColumn>
                                    <telerik:GridBoundColumn DataField="first_name" FilterControlAltText="Filter first_name column" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith"
                                        HeaderText="First Name" FilterControlWidth="190px" SortExpression="first_name" UniqueName="first_name" AllowSorting="true" AllowFiltering="true">
                                        <HeaderStyle Width="220px" HorizontalAlign="Center" Font-Bold="True" Wrap="false" />
                                        <ItemStyle Width="220px" HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn DataField="last_name" FilterControlAltText="Filter last_name column" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith"
                                        HeaderText="Last Name" FilterControlWidth="190px" SortExpression="last_name" UniqueName="last_name" AllowSorting="true" AllowFiltering="true">
                                        <HeaderStyle Width="220px" HorizontalAlign="Center" Font-Bold="True" Wrap="false" />
                                        <ItemStyle Width="220px" HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridTemplateColumn DataField="id_card_exists" UniqueName="id_card_exists" AllowFiltering="false" AllowSorting="true">
                                        <ItemTemplate>
                                            <asp:Label ID="lblIdCardExists" runat="server" ForeColor="Blue" Text="Found" CssClass="lblIdCardExists"></asp:Label>                                            
                                        </ItemTemplate>
                                        <HeaderStyle Width="55px"></HeaderStyle>
                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" Font-Bold="false"></ItemStyle>
                                    </telerik:GridTemplateColumn>
                                </Columns>
                            </MasterTableView>
                        </telerik:RadGrid>
                    </td>
                </tr>
                <tr style="padding-left: 10px;" align="right">
                    <td colspan="8">
                        <telerik:RadButton ID="rbCopy" runat="server" Text="Copy" AutoPostBack="false" Width="60px" TabIndex="6" OnClientClicked="rbCopy_OnClientClicked" OnClientClicking="rbCopy_OnClientClicking">
                        </telerik:RadButton>
                    </td>
                </tr>
            </table>
            <table>
                <tr>
                    <td>
                        <telerik:RadWindow ID="rwImage" runat="server" Modal="true" VisibleStatusbar="false" AutoSize="true"
                            KeepInScreenBounds="true" Behaviors="Move,close" Width="500">
                            <ContentTemplate>
                                <div id="divImage" runat="server">
                                    <telerik:RadBinaryImage ID="rbiImage" runat="server" Height="250" Width="400" AutoAdjustImageControlSize="false" />
                                </div>
                            </ContentTemplate>
                        </telerik:RadWindow>
                    </td>
                </tr>
                <tr>
                    <td>
                        <asp:HiddenField ID="hfEmpGrpInsId" runat="server" />
                        <asp:HiddenField ID="hfSelectedIdCard" runat="server" />
                    </td>
                </tr>
            </table>
            <asp:Button ID="btnFrontHidden" runat="server" Style="display: none" />
            <asp:Button ID="btnBackHidden" runat="server" Style="display: none" />
        </div>
    </form>
</body>
</html>
