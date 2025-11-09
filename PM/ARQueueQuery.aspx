<%@ Page Language="VB" AutoEventWireup="false" CodeFile="ARQueueQuery.aspx.vb" Inherits="PM_ARQueueQuery" %>

<%@ Register Src="~/Tools/ucClientAttachments.ascx" TagName="ucClientAttachments"
    TagPrefix="UC" %>
    <%@ Register Src="~/Tools/ucVWAttachments.ascx" TagName="ucVWAttachments" TagPrefix="UC" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
    <style>
        .tdPadding
        {
            padding-left: 0px !important;
        }
    </style>
</head>
<body>
    <form id="fmARQuery" runat="server">
    <telerik:RadAjaxLoadingPanel ID="ralpARQuery" runat="server">
    </telerik:RadAjaxLoadingPanel>
    <telerik:RadScriptManager ID="rsmARQuery" runat="server" EnablePageMethods="true">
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
        <telerik:RadAjaxManager ID="ramARQuery" runat="server" ClientEvents-OnRequestStart="OnRequestStart">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblARQuery">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblARQuery" LoadingPanelID="ralpARQuery" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbARQuery" runat="server">
            <script language="javascript" type="text/javascript">
                var alertFlag = "YES";
                function pageLoad(sender, args) {
                    $(document).ready(function () { $("input").attr("autocomplete", "off"); });
                }

                function rcbSearchStudents_OnClientItemsRequesting(sender, args) {
                    sender.trackChanges();
                    args.get_context()["matchStr"] = sender.get_text();
                    args.get_context()["ShowAll"] = false
                    args.get_context()["GrpID"] = document.getElementById("<%= hfSelGroupId.ClientID %>").value;
                }


                function OnRequestStart(sender, args) {
                    if ((args.get_eventTarget().indexOf("imgBtnAttach") >= 0))
                        args.set_enableAjax(false);
                    isAjax = true;
                    if ((args.get_eventTarget().indexOf("btnHcfaButton") >= 0))
                        args.set_enableAjax(false);
                    isAjax = true;
                }

                function rcbSearchStudents_OnClientItemsRequested(sender, args) {
                    if (sender.get_items().get_count() != 0) {
                        if (sender.get_items().getItem(0).get_text() != "Error" && sender.get_items().getItem(0).get_text() != "Session Expired") {
                            var item = sender.get_items().getItem(0);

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
                                sender.get_items().clear();
                                sender.hideDropDown();
                                if (alertFlag == "YES") {
                                    alertFlag = "NO";
                                    alert("Problem in getting students. Please contact administrator");
                                    return false;
                                }
                            }
                        }
                    }

                }



                function rcbSDesc_OnClientKeyPressing(sender, args) {

                    if (sender.get_highlightedItem() != null) {
                        if (args.get_domEvent().keyCode == "9") {
                            sender.set_text(sender.get_highlightedItem().get_text());
                        }
                    }
                }

                function rcbSearchStudents_OnClientSelectedIndexChanged(sender, args) {
                    document.getElementById("<%= hfSelStuID.ClientID %>").value = sender.get_value();

                }

                function rcbCategory_OnClientKeyPressing(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        if (args.get_domEvent().keyCode == "9") {
                            sender.set_text(sender.get_highlightedItem().get_text());
                        }
                    }
                }

                function SelectedIndexChange(sender, args) {

                    var GrpName = sender.get_selectedItem().get_attributes().getAttribute("name");

                }


                function rcbSearchStudents_OnClientDropDownClosed(sender, args) {
                    if (sender.get_value() == "") {
                        document.getElementById("<%= hfSelStuID.ClientID %>").value = ""
                    }
                }



                function rcbSearchStudents_OnClientDropDownOpening(sender, args) {
                    if (document.getElementById("<%= hfSelGroupId.ClientID %>").value == "") {
                        alert("Please Select School before Selecting Student")
                        args.set_cancel(true);
                    }
                }
                function rcbSearchStudents_OnClientKeyPressing(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        if (args.get_domEvent().keyCode == "9") {
                            sender.set_text(sender.get_highlightedItem().get_text());
                        }
                    }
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



                window.onresize = function () {
                    rgARQueue_OnGridCreated($find("<%= rgARQueue.ClientID %>"), '');
                }

                function rgARQueue_OnGridCreated(sender, args) {

                    var browserWinHeight;
                    if (typeof (window.innerWidth) == 'number') {
                        //Non-IE                  
                        browserWinHeight = window.innerHeight;
                        BrowserWidth = document.body.clientWidth;
                    } else if (document.documentElement && (document.documentElement.clientWidth || document.documentElement.clientHeight)) {
                        //IE 6+ in 'standards compliant mode'                   
                        browserWinHeight = document.documentElement.clientHeight;
                        BrowserWidth = document.body.clientWidth;
                    } else if (document.body && (document.body.clientWidth || document.body.clientHeight)) {
                        //IE 4 compatible                  
                        browserWinHeight = document.body.clientHeight;
                        BrowserWidth = document.body.clientWidth;
                    }
                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                    var decideHt = browserWinHeight - 270;

                    if (dataHeight < decideHt) {
                        scrollArea.style.height = dataHeight + 20 + "px";
                        $find(sender.get_id()).GridHeaderDiv.style.marginRight = "0px";
                        $find(sender.get_id()).GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                    }
                    else {
                        scrollArea.style.height = decideHt + "px";
                        $find(sender.get_id()).GridHeaderDiv.style.marginRight = "20px";
                        $find(sender.get_id()).GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                    }

                    if (sender.get_masterTableView().get_selectedItems().length > 0) {
                        scrollArea.scrollTop = sender.get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                    }
                }
                function rgClaimDetails_OnGridCreated(sender, args) {
                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                    var compareHt = window.innerHeight;

                    if (150 > dataHeight) {
                        scrollArea.style.height = dataHeight + 20 + "px";

                    }
                    else {
                        scrollArea.style.height = (230 * 0.67) + "px";

                    }


                }
                function rcbCategory_OnClientSelectedIndexChanged(sender, args) {
                    document.getElementById("<%= hfPmARCAT.ClientID%>").value = sender.get_value();
                }

                function rbGetARRecord_OnClientClicking(sender, args) {
                    var Grpid = document.getElementById("<%= hfSelGroupId.ClientID %>").value;
                    var Stuid = document.getElementById("<%= hfSelGroupId.ClientID %>").value;
                    var ClaimNum = $find("<%= rtbClaimNum.ClientID %>").get_value();
                    var Category = $find("<%= rcbCategory.ClientID %>").get_value();
                    var Owner = $find("<%= rcbUsers.ClientID %>").get_value();
                    var ResolveFrom = $find("<%= rdpReslovedFrom.ClientID %>").get_selectedDate();
                    var ResolveTo = $find("<%= rdpResolveTO.ClientID %>").get_selectedDate();
                    var ARRefno = $find("<%= rtbARRefNo.ClientID %>").get_value();

                    if ((Grpid == "") && (Stuid == "") && (ClaimNum == "") && (Category == "") && (Owner == "") && (ResolveFrom == null) && (ResolveTo == null) && (ARRefno == "")) {
                        alert("Please enter some Criteria")
                        args.set_cancel(true);
                    }
                    else if ((ResolveFrom == null) && (ResolveTo != null)) {
                        alert("Please enter Resolved From and Resolved To")
                        args.set_cancel(true);
                    }
                    else if ((ResolveFrom != null) && (ResolveTo == null)) {
                        alert("Please enter Resolved From and Resolved To")
                        args.set_cancel(true);
                    }
                    else if (($find("rdpResolveTO").get_selectedDate()) < ($find("rdpReslovedFrom").get_selectedDate())) {
                        alert("Resolved To Date should be greater than the Resolved From")
                        args.set_cancel(true);
                    }


                }

                function rgARQueue_OnCommand(sender, args) {
                    if (args.get_commandName() == "Sort") {
                        var Grpid = document.getElementById("<%= hfSelGroupId.ClientID %>").value;
                        var Stuid = document.getElementById("<%= hfSelGroupId.ClientID %>").value;
                        var ClaimNum = $find("<%= rtbClaimNum.ClientID %>").get_value();
                        var Category = $find("<%= rcbCategory.ClientID %>").get_value();
                        var Owner = $find("<%= rcbUsers.ClientID %>").get_value();
                        var ResolveFrom = $find("<%= rdpReslovedFrom.ClientID %>").get_selectedDate();
                        var ResolveTo = $find("<%= rdpResolveTO.ClientID %>").get_selectedDate();
                        var ARRefno = $find("<%= rtbARRefNo.ClientID %>").get_value();

                        if ((Grpid == "") && (Stuid == "") && (ClaimNum == "") && (Category == "") && (Owner == "") && (ResolveFrom == null) && (ResolveTo == null) && (ARRefno == "")) {
                            args.set_cancel(true);
                        }
                    }
                    if (args.get_commandName() == "ExpandCollapse") {
                        sender.get_masterTableView().clearSelectedItems();
                        sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].set_selected(true);
                    }
                }
                function rcbPMGroup_OnClientItemsRequesting(sender, args) {
                    sender.trackChanges();
                    args.get_context()["matchStr"] = sender.get_text();
                }

                function rcbPMGroup_SelectedIndexChanged(sender, args) {
                    document.getElementById("<%= hfSelGroupId.ClientID %>").value = sender.get_value();
                }

                function rcbPMGroup_OnClientItemsRequested(sender, args) {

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
                                sender.get_items().clear();
                                sender.hideDropDown();
                                if (alertFlag == "YES") {
                                    alertFlag = "NO";
                                    alert("Problem in getting Groups. Please contact administrator");
                                    return false;
                                }
                            }
                        }
                    }
                }

                function rcbPMGroup_OnClientKeyPressing(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        if (args.get_domEvent().keyCode == "9") {
                            sender.set_text(sender.get_highlightedItem().get_text());
                            sender.commitChanges();
                        }
                    }

                }

                function rcbPMGroup_OnClientTextChange(sender, args) {
                    if (sender.get_value() == "") {
                        document.getElementById("<%= hfSelGroupId.ClientID %>").value = ""
                    }
                }
                function rcbUsers_OnClientKeyPressing(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        if (args.get_domEvent().keyCode == "9") {
                            sender.set_text(sender.get_highlightedItem().get_text());
                        }
                    }
                }
                function rcbUsers_OnClientDropDownClosed(sender, args) {
                    if (sender.get_value() == "") {

                    }
                }
                function rcbUsers_OnTextChanged(sender, args) {
                    if (sender.get_value() == "") {
                        sender.set_text("");
                    }
                }

                function imgbtnAttach_OnClientClick(sender, selectIndex, claimDetail) {
                    var ClaimDetGrid = $find(sender.id.split("rgClaimDetails")[0] + "rgClaimDetails")
                    ClaimDetGrid.get_masterTableView().get_dataItems()[selectIndex].set_selected(true);
                    document.getElementById("<%= hfClmHdrId.ClientID %>").value = ClaimDetGrid.get_masterTableView().get_selectedItems()[0].getDataKeyValue("amd_clm_hdr_id");
                    if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                        var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                        var i;
                        for (i = 0; i < radioLength; i++) {
                            if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                    document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value = "Y";
                                    break;
                                }
                                else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                    document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value = "N";
                                    break;
                                }
                            }
                        }
                    }
                    if (ClaimDetGrid.get_masterTableView().get_selectedItems()[0].getDataKeyValue("EdiClmCnt") == "1") {
                        document.getElementById("<%= btnHcfaButton.ClientID %>").click();
                    }
                    else {
                        PageMethods.getEdiClam(ClaimDetGrid.get_masterTableView().get_selectedItems()[0].getDataKeyValue("amd_clm_hdr_id"), getEdiClamSuccess, getEdiClamFailure);
                        return false;
                    }
                        return false;
                }
                function getEdiClamSuccess(claimNo) {
                    var rgEdiClm = $find("<%= rgEdiClm.ClientID %>").get_masterTableView();
                    if (claimNo.length > 0) {
                        if (claimNo[0].ErrMsg == "SUCCESS") {
                            rgEdiClm.set_virtualItemCount(claimNo[0].RowCount);
                            rgEdiClm.set_dataSource(claimNo);
                            rgEdiClm.dataBind();
                            $find("<%= rwHcfa.ClientID %>").show();

                        }
                        else {
                            alert(claimNo[0].ErrMsg);
                        }
                    }
                    else {
                        EmptyGridClmDetails();
                    }
                    rgEdiClm_GridCreated($find("<%=rgEdiClm.ClientID %>"), "");
                }

                function getEdiClamFailure() {
                    alert("Problem in getting Edi Claim details. Please contact Administrator.");
                    return false;
                }

                function rwHcfa_OnClientShow(sender, args) {
                    rgEdiClm_GridCreated($find("<%= rgEdiClm.ClientID %>"), '')
                }

                function rgEdiClm_GridCreated(sender, args) {
                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;

                    if (scrollArea != null) {
                        if (100 > dataHeight) {
                            scrollArea.style.height = dataHeight + 17 + "px";
                        }
                        else {
                            scrollArea.style.height = dataHeight + "px";
                        }
                    }
                }

                function rgEdiClm_OnRowDataBound(sender, args) {
                    $telerik.findElement(args.get_item().get_element(), "hfEdiClmBatHdrID").value = args.get_item().getDataKeyValue("edi_clm_hdr_id") + "|" + args.get_item().getDataKeyValue("edi_clm_bat_id");
                }

                function imgAttment_OnClientClick(item_index) {
                    var rgARQueue = $find("<%= rgARQueue.ClientID %>").get_masterTableView();
                    rgARQueue.clearSelectedItems();
                    rgARQueue.get_dataItems()[item_index].set_selected(true);
                    document.getElementById("<%= ucClientAttachments.ClientID %>" + "_hfCurrentContextAttchmtId").value = "PM_AR_QUEUE_TXN_ID";
                    document.getElementById("<%= ucClientAttachments.ClientID %>" + "_hfPmARQueueTxnId").value = rgARQueue.get_selectedItems()[0].getDataKeyValue("pm_ar_queue_txn_id");
                    document.getElementById("<%= ucClientAttachments.ClientID %>" + "_hfShowHierarchy").value = "N";
                    document.getElementById("<%= ucClientAttachments.ClientID %>" + "_rwAttachment_C_hfShowAccumulator").value = "SHOW_ACCUM";
                    document.getElementById("<%= ucClientAttachments.ClientID %>" + "_rwAttachment_C_hfAttWndTitle").value = "Attachments for Student: " + $find("<%= rgARQueue.ClientID %>").get_masterTableView().get_dataItems()[item_index].getDataKeyValue("studentname") + " / School: " + $find("<%= rgARQueue.ClientID %>").get_masterTableView().get_dataItems()[item_index].getDataKeyValue("schoolname") + " / Category: " + $find("<%= rgARQueue.ClientID %>").get_masterTableView().get_dataItems()[item_index].getDataKeyValue("Category") + " / AR Ref# " + $find("<%= rgARQueue.ClientID %>").get_masterTableView().get_dataItems()[item_index].getDataKeyValue("pm_ar_queue_txn_id");
                    $find("<%= ucClientAttachments.ClientID %>_rwAttachment").show();
                    GetBindAttachments();

                    return false;
                }



                function lnkAllocation_OnClientClick(rgClaimLines, ItemIndex, ClmDetID, ProcCode, AMDclmHdrID) {

                    var rgPostedClaimDetails = $find("<%= rgPostedClaimDetails.ClientID %>");

                    $find(rgClaimLines).clearSelectedItems();
                    $find(rgClaimLines).get_masterTableView().get_dataItems()[ItemIndex].set_selected(true);
                    PageMethods.getPostedClmDetails(ClmDetID, getClmPostedSuccess, getClmPostedFailure);
                    function getClmPostedSuccess(PostedClaimList) {
                        if (PostedClaimList.length > 0) {
                            if (PostedClaimList[0].ErrMsg == "SUCCESS") {
                                rgPostedClaimDetails.get_masterTableView().set_virtualItemCount(PostedClaimList[0].RowCount);
                                rgPostedClaimDetails.get_masterTableView().set_dataSource(PostedClaimList);
                                rgPostedClaimDetails.get_masterTableView().dataBind();

                            }
                            else {
                                alert(PostedClaimList[0].ErrMsg);
                            }
                        }
                        else {
                            rgPostedClaimDetails.get_masterTableView().set_dataSource(new Array());
                            rgPostedClaimDetails.get_masterTableView().dataBind();
                        }
                        $find("<%= rwPostedClaimDetails.ClientID %>").show();
                        $find("<%= rwPostedClaimDetails.ClientID %>").set_title("Allocation Detail for Claim # " + AMDclmHdrID + "/ CPT: " + ProcCode);
                        rgPostedClaimDetails_GridCreated(rgPostedClaimDetails, "");
                        return false;
                    }
                    return false;
                }

                function getClmPostedFailure() {
                    alert("Problem in getting Allocation Details. Please contact administrator.")
                }


                function rgPostedClaimDetails_GridCreated(sender, args) {
                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;

                    if (scrollArea != null) {
                        if (100 > dataHeight) {
                            scrollArea.style.height = dataHeight + 17 + "px";
                            $find("<%= rgPostedClaimDetails.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                            $find("<%= rgPostedClaimDetails.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                            $find("<%= rwPostedClaimDetails.ClientID%>").set_height(dataHeight + 120);
                        }
                        else {
                            scrollArea.style.height = "100px";
                            $find("<%= rgPostedClaimDetails.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                            $find("<%= rwPostedClaimDetails.ClientID%>").set_height(230);
                        }
                    }

                }
                function rwPostedClaimDetails_OnClientBeforeShow(sender, args) {
                    rgPostedClaimDetails_GridCreated($find("<%= rgPostedClaimDetails.ClientID %>"), "");
                }

                function imgARHistory_OnClientClick(sender, selectIndex) {
                    var ClaimDetGrid = $find(sender.id.split("rgClaimDetails")[0] + "rgClaimDetails")
                    var rgARQueue = $find("<%= rgARQueue.ClientID%>").get_masterTableView();
                    ClaimDetGrid.get_masterTableView().selectItem(selectIndex);
                    var rgClaimDetails = ClaimDetGrid.get_masterTableView();
                    document.getElementById("<%= hfClmHdrId.ClientID %>").value = rgClaimDetails.get_selectedItems()[0].getDataKeyValue("amd_clm_hdr_id");
                    var pm_ar_q_txn_id = rgARQueue.get_selectedItems()[0].getDataKeyValue("pm_ar_queue_txn_id");
                    var Dos = rgClaimDetails.get_selectedItems()[0].getDataKeyValue("DateOfService");
                    BindClaimHistory(pm_ar_q_txn_id, document.getElementById("<%= hfClmHdrId.ClientID %>").value, Dos);
                    return false;
                }

                function BindClaimHistory(pm_ar_q_txn_id, clm_hdr_id, DOS) {

                    if (clm_hdr_id != "") {

                        PageMethods.getClmDetailsHistory(pm_ar_q_txn_id, clm_hdr_id, getClmDetailsHistorySuccess, getClmDetailsHistoryFailure);
                    }

                    function getClmDetailsHistorySuccess(HistoryList) {

                        var rgClmDetailHist = $find("<%= rgClmDetailHist.ClientID %>").get_masterTableView();
                        rgClmDetailHist.clearSelectedItems();
                        if (HistoryList.length > 0) {
                            if (HistoryList[0].ErrMsg == "SUCCESS") {
                                rgClmDetailHist.set_virtualItemCount(HistoryList[0].RowCount);
                                rgClmDetailHist.set_dataSource(HistoryList);
                                rgClmDetailHist.dataBind();
                            }
                            else {
                                alert(HistoryList[0].ErrMsg);
                                return false;
                            }
                        }
                        else {
                            rgClmDetailHist.set_dataSource(new Array());
                            rgClmDetailHist.dataBind();
                        }
                        $find("<%= rwARHistory.ClientID %>").set_title("AR History - Claim# " + clm_hdr_id + " / DOS: " + DOS);
                        $find("<%= rwARHistory.ClientID %>").show();
                        rgClmDetailHist_OnGridCreated($find("<%=rgClmDetailHist.ClientID %>"), "");
                    }

                    function getClmDetailsHistoryFailure() {
                        alert("Problem in getting claim details history. Please contact Administrator.");
                        return false;
                    }
                }

                function rgClmDetailHist_OnGridCreated(sender, args) {

                    var browserWinHeight, browserWinWidth;
                    var decidedHt = browserWinHeight - 200;

                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;

                    if (decidedHt > dataHeight) {
                        scrollArea.style.height = dataHeight + 17 + "px";
                        $find("<%= rgClmDetailHist.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                        $find("<%= rgClmDetailHist.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                    }
                    else {
                        scrollArea.style.height = decidedHt + "px";
                        $find("<%= rgClmDetailHist.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                        if ((navigator.appName.indexOf("Internet Explorer") != -1) && (navigator.userAgent.indexOf("MSIE 9") != -1)) {
                            $find("<%= rgClmDetailHist.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "98.5%";
                        }
                        else {
                            scrollArea.style.height = dataHeight + "px";
                            $find("<%= rgClmDetailHist.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                            $find("<%= rgClmDetailHist.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }
                    }

                    $find("<%= rwARHistory.ClientID %>").set_height(document.getElementById("<%= tblARHistory.ClientID %>").clientHeight + 50);
                    sender.MasterTableView.get_element().style.fontSize = "8pt";
                }

                function rwARHistory_OnClientShow(sender, args) {
                    rgClmDetailHist_OnGridCreated($find("<%=rgClmDetailHist.ClientID %>"), "");
                }

                function rgClmDetailHist_OnRowDataBound(sender, args) {

                    var Row;
                    var AttaColumnCell;
                    Row = sender.get_masterTableView().get_dataItems()[args.get_item().get_itemIndexHierarchical()]
                    AttaColumnCell = sender.get_masterTableView().getCellByColumnUniqueName(Row, "AttaColumn");

                    if (args.get_dataItem().att_count != 0) {
                        AttaColumnCell.style.backgroundColor = "#FFB6C1";
                    }
                    else {
                        AttaColumnCell.style.backgroundColor = "none";
                    }

                    args.get_item().get_element().getElementsByTagName("span")[0].parentElement.style.textAlign = "center";
                    sender.get_masterTableView().getCellByColumnUniqueName(Row, "AttaColumn").style.verticalAlign = "top";
                    sender.get_masterTableView().getCellByColumnUniqueName(Row, "last_updated_date").style.verticalAlign = "top";
                    sender.get_masterTableView().getCellByColumnUniqueName(Row, "resolver").style.verticalAlign = "top";
                    sender.get_masterTableView().getCellByColumnUniqueName(Row, "PortalUser").style.verticalAlign = "top";
                    sender.get_masterTableView().getCellByColumnUniqueName(Row, "response").style.verticalAlign = "top";
                    sender.get_masterTableView().getCellByColumnUniqueName(Row, "ThisClaimNotes").style.verticalAlign = "top";
                    sender.get_masterTableView().getCellByColumnUniqueName(Row, "notes").style.verticalAlign = "top";
                    sender.get_masterTableView().getCellByColumnUniqueName(Row, "category").style.verticalAlign = "top";
                    sender.get_masterTableView().getCellByColumnUniqueName(Row, "user_name").style.verticalAlign = "top";
                    sender.get_masterTableView().getCellByColumnUniqueName(Row, "sys_closed").style.verticalAlign = "top";
                    sender.get_masterTableView().getCellByColumnUniqueName(Row, "AttaColumn").onclick = function () { AttacColumn_onclick(args.get_dataItem()['pm_ar_queue_txn_id'], args.get_item().get_itemIndexHierarchical()) };
                }

                function AttacColumn_onclick(pm_ar_queue_txn_id, item_index) {
                    var rgClmDetailHist = $find("<%= rgClmDetailHist.ClientID %>").get_masterTableView();
                    rgClmDetailHist.clearSelectedItems();                  
                    rgClmDetailHist.get_dataItems()[item_index].set_selected(true);
                    document.getElementById("<%= ucVWAttachments.ClientID %>" + "_hfCurrentContextAttchmtId").value = "pm_ar_queue_txn_id";
                    document.getElementById("<%= ucVWAttachments.ClientID %>" + "_hfPmARQueueTxnId").value = rgClmDetailHist.get_selectedItems()[0].getDataKeyValue("pm_ar_queue_txn_id");
                    document.getElementById("<%= ucVWAttachments.ClientID %>_hfShowHierarchy").value = "N";                    
                    document.getElementById("<%= ucVWAttachments.ClientID %>_hfWindowTitle").value = "Claim# " + document.getElementById("<%= hfClmHdrId.ClientID %>").value + " / Date: " + rgClmDetailHist.get_selectedItems()[0].getDataKeyValue("last_updated_date") + " / User: " + rgClmDetailHist.get_selectedItems()[0].getDataKeyValue("user_name") + " / AR Ref# " + rgClmDetailHist.get_selectedItems()[0].getDataKeyValue("pm_ar_queue_txn_id");
                    ucVWAttachments();
                    return false;
                }

                function imgEdiClm_OnClientClick() {
                    if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                        var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                        var i;
                        for (i = 0; i < radioLength; i++) {
                            if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                    document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value = "Y";
                                    break;
                                }
                                else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                    document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value = "N";
                                    break;
                                }
                            }
                        }
                    }
                }

                function getRadWindow() {
                    var oWindow = null;
                    if (window.radWindow)
                        oWindow = window.radWindow;
                    else if (window.frameElement.radWindow)
                        oWindow = window.frameElement.radWindow;
                    return oWindow;
                }

            </script>
        </telerik:RadScriptBlock>
        <table id="tblARQuery" runat="server" width="100%" style="table-layout: fixed;">
            <tr>
                <td>
                    <table id="tblFilter" runat="server" style="table-layout: fixed" width="100%">
                        <tr>
                            <td align="left" style="width: 5%">
                                <asp:Label ID="lblgrpName" runat="server" Text="School: ">
                                </asp:Label>
                            </td>
                            <td align="left" style="width: 17%">
                                <telerik:RadComboBox ID="rcbPMGroup" runat="server" AppendDataBoundItems="true" EmptyMessage=" "
                                    Width="87%" DropDownWidth="350px" EnableLoadOnDemand="true" TabIndex="1" MarkFirstMatch="true"
                                    OnClientItemsRequesting="rcbPMGroup_OnClientItemsRequesting" Filter="StartsWith"
                                    OnClientSelectedIndexChanged="rcbPMGroup_SelectedIndexChanged" OnClientItemsRequested="rcbPMGroup_OnClientItemsRequested"
                                    ChangeTextOnKeyBoardNavigation="true" OnClientTextChange="rcbPMGroup_OnClientTextChange"
                                    OnClientKeyPressing="rcbPMGroup_OnClientKeyPressing" AutoPostBack="false" HighlightTemplatedItems="true">
                                    <HeaderTemplate>
                                        <table>
                                            <tr>
                                                <td align="left" style="width: 100px;">
                                                    <asp:Label ID="lblGroupNum" runat="server" Text="Group Num"></asp:Label>
                                                </td>
                                                <td align="left" style="width: 270px;">
                                                    <asp:Label ID="lblGroupName" runat="server" Text="Name"></asp:Label>
                                                </td>
                                            </tr>
                                        </table>
                                    </HeaderTemplate>
                                    <ClientItemTemplate> 
                                                                                        <table>
                                                                                           <tr>
                                                                                             <td align="left" style="width: 80px;">
                                                                                                  #= Attributes.grpnum #  
                                                                                               </td>
                                                                                             <td align="left" >
                                                                                              #= Text #   
                                                                                             </td>
                                                                                            </tr>
                                                                                        </table>
                                    </ClientItemTemplate>
                                    <WebServiceSettings Path="../wsPMSystem.asmx" Method="GetGroups">
                                    </WebServiceSettings>
                                </telerik:RadComboBox>
                            </td>
                            <td align="center" style="width: 6%">
                                <asp:Label ID="lblStudentID" runat="server" Width="40px" Text="Student: ">
                                </asp:Label>
                            </td>
                            <td align="left" style="width: 19%">
                                <telerik:RadComboBox ID="rcbSearchStud" runat="server" AppendDataBoundItems="true"
                                    Width="85%" TabIndex="2" EmptyMessage=" " DataTextField="name" DataValueField="ptyStuID"
                                    Filter="StartsWith" MarkFirstMatch="true" HighlightTemplatedItems="true" AutoPostBack="false"
                                    DropDownWidth="270px" EnableLoadOnDemand="true" OnClientItemsRequesting="rcbSearchStudents_OnClientItemsRequesting"
                                    OnClientKeyPressing="rcbSearchStudents_OnClientKeyPressing" OnClientDropDownOpening="rcbSearchStudents_OnClientDropDownOpening"
                                    OnClientDropDownClosed="rcbSearchStudents_OnClientDropDownClosed" OnClientItemsRequested="rcbSearchStudents_OnClientItemsRequested"
                                    OnClientSelectedIndexChanged="rcbSearchStudents_OnClientSelectedIndexChanged">
                                    <WebServiceSettings Path="../wsBackStage.asmx" Method="GetStudents">
                                    </WebServiceSettings>
                                </telerik:RadComboBox>
                            </td>
                            <td align="left" style="width: 6%">
                                <asp:Label ID="lblCatgory" runat="server" Text="Category: ">
                                </asp:Label>
                            </td>
                            <td align="left" style="width: 14%">
                                <telerik:RadComboBox ID="rcbCategory" runat="server" MarkFirstMatch="true" DataSourceID="sdsARCategoery"
                                    Width="75%" EmptyMessage=" " TabIndex="3" DataTextField="Description" DataValueField="pm_ar_cat_id"
                                    OnClientKeyPressing="rcbCategory_OnClientKeyPressing" Filter="StartsWith" AllowCustomText="true"
                                    DropDownWidth="150px" OnClientSelectedIndexChanged="rcbCategory_OnClientSelectedIndexChanged">
                                </telerik:RadComboBox>
                            </td>
                            <td align="left" style="width: 6%">
                                <asp:Label ID="lblClaim" runat="server" Text="Claim #: ">
                                </asp:Label>
                            </td>
                            <td align="left" style="width: 10%">
                                <telerik:RadTextBox ID="rtbClaimNum" runat="server" Width="90px" TabIndex="4">
                                </telerik:RadTextBox>
                            </td>
                            <td align="left" style="width: 6%">
                                <asp:Label ID="lblRefNo" runat="server" Text="AR Ref #: ">
                                </asp:Label>
                            </td>
                            <td align="left" style="width: 10%">
                                <telerik:RadTextBox ID="rtbARRefNo" runat="server" Width="90px" TabIndex="5">
                                </telerik:RadTextBox>
                            </td>
                        </tr>
                        <tr>
                            <td colspan="9">
                                <table width="100%">
                                    <tr>
                                        <td align="left" style="width: 5%">
                                            <asp:Label ID="lblOwner" runat="server" Text="Owner: ">
                                            </asp:Label>
                                        </td>
                                        <td align="left" style="width: 18%">
                                            <telerik:RadComboBox ID="rcbUsers" runat="server" DataSourceID="sdsUserFilter" DataValueField="org_usr_id"
                                                DataTextField="username" Width="86%" AutoPostBack="false" AppendDataBoundItems="true"
                                                TabIndex="6" AllowCustomText="true" OnClientKeyPressing="rcbUsers_OnClientKeyPressing"
                                                Height="300px" OnClientTextChange="rcbUsers_OnTextChanged" OnClientDropDownClosed="rcbUsers_OnClientDropDownClosed"
                                                EmptyMessage=" " MarkFirstMatch="true" Filter="StartsWith">
                                            </telerik:RadComboBox>
                                        </td>
                                        <td align="left" style="width: 8%;">
                                            <asp:Label ID="lblResloved" runat="server" Text="Resolved From: ">
                                            </asp:Label>
                                        </td>
                                        <td align="left" style="width: 20%">
                                            <telerik:RadDateTimePicker ID="rdpReslovedFrom" runat="server" Width="180px">
                                                <DateInput ID="diResloved" runat="server" DateFormat="MM-dd-yyyy hh:mm tt" TabIndex="7"
                                                    ValidationGroup="vgPlanParticipants">
                                                </DateInput>
                                            </telerik:RadDateTimePicker>
                                        </td>
                                        <td align="center" style="width: 8%">
                                            <asp:Label ID="lblResTo" runat="server" Text="Resolved To: ">
                                            </asp:Label>
                                        </td>
                                        <td align="left" style="width: 20%">
                                            <telerik:RadDateTimePicker ID="rdpResolveTO" runat="server" Width="180px">
                                                <DateInput ID="diResTo" runat="server" DateFormat="MM-dd-yyyy hh:mm tt" TabIndex="8">
                                                </DateInput>
                                            </telerik:RadDateTimePicker>
                                        </td>
                                        <td align="left" style="width: 21%">
                                            <telerik:RadButton ID="rbGetARRecord" runat="server" Text="Get AR Records" TabIndex="9"
                                                ValidationGroup="vgPlanParticipants" OnClientClicking="rbGetARRecord_OnClientClicking">
                                            </telerik:RadButton>
                                        </td>
                                    </tr>
                                </table>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
            <tr>
                <td>
                    <asp:SqlDataSource ID="sdsARCategoery" runat="server" ProviderName="System.Data.OracleClient"
                        SelectCommand="SELECT
                                      pm_ar_cat_id
                                      ,category_code
                                      ,Description
                               FROM
                                    pm_ar_categories
                               ORDER BY  category_code"></asp:SqlDataSource>
                    <asp:HiddenField ID="hfSelGroupId" runat="server" />
                    <asp:HiddenField ID="hfSelStuID" runat="server" />
                    <asp:HiddenField ID="hfPmARCAT" runat="server" />
                    <asp:HiddenField ID="hfClmHdrId" runat="server" />
                    <asp:HiddenField ID="hfSysFlag" runat="server" />
                    <asp:HiddenField ID="hfDefaultToTrdx" runat="server" />
                    <asp:Button ID="btnHcfaButton" runat="server" Style="display: none" />
                </td>
            </tr>
            <tr>
                <td>
                    <telerik:RadGrid ID="rgARQueue" runat="server" AllowFilteringByColumn="True" AllowSorting="True"
                        AllowPaging="true" Width="100%" EnableLinqExpressions="false">
                        <ClientSettings>
                            <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                            <ClientEvents OnGridCreated="rgARQueue_OnGridCreated" OnCommand="rgARQueue_OnCommand" />
                            <Selecting AllowRowSelect="true" />
                        </ClientSettings>
                        <GroupingSettings CaseSensitive="false" />
                        <MasterTableView AutoGenerateColumns="false" CommandItemDisplay="none" CommandItemSettings-AddNewRecordText=""
                            HierarchyLoadMode="ServerBind" AllowMultiColumnSorting="true" EditMode="InPlace"
                            TableLayout="Fixed" PageSize="100" AllowPaging="true" PagerStyle-AlwaysVisible="true"
                            Width="100%" DataKeyNames="pm_ar_queue_txn_id,studentname,application_name,Category,schoolname,att_count,ClaimCount"
                            AllowFilteringByColumn="true" ClientDataKeyNames="pm_ar_queue_txn_id, studentname, Category, schoolname,ClaimCount">
                            <NoRecordsTemplate>
                                <left>
                                    No records to display.</left>
                            </NoRecordsTemplate>
                            <Columns>
                                <telerik:GridTemplateColumn HeaderText="" AllowFiltering="false" UniqueName="imgAttmentColumn">
                                    <ItemTemplate>
                                        <asp:ImageButton ID="imgAttment" runat="server" ImageUrl="~/Picture/paper_clip.png"
                                            ToolTip="Attachments" Width="18px" Height="18px" />
                                    </ItemTemplate>
                                    <HeaderStyle VerticalAlign="Top" HorizontalAlign="Center" Font-Bold="true" Width="40px"
                                        Wrap="true" />
                                    <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridBoundColumn DataField="pm_ar_queue_txn_id" FilterControlAltText="Filter pm_ar_queue_txn_id column"
                                    HeaderText="AR Ref #" AutoPostBackOnFilter="true" FilterControlWidth="70%" DataType="System.String"
                                    SortExpression="pm_ar_queue_txn_id" UniqueName="pm_ar_queue_txn_id" AllowFiltering="true"
                                    CurrentFilterFunction="EqualTo">
                                    <ItemStyle Font-Bold="false" VerticalAlign="Top" HorizontalAlign="Right" Wrap="false" />
                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" VerticalAlign="Top" Width="90px"
                                        Wrap="true" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="Category" FilterControlAltText="Filter Category column"
                                    HeaderText="Category" SortExpression="Category" AutoPostBackOnFilter="true" FilterControlWidth="70%"
                                    UniqueName="Category" AllowFiltering="true" CurrentFilterFunction="StartsWith">
                                    <ItemStyle Font-Bold="false" VerticalAlign="Top" HorizontalAlign="Left" Wrap="true" />
                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="150px" VerticalAlign="Top"
                                        Wrap="true" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn HeaderText="Claim Count" DataField="ClaimCount" AutoPostBackOnFilter="true"
                                    SortExpression="ClaimCount" FilterControlAltText="Filter ClaimCount column" CurrentFilterFunction="EqualTo"
                                    FilterControlWidth="40%" UniqueName="ClaimCount" AllowFiltering="true">
                                    <ItemStyle Font-Bold="false" VerticalAlign="Top" HorizontalAlign="Right" Wrap="true" />
                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="80px" VerticalAlign="Top"
                                        Wrap="true" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="action_desc" FilterControlAltText="Filter action_desc column"
                                    HeaderText="Action" AutoPostBackOnFilter="true" FilterControlWidth="70%" SortExpression="action_desc"
                                    UniqueName="action_desc" AllowFiltering="true" CurrentFilterFunction="StartsWith">
                                    <ItemStyle Font-Bold="false" VerticalAlign="Top" HorizontalAlign="left" Wrap="true" />
                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="170px" VerticalAlign="Top"
                                        Wrap="true" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="resp_desc" FilterControlAltText="Filter resp_desc column"
                                    HeaderText="Response" AutoPostBackOnFilter="true" FilterControlWidth="70%" SortExpression="ar_resp_code"
                                    UniqueName="resp_desc" AllowFiltering="true" CurrentFilterFunction="StartsWith">
                                    <ItemStyle Font-Bold="false" VerticalAlign="Top" HorizontalAlign="left" Wrap="true" />
                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="195px" VerticalAlign="Top"
                                        Wrap="true" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="pricarriername" FilterControlAltText="Filter pricarriername column"
                                    HeaderText="Carrier Name" SortExpression="pricarriername" AutoPostBackOnFilter="true"
                                    FilterControlWidth="70%" UniqueName="pricarriername" AllowFiltering="true" CurrentFilterFunction="StartsWith">
                                    <ItemStyle Font-Bold="false" VerticalAlign="Top" HorizontalAlign="left" Wrap="true" />
                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="330px" VerticalAlign="Top"
                                        Wrap="true" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="studentname" FilterControlAltText="Filter studentname column"
                                    HeaderText="Student" SortExpression="studentname" AutoPostBackOnFilter="true"
                                    FilterControlWidth="60%" UniqueName="studentname" AllowFiltering="true" CurrentFilterFunction="StartsWith">
                                    <ItemStyle Font-Bold="false" VerticalAlign="Top" HorizontalAlign="Left" Wrap="true" />
                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="180px" Wrap="true"
                                        VerticalAlign="Top" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="notes" FilterControlAltText="Filter notes column"
                                    HeaderText="Notes" SortExpression="notes" AutoPostBackOnFilter="true" FilterControlWidth="70%"
                                    UniqueName="notes" AllowFiltering="true" CurrentFilterFunction="StartsWith">
                                    <ItemStyle Font-Bold="false" VerticalAlign="Top" HorizontalAlign="left" Wrap="true" />
                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="230px" VerticalAlign="Top"
                                        Wrap="true" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="AR_Balance" FilterControlAltText="Filter AR_Balance column"
                                    DataFormatString="{0:n2}" HeaderText="AR Balance" SortExpression="AR_Balance"
                                    AutoPostBackOnFilter="true" FilterControlWidth="60%" UniqueName="AR_Balance"
                                    AllowFiltering="true" CurrentFilterFunction="EqualTo">
                                    <ItemStyle Font-Bold="false" VerticalAlign="Top" HorizontalAlign="right" Wrap="true" />
                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="80px" Wrap="true" VerticalAlign="Top" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="AR_Age" FilterControlAltText="Filter AR_Age column"
                                    HeaderText="AR Age" SortExpression="AR_Age" AutoPostBackOnFilter="true" FilterControlWidth="60%"
                                    UniqueName="AR_Age" AllowFiltering="true" CurrentFilterFunction="EqualTo">
                                    <ItemStyle Font-Bold="false" VerticalAlign="Top" HorizontalAlign="right" Width="80px"
                                        Wrap="true" />
                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="80px" VerticalAlign="Top"
                                        Wrap="true" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn HeaderText="Application" DataField="application_name" SortExpression="application_name"
                                    AutoPostBackOnFilter="true" FilterControlWidth="70%" UniqueName="application_name"
                                    AllowFiltering="true" CurrentFilterFunction="StartsWith">
                                    <ItemStyle Font-Bold="false" VerticalAlign="Top" HorizontalAlign="Left" Wrap="true" />
                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="90px" VerticalAlign="Top"
                                        Wrap="true" />
                                </telerik:GridBoundColumn>
                               <%-- <telerik:GridBoundColumn DataField="followup_date" FilterControlAltText="Filter followup_date column"
                                    HeaderText="Followup Date" FilterControlWidth="70%" DataType="System.DateTime"
                                    AutoPostBackOnFilter="true" SortExpression="followup_date" UniqueName="followup_date"
                                    DataFormatString="{0:MM-dd-yyyy}" CurrentFilterFunction="EqualTo">
                                    <ItemStyle Font-Bold="false" VerticalAlign="Top" HorizontalAlign="Center" Wrap="true" />
                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="100px" VerticalAlign="Top"
                                        Wrap="true" />
                                </telerik:GridBoundColumn>--%>
                                 <telerik:GridDateTimeColumn DataField="followup_date" FilterControlAltText="Filter followup_date column"
                                    FilterDateFormat="MM-dd-yyyy" HeaderText="Followup Date" SortExpression="followup_date"
                                    UniqueName="followup_date" AutoPostBackOnFilter="true" FilterControlWidth="65px" CurrentFilterFunction="EqualTo"
                                    PickerType="None" DataFormatString="{0:MM-dd-yyyy}" DataType="System.DateTime"
                                    AndCurrentFilterFunction="EqualTo" EnableTimeIndependentFiltering="true">
                                   <ItemStyle Font-Bold="false" VerticalAlign="Top" HorizontalAlign="Center" Wrap="true" />
                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="100px" VerticalAlign="Top"
                                        Wrap="true" />
                                </telerik:GridDateTimeColumn>
                                <telerik:GridBoundColumn DataField="status" FilterControlAltText="Filter status column"
                                    HeaderText="Status" AutoPostBackOnFilter="true" FilterControlWidth="70%" SortExpression="status"
                                    UniqueName="status" AllowFiltering="true" CurrentFilterFunction="StartsWith">
                                    <ItemStyle Font-Bold="false" VerticalAlign="Top" HorizontalAlign="left" Wrap="true" />
                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="90px" VerticalAlign="Top"
                                        Wrap="true" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="resolved_user" FilterControlAltText="Filter resolved_user column"
                                    HeaderText="Resolved User" AutoPostBackOnFilter="true" FilterControlWidth="70%"
                                    DataType="System.String" SortExpression="resolved_user" UniqueName="resolved_user"
                                    AllowFiltering="true" CurrentFilterFunction="StartsWith">
                                    <ItemStyle Font-Bold="false" VerticalAlign="Top" HorizontalAlign="Left" Wrap="true" />
                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="120px" VerticalAlign="Top"
                                        Wrap="true" />
                                </telerik:GridBoundColumn>
                                <%--<telerik:GridBoundColumn DataField="ResolvedDate" FilterControlAltText="Filter ResolvedDate column"
                                    HeaderText="Resolved Date" AutoPostBackOnFilter="true" FilterControlWidth="70%" 
                                    DataFormatString="{0:MM-dd-yyyy h:mm:ss tt}" DataType="System.DateTime" SortExpression="ResolvedDate"
                                    UniqueName="ResolvedDate" AllowFiltering="true" CurrentFilterFunction="EqualTo">
                                    <ItemStyle Font-Bold="false" VerticalAlign="Top" HorizontalAlign="Center" Wrap="true" />
                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="150px" VerticalAlign="Top"
                                        Wrap="true" />
                                </telerik:GridBoundColumn>--%>
                                <telerik:GridDateTimeColumn DataField="ResolvedDate" FilterControlAltText="Filter ResolvedDate column"
                                    FilterDateFormat="MM-dd-yyyy" HeaderText="Resolved Date" SortExpression="ResolvedDate"
                                    UniqueName="ResolvedDate" AutoPostBackOnFilter="true" FilterControlWidth="90px" CurrentFilterFunction="EqualTo"
                                    PickerType="None" DataFormatString="{0:MM-dd-yyyy h:mm:ss tt}" DataType="System.DateTime"
                                    AndCurrentFilterFunction="EqualTo" EnableTimeIndependentFiltering="true">
                                    <ItemStyle Font-Bold="false" VerticalAlign="Top" HorizontalAlign="Center" Wrap="true" />
                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="150px" VerticalAlign="Top"
                                        Wrap="true" />
                                </telerik:GridDateTimeColumn>
                                <telerik:GridBoundColumn DataField="schoolname" FilterControlAltText="Filter schoolname column"
                                    HeaderText="Group" SortExpression="schoolname" AutoPostBackOnFilter="true" FilterControlWidth="60%"
                                    UniqueName="schoolname" AllowFiltering="true" CurrentFilterFunction="StartsWith"
                                    Visible="true">
                                    <ItemStyle Font-Bold="false" VerticalAlign="Top" HorizontalAlign="Left" Width="200px"
                                        Wrap="true" />
                                    <HeaderStyle HorizontalAlign="Center" Wrap="true" Font-Bold="true" Width="200px"
                                        VerticalAlign="Top" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="port_user" FilterControlAltText="Filter port_user column"
                                    HeaderText="Portal User" AutoPostBackOnFilter="true" FilterControlWidth="70%"
                                    DataType="System.String" SortExpression="port_user" UniqueName="port_user" AllowFiltering="true"
                                    CurrentFilterFunction="StartsWith">
                                    <ItemStyle Font-Bold="false" VerticalAlign="Top" HorizontalAlign="Left" Wrap="true" />
                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="120px" VerticalAlign="Top"
                                        Wrap="true" />
                                </telerik:GridBoundColumn>
                                <telerik:GridTemplateColumn DataField="Systemclosedflag" FilterControlAltText="Filter Systemclosedflag column"
                                    HeaderText="System Closed?" AutoPostBackOnFilter="true" FilterControlWidth="65%"
                                    DataType="System.String" SortExpression="Systemclosedflag" UniqueName="Systemclosedflag"
                                    AllowFiltering="true" CurrentFilterFunction="StartsWith">
                                    <ItemStyle Font-Bold="false" VerticalAlign="Top" HorizontalAlign="Center" />
                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="80px" VerticalAlign="Top"
                                        Wrap="true" />
                                    <ItemTemplate>
                                        <asp:CheckBox ID="cbSystemFlag" runat="server" Enabled="false" Checked='<%# IIf(Eval("Systemclosedflag")="Y","True","False") %>' />
                                    </ItemTemplate>
                                </telerik:GridTemplateColumn>
                                <telerik:GridBoundColumn DataField="Owner" FilterControlAltText="Filter Owner column"
                                    HeaderText="Owner" AutoPostBackOnFilter="true" FilterControlWidth="70%" DataType="System.String"
                                    SortExpression="Owner" UniqueName="Owner" AllowFiltering="true" CurrentFilterFunction="StartsWith">
                                    <ItemStyle Font-Bold="false" VerticalAlign="Top" HorizontalAlign="Left" Wrap="true" />
                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="90px" VerticalAlign="Top" />
                                </telerik:GridBoundColumn>
                                <telerik:GridTemplateColumn DataField="usercompleteFlag" FilterControlAltText="Filter usercompleteFlag column"
                                    HeaderText="User Completed?" AutoPostBackOnFilter="true" FilterControlWidth="65%"
                                    DataType="System.String" SortExpression="userCompleteFlag" UniqueName="userCompleteFlag"
                                    AllowFiltering="true" CurrentFilterFunction="StartsWith">
                                    <ItemTemplate>
                                        <asp:CheckBox ID="cbuserComplte" runat="server" Enabled="false" Checked='<%# IIf(Eval("usercompleteFlag")="Y","True","False") %>' />
                                    </ItemTemplate>
                                    <ItemStyle Font-Bold="false" VerticalAlign="Top" HorizontalAlign="Center" Wrap="true" />
                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="80px" VerticalAlign="Top" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridBoundColumn DataField="Reason" FilterControlAltText="Filter Reason column"
                                    HeaderText="Reason" AutoPostBackOnFilter="true" FilterControlWidth="70%" DataType="System.String"
                                    SortExpression="Reason" UniqueName="Reason" AllowFiltering="true" CurrentFilterFunction="StartsWith">
                                    <ItemStyle Font-Bold="false" VerticalAlign="Top" HorizontalAlign="Left" Wrap="true" />
                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="200px" VerticalAlign="Top" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="Corrected_note" FilterControlAltText="Filter Corrected_note column"
                                    HeaderText="Corrected Notes" AutoPostBackOnFilter="true" FilterControlWidth="70%"
                                    DataType="System.String" SortExpression="Corrected_note" UniqueName="Corrected_note"
                                    AllowFiltering="true" CurrentFilterFunction="StartsWith">
                                    <ItemStyle Font-Bold="false" VerticalAlign="Top" HorizontalAlign="Left" Wrap="true" />
                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="180px" VerticalAlign="Top" />
                                </telerik:GridBoundColumn>
                                <telerik:GridTemplateColumn DataField="CorrectedFlag" FilterControlAltText="Filter CorrectedFlag column"
                                    HeaderText="Corrected?" AutoPostBackOnFilter="true" FilterControlWidth="65%"
                                    DataType="System.String" SortExpression="CorrectedFlag" UniqueName="CorrectedFlag"
                                    AllowFiltering="true" CurrentFilterFunction="StartsWith">
                                    <ItemTemplate>
                                        <asp:CheckBox ID="cbCorrected" runat="server" Enabled="false" Checked='<%# IF(Eval("CorrectedFlag") Is DBNull.Value, "False", IIF(Eval("CorrectedFlag")="Y","True","False")) %>' />
                                    </ItemTemplate>
                                    <ItemStyle Font-Bold="false" VerticalAlign="Top" HorizontalAlign="Center" />
                                    <HeaderStyle HorizontalAlign="Right" Font-Bold="true" Width="80px" VerticalAlign="Top"
                                        Wrap="false" />
                                </telerik:GridTemplateColumn>
                            </Columns>
                            <NestedViewSettings DataSourceID="sdsClaimDetails">
                                <ParentTableRelation>
                                    <telerik:GridRelationFields DetailKeyField="pm_ar_queue_txn_id" MasterKeyField="pm_ar_queue_txn_id" />
                                </ParentTableRelation>
                            </NestedViewSettings>
                            <NestedViewTemplate>
                                <table id="tblDetList" runat="server" width="70%" style="table-layout: fixed">
                                    <tr>
                                        <td>
                                            <telerik:RadGrid ID="rgClaimDetails" runat="server" Width="100%" OnItemDataBound="rgClaimDetails_OnItemDataBound"
                                                OnItemCommand="rgClaimDetails_OnItemCommand">
                                                <ClientSettings>
                                                    <Selecting AllowRowSelect="true" />
                                                    <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                                    <ClientEvents OnGridCreated="rgClaimDetails_OnGridCreated" />
                                                </ClientSettings>
                                                <MasterTableView AutoGenerateColumns="False" DataKeyNames="amd_clm_hdr_id,EdiClmCnt,DateOfService"
                                                    TableLayout="Fixed" ClientDataKeyNames="amd_clm_hdr_id,EdiClmCnt,DateOfService">
                                                    <CommandItemSettings />
                                                    <Columns>
                                                        <telerik:GridTemplateColumn UniqueName="hcfaColumn" HeaderText="">
                                                            <ItemTemplate>
                                                                <asp:ImageButton ID="imgBtnAttach" runat="server" ImageUrl="~/Picture/ViewIcon.png"
                                                                    ToolTip="Preview" />
                                                            </ItemTemplate>
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" />
                                                            <HeaderStyle Width="40px" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn HeaderText="">
                                                            <ItemTemplate>
                                                                <asp:ImageButton ID="imgARHistory" runat="server" ImageUrl="~/Picture/History.jpg"
                                                                    Width="20px" Height="20px" ToolTip="AR History" />
                                                            </ItemTemplate>
                                                            <ItemStyle HorizontalAlign="Center" Width="30px" VerticalAlign="Top" />
                                                            <HeaderStyle Width="30px" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridBoundColumn HeaderText="Claim # " DataField="amd_clm_hdr_id" SortExpression="amd_clm_hdr_id"
                                                            UniqueName="claimdetno">
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="60px" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn HeaderText="DOS" DataField="DateOfService" SortExpression="DateOfService"
                                                            UniqueName="procCode">
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="70px" />
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn HeaderText="Amount Charged" DataField="amtCharge" SortExpression="amtCharge"
                                                            DataFormatString="{0:n}" UniqueName="amtCharge">
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="60px" />
                                                            <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Wrap="false" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn HeaderText="Provider" DataField="provName" SortExpression="provName"
                                                            UniqueName="provName">
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="170px" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn HeaderText="Provider NPI" DataField="hc_npi" SortExpression="hc_npi"
                                                            UniqueName="hc_npi">
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="100px" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn HeaderText="Provider TIN" DataField="hc_tin" SortExpression="hc_tin"
                                                            UniqueName="hc_tin">
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="100px" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn HeaderText="Payment Posted" DataField="payment_posted" SortExpression="payment_posted"
                                                            DataFormatString="{0:n}" UniqueName="payment_posted">
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="60px" />
                                                            <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Wrap="false" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn HeaderText="Adjustments Posted" DataField="adjustment_posted"
                                                            SortExpression="adjustment_posted" DataFormatString="{0:n}" UniqueName="adjustment_posted">
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="70px" />
                                                            <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Wrap="false" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn HeaderText="Open Amount" DataField="clm_open_amt" SortExpression="clm_open_amt"
                                                            DataFormatString="{0:n}" UniqueName="clmDetOpenAmt">
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="60px" />
                                                            <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Wrap="false" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn HeaderText="AR Amount" DataField="AR_amt" SortExpression="AR_amt"
                                                            DataFormatString="{0:n}" UniqueName="AR_amt">
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="60px" />
                                                            <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Wrap="false" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn HeaderText="Followup Date" DataField="followup_date" SortExpression="followup_date"
                                                            DataFormatString="{0:MM-dd-yyyy}" UniqueName="followup_date">
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="80px" />
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn HeaderText="Resolved Date" DataField="Resolved_on" SortExpression="Resolved_on"
                                                            DataFormatString="{0:MM-dd-yyyy h:mm:ss tt}" UniqueName="Resolved_on">
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="130px" />
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn HeaderText="Resolved User" DataField="ResolvedUser" SortExpression="ResolvedUser"
                                                            UniqueName="ResolvedUser">
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="90px" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridTemplateColumn DataField="system_closed_flag" FilterControlAltText="Filter system_closed_flag column"
                                                            HeaderText="System Closed?" AutoPostBackOnFilter="true" FilterControlWidth="65%"
                                                            DataType="System.String" SortExpression="system_closed_flag" UniqueName="system_closed_flag"
                                                            AllowFiltering="true" CurrentFilterFunction="StartsWith">
                                                            <ItemStyle Font-Bold="false" VerticalAlign="Top" HorizontalAlign="Center" />
                                                            <HeaderStyle HorizontalAlign="Center" Font-Bold="true" VerticalAlign="Top" Wrap="true"
                                                                Width="60px" />
                                                            <ItemTemplate>
                                                                <asp:CheckBox ID="cbclmSystemFlag" runat="server" Enabled="false" Checked='<%# IIf(Eval("system_closed_flag")="Y","True","False") %>' />
                                                            </ItemTemplate>
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridBoundColumn HeaderText="Notes" DataField="notes" SortExpression="notes"
                                                            UniqueName="notes">
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="180px" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn HeaderText="Claim Notes" DataField="this_claim_notes" SortExpression="this_claim_notes"
                                                            UniqueName="this_claim_notes">
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="200px" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn HeaderText="Status" DataField="status" SortExpression="status"
                                                            UniqueName="status">
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="50px" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                                        </telerik:GridBoundColumn>
                                                    </Columns>
                                                    <NestedViewSettings>
                                                        <ParentTableRelation>
                                                            <telerik:GridRelationFields DetailKeyField="claimNo" MasterKeyField="claimNo" />
                                                        </ParentTableRelation>
                                                    </NestedViewSettings>
                                                    <NestedViewTemplate>
                                                        <telerik:RadGrid ID="rgClaimLines" runat="server" AllowFilteringByColumn="false"
                                                            AutoGenerateColumns="false" HeaderStyle-HorizontalAlign="Center" SkinID="Custom"
                                                            OnItemDataBound="rgClaimLines_OnItemDataBound" Width="1130px">
                                                            <ClientSettings>
                                                                <Selecting AllowRowSelect="true" />
                                                            </ClientSettings>
                                                            <ItemStyle BackColor="#FFE4E1" />
                                                            <AlternatingItemStyle BackColor="#FFE4E1" />
                                                            <MasterTableView AutoGenerateColumns="False" ClientDataKeyNames="claimdetno,procCode, amd_clm_hdr_id"
                                                                DataKeyNames="claimdetno,procCode, amd_clm_hdr_id">
                                                                <CommandItemSettings />
                                                                <Columns>
                                                                    <telerik:GridBoundColumn HeaderText="claimdetno" DataField="claimdetno" SortExpression="claimdetno"
                                                                        UniqueName="claimdetno" Display="false">
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn HeaderText="CPT" DataField="procCode" SortExpression="procCode"
                                                                        UniqueName="procCode" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                                                        ItemStyle-Wrap="false" HeaderStyle-Width="70px" ItemStyle-Width="70px" ItemStyle-HorizontalAlign="Left"
                                                                        HeaderStyle-Wrap="false" HeaderStyle-Font-Size="8pt" ItemStyle-Font-Size="8pt">
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn HeaderText="Modifier" DataField="Modifier" SortExpression="Modifier"
                                                                        UniqueName="Modifier" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                                                        ItemStyle-Wrap="true" HeaderStyle-Width="120px" ItemStyle-Width="120px" ItemStyle-HorizontalAlign="Left"
                                                                        HeaderStyle-Wrap="false" HeaderStyle-Font-Size="8pt" ItemStyle-Font-Size="8pt">
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn HeaderText="Dx Codes" DataField="DX_Code" SortExpression="DX_Code"
                                                                        UniqueName="DX_Code" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                                                        ItemStyle-Wrap="true" HeaderStyle-Width="120px" ItemStyle-Width="120px" ItemStyle-HorizontalAlign="Left"
                                                                        HeaderStyle-Wrap="false" HeaderStyle-Font-Size="8pt" ItemStyle-Font-Size="8pt">
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn HeaderText="Billed Amount" DataField="amtCharge" SortExpression="amtCharge"
                                                                        DataFormatString="{0:n}" UniqueName="amtCharge" HeaderStyle-Font-Bold="true"
                                                                        ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false" HeaderStyle-Width="90px"
                                                                        ItemStyle-Width="90px" ItemStyle-HorizontalAlign="Right" HeaderStyle-Wrap="false"
                                                                        HeaderStyle-Font-Size="8pt" ItemStyle-Font-Size="8pt">
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn HeaderText="Open Amount" DataField="clmDetOpenAmt" SortExpression="clmDetOpenAmt"
                                                                        DataFormatString="{0:n}" UniqueName="clmDetOpenAmt" HeaderStyle-Font-Bold="true"
                                                                        ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false" HeaderStyle-Width="90px"
                                                                        ItemStyle-Width="90px" ItemStyle-HorizontalAlign="Right" HeaderStyle-Wrap="false"
                                                                        HeaderStyle-Font-Size="8pt" ItemStyle-Font-Size="8pt">
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn HeaderText="AR Amount" UniqueName="AR_amt" DataField="AR_amt"
                                                                        HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" HeaderStyle-Width="90px"
                                                                        HeaderStyle-Font-Size="8pt" ItemStyle-Font-Size="8pt">
                                                                        <ItemStyle HorizontalAlign="right" Width="90px" Wrap="false" VerticalAlign="Top" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn HeaderText="Description" DataField="cpt_desc" SortExpression="cpt_desc"
                                                                        UniqueName="cpt_desc" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                                                        ItemStyle-Wrap="true" HeaderStyle-Width="300px" ItemStyle-Width="300px" ItemStyle-HorizontalAlign="Left"
                                                                        HeaderStyle-Wrap="false" HeaderStyle-Font-Size="8pt" ItemStyle-Font-Size="8pt">
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridTemplateColumn HeaderText="">
                                                                        <ItemTemplate>
                                                                            <asp:LinkButton ID="lnkAllocation" ForeColor="blue" runat="server" Text="Allocations"
                                                                                SkinID="lnktxt"></asp:LinkButton>
                                                                            <asp:HiddenField ID="hfClmDetID" runat="server" />
                                                                        </ItemTemplate>
                                                                        <HeaderStyle VerticalAlign="Top" HorizontalAlign="Center" Font-Bold="true" Width="100px"
                                                                            Font-Size="8pt" />
                                                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" Font-Bold="false" Width="100px"
                                                                            Font-Size="8pt" Wrap="false" />
                                                                    </telerik:GridTemplateColumn>
                                                                </Columns>
                                                            </MasterTableView>
                                                        </telerik:RadGrid>
                                                    </NestedViewTemplate>
                                                </MasterTableView>
                                            </telerik:RadGrid>
                                        </td>
                                    </tr>
                                </table>
                                <asp:SqlDataSource ID="sdsClaimDetails" runat="server" ProviderName="System.Data.OracleClient">
                                </asp:SqlDataSource>
                            </NestedViewTemplate>
                        </MasterTableView>
                    </telerik:RadGrid>
                    <asp:SqlDataSource ID="sdsQueueQuery" runat="server" ProviderName="System.Data.OracleClient">
                    </asp:SqlDataSource>
                </td>
            </tr>
        </table>
        <asp:SqlDataSource ID="sdsUserFilter" runat="server" ProviderName="System.Data.OracleClient"
            SelectCommand="SELECT
     ou.org_usr_id
      ,ou.username
FROM
      organization_users    ou 
WHERE 
	        TRUNC(sysdate) BETWEEN TRUNC(ou.effective_date) AND TRUNC(NVL(ou.termination_date, ecs_pkg.infinite_date)) 
ORDER BY
        username"></asp:SqlDataSource>
        <asp:SqlDataSource ID="sdsEmpty" runat="server" ProviderName="System.Data.OracleClient"
            SelectCommand="Select * from Pm_ar_queue_txns Where Pm_ar_queue_txn_id  = :P_PM_AR_QUEUE_TXN_ID">
            <SelectParameters>
                <asp:Parameter Name="P_PM_AR_QUEUE_TXN_ID" DbType="Int32" DefaultValue="0" />
            </SelectParameters>
        </asp:SqlDataSource>
        <table>
            <tr>
                <td>
                    <telerik:RadWindow ID="rwHcfa" runat="server" Behaviors="Close, Move" KeepInScreenBounds="true"
                        Title="Preview Hcfa" Opacity="100" VisibleStatusbar="false" DestroyOnClose="true"
                        Width="300px" Height="200px" Modal="true" OnClientShow="rwHcfa_OnClientShow">
                        <ContentTemplate>
                            <telerik:RadGrid ID="rgEdiClm" runat="server" AutoGenerateColumns="false" AllowSorting="false"
                                Width="280px">
                                <ClientSettings>
                                    <Scrolling AllowScroll="true" />
                                    <ClientEvents OnCommand="function(){}" OnGridCreated="rgEdiClm_GridCreated" OnRowDataBound="rgEdiClm_OnRowDataBound" />
                                </ClientSettings>
                                <MasterTableView HeaderStyle-HorizontalAlign="Center" ClientDataKeyNames="date_submitted, edi_clm_hdr_id, edi_clm_bat_id">
                                    <NoRecordsTemplate>
                                        <div style="text-align: center">
                                            There are no records to display
                                        </div>
                                    </NoRecordsTemplate>
                                    <Columns>
                                        <telerik:GridTemplateColumn HeaderText="">
                                            <ItemTemplate>
                                                <asp:ImageButton ID="imgEdiClm" runat="server" ImageUrl="~/Picture/ViewIcon.png"
                                                    ToolTip="Preview" CommandName="Preview" OnClientClick ="return imgEdiClm_OnClientClick(this)" />
                                                <asp:HiddenField ID="hfEdiClmBatHdrID" runat="server" />
                                            </ItemTemplate>
                                            <ItemStyle HorizontalAlign="Center" Width="30px" VerticalAlign="Top" />
                                            <HeaderStyle Width="30px" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridBoundColumn HeaderText="Patient Acc" UniqueName="edi_clm_hdr_id" DataField="edi_clm_hdr_id"
                                            HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" HeaderStyle-Width="100px">
                                        </telerik:GridBoundColumn>
                                        <telerik:GridBoundColumn HeaderText="Submitted Date" UniqueName="date_submitted"
                                            DataField="date_submitted" HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true"
                                            HeaderStyle-Width="100px">
                                        </telerik:GridBoundColumn>
                                    </Columns>
                                </MasterTableView>
                            </telerik:RadGrid></ContentTemplate>
                    </telerik:RadWindow>
                </td>
            </tr>
        </table>
        <telerik:RadWindow ID="rwPostedClaimDetails" runat="server" EnableShadow="true" Behaviors="Close"
            Modal="true" Opacity="100" VisibleStatusbar="false" KeepInScreenBounds="true"
            OnClientBeforeShow="rwPostedClaimDetails_OnClientBeforeShow" Width="850px">
            <ContentTemplate>
                <table id="tblPostedClaims" runat="server" style="table-layout: fixed">
                    <tr>
                        <td align="center">
                            <telerik:RadGrid ID="rgPostedClaimDetails" runat="server" AllowFilteringByColumn="false"
                                AutoGenerateColumns="false" HeaderStyle-HorizontalAlign="Center" Width="800px">
                                <ClientSettings>
                                    <ClientEvents OnCommand="function(){}" />
                                    <Scrolling UseStaticHeaders="true" AllowScroll="true" ScrollHeight="100px" />
                                    <Selecting AllowRowSelect="true" />
                                </ClientSettings>
                                <MasterTableView AutoGenerateColumns="False">
                                    <CommandItemSettings />
                                    <Columns>
                                        <telerik:GridBoundColumn HeaderText="Allocation Code" DataField="allocation_code"
                                            SortExpression="allocation_code" UniqueName="allocation_code" HeaderStyle-Font-Bold="true"
                                            ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false" HeaderStyle-Width="70px"
                                            ItemStyle-Width="70px" ItemStyle-HorizontalAlign="Left" HeaderStyle-Wrap="true"
                                            HeaderStyle-Font-Size="8pt" ItemStyle-Font-Size="8pt">
                                        </telerik:GridBoundColumn>
                                        <telerik:GridBoundColumn HeaderText="Allocation Date" DataField="allocation_date"
                                            SortExpression="allocation_date" UniqueName="allocation_date" HeaderStyle-Font-Bold="true"
                                            ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false" HeaderStyle-Width="90px"
                                            ItemStyle-Width="90px" ItemStyle-HorizontalAlign="center" HeaderStyle-Wrap="false"
                                            HeaderStyle-Font-Size="8pt" ItemStyle-Font-Size="8pt">
                                        </telerik:GridBoundColumn>
                                        <telerik:GridBoundColumn HeaderText="Amount" DataField="amount" SortExpression="amount"
                                            DataFormatString="{0:n}" UniqueName="amount" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                            ItemStyle-Wrap="false" HeaderStyle-Width="70px" ItemStyle-Width="70px" ItemStyle-HorizontalAlign="Right"
                                            HeaderStyle-Wrap="false" HeaderStyle-Font-Size="8pt" ItemStyle-Font-Size="8pt">
                                        </telerik:GridBoundColumn>
                                        <telerik:GridBoundColumn HeaderText="Allocation Description" DataField="alloc_description"
                                            SortExpression="alloc_description" UniqueName="alloc_description" HeaderStyle-Font-Bold="true"
                                            ItemStyle-VerticalAlign="Top" HeaderStyle-Width="250px" ItemStyle-Width="250px"
                                            ItemStyle-HorizontalAlign="Left" HeaderStyle-Wrap="false" HeaderStyle-Font-Size="8pt"
                                            ItemStyle-Font-Size="8pt" ItemStyle-Wrap="true">
                                        </telerik:GridBoundColumn>
                                        <telerik:GridBoundColumn HeaderText="Transaction Type" DataField="txn_type" SortExpression="txn_type"
                                            UniqueName="txn_type" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                            ItemStyle-Wrap="false" HeaderStyle-Width="100px" ItemStyle-Width="100px" ItemStyle-HorizontalAlign="Left"
                                            HeaderStyle-Wrap="false" HeaderStyle-Font-Size="8pt" ItemStyle-Font-Size="8pt">
                                        </telerik:GridBoundColumn>
                                        <telerik:GridBoundColumn HeaderText="Memo" DataField="memo" SortExpression="memo"
                                            UniqueName="memo" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                            HeaderStyle-Width="120px" ItemStyle-Width="120px" ItemStyle-HorizontalAlign="Left"
                                            HeaderStyle-Wrap="false" HeaderStyle-Font-Size="8pt" ItemStyle-Font-Size="8pt"
                                            ItemStyle-Wrap="true">
                                        </telerik:GridBoundColumn>
                                        <telerik:GridBoundColumn HeaderText="Receipt Doc Num" UniqueName="document_num" DataField="document_num"
                                            HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" HeaderStyle-Width="100px"
                                            ItemStyle-VerticalAlign="Top" HeaderStyle-Font-Size="8pt" ItemStyle-Font-Size="8pt">
                                        </telerik:GridBoundColumn>
                                        <telerik:GridBoundColumn HeaderText="Receipt Date" UniqueName="ReceiptDate" DataField="ReceiptDate"
                                            HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" HeaderStyle-Width="70px"
                                            ItemStyle-VerticalAlign="Top" HeaderStyle-Font-Size="8pt" ItemStyle-Font-Size="8pt"
                                            ItemStyle-Wrap="false">
                                        </telerik:GridBoundColumn>
                                        <telerik:GridBoundColumn HeaderText="Allocation Type" DataField="allocation_type"
                                            SortExpression="allocation_type" UniqueName="allocation_type" HeaderStyle-Font-Bold="true"
                                            ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false" HeaderStyle-Width="110px"
                                            ItemStyle-Width="110px" ItemStyle-HorizontalAlign="Left" HeaderStyle-Wrap="false"
                                            HeaderStyle-Font-Size="8pt" ItemStyle-Font-Size="8pt">
                                        </telerik:GridBoundColumn>
                                    </Columns>
                                </MasterTableView>
                            </telerik:RadGrid>
                        </td>
                    </tr>
                </table>
            </ContentTemplate>
        </telerik:RadWindow>
        <telerik:RadWindow ID="rwARHistory" runat="server" Behaviors="Close, Move" KeepInScreenBounds="true"
            Title="AR History" Opacity="100" VisibleStatusbar="false" Width="1150px" Modal="true" OnClientShow="rwARHistory_OnClientShow">
            <ContentTemplate>
                <table id="tblARHistory" runat="server" style="table-layout: fixed">
                    <tr>
                        <td>
                            <telerik:RadGrid ID="rgClmDetailHist" runat="server" AllowFilteringByColumn="false"
                                AutoGenerateColumns="false" HeaderStyle-HorizontalAlign="Center" Width="1100px">
                                <ClientSettings ClientEvents-OnCommand="function(){}">
                                    <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                    <Selecting AllowRowSelect="true" />
                                    <ClientEvents OnRowDataBound="rgClmDetailHist_OnRowDataBound" />                                   
                                </ClientSettings>
                                <MasterTableView AutoGenerateColumns="False" ItemStyle-VerticalAlign="Top" DataKeyNames="att_count"
                                    ClientDataKeyNames="pm_ar_queue_txn_id, att_count, last_updated_date, user_name, Category, sys_closed">
                                    <CommandItemSettings />
                                    <Columns>
                                        <telerik:GridTemplateColumn HeaderText="" UniqueName="AttaColumn" DataField="AttaColumn">
                                            <ClientItemTemplate>
                                                                        <img id="AttacColumn" src="../Picture/paper_clip.png" title="View Attachments" width="20px" style="cursor: pointer" height="20px"  />
                                            </ClientItemTemplate>
                                            <HeaderStyle VerticalAlign="Top" HorizontalAlign="Center" Font-Bold="true" Width="30px" />
                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" Font-Bold="false" Width="30px" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridBoundColumn HeaderText="Resolved On" DataField="last_updated_date" SortExpression="last_updated_date"
                                            DataFormatString="{0:MM-dd-yyyy}" UniqueName="last_updated_date" HeaderStyle-Font-Bold="true"
                                            ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false" HeaderStyle-Width="125px"
                                            ItemStyle-Width="125px" ItemStyle-HorizontalAlign="center" HeaderStyle-Wrap="false"
                                            HeaderStyle-Font-Size="8pt" ItemStyle-Font-Size="8pt">
                                        </telerik:GridBoundColumn>
                                        <telerik:GridBoundColumn HeaderText="Resolver" DataField="resolver" SortExpression="resolver"
                                            UniqueName="resolver" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                            ItemStyle-Wrap="false" HeaderStyle-Width="80px" ItemStyle-Width="80px" ItemStyle-HorizontalAlign="Left"
                                            HeaderStyle-Wrap="false" HeaderStyle-Font-Size="8pt" ItemStyle-Font-Size="8pt">
                                        </telerik:GridBoundColumn>
                                        <telerik:GridBoundColumn HeaderText="Portal User" DataField="PortalUser" SortExpression="PortalUser"
                                            UniqueName="PortalUser" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                            ItemStyle-Wrap="false" HeaderStyle-Width="70px" ItemStyle-Width="70px" ItemStyle-HorizontalAlign="Left"
                                            HeaderStyle-Wrap="false" HeaderStyle-Font-Size="8pt" ItemStyle-Font-Size="8pt">
                                        </telerik:GridBoundColumn>
                                        <telerik:GridBoundColumn HeaderText="Response" DataField="response" SortExpression="response"
                                            UniqueName="response" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                            ItemStyle-Wrap="true" HeaderStyle-Width="130px" ItemStyle-Width="130px" ItemStyle-HorizontalAlign="Left"
                                            HeaderStyle-Wrap="false" HeaderStyle-Font-Size="8pt" ItemStyle-Font-Size="8pt">
                                        </telerik:GridBoundColumn>
                                        <telerik:GridBoundColumn HeaderText="Claim Notes" DataField="ThisClaimNotes" SortExpression="ThisClaimNotes"
                                            UniqueName="ThisClaimNotes" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                            ItemStyle-Wrap="true" HeaderStyle-Width="150px" ItemStyle-Width="150px" ItemStyle-HorizontalAlign="Left"
                                            HeaderStyle-Wrap="false" HeaderStyle-Font-Size="8pt" ItemStyle-Font-Size="8pt">
                                        </telerik:GridBoundColumn>
                                        <telerik:GridBoundColumn HeaderText="Notes" DataField="notes" SortExpression="notes"
                                            UniqueName="notes" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                            ItemStyle-Wrap="true" HeaderStyle-Width="180px" ItemStyle-Width="180px" ItemStyle-HorizontalAlign="Left"
                                            HeaderStyle-Wrap="false" HeaderStyle-Font-Size="8pt" ItemStyle-Font-Size="8pt">
                                        </telerik:GridBoundColumn>
                                        <telerik:GridBoundColumn HeaderText="Category" DataField="category" SortExpression="category"
                                            UniqueName="category" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                            ItemStyle-Wrap="true" HeaderStyle-Width="120px" ItemStyle-Width="120px" ItemStyle-HorizontalAlign="Left"
                                            HeaderStyle-Wrap="false" HeaderStyle-Font-Size="8pt" ItemStyle-Font-Size="8pt">
                                        </telerik:GridBoundColumn>
                                        <telerik:GridBoundColumn HeaderText="Owner" DataField="user_name" SortExpression="user_name"
                                            UniqueName="user_name" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                            ItemStyle-Wrap="false" HeaderStyle-Width="70px" ItemStyle-Width="70px" ItemStyle-HorizontalAlign="Left"
                                            HeaderStyle-Wrap="false" HeaderStyle-Font-Size="8pt" ItemStyle-Font-Size="8pt">
                                        </telerik:GridBoundColumn>
                                        <%--<telerik:GridTemplateColumn HeaderText="System Closed?" DataField="sys_closed" SortExpression="sys_closed"
                                                                    UniqueName="sys_closed" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                                                    ItemStyle-Wrap="false" HeaderStyle-Width="90px" ItemStyle-Width="90px" ItemStyle-HorizontalAlign="center"
                                                                    HeaderStyle-Wrap="true" HeaderStyle-Font-Size="8pt" ItemStyle-Font-Size="8pt">
                                                                    <ItemTemplate>
                                                                        <asp:CheckBox ID="cbsysclosed" runat="server" SkinID="NoBold" Onclick="javascript:return false;" />
                                                                    </ItemTemplate>
                                                                </telerik:GridTemplateColumn>--%>
                                        <telerik:GridCheckBoxColumn DataField="sys_closed" UniqueName="sys_closed" HeaderText="System Closed?"
                                            DataType="System.Boolean">
                                            <HeaderStyle Width="60px" HorizontalAlign="Center" VerticalAlign="Top" Font-Size="8pt"
                                                Font-Bold="true" />
                                            <ItemStyle Width="60px" HorizontalAlign="Center" VerticalAlign="Top" Font-Size="8pt" />
                                        </telerik:GridCheckBoxColumn>
                                    </Columns>
                                </MasterTableView>
                            </telerik:RadGrid>
                        </td>
                    </tr>
                </table>
            </ContentTemplate>
        </telerik:RadWindow>
    </div>
    <div id="divARAttach">
    <UC:ucVWAttachments ID="ucVWAttachments" runat="server" />
    </div>    
    <div id="divAttach" runat="server">
        <UC:ucClientAttachments ID="ucClientAttachments" runat="server" />
    </div>
    </form>
</body>
</html>
