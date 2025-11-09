<%@ Page Language="VB" AutoEventWireup="false" CodeFile="Provider.aspx.vb" Inherits="Claims_Provider" %>

<%@ Register Src="~/Tools/ucJournal.ascx" TagName="ucJournal" TagPrefix="uc" %>
<%@ Register Src="~/Tools/ucClientNotes.ascx" TagName="ucClientNotes" TagPrefix="uc" %>
<%@ Register Src="~/Tools/ucClientAttachments.ascx" TagName="ucClientAttachments"
    TagPrefix="uc" %>
<%@ Register Src="~/Tools/ucExecuteNote.ascx" TagName="ucExecuteNote" TagPrefix="uc" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head id="Head1" runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<style type="text/css">
    div.RadGrid_WebBlue .rgEditForm
    {
        border-bottom-color: transparent;
    }
</style>
<body>
    <form id="fmProvider" runat="server">
    <div>
        <telerik:RadScriptBlock runat="server" ID="rsbprovider">
            <script type="text/javascript">

                $(document).ready(function () { $("input").attr("autocomplete", "off"); });

                function pageLoad() {
                    BindSelectedTabGrid();
                    filter();
                    $find("<%= rbProviderUpdateCancel.ClientID %>").set_visible(false);
                    $find("<%= rbProviderUpdate.ClientID %>").set_visible(false);
                    $find("<%= rbProviderDelete.ClientID %>").set_visible(false);
                }

                function BindSelectedTabGrid() {
                    var sender;
                    if ($find("<%= rtsProviderTabs.ClientID %>").get_selectedTab().get_value() == "ProvAddress")
                        sender = $find("<%= rgAddress.ClientID %>");
                    else if ($find("<%= rtsProviderTabs.ClientID %>").get_selectedTab().get_value() == "ProvContactInfo")
                        sender = $find("<%= rgContactInfo.ClientID %>");
                    else if ($find("<%= rtsProviderTabs.ClientID %>").get_selectedTab().get_value() == "ProvClass")
                        sender = $find("<%= rgProviderClassUsage.ClientID %>");
                    else if ($find("<%= rtsProviderTabs.ClientID %>").get_selectedTab().get_value() == "ProvNetwork")
                        sender = $find("<%= rgProviderNetwork.ClientID %>");
                    else if ($find("<%= rtsProviderTabs.ClientID %>").get_selectedTab().get_value() == "ProvAltkey")
                        sender = $find("<%= rgAltKeys.ClientID %>");
                    else if ($find("<%= rtsProviderTabs.ClientID %>").get_selectedTab().get_value() == "ProvAffiliation")
                        sender = $find("<%= rgProviderAffiliations.ClientID %>");
                    else if ($find("<%= rtsProviderTabs.ClientID %>").get_selectedTab().get_value() == "ProvCredential")
                        sender = $find("<%= rgProviderCredentials.ClientID %>");
                    else if ($find("<%= rtsProviderTabs.ClientID %>").get_selectedTab().get_value() == "ProvAlias")
                        sender = $find("<%= rgAlias.ClientID %>");
                    if (document.getElementById("<%= hfSelectPtyID.ClientID %>").value == "") {
                        BindProviderEmptyGrid(sender);
                    }
                    else {
                        BindProviderGrid(sender);
                    }
                }

                function filter() {
                    var rgAlias = $find("<%= rgAlias.ClientID %>");
                    var rgProviderCredentials = $find("<%= rgProviderCredentials.ClientID %>");
                    var rgProviderAffiliations = $find("<%= rgProviderAffiliations.ClientID %>");
                    var rgAltKeys = $find("<%= rgAltKeys.ClientID %>");
                    var rgProviderNetwork = $find("<%= rgProviderNetwork.ClientID %>");
                    var rgProviderClassUsage = $find("<%= rgProviderClassUsage.ClientID %>");
                    var rgContactInfo = $find("<%= rgContactInfo.ClientID %>");
                    var rgAddress = $find("<%= rgAddress.ClientID %>");
                    rgAlias.get_masterTableView().hideFilterItem();
                    $telerik.findElement(rgAlias.get_element(), "LnkAliasClearFilter").style.display = "none";
                    rgProviderCredentials.get_masterTableView().hideFilterItem();
                    $telerik.findElement(rgProviderCredentials.get_element(), "LnkCredentClearFilter").style.display = "none";
                    rgProviderAffiliations.get_masterTableView().hideFilterItem();
                    $telerik.findElement(rgProviderAffiliations.get_element(), "LnkAffClearFilter").style.display = "none";
                    rgAltKeys.get_masterTableView().hideFilterItem();
                    $telerik.findElement(rgAltKeys.get_element(), "LnkAltkeyClearFilter").style.display = "none";
                    rgProviderNetwork.get_masterTableView().hideFilterItem();
                    $telerik.findElement(rgProviderNetwork.get_element(), "LnkNetClearFilter").style.display = "none";
                    rgProviderClassUsage.get_masterTableView().hideFilterItem();
                    $telerik.findElement(rgProviderClassUsage.get_element(), "LnkSpecClassClearFilter").style.display = "none";
                    rgContactInfo.get_masterTableView().hideFilterItem();
                    $telerik.findElement(rgContactInfo.get_element(), "LnkCntinfoClearFilter").style.display = "none";
                    rgAddress.get_masterTableView().hideFilterItem();
                    $telerik.findElement(rgAddress.get_element(), "LnkAddClearFilter").style.display = "none";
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
                    if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13) || (args.get_keyCode == 8) || (args.get_keyCode == 46)) {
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

                function Provider_GridCreated(sender, args) {
                    var browserWinHeight = document.body.clientHeight;
                    if (typeof (window.innerWidth) == 'number' && window.navigator.appName.indexOf("Microsoft") == -1) {
                        //Non-IE                  
                        browserWinHeight = window.innerHeight;
                    } else if (document.documentElement && (document.documentElement.clientWidth || document.documentElement.clientHeight)) {
                        //IE 6+ in 'standards compliant mode'                   
                        browserWinHeight = document.documentElement.clientHeight;
                    } else if (document.body && (document.body.clientWidth || document.body.clientHeight)) {
                        //IE 4 compatible                  
                        browserWinHeight = document.body.clientHeight;
                    }
                    var otherCtrlHt = 200;
                    var usableHt = browserWinHeight - otherCtrlHt;
                    var ScrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                    var DecidedHt = usableHt * 0.6;
                    if (DecidedHt > dataHeight) {
                        ScrollArea.style.height = dataHeight + 17 + "px";
                    }
                    else {
                        ScrollArea.style.height = DecidedHt + "px";
                    }
                    if (sender.get_masterTableView().get_selectedItems().length > 0) {
                        ScrollArea.scrollTop = sender.get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                    }
                }

                function Provider_OnClientKeyPressing(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        if (args.get_domEvent().keyCode == "9") {
                            sender.set_value(sender.get_highlightedItem().get_value());
                        }
                    }
                }

                function Provider_OnClientItemsRequested(sender, args) {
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
                                sender.get_items().clear();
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

                function SearchBtn_OnClientClicked(sender) {
                    PartySearch();
                    return false;
                }

                function rtsProviderTabs_OnClientTabSelected() {
                    BindSelectedTabGrid();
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
                                sender.get_items().clear();
                                sender.hideDropDown();
                                if (alertFlag == "YES") {
                                    alertFlag = "NO";
                                    alert(sender.get_items().getItem(0).get_attributes().getAttribute("ErrorMsg"));
                                    sender.get_items().clear();
                                    sender.hideDropDown();
                                    return false;
                                }
                            }
                        }
                    }
                }

                // ========= Party Window - Begin ===========//
                function PartySearch() {
                    $find("<%= rtbSSN.ClientID %>").set_value("");
                    $find("<%= rtbParty.ClientID %>").set_value("");
                    $find("<%= rtbPtyID.ClientID %>").set_value("");
                    $find("<%= rtbLastName.ClientID %>").set_value("");
                    var rgParty = $find("<%= rgParty.ClientID %>");
                    rgParty.get_masterTableView().set_currentPageIndex(0, true);
                    rgParty.clearSelectedItems();
                    rgParty.get_masterTableView().get_sortExpressions().clear();
                    $find("<%= rwPartySearch.ClientID %>").show();
                    EmptyGrid();
                }

                function rgParty_OnCommand(sender, args) {
                    if (args.get_commandName() == "Page" || args.get_commandName() == "Sort" || args.get_commandName() == "PageSize") {
                        BindPartyGrid();
                        args.set_cancel(true);
                    }
                }

                function rbPartyFind_OnClientClicking(sender, args) {
                    if ($find("<%= rtbSSN.ClientID %>").get_value() == "" && $find("<%= rtbParty.ClientID %>").get_value() == "" && $find("<%= rtbPtyID.ClientID %>").get_value() == "" && $find("<%= rtbLastName.ClientID %>").get_value() == "") {
                        alert("Please enter TIN or First Name or Last Name or Pty ID");
                    } else {
                        BindPartyGrid();
                    }
                }

                function rgParty_OnRowSelected(sender, args) {
                    document.getElementById("<%= hfSelectPtyID.ClientID %>").value = args.get_item().get_dataItem()["pty_id"];
                    $find("<%= rwPartySearch.ClientID %>").close();
                    $find("<%= rtbFID.ClientID %>").set_value(sender.get_masterTableView().get_selectedItems()[0].getDataKeyValue("fid_ssn"));
                    $find("<%= rtbnpi.ClientID %>").set_value(sender.get_masterTableView().get_selectedItems()[0].getDataKeyValue("npi"));
                    $find("<%= rtbname.ClientID %>").set_value(sender.get_masterTableView().get_selectedItems()[0].getDataKeyValue("name"));
                    $find("<%= rtbfirstname.ClientID %>").set_value(sender.get_masterTableView().get_selectedItems()[0].getDataKeyValue("first_name"));
                    $find("<%= rtbMiddle.ClientID %>").set_value(sender.get_masterTableView().get_selectedItems()[0].getDataKeyValue("middle_initial"));
                    $find("<%= rntbptyid.ClientID %>").set_value(sender.get_masterTableView().get_selectedItems()[0].getDataKeyValue("pty_id"));
                    if (sender.get_masterTableView().get_selectedItems()[0].getDataKeyValue("gender") != null) {
                        $telerik.findControl(document, "rcbgender").findItemByValue(sender.get_masterTableView().get_selectedItems()[0].getDataKeyValue("gender")).select();
                    }
                    if (sender.get_masterTableView().get_selectedItems()[0].getDataKeyValue("provider_category") == null) {
                        $telerik.findControl(document, "rcbcategory").findItemByText("Select").select();
                    }
                    else {
                        $telerik.findControl(document, "rcbcategory").findItemByValue(sender.get_masterTableView().get_selectedItems()[0].getDataKeyValue("provider_category")).select();
                    }
                    ucExecuteNote()
                }

                function BindPartyGrid() {
                    $find("<%= ralpProvider.ClientID %>").show("<%= rgParty.ClientID %>");
                    var filterCond = "";
                    var masterTableView = $find("<%= rgParty.ClientID %>").get_masterTableView();

                    if ($find("<%= rtbSSN.ClientID %>").get_value() != "") {
                        filterCond = filterCond + " AND fid_ssn like '" + $find("<%= rtbSSN.ClientID %>").get_value() + "%'";
                    }

                    if ($find("<%= rtbLastName.ClientID %>").get_value() != "") {
                        filterCond = filterCond + " AND name like '" + $find("<%= rtbLastName.ClientID %>").get_value() + "%'";
                    }

                    if ($find("<%= rtbParty.ClientID %>").get_value() != "") {
                        filterCond = filterCond + " AND first_name like '" + $find("<%= rtbParty.ClientID %>").get_value() + "%'";
                    }

                    if ($find("<%= rtbPtyID.ClientID %>").get_value() != "") {
                        filterCond = filterCond + " AND pty_id like '" + $find("<%= rtbPtyID.ClientID %>").get_value() + "%'";
                    }

                    PageMethods.GetPartySearch(masterTableView.get_currentPageIndex(), masterTableView.get_sortExpressions().toString(), filterCond, GetPartyListSuccess, GetPartyListFailure);
                }

                function GetPartyListSuccess(providerList) {
                    var rgParty = $find("<%= rgParty.ClientID %>").get_masterTableView();
                    if (providerList.length > 0) {
                        if (providerList[0].ErrMsg == "SUCCESS") {
                            rgParty.set_virtualItemCount(providerList[0].RowCount);
                            rgParty.set_dataSource(providerList);
                            rgParty.dataBind();
                        }
                        else {
                            alert(providerList[0].ErrMsg);
                        }
                    }
                    else {
                        EmptyGrid();
                    }
                    $find("<%= rwPartySearch.ClientID %>").set_height(document.getElementById("<%= tblPartySearch.ClientID %>").clientHeight + 50);
                    $find("<%= rtbSSN.ClientID %>").focus();
                    $find("<%= ralpProvider.ClientID %>").hide("<%= rgParty.ClientID %>");
                    return false;
                }

                function GetPartyListFailure(result) {
                    $find("<%= ralpProvider.ClientID %>").hide("<%= rgParty.ClientID %>");
                    alert(result.get_message());
                }

                function EmptyGrid() {
                    var rgParty = $find("<%= rgParty.ClientID %>");
                    rgParty.get_masterTableView().set_virtualItemCount(0);
                    rgParty.get_masterTableView().set_dataSource(new Array());
                    rgParty.get_masterTableView().dataBind();
                    $find("<%= rwPartySearch.ClientID %>").set_height(document.getElementById("<%= tblPartySearch.ClientID %>").clientHeight + 50);
                    $find("<%= rtbSSN.ClientID %>").focus();
                }
                // ========= Party Window - End ===========//

                //=============Add-Begin==============//

                var Partymode = "";
                function AddProvider_OnClientClick() {
                    document.getElementById("<%=imgWarnNotes.ClientID %>").style.display = 'none';
                    document.getElementById("<%=imgNotes.ClientID %>").style.display = '';
                    document.getElementById("<%= hfSelectPtyID.ClientID %>").value = "";
                    $telerik.findControl(document, "rtbFID").set_value("");
                    $telerik.findControl(document, "rtbnpi").set_value("");
                    $telerik.findControl(document, "rtbname").set_value("");
                    $telerik.findControl(document, "rtbfirstname").set_value("");
                    $telerik.findControl(document, "rtbMiddle").set_value("");
                    $telerik.findControl(document, "rntbptyid").set_value("");
                    $telerik.findControl(document, "rcbgender").findItemByText("Male").select();
                    $telerik.findControl(document, "rcbcategory").findItemByText("Select").select();
                    $find("<%= rbProviderInsert.ClientID %>").set_visible(true);
                    $find("<%= rbProviderSaveCancel.ClientID %>").set_visible(true);
                    $find("<%= rbProviderUpdate.ClientID %>").set_visible(false);
                    $find("<%= rbProviderDelete.ClientID %>").set_visible(false);
                    $find("<%= rbProviderUpdateCancel.ClientID %>").set_visible(false);
                    BindSelectedTabGrid();
                    return false;
                }

                function rbProviderInsert_OnClientClicking() {
                    if (!Page_ClientValidate("ValidateProvider")) {
                        Page_BlockSubmit = false;
                    }
                    else {
                        var tin = $telerik.findControl(document, "rtbFID").get_value();
                        var npi = $telerik.findControl(document, "rtbnpi").get_value();
                        var Name = $telerik.findControl(document, "rtbname").get_value();
                        var Firstname = $telerik.findControl(document, "rtbfirstname").get_value();
                        var Mi = $telerik.findControl(document, "rtbMiddle").get_value();
                        var ptyid = $telerik.findControl(document, "rntbptyid").get_value();
                        var gender = $telerik.findControl(document, "rcbgender").get_value();
                        var category = $telerik.findControl(document, "rcbcategory").get_value();
                        $find("<%= ralpProvider.ClientID %>").show("<%= tblProvider.ClientID %>");
                        PageMethods.Partysave("INSERT", tin, npi, Name, Firstname, Mi, ptyid, gender, category, GetPartysavesuccess, GetProviderFailure);
                        return false;
                    }
                }

                function GetPartysavesuccess(result) {
                    if (result.split("|")[0] == "SUCCESS") {
                        document.getElementById("<%= hfSelectPtyID.ClientID %>").value = result.split("|")[1];
                        $find("<%=rntbptyid.ClientID %>").set_value(result.split("|")[1]);
                        $find("<%= rbProviderInsert.ClientID %>").set_visible(false);
                        $find("<%= rbProviderSaveCancel.ClientID %>").set_visible(false);
                        $find("<%= rbProviderUpdate.ClientID %>").set_visible(true);
                        $find("<%= rbProviderUpdateCancel.ClientID %>").set_visible(true);
                        $find("<%= rbProviderDelete.ClientID %>").set_visible(true);
                        BindSelectedTabGrid();
                        $find("<%= ralpProvider.ClientID %>").hide("<%= tblProvider.ClientID %>");
                    }
                    else {
                        $find("<%= ralpProvider.ClientID %>").hide("<%= tblProvider.ClientID %>");
                        alert(result.split("|")[1]);
                    }

                }

                function rbProviderUpdate_OnClientClicking() {
                    if (!Page_ClientValidate("ValidateProvider")) {
                        Page_BlockSubmit = false;
                    }
                    else {
                        var tin = $telerik.findControl(document, "rtbFID").get_value();
                        var npi = $telerik.findControl(document, "rtbnpi").get_value();
                        var Name = $telerik.findControl(document, "rtbname").get_value();
                        var Firstname = $telerik.findControl(document, "rtbfirstname").get_value();
                        var Mi = $telerik.findControl(document, "rtbMiddle").get_value();
                        var ptyid = $telerik.findControl(document, "rntbptyid").get_value();
                        var gender = $telerik.findControl(document, "rcbgender").get_value();
                        var category = $telerik.findControl(document, "rcbcategory").get_value();
                        $find("<%= ralpProvider.ClientID %>").show("<%= tblProvider.ClientID %>");
                        PageMethods.Partysave("UPDATE", tin, npi, Name, Firstname, Mi, ptyid, gender, category, GetPartyUpdatesuccess, GetProviderFailure);
                        return false;
                    }
                }

                function GetPartyUpdatesuccess(result) {
                    if (result.split("|")[0] == "SUCCESS") {
                        document.getElementById("<%= hfSelectPtyID.ClientID %>").value = result.split("|")[1];
                        $find("<%=rntbptyid.ClientID %>").set_value(result.split("|")[1]);
                        $find("<%= rbProviderInsert.ClientID %>").set_visible(false);
                        $find("<%= rbProviderSaveCancel.ClientID %>").set_visible(false);
                        $find("<%= rbProviderUpdate.ClientID %>").set_visible(true);
                        $find("<%= rbProviderUpdateCancel.ClientID %>").set_visible(true);
                        $find("<%= rbProviderDelete.ClientID %>").set_visible(true);
                        BindSelectedTabGrid();
                        $find("<%= ralpProvider.ClientID %>").hide("<%= tblProvider.ClientID %>");
                    }
                    else {
                        $find("<%= ralpProvider.ClientID %>").hide("<%= tblProvider.ClientID %>");
                        alert(result.split("|")[1]);
                    }
                }

                function rbProviderDelete_OnClientClicking() {
                    var ptyid = $telerik.findControl(document, "rntbptyid").get_value();
                    if (!confirm("Are you sure you want to delete this Provider?")) {
                        return false;
                    }
                    else {
                        $find("<%= ralpProvider.ClientID %>").show("<%= tblProvider.ClientID %>");
                        PageMethods.Partysave("DELETE", "", "", "", "", "", ptyid, "", "", GetPartyDeletesuccess, GetProviderFailure);
                    }
                }


                function GetPartyDeletesuccess(result) {
                    if (result.split("|")[0] == "SUCCESS") {
                        $find("<%=rntbptyid.ClientID %>").set_value(result.split("|")[1]);
                        $find("<%= rbProviderInsert.ClientID %>").set_visible(true);
                        $find("<%= rbProviderSaveCancel.ClientID %>").set_visible(true);
                        $find("<%= rbProviderUpdate.ClientID %>").set_visible(false);
                        $find("<%= rbProviderUpdateCancel.ClientID %>").set_visible(false);
                        $find("<%= rbProviderDelete.ClientID %>").set_visible(false);
                        BindSelectedTabGrid();
                        $find("<%= ralpProvider.ClientID %>").hide("<%= tblProvider.ClientID %>");
                    }
                    else {
                        $find("<%= ralpProvider.ClientID %>").hide("<%= tblProvider.ClientID %>");
                        alert(result.split("|")[1]);
                    }
                }

                function rbProviderSaveCancel_OnClientClicking() {
                    $find("<%= ralpProvider.ClientID %>").show("<%= tblProvider.ClientID %>");
                    document.getElementById("<%= hfSelectPtyID.ClientID %>").value = "";
                    $telerik.findControl(document, "rtbFID").set_value("");
                    $telerik.findControl(document, "rtbnpi").set_value("");
                    $telerik.findControl(document, "rtbname").set_value("");
                    $telerik.findControl(document, "rtbfirstname").set_value("");
                    $telerik.findControl(document, "rtbMiddle").set_value("");
                    $telerik.findControl(document, "rntbptyid").set_value("");
                    $telerik.findControl(document, "rcbgender").findItemByText("Male").select();
                    $telerik.findControl(document, "rcbcategory").findItemByText("Select").select();
                    $find("<%= ralpProvider.ClientID %>").hide("<%= tblProvider.ClientID %>");
                }

                function rbProviderUpdateCancel_OnClientClicking() {
                    $find("<%= ralpProvider.ClientID %>").show("<%= tblProvider.ClientID %>");
                    PageMethods.GetProviders(document.getElementById("<%= hfSelectPtyID.ClientID %>").value, GetProviderlistSuccess, GetProviderFailure);
                }

                //=============Add-End==============//

                //=============Attachment-Begin==============//

                function ImgAttachButton_OnClientClick() {
                    if (document.getElementById("<%= hfSelectPtyID.ClientID %>").value != "") {
                        document.getElementById("<%=ucClientAttachments.ClientID %>_hfPtyId").value = document.getElementById("<%= hfSelectPtyID.ClientID %>").value;
                        document.getElementById("<%=ucClientAttachments.ClientID %>_hfCurrentContextAttchmtId").value = "PTY_ID";
                        document.getElementById("<%=ucClientAttachments.ClientID %>_hfShowHierarchy").value = "N";
                        $find("<%= ucClientAttachments.ClientID %>_rwAttachment").show();
                        GetBindAttachments();
                    }
                    else {
                        alert("Please select a Provider or save if this is a new Provider.");
                    }
                    return false;
                }
                //============Attachment-End==========================//

                //===========Notes-Begin============//

                function imgNotes_OnClientClick(sender) {
                    if (document.getElementById("<%= hfSelectPtyID.ClientID %>").value == "") {
                        alert("Please select a Provider or save if this is a new Provider.");
                    }
                    else {
                        BindEmptyNotesGrid();
                        document.getElementById("<%= ucClientNotes.ClientID %>" + "_hfPtyID").value = document.getElementById("<%= hfSelectPtyID.ClientID %>").value;
                        document.getElementById("<%= ucClientNotes.ClientID %>" + "_hfContextId").value = "PTY_ID";
                        document.getElementById("<%= ucClientNotes.ClientID %>" + "_hfExecFlag").value = "N";
                        $find("<%= ucClientNotes.ClientID %>" + "_rwNotes").show();
                        GetBindNotes();
                    }
                    return false;
                }

                function ucExecuteNote() {
                    wsBackStage.GetExecuteNotesQuery("PTY_ID", "", "", document.getElementById("<%= hfSelectPtyID.ClientID %>").value, "", "", "", "Y", "", getExecuteNoteSuccess, getExecuteNoteFailure);
                }

                function getExecuteNoteSuccess(dataValues) {
                    document.getElementById("<%= hfExecuteCount.ClientID %>").value = dataValues[0].ErrMsg
                    ucExecuteNoteReturn();
                }

                function getExecuteNoteFailure(result) {
                    alert(result.get_message());
                }

                function ucExecuteNoteReturn() {
                    if (document.getElementById("<%= hfExecuteCount.ClientID %>").value == "SUCCESS") {
                        document.getElementById("<%=imgWarnNotes.ClientID %>").style.display = '';
                        document.getElementById("<%=imgNotes.ClientID %>").style.display = 'none';
                    }
                    else {
                        document.getElementById("<%=imgWarnNotes.ClientID %>").style.display = 'none';
                        document.getElementById("<%=imgNotes.ClientID %>").style.display = '';
                    }
                    $find("<%= ralpProvider.ClientID %>").show("<%= tblProvider.ClientID %>");
                    PageMethods.GetProviders(document.getElementById("<%= hfSelectPtyID.ClientID %>").value, GetProviderlistSuccess, GetProviderFailure);
                    BindSelectedTabGrid();
                    return false;
                }

                function GetProviderlistSuccess(result) {
                    if (result.split("|")[0] == "SUCCESS") {
                        $find("<%= rwPartySearch.ClientID %>").close();
                        $find("<%= rtbFID.ClientID %>").set_value(result.split("|")[1]);
                        $find("<%= rtbnpi.ClientID %>").set_value(result.split("|")[2]);
                        $find("<%= rtbname.ClientID %>").set_value(result.split("|")[3]);
                        $find("<%= rtbfirstname.ClientID %>").set_value(result.split("|")[4]);
                        $find("<%= rtbMiddle.ClientID %>").set_value(result.split("|")[5]);
                        $find("<%= rntbptyid.ClientID %>").set_value(result.split("|")[6]);
                        var rcbgender = $find("<%= rcbgender.ClientID %>");
                        if (result.split("|")[7] == "") {
                            $find("<%= rcbgender.ClientID %>").findItemByValue("M").select();
                        }
                        else {
                            $find("<%= rcbgender.ClientID %>").findItemByValue(result.split("|")[7]).select();
                        }
                        var rcbcategory = $find("<%= rcbcategory.ClientID %>");
                        if (result.split("|")[8] == "") {
                            $find("rcbcategory").findItemByText("Select").select();
                        }
                        else {
                            $find("<%= rcbcategory.ClientID %>").findItemByValue(result.split("|")[8]).select();
                        }

                        if (document.getElementById("<%= hfReqContext.ClientID %>").value != "View") {
                            $find("<%= rbProviderInsert.ClientID %>").set_visible(false);
                            $find("<%= rbProviderSaveCancel.ClientID %>").set_visible(false);
                            $find("<%= rbProviderUpdate.ClientID %>").set_visible(true);
                            $find("<%= rbProviderUpdateCancel.ClientID %>").set_visible(true);
                            $find("<%= rbProviderDelete.ClientID %>").set_visible(true);
                        }
                        $find("<%= ralpProvider.ClientID %>").hide("<%= tblProvider.ClientID %>");
                    }
                }

                //==========Note-End================//

                //=============Journal-Start==============//

                function rbProviderJournal_ClientClicked(sender, args) {
                    if (document.getElementById("<%= hfSelectPtyID.ClientID %>").value != "") {
                        document.getElementById("<%= ucJournal.ClientID %>" + "_hfaddress").value = "";
                        document.getElementById("<%= ucJournal.ClientID %>" + "_hfnetwork").value = "";
                        if (sender.get_value() == "provider") {
                            document.getElementById("<%= ucJournal.ClientID %>" + "_hfptyjournal").value = document.getElementById("<%= hfSelectPtyID.ClientID %>").value;
                            document.getElementById("<%= ucJournal.ClientID %>" + "_hfprovider").value = "provider";
                        }
                        ucProviderJournal();
                    }
                    else {
                        alert("Please select a Provider or save if this is a new Provider.");
                    }
                    return false;
                }

                function rbAddressJournal_ClientClicked(sender, args) {
                    if (document.getElementById("<%= hfSelectPtyID.ClientID %>").value != "") {
                        document.getElementById("<%= ucJournal.ClientID %>" + "_hfprovider").value = "";
                        document.getElementById("<%= ucJournal.ClientID %>" + "_hfnetwork").value = "";
                        if (sender.get_value() == "address") {
                            document.getElementById("<%= ucJournal.ClientID %>" + "_hfaddjournal").value = document.getElementById("<%= hfSelectPtyID.ClientID %>").value;
                            document.getElementById("<%= ucJournal.ClientID %>" + "_hfaddress").value = "address";
                        }
                        ucProviderJournal();
                    }
                    else {
                        alert("Please select a Provider or save if this is a new Provider.");
                    }
                    return false;
                }

                function rbNetworkJournal_ClientClicked(sender, args) {
                    if (document.getElementById("<%= hfSelectPtyID.ClientID %>").value != "") {
                        document.getElementById("<%= ucJournal.ClientID %>" + "_hfprovider").value = "";
                        document.getElementById("<%= ucJournal.ClientID %>" + "_hfaddress").value = "";
                        if (sender.get_value() == "network") {
                            document.getElementById("<%= ucJournal.ClientID %>" + "_hfnetjournal").value = document.getElementById("<%= hfSelectPtyID.ClientID %>").value;
                            document.getElementById("<%= ucJournal.ClientID %>" + "_hfnetwork").value = "network";
                        }
                        ucProviderJournal();
                    }
                    else {
                        alert("Please select a Provider or save if this is a new Provider.");
                    }
                    return false;
                }

                //=============Journal-End==============//

                // ========= Address Tab - Start ===========//
                var AddressType = "";

                function rgAddress_OnRowDataBound(sender, args) {
                    var cbActiveFlag = args.get_item().findElement("cbActiveFlag");
                    if (cbActiveFlag != null) {
                        if (args.get_dataItem()["activeFlag"] == "Y")
                            cbActiveFlag.checked = true;
                        else
                            cbActiveFlag.checked = false;
                    }
                    if (document.getElementById("<%= hfAddID.ClientID %>").value == args.get_item().get_dataItem().addID) {
                        sender.get_masterTableView().selectItem(args.get_item().get_element());
                    }
                }

                function rgAddress_OnCommand(sender, args) {
                    args.set_cancel(true);
                    if (args.get_commandName() == "Edit") {
                        AddressType = "Update";
                        sender.get_masterTableView().selectItem(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].get_element());
                        document.getElementById("<%= hfAddID.ClientID%>").value = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("addID");
                        var addTypeCode = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("addTypeCode");
                        var rcbAddTypeCode = $find("<%=rcbAddTypeCode.ClientID %>");
                        rcbAddTypeCode.set_text(addTypeCode);
                        rcbAddTypeCode.set_value(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("addTypID"));
                        $find("<%=rtbAddress1.ClientID %>").set_value(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("address_1"));
                        if (sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("address_2") != null)
                            $find("<%=rtbAddress2.ClientID %>").set_value(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("address_2"));
                        else
                            $find("<%=rtbAddress2.ClientID %>").set_value("");

                        if (sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("address_3") != null)
                            $find("<%=rtbAddress3.ClientID %>").set_value(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("address_3"));
                        else
                            $find("<%=rtbAddress3.ClientID %>").set_value("");
                        $find("<%=rtbCity.ClientID %>").set_value(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("city"));
                        $find("<%=rtbState.ClientID %>").set_value(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("state"));
                        $find("<%=rtbZip.ClientID %>").set_value(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("zip"));
                        $find("<%=rdpAdrEffDate.ClientID %>").get_dateInput().set_value(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("effectivaDate"));
                        var termDate = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("terminationDate");
                        if (termDate != "" || termDate != null)
                            $find("<%=rdpAdrTermDate.ClientID %>").get_dateInput().set_value(termDate);
                        else
                            $find("<%=rdpAdrTermDate.ClientID %>").get_dateInput().set_value("");
                        if (sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("activeFlag") == "Y")
                            document.getElementById("<%=cbActiveFlag.ClientID %>").checked = true
                        else
                            document.getElementById("<%=cbActiveFlag.ClientID %>").checked = false

                        $find("<%= rwAddressSave.ClientID %>").set_title("Edit Address: " + addTypeCode);
                        $find("<%= rwAddressSave.ClientID %>").show();
                        rcbAddTypeCode.get_inputDomElement().focus();
                    }

                    if (args.get_commandName() == "Delete") {
                        if (confirm("Are you sure you want to delete this Address Type - " + sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("addTypeCode") + "?")) {
                            PageMethods.AddressSave("Delete", sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("addID"), "", "", "", "", "", "", "", "", "", "", "", AddressSaveSuccess, GetPartyListFailure);
                        }
                    }

                    if ((args.get_commandName() == "Sort" || args.get_commandName() == "Filter")) {
                        BindProviderGrid($find("<%= rgAddress.ClientID %>"));
                    }
                }

                function BindProviderGrid(sender) {
                    $find("<%= ralpProvider.ClientID %>").show("<%= tblProvider.ClientID %>");
                    var sortExpression = sender.get_masterTableView().get_sortExpressions().toString();
                    var filterExpression = sender.get_masterTableView().get_filterExpressions().toList();
                    if (sender.get_id() == "rgAddress") {
                        PageMethods.GetAddress(document.getElementById("<%= hfSelectPtyID.ClientID %>").value, sortExpression, filterExpression, GetProviderSuccess, GetProviderFailure);
                    }
                    else if (sender.get_id() == "rgContactInfo") {
                        PageMethods.GetContactInfo(document.getElementById("<%= hfSelectPtyID.ClientID %>").value, sortExpression, filterExpression, GetProviderSuccess, GetProviderFailure);
                    }
                    else if (sender.get_id() == "rgProviderClassUsage") {
                        PageMethods.GetSpecialtyClass(document.getElementById("<%= hfSelectPtyID.ClientID %>").value, sortExpression, filterExpression, GetProviderSuccess, GetProviderFailure);
                    }
                    else if (sender.get_id() == "rgProviderNetwork") {
                        PageMethods.GetNetwork(document.getElementById("<%= hfSelectPtyID.ClientID %>").value, sortExpression, filterExpression, GetProviderSuccess, GetProviderFailure);
                    }
                    else if (sender.get_id() == "rgAltKeys") {
                        PageMethods.GetAltKeysValue(document.getElementById("<%= hfSelectPtyID.ClientID %>").value, sortExpression, filterExpression, GetProviderSuccess, GetProviderFailure);
                    }
                    else if (sender.get_id() == "rgProviderAffiliations") {
                        PageMethods.GetAffiliations(document.getElementById("<%= hfSelectPtyID.ClientID %>").value, sortExpression, filterExpression, GetProviderSuccess, GetProviderFailure);
                    }
                    else if (sender.get_id() == "rgProviderCredentials") {
                        PageMethods.Getcredentials(document.getElementById("<%= hfSelectPtyID.ClientID %>").value, sortExpression, filterExpression, GetProviderSuccess, GetProviderFailure);
                    }
                    else if (sender.get_id() == "rgAlias") {
                        PageMethods.GetAlias(document.getElementById("<%= hfSelectPtyID.ClientID %>").value, sortExpression, filterExpression, GetProviderSuccess, GetProviderFailure);
                    }
                    function GetProviderSuccess(Result) {
                        var masterTableView = sender.get_masterTableView();
                        if (Result.length > 0) {
                            if (Result[0].ErrMsg == "SUCCESS") {
                                masterTableView.set_virtualItemCount(Result[0].RowCount);
                                masterTableView.set_dataSource(Result);
                                masterTableView.clearSelectedItems();
                                masterTableView.dataBind();
                                Provider_GridCreated(sender, '');
                                if (masterTableView.get_selectedItems().length == 0)
                                    masterTableView.selectItem(masterTableView.get_dataItems()[0].get_element());
                            }
                            else {
                                alert(Result[0].ErrMsg);
                            }
                        }
                        else {
                            BindProviderEmptyGrid(sender);
                        }
                        $find("<%= ralpProvider.ClientID %>").hide("<%= tblProvider.ClientID %>");
                    }
                }

                function BindProviderEmptyGrid(sender) {
                    var masterTableView = sender.get_masterTableView();
                    masterTableView.set_virtualItemCount(0);
                    masterTableView.set_dataSource(new Array());
                    masterTableView.dataBind();
                    masterTableView.clearSelectedItems();
                    Provider_GridCreated(sender, '');
                }

                function GetProviderFailure(result) {
                    $find("<%= ralpProvider.ClientID %>").hide("<%= tblProvider.ClientID %>");
                    alert(result.get_message());
                }

                function imgAddressRefresh_OnClientClick(sender) {
                    BindProviderGrid($find("<%= rgAddress.ClientID %>"));
                    return false;
                }

                function lnkAddBtn_OnClientClick(sender) {
                    if (document.getElementById("<%= hfSelectPtyID.ClientID %>").value == "") {
                        alert("Please select a Party or save if this is a new Party");
                        return false;
                    }
                    else {
                        document.getElementById("<%= hfAddID.ClientID%>").value = "";

                        AddressType = "Insert";
                        document.getElementById("<%=cbActiveFlag.ClientID %>").checked = true;
                        $find("<%= rwAddressSave.ClientID %>").set_title("Add Address");
                        $find("<%= rwAddressSave.ClientID %>").show();
                        $find("<%=rcbAddTypeCode.ClientID %>").get_inputDomElement().focus();
                        return false;
                    }
                }

                function rbAddrSave_OnClientClicked(sender, args) {
                    if (!Page_ClientValidate("vgAddress")) {
                        Page_BlockSubmit = false;
                    }
                    else {
                        var AddressTermDate = "";
                        if (($find("<%=rdpAdrTermDate.ClientID %>").get_selectedDate() != null) && ($find("<%=rdpAdrTermDate.ClientID %>").get_selectedDate() != "")) {
                            AddressTermDate = $find("<%=rdpAdrTermDate.ClientID %>").get_selectedDate().format("dd-MMM-yyyy");
                        }

                        var activeFlag = (document.getElementById("<%=cbActiveFlag.ClientID %>").checked == true) ? "Y" : "N";
                        $find("<%= ralpProvider.ClientID %>").show("<%= tblAddressSave.ClientID %>");
                        PageMethods.AddressSave(AddressType, document.getElementById("<%= hfAddID.ClientID%>").value, $find("<%=rcbAddTypeCode.ClientID %>").get_value(), $find("<%=rtbAddress1.ClientID %>").get_value(), $find("<%=rtbAddress2.ClientID %>").get_value(), $find("<%=rtbAddress3.ClientID %>").get_value(), $find("<%=rtbCity.ClientID %>").get_value(), $find("<%=rtbState.ClientID %>").get_value(), $find("<%=rtbZip.ClientID %>").get_value(), $find("<%=rdpAdrEffDate.ClientID %>").get_selectedDate().format("dd-MMM-yyyy"), AddressTermDate, activeFlag, document.getElementById("<%=hfSelectPtyID.ClientID %>").value, AddressSaveSuccess, GetProviderFailure);
                    }
                }
                function AddressSaveSuccess(result) {
                    if (result.split("|")[0] == "SUCCESS") {
                        $find("<%= rwAddressSave.ClientID %>").close();
                        document.getElementById("<%=hfAddID.ClientID %>").value = result.split("|")[1];
                        BindProviderGrid($find("<%= rgAddress.ClientID %>"));
                    }
                    else {
                        alert(result.split("|")[0]);
                    }
                    $find("<%= ralpProvider.ClientID %>").hide("<%= tblAddressSave.ClientID %>");
                }

                function AddressSaveFailure(result) {
                    $find("<%= ralpProvider.ClientID %>").hide("<%= tblAddressSave.ClientID %>");
                    alert(result.get_message());
                }


                function rwAddressSave_OnClientClose(sender, args) {
                    $find("<%=rcbAddTypeCode.ClientID %>").clearSelection();
                    $find("<%=rtbAddress1.ClientID %>").clear();
                    $find("<%=rtbAddress2.ClientID %>").clear();
                    $find("<%=rtbAddress3.ClientID %>").clear();
                    $find("<%=rtbCity.ClientID %>").clear();
                    $find("<%=rtbState.ClientID %>").clear();
                    $find("<%=rtbZip.ClientID %>").clear();
                    $find("<%=rdpAdrEffDate.ClientID %>").clear();
                    $find("<%=rdpAdrTermDate.ClientID %>").clear();
                    document.getElementById("<%=cbActiveFlag.ClientID %>").checked == true;
                    document.getElementById("<%= hfAddID.ClientID%>").value = "";
                }

                function rbAddrCancel_OnClientClicked(sender, args) {
                    $find("<%= rwAddressSave.ClientID %>").close();
                }

                function LnkAddShowFilter_OnClientClick(sender, args) {
                    if (sender.innerHTML == "Show Filter") {
                        $find("<%= rgAddress.ClientID%>").get_masterTableView().showFilterItem();
                        sender.innerHTML = "Hide Filter";
                        $telerik.findElement($find("<%= rgAddress.ClientID%>").get_element(), "LnkAddClearFilter").style.display = "";
                    }
                    else {
                        $find("<%= rgAddress.ClientID%>").get_masterTableView().hideFilterItem();
                        sender.innerHTML = "Show Filter";
                        $telerik.findElement($find("<%= rgAddress.ClientID%>").get_element(), "LnkAddClearFilter").style.display = "none";
                        ClearAddFilterGroups();
                    }
                    return false;
                }

                function LnkAddClearFilter_OnClientClick(sender) {
                    ClearAddFilterGroups();
                    return false;
                }

                function ClearAddFilterGroups() {
                    var rgAddress = $find("<%= rgAddress.ClientID%>");
                    var filterRow = $telerik.$(rgAddress.get_element()).find(".rgFilterRow");
                    var addID = $telerik.findElement(filterRow[0], "addID");
                    var addTypeCode = $telerik.findElement(filterRow[0], "addTypeCode");
                    var address_1 = $telerik.findElement(filterRow[0], "address_1");
                    var address_2 = $telerik.findElement(filterRow[0], "address_2");
                    var address_3 = $telerik.findElement(filterRow[0], "address_3");
                    var city = $telerik.findElement(filterRow[0], "city");
                    var state = $telerik.findElement(filterRow[0], "state");
                    var zip = $telerik.findElement(filterRow[0], "zip");
                    var effectivaDate = $telerik.findElement(filterRow[0], "effectivaDate");
                    var activeFlag = $telerik.findElement(filterRow[0], "activeFlag");
                    var terminationDate = $telerik.findElement(filterRow[0], "terminationDate");


                    rgAddress.get_masterTableView().get_filterExpressions().clear();

                    if (addID.value != "" || addTypeCode.value != "" || address_1.value != "" || address_2.value != "" || address_3.value != "" || city.value != "" || state.value != "" || zip.value != "" || effectivaDate.value != "" || activeFlag.value != "" || terminationDate.value != "") {
                        if (document.getElementById("<%= hfSelectPtyID.ClientID %>").value != "") {
                            BindProviderGrid($find("<%= rgAddress.ClientID %>"));
                        }
                    }
                    addID.value = "";
                    addTypeCode.value = "";
                    address_1.value = "";
                    address_2.value = "";
                    address_3.value = "";
                    city.value = "";
                    state.value = "";
                    zip.value = "";
                    effectivaDate.value = "";
                    activeFlag.value = "";
                    terminationDate.value = "";
                }

                function imgAddressRefresh_OnClientClick(sender, args) {
                    if (document.getElementById("<%= hfSelectPtyID.ClientID %>").value == "") {
                        BindProviderEmptyGrid($find("<%= rgAddress.ClientID %>"));
                    }
                    else {
                        BindProviderGrid($find("<%= rgAddress.ClientID %>"));
                    }
                    return false;
                }

                // ========= Address Tab - End ===========//

                // ========= ContactInfo Tab - Start ===========//
                var ContactInfoMode = "";

                function rgContactInfo_OnCommand(sender, args) {
                    args.set_cancel(true);
                    args.set_cancel(true);
                    if ((args.get_commandName() == "Sort" || args.get_commandName() == "Filter")) {
                        BindProviderGrid($find("<%= rgContactInfo.ClientID %>"));
                    }
                    if (args.get_commandName() == "Edit") {
                        ContactInfoMode = "UPDATE";
                        sender.get_masterTableView().selectItem(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].get_element());
                        document.getElementById("<%= hfConInfId.ClientID%>").value = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("con_inf_id");
                        var inf_typ_id = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("inf_typ_id");
                        var inf_typ_code = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("inf_typ_code")
                        if (inf_typ_id != null)
                            document.getElementById("<%=hfInfTypId.ClientID %>").value = inf_typ_id;
                        else
                            document.getElementById("<%=hfInfTypId.ClientID %>").value = "";
                        $find("<%= rtbInfo.ClientID %>").set_value(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("info"));
                        $find("<%=rdpContactEffdate.ClientID %>").get_dateInput().set_value(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("effective_date"));
                        var termDate = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("termination_date");
                        if (termDate != null)
                            $find("<%=rdpContactTermDate.ClientID %>").get_dateInput().set_value(termDate);

                        var qualifier = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("qualifier");
                        if (qualifier != null)
                            $find("<%= rtbQualifier.ClientID %>").set_value(qualifier);
                        else
                            $find("<%= rtbQualifier.ClientID %>").set_value("");

                        var notes = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("notes");
                        if (notes != null)
                            $find("<%= rtbNotes.ClientID %>").set_value(notes);
                        else
                            $find("<%= rtbNotes.ClientID %>").set_value("");
                        $find("<%=rcbContactTyp.ClientID %>").disable();
                        $find("<%= rcbContactTyp.ClientID%>").get_element().style.display = "none";
                        ValidatorEnable(document.getElementById("<%= rfvContactType.ClientID %>"), false);
                        document.getElementById("<%= lblEdContyp.ClientID %>").style.display = "";
                        document.getElementById("<%= lblEdContyp.ClientID %>").innerHTML = inf_typ_code;
                        $find("<%= rwContactInfoSave.ClientID %>").set_title("Edit Contact Type: " + inf_typ_code);
                        $find("<%= rwContactInfoSave.ClientID %>").show();
                        $find("<%= rtbInfo.ClientID %>").focus();
                    }
                    if (args.get_commandName() == "Delete") {
                        ContactInfoMode = "DELETE";
                        if (confirm("Are you sure you want to delete the Type - " + sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("inf_typ_code") + "?")) {
                            PageMethods.ManageContactInfo(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("con_inf_id"), "", "", "", "", "", "", "", ContactInfoMode, ContactInfoSaveSuccess, ContactInfoSaveFailure);
                        }
                    }
                }

                function imgRefreshContactInfo_OnClientClick(sender) {
                    BindProviderGrid($find("<%= rgContactInfo.ClientID %>"));
                    return false;
                }

                function ContactInfoSaveSuccess(result) {
                    $find("<%= ralpProvider.ClientID %>").hide("<%= tblContactInfoSave.ClientID %>");
                    if (result.split("|")[0] != "SUCCESS")
                        alert(result.split("|")[0]);
                    else {
                        $find("<%= rwContactInfoSave.ClientID %>").close();
                        document.getElementById("<%= hfConInfId.ClientID %>").value = result.split("|")[1];
                        BindProviderGrid($find("<%= rgContactInfo.ClientID %>"));
                    }
                }

                function rgContactInfo_OnRowDataBound(sender, args) {
                    if (document.getElementById("<%= hfConInfId.ClientID %>").value == args.get_item().get_dataItem().con_inf_id) {
                        sender.get_masterTableView().selectItem(args.get_item().get_element());
                    }
                }

                function ContactInfoSaveFailure(result) {
                    $find("<%= ralpProvider.ClientID %>").show("<%= tblContactInfoSave.ClientID %>");
                    alert(result.get_message());
                }

                function lnkAddContactInfoBtn_OnClientClick(sender) {
                    if (document.getElementById("<%= hfSelectPtyID.ClientID %>").value == "") {
                        alert("Please select a Party or save if this is a new Party");
                        return false;
                    }
                    else {
                        $find("<%= rcbContactTyp.ClientID%>").get_element().style.display = "";
                        document.getElementById("<%= lblEdContyp.ClientID %>").style.display = "none";
                        document.getElementById("<%= hfInfTypId.ClientID %>").value = "";
                        document.getElementById("<%= hfConInfId.ClientID %>").value = "";
                        $find("rwContactInfoSave").set_title("Add Contact Info");
                        ContactInfoMode = "INSERT";
                        $find("<%= rwContactInfoSave.ClientID %>").show();
                        wsBackStage.GetServerCurrentDate(function GetServerCurrentDateSuccess(retDate) {
                            $find("<%= rdpContactEffdate.ClientID %>").set_selectedDate(retDate);
                        }, function GetServerCurrentDateFailure(retVal) {
                            alert(retVal.get_message());
                        });
                        $find("<%= rcbContactTyp.ClientID %>").get_inputDomElement().focus();
                        return false;
                    }
                }

                function rcbContactTyp_OnClientItemsRequesting(sender, args) {
                    args.get_context()["matchStr"] = sender.get_text();
                }

                function rcbContactTyp_OnClientDropDownClosed(sender, args) {
                    if (sender.get_value() != "") {
                        document.getElementById("<%= hfInfTypId.ClientID %>").value = sender.get_value();
                    }
                    else {
                        document.getElementById("<%= hfInfTypId.ClientID %>").value = "";
                    }
                }
                function rcbContactTyp_OnClientSelectedIndexChanged(sender, args) {
                    if (sender.get_selectedItem() != null) {
                        document.getElementById("<%= hfInfTypId.ClientID %>").value = sender.get_value();
                    }
                }

                function rbContactSave_OnClientClicked(sender, args) {
                    if (!Page_ClientValidate("vgContactType")) {
                        Page_BlockSubmit = false;
                    }
                    else {
                        var rdpContactTermDate = "";
                        if ($find("<%= rdpContactTermDate.ClientID %>").get_selectedDate() != null)
                            rdpContactTermDate = $find("<%= rdpContactTermDate.ClientID %>").get_selectedDate().format("dd-MMM-yyyy");
                        else
                            rdpContactTermDate = $find("<%= rdpContactTermDate.ClientID %>").get_selectedDate();

                        $find("<%= ralpProvider.ClientID %>").show("<%= tblContactInfoSave.ClientID %>");
                        PageMethods.ManageContactInfo(document.getElementById("<%= hfConInfId.ClientID%>").value, document.getElementById("<%= hfSelectPtyID.ClientID %>").value, document.getElementById("<%= hfInfTypId.ClientID %>").value, $find("<%= rtbInfo.ClientID %>").get_value(), $find("<%= rdpContactEffdate.ClientID %>").get_selectedDate().format("dd-MMM-yyyy"), rdpContactTermDate, $find("<%= rtbQualifier.ClientID %>").get_value(), $find("<%= rtbNotes.ClientID %>").get_value(), ContactInfoMode, ContactInfoSaveSuccess, ContactInfoSaveFailure);
                    }
                }

                function rbContactCancel_OnClientClicked(sender, args) {
                    $find("<%= rwContactInfoSave.ClientID %>").close();
                }

                function rwContactInfoSave_OnClientClose(sender, args) {
                    $find("<%=rcbContactTyp.ClientID %>").enable();
                    document.getElementById("<%= hfInfTypId.ClientID %>").value = "";
                    document.getElementById("<%= hfConInfId.ClientID %>").value = "";
                    $find("<%=rcbContactTyp.ClientID %>").clearSelection();
                    $find("<%=rtbInfo.ClientID %>").clear();
                    $find("<%=rdpContactEffdate.ClientID %>").clear();
                    $find("<%=rdpContactTermDate.ClientID %>").clear();
                    $find("<%=rtbQualifier.ClientID %>").clear();
                    $find("<%=rtbNotes.ClientID %>").clear();
                }

                function LnkCntinfoShowFilter_OnClientClick(sender, args) {
                    if (sender.innerHTML == "Show Filter") {
                        $find("<%= rgContactInfo.ClientID%>").get_masterTableView().showFilterItem();
                        sender.innerHTML = "Hide Filter";
                        $telerik.findElement($find("<%= rgContactInfo.ClientID%>").get_element(), "LnkCntinfoClearFilter").style.display = "";
                    }
                    else {
                        $find("<%= rgContactInfo.ClientID%>").get_masterTableView().hideFilterItem();
                        sender.innerHTML = "Show Filter";
                        $telerik.findElement($find("<%= rgContactInfo.ClientID%>").get_element(), "LnkCntinfoClearFilter").style.display = "none";
                        ClearCntinfoFilterGroups();
                    }
                    return false;
                }

                function LnkCntinfoClearFilter_OnClientClick(sender) {
                    ClearCntinfoFilterGroups();
                    return false;
                }

                function ClearCntinfoFilterGroups() {
                    var rgContactInfo = $find("<%= rgContactInfo.ClientID%>");
                    var filterRow = $telerik.$(rgContactInfo.get_element()).find(".rgFilterRow");
                    var inf_typ_code = $telerik.findElement(filterRow[0], "inf_typ_code");
                    var info = $telerik.findElement(filterRow[0], "info");
                    var effective_date = $telerik.findElement(filterRow[0], "effective_date");
                    var termination_date = $telerik.findElement(filterRow[0], "termination_date");
                    var qualifier = $telerik.findElement(filterRow[0], "qualifier");
                    var notes = $telerik.findElement(filterRow[0], "notes");

                    rgContactInfo.get_masterTableView().get_filterExpressions().clear();

                    if (inf_typ_code.value != "" || info.value != "" || effective_date.value != "" || termination_date.value != "" || qualifier.value != "" || notes.value != "") {
                        if (document.getElementById("<%= hfSelectPtyID.ClientID %>").value != "") {
                            BindProviderGrid($find("<%= rgContactInfo.ClientID %>"));
                        }
                    }
                    inf_typ_code.value = "";
                    info.value = "";
                    effective_date.value = "";
                    termination_date.value = "";
                    qualifier.value = "";
                    notes.value = "";
                }

                function imgRefreshContactInfo_OnClientClick(sender, args) {
                    if (document.getElementById("<%= hfSelectPtyID.ClientID %>").value == "") {
                        BindProviderEmptyGrid($find("<%= rgContactInfo.ClientID %>"));
                    }
                    else {
                        BindProviderGrid($find("<%= rgContactInfo.ClientID %>"));
                    }
                    return false;
                }

                // ========= ContactInfo Tab - End ===========//

                // ========= Class Tab - End ===========//
                function rgProviderClassUsage_OnCommand(sender, args) {
                    args.set_cancel(true);
                    if ((args.get_commandName() == "Filter" || args.get_commandName() == "Sort")) {
                        BindProviderGrid($find("<%= rgProviderClassUsage.ClientID %>"));
                    }

                    if (args.get_commandName() == "Edit") {
                        var Code = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("Code");
                        sender.get_masterTableView().selectItem(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].get_element());
                        document.getElementById("<%= hfclass.ClientID %>").value = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("pcu_id");
                        var rcbProviderClassCode = $find("<%= rcbProviderClassCode.ClientID %>");
                        rcbProviderClassCode.set_text(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].get_dataItem()["Code"]);
                        rcbProviderClassCode.set_value(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].get_dataItem()["prv_cls_id"]);
                        $find("<%= rtbProvDesc.ClientID %>").set_value(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("Description"));
                        $find("<%= rwSpecClass.ClientID %>").set_title("Edit Speciality/Class: " + +sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("Code"));
                        $find("<%= rwSpecClass.ClientID %>").show();
                        $find("<%= rcbProviderClassCode.ClientID %>").get_inputDomElement().focus();
                        SpecType = "UPDATE";
                    }

                    if (args.get_commandName() == "Delete") {
                        if (confirm("Are you sure you want to delete this Code -" + sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("Code") + "?")) {
                            PageMethods.SpecClassSave("DELETE", sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("pcu_id"), "", "", GetSpecClassSuccess, GetProviderFailure);
                        }
                    }
                }

                function rwSpecClass_OnClientClose(sender, args) {
                    $find("<%= rcbProviderClassCode.ClientID %>").clearSelection();
                    $find("<%= rcbProviderClassCode.ClientID %>").get_items().clear();
                    $find("<%= rtbProvDesc.ClientID %>").clear();
                    document.getElementById("<%= hfclass.ClientID %>").value = "";
                }

                function lbSpecAddNewRecord_OnClientClick(sender, args) {
                    if (document.getElementById("<%= hfSelectPtyID.ClientID %>").value == "") {
                        alert("Please select a Party or save if this is a new Party");
                        return false;
                    }
                    else {
                        SpecType = "INSERT";
                        document.getElementById("<%= hfclass.ClientID %>").value = "";
                        $find("<%= rwSpecClass.ClientID %>").set_title("Add Speciality/Class");
                        $find("<%= rwSpecClass.ClientID %>").show();
                        $find("<%= rcbProviderClassCode.ClientID %>").get_inputDomElement().focus();
                        return false;
                    }
                }

                function rcbProviderClassCode_OnClientSelectedIndexChanged(sender, args) {
                    if (sender.get_selectedItem() != null) {
                        $find(sender.get_id().replace("rcbProviderClassCode", "rtbProvDesc")).set_value(sender.get_highlightedItem().get_attributes().getAttribute("description"));
                    }
                }

                function rcbProviderClassCode_OnClientDropDownClosed(sender, args) {
                    if (sender.get_selectedItem() == null) {
                        $find(sender.get_id().replace("rcbProviderClassCode", "rtbProvDesc")).set_value("");
                    }
                }

                function rbSpecSave_OnClientClicked(sender, args) {
                    if (!Page_ClientValidate("ValidateProviderClass")) {
                        Page_BlockSubmit = false;
                    }
                    else {
                        $find("<%= ralpProvider.ClientID %>").show("<%= tblSpecClass.ClientID %>");
                        PageMethods.SpecClassSave(SpecType, document.getElementById("<%= hfclass.ClientID %>").value, document.getElementById("<%=hfSelectPtyID.ClientID %>").value, $find("<%= rcbProviderClassCode.ClientID %>").get_value(), GetSpecClassSuccess, GetProviderFailure);
                    }
                }

                function GetSpecClassSuccess(result) {
                    if (result.split("|")[0] == "SUCCESS") {
                        $find("<%= rwSpecClass.ClientID %>").close();
                        document.getElementById("<%= hfclass.ClientID %>").value = result.split("|")[1];
                        BindProviderGrid($find("<%= rgProviderClassUsage.ClientID %>"));
                    }
                    else {
                        alert(result.split("|")[1]);
                    }
                    $find("<%= ralpProvider.ClientID %>").hide("<%= tblSpecClass.ClientID %>");
                }

                function rbSpecCancel_OnClientClicked(sender, args) {
                    $find("<%= rwSpecClass.ClientID %>").close();
                }
                function rgProviderClassUsage_OnRowDataBound(sender, args) {
                    if (document.getElementById("hfclass").value == args.get_item().get_dataItem().pcu_id) {
                        sender.get_masterTableView().selectItem(args.get_item().get_element());
                    }
                }

                function LnkSpecClassShowFilter_OnClientClick(sender, args) {
                    if (sender.innerHTML == "Show Filter") {
                        $find("<%= rgProviderClassUsage.ClientID%>").get_masterTableView().showFilterItem();
                        sender.innerHTML = "Hide Filter";
                        $telerik.findElement($find("<%= rgProviderClassUsage.ClientID%>").get_element(), "LnkSpecClassClearFilter").style.display = "";
                    }
                    else {
                        $find("<%= rgProviderClassUsage.ClientID%>").get_masterTableView().hideFilterItem();
                        sender.innerHTML = "Show Filter";
                        $telerik.findElement($find("<%= rgProviderClassUsage.ClientID%>").get_element(), "LnkSpecClassClearFilter").style.display = "none";
                        ClearClassFilterGroups();
                    }
                    return false;
                }

                function LnkSpecClassClearFilter_OnClientClick(sender) {
                    ClearClassFilterGroups();
                    return false;
                }

                function ClearClassFilterGroups() {
                    var rgProviderClassUsage = $find("<%= rgProviderClassUsage.ClientID%>");
                    var filterRow = $telerik.$(rgProviderClassUsage.get_element()).find(".rgFilterRow");
                    var Code = $telerik.findElement(filterRow[0], "Code");
                    var Description = $telerik.findElement(filterRow[0], "Description");

                    rgProviderClassUsage.get_masterTableView().get_filterExpressions().clear();

                    if (Code.value != "" || Description.value != "") {
                        if (document.getElementById("<%= hfSelectPtyID.ClientID %>").value != "") {
                            BindProviderGrid($find("<%= rgProviderClassUsage.ClientID %>"));
                        }
                    }
                    Code.value = "";
                    Description.value = "";
                }

                function imgRefreshClass_OnClientClick(sender, args) {
                    if (document.getElementById("<%= hfSelectPtyID.ClientID %>").value == "") {
                        BindProviderEmptyGrid($find("<%= rgProviderClassUsage.ClientID %>"));
                    }
                    else {
                        BindProviderGrid($find("<%= rgProviderClassUsage.ClientID %>"));
                    }
                    return false;
                }

                // ========= Class Tab - End ===========//

                // ========= Network Tab - start ===========//
                var network = "";
                function rgProviderNetwork_OnCommand(sender, args) {
                    args.set_cancel(true);

                    if ((args.get_commandName() == "Filter" || args.get_commandName() == "Sort")) {
                        BindProviderGrid($find("<%= rgProviderNetwork.ClientID %>"));
                    }

                    if (args.get_commandName() == "InitInsert") {
                        document.getElementById("<%= hfNetworks.ClientID%>").value = "";
                    }
                    if (args.get_commandName() == "Edit") {
                        network = "UPDATE"
                        var PartyNum = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("PartyNum");
                        sender.get_masterTableView().selectItem(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].get_element());
                        document.getElementById("<%= hfNetworks.ClientID%>").value = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("prv_net_id");
                        var rcbPartyNum = $find("<%= rcbPartyNum.ClientID %>");
                        rcbPartyNum.set_text(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].get_dataItem()["PartyNum"]);
                        rcbPartyNum.set_value(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].get_dataItem()["pty_id"]);
                        $find("<%=rdpProvNetEffDate.ClientID %>").get_dateInput().set_value(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("EffectiveDate"));
                        var termDate = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("TerminationDate");
                        if (termDate != "" || termDate != null)
                            $find("<%=rdpProvNetTermDate.ClientID %>").get_dateInput().set_value(termDate);
                        else
                            $find("<%=rdpProvNetTermDate.ClientID %>").get_dateInput().set_value("");
                        $find("<%= rcbPartyNum.ClientID%>").get_element().style.display = "none";
                        ValidatorEnable(document.getElementById("<%= rfvProvNet.ClientID %>"), false);
                        document.getElementById("<%= lblProvNetvalue.ClientID %>").style.display = "";
                        document.getElementById("<%= lblProvNetvalue.ClientID %>").innerHTML = PartyNum;
                        document.getElementById("<%= lblProvNet.ClientID %>").style.display = "";
                        $find("<%= rwIPANet.ClientID %>").set_title("Edit Network: " + PartyNum);
                        $find("<%= rwIPANet.ClientID %>").show();
                        $find("<%=rdpProvNetEffDate.ClientID %>").get_dateInput().focus();
                    }


                    if (args.get_commandName() == "Delete") {
                        if (confirm("Are you sure you want to delete this Party Num -" + sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("PartyNum") + "?")) {
                            PageMethods.NetworkSave(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("prv_net_id"), "", "", "", "", "DELETE", NetworkSaveSuccess, GetProviderFailure);
                        }
                    }
                }

                function lbNetAdd_OnClientClick(sender) {
                    if (document.getElementById("<%= hfSelectPtyID.ClientID %>").value == "") {
                        alert("Please select a Party or save if this is a new Party");
                        return false;
                    }
                    else {
                        network = "INSERT";
                        document.getElementById("<%= hfNetworks.ClientID %>").value = "";
                        $find("<%= rcbPartyNum.ClientID%>").get_element().style.display = "";
                        document.getElementById("<%= lblProvNetvalue.ClientID %>").style.display = "none";
                        $find("<%= rwIPANet.ClientID %>").set_title("Add Network");
                        $find("<%= rwIPANet.ClientID %>").show();
                        $find("<%=rcbPartyNum.ClientID %>").get_inputDomElement().focus();
                        return false;
                    }
                }

                function rgProviderNetwork_OnRowDataBound(sender, args) {
                    if (document.getElementById("hfNetworks").value == args.get_item().get_dataItem().prv_net_id) {
                        sender.get_masterTableView().selectItem(args.get_item().get_element());
                    }
                }

                function rbNetSave_OnClientClicked(sender, args) {
                    if (!Page_ClientValidate("vgProvNetwork")) {
                        Page_BlockSubmit = false;
                    }
                    else {
                        var rdpProvNetEffDate = $find("<%= rdpProvNetEffDate.ClientID %>").get_selectedDate().format("dd-MMM-yy");
                        var rdpProvNetTermDate = $find("<%= rdpProvNetTermDate.ClientID %>").get_selectedDate();
                        if (rdpProvNetTermDate != null) {
                            rdpProvNetTermDate = rdpProvNetTermDate.format("dd-MMM-yy");
                        }
                        $find("<%= ralpProvider.ClientID %>").show("<%= tblnetwork.ClientID %>");
                        PageMethods.NetworkSave(document.getElementById("<%= hfNetworks.ClientID%>").value, document.getElementById("<%= hfSelectPtyID.ClientID %>").value, $find("<%=rcbPartyNum.ClientID %>").get_value(), rdpProvNetEffDate, rdpProvNetTermDate, network, NetworkSaveSuccess, GetProviderFailure);
                    }
                }

                function NetworkSaveSuccess(result) {
                    if (result.split("|")[0] == "SUCCESS") {
                        $find("<%= rwIPANet.ClientID %>").close();
                        document.getElementById("<%=hfNetworks.ClientID %>").value = result.split("|")[1];
                        BindProviderGrid($find("<%= rgProviderNetwork.ClientID %>"));
                    }
                    else {
                        alert(result.split("|")[1]);
                    }
                    $find("<%= ralpProvider.ClientID %>").hide("<%= tblnetwork.ClientID %>");
                }

                function rbNetCancel_OnClientClicked(sender, args) {
                    $find("<%= rwIPANet.ClientID %>").close();
                }

                function rwIPANet_OnClientClose(sender, args) {
                    $find("<%=rcbPartyNum.ClientID %>").clearSelection();
                    $find("<%= rcbPartyNum.ClientID %>").get_items().clear();
                    $find("<%=rdpProvNetEffDate.ClientID %>").clear();
                    $find("<%=rdpProvNetTermDate.ClientID %>").clear();
                    document.getElementById("<%= hfNetworks.ClientID%>").value = "";
                }

                function LnkNetShowFilter_OnClientClick(sender, args) {
                    if (sender.innerHTML == "Show Filter") {
                        $find("<%= rgProviderNetwork.ClientID%>").get_masterTableView().showFilterItem();
                        sender.innerHTML = "Hide Filter";
                        $telerik.findElement($find("<%= rgProviderNetwork.ClientID%>").get_element(), "LnkNetClearFilter").style.display = "";
                    }
                    else {
                        $find("<%= rgProviderNetwork.ClientID%>").get_masterTableView().hideFilterItem();
                        sender.innerHTML = "Show Filter";
                        $telerik.findElement($find("<%= rgProviderNetwork.ClientID%>").get_element(), "LnkNetClearFilter").style.display = "none";
                        ClearNetFilterGroups();
                    }
                    return false;
                }

                function LnkNetClearFilter_OnClientClick(sender) {
                    ClearNetFilterGroups();
                    return false;
                }

                function ClearNetFilterGroups() {
                    var rgProviderNetwork = $find("<%= rgProviderNetwork.ClientID%>");
                    var filterRow = $telerik.$(rgProviderNetwork.get_element()).find(".rgFilterRow");
                    var PartyNum = $telerik.findElement(filterRow[0], "PartyNum");
                    var EffectiveDate = $telerik.findElement(filterRow[0], "EffectiveDate");
                    var TerminationDate = $telerik.findElement(filterRow[0], "TerminationDate");

                    rgProviderNetwork.get_masterTableView().get_filterExpressions().clear();

                    if (PartyNum.value != "" || EffectiveDate.value != "" || TerminationDate.value != "") {
                        if (document.getElementById("<%= hfSelectPtyID.ClientID %>").value != "") {
                            BindProviderGrid($find("<%= rgProviderNetwork.ClientID %>"));
                        }
                    }
                    PartyNum.value = "";
                    EffectiveDate.value = "";
                    TerminationDate.value = "";
                }

                function imgRefreshnetwork_OnClientClick(sender, args) {
                    if (document.getElementById("<%= hfSelectPtyID.ClientID %>").value == "") {
                        BindProviderEmptyGrid($find("<%= rgProviderNetwork.ClientID %>"));
                    }
                    else {
                        BindProviderGrid($find("<%= rgProviderNetwork.ClientID %>"));
                    }
                    return false;
                }

                // ========= Network Tab - End ===========//

                // ========= Altkeys Tab - Start ===========//
                var altKeyMode = "";

                function rgAltKeys_OnRowDataBound(sender, args) {
                    if (document.getElementById("<%= hfAltKeySelectID.ClientID %>").value == args.get_item().get_dataItem().objInsID) {
                        sender.get_masterTableView().selectItem(args.get_item().get_element());
                    }
                }
                function rgAltKeys_OnCommand(sender, args) {
                    args.set_cancel(true);
                    if (args.get_commandName() == "InitInsert") {
                        document.getElementById("<%=hfAltKeyValue.clientID %>").value = "";
                        document.getElementById("<%=hfObjValID.clientID %>").value = "";
                        document.getElementById("<%=hfObjInsID.clientID %>").value = "";
                    }
                    if (args.get_commandName() == "Edit") {
                        altKeyMode = "Update";
                        sender.get_masterTableView().selectItem(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].get_element());
                        document.getElementById("<%=hfObjInsID.clientID %>").value = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("objInsID");
                        $find("<%=rdpAltKyEffDate.ClientID %>").get_dateInput().set_value(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("effectivaDate"));
                        $find("<%=rdpAltKyTermDate.ClientID %>").get_dateInput().set_value(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("terminationDate"));
                        $find("<%=rtbAltKeyNotes.ClientID %>").set_value(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("notes"));
                        $find("<%= rwAltKeySave.ClientID %>").set_width("730px");
                        $find("<%= rwAltKeySave.ClientID %>").set_height(document.getElementById("<%= tblAltKeySave.ClientID %>").clientHeight + 60 + "px");
                        $find("<%= rwAltKeySave.ClientID %>").set_title("Edit Alt Key : " + sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("name"));
                        $find("<%= rwAltKeySave.ClientID %>").show();
                        document.getElementById("<%=hfObjValID.ClientID %>").value = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("objValID");
                        $find("<%= rcbName.ClientID%>").set_text(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("name"));
                        $find("<%= rcbName.ClientID%>").set_value(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("objValID"));
                        $find("<%= rcbValue.ClientID%>").set_text(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("objClsValue"));
                    }
                    if (args.get_commandName() == "Delete") {
                        if (confirm("Are you sure you want to delete this Alt Key-" + sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("name") + "?")) {
                            PageMethods.AltKeySave("Delete", sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("objInsID"), "", "", "", "", "", AltKeySaveSuccess, AltKeySaveFailure);
                        }
                    }

                    if ((args.get_commandName() == "Filter" || args.get_commandName() == "Sort")) {
                        BindProviderGrid($find("<%= rgAltKeys.ClientID %>"));
                    }
                }

                function imgRefreshAltKey_OnClientClick(sender) {
                    BindProviderGrid($find("<%= rgAltKeys.ClientID %>"));
                    return false;
                }

                function rcbName_OnClientSelectedIndexChanged(sender, args) {
                    if (sender.get_selectedItem() != null) {
                        document.getElementById("<%=hfAltKeyValue.clientID %>").value = sender.get_selectedItem().get_value();
                        $find("<%=rcbValue.ClientID %>").clearSelection();
                        $find("<%=rcbValue.ClientID %>").clearItems();
                    }
                }

                function rcbValue_OnClientSelectedIndexChanged(sender, args) {
                    if (sender.get_selectedItem() != null)
                        document.getElementById("<%=hfObjValID.clientID %>").value = sender.get_selectedItem().get_value();
                }

                function rcbValue_OnClientDropDownOpened(sender, args) {
                    sender.requestItems();
                }

                function rcbValue_OnClientItemsRequesting(sender, args) {
                    args.get_context()["obj_cls_id"] = document.getElementById("<%=hfAltKeyValue.clientID %>").value;
                }

                function lnkAddRcd_OnClientClick(sender) {
                    if (document.getElementById("<%= hfSelectPtyID.ClientID %>").value == "") {
                        alert("Please select a Party or save if this is a new Party");
                        return false;
                    }
                    else {
                        document.getElementById("<%=hfAltKeyValue.clientID %>").value = "";
                        document.getElementById("<%=hfObjValID.clientID %>").value = "";
                        document.getElementById("<%=hfObjInsID.clientID %>").value = "";
                        altKeyMode = "Insert";
                        $find("<%=rcbName.ClientID %>").clearSelection();
                        $find("<%=rcbName.ClientID %>").clearItems();
                        $find("<%=rcbValue.ClientID %>").clearSelection();
                        $find("<%=rcbValue.ClientID %>").clearItems();
                        $find("<%=rdpAltKyEffDate.ClientID %>").clear();
                        $find("<%=rdpAltKyTermDate.ClientID %>").clear();
                        $find("<%=rtbAltKeyNotes.ClientID %>").clear();
                        $find("<%= rwAltKeySave.ClientID %>").set_title("Add Alt Keys");
                        $find("<%= rcbName.ClientID%>").get_element().style.display = "";
                        $find("<%= rcbValue.ClientID%>").get_element().style.display = "";
                        $find("<%= rwAltKeySave.ClientID %>").show();
                        $find("<%=rcbName.ClientID %>").get_inputDomElement().focus();
                        return false;
                    }
                }

                function rwAltKeySave_OnClientShow(sender, args) {
                    if (document.getElementById("<%= tblAltKeySave.ClientID %>") != null) {
                        $find("<%= rwAltKeySave.ClientID %>").set_height(document.getElementById("<%= tblAltKeySave.ClientID %>").clientHeight + 60 + "px");
                    }
                }

                function rwAltKeySave_OnClientClose(sender, args) {
                    $find("<%=rcbName.ClientID %>").clearSelection();
                    $find("<%=rcbName.ClientID %>").clearItems();
                    $find("<%=rcbValue.ClientID %>").clearSelection();
                    $find("<%=rcbValue.ClientID %>").clearItems();
                    $find("<%=rdpAltKyEffDate.ClientID %>").clear();
                    $find("<%=rdpAltKyTermDate.ClientID %>").clear();
                    $find("<%=rtbAltKeyNotes.ClientID %>").clear();

                    document.getElementById("<%=hfAltKeyValue.clientID %>").value = "";
                    document.getElementById("<%=hfObjValID.clientID %>").value = "";
                    document.getElementById("<%=hfObjInsID.clientID %>").value = "";
                }

                function rbAltKeySave_OnClientClicked(sender, args) {
                    if (!Page_ClientValidate("vgAltKeys")) {
                        Page_BlockSubmit = false;
                    }
                    else {
                        var AltKeyTermDate = "";
                        if (($find("<%=rdpAltKyTermDate.ClientID %>").get_selectedDate() != null) && ($find("<%=rdpAltKyTermDate.ClientID %>").get_selectedDate() != "")) {
                            AltKeyTermDate = $find("<%=rdpAltKyTermDate.ClientID %>").get_selectedDate().format("dd-MMM-yyyy");
                        }

                        $find("<%= ralpProvider.ClientID %>").show("<%= tblAltKeySave.ClientID %>");
                        PageMethods.AltKeySave(altKeyMode, document.getElementById("<%=hfObjInsID.clientID %>").value, document.getElementById("<%=hfObjValID.ClientID %>").value, $find("<%=rdpAltKyEffDate.ClientID %>").get_selectedDate().format("dd-MMM-yyyy"), AltKeyTermDate, $find("<%=rtbAltKeyNotes.ClientID %>").get_value(), document.getElementById("<%=hfSelectPtyID.ClientID %>").value, AltKeySaveSuccess, AltKeySaveFailure);
                    }
                }

                function AltKeySaveSuccess(result) {
                    $find("<%= ralpProvider.ClientID %>").hide("<%= tblAltKeySave.ClientID %>");
                    if (result.split("|")[0] == "SUCCESS") {
                        $find("<%= rwAltKeySave.ClientID %>").close();
                        document.getElementById("<%=hfAltKeySelectID.ClientID %>").value = result.split("|")[1];
                        BindProviderGrid($find("<%= rgAltKeys.ClientID %>"));
                    }
                    else {
                        alert(result.split("|")[0]);
                    }
                }

                function AltKeySaveFailure(result) {
                    $find("<%= ralpProvider.ClientID %>").hide("<%= tblAltKeySave.ClientID %>");
                    alert(result.get_message());
                }


                function rbAltKeyCancel_OnClientClicked(sender, args) {
                    $find("<%= rwAltKeySave.ClientID %>").close();
                    return false;
                }

                function LnkAltkeyShowFilter_OnClientClick(sender, args) {
                    if (sender.innerHTML == "Show Filter") {
                        $find("<%= rgAltKeys.ClientID%>").get_masterTableView().showFilterItem();
                        sender.innerHTML = "Hide Filter";
                        $telerik.findElement($find("<%= rgAltKeys.ClientID%>").get_element(), "LnkAltkeyClearFilter").style.display = "";
                    }
                    else {
                        $find("<%= rgAltKeys.ClientID%>").get_masterTableView().hideFilterItem();
                        sender.innerHTML = "Show Filter";
                        $telerik.findElement($find("<%= rgAltKeys.ClientID%>").get_element(), "LnkAltkeyClearFilter").style.display = "none";
                        ClearAltKeyFilterGroups();
                    }
                    return false;
                }

                function LnkAltkeyClearFilter_OnClientClick(sender) {
                    ClearAltKeyFilterGroups();
                    return false;
                }

                function ClearAltKeyFilterGroups() {
                    var rgAltKeys = $find("<%= rgAltKeys.ClientID%>");
                    var filterRow = $telerik.$(rgAltKeys.get_element()).find(".rgFilterRow");
                    var name = $telerik.findElement(filterRow[0], "name");
                    var objClsValue = $telerik.findElement(filterRow[0], "objClsValue");
                    var notes = $telerik.findElement(filterRow[0], "notes");
                    var effectivaDate = $telerik.findElement(filterRow[0], "effectivaDate");
                    var terminationDate = $telerik.findElement(filterRow[0], "terminationDate");


                    rgAltKeys.get_masterTableView().get_filterExpressions().clear();

                    if (name.value != "" || objClsValue.value != "" || notes.value != "" || effectivaDate.value != "" || terminationDate.value != "") {
                        if (document.getElementById("<%= hfSelectPtyID.ClientID %>").value != "") {
                            BindProviderGrid($find("<%= rgAltKeys.ClientID %>"));
                        }
                    }
                    name.value = "";
                    objClsValue.value = "";
                    notes.value = "";
                    effectivaDate.value = "";
                    terminationDate.value = "";
                }

                function imgRefreshAltKey_OnClientClick(sender, args) {
                    if (document.getElementById("<%= hfSelectPtyID.ClientID %>").value == "") {
                        BindProviderEmptyGrid($find("<%= rgAltKeys.ClientID %>"));
                    }
                    else {
                        BindProviderGrid($find("<%= rgAltKeys.ClientID %>"));
                    }
                    return false;
                }

                // ========= Altkeys Tab - End ===========//  

                // ========= Affiliaion Tab - start ===========//
                function rgProviderAffiliations_OnCommand(sender, args) {
                    args.set_cancel(true);
                    if ((args.get_commandName() == "Filter" || args.get_commandName() == "Sort" || args.get_commandName() == "Page" || args.get_commandName() == "PageSize")) {
                        BindProviderGrid($find("<%= rgProviderAffiliations.ClientID %>"));
                    }
                    if (args.get_commandName() == "Edit") {
                        AffType = "UPDATE";
                        var TIN = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("TIN");
                        sender.get_masterTableView().selectItem(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].get_element());
                        document.getElementById("<%= hfAffiliation.ClientID %>").value = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("pro_hos_id")
                        var rcbAffliationSSN = $find("<%= rcbAffliationSSN.ClientID %>");
                        rcbAffliationSSN.set_text(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("TIN"));
                        rcbAffliationSSN.set_value(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("Hospitalid"));
                        $find("<%= rtbAffiPtyId.ClientID %>").set_value(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("Hospitalid"));
                        $find("<%= rtbAffiName.ClientID %>").set_value(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("Name"));
                        $find("<%=rdpProvEffDate.ClientID %>").get_dateInput().set_value(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("EffDate"));
                        var TermDate = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("TermDate");
                        if (TermDate != "" || TermDate != null)
                            $find("<%=rdpProvTermDate.ClientID %>").get_dateInput().set_value(TermDate);
                        else
                            $find("<%=rdpProvTermDate.ClientID %>").get_dateInput().set_value("");
                        $find("<%= rwAffiliation.ClientID %>").set_title("Edit Affiliation : " + sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("TIN"));
                        $find("<%= rwAffiliation.ClientID %>").show();
                    }

                    if (args.get_commandName() == "Delete") {
                        AffType = "DELETE";
                        var rcbAffliationSSN = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("TIN");
                        var pro_hos_id = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("pro_hos_id");

                        if (confirm("Are you sure you want to delete the TIN - " + rcbAffliationSSN + "?")) {
                            PageMethods.AffiliationSave(AffType, pro_hos_id, "", "", "", "", GetAffiliationSuccess, GetProviderFailure);
                        }

                    }
                }
                function rgProviderAffiliations_OnRowDataBound(sender, args) {
                    if (document.getElementById("hfAffiliation").value == args.get_item().get_dataItem().pro_hos_id) {
                        sender.get_masterTableView().selectItem(args.get_item().get_element());
                    }
                }
                function lbAffiliationAddNewRecord_OnClientClick(sender, args) {
                    if (document.getElementById("<%= hfSelectPtyID.ClientID %>").value == "") {
                        alert("Please select a Party or save if this is a new Party");
                        return false;
                    }
                    else {
                        AffType = "INSERT";
                        document.getElementById("<%= hfAffiliation.ClientID %>").value = "";
                        $find("<%= rwAffiliation.ClientID %>").set_title("Add Affiliation");
                        $find("<%= rwAffiliation.ClientID %>").show();
                        $find("<%= rcbAffliationSSN.ClientID %>").get_inputDomElement().focus();
                        return false;
                    }
                }

                function imgRefreshAffiliation_OnClientClick(sender, args) {
                    BindProviderGrid($find("<%= rgProviderAffiliations.ClientID %>"));
                    return false;
                }

                function rcbAffliationSSN_OnClientItemsRequesting(sender, args) {
                    args.get_context()["matchStr"] = sender.get_text();
                }

                function rcbAffliationSSN_OnClientSelectedIndexChanged(sender, args) {
                    if (sender.get_selectedItem() != null) {
                        $find(sender.get_id().replace("rcbAffliationSSN", "rtbAffiName")).set_value(sender.get_selectedItem().get_attributes().getAttribute("name"));
                        $find(sender.get_id().replace("rcbAffliationSSN", "rtbAffiPtyId")).set_value(sender.get_selectedItem().get_attributes().getAttribute("pty_id"));
                    }
                }

                function rcbAffliationSSN_OnClientDropDownClosed(sender, args) {
                    if (sender.get_text() == "") {
                        $find(sender.get_id().replace("rcbAffliationSSN", "rtbAffiName")).set_value("");
                        $find(sender.get_id().replace("rcbAffliationSSN", "rtbAffiPtyId")).set_value("");
                    }
                }

                function rbAffiSave_OnClientClicked(sender, args) {
                    if (!Page_ClientValidate("vgProvAffiliation")) {
                        Page_BlockSubmit = false;
                    }
                    else {
                        $find("<%= ralpProvider.ClientID %>").show("<%= tblAffiliation.ClientID %>");
                        var rdpProvEffDate = $find("<%= rdpProvEffDate.ClientID %>").get_selectedDate().format("dd-MMM-yy");
                        var rdpProvTermDate = $find("<%= rdpProvTermDate.ClientID %>").get_selectedDate();
                        if (rdpProvTermDate != null) {
                            rdpProvTermDate = rdpProvTermDate.format("dd-MMM-yy");
                        }
                        var HospID = $find("<%= rcbAffliationSSN.ClientID %>").get_value();
                        PageMethods.AffiliationSave(AffType, document.getElementById("<%= hfAffiliation.ClientID %>").value, HospID, rdpProvEffDate, rdpProvTermDate, document.getElementById("<%=hfSelectPtyID.ClientID %>").value, GetAffiliationSuccess, GetProviderFailure);
                    }
                }

                function GetAffiliationSuccess(result) {
                    if (result.split("|")[0] == "SUCCESS") {
                        $find("<%= rwAffiliation.ClientID %>").close();
                        document.getElementById("<%= hfAffiliation.ClientID %>").value = result.split("|")[1];
                        BindProviderGrid($find("<%= rgProviderAffiliations.ClientID %>"));
                    }
                    else {
                        alert(result.split("|")[1]);
                    }
                    $find("<%= ralpProvider.ClientID %>").hide("<%= tblAffiliation.ClientID %>");
                }

                function rbAffiCancel_OnClientClicked(sender, args) {
                    $find("<%= rwAffiliation.ClientID %>").close();
                }

                function rwAffiliation_OnClientClose(sender, args) {
                    AffType = "";
                    $find("<%= rcbAffliationSSN.ClientID %>").set_value("");
                    $find("<%= rcbAffliationSSN.ClientID %>").set_text("");
                    $find("<%= rtbAffiName.ClientID %>").set_value("");
                    $find("<%= rtbAffiPtyId.ClientID %>").set_value("");
                    $find("<%= rdpProvEffDate.ClientID %>").set_selectedDate(null);
                    $find("<%= rdpProvTermDate.ClientID %>").set_selectedDate(null);
                }



                function LnkAffShowFilter_OnClientClick(sender, args) {
                    if (sender.innerHTML == "Show Filter") {
                        $find("<%= rgProviderAffiliations.ClientID%>").get_masterTableView().showFilterItem();
                        sender.innerHTML = "Hide Filter";
                        $telerik.findElement($find("<%= rgProviderAffiliations.ClientID%>").get_element(), "LnkAffClearFilter").style.display = "";
                    }
                    else {
                        $find("<%= rgProviderAffiliations.ClientID%>").get_masterTableView().hideFilterItem();
                        sender.innerHTML = "Show Filter";
                        $telerik.findElement($find("<%= rgProviderAffiliations.ClientID%>").get_element(), "LnkAffClearFilter").style.display = "none";
                        ClearAffFilterGroups();
                    }
                    return false;
                }

                function LnkAffClearFilter_OnClientClick(sender) {
                    ClearAffFilterGroups();
                    return false;
                }

                function ClearAffFilterGroups() {
                    var rgProviderAffiliations = $find("<%= rgProviderAffiliations.ClientID%>");
                    var filterRow = $telerik.$(rgProviderAffiliations.get_element()).find(".rgFilterRow");
                    var TIN = $telerik.findElement(filterRow[0], "TIN");
                    var Name = $telerik.findElement(filterRow[0], "Name");
                    var EffDate = $telerik.findElement(filterRow[0], "EffDate");
                    var TermDate = $telerik.findElement(filterRow[0], "TermDate");
                    var Hospitalid = $telerik.findElement(filterRow[0], "Hospitalid");


                    rgProviderAffiliations.get_masterTableView().get_filterExpressions().clear();

                    if (TIN.value != "" || Name.value != "" || EffDate.value != "" || TermDate.value != "" || Hospitalid.value != "") {
                        if (document.getElementById("<%= hfSelectPtyID.ClientID %>").value != "") {
                            BindProviderGrid($find("<%= rgProviderAffiliations.ClientID %>"));
                        }
                    }
                    TIN.value = "";
                    Name.value = "";
                    EffDate.value = "";
                    TermDate.value = "";
                    Hospitalid.value = "";
                }

                function imgRefreshAffiliation_OnClientClick(sender, args) {
                    if (document.getElementById("<%= hfSelectPtyID.ClientID %>").value == "") {
                        BindProviderEmptyGrid($find("<%= rgProviderAffiliations.ClientID %>"));
                    }
                    else {
                        BindProviderGrid($find("<%= rgProviderAffiliations.ClientID %>"));
                    }
                    return false;
                }

                // ========= Affiliaion Tab - End ===========//

                // ========= ProviderCredentials Tab - start ===========//
                var Credentials = "";

                function lbCredAdd_OnClientClick(sender) {
                    if (document.getElementById("<%= hfSelectPtyID.ClientID %>").value == "") {
                        alert("Please select a Party or save if this is a new Party");
                        return false;
                    }
                    else {
                        document.getElementById("<%=hfCredentialID.ClientID %>").value = "";
                        Credentials = "INSERT";
                        $find("<%= rwCredential.ClientID %>").set_title("Add Credential");
                        $find("<%=rwCredential.ClientID %>").show();
                        $find("<%=rcbCredentials.ClientID %>").get_inputDomElement().focus();
                        return false;
                    }
                }

                function rgProviderCredentials_OnCommand(sender, args) {
                    args.set_cancel(true);
                    if (args.get_commandName() == "Sort" || args.get_commandName() == "Filter") {
                        BindProviderGrid($find("<%= rgProviderCredentials.ClientID %>"));
                    }

                    if (args.get_commandName() == "Delete") {
                        if (confirm("Are you sure you want to delete the Credential -" + sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("Name") + "?")) {
                            PageMethods.Credentialsave("DELETE", sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("pc_id"), "", "", CredentialSaveSuccess, GetProviderFailure);
                        }
                    }
                }

                function rbCreCancel_OnClientClicked(sender, args) {
                    $find("<%= rwCredential.ClientID %>").close();
                }

                function rwCredential_OnClientClose(sender, args) {
                    $find("<%=rcbCredentials.ClientID %>").clearSelection();
                    $find("<%=rtbCreCode.ClientID %>").clear();
                    document.getElementById("<%= hfCredentialID.ClientID%>").value = "";
                }

                function rcbCredentials_OnClientDropDownClosed(sender, args) {
                    if (sender.get_selectedItem() == null) {
                        $find(sender.get_id().replace("rcbCredentials", "rtbCreCode")).set_value("");
                    }
                }

                function rcbCredentials_OnClientSelectedIndexChanged(sender, args) {
                    if (sender.get_selectedItem() != null) {
                        $find(sender.get_id().replace("rcbCredentials", "rtbCreCode")).set_value(sender.get_selectedItem().get_attributes().getAttribute("code"));
                    }
                }
                function rgProviderCredentials_OnRowDataBound(sender, args) {
                    if (document.getElementById("<%= hfCredentialID.ClientID %>").value == args.get_item().get_dataItem().pc_id) {
                        sender.get_masterTableView().selectItem(args.get_item().get_element());
                    }
                }



                function rbCreSave_OnClientClicked(sender, args) {
                    if (!Page_ClientValidate("vgProvCredentials")) {
                        Page_BlockSubmit = false;
                    }
                    else {
                        $find("<%= ralpProvider.ClientID %>").show("<%= tblCredentials.ClientID %>");
                        PageMethods.Credentialsave(Credentials, document.getElementById("<%= hfCredentialID.ClientID%>").value, $find("<%=rcbCredentials.ClientID %>").get_value(), document.getElementById("<%=hfSelectPtyID.ClientID %>").value, CredentialSaveSuccess, GetProviderFailure);
                    }
                }
                function CredentialSaveSuccess(result) {
                    if (result.split("|")[0] == "SUCCESS") {
                        $find("<%= rwCredential.ClientID %>").close();
                        document.getElementById("<%=hfCredentialID.ClientID %>").value = result.split("|")[1];
                        BindProviderGrid($find("<%= rgProvidercredentials.ClientID %>"));
                    }
                    else {
                        alert(result.split("|")[1]);
                    }
                    $find("<%= ralpProvider.ClientID %>").hide("<%= tblCredentials.ClientID %>");
                }

                function LnkCredentShowFilter_OnClientClick(sender, args) {
                    if (sender.innerHTML == "Show Filter") {
                        $find("<%= rgProvidercredentials.ClientID%>").get_masterTableView().showFilterItem();
                        sender.innerHTML = "Hide Filter";
                        $telerik.findElement($find("<%= rgProvidercredentials.ClientID%>").get_element(), "LnkCredentClearFilter").style.display = "";
                    }
                    else {
                        $find("<%= rgProvidercredentials.ClientID%>").get_masterTableView().hideFilterItem();
                        sender.innerHTML = "Show Filter";
                        $telerik.findElement($find("<%= rgProvidercredentials.ClientID%>").get_element(), "LnkCredentClearFilter").style.display = "none";
                        ClearCredentFilterGroups();
                    }
                    return false;
                }

                function LnkCredentClearFilter_OnClientClick(sender) {
                    ClearCredentFilterGroups();
                    return false;
                }

                function ClearCredentFilterGroups() {
                    var rgProvidercredentials = $find("<%= rgProvidercredentials.ClientID%>");
                    var filterRow = $telerik.$(rgProvidercredentials.get_element()).find(".rgFilterRow");
                    var Name = $telerik.findElement(filterRow[0], "Name");
                    var Code = $telerik.findElement(filterRow[0], "Code");

                    rgProvidercredentials.get_masterTableView().get_filterExpressions().clear();

                    if (Name.value != "" || Code.value != "") {
                        if (document.getElementById("<%= hfSelectPtyID.ClientID %>").value != "") {
                            BindProviderGrid($find("<%= rgProvidercredentials.ClientID %>"));
                        }
                    }
                    Name.value = "";
                    Code.value = "";
                }

                function imgRefreshCredential_OnClientClick(sender, args) {
                    if (document.getElementById("<%= hfSelectPtyID.ClientID %>").value == "") {
                        BindProviderEmptyGrid($find("<%= rgProvidercredentials.ClientID %>"));
                    }
                    else {
                        BindProviderGrid($find("<%= rgProvidercredentials.ClientID %>"));
                    }
                    return false;
                }

                // ========= ProviderCredentials Tab - End ===========//

                // ========= Alias Tab - Start ===========//
                var alias = "";
                function rgAlias_OnCommand(sender, args) {
                    args.set_cancel(true);

                    if ((args.get_commandName() == "Filter" || args.get_commandName() == "Sort")) {
                        BindProviderGrid($find("<%= rgAlias.ClientID %>"));
                    }

                    if (args.get_commandName() == "Edit") {
                        alias = "UPDATE";
                        var AliasType = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("AliasType");
                        sender.get_masterTableView().selectItem(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].get_element());
                        document.getElementById("<%= hfAlias.ClientID %>").value = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("pty_als_id");
                        var rcbProviderAliasType = $find("<%= rcbProviderAliasType.ClientID %>");
                        rcbProviderAliasType.set_text(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].get_dataItem()["AliasType"]);
                        rcbProviderAliasType.set_value(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].get_dataItem()["pty_als_typ_id"]);
                        $find("<%= rtbAliDescription.ClientID %>").set_value(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("Description"));
                        $find("<%= rtbAlias.ClientID %>").set_value(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("ptyAlias"));
                        $find("<%= rwAlias.ClientID %>").set_title("Edit Alias Type: " + sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("AliasType"));
                        $find("<%= rwAlias.ClientID %>").show();
                        $find("<%= rcbProviderAliasType.ClientID %>").get_inputDomElement().focus();
                    }

                    if (args.get_commandName() == "Delete") {
                        if (confirm("Are you sure you want to delete the Alias Type - " + sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("AliasType") + "?")) {
                            PageMethods.AliasSave("DELETE", sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("pty_als_id"), "", "", "", GetAliassavesuccess, GetProviderFailure);
                        }
                    }
                }

                function rgAlias_OnRowDataBound(sender, args) {
                    if (document.getElementById("<%= hfAlias.ClientID %>").value == args.get_item().get_dataItem().pty_als_id) {
                        sender.get_masterTableView().selectItem(args.get_item().get_element());
                    }
                }

                function lbAliasAdd_OnClientClick(sender) {
                    if (document.getElementById("<%= hfSelectPtyID.ClientID %>").value == "") {
                        alert("Please select a Party or save if this is a new Party");
                        return false;
                    }
                    else {
                        alias = "INSERT";
                        document.getElementById("<%= hfAlias.ClientID %>").value = "";
                        $find("<%= rwAlias.ClientID %>").set_title("Add Alias");
                        $find("<%= rwAlias.ClientID %>").show();
                        $find("<%= rcbProviderAliasType.ClientID %>").get_inputDomElement().focus();
                        return false;
                    }
                }

                function rwAlias_OnClientClose(sender, args) {
                    $find("<%= rcbProviderAliasType.ClientID %>").clearSelection();
                    $find("<%= rcbProviderAliasType.ClientID %>").get_items().clear();
                    $find("<%= rtbAliDescription.ClientID %>").clear();
                    $find("<%= rtbAlias.ClientID %>").clear();
                    document.getElementById("<%= hfAlias.ClientID %>").value = "";
                }

                function imgRefreshAlias_OnClientClick(sender, args) {
                    BindProviderGrid($find("<%= rgAlias.ClientID %>"));
                    return false;
                }

                function rbAliCancel_OnClientClicked(sender, args) {
                    $find("<%= rwAlias.ClientID %>").close();
                }

                function rbAliSave_OnClientClicked(sender, args) {
                    if (!Page_ClientValidate("vgProviderAlias")) {
                        Page_BlockSubmit = false;
                    }
                    else {
                        $find("<%= ralpProvider.ClientID %>").show("<%= tblAlias.ClientID %>");
                        PageMethods.AliasSave(alias, document.getElementById("<%= hfAlias.ClientID %>").value, document.getElementById("<%=hfSelectPtyID.ClientID %>").value, $find("<%= rcbProviderAliasType.ClientID %>").get_value(), $find("<%=rtbAlias.ClientID %>").get_value(), GetAliassavesuccess, GetProviderFailure);
                    }
                }

                function GetAliassavesuccess(result) {
                    if (result.split("|")[0] == "SUCCESS") {
                        $find("<%= rwAlias.ClientID %>").close();
                        document.getElementById("<%= hfAlias.ClientID %>").value = result.split("|")[1];
                        BindProviderGrid($find("<%= rgAlias.ClientID %>"));
                    }
                    else {
                        alert(result.split("|")[1]);
                    }
                    $find("<%= ralpProvider.ClientID %>").hide("<%= tblAlias.ClientID %>");
                }

                function rcbProviderAliasCode_OnClientSelectedIndexChanged(sender, args) {
                    if (sender.get_selectedItem() != null) {
                        $find(sender.get_id().replace("rcbProviderAliasType", "rtbAliDescription")).set_value(sender.get_selectedItem().get_attributes().getAttribute("description"));
                    }
                }
                function rcbProviderAliasType_OnClientDropDownClosed(sender, args) {
                    if (sender.get_selectedItem() == null) {
                        $find(sender.get_id().replace("rcbProviderAliasType", "rtbAliDescription")).set_value("");
                    }
                }

                function LnkAliasShowFilter_OnClientClick(sender, args) {
                    if (sender.innerHTML == "Show Filter") {
                        $find("<%= rgAlias.ClientID%>").get_masterTableView().showFilterItem();
                        sender.innerHTML = "Hide Filter";
                        $telerik.findElement($find("<%= rgAlias.ClientID%>").get_element(), "LnkAliasClearFilter").style.display = "";
                    }
                    else {
                        $find("<%= rgAlias.ClientID%>").get_masterTableView().hideFilterItem();
                        sender.innerHTML = "Show Filter";
                        $telerik.findElement($find("<%= rgAlias.ClientID%>").get_element(), "LnkAliasClearFilter").style.display = "none";
                        ClearAliasFilterGroups();
                    }
                    return false;
                }

                function LnkAliasClearFilter_OnClientClick(sender) {
                    ClearAliasFilterGroups();
                    return false;
                }

                function ClearAliasFilterGroups() {
                    var rgAlias = $find("<%= rgAlias.ClientID%>");
                    var filterRow = $telerik.$(rgAlias.get_element()).find(".rgFilterRow");
                    var AliasType = $telerik.findElement(filterRow[0], "AliasType");
                    var Description = $telerik.findElement(filterRow[0], "Description");
                    var ptyAlias = $telerik.findElement(filterRow[0], "ptyAlias");

                    rgAlias.get_masterTableView().get_filterExpressions().clear();

                    if (AliasType.value != "" || Description.value != "" || ptyAlias.value != "") {
                        if (document.getElementById("<%= hfSelectPtyID.ClientID %>").value != "") {
                            BindProviderGrid($find("<%= rgAlias.ClientID %>"));
                        }
                    }
                    AliasType.value = "";
                    Description.value = "";
                    ptyAlias.value = "";
                }

                function imgRefreshAlias_OnClientClick(sender, args) {
                    if (document.getElementById("<%= hfSelectPtyID.ClientID %>").value == "") {
                        BindProviderEmptyGrid($find("<%= rgAlias.ClientID %>"));
                    }
                    else {
                        BindProviderGrid($find("<%= rgAlias.ClientID %>"));
                    }
                    return false;
                }
                // ========= Alias Tab - End ===========//

            </script>
        </telerik:RadScriptBlock>
        <telerik:RadAjaxLoadingPanel ID="ralpProvider" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadScriptManager ID="rsmProvider" runat="server" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js" />
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js" />
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js" />
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxManager ID="ramProvider" runat="server">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblAttachmtDetails">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblAttachmtDetails" LoadingPanelID="ralpProvider" />
                        <telerik:AjaxUpdatedControl ControlID="tblAttachmtDtl" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <table id="tblProvider" runat="server" width="100%" style="table-layout: fixed;">
            <tr>
                <td>
                    <table width="100%">
                        <tr>
                            <td valign="top" style="width: 70px">
                                <asp:ImageButton ID="FindButton" runat="server" Height="18px" Width="18px" ImageUrl="~/Picture/FindImage.jpg"
                                    ToolTip="Search Provider" OnClientClick="return SearchBtn_OnClientClicked(this)" />&nbsp;&nbsp;&nbsp;
                                <asp:ImageButton ID="InsertAddButton" runat="server" Height="18px" Width="18px" ToolTip="Add New Provider"
                                    ImageUrl="~/Picture/AddRecord.gif" OnClientClick="return AddProvider_OnClientClick(this);"
                                    CommandName="Add" />
                            </td>
                            <td align="left" valign="top" style="width: 50px">
                                <asp:Label ID="lbltin" runat="server" Text="TIN/SSN"></asp:Label>
                            </td>
                            <td valign="top" style="width: 160px">
                                <telerik:RadTextBox ID="rtbFID" runat="server" Width="140px" MaxLength="12" ClientEvents-OnKeyPress="RestrictEnterKey"
                                    onkeydown="PreventBackSpaceTemp(this, event);" TabIndex="1" Style="text-transform: uppercase">
                                </telerik:RadTextBox>
                                <asp:Label ID="lblfid" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                <asp:RequiredFieldValidator ID="rfvfid" ControlToValidate="rtbFID" runat="server"
                                    Display="Dynamic" ForeColor="Red" ErrorMessage="<br>Please enter TIN/SSN" ValidationGroup="ValidateProvider"></asp:RequiredFieldValidator>
                            </td>
                            <td align="left" valign="top" style="width: 75px">
                                <asp:Label ID="lblnpi" runat="server" Text="NPI Number"></asp:Label>
                            </td>
                            <td align="left" valign="top" style="width: 30px">
                                <telerik:RadTextBox ID="rtbnpi" runat="server" Width="150px" MaxLength="80" ClientEvents-OnKeyPress="RestrictEnterKey"
                                    onkeydown="PreventBackSpaceTemp(this, event);" TabIndex="2" Style="text-transform: uppercase">
                                </telerik:RadTextBox>
                            </td>
                        </tr>
                        <tr>
                            <td valign="top" style="width: 70px">
                                <asp:ImageButton ID="imgNotes" runat="server" ImageUrl="~/Picture/Notes.png" Width="18px"
                                    ToolTip="Notes" Height="18px" OnClientClick="return imgNotes_OnClientClick(this);" />
                                <asp:ImageButton ID="imgWarnNotes" runat="server" ImageUrl="~/Picture/Warnnotes.png"
                                    Width="18px" Height="18px" ToolTip="Warn Notes" Style="display: none" OnClientClick="return imgNotes_OnClientClick(this);" />&nbsp;&nbsp;&nbsp;
                                <asp:ImageButton ID="ImgAttachButton" runat="server" Height="18px" Width="18px" ImageUrl="~/Picture/paper_clip.png"
                                    ToolTip="Attachments" OnClientClick="return ImgAttachButton_OnClientClick(this);" />
                            </td>
                            <td align="left" valign="top" style="width: 50px">
                                <asp:Label ID="lblname" runat="server" Text="Name"></asp:Label>
                            </td>
                            <td valign="top" style="width: 160px">
                                <telerik:RadTextBox ID="rtbname" runat="server" Width="140px" MaxLength="40" ClientEvents-OnKeyPress="RestrictEnterKey"
                                    onkeydown="PreventBackSpaceTemp(this, event);" TabIndex="3" Style="text-transform: uppercase">
                                </telerik:RadTextBox>
                                <asp:Label ID="lblvalname" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                <asp:RequiredFieldValidator ID="rfvname" ControlToValidate="rtbName" runat="server"
                                    ForeColor="Red" Display="Dynamic" ErrorMessage="Please enter Name" ValidationGroup="ValidateProvider"></asp:RequiredFieldValidator>
                            </td>
                            <td align="left" valign="top" style="width: 75px">
                                <asp:Label ID="lblfirstname" runat="server" Text="First Name"></asp:Label>
                            </td>
                            <td align="left" valign="top" style="width: 30px">
                                <telerik:RadTextBox ID="rtbfirstname" runat="server" Width="150px" MaxLength="40"
                                    ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                    TabIndex="4" Style="text-transform: uppercase">
                                </telerik:RadTextBox>
                            </td>
                            <td align="left" valign="top" style="width: 30px">
                                <asp:Label ID="lblMI" runat="server" Text="MI"></asp:Label>
                            </td>
                            <td td align="left" valign="top" style="width: 20px">
                                <telerik:RadTextBox ID="rtbMiddle" runat="server" Width="50px" MaxLength="10" ClientEvents-OnKeyPress="RestrictEnterKey"
                                    onkeydown="PreventBackSpaceTemp(this, event);" TabIndex="5" Style="text-transform: uppercase">
                                </telerik:RadTextBox>
                            </td>
                        </tr>
                        <tr>
                            <td valign="top" width="50px">
                            </td>
                            <td align="left" valign="top" style="width: 50px">
                                <asp:Label ID="lblinsPtyid" runat="server" Text="Pty ID"></asp:Label>
                            </td>
                            <td valign="top" style="width: 160px">
                                <telerik:RadNumericTextBox ID="rntbptyid" runat="server" Width="140px" Type="Number"
                                    ReadOnly="true" NumberFormat-DecimalDigits="0" ClientEvents-OnKeyPress="RestrictEnterKey"
                                    NumberFormat-GroupSeparator="" onkeydown="PreventBackSpaceTemp(this, event);"
                                    TabIndex="6">
                                </telerik:RadNumericTextBox>
                            </td>
                            <td align="left" valign="top" style="width: 75px">
                                <asp:Label ID="lblgender" runat="server" Text="Gender"></asp:Label>
                            </td>
                            <td align="left" valign="top" style="width: 30px">
                                <telerik:RadComboBox ID="rcbgender" runat="server" TabIndex="7" Width="80px" MarkFirstMatch="true"
                                    Filter="StartsWith" OnClientKeyPressing="Provider_OnClientKeyPressing" AppendDataBoundItems="true">
                                    <Items>
                                        <telerik:RadComboBoxItem Text="Male" Selected="true" Value="M" />
                                        <telerik:RadComboBoxItem Text="Female" Value="F" />
                                    </Items>
                                </telerik:RadComboBox>
                                <asp:Label ID="lblnoneditgender" runat="server" Visible="false" SkinID="NoBold"></asp:Label>
                            </td>
                            <td align="left" valign="top" style="width: 30px">
                                <asp:Label ID="lblcategory" runat="server" Text="Category"></asp:Label>
                            </td>
                            <td align="left" valign="top" style="width: 20px">
                                <telerik:RadComboBox ID="rcbcategory" runat="server" AutoPostBack="false" Width="120px"
                                    MarkFirstMatch="true" Filter="StartsWith" OnClientKeyPressing="Provider_OnClientKeyPressing"
                                    TabIndex="8">
                                    <Items>
                                        <telerik:RadComboBoxItem Text="Select" Value="" />
                                        <telerik:RadComboBoxItem Text="SPECIALIST" Value="SPECIALIST" />
                                        <telerik:RadComboBoxItem Text="PCP" Value="PCP" />
                                        <telerik:RadComboBoxItem Text="HOSPITAL" Value="HOSPITAL" />
                                        <telerik:RadComboBoxItem Text="ANCILLARY" Value="ANCILLARY" />
                                    </Items>
                                </telerik:RadComboBox>
                                <asp:Label ID="lblnoneditCategory" runat="server" Visible="false" SkinID="NoBold"></asp:Label>
                            </td>
                            <td style="padding-left: 70px" valign="top" align="left">
                                <telerik:RadButton ID="rbProviderJournal" runat="server" Text="Journal" Width="100px"
                                    OnClientClicked="rbProviderJournal_ClientClicked" Value="provider" AutoPostBack="false">
                                </telerik:RadButton>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
            <tr>
                <td>
                    <table>
                        <tr>
                            <td valign="top" style="width: 70px">
                            </td>
                            <td align="left" valign="top" style="width: 50px">
                            </td>
                            <td valign="top" style="width: 160px">
                            </td>
                            <td align="center" style="width: 55px">
                                <telerik:RadButton ID="rbProviderInsert" runat="server" Text="Save" CommandName="PerformInsert"
                                    AutoPostBack="false" ValidationGroup="ValidateProvider" TabIndex="9" ToolTip="Save"
                                    OnClientClicking="rbProviderInsert_OnClientClicking">
                                </telerik:RadButton>
                            </td>
                            <td align="center" style="width: 55px">
                                <telerik:RadButton ID="rbProviderSaveCancel" runat="server" Text="Cancel" CommandName="Cancel"
                                    ToolTip="Cancel" TabIndex="10" OnClientClicking="rbProviderSaveCancel_OnClientClicking"
                                    AutoPostBack="false">
                                </telerik:RadButton>
                            </td>
                            <td align="center" style="width: 75px">
                                <telerik:RadButton ID="rbProviderUpdate" runat="server" Text="Update" CommandName="Update"
                                    AutoPostBack="false" ToolTip="Update" TabIndex="10" Width="60px" OnClientClicking="rbProviderUpdate_OnClientClicking">
                                </telerik:RadButton>
                            </td>
                            <td align="center" style="width: 55px">
                                <telerik:RadButton ID="rbProviderUpdateCancel" runat="server" Text="Cancel" CommandName="Cancel"
                                    ToolTip="Cancel" TabIndex="10" OnClientClicking="rbProviderUpdateCancel_OnClientClicking"
                                    AutoPostBack="false">
                                </telerik:RadButton>
                            </td>
                            <td align="center" style="width: 75px">
                                <telerik:RadButton ID="rbProviderDelete" runat="server" Text="Delete" CommandName="Delete"
                                    AutoPostBack="false" ToolTip="Delete" TabIndex="11" Width="60px" OnClientClicking="rbProviderDelete_OnClientClicking">
                                </telerik:RadButton>
                            </td>
                        </tr>
                        <tr>
                            <td>
                            </td>
                            <td>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
            <tr>
                <td>
                    <table id="tblProvidertabs" runat="server">
                        <tr>
                            <td>
                                <telerik:RadTabStrip ID="rtsProviderTabs" runat="server" MultiPageID="rmpProviderTabs"
                                    AutoPostBack="false" SelectedIndex="0" OnClientTabSelected="rtsProviderTabs_OnClientTabSelected">
                                    <Tabs>
                                        <telerik:RadTab Text="Address" runat="server" PageViewID="rpvProvAddress" Value="ProvAddress"
                                            Selected="true">
                                        </telerik:RadTab>
                                        <telerik:RadTab Text="Contact Info" PageViewID="rpvProvContactInfo" Value="ProvContactInfo"
                                            runat="server">
                                        </telerik:RadTab>
                                        <telerik:RadTab Text="Specialty/Class" PageViewID="rpvProvClass" runat="server" Value="ProvClass">
                                        </telerik:RadTab>
                                        <telerik:RadTab Text="IPA/Network" PageViewID="rpvProvNetwork" runat="server" Value="ProvNetwork">
                                        </telerik:RadTab>
                                        <telerik:RadTab Text="Alt Keys" PageViewID="rpvProvAltkey" runat="server" Value="ProvAltkey">
                                        </telerik:RadTab>
                                        <telerik:RadTab Text="Affiliations" PageViewID="rpvProvAffiliation" runat="server"
                                            Value="ProvAffiliation">
                                        </telerik:RadTab>
                                        <telerik:RadTab Text="Credentials" PageViewID="rpvProvCredential" runat="server"
                                            Value="ProvCredential">
                                        </telerik:RadTab>
                                        <telerik:RadTab Text="Alias" PageViewID="rpvProvAlias" runat="server" Value="ProvAlias">
                                        </telerik:RadTab>
                                    </Tabs>
                                </telerik:RadTabStrip>
                                <telerik:RadMultiPage ID="rmpProviderTabs" runat="server" SelectedIndex="0">
                                    <telerik:RadPageView ID="rpvProvAddress" runat="server" Width="100%">
                                        <table id="tblAddress" runat="server" width="100%" style="table-layout: fixed;">
                                            <tr>
                                                <td>
                                                    <telerik:RadGrid ID="rgAddress" runat="server" GridLines="None" GroupPanelPosition="Top"
                                                        ResolvedRenderMode="Classic" Width="100%" PageSize="20" AllowSorting="true" AllowFilteringByColumn="true">
                                                        <ClientSettings EnablePostBackOnRowClick="false">
                                                            <Scrolling UseStaticHeaders="true" AllowScroll="true" FrozenColumnsCount="3" />
                                                            <ClientEvents OnGridCreated="Provider_GridCreated" OnRowDataBound="rgAddress_OnRowDataBound"
                                                                OnCommand="rgAddress_OnCommand" />
                                                            <Selecting AllowRowSelect="true" />
                                                        </ClientSettings>
                                                        <ValidationSettings ValidationGroup="vgAddress" />
                                                        <MasterTableView EditMode="InPlace" AllowMultiColumnSorting="true" CommandItemDisplay="Top"
                                                            ClientDataKeyNames="addID,addTypeCode,addTypID,address_1,address_2,address_3,city,state,zip,effectivaDate,activeFlag,terminationDate">
                                                            <CommandItemSettings AddNewRecordText="Add Address" />
                                                            <NoRecordsTemplate>
                                                                <center>
                                                                    No records to display
                                                                </center>
                                                            </NoRecordsTemplate>
                                                            <CommandItemTemplate>
                                                                <table id="tblAdrCmItmTmplte" runat="server" width="100%">
                                                                    <tr>
                                                                        <td style="width: 20px">
                                                                            <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                                                ToolTip="Add Address" CommandName="InitInsert" OnClientClick="return lnkAddBtn_OnClientClick (this);" />
                                                                        </td>
                                                                        <td style="white-space: nowrap">
                                                                            <asp:LinkButton ID="lnkAddBtn" runat="server" Text="Add Address" ForeColor="White"
                                                                                CommandName="InitInsert" OnClientClick="return lnkAddBtn_OnClientClick (this);"></asp:LinkButton>
                                                                        </td>
                                                                        <td align="right" style="white-space: nowrap; width: 70px;">
                                                                            <asp:LinkButton ID="LnkAddClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                                                OnClientClick="return LnkAddClearFilter_OnClientClick(this);"></asp:LinkButton>
                                                                        </td>
                                                                        <td align="right" style="white-space: nowrap; width: 63px;">
                                                                            <asp:LinkButton ID="LnkAddShowFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"
                                                                                OnClientClick="return LnkAddShowFilter_OnClientClick(this);"></asp:LinkButton>
                                                                        </td>
                                                                        <td align="right" width="20px" style="white-space: nowrap">
                                                                            <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                                OnClientClick="return imgAddressRefresh_OnClientClick (this);" Width="18px" Height="18px"
                                                                                ToolTip="Refresh" CommandName="RebindGrid" />
                                                                        </td>
                                                                    </tr>
                                                                </table>
                                                            </CommandItemTemplate>
                                                            <Columns>
                                                                <telerik:GridEditCommandColumn ButtonType="ImageButton" InsertText="Save" UpdateText="Update"
                                                                    CancelText="Cancel" UniqueName="EditAddress">
                                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Width="50px" />
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Width="50px" />
                                                                </telerik:GridEditCommandColumn>
                                                                <telerik:GridBoundColumn DataField="addID" FilterControlAltText="Filter addID  column"
                                                                    HeaderText="Add ID" SortExpression="addID" UniqueName="addID" Display="false"
                                                                    CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" FilterControlWidth="80%">
                                                                    <HeaderStyle Width="0px" Font-Bold="true" VerticalAlign="top" HorizontalAlign="Center"
                                                                        Wrap="False" />
                                                                    <ItemStyle Width="0px" HorizontalAlign="Left" VerticalAlign="top" Wrap="False" />
                                                                </telerik:GridBoundColumn>
                                                                <telerik:GridBoundColumn DataField="addTypeCode" FilterControlAltText="Filter addTypeCode  column"
                                                                    HeaderText="Address Type" SortExpression="addTypeCode" UniqueName="addTypeCode"
                                                                    CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" FilterControlWidth="80%">
                                                                    <HeaderStyle Width="180px" Font-Bold="true" VerticalAlign="top" HorizontalAlign="Center"
                                                                        Wrap="False" />
                                                                    <ItemStyle Width="180px" HorizontalAlign="Left" VerticalAlign="top" Wrap="False" />
                                                                </telerik:GridBoundColumn>
                                                                <telerik:GridBoundColumn DataField="address_1" FilterControlAltText="Filter address_1  column"
                                                                    HeaderText="Address" SortExpression="address_1" UniqueName="address_1" CurrentFilterFunction="StartsWith"
                                                                    AutoPostBackOnFilter="true" FilterControlWidth="80%">
                                                                    <HeaderStyle Width="260px" Font-Bold="true" VerticalAlign="top" HorizontalAlign="Center"
                                                                        Wrap="False" />
                                                                    <ItemStyle Width="260px" HorizontalAlign="Left" VerticalAlign="top" Wrap="False" />
                                                                </telerik:GridBoundColumn>
                                                                <telerik:GridBoundColumn DataField="address_2" FilterControlAltText="Filter address_2  column"
                                                                    HeaderText="Address 2" SortExpression="address_2" UniqueName="address_2" CurrentFilterFunction="StartsWith"
                                                                    AutoPostBackOnFilter="true" FilterControlWidth="80%">
                                                                    <HeaderStyle Width="200px" Font-Bold="true" VerticalAlign="top" HorizontalAlign="Center"
                                                                        Wrap="False" />
                                                                    <ItemStyle Width="200px" HorizontalAlign="Left" VerticalAlign="top" Wrap="False" />
                                                                </telerik:GridBoundColumn>
                                                                <telerik:GridBoundColumn DataField="address_3" FilterControlAltText="Filter address_3  column"
                                                                    HeaderText="Address 3" SortExpression="address_3" UniqueName="address_3" CurrentFilterFunction="StartsWith"
                                                                    AutoPostBackOnFilter="true" FilterControlWidth="80%">
                                                                    <HeaderStyle Width="200px" Font-Bold="true" VerticalAlign="top" HorizontalAlign="Center"
                                                                        Wrap="False" />
                                                                    <ItemStyle Width="200px" HorizontalAlign="Left" VerticalAlign="top" Wrap="False" />
                                                                </telerik:GridBoundColumn>
                                                                <telerik:GridBoundColumn DataField="city" FilterControlAltText="Filter city  column"
                                                                    HeaderText="City" SortExpression="city" UniqueName="city" CurrentFilterFunction="StartsWith"
                                                                    AutoPostBackOnFilter="true" FilterControlWidth="80%">
                                                                    <HeaderStyle Width="160px" Font-Bold="true" VerticalAlign="top" HorizontalAlign="Center"
                                                                        Wrap="False" />
                                                                    <ItemStyle Width="160px" HorizontalAlign="Left" VerticalAlign="top" Wrap="False" />
                                                                </telerik:GridBoundColumn>
                                                                <telerik:GridBoundColumn DataField="state" FilterControlAltText="Filter state  column"
                                                                    HeaderText="State" SortExpression="state" UniqueName="state" CurrentFilterFunction="StartsWith"
                                                                    AutoPostBackOnFilter="true" FilterControlWidth="65%">
                                                                    <HeaderStyle Width="60px" Font-Bold="true" VerticalAlign="top" HorizontalAlign="Center"
                                                                        Wrap="False" />
                                                                    <ItemStyle Width="60px" HorizontalAlign="Left" VerticalAlign="top" Wrap="False" />
                                                                </telerik:GridBoundColumn>
                                                                <telerik:GridBoundColumn DataField="zip" FilterControlAltText="Filter zip  column"
                                                                    HeaderText="Zip" SortExpression="zip" UniqueName="zip" CurrentFilterFunction="StartsWith"
                                                                    AutoPostBackOnFilter="true" FilterControlWidth="70%">
                                                                    <HeaderStyle Width="100px" Font-Bold="true" VerticalAlign="top" HorizontalAlign="Center"
                                                                        Wrap="False" />
                                                                    <ItemStyle Width="100px" HorizontalAlign="Left" VerticalAlign="top" Wrap="False" />
                                                                </telerik:GridBoundColumn>
                                                                <telerik:GridDateTimeColumn DataField="effectivaDate" HeaderText="Eff Date" DataFormatString="{0:MM-dd-yyyy}"
                                                                    HeaderStyle-Width="120px" DataType="System.DateTime" PickerType="None" SortExpression="effectivaDate"
                                                                    FilterDateFormat="MM-dd-yyyy" UniqueName="effectivaDate" ItemStyle-HorizontalAlign="Center"
                                                                    ItemStyle-VerticalAlign="Top" ItemStyle-Width="120px" HeaderStyle-HorizontalAlign="Center"
                                                                    HeaderStyle-VerticalAlign="Top" HeaderStyle-Font-Bold="true" CurrentFilterFunction="Equalto"
                                                                    AutoPostBackOnFilter="true" FilterControlWidth="80%">
                                                                </telerik:GridDateTimeColumn>
                                                                <telerik:GridTemplateColumn DataField="activeFlag" FilterControlAltText="Filter activeFlag column"
                                                                    HeaderText="Active?" SortExpression="activeFlag" UniqueName="activeFlag">
                                                                    <FilterTemplate>
                                                                        <telerik:RadComboBox ID="rcbactiveFlag" runat="server" OnClientKeyPressing="OnClientKeyPressing"
                                                                            SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("activeFlag").CurrentFilterValue %>'
                                                                            OnClientSelectedIndexChanged="rcbactiveFlag_OnClientSelectedIndexChanged" Width="50px"
                                                                            MarkFirstMatch="true" Filter="StartsWith">
                                                                            <Items>
                                                                                <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                                                <telerik:RadComboBoxItem runat="server" Text="Yes" Value="Y" />
                                                                                <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                                                            </Items>
                                                                        </telerik:RadComboBox>
                                                                        <telerik:RadScriptBlock ID="rsbactiveFlag" runat="server">
                                                                            <script type="text/javascript">
                                                                                function rcbactiveFlag_OnClientSelectedIndexChanged(sender, args) {
                                                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                                    if (args.get_item().get_value() == "All") {
                                                                                        tableView.filter("activeFlag", args.get_item().get_value(), "NoFilter");
                                                                                    }
                                                                                    else {
                                                                                        tableView.filter("activeFlag", args.get_item().get_value(), "EqualTo");
                                                                                    }
                                                                                }
                                                                            </script>
                                                                        </telerik:RadScriptBlock>
                                                                    </FilterTemplate>
                                                                    <ItemTemplate>
                                                                        <asp:CheckBox ID="cbActiveFlag" runat="server" Enabled="false" />
                                                                    </ItemTemplate>
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="50px" />
                                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" />
                                                                </telerik:GridTemplateColumn>
                                                                <telerik:GridDateTimeColumn DataField="terminationDate" HeaderText="Term Date" DataFormatString="{0:MM-dd-yyyy}"
                                                                    FilterControlWidth="80%" HeaderStyle-Width="120px" DataType="System.DateTime"
                                                                    PickerType="None" SortExpression="terminationDate" FilterDateFormat="MM-dd-yyyy"
                                                                    UniqueName="terminationDate" ItemStyle-HorizontalAlign="Center" ItemStyle-VerticalAlign="Top"
                                                                    ItemStyle-Width="120px" HeaderStyle-HorizontalAlign="Center" HeaderStyle-VerticalAlign="Top"
                                                                    HeaderStyle-Font-Bold="true" CurrentFilterFunction="Equalto" AutoPostBackOnFilter="true">
                                                                </telerik:GridDateTimeColumn>
                                                                <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" Text="Delete"
                                                                    UniqueName="DeleteAddress">
                                                                    <HeaderStyle Width="50px" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" />
                                                                    <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" Width="50px" Wrap="false" />
                                                                </telerik:GridButtonColumn>
                                                            </Columns>
                                                        </MasterTableView>
                                                    </telerik:RadGrid>
                                                </td>
                                            </tr>
                                            <tr>
                                                <td align="right">
                                                    <telerik:RadButton ID="rbAddressJournal" runat="server" Text="Journal" Width="100px"
                                                        OnClientClicked="rbAddressJournal_ClientClicked" Value="address" AutoPostBack="false">
                                                    </telerik:RadButton>
                                                </td>
                                            </tr>
                                        </table>
                                    </telerik:RadPageView>
                                    <telerik:RadPageView ID="rpvProvContactInfo" runat="server" Width="100%">
                                        <table width="100%">
                                            <tr>
                                                <td>
                                                    <telerik:RadGrid ID="rgContactInfo" runat="server" GridLines="None" Width="100%"
                                                        AllowSorting="true" AllowFilteringByColumn="true">
                                                        <ClientSettings>
                                                            <Scrolling AllowScroll="true" UseStaticHeaders="true" FrozenColumnsCount="3" />
                                                            <Selecting AllowRowSelect="true" />
                                                            <ClientEvents OnGridCreated="Provider_GridCreated" OnCommand="rgContactInfo_OnCommand"
                                                                OnRowDataBound="rgContactInfo_OnRowDataBound" />
                                                        </ClientSettings>
                                                        <MasterTableView AutoGenerateColumns="false" CommandItemDisplay="Top" ClientDataKeyNames="con_inf_id, inf_typ_code, inf_typ_id, info, effective_date, termination_date, qualifier, notes"
                                                            AllowSorting="true" AllowMultiColumnSorting="true">
                                                            <CommandItemSettings AddNewRecordText="Add Contact Info" RefreshText="" />
                                                            <NoRecordsTemplate>
                                                                <center>
                                                                    No records to display
                                                                </center>
                                                            </NoRecordsTemplate>
                                                            <CommandItemTemplate>
                                                                <table id="tblAdrCmItmTmplte" runat="server" width="100%">
                                                                    <tr>
                                                                        <td style="width: 20px">
                                                                            <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                                                ToolTip="Add Contact Info" CommandName="InitInsert" OnClientClick="return lnkAddContactInfoBtn_OnClientClick (this);" />
                                                                        </td>
                                                                        <td style="white-space: nowrap">
                                                                            <asp:LinkButton ID="lnkAddBtn" runat="server" Text="Add Contact Info" ForeColor="White"
                                                                                CommandName="InitInsert" OnClientClick="return lnkAddContactInfoBtn_OnClientClick (this);"></asp:LinkButton>
                                                                        </td>
                                                                        <td align="right" style="white-space: nowrap; width: 70px;">
                                                                            <asp:LinkButton ID="LnkCntinfoClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                                                OnClientClick="return LnkCntinfoClearFilter_OnClientClick(this);"></asp:LinkButton>
                                                                        </td>
                                                                        <td align="right" style="white-space: nowrap; width: 63px;">
                                                                            <asp:LinkButton ID="LnkCntinfoShowFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"
                                                                                OnClientClick="return LnkCntinfoShowFilter_OnClientClick(this);"></asp:LinkButton>
                                                                        </td>
                                                                        <td align="right" width="20px" style="white-space: nowrap">
                                                                            <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                                Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" OnClientClick="return imgRefreshContactInfo_OnClientClick (this);" />
                                                                        </td>
                                                                    </tr>
                                                                </table>
                                                            </CommandItemTemplate>
                                                            <Columns>
                                                                <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="EditContactInfo">
                                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Width="50px" />
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Width="50px" />
                                                                </telerik:GridEditCommandColumn>
                                                                <telerik:GridBoundColumn DataField="inf_typ_code" FilterControlAltText="Filter inf_typ_code column"
                                                                    HeaderText="Type" SortExpression="inf_typ_code" UniqueName="inf_typ_code" CurrentFilterFunction="StartsWith"
                                                                    AutoPostBackOnFilter="true" FilterControlWidth="80%">
                                                                    <HeaderStyle Font-Bold="true" VerticalAlign="top" HorizontalAlign="Center" Wrap="False"
                                                                        Width="120px" />
                                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="top" Wrap="False" />
                                                                </telerik:GridBoundColumn>
                                                                <telerik:GridBoundColumn DataField="info" FilterControlAltText="Filter info column"
                                                                    HeaderText="Info" SortExpression="info" UniqueName="info" CurrentFilterFunction="StartsWith"
                                                                    AutoPostBackOnFilter="true" FilterControlWidth="80%">
                                                                    <HeaderStyle Font-Bold="true" VerticalAlign="top" HorizontalAlign="Center" Wrap="False"
                                                                        Width="160px" />
                                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="top" Wrap="true" />
                                                                </telerik:GridBoundColumn>
                                                                <telerik:GridBoundColumn DataField="effective_date" FilterControlAltText="Filter effective_date column"
                                                                    HeaderText="Eff Date" SortExpression="effective_date" UniqueName="effective_date"
                                                                    CurrentFilterFunction="Equalto" AutoPostBackOnFilter="true" FilterControlWidth="80%">
                                                                    <HeaderStyle Font-Bold="true" VerticalAlign="top" HorizontalAlign="Center" Wrap="False"
                                                                        Width="120px" />
                                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="top" Wrap="False" />
                                                                </telerik:GridBoundColumn>
                                                                <telerik:GridBoundColumn DataField="termination_date" FilterControlAltText="Filter termination_date column"
                                                                    HeaderText="Term Date" SortExpression="termination_date" UniqueName="termination_date"
                                                                    CurrentFilterFunction="Equalto" AutoPostBackOnFilter="true" FilterControlWidth="80%">
                                                                    <HeaderStyle Font-Bold="true" VerticalAlign="top" HorizontalAlign="Center" Wrap="False"
                                                                        Width="120px" />
                                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="top" Wrap="False" />
                                                                </telerik:GridBoundColumn>
                                                                <telerik:GridBoundColumn DataField="qualifier" FilterControlAltText="Filter qualifier column"
                                                                    HeaderText="Qualifier" SortExpression="qualifier" UniqueName="qualifier" CurrentFilterFunction="StartsWith"
                                                                    AutoPostBackOnFilter="true" FilterControlWidth="80%">
                                                                    <HeaderStyle Font-Bold="true" VerticalAlign="top" HorizontalAlign="Center" Wrap="False" />
                                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="top" Wrap="true" />
                                                                </telerik:GridBoundColumn>
                                                                <telerik:GridBoundColumn DataField="notes" FilterControlAltText="Filter notes column"
                                                                    HeaderText="Notes" SortExpression="notes" UniqueName="notes" CurrentFilterFunction="StartsWith"
                                                                    AutoPostBackOnFilter="true" FilterControlWidth="80%">
                                                                    <HeaderStyle Font-Bold="true" VerticalAlign="top" HorizontalAlign="Center" Wrap="False" />
                                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="top" Wrap="true" />
                                                                </telerik:GridBoundColumn>
                                                                <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" FilterControlAltText="Filter DeleteCommandColumn column"
                                                                    UniqueName="DeleteContactInfo">
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                                                                </telerik:GridButtonColumn>
                                                            </Columns>
                                                        </MasterTableView>
                                                    </telerik:RadGrid>
                                                </td>
                                            </tr>
                                        </table>
                                    </telerik:RadPageView>
                                    <telerik:RadPageView ID="rpvProvClass" runat="server" Width="100%">
                                        <table id="Table1" width="910px" runat="server" style="table-layout: fixed">
                                            <tr>
                                                <td>
                                                    <telerik:RadGrid ID="rgProviderClassUsage" runat="server" GridLines="None" Width="100%"
                                                        AllowSorting="true" AllowFilteringByColumn="true">
                                                        <ClientSettings>
                                                            <Scrolling AllowScroll="true" UseStaticHeaders="true" FrozenColumnsCount="3" />
                                                            <Selecting AllowRowSelect="true" />
                                                            <ClientEvents OnGridCreated="Provider_GridCreated" OnCommand="rgProviderClassUsage_OnCommand"
                                                                OnRowDataBound="rgProviderClassUsage_OnRowDataBound" />
                                                        </ClientSettings>
                                                        <ValidationSettings ValidationGroup="ValidateProviderClass" />
                                                        <MasterTableView AutoGenerateColumns="false" CommandItemDisplay="Top" ClientDataKeyNames="pty_id,Code,pcu_id,prv_cls_id,Description"
                                                            AllowSorting="true" AllowMultiColumnSorting="true">
                                                            <CommandItemSettings AddNewRecordText="Add Contact Info" RefreshText="" />
                                                            <NoRecordsTemplate>
                                                                <center>
                                                                    No records to display
                                                                </center>
                                                            </NoRecordsTemplate>
                                                            <CommandItemTemplate>
                                                                <table id="tblClassItmTmplte" runat="server" width="100%">
                                                                    <tr>
                                                                        <td style="width: 20px">
                                                                            <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                                                ToolTip="Add Specialty/Class" CommandName="InitInsert" OnClientClick="return lbSpecAddNewRecord_OnClientClick (this);" />
                                                                        </td>
                                                                        <td style="white-space: nowrap">
                                                                            <asp:LinkButton ID="lbAddNewRecord" runat="server" Text="Add Specialty/Class" ForeColor="White"
                                                                                CommandName="InitInsert" OnClientClick="return lbSpecAddNewRecord_OnClientClick (this);"></asp:LinkButton>
                                                                        </td>
                                                                        <td align="right" style="white-space: nowrap; width: 70px;">
                                                                            <asp:LinkButton ID="LnkSpecClassClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                                                OnClientClick="return LnkSpecClassClearFilter_OnClientClick(this);"></asp:LinkButton>
                                                                        </td>
                                                                        <td align="right" style="white-space: nowrap; width: 63px;">
                                                                            <asp:LinkButton ID="LnkSpecClassShowFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"
                                                                                OnClientClick="return LnkSpecClassShowFilter_OnClientClick(this);"></asp:LinkButton>
                                                                        </td>
                                                                        <td align="right" width="20px" style="white-space: nowrap">
                                                                            <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                                Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" OnClientClick="return imgRefreshClass_OnClientClick (this);" />
                                                                        </td>
                                                                    </tr>
                                                                </table>
                                                            </CommandItemTemplate>
                                                            <Columns>
                                                                <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="EditClass">
                                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Width="50px" />
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Width="50px" />
                                                                </telerik:GridEditCommandColumn>
                                                                <telerik:GridBoundColumn DataField="Code" FilterControlAltText="Filter Code column"
                                                                    HeaderText="Code" SortExpression="Code" UniqueName="Code" CurrentFilterFunction="Equalto"
                                                                    AutoPostBackOnFilter="true" FilterControlWidth="80%">
                                                                    <HeaderStyle Font-Bold="true" VerticalAlign="top" HorizontalAlign="Center" Wrap="False"
                                                                        Width="150px" />
                                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="top" Wrap="False" Width="150px" />
                                                                </telerik:GridBoundColumn>
                                                                <telerik:GridBoundColumn DataField="Description" FilterControlAltText="Filter Description column"
                                                                    HeaderText="Description" SortExpression="Description" UniqueName="Description"
                                                                    CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" FilterControlWidth="80%">
                                                                    <HeaderStyle Font-Bold="true" VerticalAlign="top" HorizontalAlign="Center" Wrap="False"
                                                                        Width="350px" />
                                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="top" Wrap="true" Width="350px" />
                                                                </telerik:GridBoundColumn>
                                                                <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" UniqueName="DeleteClass">
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                                                                </telerik:GridButtonColumn>
                                                            </Columns>
                                                        </MasterTableView>
                                                    </telerik:RadGrid>
                                                </td>
                                            </tr>
                                        </table>
                                    </telerik:RadPageView>
                                    <telerik:RadPageView ID="rpvProvNetwork" runat="server" Width="100%">
                                        <table id="tblProvNetwork" width="910px" runat="server" style="table-layout: fixed">
                                            <tr>
                                                <td>
                                                    <telerik:RadGrid ID="rgProviderNetwork" runat="server" GridLines="None" Width="100%"
                                                        AllowSorting="true" AllowFilteringByColumn="true">
                                                        <ClientSettings>
                                                            <Scrolling AllowScroll="true" UseStaticHeaders="true" FrozenColumnsCount="3" />
                                                            <Selecting AllowRowSelect="true" />
                                                            <ClientEvents OnGridCreated="Provider_GridCreated" OnCommand="rgProviderNetwork_OnCommand"
                                                                OnRowDataBound="rgProviderNetwork_OnRowDataBound" />
                                                        </ClientSettings>
                                                        <MasterTableView AutoGenerateColumns="false" CommandItemDisplay="Top" ClientDataKeyNames="pty_id,prv_net_id,PartyNum,EffectiveDate,TerminationDate"
                                                            AllowSorting="true" AllowMultiColumnSorting="true">
                                                            <CommandItemSettings AddNewRecordText="Add Network" RefreshText="" />
                                                            <NoRecordsTemplate>
                                                                <center>
                                                                    No records to display
                                                                </center>
                                                            </NoRecordsTemplate>
                                                            <CommandItemTemplate>
                                                                <table id="tblNetworkCmItmTmplte" runat="server" width="100%">
                                                                    <tr>
                                                                        <td style="width: 20px">
                                                                            <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                                                ToolTip="Add Network" CommandName="InitInsert" OnClientClick="return lbNetAdd_OnClientClick (this);" />
                                                                        </td>
                                                                        <td style="white-space: nowrap">
                                                                            <asp:LinkButton ID="lbAddNewRecord" runat="server" Text="Add Network" ForeColor="White"
                                                                                CommandName="InitInsert" OnClientClick="return lbNetAdd_OnClientClick (this);"></asp:LinkButton>
                                                                        </td>
                                                                        <td align="right" style="white-space: nowrap; width: 70px;">
                                                                            <asp:LinkButton ID="LnkNetClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                                                OnClientClick="return LnkNetClearFilter_OnClientClick(this);"></asp:LinkButton>
                                                                        </td>
                                                                        <td align="right" style="white-space: nowrap; width: 63px;">
                                                                            <asp:LinkButton ID="LnkNetShowFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"
                                                                                OnClientClick="return LnkNetShowFilter_OnClientClick(this);"></asp:LinkButton>
                                                                        </td>
                                                                        <td align="right" width="20px" style="white-space: nowrap">
                                                                            <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                                Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" OnClientClick="return imgRefreshnetwork_OnClientClick (this);" />
                                                                        </td>
                                                                    </tr>
                                                                </table>
                                                            </CommandItemTemplate>
                                                            <Columns>
                                                                <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="EditNetwork">
                                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Width="30px" />
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Width="30px" />
                                                                </telerik:GridEditCommandColumn>
                                                                <telerik:GridBoundColumn DataField="PartyNum" FilterControlAltText="Filter PartyNum column"
                                                                    HeaderText="Party Num" SortExpression="PartyNum" UniqueName="PartyNum" CurrentFilterFunction="StartsWith"
                                                                    AutoPostBackOnFilter="true" FilterControlWidth="80%">
                                                                    <HeaderStyle Font-Bold="true" VerticalAlign="top" HorizontalAlign="Center" Wrap="False"
                                                                        Width="150px" />
                                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="top" Wrap="False" Width="150px" />
                                                                </telerik:GridBoundColumn>
                                                                <telerik:GridDateTimeColumn DataField="EffectiveDate" HeaderText="Effective Date"
                                                                    DataFormatString="{0:MM-dd-yyyy}" FilterControlWidth="80%" HeaderStyle-Width="120px"
                                                                    DataType="System.DateTime" PickerType="None" SortExpression="EffectiveDate" FilterDateFormat="MM-dd-yyyy"
                                                                    UniqueName="EffectiveDate" ItemStyle-HorizontalAlign="Center" ItemStyle-VerticalAlign="Top"
                                                                    ItemStyle-Width="120px" HeaderStyle-HorizontalAlign="Center" HeaderStyle-VerticalAlign="Top"
                                                                    HeaderStyle-Font-Bold="true" CurrentFilterFunction="Equalto" AutoPostBackOnFilter="true">
                                                                </telerik:GridDateTimeColumn>
                                                                <telerik:GridDateTimeColumn DataField="TerminationDate" HeaderText="Termination Date"
                                                                    DataFormatString="{0:MM-dd-yyyy}" FilterControlWidth="80%" HeaderStyle-Width="120px"
                                                                    DataType="System.DateTime" PickerType="None" SortExpression="TerminationDate"
                                                                    FilterDateFormat="MM-dd-yyyy" UniqueName="TerminationDate" ItemStyle-HorizontalAlign="Center"
                                                                    ItemStyle-VerticalAlign="Top" ItemStyle-Width="120px" HeaderStyle-HorizontalAlign="Center"
                                                                    HeaderStyle-VerticalAlign="Top" HeaderStyle-Font-Bold="true" CurrentFilterFunction="Equalto"
                                                                    AutoPostBackOnFilter="true">
                                                                </telerik:GridDateTimeColumn>
                                                                <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" FilterControlAltText="Filter column column"
                                                                    UniqueName="DeleteNetwork">
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                                                                </telerik:GridButtonColumn>
                                                            </Columns>
                                                        </MasterTableView>
                                                    </telerik:RadGrid>
                                                </td>
                                            </tr>
                                            <tr>
                                                <td align="right">
                                                    <telerik:RadButton ID="rbNetworkJournal" runat="server" Text="Journal" Width="100px"
                                                        OnClientClicked="rbNetworkJournal_ClientClicked" Value="network" AutoPostBack="false">
                                                    </telerik:RadButton>
                                                </td>
                                            </tr>
                                        </table>
                                    </telerik:RadPageView>
                                    <telerik:RadPageView ID="rpvProvAltkey" runat="server" Width="100%">
                                        <table>
                                            <tr>
                                                <td>
                                                    <telerik:RadGrid ID="rgAltKeys" runat="server" GridLines="None" GroupPanelPosition="Top"
                                                        ResolvedRenderMode="Classic" Width="100%" PageSize="20" AllowSorting="true" AllowFilteringByColumn="true">
                                                        <ClientSettings EnablePostBackOnRowClick="false">
                                                            <Scrolling UseStaticHeaders="true" AllowScroll="true" FrozenColumnsCount="3" />
                                                            <Selecting AllowRowSelect="true" />
                                                            <ClientEvents OnGridCreated="Provider_GridCreated" OnCommand="rgAltKeys_OnCommand"
                                                                OnRowDataBound="rgAltKeys_OnRowDataBound" />
                                                        </ClientSettings>
                                                        <ValidationSettings ValidationGroup="vgAltKeys" />
                                                        <MasterTableView EditMode="InPlace" AllowMultiColumnSorting="true" CommandItemDisplay="Top"
                                                            ClientDataKeyNames="objInsID,name,objClsValue,effectivaDate,terminationDate,notes,objValID">
                                                            <CommandItemSettings AddNewRecordText="Add Alt Key" />
                                                            <NoRecordsTemplate>
                                                                <center>
                                                                    No records to display
                                                                </center>
                                                            </NoRecordsTemplate>
                                                            <CommandItemTemplate>
                                                                <table id="tblAltKeyCmItmTmplte" runat="server" width="100%">
                                                                    <tr>
                                                                        <td style="width: 20px">
                                                                            <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                                                OnClientClick=" return lnkAddRcd_OnClientClick(this);" CommandName="InitInsert"
                                                                                ToolTip="Add Alt Key" />
                                                                        </td>
                                                                        <td style="white-space: nowrap">
                                                                            <asp:LinkButton ID="lnkAddBtn" runat="server" OnClientClick="return lnkAddRcd_OnClientClick(this);"
                                                                                CommandName="InitInsert" Text="Add Alt Key" SkinID="NoBold"></asp:LinkButton>
                                                                        </td>
                                                                        <td align="right" style="white-space: nowrap; width: 70px;">
                                                                            <asp:LinkButton ID="LnkAltkeyClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                                                OnClientClick="return LnkAltkeyClearFilter_OnClientClick(this);"></asp:LinkButton>
                                                                        </td>
                                                                        <td align="right" style="white-space: nowrap; width: 63px;">
                                                                            <asp:LinkButton ID="LnkAltkeyShowFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"
                                                                                OnClientClick="return LnkAltkeyShowFilter_OnClientClick(this);"></asp:LinkButton>
                                                                        </td>
                                                                        <td align="right" width="20px" style="white-space: nowrap;">
                                                                            <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                                OnClientClick="return imgRefreshAltKey_OnClientClick(this);" Width="18px" Height="18px"
                                                                                ToolTip="Refresh" CommandName="RebindGrid" />
                                                                        </td>
                                                                    </tr>
                                                                </table>
                                                            </CommandItemTemplate>
                                                            <Columns>
                                                                <telerik:GridEditCommandColumn ButtonType="ImageButton" InsertText="Save" UpdateText="Update"
                                                                    CancelText="Cancel" UniqueName="EditAltKey">
                                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Width="50px" />
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Width="50px" />
                                                                </telerik:GridEditCommandColumn>
                                                                <telerik:GridBoundColumn DataField="name" FilterControlAltText="Filter name  column"
                                                                    HeaderText="Alt Key" SortExpression="name" UniqueName="name" CurrentFilterFunction="StartsWith"
                                                                    AutoPostBackOnFilter="true" FilterControlWidth="80%">
                                                                    <HeaderStyle Width="210px" Font-Bold="true" VerticalAlign="top" HorizontalAlign="Center"
                                                                        Wrap="False" />
                                                                    <ItemStyle Width="210px" HorizontalAlign="Left" VerticalAlign="top" Wrap="False" />
                                                                </telerik:GridBoundColumn>
                                                                <telerik:GridBoundColumn DataField="objClsValue" FilterControlAltText="Filter objClsValue  column"
                                                                    HeaderText="Value" SortExpression="objClsValue" UniqueName="objClsValue" CurrentFilterFunction="StartsWith"
                                                                    AutoPostBackOnFilter="true" FilterControlWidth="80%">
                                                                    <HeaderStyle Width="180px" Font-Bold="true" VerticalAlign="top" HorizontalAlign="Center"
                                                                        Wrap="False" />
                                                                    <ItemStyle Width="180px" HorizontalAlign="Left" VerticalAlign="top" Wrap="False" />
                                                                </telerik:GridBoundColumn>
                                                                <telerik:GridBoundColumn DataField="notes" FilterControlAltText="Filter notes  column"
                                                                    HeaderText="Info" SortExpression="notes" UniqueName="notes" CurrentFilterFunction="StartsWith"
                                                                    AutoPostBackOnFilter="true" FilterControlWidth="80%">
                                                                    <HeaderStyle Width="250px" Font-Bold="true" VerticalAlign="top" HorizontalAlign="Center"
                                                                        Wrap="False" />
                                                                    <ItemStyle Width="250px" HorizontalAlign="Left" VerticalAlign="top" Wrap="False" />
                                                                </telerik:GridBoundColumn>
                                                                <telerik:GridDateTimeColumn DataField="effectivaDate" HeaderText="Eff Date" DataFormatString="{0:MM-dd-yyyy}"
                                                                    HeaderStyle-Width="120px" DataType="System.DateTime" PickerType="None" SortExpression="effectivaDate"
                                                                    FilterDateFormat="MM-dd-yyyy" UniqueName="effectivaDate" ItemStyle-HorizontalAlign="Center"
                                                                    ItemStyle-VerticalAlign="Top" ItemStyle-Width="120px" HeaderStyle-HorizontalAlign="Center"
                                                                    HeaderStyle-VerticalAlign="Top" HeaderStyle-Font-Bold="true" CurrentFilterFunction="Equalto"
                                                                    AutoPostBackOnFilter="true" FilterControlWidth="80%">
                                                                </telerik:GridDateTimeColumn>
                                                                <telerik:GridDateTimeColumn DataField="terminationDate" HeaderText="Term Date" DataFormatString="{0:MM-dd-yyyy}"
                                                                    FilterControlWidth="80%" HeaderStyle-Width="120px" DataType="System.DateTime"
                                                                    PickerType="None" SortExpression="terminationDate" FilterDateFormat="MM-dd-yyyy"
                                                                    UniqueName="terminationDate" ItemStyle-HorizontalAlign="Center" ItemStyle-VerticalAlign="Top"
                                                                    ItemStyle-Width="120px" HeaderStyle-HorizontalAlign="Center" HeaderStyle-VerticalAlign="Top"
                                                                    HeaderStyle-Font-Bold="true" CurrentFilterFunction="Equalto" AutoPostBackOnFilter="true">
                                                                </telerik:GridDateTimeColumn>
                                                                <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" Text="Delete"
                                                                    UniqueName="DeleteAltKey">
                                                                    <HeaderStyle Width="50px" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" />
                                                                    <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" Width="50px" Wrap="false" />
                                                                </telerik:GridButtonColumn>
                                                            </Columns>
                                                        </MasterTableView>
                                                    </telerik:RadGrid>
                                                </td>
                                            </tr>
                                        </table>
                                    </telerik:RadPageView>
                                    <telerik:RadPageView ID="rpvProvAffiliation" runat="server" Width="100%">
                                        <table id="tblAff" width="910px" runat="server" style="table-layout: fixed">
                                            <tr>
                                                <td>
                                                    <telerik:RadGrid ID="rgProviderAffiliations" runat="server" GridLines="None" Width="100%"
                                                        AllowSorting="true" AllowFilteringByColumn="true">
                                                        <ClientSettings>
                                                            <Scrolling AllowScroll="true" UseStaticHeaders="true" FrozenColumnsCount="3" />
                                                            <Selecting AllowRowSelect="true" />
                                                            <ClientEvents OnGridCreated="Provider_GridCreated" OnCommand="rgProviderAffiliations_OnCommand"
                                                                OnRowDataBound="rgProviderAffiliations_OnRowDataBound" />
                                                        </ClientSettings>
                                                        <ValidationSettings ValidationGroup="vgProvAffiliation" />
                                                        <MasterTableView AutoGenerateColumns="false" CommandItemDisplay="Top" ClientDataKeyNames="pro_hos_id,Hospitalid,EffDate,TermDate,TIN,Name,pty_id"
                                                            AllowSorting="true" AllowMultiColumnSorting="true" AllowFilteringByColumn="true">
                                                            <CommandItemSettings AddNewRecordText="Add Affiliation" RefreshText="" />
                                                            <NoRecordsTemplate>
                                                                <center>
                                                                    No records to display
                                                                </center>
                                                            </NoRecordsTemplate>
                                                            <CommandItemTemplate>
                                                                <table id="tblAffiliationCmItmTmplte" runat="server" width="100%">
                                                                    <tr>
                                                                        <td style="width: 20px">
                                                                            <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                                                ToolTip="Add Affiliation" CommandName="InitInsert" OnClientClick="return lbAffiliationAddNewRecord_OnClientClick (this);" />
                                                                        </td>
                                                                        <td style="white-space: nowrap">
                                                                            <asp:LinkButton ID="lbAddNewRecord" runat="server" Text="Add Affiliation" ForeColor="White"
                                                                                CommandName="InitInsert" OnClientClick="return lbAffiliationAddNewRecord_OnClientClick (this);"></asp:LinkButton>
                                                                        </td>
                                                                        <td align="right" style="white-space: nowrap; width: 70px;">
                                                                            <asp:LinkButton ID="LnkAffClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                                                OnClientClick="return LnkAffClearFilter_OnClientClick(this);"></asp:LinkButton>
                                                                        </td>
                                                                        <td align="right" style="white-space: nowrap; width: 63px;">
                                                                            <asp:LinkButton ID="LnkAffShowFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"
                                                                                OnClientClick="return LnkAffShowFilter_OnClientClick(this);"></asp:LinkButton>
                                                                        </td>
                                                                        <td align="right" width="20px" style="white-space: nowrap">
                                                                            <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                                Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" OnClientClick="return imgRefreshAffiliation_OnClientClick (this);" />
                                                                        </td>
                                                                    </tr>
                                                                </table>
                                                            </CommandItemTemplate>
                                                            <Columns>
                                                                <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="EditProvAff">
                                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Width="30px" />
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Width="30px" />
                                                                </telerik:GridEditCommandColumn>
                                                                <telerik:GridBoundColumn DataField="TIN" FilterControlAltText="Filter TIN column"
                                                                    AutoPostBackOnFilter="true" HeaderText="TIN" SortExpression="TIN" UniqueName="TIN"
                                                                    CurrentFilterFunction="StartsWith" FilterControlWidth="80%">
                                                                    <HeaderStyle Font-Bold="true" VerticalAlign="top" HorizontalAlign="Center" Wrap="False"
                                                                        Width="130px" />
                                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="top" Wrap="False" Width="130px" />
                                                                </telerik:GridBoundColumn>
                                                                <telerik:GridBoundColumn DataField="Name" FilterControlAltText="Filter Name column"
                                                                    AutoPostBackOnFilter="true" HeaderText="Name" SortExpression="Name" UniqueName="Name"
                                                                    CurrentFilterFunction="StartsWith" FilterControlWidth="80%">
                                                                    <HeaderStyle Font-Bold="true" VerticalAlign="top" HorizontalAlign="Center" Wrap="False"
                                                                        Width="120px" />
                                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="top" Wrap="False" Width="120px" />
                                                                </telerik:GridBoundColumn>
                                                                <telerik:GridBoundColumn DataField="Hospitalid" FilterControlAltText="Filter Hospitalid column"
                                                                    AutoPostBackOnFilter="true" HeaderText="Pty Id" SortExpression="Hospitalid" UniqueName="Hospitalid"
                                                                    CurrentFilterFunction="EqualTo" FilterControlWidth="80%">
                                                                    <HeaderStyle Font-Bold="true" VerticalAlign="top" HorizontalAlign="Center" Wrap="False"
                                                                        Width="120px" />
                                                                    <ItemStyle HorizontalAlign="right" VerticalAlign="top" Wrap="False" Width="120px" />
                                                                </telerik:GridBoundColumn>
                                                                <telerik:GridDateTimeColumn DataField="EffDate" HeaderText="Eff Date" DataFormatString="{0:MM-dd-yyyy}"
                                                                    AutoPostBackOnFilter="true" FilterControlWidth="80%" HeaderStyle-Width="120px"
                                                                    DataType="System.DateTime" PickerType="None" SortExpression="EffDate" FilterDateFormat="MM-dd-yyyy"
                                                                    UniqueName="EffDate" ItemStyle-HorizontalAlign="Center" ItemStyle-VerticalAlign="Top"
                                                                    ItemStyle-Width="120px" HeaderStyle-HorizontalAlign="Center" HeaderStyle-VerticalAlign="Top"
                                                                    HeaderStyle-Font-Bold="true" CurrentFilterFunction="EqualTo">
                                                                </telerik:GridDateTimeColumn>
                                                                <telerik:GridDateTimeColumn DataField="TermDate" HeaderText="Term Date" DataFormatString="{0:MM-dd-yyyy}"
                                                                    AutoPostBackOnFilter="true" FilterControlWidth="80%" HeaderStyle-Width="120px"
                                                                    DataType="System.DateTime" PickerType="None" SortExpression="TermDate" FilterDateFormat="MM-dd-yyyy"
                                                                    UniqueName="TermDate" ItemStyle-HorizontalAlign="Center" ItemStyle-VerticalAlign="Top"
                                                                    ItemStyle-Width="120px" HeaderStyle-HorizontalAlign="Center" HeaderStyle-VerticalAlign="Top"
                                                                    HeaderStyle-Font-Bold="true" CurrentFilterFunction="EqualTo">
                                                                </telerik:GridDateTimeColumn>
                                                                <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" UniqueName="DeleteProvAff">
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                                                                </telerik:GridButtonColumn>
                                                            </Columns>
                                                        </MasterTableView>
                                                    </telerik:RadGrid>
                                                </td>
                                            </tr>
                                        </table>
                                    </telerik:RadPageView>
                                    <telerik:RadPageView ID="rpvProvCredential" runat="server" Width="100%">
                                        <table id="tblCredent" width="910px" runat="server" style="table-layout: fixed">
                                            <tr>
                                                <td>
                                                    <telerik:RadGrid ID="rgProviderCredentials" runat="server" GridLines="None" Width="100%"
                                                        AllowSorting="true" AllowFilteringByColumn="true">
                                                        <ClientSettings>
                                                            <Scrolling AllowScroll="true" UseStaticHeaders="true" FrozenColumnsCount="3" />
                                                            <Selecting AllowRowSelect="true" />
                                                            <ClientEvents OnGridCreated="Provider_GridCreated" OnCommand="rgProviderCredentials_OnCommand"
                                                                OnRowDataBound="rgProviderCredentials_OnRowDataBound" />
                                                        </ClientSettings>
                                                        <MasterTableView AutoGenerateColumns="false" CommandItemDisplay="Top" ClientDataKeyNames="pc_id,pty_id,Cre_Id,Name"
                                                            AllowSorting="true" AllowMultiColumnSorting="true">
                                                            <CommandItemSettings AddNewRecordText="Add Credential" RefreshText="" />
                                                            <NoRecordsTemplate>
                                                                <center>
                                                                    No records to display
                                                                </center>
                                                            </NoRecordsTemplate>
                                                            <CommandItemTemplate>
                                                                <table id="tblCredentialCmItmTmplte" runat="server" width="100%">
                                                                    <tr>
                                                                        <td style="width: 20px">
                                                                            <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                                                ToolTip="Add  Credential" CommandName="InitInsert" OnClientClick="return lbCredAdd_OnClientClick (this);" />
                                                                        </td>
                                                                        <td style="white-space: nowrap">
                                                                            <asp:LinkButton ID="lbAddNewRecord" runat="server" Text="Add  Credential" ForeColor="White"
                                                                                CommandName="InitInsert" OnClientClick="return lbCredAdd_OnClientClick (this);"></asp:LinkButton>
                                                                        </td>
                                                                        <td align="right" style="white-space: nowrap; width: 70px;">
                                                                            <asp:LinkButton ID="LnkCredentClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                                                OnClientClick="return LnkCredentClearFilter_OnClientClick(this);"></asp:LinkButton>
                                                                        </td>
                                                                        <td align="right" style="white-space: nowrap; width: 63px;">
                                                                            <asp:LinkButton ID="LnkCredentShowFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"
                                                                                OnClientClick="return LnkCredentShowFilter_OnClientClick(this);"></asp:LinkButton>
                                                                        </td>
                                                                        <td align="right" width="20px" style="white-space: nowrap">
                                                                            <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                                Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" OnClientClick="return imgRefreshCredential_OnClientClick (this);" />
                                                                        </td>
                                                                    </tr>
                                                                </table>
                                                            </CommandItemTemplate>
                                                            <Columns>
                                                                <telerik:GridBoundColumn DataField="Name" FilterControlAltText="Filter Name column"
                                                                    HeaderText="Name" SortExpression="Name" UniqueName="Name" CurrentFilterFunction="StartsWith"
                                                                    AutoPostBackOnFilter="true" FilterControlWidth="80%">
                                                                    <HeaderStyle Font-Bold="true" VerticalAlign="top" HorizontalAlign="Center" Wrap="False"
                                                                        Width="250px" />
                                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="top" Wrap="False" Width="250px" />
                                                                </telerik:GridBoundColumn>
                                                                <telerik:GridBoundColumn DataField="Code" FilterControlAltText="Filter Code column"
                                                                    HeaderText="Code" SortExpression="Code" UniqueName="Code" CurrentFilterFunction="StartsWith"
                                                                    AutoPostBackOnFilter="true" FilterControlWidth="80%">
                                                                    <HeaderStyle Font-Bold="true" VerticalAlign="top" HorizontalAlign="Center" Wrap="False"
                                                                        Width="350px" />
                                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="top" Wrap="true" Width="350px" />
                                                                </telerik:GridBoundColumn>
                                                                <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" FilterControlAltText="Filter column column"
                                                                    UniqueName="DeleteProvCreden" ConfirmTextFields="Name">
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                                                                </telerik:GridButtonColumn>
                                                            </Columns>
                                                        </MasterTableView>
                                                    </telerik:RadGrid>
                                                </td>
                                            </tr>
                                        </table>
                                    </telerik:RadPageView>
                                    <telerik:RadPageView ID="rpvProvAlias" runat="server" Width="100%">
                                        <table id="tblali" width="910px" runat="server" style="table-layout: fixed">
                                            <tr>
                                                <td>
                                                    <telerik:RadGrid ID="rgAlias" runat="server" GridLines="None" Width="100%" AllowSorting="true"
                                                        AllowFilteringByColumn="true">
                                                        <ClientSettings>
                                                            <Scrolling AllowScroll="true" UseStaticHeaders="true" FrozenColumnsCount="3" />
                                                            <Selecting AllowRowSelect="true" />
                                                            <ClientEvents OnGridCreated="Provider_GridCreated" OnCommand="rgAlias_OnCommand"
                                                                OnRowDataBound="rgAlias_OnRowDataBound" />
                                                        </ClientSettings>
                                                        <MasterTableView AutoGenerateColumns="false" CommandItemDisplay="Top" ClientDataKeyNames="pty_als_id,PTY_ID,pty_als_typ_id,Description,ptyAlias,AliasType"
                                                            AllowSorting="true" AllowMultiColumnSorting="true">
                                                            <CommandItemSettings AddNewRecordText="Add Alias" RefreshText="" />
                                                            <NoRecordsTemplate>
                                                                <center>
                                                                    No records to display
                                                                </center>
                                                            </NoRecordsTemplate>
                                                            <CommandItemTemplate>
                                                                <table id="tblAliasCmItmTmplte" runat="server" width="100%">
                                                                    <tr>
                                                                        <td style="width: 20px">
                                                                            <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                                                ToolTip="Add Alias" CommandName="InitInsert" OnClientClick="return lbAliasAdd_OnClientClick (this);" />
                                                                        </td>
                                                                        <td style="white-space: nowrap">
                                                                            <asp:LinkButton ID="lbAddNewRecord" runat="server" Text="Add Alias" ForeColor="White"
                                                                                CommandName="InitInsert" OnClientClick="return lbAliasAdd_OnClientClick (this);"></asp:LinkButton>
                                                                        </td>
                                                                        <td align="right" style="white-space: nowrap; width: 70px;">
                                                                            <asp:LinkButton ID="LnkAliasClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                                                OnClientClick="return LnkAliasClearFilter_OnClientClick(this);"></asp:LinkButton>
                                                                        </td>
                                                                        <td align="right" style="white-space: nowrap; width: 63px;">
                                                                            <asp:LinkButton ID="LnkAliasShowFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"
                                                                                OnClientClick="return LnkAliasShowFilter_OnClientClick(this);"></asp:LinkButton>
                                                                        </td>
                                                                        <td align="right" width="20px" style="white-space: nowrap">
                                                                            <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                                Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" OnClientClick="return imgRefreshAlias_OnClientClick (this);" />
                                                                        </td>
                                                                    </tr>
                                                                </table>
                                                            </CommandItemTemplate>
                                                            <Columns>
                                                                <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="EditProvAlias">
                                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Width="50px" />
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Width="50px" />
                                                                </telerik:GridEditCommandColumn>
                                                                <telerik:GridBoundColumn DataField="AliasType" FilterControlAltText="Filter AliasType column"
                                                                    HeaderText="Alias Type" SortExpression="AliasType" UniqueName="AliasType" CurrentFilterFunction="StartsWith"
                                                                    AutoPostBackOnFilter="true" FilterControlWidth="80%">
                                                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="top" Wrap="False"
                                                                        Width="150px" />
                                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="top" Wrap="False" Width="150px" />
                                                                </telerik:GridBoundColumn>
                                                                <telerik:GridBoundColumn DataField="Description" FilterControlAltText="Filter Description column"
                                                                    HeaderText="Description" SortExpression="Description" UniqueName="Description"
                                                                    CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" FilterControlWidth="80%">
                                                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="top" Wrap="False"
                                                                        Width="300px" />
                                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="top" Wrap="true" Width="300px" />
                                                                </telerik:GridBoundColumn>
                                                                <telerik:GridBoundColumn DataField="ptyAlias" FilterControlAltText="Filter ptyAlias column"
                                                                    HeaderText="Alias" SortExpression="ptyAlias" UniqueName="ptyAlias" CurrentFilterFunction="StartsWith"
                                                                    AutoPostBackOnFilter="true" FilterControlWidth="80%">
                                                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="top" Wrap="False"
                                                                        Width="150px" />
                                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="top" Wrap="true" Width="150px" />
                                                                </telerik:GridBoundColumn>
                                                                <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" FilterControlAltText="Filter column column"
                                                                    UniqueName="DeleteProvAlias">
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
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
                    </table>
                </td>
            </tr>
        </table>
        <telerik:RadWindow ID="rwAddressSave" runat="server" Modal="true" VisibleStatusbar="false"
            CenterIfModal="true" Title="Add Address" Behaviors="Resize,move" Width="800px"
            Height="250px" KeepInScreenBounds="true" OnClientClose="rwAddressSave_OnClientClose">
            <ContentTemplate>
                <table id="tblAddressSave" runat="server" width="100%" style="table-layout: fixed;">
                    <tr>
                        <td>
                            <table width="723px" style="table-layout: fixed;">
                                <tr>
                                    <td style="width: 80px" valign="top" nowrap="nowrap">
                                        <asp:Label ID="lblAddressType" runat="server" Text="Address Type"></asp:Label>
                                    </td>
                                    <td style="width: 140px" valign="top">
                                        <telerik:RadComboBox ID="rcbAddTypeCode" runat="server" OnClientKeyPressing="Provider_OnClientKeyPressing"
                                            MarkFirstMatch="true" EmptyMessage="Select" TabIndex="101" Filter="StartsWith"
                                            HighlightTemplatedItems="true" ChangeTextOnKeyBoardNavigation="true" DataValueField="add_type_id"
                                            DataTextField="add_type_code" OnClientItemsRequested="rcb_OnClientItemsRequested"
                                            AppendDataBoundItems="true" DropDownWidth="150px" Width="90%" EnableLoadOnDemand="true">
                                            <WebServiceSettings Path="Provider.aspx" Method="GetAddressType">
                                            </WebServiceSettings>
                                            <HeaderTemplate>
                                                <table>
                                                    <tr>
                                                        <td align="left" style="width: 80px;">
                                                            <asp:Label ID="lblAddTypCode" runat="server" Text="Address Type">
                                                            </asp:Label>
                                                        </td>
                                                    </tr>
                                                </table>
                                            </HeaderTemplate>
                                            <ClientItemTemplate>
                                                            <table >
                                                        <tr>
                                                            <td align="left" style="width: 80px;">
                                                               #= Text #
                                                            </td> 
                                                        </tr>
                                                    </table>
                                            </ClientItemTemplate>
                                        </telerik:RadComboBox>
                                        <asp:Label ID="lblManAddTypeCode" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvAddTypeCode" runat="server" ControlToValidate="rcbAddTypeCode"
                                            ErrorMessage="Please select Address Type" ForeColor="Red" Display="Dynamic" ValidationGroup="vgAddress"></asp:RequiredFieldValidator>
                                    </td>
                                    <td style="width: 65px" valign="top">
                                        <asp:Label ID="lblAddress1" runat="server" Text="Address"></asp:Label>
                                    </td>
                                    <td style="width: 210px" valign="top">
                                        <telerik:RadTextBox ID="rtbAddress1" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                            TabIndex="102" MaxLength="60" Width="190px" Style="text-transform: uppercase">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblManAddress1" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvAddress1" runat="server" ControlToValidate="rtbAddress1"
                                            Display="Dynamic" ErrorMessage="Please enter Address" ForeColor="Red" ValidationGroup="vgAddress"></asp:RequiredFieldValidator>
                                    </td>
                                    <td style="width: 60px" valign="top">
                                        <asp:Label ID="lblAddress2" runat="server" Text="Address 2"></asp:Label>
                                    </td>
                                    <td style="width: 200px" valign="top">
                                        <telerik:RadTextBox ID="rtbAddress2" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                            TabIndex="103" MaxLength="60" Width="190px" Style="text-transform: uppercase">
                                        </telerik:RadTextBox>
                                    </td>
                                </tr>
                            </table>
                        </td>
                    </tr>
                    <tr>
                        <td>
                            <table width="430px" style="table-layout: fixed;">
                                <tr>
                                    <td style="width: 80px" valign="top">
                                        <asp:Label ID="lblAddress3" runat="server" Text="Address 3"></asp:Label>
                                    </td>
                                    <td style="width: 140px" valign="top">
                                        <telerik:RadTextBox ID="rtbAddress3" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                            TabIndex="103" MaxLength="60" Width="130px" Style="text-transform: uppercase">
                                        </telerik:RadTextBox>
                                    </td>
                                    <td style="width: 65px" valign="top">
                                        <asp:Label ID="lblCity" runat="server" Text="City"></asp:Label>
                                    </td>
                                    <td style="width: 100px" valign="top">
                                        <telerik:RadTextBox ID="rtbCity" runat="server" MaxLength="30" ClientEvents-OnKeyPress="RestrictEnterKey"
                                            TabIndex="104" Width="90px" Style="text-transform: uppercase">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblManCity" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvCity" runat="server" ControlToValidate="rtbCity"
                                            Display="Dynamic" ErrorMessage="Please enter City" ForeColor="Red" ValidationGroup="vgAddress"></asp:RequiredFieldValidator>
                                    </td>
                                    <td style="width: 30px" valign="top">
                                        <asp:Label ID="lblState" runat="server" Text="State"></asp:Label>
                                    </td>
                                    <td style="width: 80px" valign="top">
                                        <telerik:RadTextBox ID="rtbState" runat="server" MaxLength="2" ClientEvents-OnKeyPress="RestrictEnterKey"
                                            TabIndex="105" Width="50px" Style="text-transform: uppercase">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblManState" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvState" runat="server" ControlToValidate="rtbState"
                                            Display="Dynamic" ErrorMessage="Please enter State" ForeColor="Red" ValidationGroup="vgAddress"></asp:RequiredFieldValidator>
                                    </td>
                                    <td style="width: 50px" valign="top">
                                        <asp:Label ID="lblAddrZip" runat="server" Text="Zip"></asp:Label>
                                    </td>
                                    <td style="width: 80px" valign="top">
                                        <telerik:RadTextBox ID="rtbZip" runat="server" MaxLength="10" ClientEvents-OnKeyPress="RestrictEnterKey"
                                            TabIndex="106" Width="60px">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblManZip" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvZip" runat="server" ControlToValidate="rtbZip"
                                            Display="Dynamic" ErrorMessage="Please enter Zip" ForeColor="Red" ValidationGroup="vgAddress"></asp:RequiredFieldValidator>
                                    </td>
                                    <td style="width: 80px" valign="top">
                                        <asp:CheckBox ID="cbActiveFlag" runat="server" Checked="true" Text="Active?" TabIndex="107" />
                                    </td>
                                </tr>
                            </table>
                        </td>
                    </tr>
                    <tr>
                        <td>
                            <table width="430px" style="table-layout: fixed;">
                                <tr>
                                    <td style="width: 80px" valign="top">
                                        <asp:Label ID="lblEffDate" runat="server" Text="Eff Date"></asp:Label>
                                    </td>
                                    <td style="width: 140px" valign="top">
                                        <telerik:RadDatePicker ID="rdpAdrEffDate" runat="server" Width="100px" AutoPostBack="false"
                                            MinDate="01/01/1800" MaxDate="01/01/3000" DateInput-DateFormat="MM-dd-yyyy">
                                            <DateInput ID="diAdrEffDate" runat="server" TabIndex="108" DisplayDateFormat="MM-dd-yyyy">
                                                <ClientEvents OnKeyPress="RestrictEnterKey" />
                                            </DateInput>
                                        </telerik:RadDatePicker>
                                        <asp:Label ID="lblManEffDate" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvAdrEffDate" runat="server" ControlToValidate="rdpAdrEffDate"
                                            Display="Dynamic" ErrorMessage="Please enter Eff Date" ForeColor="Red" ValidationGroup="vgAddress"></asp:RequiredFieldValidator>
                                    </td>
                                    <td style="width: 65px" valign="top" nowrap="nowrap">
                                        <asp:Label ID="lblTermDate" runat="server" Text="Term Date"></asp:Label>
                                    </td>
                                    <td style="width: 385px" valign="top" nowrap="nowrap">
                                        <telerik:RadDatePicker ID="rdpAdrTermDate" runat="server" Width="100px" AutoPostBack="false"
                                            MinDate="01/01/1800" MaxDate="01/01/3000" DateInput-DateFormat="MM-dd-yyyy">
                                            <DateInput ID="DateInput2" runat="server" TabIndex="109" DisplayDateFormat="MM-dd-yyyy">
                                                <ClientEvents OnKeyPress="RestrictEnterKey" />
                                            </DateInput>
                                        </telerik:RadDatePicker>
                                    </td>
                                    <td>
                                    </td>
                                    <td>
                                    </td>
                                </tr>
                            </table>
                        </td>
                    </tr>
                    <tr>
                        <td>
                            <table>
                                <tr align="center">
                                    <td width="250px">
                                    </td>
                                    <td colspan="4" align="center" valign="top">
                                        <telerik:RadButton ID="rbAddrSave" runat="server" Text="Save" AutoPostBack="false"
                                            OnClientClicked="rbAddrSave_OnClientClicked" TabIndex="111" ValidationGroup="vgAddress"
                                            Width="100px" CausesValidation="true">
                                        </telerik:RadButton>
                                        <telerik:RadButton ID="rbAddrCancel" runat="server" Text="Cancel" OnClientClicked="rbAddrCancel_OnClientClicked"
                                            AutoPostBack="false" Width="100px" TabIndex="112" CausesValidation="false">
                                        </telerik:RadButton>
                                    </td>
                                </tr>
                            </table>
                        </td>
                    </tr>
                </table>
            </ContentTemplate>
        </telerik:RadWindow>
        <telerik:RadWindow ID="rwPartySearch" runat="server" Modal="true" KeepInScreenBounds="true"
            Title="Providers" VisibleStatusbar="false" Behaviors="Resize,Move,Close" Width="1000px">
            <ContentTemplate>
                <table id="tblPartySearch" runat="server">
                    <tr>
                        <td>
                            <asp:Label ID="lblSSN" runat="server" Text="TIN/SSN: "></asp:Label>
                        </td>
                        <td>
                            <telerik:RadTextBox ID="rtbSSN" runat="server" Width="140px" TabIndex="15">
                            </telerik:RadTextBox>
                        </td>
                        <td>
                            <asp:Label ID="Label1" runat="server" Text="First Name:"></asp:Label>
                        </td>
                        <td>
                            <telerik:RadTextBox ID="rtbParty" runat="server" Width="140px" Wrap="false" TabIndex="16"
                                Style="text-transform: uppercase">
                            </telerik:RadTextBox>
                        </td>
                    </tr>
                    <tr>
                        <td>
                            <asp:Label ID="lblLastName" runat="server" Text="Last Name: "></asp:Label>
                        </td>
                        <td>
                            <telerik:RadTextBox ID="rtbLastName" runat="server" Width="140px" TabIndex="17" Style="text-transform: uppercase">
                            </telerik:RadTextBox>
                        </td>
                        <td>
                            <asp:Label ID="lblPtyID" runat="server" Text="Pty ID: "></asp:Label>
                        </td>
                        <td>
                            <telerik:RadTextBox ID="rtbPtyID" runat="server" Width="140px" TabIndex="18">
                            </telerik:RadTextBox>
                        </td>
                    </tr>
                    <tr>
                        <td colspan="4" align="center">
                            <telerik:RadButton ID="rbPartyFind" runat="server" Text="Find" AutoPostBack="false"
                                TabIndex="19" OnClientClicking="rbPartyFind_OnClientClicking">
                            </telerik:RadButton>
                        </td>
                    </tr>
                    <tr>
                        <td colspan="4">
                            <telerik:RadGrid ID="rgParty" runat="server" AllowSorting="true" AutoGenerateColumns="false"
                                Width="970px" Font-Size="8pt" EnableViewState="false" AllowPaging="true" PagerStyle-AlwaysVisible="true"
                                PagerStyle-Mode="NumericPages" PagerStyle-PageButtonCount="10">
                                <ClientSettings ClientEvents-OnCommand="rgParty_OnCommand" Selecting-AllowRowSelect="true"
                                    Scrolling-AllowScroll="true" Scrolling-UseStaticHeaders="true" ClientEvents-OnRowSelected="rgParty_OnRowSelected">
                                </ClientSettings>
                                <MasterTableView HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true"
                                    AllowMultiColumnSorting="true" CommandItemDisplay="None" ClientDataKeyNames="fid_ssn,first_name,name,pty_id,middle_initial,npi,gender,provider_category">
                                    <NoRecordsTemplate>
                                        <center>
                                            No records to display.</center>
                                    </NoRecordsTemplate>
                                    <Columns>
                                        <telerik:GridClientSelectColumn ItemStyle-Width="30px" HeaderStyle-Width="30px" ItemStyle-VerticalAlign="Top">
                                        </telerik:GridClientSelectColumn>
                                        <telerik:GridBoundColumn HeaderText="TIN/SSN" DataField="fid_ssn" SortExpression="fid_ssn"
                                            HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false"
                                            HeaderStyle-Width="50px" ItemStyle-Width="50px">
                                        </telerik:GridBoundColumn>
                                        <telerik:GridBoundColumn HeaderText="Name" DataField="FullName" SortExpression="Name"
                                            HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="true"
                                            HeaderStyle-Width="100px" ItemStyle-Width="100px">
                                        </telerik:GridBoundColumn>
                                        <telerik:GridBoundColumn HeaderText="Pty ID" DataField="pty_id" SortExpression="pty_id"
                                            HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="true"
                                            ItemStyle-HorizontalAlign="Right" ItemStyle-Width="40px" HeaderStyle-Width="40px">
                                        </telerik:GridBoundColumn>
                                        <telerik:GridBoundColumn HeaderText="Address" DataField="address" SortExpression="address"
                                            HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="true"
                                            ItemStyle-HorizontalAlign="Left" ItemStyle-Width="250px" HeaderStyle-Width="250px">
                                        </telerik:GridBoundColumn>
                                    </Columns>
                                </MasterTableView>
                            </telerik:RadGrid>
                        </td>
                    </tr>
                </table>
            </ContentTemplate>
        </telerik:RadWindow>
        <telerik:RadWindow ID="rwCredential" runat="server" Modal="true" VisibleStatusbar="false"
            CenterIfModal="true" Behaviors="Resize,move,Close" Width="600px" Height="150px"
            KeepInScreenBounds="true" OnClientClose="rwCredential_OnClientClose">
            <ContentTemplate>
                <table id="tblCredentials" runat="server" width="560px" style="table-layout: fixed">
                    <tr>
                        <td>
                            <table>
                                <tr>
                                    <td valign="top">
                                        <asp:Label ID="lblCreName" runat="server" Text="Name"></asp:Label>
                                    </td>
                                    <td valign="top" width="190px">
                                        <telerik:RadComboBox ID="rcbCredentials" runat="server" DataTextField="NAME" DataValueField="Name"
                                            TabIndex="21" ChangeTextOnKeyBoardNavigation="true" EnableLoadOnDemand="true"
                                            AppendDataBoundItems="true" Width="180px" DropDownWidth="400px" EmptyMessage="Select"
                                            MarkFirstMatch="true" Filter="StartsWith" OnClientKeyPressing="Provider_OnClientKeyPressing"
                                            HighlightTemplatedItems="true" OnClientSelectedIndexChanged="rcbCredentials_OnClientSelectedIndexChanged"
                                            OnClientDropDownClosed="rcbCredentials_OnClientDropDownClosed">
                                            <WebServiceSettings Path="Provider.aspx" Method="GetCreName">
                                            </WebServiceSettings>
                                            <HeaderTemplate>
                                                <table>
                                                    <tr>
                                                        <td align="left" style="width: 100px">
                                                            <asp:Label ID="lblName" runat="server" Text="Name"></asp:Label>
                                                        </td>
                                                        <td align="left" style="width: 100px;">
                                                            <asp:Label ID="lblCode" runat="server" Text="Code">
                                                            </asp:Label>
                                                        </td>
                                                        <td align="left" style="width: 100px">
                                                            <asp:Label ID="lblDescription" runat="server" Text="Description"></asp:Label>
                                                        </td>
                                                    </tr>
                                                </table>
                                            </HeaderTemplate>
                                            <ClientItemTemplate>
                                             <table>
                                                    <tr>
                                                        <td align="left" style="width: 100px">
                                                             #= Text #
                                                        </td>
                                                        <td align="left" style="width: 100px">
                                                             #= Attributes.code # 
                                                        </td>
                                                        <td align="left" style="width: 100px">
                                                             #= Attributes.description # 
                                                        </td>
                                                    </tr>
                                                </table>
                                            </ClientItemTemplate>
                                        </telerik:RadComboBox>
                                        <asp:Label ID="lblProCredential" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                        </br>
                                        <asp:RequiredFieldValidator ID="rfvCredential" runat="server" Display="Dynamic" ControlToValidate="rcbCredentials"
                                            ErrorMessage="Please select Name" ForeColor="Red" ValidationGroup="vgProvCredentials"></asp:RequiredFieldValidator>
                                    </td>
                                    <td valign="top">
                                        <asp:Label ID="lblCreCode" runat="server" Text="Code"></asp:Label>
                                    </td>
                                    <td valign="top">
                                        <telerik:RadTextBox ID="rtbCreCode" runat="server" Width="250px" ReadOnly="true">
                                        </telerik:RadTextBox>
                                    </td>
                                </tr>
                            </table>
                            <table>
                                <tr>
                                    <td width="200px">
                                    </td>
                                    <td valign="top">
                                        <telerik:RadButton ID="rbCreSave" runat="server" Text="Save" ValidationGroup="vgProvCredentials"
                                            OnClientClicked="rbCreSave_OnClientClicked" AutoPostBack="false" TabIndex="22">
                                        </telerik:RadButton>
                                        <telerik:RadButton ID="rbCreCancel" runat="server" Text="Cancel" OnClientClicked="rbCreCancel_OnClientClicked"
                                            AutoPostBack="false" TabIndex="23">
                                        </telerik:RadButton>
                                    </td>
                                </tr>
                            </table>
                        </td>
                    </tr>
                </table>
            </ContentTemplate>
        </telerik:RadWindow>
        <telerik:RadWindow ID="rwContactInfoSave" runat="server" Modal="true" VisibleStatusbar="false"
            CenterIfModal="true" Behaviors="Resize,move" Width="540px" Height="220px" KeepInScreenBounds="true"
            OnClientClose="rwContactInfoSave_OnClientClose">
            <ContentTemplate>
                <table id="tblContactInfoSave" runat="server" width="480px" style="table-layout: fixed">
                    <tr>
                        <td style="width: 60px" valign="top">
                            <asp:Label ID="lblType" runat="server" Text="Type"></asp:Label>
                        </td>
                        <td style="width: 160px" valign="top">
                            <telerik:RadComboBox ID="rcbContactTyp" runat="server" EmptyMessage="Select" EnableLoadOnDemand="true"
                                AutoPostBack="false" OnClientKeyPressing="Provider_OnClientKeyPressing" ChangeTextOnKeyBoardNavigation="true"
                                OnClientItemsRequested="rcb_OnClientItemsRequested" Filter="StartsWith" TabIndex="121"
                                MarkFirstMatch="true" OnClientItemsRequesting="rcbContactTyp_OnClientItemsRequesting"
                                OnClientSelectedIndexChanged="rcbContactTyp_OnClientSelectedIndexChanged" HighlightTemplatedItems="true"
                                OnClientDropDownClosed="rcbContactTyp_OnClientDropDownClosed" Width="140px">
                                <WebServiceSettings Path="Provider.aspx" Method="GetContactType">
                                </WebServiceSettings>
                                <ClientItemTemplate>
                                                                 #= Text#
                                </ClientItemTemplate>
                            </telerik:RadComboBox>
                            <asp:Label ID="lblEdContyp" runat="server" SkinID="NoBold" Style="display: none;"></asp:Label>
                            <asp:HiddenField ID="hfInfTypId" runat="server" />
                            <asp:Label ID="lblTypMand" runat="server" ForeColor="Red" Text="*"></asp:Label>
                            <br />
                            <asp:RequiredFieldValidator ID="rfvContactType" runat="server" ControlToValidate="rcbContactTyp"
                                ErrorMessage="Please select Coverage Type" ForeColor="Red" Display="Dynamic"
                                ValidationGroup="vgContactType"></asp:RequiredFieldValidator>
                        </td>
                        <td style="width: 60px" valign="top">
                            <asp:Label ID="lblInfo" runat="server" Text="Info"></asp:Label>
                        </td>
                        <td style="width: 200px" valign="top">
                            <telerik:RadTextBox ID="rtbInfo" runat="server" TabIndex="122" Style="text-transform: uppercase"
                                ClientEvents-OnKeyPress="RestrictEnterKey" Width="180" MaxLength="60">
                            </telerik:RadTextBox>
                            <asp:Label ID="lblInfoImp" runat="server" ForeColor="Red" Text="*"></asp:Label>
                            <br />
                            <asp:RequiredFieldValidator ID="rfvInfo" runat="server" ControlToValidate="rtbInfo"
                                ErrorMessage="Please enter Info" ForeColor="Red" ValidationGroup="vgContactType"
                                Display="Dynamic"></asp:RequiredFieldValidator>
                        </td>
                    </tr>
                    <tr>
                        <td style="width: 63px" valign="top">
                            <asp:Label ID="lblContactEffDate" runat="server" Text="Eff Date"></asp:Label>
                        </td>
                        <td style="width: 110px" valign="top">
                            <telerik:RadDatePicker ID="rdpContactEffdate" runat="server" Width="100px" MaxDate="01-01-3000"
                                MinDate="01-01-1800">
                                <DateInput ID="diContactEffdate" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                                    ClientEvents-OnKeyPress="RestrictEnterKey" TabIndex="123">
                                </DateInput>
                            </telerik:RadDatePicker>
                            <asp:Label ID="lblEffDateImportant" runat="server" ForeColor="Red" Text="*"></asp:Label>
                            <br />
                            <asp:RequiredFieldValidator ID="rfvContactEffDate" runat="server" ControlToValidate="rdpContactEffdate"
                                ErrorMessage="Please enter Eff Date" ForeColor="Red" ValidationGroup="vgContactType"
                                Display="Dynamic"></asp:RequiredFieldValidator>
                        </td>
                        <td style="width: 60px" valign="top">
                            <asp:Label ID="lblContactTermDate" runat="server" Text="Term Date"></asp:Label>
                        </td>
                        <td style="width: 100px" valign="top">
                            <telerik:RadDatePicker ID="rdpContactTermDate" runat="server" Width="100px" MaxDate="01-01-3000"
                                MinDate="01-01-1800">
                                <DateInput ID="diContactTermDate" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                                    ClientEvents-OnKeyPress="RestrictEnterKey" TabIndex="124">
                                </DateInput>
                            </telerik:RadDatePicker>
                        </td>
                    </tr>
                    <tr>
                        <td style="width: 60px" valign="top">
                            <asp:Label ID="lblQualifier" runat="server" Text="Qualifier"></asp:Label>
                        </td>
                        <td style="width: 420px" valign="top">
                            <telerik:RadTextBox ID="rtbQualifier" runat="server" TabIndex="125" Style="text-transform: uppercase"
                                ClientEvents-OnKeyPress="RestrictEnterKey" MaxLength="20" Resize="None" Width="420px">
                            </telerik:RadTextBox>
                        </td>
                    </tr>
                    <tr>
                        <td style="width: 60px" valign="top">
                            <asp:Label ID="lblContactNotes" runat="server" Text="Notes"></asp:Label>
                        </td>
                        <td style="width: 420px" valign="top">
                            <telerik:RadTextBox ID="rtbNotes" runat="server" TabIndex="126" Style="text-transform: uppercase"
                                TextMode="MultiLine" MaxLength="80" Resize="None" Width="420px">
                            </telerik:RadTextBox>
                        </td>
                    </tr>
                    <tr>
                        <td align="center" valign="top" colspan="4">
                            <telerik:RadButton ID="rbContactSave" runat="server" Text="Save" AutoPostBack="false"
                                OnClientClicked="rbContactSave_OnClientClicked" TabIndex="177" ValidationGroup="vgContactType"
                                Width="100px" CausesValidation="true">
                            </telerik:RadButton>
                            <telerik:RadButton ID="rbContactCancel" runat="server" Text="Cancel" AutoPostBack="false"
                                OnClientClicked="rbContactCancel_OnClientClicked" Width="100px" TabIndex="178"
                                CausesValidation="false">
                            </telerik:RadButton>
                        </td>
                    </tr>
                </table>
            </ContentTemplate>
        </telerik:RadWindow>
        <telerik:RadWindow ID="rwIPANet" runat="server" Modal="true" VisibleStatusbar="false"
            CenterIfModal="true" Behaviors="Resize,move,Close" Width="600px" Height="200px"
            KeepInScreenBounds="true" OnClientClose="rwIPANet_OnClientClose">
            <ContentTemplate>
                <table id="tblnetwork" width="580px" style="table-layout: fixed" runat="server">
                    <tr>
                        <td>
                            <table>
                                <tr>
                                    <td valign="top" width="110px">
                                        <asp:Label ID="lblNetPtyNum" runat="server" Text="Party Num"></asp:Label>
                                    </td>
                                    <td valign="top" width="130px">
                                        <telerik:RadComboBox ID="rcbPartyNum" runat="server" DataValueField="pty_id" MarkFirstMatch="true"
                                            AppendDataBoundItems="true" Width="120px" DropDownWidth="400px" EmptyMessage="select"
                                            DataTextField="pty_num" AllowCustomText="false" TabIndex="75" HighlightTemplatedItems="true"
                                            ChangeTextOnKeyBoardNavigation="true" Filter="StartsWith" OnClientKeyPressing="Provider_OnClientKeyPressing"
                                            EnableLoadOnDemand="true">
                                            <WebServiceSettings Path="Provider.aspx" Method="GetNetPty">
                                            </WebServiceSettings>
                                            <HeaderTemplate>
                                                <table>
                                                    <tr>
                                                        <td align="left" style="width: 100px;">
                                                            <asp:Label ID="lblProvClassCodeHdr" runat="server" Text="Pty Num"></asp:Label>
                                                        </td>
                                                        <td align="left" style="width: 100px">
                                                            <asp:Label ID="lblProvClassDescHdr" runat="server" Text="Name">
                                                            </asp:Label>
                                                        </td>
                                                    </tr>
                                                </table>
                                            </HeaderTemplate>
                                            <ClientItemTemplate>
                                             <table>
                                                    <tr>
                                                        <td align="left" style="width: 100px">
                                                             #= Text #
                                                        </td>
                                                        <td align="left" >
                                                             #= Attributes.name # 
                                                        </td>
                                                   </tr>
                                                </table>
                                            </ClientItemTemplate>
                                        </telerik:RadComboBox>
                                        <asp:Label ID="lblProvNetvalue" runat="server" SkinID="NoBold" Style="display: none;"></asp:Label>
                                        <asp:Label ID="lblProvNet" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                        </br>
                                        <asp:RequiredFieldValidator ID="rfvProvNet" runat="server" Display="Dynamic" ControlToValidate="rcbPartyNum"
                                            ErrorMessage="Please select Party Num" ForeColor="Red" ValidationGroup="vgProvNetwork"></asp:RequiredFieldValidator>
                                    </td>
                                    <td valign="top" width="80px">
                                        <asp:Label ID="lblNetEffDate" runat="server" Text="Effective Date"></asp:Label>
                                    </td>
                                    <td valign="top">
                                        <telerik:RadDatePicker ID="rdpProvNetEffDate" runat="server" Width="100px" AutoPostBack="false"
                                            MinDate="01/01/1900" MaxDate="01/01/3000" DateInput-DateFormat="MM-dd-yyyy">
                                            <DateInput ID="DateInput3" runat="server" TabIndex="76">
                                                <ClientEvents OnKeyPress="RestrictEnterKey" />
                                            </DateInput>
                                        </telerik:RadDatePicker>
                                        <asp:Label ID="lblManProvEffDate" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvProvNetEffDate" runat="server" ControlToValidate="rdpProvNetEffDate"
                                            ErrorMessage="Please enter Effective Date" ForeColor="Red" ValidationGroup="vgProvNetwork"
                                            Display="Dynamic"></asp:RequiredFieldValidator>
                                    </td>
                                </tr>
                            </table>
                            <table>
                                <tr>
                                    <td valign="top" width="110px">
                                        <asp:Label ID="lblNetTermDate" runat="server" Text="Termination Date"></asp:Label>
                                    </td>
                                    <td valign="top" width="110px">
                                        <telerik:RadDatePicker ID="rdpProvNetTermDate" runat="server" Width="100px" AutoPostBack="false"
                                            MinDate="01/01/1900" MaxDate="01/01/3000" DateInput-DateFormat="MM-dd-yyyy">
                                            <DateInput ID="DateInput1" runat="server" TabIndex="77">
                                                <ClientEvents OnKeyPress="RestrictEnterKey" />
                                            </DateInput>
                                        </telerik:RadDatePicker>
                                        <asp:CompareValidator ID="cvValNetTermDate" runat="server" ControlToCompare="rdpProvNetEffDate"
                                            ErrorMessage="</br>Term date must be greater than effective date</br>" Display="Dynamic"
                                            Operator="GreaterThanEqual" ControlToValidate="rdpProvNetTermDate" ForeColor="Red"
                                            ValidationGroup="vgProvNetwork" Type="Date"></asp:CompareValidator>
                                    </td>
                                </tr>
                            </table>
                            <table>
                                <tr>
                                    <td width="250px">
                                    </td>
                                    <td valign="top">
                                        <telerik:RadButton ID="rbNetSave" runat="server" Text="Save" ValidationGroup="vgProvNetwork"
                                            OnClientClicked="rbNetSave_OnClientClicked" AutoPostBack="false" TabIndex="78">
                                        </telerik:RadButton>
                                        <telerik:RadButton ID="rbNetCancel" runat="server" Text="Cancel" OnClientClicked="rbNetCancel_OnClientClicked"
                                            AutoPostBack="false" TabIndex="79">
                                        </telerik:RadButton>
                                    </td>
                                </tr>
                            </table>
                        </td>
                    </tr>
                </table>
            </ContentTemplate>
        </telerik:RadWindow>
        <telerik:RadWindow ID="rwSpecClass" runat="server" Modal="true" VisibleStatusbar="false"
            CenterIfModal="true" Behaviors="Resize,move,Close" Width="580px" Height="150px"
            KeepInScreenBounds="true" OnClientClose="rwSpecClass_OnClientClose">
            <ContentTemplate>
                <table id="tblSpecClass" runat="server" width="560px" style="table-layout: fixed">
                    <tr>
                        <td>
                            <table>
                                <tr>
                                    <td valign="top">
                                        <asp:Label ID="lblspecCode" runat="server" Text="Code"></asp:Label>
                                    </td>
                                    <td valign="top" width="140px">
                                        <telerik:RadComboBox ID="rcbProviderClassCode" runat="server" ChangeTextOnKeyBoardNavigation="true"
                                            EnableLoadOnDemand="true" MarkFirstMatch="true" OnClientSelectedIndexChanged="rcbProviderClassCode_OnClientSelectedIndexChanged"
                                            OnClientDropDownClosed="rcbProviderClassCode_OnClientDropDownClosed" DropDownWidth="500px"
                                            DataValueField="prv_cls_id" DataTextField="prv_cls_code" EmptyMessage="Select"
                                            HighlightTemplatedItems="true" Filter="StartsWith" AppendDataBoundItems="true"
                                            OnClientKeyPressing="Provider_OnClientKeyPressing" Width="120px" TabIndex="71">
                                            <WebServiceSettings Method="GetProviderClassCode" Path="Provider.aspx">
                                            </WebServiceSettings>
                                            <HeaderTemplate>
                                                <table width="420px">
                                                    <tr>
                                                        <td align="left" style="width: 100px;">
                                                            <asp:Label ID="lblProvClassCodeHdr" runat="server" Text="Code"></asp:Label>
                                                        </td>
                                                        <td align="left" style="width: 350px;">
                                                            <asp:Label ID="lblProvClassDescHdr" runat="server" Text="Description">
                                                            </asp:Label>
                                                        </td>
                                                    </tr>
                                                </table>
                                            </HeaderTemplate>
                                            <ClientItemTemplate>
                                                <table width="420px">
                                                    <tr>
                                                        <td align="left" style="width: 100px;">
                                                            #= Text #
                                                        </td> 
                                                        <td align="left" style="width: 350px;">
                                                            #= Attributes.description # 
                                                        </td>
                                                    </tr> 
                                                </table> 
                                            </ClientItemTemplate>
                                        </telerik:RadComboBox>
                                        <asp:Label ID="lblProCode" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                        </br>
                                        <asp:RequiredFieldValidator ID="rfvProvClassCode" runat="server" Display="Dynamic"
                                            ControlToValidate="rcbProviderClassCode" ErrorMessage="Please select Code" ForeColor="Red"
                                            ValidationGroup="ValidateProviderClass"></asp:RequiredFieldValidator>
                                    </td>
                                    <td valign="top">
                                        <asp:Label ID="lblProvDesc" runat="server" Text="Description"></asp:Label>
                                    </td>
                                    <td valign="top">
                                        <telerik:RadTextBox ID="rtbProvDesc" runat="server" Width="250px" ReadOnly="true"
                                            TabIndex="72">
                                        </telerik:RadTextBox>
                                    </td>
                                </tr>
                            </table>
                            <table>
                                <tr>
                                    <td width="200px">
                                    </td>
                                    <td valign="top">
                                        <telerik:RadButton ID="rbSpecSave" runat="server" Text="Save" ValidationGroup="ValidateProviderClass"
                                            AutoPostBack="false" OnClientClicked="rbSpecSave_OnClientClicked" TabIndex="73">
                                        </telerik:RadButton>
                                        <telerik:RadButton ID="rbSpecCancel" runat="server" Text="Cancel" OnClientClicked="rbSpecCancel_OnClientClicked"
                                            AutoPostBack="false" CausesValidation="false" TabIndex="74">
                                        </telerik:RadButton>
                                    </td>
                                </tr>
                            </table>
                        </td>
                    </tr>
                </table>
            </ContentTemplate>
        </telerik:RadWindow>
        <telerik:RadWindow ID="rwAffiliation" runat="server" Modal="true" VisibleStatusbar="false"
            CenterIfModal="true" Behaviors="Resize,move,Close" Width="600px" Height="250px"
            KeepInScreenBounds="true" OnClientClose="rwAffiliation_OnClientClose">
            <ContentTemplate>
                <table id="tblAffiliation" runat="server" width="580px" style="table-layout: fixed">
                    <tr>
                        <td>
                            <table>
                                <tr>
                                    <td valign="top" width="60px">
                                        <asp:Label ID="lblAffTIN" runat="server" Text="TIN"></asp:Label>
                                    </td>
                                    <td valign="top" width="150px">
                                        <telerik:RadComboBox ID="rcbAffliationSSN" runat="server" Width="100px" EmptyMessage=""
                                            TabIndex="1" HighlightTemplatedItems="true" DropDownWidth="400px" EnableLoadOnDemand="true"
                                            OnClientItemsRequesting="rcbAffliationSSN_OnClientItemsRequesting" OnClientItemsRequested="Provider_OnClientItemsRequested"
                                            AppendDataBoundItems="true" OnClientSelectedIndexChanged="rcbAffliationSSN_OnClientSelectedIndexChanged"
                                            DataValueField="pty_id" OnClientKeyPressing="Provider_OnClientKeyPressing" DataTextField="fid_ssn"
                                            ChangeTextOnKeyBoardNavigation="true" OnClientDropDownClosed="rcbAffliationSSN_OnClientDropDownClosed"
                                            AutoPostBack="false" Filter="StartsWith" MarkFirstMatch="true">
                                            <HeaderTemplate>
                                                <table width="100%">
                                                    <tr>
                                                        <td align="left" style="width: 35%;">
                                                            <asp:Label ID="lblHdrSSN" runat="server" Text="TIN/SSN"></asp:Label>
                                                        </td>
                                                        <td align="left" style="width: 30%;">
                                                            <asp:Label ID="lblHdrPtyID" runat="server" Text="PTY ID"></asp:Label>
                                                        </td>
                                                        <td align="left" style="width: 35%;">
                                                            <asp:Label ID="lblHdrName" runat="server" Text="Name"></asp:Label>
                                                        </td>
                                                    </tr>
                                                </table>
                                            </HeaderTemplate>
                                            <ClientItemTemplate>
                                                                          <table width="100%">
                                                                           <tr>
                                                                        <td align="left" valign="top" style="width: 35%;">
                                                                               #= Text #
                                                                         </td>
                                                                              <td align="left" valign="top" style="width: 30%;">
                                                                                   #= Attributes.pty_id #     
                                                                                  </td>
                                                                                   <td align="left" valign="top" style="width: 35%;">
                                                                                    #= Attributes.name #     
                                                                                  </td>
                                                                                  </tr>
                                                                                        </table>
                                            </ClientItemTemplate>
                                            <WebServiceSettings Path="Provider.aspx" Method="GetrcbSSN">
                                            </WebServiceSettings>
                                        </telerik:RadComboBox>
                                        <asp:Label ID="lblManProvSSN" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvProvSSN" runat="server" ControlToValidate="rcbAffliationSSN"
                                            ErrorMessage="Please select TIN" ForeColor="Red" ValidationGroup="vgProvAffiliation"
                                            Display="Dynamic"></asp:RequiredFieldValidator>
                                    </td>
                                    <td valign="top" width="60px">
                                        <asp:Label ID="lblAffiName" runat="server" Text="Name"></asp:Label>
                                    </td>
                                    <td valign="top">
                                        <telerik:RadTextBox ID="rtbAffiName" runat="server" ReadOnly="true" Width="250px">
                                        </telerik:RadTextBox>
                                    </td>
                                </tr>
                            </table>
                            <table>
                                <tr>
                                    <td valign="top" width="60px">
                                        <asp:Label ID="lblAffiPtyId" runat="server" Text="Pty Id"></asp:Label>
                                    </td>
                                    <td valign="top" width="150px">
                                        <telerik:RadTextBox ID="rtbAffiPtyId" runat="server" ReadOnly="true" Width="110px">
                                        </telerik:RadTextBox>
                                    </td>
                                    <td valign="top" width="60px">
                                        <asp:Label ID="lblAffiEffDate" runat="server" Text="Eff Date"></asp:Label>
                                    </td>
                                    <td valign="top">
                                        <telerik:RadDatePicker ID="rdpProvEffDate" runat="server" Width="100px" AutoPostBack="false"
                                            MinDate="01/01/1900" MaxDate="01/01/3000">
                                            <DateInput ID="diAffEffDate" runat="server" DateFormat="MM-dd-yyyy" TabIndex="2"
                                                ClientEvents-OnKeyPress="RestrictEnterKey">
                                            </DateInput>
                                        </telerik:RadDatePicker>
                                        <asp:Label ID="lblAffrfv" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvProvEffDate" runat="server" ControlToValidate="rdpProvEffDate"
                                            ErrorMessage="Please enter Eff Date" ForeColor="Red" ValidationGroup="vgProvAffiliation"
                                            Display="Dynamic"></asp:RequiredFieldValidator>
                                    </td>
                                </tr>
                            </table>
                            <table>
                                <tr>
                                    <td valign="top" width="60px">
                                        <asp:Label ID="lblAffiTermDate" runat="server" Text="Term Date"></asp:Label>
                                    </td>
                                    <td valign="top" width="150px">
                                        <telerik:RadDatePicker ID="rdpProvTermDate" runat="server" Width="100px" AutoPostBack="false"
                                            MinDate="01/01/1900" MaxDate="01/01/3000">
                                            <DateInput ID="diAffTermDate" runat="server" DateFormat="MM-dd-yyyy" TabIndex="3"
                                                ClientEvents-OnKeyPress="RestrictEnterKey">
                                            </DateInput>
                                        </telerik:RadDatePicker>
                                        <asp:CompareValidator ID="cvValTermDate" runat="server" ControlToCompare="rdpProvEffDate"
                                            ErrorMessage="</br>Term date must be greater than effective date</br>" Display="Dynamic"
                                            Operator="GreaterThanEqual" ControlToValidate="rdpProvTermDate" ForeColor="Red"
                                            ValidationGroup="vgProvAffiliation" Type="Date"></asp:CompareValidator>
                                    </td>
                                </tr>
                            </table>
                            <table>
                                <tr>
                                    <td width="250px">
                                    </td>
                                    <td valign="top">
                                        <telerik:RadButton ID="rbAffiSave" runat="server" Text="Save" ValidationGroup="vgProvAffiliation"
                                            AutoPostBack="false" OnClientClicked="rbAffiSave_OnClientClicked" TabIndex="4">
                                        </telerik:RadButton>
                                        <telerik:RadButton ID="rbAffiCancel" runat="server" Text="Cancel" AutoPostBack="false"
                                            OnClientClicked="rbAffiCancel_OnClientClicked" TabIndex="5">
                                        </telerik:RadButton>
                                    </td>
                                </tr>
                            </table>
                        </td>
                    </tr>
                </table>
            </ContentTemplate>
        </telerik:RadWindow>
        <telerik:RadWindow ID="rwAlias" runat="server" Modal="true" VisibleStatusbar="false"
            CenterIfModal="true" Behaviors="Resize,move,Close" Width="600px" Height="200px"
            KeepInScreenBounds="true" OnClientClose="rwAlias_OnClientClose">
            <ContentTemplate>
                <table id="tblAlias" width="580px" style="table-layout: fixed" runat="server">
                    <tr>
                        <td>
                            <table>
                                <tr>
                                    <td valign="top" width="70px">
                                        <asp:Label ID="lblAliasType" runat="server" Text="Alias Type"></asp:Label>
                                    </td>
                                    <td valign="top" width="130px">
                                        <telerik:RadComboBox ID="rcbProviderAliasType" runat="server" EnableLoadOnDemand="true"
                                            ChangeTextOnKeyBoardNavigation="true" MarkFirstMatch="true" OnClientSelectedIndexChanged="rcbProviderAliasCode_OnClientSelectedIndexChanged"
                                            DropDownWidth="500px" DataTextField="pty_als_typ_code" DataValueField="pty_als_typ_id"
                                            Filter="StartsWith" OnClientKeyPressing="Provider_OnClientKeyPressing" OnClientDropDownClosed="rcbProviderAliasType_OnClientDropDownClosed"
                                            EmptyMessage="Select" HighlightTemplatedItems="true" Width="120px" TabIndex="11">
                                            <WebServiceSettings Path="Provider.aspx" Method="GetAliasTypeCode">
                                            </WebServiceSettings>
                                            <HeaderTemplate>
                                                <table width="420px">
                                                    <tr>
                                                        <td align="left" style="width: 100px;">
                                                            <asp:Label ID="lblProvClassCodeHdr" runat="server" Text="Code"></asp:Label>
                                                        </td>
                                                        <td align="left" style="width: 350px;">
                                                            <asp:Label ID="lblProvClassDescHdr" runat="server" Text="Description">
                                                            </asp:Label>
                                                        </td>
                                                    </tr>
                                                </table>
                                            </HeaderTemplate>
                                            <ClientItemTemplate>
                                             <table>
                                                    <tr>
                                                        <td align="left" style="width: 100px">
                                                             #= Text #
                                                        </td>
                                                        <td align="left" >
                                                             #= Attributes.description # 
                                                        </td>
                                                   </tr>
                                                </table>
                                            </ClientItemTemplate>
                                        </telerik:RadComboBox>
                                        <asp:Label ID="lblValAliasType" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                        </br>
                                        <asp:RequiredFieldValidator ID="rfvProvAlias" runat="server" Display="Dynamic" ControlToValidate="rcbProviderAliasType"
                                            ErrorMessage="Please select Alias Type" ForeColor="Red" ValidationGroup="vgProviderAlias"></asp:RequiredFieldValidator>
                                    </td>
                                    <td valign="top" width="80px">
                                        <asp:Label ID="lblAliDesc" runat="server" Text="Description"></asp:Label>
                                    </td>
                                    <td valign="top">
                                        <telerik:RadTextBox ID="rtbAliDescription" runat="server" ReadOnly="true" Width="250px">
                                        </telerik:RadTextBox>
                                    </td>
                                </tr>
                            </table>
                            <table>
                                <tr>
                                    <td valign="top" width="70px">
                                        <asp:Label ID="lblAlias" runat="server" Text="Alias"></asp:Label>
                                    </td>
                                    <td valign="top" width="110px">
                                        <telerik:RadTextBox ID="rtbAlias" runat="server" TabIndex="12" Text='<%# Bind("PTY_ALIAS") %>'
                                            ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                            MaxLength="20" Width="80%" Style="text-transform: uppercase">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblValAlias" runat="server" ForeColor="Red" Text="*"></asp:Label></br>
                                        <asp:RequiredFieldValidator ID="rfvASODescription" runat="server" ControlToValidate="rtbAlias"
                                            ForeColor="Red" ValidationGroup="vgProviderAlias" ErrorMessage="Please enter Alias"
                                            Display="Dynamic"></asp:RequiredFieldValidator>
                                    </td>
                                </tr>
                            </table>
                            <table>
                                <tr>
                                    <td width="250px">
                                    </td>
                                    <td valign="top">
                                        <telerik:RadButton ID="rbAliSave" runat="server" Text="Save" ValidationGroup="vgProviderAlias"
                                            OnClientClicked="rbAliSave_OnClientClicked" AutoPostBack="false" TabIndex="13">
                                        </telerik:RadButton>
                                        <telerik:RadButton ID="rbAliCancel" runat="server" Text="Cancel" OnClientClicked="rbAliCancel_OnClientClicked"
                                            AutoPostBack="false" TabIndex="14">
                                        </telerik:RadButton>
                                    </td>
                                </tr>
                            </table>
                        </td>
                    </tr>
                </table>
            </ContentTemplate>
        </telerik:RadWindow>
        <telerik:RadWindow ID="rwAltKeySave" runat="server" Modal="true" VisibleStatusbar="false"
            Title="Add Alt Key" Behaviors="Resize,move,close" Width="730px" OnClientShow="rwAltKeySave_OnClientShow"
            Height="175px" KeepInScreenBounds="true" OnClientClose="rwAltKeySave_OnClientClose">
            <ContentTemplate>
                <table id="tblAltKeySave" runat="server" width="100%" style="table-layout: fixed;">
                    <tr>
                        <td>
                            <table width="650px" style="table-layout: fixed;">
                                <tr>
                                    <td style="width: 60px" valign="top" nowrap="nowrap">
                                        <asp:Label ID="lblAltName" runat="server" Text="Alt Key"></asp:Label>
                                    </td>
                                    <td style="width: 290px" valign="top">
                                        <telerik:RadComboBox ID="rcbName" runat="server" TabIndex="301" EnableLoadOnDemand="true"
                                            ChangeTextOnKeyBoardNavigation="true" Height="200px" DataTextField="name" DataValueField="obj_cls_id"
                                            MarkFirstMatch="True" HighlightTemplatedItems="True" DropDownWidth="350px" Width="270px"
                                            EmptyMessage="Select" Filter="StartsWith" OnClientSelectedIndexChanged="rcbName_OnClientSelectedIndexChanged"
                                            OnClientKeyPressing="Provider_OnClientKeyPressing" OnClientItemsRequested="rcb_OnClientItemsRequested">
                                            <WebServiceSettings Path="Provider.aspx" Method="GetAltKeyName">
                                            </WebServiceSettings>
                                            <HeaderTemplate>
                                                <table>
                                                    <tr>
                                                        <td align="left" style="width: 150px;">
                                                            <asp:Label ID="lblAddTypCode" runat="server" Text="">
                                                            </asp:Label>
                                                        </td>
                                                    </tr>
                                                </table>
                                            </HeaderTemplate>
                                            <ClientItemTemplate>
                                                            <table >
                                                        <tr>
                                                            <td align="left" style="width: 150px;">
                                                               #= Text #
                                                            </td> 
                                                        </tr>
                                                    </table>
                                            </ClientItemTemplate>
                                        </telerik:RadComboBox>
                                        <asp:Label ID="lblEName" runat="server" SkinID="NoBold" Style="display: none;"></asp:Label>
                                        <asp:HiddenField ID="hfAltKeyValue" runat="server" />
                                        <asp:Label ID="lblrfvAltKeys" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvAltKeys" runat="server" Display="Dynamic" ControlToValidate="rcbName"
                                            ErrorMessage="Please select Alt Key" ForeColor="Red" ValidationGroup="vgAltKeys"></asp:RequiredFieldValidator>
                                    </td>
                                    <td style="width: 50px" valign="top" nowrap="nowrap">
                                        <asp:Label ID="lblValue" runat="server" Text="Value"></asp:Label>
                                    </td>
                                    <td style="width: 270px" valign="top">
                                        <telerik:RadComboBox ID="rcbValue" runat="server" EmptyMessage="Select" EnableLoadOnDemand="true"
                                            OnClientItemsRequested="rcb_OnClientItemsRequested" AutoPostBack="false" OnClientKeyPressing="Provider_OnClientKeyPressing"
                                            OnClientSelectedIndexChanged="rcbValue_OnClientSelectedIndexChanged" ChangeTextOnKeyBoardNavigation="true"
                                            Filter="StartsWith" TabIndex="302" DropDownWidth="250px" MarkFirstMatch="true"
                                            OnClientItemsRequesting="rcbValue_OnClientItemsRequesting" HighlightTemplatedItems="true"
                                            Width="250px">
                                            <WebServiceSettings Path="Provider.aspx" Method="BindAltKeysValue">
                                            </WebServiceSettings>
                                            <ClientItemTemplate>
                                                                 #= Text#
                                            </ClientItemTemplate>
                                        </telerik:RadComboBox>
                                        <asp:Label ID="lblEValue" runat="server" SkinID="NoBold" Style="display: none;"></asp:Label>
                                        <asp:HiddenField ID="hfObjValID" runat="server" />
                                        <asp:Label ID="lblrfvValue" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvAltValue" runat="server" ControlToValidate="rcbValue"
                                            ErrorMessage="Please select Value" ForeColor="Red" Display="Dynamic" ValidationGroup="vgAltKeys"></asp:RequiredFieldValidator>
                                    </td>
                                </tr>
                            </table>
                        </td>
                    </tr>
                    <tr>
                        <td>
                            <table width="650px" style="table-layout: fixed;">
                                <tr>
                                    <td style="width: 60px" valign="top">
                                        <asp:Label ID="lblNotes" runat="server" Text="Info"></asp:Label>
                                    </td>
                                    <td style="width: 290px" valign="top">
                                        <telerik:RadTextBox ID="rtbAltKeyNotes" Style="text-transform: uppercase" runat="server"
                                            TextMode="MultiLine" TabIndex="303" LabelWidth="64px" MaxLength="80" Resize="None"
                                            ClientEvents-OnKeyPress="RestrictEnterKey" Width="270px">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblrfvinfo" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvAltinfo" runat="server" Display="Dynamic" ControlToValidate="rtbAltKeyNotes"
                                            ErrorMessage="Please enter Info" ForeColor="Red" ValidationGroup="vgAltKeys"></asp:RequiredFieldValidator>
                                    </td>
                                    <td style="width: 50px" valign="top">
                                        <asp:Label ID="lblAltKeyEffDate" runat="server" Text="Eff Date"></asp:Label>
                                    </td>
                                    <td style="width: 110px" valign="top">
                                        <telerik:RadDatePicker ID="rdpAltKyEffDate" runat="server" MaxDate="01-01-3000" MinDate="01-01-1800"
                                            Culture="en-US" DbSelectedDate='<%# Bind("EFFECTIVE_DATE") %>' Width="100px">
                                            <DateInput ID="diAltKeyEffDate" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                                                TabIndex="304">
                                                <ClientEvents OnKeyPress="RestrictEnterKey" />
                                            </DateInput>
                                        </telerik:RadDatePicker>
                                        <asp:Label ID="lblAltKeyEffReq" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="EffDate" runat="server" ControlToValidate="rdpAltKyEffDate"
                                            ErrorMessage="Please enter Eff Date" ForeColor="Red" Display="Dynamic" ValidationGroup="vgAltKeys"></asp:RequiredFieldValidator>
                                    </td>
                                    <td style="width: 60px" valign="top" nowrap="nowrap">
                                        <asp:Label ID="lblAltKeyTermDate" runat="server" Text="Term Date"></asp:Label>
                                    </td>
                                    <td style="width: 110px" valign="top">
                                        <telerik:RadDatePicker ID="rdpAltKyTermDate" MaxDate="01-01-3000" MinDate="01-01-1800"
                                            runat="server" Culture="en-US" DbSelectedDate='<%# Bind("TERMINATION_DATE") %>'
                                            Width="100px">
                                            <DateInput ID="diAlKeyTermDate" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                                                TabIndex="305">
                                                <ClientEvents OnKeyPress="RestrictEnterKey" />
                                            </DateInput>
                                        </telerik:RadDatePicker>
                                    </td>
                                </tr>
                            </table>
                        </td>
                    </tr>
                    <tr>
                        <td>
                            <table style="table-layout: fixed;" align="center">
                                <tr align="center">
                                    <td align="center" valign="top">
                                        <telerik:RadButton ID="rbAltKeySave" runat="server" Text="Save" AutoPostBack="false"
                                            OnClientClicked="rbAltKeySave_OnClientClicked" TabIndex="306" ValidationGroup="vgAltKeys"
                                            Width="100px" CausesValidation="true">
                                        </telerik:RadButton>
                                        <telerik:RadButton ID="rbAltKeyCancel" runat="server" Text="Cancel" OnClientClicked="rbAltKeyCancel_OnClientClicked"
                                            AutoPostBack="false" Width="100px" TabIndex="307">
                                        </telerik:RadButton>
                                    </td>
                                </tr>
                            </table>
                        </td>
                    </tr>
                </table>
            </ContentTemplate>
        </telerik:RadWindow>
        <asp:HiddenField ID="hfSelectPtyID" runat="server" />
        <asp:HiddenField ID="hfAddID" runat="server" />
        <asp:HiddenField ID="hfCredentialID" runat="server" />
        <asp:HiddenField ID="hfConInfId" runat="server" />
        <asp:HiddenField ID="hfAlias" runat="server" />
        <asp:HiddenField ID="hfAffiliation" runat="server" />
        <asp:HiddenField ID="hfNetworks" runat="server" />
        <asp:HiddenField ID="hfclass" runat="server" />
        <asp:HiddenField ID="hfAltKeySelectID" runat="server" />
        <asp:HiddenField ID="hfExecuteCount" runat="server" />
        <asp:HiddenField ID="hfObjInsID" runat="server" />
        <asp:HiddenField ID="hfReqContext" runat="server" />
        <uc:ucClientAttachments ID="ucClientAttachments" runat="server" />
        <uc:ucClientNotes ID="ucClientNotes" runat="server" />
        <uc:ucJournal ID="ucJournal" runat="server" />
    </div>
    </form>
</body>
</html>
