<%@ Page Language="VB" AutoEventWireup="false" CodeFile="SetupCampGroup.aspx.vb"
    Inherits="ADS_SetupCampGroup" %>

<%@ Register Src="~/Tools/ucGroupForGrid.ascx" TagName="ucGroupForGrid" TagPrefix="UC" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head id="Head1" runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
    <style type="text/css">
        .RadButton_WebBlue .rbDecorated
        {
            width: 60px;
            padding-left: 0px;
            padding-right: 0px;
        }
    </style>
</head>
<body>
    <form id="form1" runat="server">
    <telerik:RadScriptManager ID="rsmSetupCampGroup" runat="server" EnablePageMethods="true">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
            </asp:ScriptReference>
        </Scripts>
    </telerik:RadScriptManager>
    <div>
        <telerik:RadAjaxLoadingPanel ID="ralpSetupCampGroup" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadScriptBlock ID="rsbSetupCampGroup" runat="server">
            <script type="text/javascript" language="javascript">

                function pageLoad() {
                    BindCampEmptyGrid();
                    BindCopyFormEmptyGrid();
                    $find("<%= rgCamp.ClientID%>").get_masterTableView().hideFilterItem();
                    $telerik.findElement($find("<%= rgCamp.ClientID%>").get_element(), "lnkCampClearFilter").style.display = "none";
                    $telerik.findElement($find("<%= rgCamp.ClientID%>").get_element(), "lnkCampShowHideFilter").innerHTML = "Show Filter";
                    $find("<%= rgCopyForm.ClientID%>").get_masterTableView().hideFilterItem();
                    $telerik.findElement($find("<%= rgCopyForm.ClientID%>").get_element(), "lnkCopyFormClearFilter").style.display = "none";
                    $telerik.findElement($find("<%= rgCopyForm.ClientID%>").get_element(), "lnkCopyFormShowHideFilter").innerHTML = "Show Filter";
                    $(document).ready(function () { $("input").attr("autocomplete", "off"); });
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

                function rgCampGroup_OnGridCreated(sender, args) {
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
                    if (sender != null) {
                        var scrollArea = sender.GridDataDiv;
                        var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                        var decidedHt = (browserWinHeight - 250) * 0.32;

                        if (decidedHt > dataHeight) {
                            scrollArea.style.height = dataHeight + "px";
                            sender.GridHeaderDiv.style.marginRight = "0px";
                            sender.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }
                        else {
                            scrollArea.style.height = decidedHt + "px";
                            sender.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }
                    }
                }

                function rpbSetupCampGroup_OnClientItemCollapse(sender, args) {
                    args.get_item().set_text($find("<%= rcbSourceGrp.ClientID %>")._originalText + " - " + $find("<%= rtbSourceGroupName.ClientID %>").get_value());
                }


                function rcbSourceGrp_OnClientItemsRequesting(sender, args) {
                    args.get_context()["matchStr"] = sender.get_text();
                }

                function rcbSourceGrp_OnClientSelectedIndexChanged(sender, args) {
                    if (sender.get_selectedItem() != null) {
                        ClearDestinationDtls();
                        $telerik.findControl(document, "rtbSourceGroupName").set_value(sender.get_selectedItem().get_attributes().getAttribute("name"));
                        PageMethods.GetStudentIDPrefix(sender.get_value(), GetStudentIDPrefixIdSuccess, GetStudentIDPrefixIdFailure);
                        BindCamp();
                    }
                }

                function rcbSourceGrp_OnClientDropDownClosed(sender, args) {
                    if (sender.get_value() == "") {
                        $find("<%= rtbSourceGroupName.ClientID %>").set_value("");
                        document.getElementById("<%= hfStudentIdPreID.ClientID %>").value = "";
                        $find("<%= rtbStudentIDPrefix.ClientID %>").set_value("");
                        ClearDestinationDtls();
                        BindCampEmptyGrid();
                        BindCopyFormEmptyGrid();
                    }
                }

                function GetStudentIDPrefixIdSuccess(retval) {
                    if (retval.split("|")[0] == "SUCCESS") {
                        $find("<%= rtbStudentIDPrefix.ClientID %>").set_value(retval.split("|")[3]);
                        document.getElementById("<%= hfStudentIdPreID.ClientID%>").value = retval.split("|")[2]
                    }
                    else if (retval.split("|")[0] == "NO_RECORD") {
                        $find("<%= rtbStudentIDPrefix.ClientID %>").set_value("");
                        document.getElementById("<%= hfStudentIdPreID.ClientID%>").value = "";
                    }
                    else {
                        alert(retval);
                    }
                    $find("<%= ralpSetupCampGroup.ClientID %>").hide("<%= tblSetupCampGroup.ClientID %>");
                }

                function GetStudentIDPrefixIdFailure(result) {
                    $find("<%= ralpSetupCampGroup.ClientID %>").hide("<%= tblSetupCampGroup.ClientID %>");
                    alert(result.get_message());
                }

                function ClearDestinationDtls() {
                    var rcbDestGrp = $find("<%= rcbDestGrp.ClientID %>");
                    rcbDestGrp.clearSelection();
                    rcbDestGrp.clearItems();
                    rcbDestGrp.set_value("");
                    rcbDestGrp.set_text("");
                    $find("<%= rtbDestGroupName.ClientID %>").set_value("");
                    var rcbDestCamp = $find("<%= rcbDestCamp.ClientID %>")
                    rcbDestCamp.clearSelection();
                    rcbDestCamp.clearItems();
                    rcbDestCamp.set_value("");
                    rcbDestCamp.set_text("");
                    $find("<%= rtbDesCampName.ClientID %>").set_value("");
                }

                function rcbCampGroup_OnClientKeyPressing(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        if (args.get_domEvent().keyCode == "9" || args.get_domEvent().keyCode == "13") {
                            sender.set_value(sender.get_highlightedItem().get_value());
                        }
                    }
                }


                function rtsSetupCampGroup_OnClientTabSelected(sender, args) {
                    rgCampGroup_OnGridCreated($find("<%= rgCamp.ClientID %>"), "");
                    rgCampGroup_OnGridCreated($find("<%= rgCopyForm.ClientID %>"), "");
                }


                //------Copy Camp Form Tab----------Begin---------//

                //--------Camp Grid-----------------Begin--------//

                function BindCampEmptyGrid() {
                    var masterTableView = $find("<%= rgCamp.ClientID %>").get_masterTableView();
                    masterTableView.clearSelectedItems();
                    masterTableView.set_virtualItemCount(0);
                    masterTableView.set_dataSource(new Array());
                    masterTableView.dataBind();
                    rgCampGroup_OnGridCreated($find("<%= rgCamp.ClientID %>"), "");
                }

                function BindCamp() {
                    var masterTableView = $find("<%= rgCamp.ClientID %>").get_masterTableView();
                    masterTableView.clearSelectedItems();
                    $find("<%= ralpSetupCampGroup.ClientID %>").show("<%= tblSetupCampGroup.ClientID %>");
                    PageMethods.GetCamp($find("<%= rcbSourceGrp.ClientID %>").get_value(), masterTableView.get_currentPageIndex(), masterTableView.get_pageSize(),
                    masterTableView.get_sortExpressions().toString(), masterTableView.get_filterExpressions().toList(), GetCampSuccess, GetCampFailure);
                }

                function GetCampSuccess(retList) {
                    var masterTableView = $find("<%= rgCamp.ClientID %>").get_masterTableView();
                    if (retList.length > 0) {
                        if (retList[0].ErrMsg == "SUCCESS") {
                            masterTableView.set_virtualItemCount(retList[0].RowCount);
                            masterTableView.set_dataSource(retList);
                            masterTableView.dataBind();
                            masterTableView.selectItem(masterTableView.get_dataItems()[0].get_element());
                        }
                        else {
                            alert(retList[0].ErrMsg);
                        }
                    }
                    else {
                        BindCampEmptyGrid();
                        BindCopyFormEmptyGrid();
                    }
                    rgCampGroup_OnGridCreated($find("<%= rgCamp.ClientID %>"), '');
                    $find("<%= ralpSetupCampGroup.ClientID %>").hide("<%= tblSetupCampGroup.ClientID %>");
                }

                function GetCampFailure(result) {
                    $find("<%= ralpSetupCampGroup.ClientID %>").hide("<%= tblSetupCampGroup.ClientID %>");
                    alert(result.get_message());
                }

                function rgCamp_OnCommand(sender, args) {
                    args.set_cancel(true);
                    if (args.get_commandName() == "Filter" || args.get_commandName() == "Sort" || args.get_commandName() == "Page" || args.get_commandName() == "PageSize") {
                        BindCamp();
                    }
                }

                function rgCamp_OnRowSelected(sender, args) {
                    ClearDestinationDtls();
                    BindCopyForms();
                }

                function lnkCampClearFilter_OnClientClick() {
                    ClearCampFilter();
                    return false;
                }

                function ClearCampFilter() {
                    var rgCamp = $find("<%= rgCamp.ClientID%>");
                    var filterRow = $telerik.$(rgCamp.get_element()).find(".rgFilterRow");
                    rgCamp.get_masterTableView().get_filterExpressions().clear();
                    $telerik.findElement(filterRow[0], "camp_description").value = "";
                    $telerik.findElement(filterRow[0], "camp_code").value = "";
                    $telerik.findElement(filterRow[0], "effective_date").value = "";
                    $telerik.findElement(filterRow[0], "termination_date").value = "";
                    $telerik.findElement(filterRow[0], "sport_description").value = "";
                    if ($find("<%= rcbSourceGrp.ClientID %>").get_value() != "") {
                        BindCamp();
                    }
                    else {
                        BindCampEmptyGrid();
                    }
                    return false;
                }

                function lnkCampShowHideFilter_OnClientClick(sender, args) {
                    if (sender.innerHTML == "Show Filter") {
                        $find("<%= rgCamp.ClientID%>").get_masterTableView().showFilterItem();
                        sender.innerHTML = "Hide Filter";
                        $telerik.findElement($find("<%= rgCamp.ClientID%>").get_element(), "lnkCampClearFilter").style.display = "";
                        rgCampGroup_OnGridCreated($find("<%= rgCamp.ClientID%>"), '');
                    }
                    else {
                        $find("<%= rgCamp.ClientID%>").get_masterTableView().hideFilterItem();
                        sender.innerHTML = "Show Filter";
                        $telerik.findElement($find("<%= rgCamp.ClientID%>").get_element(), "lnkCampClearFilter").style.display = "none";
                        ClearCampFilter();
                    }
                    return false;
                }

                function CampRefreshBtn_OnClientClick() {
                    if ($find("<%= rcbSourceGrp.ClientID %>").get_text() == "") {
                        BindCampEmptyGrid();
                        BindCopyFormEmptyGrid();
                    }
                    else {
                        BindCamp();
                    }
                    return false;
                }

                function rbStudentIDPrefixSaveBtn_OnClientClicking(sender, args) {
                    var CampGrpInfoID = document.getElementById("<%= hfStudentIdPreID.ClientID%>").value;
                    var GrpID = $find("<%= rcbSourceGrp.ClientID %>").get_value();
                    var StudentIDPrefix = $find("<%= rtbStudentIDPrefix.ClientID %>").get_value();

                    if (GrpID == "") {
                        alert("Please select a group");
                        return false;
                    }
                    else if (CampGrpInfoID == "") {
                        if (StudentIDPrefix == "") {
                            alert("Please enter Student ID Prefix");
                            return false;
                        }
                        StudentIDPrefixmode = "INSERT";
                    }
                    else {
                        if (StudentIDPrefix == "") {
                            if (confirm(" Are you sure you want to remove the Existing Student ID Prefix?")) {
                            }
                            else {
                                return false;
                            }
                        }
                        else {
                            StudentIDPrefixmode = "UPDATE";
                        }
                    }

                    $find("<%= ralpSetupCampGroup.ClientID %>").show("<%= tblSetupCampGroup.ClientID %>");
                    PageMethods.ManageCampGroupInfo(GrpID, StudentIDPrefix, ManageCampGroupInfoSuccess, ManageCampGroupInfoFailure);
                    return false;
                }

                function ManageCampGroupInfoSuccess(retval) {
                    $find("<%= ralpSetupCampGroup.ClientID %>").hide("<%= tblSetupCampGroup.ClientID %>");
                    if (retval == "SUCCESS") {
                        alert("Student ID Prefix Successfully Saved");
                    }
                    else {
                        alert(retval.split("|")[1]);
                    }
                }

                function ManageCampGroupInfoFailure(result) {
                    $find("<%= ralpSetupCampGroup.ClientID %>").hide("<%= tblSetupCampGroup.ClientID %>");
                    alert(result.get_message());
                }

                function rbStudentIDPrefixCancelBtn_OnClientClicking(sender, args) {
                    if ($find("<%= rcbSourceGrp.ClientID %>").get_value() != "") {
                        PageMethods.GetStudentIDPrefix($find("<%= rcbSourceGrp.ClientID %>").get_value(), GetStudentIDPrefixIdSuccess, GetStudentIDPrefixIdFailure);
                    }
                }
                //--------Camp Grid-----------------End--------//
                //--------Copy Camp Form Grid-----------------Begin--------//

                function BindCopyFormEmptyGrid() {
                    var masterTableView = $find("<%= rgCopyForm.ClientID %>").get_masterTableView();
                    masterTableView.clearSelectedItems();
                    masterTableView.set_virtualItemCount(0);
                    masterTableView.set_dataSource(new Array());
                    masterTableView.dataBind();
                    rgCampGroup_OnGridCreated($find("<%= rgCopyForm.ClientID %>"), "");
                }


                function BindCopyForms() {
                    var masterTableView = $find("<%= rgCopyForm.ClientID %>").get_masterTableView();
                    var sortExpression = masterTableView.get_sortExpressions().toString();
                    var filterExpression = masterTableView.get_filterExpressions().toList();
                    var pageIndex = masterTableView.get_currentPageIndex();
                    var pageSize = masterTableView.get_pageSize();
                    var CampID = $find("<%= rgCamp.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("camp_id")
                    masterTableView.clearSelectedItems();
                    $find("<%= ralpSetupCampGroup.ClientID %>").show("<%= tblSetupCampGroup.ClientID %>");
                    PageMethods.GetCopyForms(CampID, pageIndex, pageSize, sortExpression, filterExpression, GetCopyFormsSuccess, GetCopyFormsFailure);
                }

                function GetCopyFormsSuccess(retList) {
                    var masterTableView = $find("<%= rgCopyForm.ClientID %>").get_masterTableView();
                    if (retList.length > 0) {
                        if (retList[0].ErrMsg == "SUCCESS") {
                            masterTableView.set_virtualItemCount(retList[0].RowCount);
                            masterTableView.set_dataSource(retList);
                            masterTableView.dataBind();
                        }
                        else {
                            alert(retList[0].ErrMsg);
                        }
                    }
                    else {
                        BindCopyFormEmptyGrid();
                    }
                    rgCampGroup_OnGridCreated($find("<%= rgCopyForm.ClientID %>"), '');
                    $find("<%= ralpSetupCampGroup.ClientID %>").hide("<%= tblSetupCampGroup.ClientID %>");
                }

                function GetCopyFormsFailure(result) {
                    $find("<%= ralpSetupCampGroup.ClientID %>").hide("<%= tblSetupCampGroup.ClientID %>");
                    alert(result.get_message());
                }

                function rgCopyForm_OnCommand(sender, args) {
                    args.set_cancel(true);
                    if (args.get_commandName() == "Filter" || args.get_commandName() == "Sort" || args.get_commandName() == "Page" || args.get_commandName() == "PageSize") {
                        BindCopyForms();
                    }
                }

                function lnkCopyFormClearFilter_OnClientClick() {
                    ClearCopyFormFilter();
                    return false;
                }

                function ClearCopyFormFilter() {
                    var rgCopyForm = $find("<%= rgCopyForm.ClientID%>");
                    var filterRow = $telerik.$(rgCopyForm.get_element()).find(".rgFilterRow");
                    rgCopyForm.get_masterTableView().get_filterExpressions().clear();
                    $telerik.findElement(filterRow[0], "CopyForm_Description").value = "";
                    if ($find("<%= rcbSourceGrp.ClientID %>").get_text() != "") {
                        BindCopyForms();
                    }
                    else {
                        BindCopyFormEmptyGrid();
                    }
                    return false;
                }

                function lnkCopyFormShowHideFilter_OnClientClick(sender, args) {
                    if (sender.innerHTML == "Show Filter") {
                        $find("<%= rgCopyForm.ClientID%>").get_masterTableView().showFilterItem();
                        sender.innerHTML = "Hide Filter";
                        $telerik.findElement($find("<%= rgCopyForm.ClientID%>").get_element(), "lnkCopyFormClearFilter").style.display = "";
                        rgCampGroup_OnGridCreated($find("<%= rgCopyForm.ClientID%>"), '');
                    }
                    else {
                        $find("<%= rgCopyForm.ClientID%>").get_masterTableView().hideFilterItem();
                        sender.innerHTML = "Show Filter";
                        $telerik.findElement($find("<%= rgCopyForm.ClientID%>").get_element(), "lnkCopyFormClearFilter").style.display = "none";
                        ClearCopyFormFilter();
                    }
                    return false;
                }

                function CopyFormRefreshBtn_OnClientClick() {
                    if ($find("<%= rcbSourceGrp.ClientID %>").get_text() != "") {
                        BindCopyForms();
                    }
                    return false;
                }

                function rcbDestGrp_OnClientSelectedIndexChanged(sender, args) {
                    if (sender.get_selectedItem() != null) {
                        $telerik.findControl(document, "rtbDestGroupName").set_value(sender.get_selectedItem().get_attributes().getAttribute("name"));
                        var rcbDestCamp = $find("<%= rcbDestCamp.ClientID %>");
                        rcbDestCamp.clearSelection();
                        rcbDestCamp.clearItems();
                        rcbDestCamp.set_value("");
                        rcbDestCamp.set_text("");
                    }
                }

                function rcbDestGrp_OnClientDropDownOpening(sender, args) {
                    if ($find("<%= rcbSourceGrp.ClientID %>").get_value() == "") {
                        alert("Please select the source group");
                        args.set_cancel(true);
                    }
                    if ($find("rgCamp").get_masterTableView().get_dataItems().length == 0) {
                        alert("No camp avaliable");
                        args.set_cancel(true);
                    }
                }

                function rcbDestGrp_OnClientDropDownClosed(sender, args) {
                    if (sender.get_value() == "") {
                        var rcbDestCamp = $find("<%= rcbDestCamp.ClientID %>");
                        rcbDestCamp.clearSelection();
                        rcbDestCamp.clearItems();
                        rcbDestCamp.set_value("");
                        rcbDestCamp.set_text("");
                        $find("<%= rtbDestGroupName.ClientID %>").set_value("");
                        $find("<%= rtbDesCampName.ClientID %>").set_value("");
                    }
                }

                function rcbDestGrp_OnClientItemsRequesting(sender, args) {
                    args.get_context()["matchStr"] = sender.get_text();
                }

                function rcbDestCamp_OnClientItemsRequesting(sender, args) {
                    args.get_context()["GrpID"] = $find("<%= rcbDestGrp.ClientID %>").get_value();
                    args.get_context()["CampID"] = $find("<%= rgCamp.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("camp_id");
                }

                function rcbDestCamp_OnClientDropDownOpening(sender, args) {
                    if ($find("<%= rcbDestGrp.ClientID %>").get_value() == "") {
                        alert("Please select the destination Group");
                        args.set_cancel(true);
                    }
                }

                function rcbDestCamp_OnClientDropDownClosed(sender, args) {
                    if (sender.get_value() == "") {
                        $find("<%= rtbDesCampName.ClientID %>").set_value("");
                    }
                }

                function rcbDestCamp_OnClientSelectedIndexChanged(sender, args) {
                    if (sender.get_selectedItem() != null) {
                        $telerik.findControl(document, "rtbDesCampName").set_value(sender.get_selectedItem().get_attributes().getAttribute("camp_description"));
                    }
                }

                function rbCampCopyForm_OnClientClicking(sender, args) {
                    var masterTableView = $find("<%= rgCopyForm.ClientID %>").get_masterTableView();
                    var SelectCount = masterTableView.get_selectedItems().length;
                    var SelCampForms = "";

                    if ($find("<%= rcbSourceGrp.ClientID %>").get_value() == "") {
                        alert("Please select the group to copy");
                        return false;
                    }
                    else if (SelectCount == 0) {
                        alert("Please select atleast one form to copy");
                        return false;
                    }
                    else if ($find("<%= rcbDestGrp.ClientID %>").get_value() == "") {
                        alert("Please select the Destination Group to copy the Forms");
                        return false;
                    }
                    else if ($find("<%= rcbDestCamp.ClientID %>").get_value() == "") {
                        alert("Please select the Destination Camp to copy the Forms");
                        return false;
                    }
                    else if (SelectCount != 0) {
                        if (!$telerik.findElement($find("<%= rgCopyForm.ClientID %>").get_element(), "SelSelectCheckBox").checked) {
                            if (confirm("Selected Forms from " + $find("<%= rtbSourceGroupName.ClientID %>").get_value("name") + " - " + $find("rgCamp").get_masterTableView().get_selectedItems()[0].getDataKeyValue("camp_description") + " will be copied to " + $find("<%= rtbDestGroupName.ClientID%>").get_value("name") + " - " + $find("<%= rtbDesCampName.ClientID %>").get_value() + ". After copying, it can not be reverted. Do you want to continue?")) {
                                $find("<%= ralpSetupCampGroup.ClientID %>").show("<%= tblSetupCampGroup.ClientID %>");
                                for (var i = 0; i < SelectCount; i++) {
                                    if (SelCampForms == "")
                                        SelCampForms = masterTableView.get_selectedItems()[i].getDataKeyValue("cust_form_id");
                                    else
                                        SelCampForms = SelCampForms + "," + masterTableView.get_selectedItems()[i].getDataKeyValue("cust_form_id");
                                }
                                PageMethods.ManageCopyForm(SelCampForms, $telerik.findElement($find("<%= rgCopyForm.ClientID %>").get_element(), "SelSelectCheckBox").checked, $find("<%= rgCamp.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("camp_id"), $find("<%= rcbDestCamp.ClientID %>").get_value(), CreateFormSuccess, CreateFormFailure);
                            }
                        }
                        // SelectAll checked
                        else {
                            if (confirm("All Forms from " + $find("<%= rtbSourceGroupName.ClientID%>").get_value("name") + " - " + $find("rgCamp").get_masterTableView().get_selectedItems()[0].getDataKeyValue("camp_description") + " will be copied to " + $find("<%= rtbDestGroupName.ClientID%>").get_value("name") + " - " + $find("<%= rtbDesCampName.ClientID %>").get_value() + ". After copying, it can not be reverted. Do you want to continue?")) {
                                $find("<%= ralpSetupCampGroup.ClientID %>").show("<%= tblSetupCampGroup.ClientID %>");
                                PageMethods.ManageCopyForm(SelCampForms, $telerik.findElement($find("<%= rgCopyForm.ClientID %>").get_element(), "SelSelectCheckBox").checked, $find("<%= rgCamp.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("camp_id"), $find("<%= rcbDestCamp.ClientID %>").get_value(), CreateFormSuccess, CreateFormFailure);
                            }
                        }
                    }
                }

                function CreateFormSuccess(result) {
                    if (result == "SUCCESS") {
                        alert("Form Copied Successfully");
                        $telerik.findElement($find("<%= rgCopyForm.ClientID %>").get_element(), "SelSelectCheckBox").checked = false;
                        $find("<%= rgCopyForm.ClientID %>").get_masterTableView().clearSelectedItems();
                        BindCamp();
                    }
                    else {
                        alert(result);
                    }
                    $find("<%= ralpSetupCampGroup.ClientID %>").hide("<%= tblSetupCampGroup.ClientID %>");
                }

                function CreateFormFailure(result) {
                    alert(result.get_message());
                    $find("<%= ralpSetupCampGroup.ClientID %>").hide("<%= tblSetupCampGroup.ClientID %>");
                }

            </script>
        </telerik:RadScriptBlock>
        <table id="tblSetupCampGroup" runat="server" width="100%">
            <tr>
                <td>
                    <telerik:RadPanelBar ID="rpbSetupCampGroup" runat="server" Width="100%" OnClientItemCollapse="rpbSetupCampGroup_OnClientItemCollapse">
                        <Items>
                            <telerik:RadPanelItem runat="server" Text="Group" Font-Bold="true" PostBack="false"
                                Expanded="true">
                                <ContentTemplate>
                                    <table>
                                        <tr style="height: 40px;">
                                            <td style="padding-left: 20px">
                                                <asp:Label ID="lblSourceGroup" runat="server" Text="Group"></asp:Label>
                                            </td>
                                            <td style="padding-left: 20px">
                                                <telerik:RadComboBox ID="rcbSourceGrp" Filter="StartsWith" runat="server" DataTextField="grp_num"
                                                    OnClientSelectedIndexChanged="rcbSourceGrp_OnClientSelectedIndexChanged" Width="95px"
                                                    HighlightTemplatedItems="true" DropDownWidth="520px" OnClientDropDownClosed="rcbSourceGrp_OnClientDropDownClosed"
                                                    OnClientKeyPressing="rcbCampGroup_OnClientKeyPressing" MarkFirstMatch="true"
                                                    OnClientItemsRequesting="rcbSourceGrp_OnClientItemsRequesting" AppendDataBoundItems="true"
                                                    ChangeTextOnKeyBoardNavigation="true" EnableLoadOnDemand="true">
                                                    <HeaderTemplate>
                                                        <table>
                                                            <tr>
                                                                <td style="width: 150px;" align="left">
                                                                    <asp:Label ID="lblHeaderGroupNum" runat="server" Width="100px" Text="Group Num"></asp:Label>
                                                                </td>
                                                                <td style="width: 350px;" align="left">
                                                                    <asp:Label ID="lblHeaderName" runat="server" Width="100px" Text="Name"></asp:Label>
                                                                </td>
                                                            </tr>
                                                        </table>
                                                    </HeaderTemplate>
                                                    <ClientItemTemplate>
                                                            <table style="width: 505px">
                                                                <tr>
                                                                    <td style="width: 150px;">
                                                                        #= Text #
                                                                    </td>
                                                                    <td style="width: 350px;">
                                                                         #= Attributes.name # 
                                                                    </td>
                                                                </tr>
                                                            </table>
                                                    </ClientItemTemplate>
                                                    <WebServiceSettings Path="SetupCampGroup.aspx" Method="GetGrp">
                                                    </WebServiceSettings>
                                                </telerik:RadComboBox>
                                            </td>
                                            <td style="padding-left: 30px">
                                                <asp:Label ID="lblSourceGroupName" runat="server" Text="Name"></asp:Label>
                                            </td>
                                            <td style="padding-left: 15px">
                                                <telerik:RadTextBox ID="rtbSourceGroupName" runat="server" Width="320px" ReadOnly="true"
                                                    ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                                </telerik:RadTextBox>
                                            </td>
                                        </tr>
                                    </table>
                                </ContentTemplate>
                            </telerik:RadPanelItem>
                        </Items>
                    </telerik:RadPanelBar>
                </td>
            </tr>
            <tr>
                <td valign="top">
                    <telerik:RadTabStrip ID="rtsSetupCampGroup" runat="server" MultiPageID="rmpSetupCampGroup"
                        SelectedIndex="0" OnClientTabSelected="rtsSetupCampGroup_OnClientTabSelected">
                        <Tabs>
                            <telerik:RadTab Text="Group Info" Value="GROUP_INFO" PageViewID="rpvGroupInfo">
                            </telerik:RadTab>
                            <telerik:RadTab Text="Copy Forms" Value="COPY_FORM" PageViewID="rpvCopyForm">
                            </telerik:RadTab>
                        </Tabs>
                    </telerik:RadTabStrip>
                </td>
            </tr>
            <tr>
                <td>
                    <telerik:RadMultiPage ID="rmpSetupCampGroup" runat="server" Width="100%" SelectedIndex="0">
                        <telerik:RadPageView ID="rpvGroupInfo" runat="server" Width="100%">
                            <table id="tblStudentIDPrefix" runat="server" width="100%" style="table-layout: fixed;">
                                <tr>
                                    <td style="width: 120px">
                                        <asp:Label ID="lblStudentIDPrefix" runat="server" Text="Student ID Prefix:" ClientEvents-OnKeyPress="RestrictEnterKey"
                                            onkeydown="PreventBackSpaceTemp(this, event);"></asp:Label>
                                    </td>
                                    <td>
                                        <telerik:RadTextBox ID="rtbStudentIDPrefix" MaxLength="6" runat="server" Width="200px"
                                            ClientEvents-OnKeyPress="RestrictEnterKey" Style="text-transform: uppercase;">
                                        </telerik:RadTextBox>
                                    </td>
                                </tr>
                            </table>
                            <table>
                                <tr>
                                    <td style="padding-left: 100px">
                                        <telerik:RadButton ID="rbStudentIDPrefixSave" runat="server" Text="Save" ToolTip="Save"
                                            AutoPostBack="false" OnClientClicking="rbStudentIDPrefixSaveBtn_OnClientClicking">
                                        </telerik:RadButton>
                                        <telerik:RadButton ID="rbStudentIDPrefixCancel" runat="server" Text="Cancel" ToolTip="Cancel"
                                            AutoPostBack="false" OnClientClicking="rbStudentIDPrefixCancelBtn_OnClientClicking">
                                        </telerik:RadButton>
                                    </td>
                                </tr>
                            </table>
                        </telerik:RadPageView>
                        <telerik:RadPageView ID="rpvCopyForm" runat="server" Width="100%">
                            <table id="tblCopyForm" runat="server" width="100%" style="table-layout: fixed;">
                                <tr>
                                    <td>
                                        <telerik:RadGrid ID="rgCamp" runat="server" AutoGenerateColumns="false" AllowMultiRowSelection="true"
                                            AllowFilteringByColumn="true" GroupPanelPostition="Top" PagerStyle-AlwaysVisible="true"
                                            AllowPaging="true" PageSize="50" Width="100%" HeaderStyle-Font-Bold="true" HeaderStyle-HorizontalAlign="Center"
                                            AllowSorting="true">
                                            <ClientSettings Selecting-AllowRowSelect="true" EnablePostBackOnRowClick="false">
                                                <ClientEvents OnGridCreated="rgCampGroup_OnGridCreated" OnCommand="rgCamp_OnCommand" OnRowSelected="rgCamp_OnRowSelected" />
                                                <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                            </ClientSettings>
                                            <PagerStyle PageSizeControlType="None" />
                                            <GroupingSettings CaseSensitive="false" />
                                            <MasterTableView AutoGenerateColumns="false" AllowMultiColumnSorting="true" AllowFilteringByColumn="true"
                                                CommandItemDisplay="Top" ClientDataKeyNames="grp_id, camp_id, camp_description">
                                                <CommandItemTemplate>
                                                    <table id="tblCampItemTemplate" runat="server" width="100%">
                                                        <tr>
                                                            <td style="white-space: nowrap; width: 10%;">
                                                                <asp:Label ID="lblCamp" runat="server" Text="Camps" SkinID="NoBold"></asp:Label>
                                                            </td>
                                                            <td align="right" width="84%">
                                                                <asp:LinkButton ID="lnkCampClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                                    OnClientClick="return lnkCampClearFilter_OnClientClick(this);">
                                                                </asp:LinkButton>
                                                            </td>
                                                            <td align="right" style="white-space: nowrap;">
                                                                <asp:LinkButton ID="lnkCampShowHideFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"
                                                                    OnClientClick="return lnkCampShowHideFilter_OnClientClick(this);">
                                                                </asp:LinkButton>
                                                            </td>
                                                            <td align="right" width="1%" style="white-space: nowrap;">
                                                                <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                    Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" OnClientClick="return CampRefreshBtn_OnClientClick(this);" />
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </CommandItemTemplate>
                                                <Columns>
                                                    <telerik:GridBoundColumn DataField="camp_code" HeaderText="Code" SortExpression="camp_code"
                                                        UniqueName="camp_code" FilterControlAltText="Filter camp_code column" AutoPostBackOnFilter="true"
                                                        CurrentFilterFunction="StartsWith" FilterControlWidth="55%">
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Width="100px" />
                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="100px" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="camp_description" HeaderText="Description" SortExpression="camp_description"
                                                        UniqueName="camp_description" FilterControlAltText="Filter camp_description column"
                                                        AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" FilterControlWidth="80%">
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Width="280px" />
                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="280px" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridDateTimeColumn DataField="effective_date" HeaderText="Eff Date" DataFormatString="{0:MM-dd-yyyy}"
                                                        PickerType="None" FilterControlWidth="70%" DataType="System.DateTime" CurrentFilterFunction="EqualTo"
                                                        AutoPostBackOnFilter="true" SortExpression="effective_date" FilterDateFormat="MM-dd-yyyy"
                                                        UniqueName="effective_date">
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Width="100px" />
                                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Width="100px" />
                                                    </telerik:GridDateTimeColumn>
                                                    <telerik:GridDateTimeColumn DataField="termination_date" HeaderText="Term Date" DataFormatString="{0:MM-dd-yyyy}"
                                                        FilterControlWidth="70%" HeaderStyle-Width="70px" DataType="System.DateTime"
                                                        CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true" PickerType="None"
                                                        SortExpression="termination_date" FilterDateFormat="MM-dd-yyyy" UniqueName="termination_date">
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Width="100px" />
                                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Width="100px" />
                                                    </telerik:GridDateTimeColumn>
                                                    <telerik:GridBoundColumn DataField="sport_description" HeaderText="Sport" SortExpression="sport_description"
                                                        UniqueName="sport_description" FilterControlAltText="Filter sport_description column"
                                                        AllowFiltering="true" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith"
                                                        FilterControlWidth="60%">
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Width="170px" />
                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="170px" />
                                                    </telerik:GridBoundColumn>
                                                </Columns>
                                            </MasterTableView>
                                        </telerik:RadGrid>
                                    </td>
                                </tr>
                                <tr>
                                    <td>
                                        <telerik:RadGrid ID="rgCopyForm" runat="server" AutoGenerateColumns="false" AllowMultiRowSelection="true"
                                            AllowFilteringByColumn="true" GroupPanelPostition="Top" PagerStyle-AlwaysVisible="true"
                                            AllowPaging="true" PageSize="50" Width="100%" HeaderStyle-Font-Bold="true" HeaderStyle-HorizontalAlign="Center"
                                            AllowSorting="true">
                                            <PagerStyle PageSizeControlType="None" />
                                            <ClientSettings Selecting-AllowRowSelect="true" EnablePostBackOnRowClick="false">
                                                <ClientEvents OnGridCreated="rgCampGroup_OnGridCreated" OnCommand="rgCopyForm_OnCommand" />
                                                <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                            </ClientSettings>
                                            <GroupingSettings CaseSensitive="false" />
                                            <MasterTableView AutoGenerateColumns="false" AllowMultiColumnSorting="true" CommandItemDisplay="Top"
                                                ClientDataKeyNames="camp_id, cust_form_id, Description">
                                                <CommandItemTemplate>
                                                    <table id="tblCopyFormItemTemplate" runat="server" width="100%">
                                                        <tr>
                                                            <td style="white-space: nowrap; width: 10%;">
                                                                <asp:Label ID="lblCopyForm" runat="server" Text="Copy Forms" SkinID="NoBold"></asp:Label>
                                                            </td>
                                                            <td align="right" width="84%">
                                                                <asp:LinkButton ID="lnkCopyFormClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                                    OnClientClick="return lnkCopyFormClearFilter_OnClientClick(this);">
                                                                </asp:LinkButton>
                                                            </td>
                                                            <td align="right" style="white-space: nowrap;">
                                                                <asp:LinkButton ID="lnkCopyFormShowHideFilter" runat="server" Text="Show Filter"
                                                                    CommandName="ShowFilter" OnClientClick="return lnkCopyFormShowHideFilter_OnClientClick(this);">
                                                                </asp:LinkButton>
                                                            </td>
                                                            <td align="right" width="1%" style="white-space: nowrap;">
                                                                <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                    Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" OnClientClick="return CopyFormRefreshBtn_OnClientClick(this);" />
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </CommandItemTemplate>
                                                <Columns>
                                                    <telerik:GridClientSelectColumn UniqueName="Sel">
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="40px" />
                                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="40px" />
                                                    </telerik:GridClientSelectColumn>
                                                    <telerik:GridBoundColumn DataField="Description" HeaderText="Description" FilterControlAltText="Filter Description column"
                                                        AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" FilterControlWidth="60%"
                                                        UniqueName="CopyForm_Description" SortExpression="Description">
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="350px" />
                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="350px" />
                                                    </telerik:GridBoundColumn>
                                                </Columns>
                                            </MasterTableView>
                                        </telerik:RadGrid>
                                    </td>
                                </tr>
                                <tr>
                                    <td style="padding-top: 15px">
                                        <table id="tblCopyGroup" runat="server" cellpadding="0">
                                            <tr>
                                                <td style="white-space: nowrap; width: 115px;">
                                                    <asp:Label ID="lblDescGrp" runat="server" Text="Destination Group "></asp:Label>
                                                </td>
                                                <td align="left" style="width: 20px;">
                                                    <telerik:RadComboBox ID="rcbDestGrp" Filter="StartsWith" runat="server" DataTextField="grp_num"
                                                        HighlightTemplatedItems="true" OnClientSelectedIndexChanged="rcbDestGrp_OnClientSelectedIndexChanged"
                                                        Width="95px" DropDownWidth="520px" OnClientDropDownClosed="rcbDestGrp_OnClientDropDownClosed"
                                                        OnClientDropDownOpening="rcbDestGrp_OnClientDropDownOpening" OnClientKeyPressing="rcbCampGroup_OnClientKeyPressing"
                                                        MarkFirstMatch="true" OnClientItemsRequesting="rcbDestGrp_OnClientItemsRequesting"
                                                        AppendDataBoundItems="true" ChangeTextOnKeyBoardNavigation="true" EnableLoadOnDemand="true">
                                                        <HeaderTemplate>
                                                            <table>
                                                                <tr>
                                                                    <td style="width: 150px; white-space: nowrap" align="left">
                                                                        <asp:Label ID="lblHeaderGroupNum" runat="server" Width="100px" Text="Destination Group "></asp:Label>
                                                                    </td>
                                                                    <td style="width: 350px" align="left">
                                                                        <asp:Label ID="lblHeaderName" runat="server" Width="100px" Text="Name"></asp:Label>
                                                                    </td>
                                                                </tr>
                                                            </table>
                                                        </HeaderTemplate>
                                                        <ClientItemTemplate>
                                                            <table style="width: 505px">
                                                                <tr>
                                                                    <td style="width: 150px;">
                                                                        #= Text #
                                                                    </td>
                                                                    <td style="width: 350px;">
                                                                         #= Attributes.name # 
                                                                    </td>
                                                                </tr>
                                                            </table>
                                                        </ClientItemTemplate>
                                                        <WebServiceSettings Path="SetupCampGroup.aspx" Method="GetGrp">
                                                        </WebServiceSettings>
                                                    </telerik:RadComboBox>
                                                </td>
                                                <td style="padding-left: 6px">
                                                    <asp:Label ID="lblDestGroup" runat="server" Text="Name"></asp:Label>
                                                </td>
                                                <td style="padding-left: 10px">
                                                    <telerik:RadTextBox ID="rtbDestGroupName" runat="server" Width="320px" ReadOnly="true"
                                                        ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                                    </telerik:RadTextBox>
                                                </td>
                                                <td style="white-space: nowrap; width: 15px; padding-left: 5px">
                                                    <asp:Label ID="lblDestCampGroup" runat="server" Text="Destination Camp "></asp:Label>
                                                </td>
                                                <td align="left" style="width: 20px; padding-left: 10px">
                                                    <telerik:RadComboBox ID="rcbDestCamp" runat="server" EmptyMessage="" Width="150px"
                                                        DataTextField="camp_code" DataValueField="camp_id" DropDownWidth="550px" OnClientItemsRequesting="rcbDestCamp_OnClientItemsRequesting"
                                                        OnClientSelectedIndexChanged="rcbDestCamp_OnClientSelectedIndexChanged" OnClientKeyPressing="rcbCampGroup_OnClientKeyPressing"
                                                        OnClientDropDownClosed="rcbDestCamp_OnClientDropDownClosed" AutoPostBack="false"
                                                        EnableLoadOnDemand="true" OnClientDropDownOpening="rcbDestCamp_OnClientDropDownOpening">
                                                        <HeaderTemplate>
                                                            <table>
                                                                <tr>
                                                                    <td style="width: 150px; white-space: nowrap" align="left">
                                                                        <asp:Label ID="lblHeaderDescCamp" runat="server" Width="100px" Text="Destination Camp "></asp:Label>
                                                                    </td>
                                                                    <td style="width: 350px" align="left">
                                                                        <asp:Label ID="lblHeaderName" runat="server" Width="100px" Text="Name"></asp:Label>
                                                                    </td>
                                                                </tr>
                                                            </table>
                                                        </HeaderTemplate>
                                                        <ClientItemTemplate>
                                                            <table style="width: 505px">
                                                                <tr>
                                                                    <td style="width: 150px;">
                                                                        #= Text #
                                                                    </td>
                                                                    <td style="width: 350px;">
                                                                         #= Attributes.camp_description # 
                                                                    </td>
                                                                </tr>
                                                            </table>
                                                        </ClientItemTemplate>
                                                        <WebServiceSettings Path="SetupCampGroup.aspx" Method="GetDestCamp">
                                                        </WebServiceSettings>
                                                    </telerik:RadComboBox>
                                                </td>
                                                <td style="padding-left: 6px">
                                                    <asp:Label ID="lblCampListName" runat="server" Text="Name"></asp:Label>
                                                </td>
                                                <td style="padding-left: 10px">
                                                    <telerik:RadTextBox ID="rtbDesCampName" runat="server" Width="320px" ReadOnly="true"
                                                        ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                                    </telerik:RadTextBox>
                                                </td>
                                                <td style="padding-left: 12px">
                                                    <telerik:RadButton ID="rbcopies" Text="Copy" runat="server" OnClientClicking="rbCampCopyForm_OnClientClicking"
                                                        AutoPostBack="false">
                                                    </telerik:RadButton>
                                                </td>
                                            </tr>
                                        </table>
                                    </td>
                                </tr>
                            </table>
                        </telerik:RadPageView>
                    </telerik:RadMultiPage>
                </td>
            </tr>
            <tr>
                <td>
                    <asp:HiddenField ID="hfStudentIdPreID" runat="server" />
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
