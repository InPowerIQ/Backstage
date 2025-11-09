<%@ Page Language="VB" AutoEventWireup="false" CodeFile="OnboardTxnMassTerm.aspx.vb" Inherits="PM_OnboardTxnMassTerm" %>

<%@ Register Src="~/Tools/ucClientAttachments.ascx" TagName="ucClientAttachments"
    TagPrefix="UC" %>
<%@ Register Src="~/Tools/ucOnboardFacilityInfo.ascx" TagName="ucOnboardFacilityInfo" TagPrefix="UC" %>
<%@ Register Src="~/Tools/ucOnboardProviderInfo.ascx" TagName="ucOnboardProviderInfo" TagPrefix="UC" %>
<%@ Register Src="~/Tools/ucOnboardAthTraInfo.ascx" TagName="ucOnboardAthTraInfo" TagPrefix="UC" %>
<%@ Register Src="~/Tools/ucOnboardVWGrpAttach.ascx" TagName="ucOnboardVWGrpAttach" TagPrefix="UC" %>
<%@ Register Src="~/Tools/ucOnboardCredNotes.ascx" TagName="ucOnboardCredNotes" TagPrefix="UC" %>
<%@ Register Src="~/Tools/ucOnboardHoldClaims.ascx" TagName="ucOnboardHoldClaims" TagPrefix="UC" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
    <style type="text/css">
        .clsBorderTd {
            border-right: #cbdff2 1px solid;
            border-top: #cbdff2 1px solid;
            border-left: #cbdff2 1px solid;
            border-bottom: #cbdff2 1px solid;
        }

        .fieldsetborder {
            border-right: black 1px solid;
            border-top: black 1px solid;
            border-left: black 1px solid;
            border-bottom: black 1px solid;
        }

        .radHeadTxt {
            font-weight: bold;
            font-size: 8pt;
            color: White;
            font-family: "segoe ui", Verdana, Arial, Helvetica, sans-serif;
            background-color: #17375D;
        }

        .followUp {
            background: #FFFFE0 !important;
        }

        .RadButton .rbDecorated {
            width: 70px;
            padding-left: 8px;
            padding-right: 12px;
        }

        .cssLabelValign {
            vertical-align: top !important;
        }

        .csslblStateValignWidth {
            vertical-align: top !important;
            padding-left: 20px;
        }

        .cssrtbStateValignWidth {
            vertical-align: top !important;
            padding-left: 7px;
        }

        .cssrtbvalignPadding {
            vertical-align: top !important;
            padding-left: 10px;
        }

        .rgFilterBox {
            text-transform: uppercase;
        }
    </style>
</head>
<body>
    <form id="frmOnboardTxns" runat="server">
        <div>
            <telerik:RadScriptManager ID="rsmOnboardQueue" runat="server" EnablePageMethods="true">
                <Scripts>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js"></asp:ScriptReference>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js"></asp:ScriptReference>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js"></asp:ScriptReference>
                </Scripts>
            </telerik:RadScriptManager>
            <telerik:RadAjaxLoadingPanel ID="ralpOnboardTxns" runat="server">
            </telerik:RadAjaxLoadingPanel>
            <telerik:RadScriptBlock ID="rsbRoles" runat="server">
                <script type="text/javascript" language="javascript">
                    var alertFlag = "YES";
                    var showAjax = "NO";
                    var InitialOnboardDate = "";
                    var browserWinHeight, browserWinWidth;
                    var att_type, att_typ_id, att_desc, att_filenmae = "";
                    var AttachDocXML = ""

                    wsBackStage.GetServerCurrentDate(function GetServerCurrentDateSuccess(retDate) {
                        InitialOnboardDate = retDate;
                    }, function GetServerCurrentDateFailure(retVal) {
                        alert(retVal.get_message());
                    });

                    function RedirectToWelcomeScreen() {
                        var url = location.href;
                        var urlparts = url.split("/");
                        var refloc = '';
                        if (urlparts[2].substr(9, 1) == ":") {
                            refloc = "/" + urparts[3];
                        }
                        window.top.location.href = urlparts[0] + "//" + urlparts[2] + refloc + "/WelcomeScreen.aspx";
                    }

                    function onRequestStart(sender, args) {
                        if ((args.get_eventTarget().indexOf("imgViewIcon") >= 0)) {
                            args.set_enableAjax(false);
                        }
                    }

                    function pageLoad() {
                        $(document).ready(function () { $("input").attr("autocomplete", "off"); });
                        if (($find("<%= rcbHdrGroup.ClientID %>").get_value() == "") && (($find("<%= rcbUsers.ClientID %>").get_value() == ""))) {
                            showAjax = "YES";
                            $find('<%= ralpOnboardTxns.ClientID %>').show('<%= tblOnboardTxns.ClientID %>');
                            $find("<%= rcbUsers.ClientID %>").requestItems();
                            $find("<%= rcbAssignUser.ClientID %>").requestItems();
                        }
                        if (document.getElementById("<%= hfblobfile.ClientID %>").value == "Y") {
                            var hfFilename;
                            hfFilename = document.getElementById("<%= hfFilename.ClientID %>").value;
                            att_type = hfFilename.split("|")[0];
                            att_typ_id = hfFilename.split("|")[1];
                            att_desc = hfFilename.split("|")[2];
                            att_filenmae = hfFilename.split("|")[3];
                            $find("<%= rgAttachDocument.ClientID  %>").get_batchEditingManager().addNewRecord($find("<%= rgAttachDocument.ClientID %>").get_masterTableView());
                            rgAttachDocument_OnGridCreated($find("<%= rgAttachDocument.ClientID %>"), '');
                            $find("<%= rwAttachDocument.ClientID %>").close();
                        }
                    }

                    function OnClientKeyPressing(sender, args) {
                        if (sender.get_highlightedItem() != null) {
                            if ((args.get_domEvent().keyCode == "9") || (args.get_domEvent().keyCode == "13")) {
                                sender.set_text(sender.get_highlightedItem().get_text());
                            }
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

                    function cbShowFollowUp_onclick(sender) {
                        document.getElementById("<%= hfUsrPostbackFlag.ClientID %>").value = "Y";
                        $find("<%= rcbUsers.ClientID %>").requestItems();
                        //BindTxnOnboard();
                    }

                    function imgOnboardRefresh_OnClientClick(sender) {
                        document.getElementById("<%= hfUsrPostbackFlag.ClientID %>").value = "Y";
                        $find("<%= rcbUsers.ClientID %>").requestItems();
                        //BindTxnOnboard();
                        return false;
                    }

                    function rcbUsers_OnClientItemsRequesting(sender, args) {
                        var showFutureFollowup = "N";
                        if (document.getElementById("<%= cbShowFollowUp.ClientID %>").checked == true)
                            showFutureFollowup = "Y";
                        args.get_context()["showFutureFollowup"] = showFutureFollowup;
                        if (sender.get_text() == "Select" || sender.get_text() == "" || sender.get_text() == "All Users" || showFutureFollowup == "Y")
                            args.get_context()["matchStr"] = "";
                        else
                            args.get_context()["matchStr"] = sender.get_text();
                    }

                    function rcbUsers_OnClientItemsRequested(sender, args) {
                        $find('<%= ralpOnboardTxns.ClientID %>').hide('<%= tblOnboardTxns.ClientID %>');
                        if (sender.get_items().get_count() != 0) {
                            sender.trackChanges();
                            var comboItem = new Telerik.Web.UI.RadComboBoxItem();
                            comboItem.set_text("All Users");
                            comboItem.set_value("0");
                            sender.get_items().insert(0, comboItem);
                            sender.commitChanges();

                            if (sender.get_items().get_count() == 2) {
                                if (document.getElementById("<%= hfUsrPostbackFlag.ClientID %>").value == "Y") {
                                    sender.set_text(sender.get_items().getItem(1).get_text());
                                    sender.set_value(sender.get_items().getItem(1).get_value());
                                    sender.clearSelection();
                                    sender.findItemByValue(sender.get_items().getItem(1).get_value()).select();
                                }
                            }
                            else if (sender.findItemByValue(document.getElementById("<%= hfHdrUserId.ClientID %>").value) != null && sender.get_value() != "") {
                                sender.clearSelection();
                                sender.findItemByValue(document.getElementById("<%= hfHdrUserId.ClientID %>").value).select();
                            }
                            else {
                                if (sender.findItemByValue('<%= Session("org_usr_id")%>') != null && sender.get_text() == "") {
                                    sender.clearSelection();
                                    sender.findItemByValue('<%= Session("org_usr_id")%>').select();
                                }
                                else if ((sender.findItemByValue(0) != null) && (sender.get_text() == "Select" || sender.get_text() == "" || document.getElementById("<%= cbShowFollowUp.ClientID %>").checked == true)) {
                                    sender.clearSelection();
                                    sender.findItemByValue(0).select();
                                }
                            }
                            document.getElementById("<%= hfUsrPostbackFlag.ClientID %>").value = "N";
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
                                    if (alertFlag == "YES") {
                                        alertFlag = "NO";
                                        alert(sender.get_items().getItem(0).get_attributes().getAttribute("ErrMsg"));
                                        return false;
                                    }
                                    sender.get_items().clear();
                                    sender.hideDropDown();
                                }
                            }
                        }
                    }

                    function rcbUsers_OnClientSelectedIndexChanged(sender, args) {
                        $find("<%= rcbHdrGroup.ClientID %>").set_value("");
                        $find("<%= rcbHdrGroup.ClientID %>").set_text("");
                        $find("<%= rcbHdrGroup.ClientID %>").get_items().clear;
                        document.getElementById("<%= hfPostbackFlag.ClientID %>").value = "Y";
                        $find("<%= rcbHdrGroup.ClientID %>").requestItems();
                    }

                    function rcbHdrGroup_OnClientSelectedIndexChanged(sender, args) {
                        if (sender.get_value() != "") {
                            BindTxnOnboard();
                        }
                    }

                    function rcbHdrGroup_OnClientItemsRequesting(sender, args) {
                        var showFutureFollowup = "N";
                        args.get_context()["UserID"] = $find("<%= rcbUsers.ClientID %>").get_value();
                        if (document.getElementById("<%= cbShowFollowUp.ClientID %>").checked == true)
                            showFutureFollowup = "Y";
                        args.get_context()["showFutureFollowup"] = showFutureFollowup;
                        if (sender.get_text() == "Select" || sender.get_text() == "" || sender.get_text() == "All Schools" || showFutureFollowup == "Y")
                            args.get_context()["matchStr"] = "";
                        else
                            args.get_context()["matchStr"] = sender.get_text();
                    }

                    function rcbHdrGroup_OnClientItemsRequested(sender, args) {
                        if (sender.get_items().get_count() != 0) {
                            sender.trackChanges();
                            var comboItem = new Telerik.Web.UI.RadComboBoxItem();
                            comboItem.set_text("All Schools");
                            comboItem.set_value("0");
                            comboItem.get_attributes().setAttribute("name", "All Schools");
                            sender.get_items().insert(0, comboItem);
                            sender.commitChanges();

                            if (sender.get_items().get_count() == 2) {
                                if (document.getElementById("<%= hfPostbackFlag.ClientID %>").value == "Y") {
                                    sender.set_text(sender.get_items().getItem(1).get_attributes().getAttribute("name"));
                                    sender.set_value(sender.get_items().getItem(1).get_value());
                                    sender.clearSelection();
                                    sender.findItemByValue(sender.get_items().getItem(1).get_value()).select();
                                }
                            }
                            else if (sender.findItemByValue(document.getElementById("<%= hfHdrGrpId.ClientID %>").value) != null) {
                                sender.clearSelection();
                                sender.findItemByValue(document.getElementById("<%= hfHdrGrpId.ClientID %>").value).select();
                            }
                            else {
                                if ((sender.findItemByValue(0) != null) && (sender.get_text() == "Select" || sender.get_text() == "" || document.getElementById("<%= cbShowFollowUp.ClientID %>").checked == true)) {
                                    sender.clearSelection();
                                    sender.findItemByValue(0).select();
                                }
                            }
                            document.getElementById("<%= hfPostbackFlag.ClientID %>").value = "N";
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
                                    if (alertFlag == "YES") {
                                        alertFlag = "NO";
                                        alert(sender.get_items().getItem(0).get_attributes().getAttribute("ErrMsg"));
                                        return false;
                                    }
                                    sender.get_items().clear();
                                    sender.hideDropDown();
                                }
                            }

                        }
                        else {
                            sender.set_text("");
                            sender.set_value("");
                            BindEmptyOnboardTxn();
                        }
                    }

                    function rcbHdrGroup_OnClientDropDownClosed(sender, args) {
                        if (sender.get_text() == "") {
                            BindEmptyOnboardTxn();
                        }
                    }

                    //RadGrid Start

                    function rgOnboardTxn_OnKeyDown(sender, evt) {
                        if (evt.keyCode == 119) {
                            evt.preventDefault();

                            if (document.activeElement.className == "riTextBox riFocused riHover")
                                document.activeElement.control.get_element().blur();
                            if (document.activeElement.className == "rgFilterBox")
                                document.activeElement.blur();

                            setTimeout(function () { $telerik.findElement($find("<%= rgOnboardTxn.ClientID %>").get_element(), "lnkOnboardTxnF8Option").click(); }, 50);

                        }
                        return false;
                    }

                    function rgOnboardTxn_OnGridCreated(sender, args) {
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
                        browserWinHeight = (browserWinHeight - 30);

                        var scrollArea = sender.GridDataDiv;
                        var provdecidedHt = browserWinHeight * 0.62;

                        if (provdecidedHt < 50)
                            provdecidedHt = 50;

                        if (scrollArea != null) {
                            var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                            if (provdecidedHt > dataHeight) {
                                scrollArea.style.height = dataHeight + 17 + "px";
                            }
                            else {
                                scrollArea.style.height = provdecidedHt + "px";
                            }
                        }
                    }

                    function rgOnboardTxn_OnCommand(sender, args) {
                        args.set_cancel(true);
                        if (args.get_commandName() == "Sort" || args.get_commandName() == "Page" || args.get_commandName() == "PageSize") {
                            BindTxnOnboard();
                        }
                        return false;
                    }

                    function rgOnboardTxn_OnRowDataBound(sender, args) {
                        if (new Date(args.get_dataItem()["TaskFollowupdate"]) > new Date()) {
                            $(args.get_item().get_cell("TaskDesc")).addClass("followUp");
                            $(args.get_item().get_cell("TaskFollowupdate")).addClass("followUp");
                            $(args.get_item().get_cell("ProcessCode")).addClass("followUp");
                            $(args.get_item().get_cell("GrpName")).addClass("followUp");
                            $(args.get_item().get_cell("HCName")).addClass("followUp");
                            $(args.get_item().get_cell("ProvName")).addClass("followUp");
                            $(args.get_item().get_cell("TrainerName")).addClass("followUp");
                            $(args.get_item().get_cell("CarrierName")).addClass("followUp");
                            $(args.get_item().get_cell("OwnerName")).addClass("followUp");
                            $(args.get_item().get_cell("for_desc")).addClass("followUp");
                            $(args.get_item().get_cell("state_code")).addClass("followUp");
                            $(args.get_item().get_cell("EntityType")).addClass("followUp");
                            $(args.get_item().get_cell("imgAssignToMeColumn")).addClass("followUp");
                            $(args.get_item().get_cell("manually_created_flag")).addClass("followUp");
                            $(args.get_item().get_cell("wf_task_txn_id")).addClass("followUp");
                        }
                        else {
                            $(args.get_item().get_cell("TaskDesc")).removeClass("followUp");
                            $(args.get_item().get_cell("TaskFollowupdate")).removeClass("followUp");
                            $(args.get_item().get_cell("ProcessCode")).removeClass("followUp");
                            $(args.get_item().get_cell("GrpName")).removeClass("followUp");
                            $(args.get_item().get_cell("HCName")).removeClass("followUp");
                            $(args.get_item().get_cell("ProvName")).removeClass("followUp");
                            $(args.get_item().get_cell("TrainerName")).removeClass("followUp");
                            $(args.get_item().get_cell("CarrierName")).removeClass("followUp");
                            $(args.get_item().get_cell("OwnerName")).removeClass("followUp");
                            $(args.get_item().get_cell("for_desc")).removeClass("followUp");
                            $(args.get_item().get_cell("state_code")).removeClass("followUp");
                            $(args.get_item().get_cell("EntityType")).removeClass("followUp");
                            $(args.get_item().get_cell("imgAssignToMeColumn")).removeClass("followUp");
                            $(args.get_item().get_cell("manually_created_flag")).removeClass("followUp");
                            $(args.get_item().get_cell("wf_task_txn_id")).removeClass("followUp");
                        }
                        var Row = sender.get_masterTableView().get_dataItems()[args.get_item().get_itemIndexHierarchical()]
                        sender.get_masterTableView().getCellByColumnUniqueName(Row, "TaskDesc").title = args.get_dataItem()["TaskDesc"];
                        sender.get_masterTableView().getCellByColumnUniqueName(Row, "TaskDesc").onclick = function () { lnkTaskDesc_OnClientClick(args.get_item().get_itemIndexHierarchical()) };
                        if (args.get_dataItem().OwnerName == $find("<%= rcbAssignUser.ClientID %>").get_text()) {
                            sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_item().get_itemIndexHierarchical()], "imgAssignToMeColumn").firstElementChild.style.display = "none";
                        }
                        else {
                            sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_item().get_itemIndexHierarchical()], "imgAssignToMeColumn").firstElementChild.style.display = "";
                        }
                        if (args.get_item().findElement("imgAssignToMe") != null) {
                            args.get_item().findElement("imgAssignToMe").setAttribute("RowIndex", args.get_item().get_itemIndexHierarchical());
                        }
                        var cbmnlCreFlagProc = args.get_item().findElement("cbmnlCreFlagProc");
                        if (args.get_item().get_dataItem().manually_created_flag == "Y")
                            cbmnlCreFlagProc.checked = true;
                        else
                            cbmnlCreFlagProc.checked = false;
                    }

                    function lnkTaskDesc_OnClientClick(item_index) {
                        $find('<%= ralpOnboardTxns.ClientID %>').show('<%= tblOnboardTxns.ClientID %>');
                        var rgOnboardTxn = $find("<%= rgOnboardTxn.ClientID %>").get_masterTableView();
                        rgOnboardTxn.clearSelectedItems();
                        rgOnboardTxn.get_dataItems()[item_index].set_selected(true);
                        $find("<%= rwOnboardTxns.ClientID %>").show();
                        BindTaskTxnDtls();
                        BindRelatedTask();
                    }

                    function lnkOnboardTxnF8Option_OnClientClick(sender, args) {
                        var rgOnboardTxn = $find("<%= rgOnboardTxn.ClientID %>");
                        var filterRow = $telerik.$(rgOnboardTxn.get_element()).find(".rgFilterRow");
                        var EntityType = $telerik.findElement(filterRow[0], "EntityType");
                        var ProcessCode = $telerik.findElement(filterRow[0], "ProcessCode");
                        var TaskDesc = $telerik.findElement(filterRow[0], "TaskDesc");
                        var OwnerName = $telerik.findElement(filterRow[0], "OwnerName");
                        var state_code = $telerik.findElement(filterRow[0], "state_code");
                        var TaskStartDate = $telerik.findElement(filterRow[0], "TaskStartDate");
                        var GrpName = $telerik.findElement(filterRow[0], "GrpName");
                        var HCName = $telerik.findElement(filterRow[0], "HCName");
                        var ProvName = $telerik.findElement(filterRow[0], "ProvName");
                        var TrainerName = $telerik.findElement(filterRow[0], "TrainerName");
                        var CarrierName = $telerik.findElement(filterRow[0], "CarrierName");
                        BindTxnOnboard();
                        return false;
                    }

                    function lnkOnboardClearFilter_OnClientClick(sender) {
                        clearFilterOnboardTxn();
                        return false;
                    }

                    function clearFilterOnboardTxn() {
                        var rgOnboardTxn = $find("<%= rgOnboardTxn.ClientID %>");
                        var filterRow = $telerik.$(rgOnboardTxn.get_element()).find(".rgFilterRow");
                        $telerik.findElement(filterRow[0], "TaskDesc").value = "";
                        $telerik.findElement(filterRow[0], "TaskFollowupdate").value = "";
                        $telerik.findElement(filterRow[0], "ProcessCode").value = "";
                        $telerik.findElement(filterRow[0], "GrpName").value = "";
                        $telerik.findElement(filterRow[0], "HCName").value = "";
                        $telerik.findElement(filterRow[0], "ProvName").value = "";
                        $telerik.findElement(filterRow[0], "TrainerName").value = "";
                        $telerik.findElement(filterRow[0], "CarrierName").value = "";
                        $telerik.findElement(filterRow[0], "OwnerName").value = "";
                        $telerik.findElement(filterRow[0], "state_code").value = "";
                        $telerik.findElement(filterRow[0], "EntityType").value = "";
                        $telerik.findControl(filterRow[0], "rcbManCreFlag").set_text("All");
                        $telerik.findElement(filterRow[0], "wf_task_txn_id").value = "";
                        rgOnboardTxn.get_masterTableView().get_filterExpressions().clear();
                        BindTxnOnboard();
                        return false;
                    }

                    function BindTxnOnboard() {
                        $find("<%= ralpOnboardTxns.ClientID %>").show("<%= tblOnboardTxns.ClientID %>");
                        var rgOnboardTxn = $find("<%= rgOnboardTxn.ClientID%>").get_masterTableView();
                        var showFutreFollowup = "";
                        var ProcessId = "";
                        var i;

                        if (showAjax == "NO")
                            $find("<%= ralpOnboardTxns.ClientID %>").show("<%= tblOnboardTxns.ClientID %>");

                        if (document.getElementById("<%= cbShowFollowUp.ClientID %>").checked == true)
                            showFutreFollowup = "Y";
                        else
                            showFutreFollowup = "N";

                        PageMethods.GetOnboardTxns($find("<%= rcbUsers.ClientID %>").get_value(),
                            ProcessId, $find("<%= rcbHdrGroup.ClientID %>").get_value(), showFutreFollowup,
                            rgOnboardTxn.get_currentPageIndex(), rgOnboardTxn.get_pageSize(),
                            rgOnboardTxn.get_sortExpressions().toString(),
                            rgOnboardTxn.get_filterExpressions().toList(), GetOnboardTxnsSuccess, GetOnboardTxnsFailure);
                        return false;
                    }

                    function GetOnboardTxnsSuccess(result) {
                        $find('<%= ralpOnboardTxns.ClientID %>').hide('<%= tblOnboardTxns.ClientID %>');
                        var rgOnboardTxn = $find("<%= rgOnboardTxn.ClientID%>").get_masterTableView();

                        if (result.length > 0) {
                            if (result[0].ErrMsg == "SUCCESS") {
                                rgOnboardTxn.set_virtualItemCount(result[0].RowCount);
                                rgOnboardTxn.set_dataSource(result);
                                rgOnboardTxn.dataBind();
                                rgOnboardTxn.clearSelectedItems();
                                rgOnboardTxn_OnGridCreated($find("<%= rgOnboardTxn.ClientID%>"), '');
                                //if (rgOnboardTxn.get_selectedItems().length == 0)
                                //    rgOnboardTxn.selectItem(rgOnboardTxn.get_dataItems()[0].get_element());
                            }
                            else {
                                $find('<%= ralpOnboardTxns.ClientID %>').hide('<%= tblOnboardTxns.ClientID %>');
                                alert(result[0].ErrMsg);
                                return false;
                            }
                        }
                        else {
                            BindEmptyOnboardTxn();
                        }
                        $find('<%= ralpOnboardTxns.ClientID %>').hide('<%= tblOnboardTxns.ClientID %>');
                        document.getElementById("<%= hfHdrGrpId.ClientID %>").value = $find("<%= rcbHdrGroup.ClientID %>").get_value();
                        document.getElementById("<%= hfHdrUserId.ClientID %>").value = $find("<%= rcbUsers.ClientID %>").get_value();
                    }

                    function GetOnboardTxnsFailure(result) {
                        $find('<%= ralpOnboardTxns.ClientID %>').hide('<%= tblOnboardTxns.ClientID %>');
                        alert(result.get_message());
                    }

                    function BindEmptyOnboardTxn() {
                        var rgOnboardTxn = $find("<%= rgOnboardTxn.ClientID%>").get_masterTableView();
                        rgOnboardTxn.clearSelectedItems();
                        rgOnboardTxn.set_virtualItemCount(0);
                        rgOnboardTxn.set_dataSource(new Array());
                        rgOnboardTxn.dataBind();
                        rgOnboardTxn_OnGridCreated($find("<%= rgOnboardTxn.ClientID %>"), '');
                        document.getElementById("<%= hfHdrGrpId.ClientID %>").value = "";
                    }


                    // Radwindow Start

                    function rwOnboardTxns_OnClientBeforeShow(sender, args) {
                        ResizeOnboardWindow();
                    }

                    function rwOnboardTxns_OnClientShow(sender, args) {
                        var rgOnboardTxn = $find("<%= rgOnboardTxn.ClientID %>").get_masterTableView();

                        var EntityType = rgOnboardTxn.get_selectedItems()[0].getDataKeyValue("EntityType");
                        var ProcessCode = rgOnboardTxn.get_selectedItems()[0].getDataKeyValue("ProcessCode");
                        var ProcessDesc = rgOnboardTxn.get_selectedItems()[0].getDataKeyValue("ProcessDesc");
                        var TaskCode = rgOnboardTxn.get_selectedItems()[0].getDataKeyValue("TaskCode");
                        var TaskDesc = rgOnboardTxn.get_selectedItems()[0].getDataKeyValue("TaskDesc");
                        var OwnerName = rgOnboardTxn.get_selectedItems()[0].getDataKeyValue("OwnerName");
                        var TaskStartDate = rgOnboardTxn.get_selectedItems()[0].getDataKeyValue("TaskStartDate");
                        var GrpName = rgOnboardTxn.get_selectedItems()[0].getDataKeyValue("GrpName");
                        var HCName = rgOnboardTxn.get_selectedItems()[0].getDataKeyValue("HCName");
                        var ProvName = rgOnboardTxn.get_selectedItems()[0].getDataKeyValue("ProvName");
                        var TrainerName = rgOnboardTxn.get_selectedItems()[0].getDataKeyValue("TrainerName");
                        var CarrierName = rgOnboardTxn.get_selectedItems()[0].getDataKeyValue("CarrierName");
                        var TaskFollowupDate = rgOnboardTxn.get_selectedItems()[0].getDataKeyValue("TaskFollowupdate");
                        var StateCode = rgOnboardTxn.get_selectedItems()[0].getDataKeyValue("state_code");
                        var state_condition = rgOnboardTxn.get_selectedItems()[0].getDataKeyValue("state_condition");
                        var manualCreated = rgOnboardTxn.get_selectedItems()[0].getDataKeyValue("manually_created_flag");
                        var rfvMandateNotes = document.getElementById($find("<%= rtbNotes.ClientID%>").get_id().replace("rtbNotes", "rfvMandateNotes"));

                        document.getElementById("<%= hfwfTaskTxnId.ClientID %>").value = rgOnboardTxn.get_selectedItems()[0].getDataKeyValue("wf_task_txn_id");
                        ValidatorEnable(rfvMandateNotes, false);
                        document.getElementById("<%= imgHelpText.ClientID %>").style.display = "";
                        $find("<%= rdpfollowupDate.ClientID %>").set_enabled(false);
                        $find("<%= rwOnboardTxns.ClientID %>").set_title(" Process: " + ProcessCode + " / Task: " + TaskCode + " / Followup Date: " + TaskFollowupDate);
                        $find("<%= rtbValProcess.ClientID %>").set_value(ProcessDesc);
                        $find("<%= rtbSchool.ClientID %>").set_value(GrpName);
                        $find("<%= rtbValEntity.ClientID %>").set_value(EntityType);
                        $find("<%= rtbOwner.ClientID %>").set_value(OwnerName);
                        $find("<%= rtbStartDate.ClientID %>").set_value(TaskStartDate);
                        $find("<%= rtbValProcess.ClientID %>")._textBoxElement.title = ProcessDesc;
                        $find("<%= rtbState.ClientID %>").set_value(StateCode);
                        $find("<%= rtbApplicableFor.ClientID %>").set_value(state_condition);
                        $find("<%= rtbValTask.ClientID %>").set_value(TaskDesc);
                        $find("<%= rtbValTask.ClientID %>")._textBoxElement.title = TaskDesc;
                        if (manualCreated == "Y")
                            document.getElementById("<%= cbManualCreated.ClientID %>").checked = true;
                        else
                            document.getElementById("<%= cbManualCreated.ClientID %>").checked = false;
                        if (HCName != " ") {
                            $find("<%= rtbValHCName.ClientID %>").set_value(HCName);
                        }

                        if (EntityType == "PROVIDER" || EntityType == "PROV_FACILITY") {
                            document.getElementById("<%= lblrwProvider.ClientID%>").innerHTML = "Provider: ";
                            $find("<%= rtbValProvider.ClientID %>").set_value(ProvName);
                        }
                        if (EntityType == "TRAINER" || EntityType == "TRAINER_FACILITY") {
                            document.getElementById("<%= lblrwProvider.ClientID%>").innerHTML = "Trainer: ";
                            $find("<%= rtbValProvider.ClientID %>").set_value(TrainerName);
                        }

                        $find("<%= rtbValCarrier.ClientID %>").set_value(CarrierName);

                        if (EntityType == "PROVIDER") {
                            document.getElementById("<%= ibProviderInfo.ClientID %>").style.display = "none";
                            document.getElementById("<%= ibFacilityInfo.ClientID %>").style.display = "none";
                            document.getElementById("<%= ibTrainerInfo.ClientID %>").style.display = "none";
                            $find("<%= rtbValProvider.ClientID %>")._textBoxElement.style.width = "320px";
                            $find("<%= rtbValHCName.ClientID %>")._textBoxElement.style.width = "320px";
                        }
                        else if (EntityType == "FACILITY") {
                            document.getElementById("<%= ibProviderInfo.ClientID %>").style.display = "none";
                            document.getElementById("<%= ibFacilityInfo.ClientID %>").style.display = "";
                            document.getElementById("<%= ibTrainerInfo.ClientID %>").style.display = "none";
                            $find("<%= rtbValProvider.ClientID %>")._textBoxElement.style.width = "320px";
                            $find("<%= rtbValHCName.ClientID %>")._textBoxElement.style.width = "300px";
                        }
                        else if (EntityType == "TRAINER") {
                            document.getElementById("<%= ibFacilityInfo.ClientID %>").style.display = "none";
                            document.getElementById("<%= ibTrainerInfo.ClientID %>").style.display = "none";
                            document.getElementById("<%= ibProviderInfo.ClientID %>").style.display = "none";
                            $find("<%= rtbValProvider.ClientID %>")._textBoxElement.style.width = "320px";
                            $find("<%= rtbValHCName.ClientID %>")._textBoxElement.style.width = "320px";
                        }
                        else if (EntityType == "PROV_FACILITY") {
                            document.getElementById("<%= ibProviderInfo.ClientID %>").style.display = "";
                            document.getElementById("<%= ibFacilityInfo.ClientID %>").style.display = "";
                            document.getElementById("<%= ibTrainerInfo.ClientID %>").style.display = "none";
                            $find("<%= rtbValProvider.ClientID %>")._textBoxElement.style.width = "300px";
                            $find("<%= rtbValHCName.ClientID %>")._textBoxElement.style.width = "300px";
                        }
                        else if (EntityType == "TRAINER_FACILITY") {
                            document.getElementById("<%= ibProviderInfo.ClientID %>").style.display = "none";
                            document.getElementById("<%= ibFacilityInfo.ClientID %>").style.display = "";
                            document.getElementById("<%= ibTrainerInfo.ClientID %>").style.display = "";
                            $find("<%= rtbValProvider.ClientID %>")._textBoxElement.style.width = "300px";
                            $find("<%= rtbValHCName.ClientID %>")._textBoxElement.style.width = "300px";
                        }
                        else {
                            document.getElementById("<%= ibProviderInfo.ClientID %>").style.display = "none";
                            document.getElementById("<%= ibFacilityInfo.ClientID %>").style.display = "none";
                            document.getElementById("<%= ibTrainerInfo.ClientID %>").style.display = "none";
                            $find("<%= rtbValProvider.ClientID %>")._textBoxElement.style.width = "320px";
                            $find("<%= rtbValHCName.ClientID %>")._textBoxElement.style.width = "320px";
                        }
                        document.getElementById("<%= lblTitlenxtProcess.ClientID %>").innerHTML = "Next Process:";
                        $find('<%= ralpOnboardTxns.ClientID %>').hide('<%= tblOnboardTxns.ClientID %>');
                        BindEmptyListOfAttach();
                        BindEmptyAttachDocument();
                    }

                    function ResizeOnboardWindow() {
                        if (typeof (window.innerWidth) == 'number') {
                            //Non-IE                  
                            browserWinHeight = window.innerHeight;
                            browserWinWidth = window.innerWidth;
                        } else if (document.documentElement && (document.documentElement.clientWidth || document.documentElement.clientHeight)) {
                            //IE 6+ in 'standards compliant mode'                   
                            browserWinHeight = document.documentElement.clientHeight;
                            browserWinWidth = document.documentElement.clientWidth;
                        } else if (document.body && (document.body.clientWidth || document.body.clientHeight)) {
                            //IE 4 compatible                  
                            browserWinHeight = document.body.clientHeight;
                            browserWinWidth = document.body.clientWidth;
                        }

                        $find("<%= rwOnboardTxns.ClientID%>").set_width(browserWinWidth - 5);
                        $find("<%= rwOnboardTxns.ClientID%>").set_height(browserWinHeight - 5);
                    }

                    function rwOnboardTxns_OnClientClose(sender, args) {
                        $find("<%= rwOnboardTxns.ClientID %>").close();
                        BindTxnOnboard();
                        $find("<%= rtbResponse.ClientId %>").set_value("");
                        $find("<%= rdpfollowupDate.ClientID %>").set_selectedDate(null);
                        $find("<%= rtbNxtOnboardTask.ClientID %>").set_value("");
                        $find("<%= rtbNotes.ClientId %>").set_value("");
                        $find("<%= rtbNetworkStatus.ClientID %>").set_value("");
                        $find("<%= rtbReportDesc.ClientID %>").set_value("");
                        document.getElementById("<%= hfResponseId.ClientID %>").value = "";
                        BindEmptyListOfAttach();
                        ClearBatchEditingChanges($find("<%= rgAttachDocument.ClientID %>"));
                        document.getElementById("<%= hfTxnDtlAttDoc.ClientID  %>").value = "";
                        BindEmptyAttachDocument();
                    }

                    function ibFindResponse_OnClientClick(sender) {
                        $find("<%= rwResponseDtls.ClientID %>").show();
                        $find("<%= rwResponseDtls.ClientID %>").set_title("Response for Task: " + $find("<%= rgOnboardTxn.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("TaskDesc"));
                        BindResponse();
                        return false;
                    }

                    function validateRadUpload(source, e) {
                        e.IsValid = false;
                        var ruAttachment = source.id.split("cvAttachment")[0] + "ruAttachment";
                        var upload = $find(ruAttachment);
                        e.IsValid = upload.getUploadedFiles().length != 0;
                    }

                    function ruAttachment_OnClientFileUploadFailed(sender, args) {
                        alert("Problem while uploading. Please contact Administrator");
                    }

                    function rcbAttDocType_OnClientTextChange(sender, args) {
                        if (sender.get_value() == "") {
                            $find(sender.get_id().replace("rcbAttDocType", "rtbDesc")).set_value("");
                        }
                    }

                    function rcbAttDocType_OnClientItemsRequesting(sender, args) {
                        args.get_context()["matchStr"] = sender.get_text();
                    }

                    function rcbAttDocType_OnClientItemsRequested(sender, args) {
                        if (sender.get_items().get_count() != 0) {
                            if (sender.get_items().getItem(0).get_text() != "Error" && sender.get_items().getItem(0).get_text() != "Session Expired") {
                                var item = sender.findItemByValue(sender.get_items().getItem(0).get_value());
                                if (item != null) {
                                }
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

                    function rcbAttDocType_OnClientSelectedIndexChanged(sender, args) {
                        var rcbAttDocType = sender.get_id();
                        if (sender.get_value() != "") {
                            $find(sender.get_id().replace("rcbAttDocType", "rtbDesc")).set_value(sender.get_selectedItem().get_attributes().getAttribute("description"));
                        }
                        else {
                            $find(sender.get_id().replace("rcbAttDocType", "rtbDesc")).set_value("");
                        }
                    }

                    // rgTaskTxnDtls

                    function rgTaskTxnDtls_GridCreated(sender, args) {
                        if ($find("<%= rgTaskTxnDtls.ClientID %>") != null) {
                            var rgTaskTxnDtls = $find("<%= rgTaskTxnDtls.ClientID %>");
                            var scrollArea = rgTaskTxnDtls.GridDataDiv;
                            var provdecidedHt = browserWinHeight * 0.12;
                            if (provdecidedHt < 50)
                                provdecidedHt = 50;

                            if (scrollArea != null) {
                                var dataHeight = rgTaskTxnDtls.get_masterTableView().get_element().clientHeight;
                                if (provdecidedHt > dataHeight) {
                                    scrollArea.style.height = dataHeight + 17 + "px";
                                    rgTaskTxnDtls.GridHeaderDiv.style.marginRight = "0px";
                                    rgTaskTxnDtls.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                                }
                                else {
                                    scrollArea.style.height = provdecidedHt + "px";
                                    rgTaskTxnDtls.GridHeaderDiv.style.marginRight = "17px";
                                    rgTaskTxnDtls.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                                }
                            }
                        }
                    }

                    function rgTaskTxnDtls_OnCommand(sender, args) {
                        args.set_cancel(true);
                    }

                    function rgTaskTxnDtls_OnRowDataBound(sender, args) {
                        if (args.get_item().findElement("ibTaskDtlAttment") != null) {
                            args.get_item().findElement("ibTaskDtlAttment").setAttribute("RowIndex", args.get_item().get_itemIndexHierarchical());
                        }
                        var ibTaskDtlAttment;
                        var Row = sender.get_masterTableView().get_dataItems()[args.get_item().get_itemIndexHierarchical()]
                        ibTaskDtlAttment = sender.get_masterTableView().getCellByColumnUniqueName(Row, "imgRelatedTaskAttment");

                        if (args.get_dataItem().att_id != null)
                            ibTaskDtlAttment.style.backgroundColor = "#FFB6C1";
                        else
                            ibTaskDtlAttment.style.backgroundColor = "";

                        var cbdetmnlCreFlag = args.get_item().findElement("cbdetmnlCreFlag");
                        if (args.get_item().get_dataItem().dtl_manual_create_flag == "Y")
                            cbdetmnlCreFlag.checked = true;
                        else
                            cbdetmnlCreFlag.checked = false;
                    }

                    function ibTaskDtlAttment_OnClientClick(sender) {
                        var rgTaskTxnDtls = $find("<%= rgTaskTxnDtls.ClientID %>");
                        var rowindex = sender.getAttribute("RowIndex");
                        $find("<% =rgTaskTxnDtls.ClientID %>").clearSelectedItems();
                        rgTaskTxnDtls.get_masterTableView().get_dataItems()[rowindex].set_selected(true);
                        var TaskTxnDtlId = rgTaskTxnDtls.get_masterTableView().get_selectedItems()[0].getDataKeyValue("wf_task_txn_dtl_id");
                        document.getElementById("<%= ucClientAttachments.ClientID %>" + "_hfCurrentContextAttchmtId").value = " WF_TASK_TXN_DTL_ID"
                        document.getElementById("<%= ucClientAttachments.ClientID %>" + "_hfWfTaskTxnDtlId").value = TaskTxnDtlId;
                        document.getElementById("<%= ucClientAttachments.ClientID %>" + "_hfShowHierarchy").value = "N";
                        document.getElementById("<%= ucClientAttachments.ClientID %>" + "_rwAttachment_C_rgAttachment_ctl00_ctl02_ctl00_AddNewRecordButton").style.display = "none";
                        document.getElementById("<%= ucClientAttachments.ClientID %>" + "_rwAttachment_C_rgAttachment_ctl00_ctl02_ctl00_InitInsertButton").style.display = "none";
                        $find("<%= ucClientAttachments.ClientID %>" + "_rwAttachment_C_rgAttachment").get_masterTableView().hideColumn(3);
                        $find("<%= ucClientAttachments.ClientID %>" + "_rwAttachment_C_rgAttachment").get_masterTableView().hideColumn(9);
                        document.getElementById("<%= ucClientAttachments.ClientID %>" + "_rwAttachment_C_hfAttWndTitle").value = "Attachment for Task: " + rgTaskTxnDtls.get_masterTableView().get_selectedItems()[0].getDataKeyValue("task_desc");
                        $find("<%= ucClientAttachments.ClientID %>_rwAttachment").show();
                        GetBindAttachments();
                        return false;
                    }

                    function BindTaskTxnDtls() {
                        $find('<%= ralpOnboardTxns.ClientID %>').show('<%= tblrwTaskDtls.ClientID %>');
                        var TaskTxnId = $find("<%= rgOnboardTxn.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("wf_task_txn_id");
                        PageMethods.GetTaskTxnDtls(TaskTxnId, GetTaskTxnDtlsSuccess, GetTaskTxnDtlsFailure);
                        return false;
                    }

                    function GetTaskTxnDtlsSuccess(result) {
                        var rgTaskTxnDtls = $find("<%= rgTaskTxnDtls.ClientID%>").get_masterTableView();

                        if (result.length > 0) {
                            if (result[0].ErrMsg == "SUCCESS") {
                                rgTaskTxnDtls.set_virtualItemCount(result[0].RowCount);
                                rgTaskTxnDtls.set_dataSource(result);
                                rgTaskTxnDtls.clearSelectedItems();
                                rgTaskTxnDtls.dataBind();
                                rgTaskTxnDtls_GridCreated($find("<%= rgTaskTxnDtls.ClientID %>"), '');
                                if (rgTaskTxnDtls.get_selectedItems().length == 0)
                                    rgTaskTxnDtls.selectItem(rgTaskTxnDtls.get_dataItems()[0].get_element());
                            }
                            else {
                                $find('<%= ralpOnboardTxns.ClientID %>').hide('<%= tblrwTaskDtls.ClientID %>');
                                alert(result[0].ErrMsg);
                            }
                        }
                        else {
                            BindEmptyTaskTxnDtls();
                            return false;
                        }
                    }

                    function GetTaskTxnDtlsFailure(result) {
                        $find('<%= ralpOnboardTxns.ClientID %>').hide('<%= tblrwTaskDtls.ClientID %>');
                        alert(result.get_message());
                    }

                    function BindEmptyTaskTxnDtls() {
                        var rgTaskTxnDtls = $find("<%= rgTaskTxnDtls.ClientID%>").get_masterTableView();
                        rgTaskTxnDtls.clearSelectedItems();
                        rgTaskTxnDtls.set_virtualItemCount(0);
                        rgTaskTxnDtls.set_dataSource(new Array());
                        rgTaskTxnDtls.dataBind();
                        rgTaskTxnDtls_GridCreated($find("<%= rgTaskTxnDtls.ClientID %>"), '');
                    }

                    function rbTxnSave_OnClientClicking(sender, args) {
                        var rfvMandateNotes = document.getElementById($find("<%= rtbNotes.ClientID%>").get_id().replace("rtbNotes", "rfvMandateNotes"));
                        ValidatorEnable(rfvMandateNotes, false);
                        if ((document.getElementById("<%= hfResponseId.ClientID %>").value == "") && ($find("<%= rtbNotes.ClientID  %>").get_value() == "")) {
                            ValidatorEnable(rfvMandateNotes, true);
                            alert("Please select Response");
                            args.set_cancel(true);
                            return false;
                        }
                        if (document.getElementById("<%= hfResponseId.ClientID %>").value == "") {
                            alert("Please select Response");
                            args.set_cancel(true);
                            return false;
                        }
                        if ($find("<%= rtbNotes.ClientID  %>").get_value() == "") {
                            ValidatorEnable(rfvMandateNotes, true);
                            args.set_cancel(true);
                            return false;
                        }
                    }

                    function rbTxnSave_OnClientClicked(sender, args) {
                        $find('<%= ralpOnboardTxns.ClientID %>').show('<%= tblrwTaskDtls.ClientID %>');
                        FormAttachDocumentXML();
                        document.getElementById("<%= hfTxnDtlAttDoc.ClientID  %>").value = "<Txn_Att_Dtls>" + AttachDocXML + "</Txn_Att_Dtls>";
                        var followupDate = "";
                        if ($find("<%= rdpfollowupDate.ClientID %>").get_selectedDate() != null)
                            followupDate = $find("<%= rdpfollowupDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                        PageMethods.SaveWfTaskTxnDtl(document.getElementById("<%= hfwfTaskTxnId.ClientID %>").value, document.getElementById("<%= hfResponseId.ClientID %>").value, followupDate,
                            $find("<%= rtbNotes.ClientID %>").get_value(), document.getElementById("<%= hfTxnDtlAttDoc.ClientID  %>").value,
                            $find("<%= rtbNetworkStatus.ClientID %>").get_value(), SaveWfTaskTxnDtlSuccess, SaveWfTaskTxnDtlFailure);
                    }

                    function SaveWfTaskTxnDtlSuccess(result) {
                        if (result == "SUCCESS") {
                            $find('<%= ralpOnboardTxns.ClientID %>').hide('<%= tblrwTaskDtls.ClientID %>');
                            ClearBatchEditingChanges($find("<%= rgAttachDocument.ClientID %>"));
                            $find("<%= rwOnboardTxns.ClientID %>").close();
                            document.getElementById("<%= hfResponseId.ClientID %>").value = "";
                            document.getElementById("<%= hfUsrPostbackFlag.ClientID %>").value = "Y";
                            $find("<%= rcbUsers.ClientID %>").requestItems();
                        }
                        else {
                            $find('<%= ralpOnboardTxns.ClientID %>').hide('<%= tblrwTaskDtls.ClientID %>');
                            alert(result.split("|")[1]);
                        }
                    }

                    function SaveWfTaskTxnDtlFailure(result) {
                        $find('<%= ralpOnboardTxns.ClientID %>').hide('<%= tblrwTaskDtls.ClientID %>');
                        alert(result.get_message());
                    }

                    function rbClearAll_OnClientClicked(sender, args) {
                        $find("<%= rtbResponse.ClientID %>").set_value("");
                        $find("<%= rdpfollowupDate.ClientID %>").set_selectedDate(null);
                        $find("<%= rdpfollowupDate.ClientID %>").set_enabled(false);
                        $find("<%= rtbNxtOnboardTask.ClientID %>").set_value("");
                        $find("<%= rtbNotes.ClientID %>").set_value("");
                        $find("<%= rtbNetworkStatus.ClientID %>").set_value("");
                        $find("<%= rtbReportDesc.ClientID %>").set_value("");
                        document.getElementById("<%= hfResponseId.ClientID %>").value = "";
                        BindEmptyListOfAttach();
                        ClearBatchEditingChanges($find("<%= rgAttachDocument.ClientID %>"));
                        document.getElementById("<%= hfTxnDtlAttDoc.ClientID  %>").value = "";
                        BindEmptyAttachDocument();
                    }

                    function rbClose_OnClientClicked(sender, args) {
                        $find("<%= rwOnboardTxns.ClientID %>").close();
                        //Clear all values
                        $find("<%= rtbValEntity.ClientID %>").set_value("");
                        $find("<%= rtbOwner.ClientID %>").set_value("");
                        $find("<%= rtbSchool.ClientID %>").set_value("");
                        $find("<%= rtbStartDate.ClientID %>").set_value(null);
                        $find("<%= rtbValProcess.ClientID %>").set_value("");
                        $find("<%= rtbValHCName.ClientID %>").set_value("");
                        $find("<%= rtbValProvider.ClientID %>").set_value("");
                        $find("<%= rtbValCarrier.ClientID %>").set_value("");
                        $find("<%= rtbNotes.ClientID %>").set_value("");
                        $find("<%= rtbNxtOnboardTask.ClientID %>").set_value("");
                        $find("<%= rdpfollowupDate.ClientID %>").set_selectedDate(null);
                        $find("<%= rtbResponse.ClientID %>").set_value("");
                        $find("<%= rtbNetworkStatus.ClientID %>").set_value("");
                        $find("<%= rtbValTask.ClientID %>").set_value("");
                        $find("<%= rtbReportDesc.ClientID %>").set_value("");
                    }

                    // rgRelatedTask

                    function rgRelatedTask_OnGridCreated(sender, args) {
                        if ($find("<%= rgRelatedTask.ClientID %>") != null) {
                            var rgRelatedTask = $find("<%= rgRelatedTask.ClientID %>");
                            var scrollArea = rgRelatedTask.GridDataDiv;
                            var provdecidedHt = browserWinHeight * 0.12;
                            if (provdecidedHt < 50)
                                provdecidedHt = 50;

                            if (scrollArea != null) {
                                var dataHeight = rgRelatedTask.get_masterTableView().get_element().clientHeight;
                                if (provdecidedHt > dataHeight) {
                                    scrollArea.style.height = dataHeight + 17 + "px";
                                    rgRelatedTask.GridHeaderDiv.style.marginRight = "0px";
                                    rgRelatedTask.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                                }
                                else {
                                    scrollArea.style.height = provdecidedHt + "px";
                                    rgRelatedTask.GridHeaderDiv.style.marginRight = "17px";
                                    rgRelatedTask.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                                }
                            }
                        }
                    }

                    function rgRelatedTask_OnCommand(sender, args) {
                        args.set_cancel(true);
                    }

                    function rgRelatedTask_OnRowDataBound(sender, args) {
                        if (args.get_item().findElement("imgResponse") != null) {
                            args.get_item().findElement("imgResponse").setAttribute("RowIndex", args.get_item().get_itemIndexHierarchical());
                        }
                    }

                    function BindRelatedTask() {
                        var rgRelatedTask = $find("<%= rgRelatedTask.ClientID%>").get_masterTableView();
                        var TaskTxnId = $find("<%= rgOnboardTxn.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("wf_task_txn_id");
                        var ProcTxnId = $find("<%= rgOnboardTxn.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("wf_proc_txn_id");
                        PageMethods.GetRelatedTask(ProcTxnId, TaskTxnId, GetRelatedTaskSuccess, GetRelatedTaskFailure);
                        return false;
                    }

                    function GetRelatedTaskSuccess(result) {
                        var rgRelatedTask = $find("<%= rgRelatedTask.ClientID %>").get_masterTableView();
                        if (result.length > 0) {
                            if (result[0].ErrMsg == "SUCCESS") {
                                rgRelatedTask.set_dataSource(result);
                                rgRelatedTask.clearSelectedItems();
                                rgRelatedTask.dataBind();
                                rgRelatedTask_OnGridCreated($find("<%= rgRelatedTask.ClientID %>"), '');
                                if (rgRelatedTask.get_selectedItems().length == 0)
                                    rgRelatedTask.selectItem(rgRelatedTask.get_dataItems()[0].get_element());
                            }
                            else {
                                $find('<%= ralpOnboardTxns.ClientID %>').hide('<%= tblrwTaskDtls.ClientID %>');
                                alert(result[0].ErrMsg);
                            }
                        }
                        else {
                            $find('<%= ralpOnboardTxns.ClientID %>').hide('<%= tblrwTaskDtls.ClientID %>');
                            BindEmptyRelatedTask();
                            return false;
                        }
                        $find('<%= ralpOnboardTxns.ClientID %>').hide('<%= tblrwTaskDtls.ClientID %>');
                    }

                    function GetRelatedTaskFailure(result) {
                        alert(result.get_message());
                    }

                    function BindEmptyRelatedTask(sender, args) {
                        var rgRelatedTask = $find("<%= rgRelatedTask.ClientID %>").get_masterTableView();
                        rgRelatedTask.set_dataSource(new Array());
                        rgRelatedTask.dataBind();
                        rgRelatedTask_OnGridCreated($find("<%= rgRelatedTask.ClientID%>"), '');
                        $find("<%= ralpOnboardTxns.ClientID%>").hide("<%= tblOnboardTxns.ClientID%>");
                    }

                    function imgResponse_OnClientClick(sender) {
                        $find("<%= rwHistory.ClientID %>").show();
                        var rgRelatedTask = $find("<%= rgRelatedTask.ClientID %>");
                        var rowindex = sender.getAttribute("RowIndex");
                        $find("<% =rgRelatedTask.ClientID %>").clearSelectedItems();
                        rgRelatedTask.get_masterTableView().get_dataItems()[rowindex].set_selected(true);
                        $find("<%= rwHistory.ClientID %>").set_title(" Task " + " History for " + $find("<%= rgRelatedTask.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("task_desc"));
                        var TaskTxnId = $find("<%= rgRelatedTask.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("wf_task_txn_id");
                        $find("<%= ralpOnboardTxns.ClientID%>").show("<%= tblHistory.ClientID%>");
                        PageMethods.GetTaskTxnDtls(TaskTxnId, GetHistoryTaskTxnDtlsSuccess, GetHistoryTaskTxnDtlsFailure);
                        return false;
                    }

                    function GetHistoryTaskTxnDtlsSuccess(result) {
                        var rgTaskHistory = $find("<%= rgTaskHistory.ClientID%>").get_masterTableView();
                        if (result.length > 0) {
                            if (result[0].ErrMsg == "SUCCESS") {
                                rgTaskHistory.set_virtualItemCount(result[0].RowCount);
                                rgTaskHistory.set_dataSource(result);
                                rgTaskHistory.clearSelectedItems();
                                rgTaskHistory.dataBind();
                                rgTaskHistory_GridCreated($find("<%= rgTaskHistory.ClientID %>"), '');
                                if (rgTaskHistory.get_selectedItems().length == 0)
                                    rgTaskHistory.selectItem(rgTaskHistory.get_dataItems()[0].get_element());
                            }
                            else {
                                $find("<%= ralpOnboardTxns.ClientID%>").hide("<%= tblHistory.ClientID%>");
                                alert(result[0].ErrMsg);
                            }
                        }
                        else {
                            BindHistoryEmptyTaskTxnDtls();
                            $find("<%= ralpOnboardTxns.ClientID%>").hide("<%= tblHistory.ClientID%>");
                            return false;
                        }
                        $find("<%= rwHistory.ClientID %>").set_height(document.getElementById("<%= tblHistory.ClientID %>").clientHeight + 70 + "px");
                        $find("<%= ralpOnboardTxns.ClientID%>").hide("<%= tblHistory.ClientID%>");
                    }

                    function GetHistoryTaskTxnDtlsFailure(result) {
                        $find("<%= ralpOnboardTxns.ClientID%>").hide("<%= tblHistory.ClientID%>");
                        alert(result.get_message());
                    }

                    function BindHistoryEmptyTaskTxnDtls() {
                        var rgTaskHistory = $find("<%= rgTaskHistory.ClientID %>").get_masterTableView();
                        rgTaskHistory.set_dataSource(new Array());
                        rgTaskHistory.dataBind();
                        rgTaskHistory_GridCreated($find("<%= rgTaskHistory.ClientID%>"), '');
                        $find("<%= ralpOnboardTxns.ClientID%>").hide("<%= tblHistory.ClientID%>");
                    }

                    function imgHelpText_OnClientClick(sender, args) {
                        $find("<%= rwNotes.ClientID %>").show();
                        if ($find("<%= rtbResponse.ClientID %>").get_value() != "")
                            $find("<%= rwNotes.ClientID %>").set_title("Help Text for Response: " + $find("<%= rtbResponse.ClientID %>").get_value());
                        else
                            $find("<%= rwNotes.ClientID %>").set_title("Help Text");
                        return false;
                    }

                    function rbNotesClose_OnClientClicked(sender, args) {
                        $find("<%= rwNotes.ClientID %>").close();
                        $find("<%= rtbResponseNotes.ClientID %>").set_value("");
                        return false;
                    }

                    // rgTaskHistory

                    function rgTaskHistory_GridCreated(sender, args) {
                        if ($find("<%= rgTaskHistory.ClientID %>") != null) {
                            var rgTaskHistory = $find("<%= rgTaskHistory.ClientID %>");
                            var scrollArea = rgTaskHistory.GridDataDiv;
                            var provdecidedHt = browserWinHeight * 0.18;
                            if (provdecidedHt < 50)
                                provdecidedHt = 50;

                            if (scrollArea != null) {
                                var dataHeight = rgTaskHistory.get_masterTableView().get_element().clientHeight;
                                if (provdecidedHt > dataHeight) {
                                    scrollArea.style.height = dataHeight + 17 + "px";
                                    rgTaskHistory.GridHeaderDiv.style.marginRight = "0px";
                                    rgTaskHistory.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                                }
                                else {
                                    scrollArea.style.height = provdecidedHt + "px";
                                    rgTaskHistory.GridHeaderDiv.style.marginRight = "17px";
                                    rgTaskHistory.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                                }
                            }
                        }
                    }

                    function rgTaskHistory_OnCommand(sender, args) {
                        args.set_cancel(true);
                    }

                    function rgTaskHistory_OnRowDataBound(sender, args) {
                        if (args.get_item().findElement("ibHisTaskDtlAttment") != null) {
                            args.get_item().findElement("ibHisTaskDtlAttment").setAttribute("RowIndex", args.get_item().get_itemIndexHierarchical());
                        }

                        var ibHisTaskDtlAttment;
                        var Row = sender.get_masterTableView().get_dataItems()[args.get_item().get_itemIndexHierarchical()]
                        ibHisTaskDtlAttment = sender.get_masterTableView().getCellByColumnUniqueName(Row, "imgHistoryTaskAttment");

                        if (args.get_dataItem().att_id != null)
                            ibHisTaskDtlAttment.style.backgroundColor = "#FFB6C1";
                        else
                            ibHisTaskDtlAttment.style.backgroundColor = "";

                        var cbtaskhisdetmnlCreFlag = args.get_item().findElement("cbtaskhisdetmnlCreFlag");
                        if (args.get_item().get_dataItem().dtl_manual_create_flag == "Y")
                            cbtaskhisdetmnlCreFlag.checked = true;
                        else
                            cbtaskhisdetmnlCreFlag.checked = false;
                    }

                    function ibHisTaskDtlAttment_OnClientClick(sender) {
                        var rgTaskHistory = $find("<%= rgTaskHistory.ClientID %>");
                        var rowindex = sender.getAttribute("RowIndex");
                        $find("<% =rgTaskHistory.ClientID %>").clearSelectedItems();
                        rgTaskHistory.get_masterTableView().get_dataItems()[rowindex].set_selected(true);
                        var TaskTxnDtlId = rgTaskHistory.get_masterTableView().get_selectedItems()[0].getDataKeyValue("wf_task_txn_dtl_id");
                        document.getElementById("<%= ucClientAttachments.ClientID %>" + "_hfCurrentContextAttchmtId").value = " WF_TASK_TXN_DTL_ID"
                        document.getElementById("<%= ucClientAttachments.ClientID %>" + "_hfWfTaskTxnDtlId").value = TaskTxnDtlId;
                        document.getElementById("<%= ucClientAttachments.ClientID %>" + "_hfShowHierarchy").value = "N";
                        document.getElementById("<%= ucClientAttachments.ClientID %>" + "_rwAttachment_C_rgAttachment_ctl00_ctl02_ctl00_AddNewRecordButton").style.display = "none";
                        document.getElementById("<%= ucClientAttachments.ClientID %>" + "_rwAttachment_C_rgAttachment_ctl00_ctl02_ctl00_InitInsertButton").style.display = "none";
                        $find("<%= ucClientAttachments.ClientID %>" + "_rwAttachment_C_rgAttachment").get_masterTableView().hideColumn(3);
                        $find("<%= ucClientAttachments.ClientID %>" + "_rwAttachment_C_rgAttachment").get_masterTableView().hideColumn(9);
                        document.getElementById("<%= ucClientAttachments.ClientID %>" + "_rwAttachment_C_hfAttWndTitle").value = "Attachment for Task: " + rgTaskHistory.get_masterTableView().get_selectedItems()[0].getDataKeyValue("task_desc");
                        $find("<%= ucClientAttachments.ClientID %>_rwAttachment").show();
                        GetBindAttachments();
                        return false;
                    }

                    function rgResponseDtls_OnGridCreated(sender, args) {
                        var browserWinHeight = document.body.clientHeight;
                        var rgResponseDtls = $find("<%= rgResponseDtls.ClientID %>");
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
                        var scrollArea = sender.GridDataDiv;
                        var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                        var decideHeight = 150;
                        if (decideHeight > dataHeight) {
                            scrollArea.style.height = dataHeight + 17 + "px";
                            rgResponseDtls.GridHeaderDiv.style.marginRight = "0px";
                            rgResponseDtls.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }
                        else {
                            scrollArea.style.height = decideHeight + "px";
                            rgResponseDtls.GridHeaderDiv.style.marginRight = "17px";
                            rgResponseDtls.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }
                    }

                    function rgResponseDtls_OnRowSelected(sender, args) {
                        document.getElementById("<%= hfResponseId.ClientID %>").value = sender.get_masterTableView().get_selectedItems()[0].getDataKeyValue("wf_resp_id");
                        $find("<%= rwResponseDtls.ClientID%>").close();
                        $find("<%= ralpOnboardTxns.ClientID %>").show("<%=tblrwTaskDtls.ClientID %>");
                        $find("<%= rtbResponse.ClientID %>").set_value(sender.get_masterTableView().get_selectedItems()[0].getDataKeyValue("response_desc"));
                        $find("<%= rdpfollowupDate.ClientID %>").set_selectedDate(null);
                        if (sender.get_masterTableView().get_selectedItems()[0].getDataKeyValue("followup_days") != null) {
                            var nextFollowupDate = new Date(InitialOnboardDate.getFullYear(), InitialOnboardDate.getMonth(), InitialOnboardDate.getDate() + Number(sender.get_masterTableView().get_selectedItems()[0].getDataKeyValue("followup_days")));
                            $find("<%= rdpfollowupDate.ClientID %>").set_selectedDate(new Date(nextFollowupDate));
                            $find("<%= rdpfollowupDate.ClientID %>").set_minDate(new Date(InitialOnboardDate));
                            $find("<%= rdpfollowupDate.ClientID %>").set_enabled(true);
                        }
                        else {
                            $find("<%= rdpfollowupDate.ClientID %>").set_selectedDate(null);
                            $find("<%= rdpfollowupDate.ClientID %>").set_enabled(false);
                        }
                        $find("<%= rtbNxtOnboardTask.ClientID %>").set_value(sender.get_masterTableView().get_selectedItems()[0].getDataKeyValue("followupdesc"));
                        $find("<%= rtbReportDesc.ClientID %>").set_value(sender.get_masterTableView().get_selectedItems()[0].getDataKeyValue("report_desc"));
                        $find("<%= rwNotes.ClientID %>_C_rtbResponseNotes").set_value(sender.get_masterTableView().get_selectedItems()[0].getDataKeyValue("help_text"));
                        BindListOfAttachment(sender.get_masterTableView().get_selectedItems()[0].getDataKeyValue("wf_resp_id"));
                        document.getElementById("<%= lblTitlenxtProcess.ClientID %>").innerHTML = sender.get_masterTableView().get_selectedItems()[0].getDataKeyValue("next_title");
                        $find("<%= ralpOnboardTxns.ClientID %>").hide("<%=tblrwTaskDtls.ClientID %>");
                    }

                    function BindResponse() {
                        $find("<%= ralpOnboardTxns.ClientID%>").show("<%= tblResponseDtls.ClientID%>");
                        PageMethods.GetResponseDetails($find("<%= rgOnboardTxn.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("wf_task_id"),
                            $find("<%= rgOnboardTxn.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("manually_created_flag"), GetResponseDetailsSuccess, GetResponseDetailsFailure);
                    }

                    function GetResponseDetailsSuccess(result) {
                        var rgResponseDtls = $find("<%= rgResponseDtls.ClientID%>").get_masterTableView();
                        if (result.length > 0) {
                            if (result[0].ErrMsg == "SUCCESS") {
                                rgResponseDtls.set_virtualItemCount(result[0].RowCount);
                                rgResponseDtls.set_dataSource(result);
                                rgResponseDtls.clearSelectedItems();
                                rgResponseDtls.dataBind();
                            }
                            else {
                                $find("<%= ralpOnboardTxns.ClientID%>").hide("<%= tblResponseDtls.ClientID%>");
                                alert(result[0].ErrMsg);
                            }
                        }
                        else {
                            $find('<%= rgResponseDtls.ClientID %>').get_masterTableView().set_dataSource(new Array());
                            $find('<%= rgResponseDtls.ClientID %>').get_masterTableView().dataBind();
                            $find("<%= ralpOnboardTxns.ClientID%>").hide("<%= tblResponseDtls.ClientID%>");
                        }
                        rgResponseDtls_OnGridCreated($find("<%= rgResponseDtls.ClientID %>"), '');
                        $find("<%= rwResponseDtls.ClientID %>").set_height(document.getElementById("<%= tblResponseDtls.ClientID %>").clientHeight + 70 + "px");
                        $find("<%= ralpOnboardTxns.ClientID%>").hide("<%= tblResponseDtls.ClientID%>");
                    }

                    function GetResponseDetailsFailure(result) {
                        $find("<%= ralpOnboardTxns.ClientID%>").hide("<%= tblResponseDtls.ClientID%>");
                        alert(result.get_message());
                    }

                    function rtbResponse_OnButtonClick(sender, args) {
                        $find("<%= rwResponseDtls.ClientID %>").show();
                        $find("<%= rwResponseDtls.ClientID %>").set_title("Result/Response for Task: " + $find("<%= rgOnboardTxn.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("TaskDesc"));
                        BindResponse();
                    }

                    function ibFacilityInfo_OnClientClick(sender) {
                        $find("<%= ucOnboardFacilityInfo.ClientID %>" + "_rwFacilityInfo").set_title("Credentialing Information for Facility");
                        document.getElementById("<% =ucOnboardFacilityInfo.ClientID%>" + "_hfFacilityId").value = $find("<%= rgOnboardTxn.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("hc_id");
                        document.getElementById("<% =ucOnboardFacilityInfo.ClientID%>" + "_hfContext").value = "FACILITY";
                        document.getElementById("<%= ucOnboardFacilityInfo.ClientID %>" + "_rwFacilityInfo_C_trEFTControls").style.display = "none";
                        $find("<%= ucOnboardFacilityInfo.ClientID %>" + "_rwFacilityInfo_C_rcbHealthCenter").set_visible(false);
                        $find("<%= ucOnboardFacilityInfo.ClientID %>" + "_rwFacilityInfo_C_rtbHealthCenter")._textBoxElement.style.display = "";
                        $find("<%= ucOnboardFacilityInfo.ClientID %>" + "_rwFacilityInfo_C_rtbHealthCenter").set_value($find("<%= rtbValHCName.ClientID %>").get_value());
                        document.getElementById("<%= ucOnboardFacilityInfo.ClientID %>" + "_rwFacilityInfo_C_lblMandFacility").style.display = "none";
                        $find("<%= ucOnboardFacilityInfo.ClientID %>" + "_rwFacilityInfo").show();
                        return false;
                    }

                    function ibProviderInfo_OnClientClick(sender) {
                        PageMethods.checkForHcCredInfoId($find("<%= rgOnboardTxn.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("hc_id"), checkForProvHcCredInfoIdSuccess, checkForHcCredInfoIdFailure);
                        return false;
                    }

                    function ibTrainerInfo_OnClientClick(sender) {
                        PageMethods.checkForHcCredInfoId($find("<%= rgOnboardTxn.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("hc_id"), checkForAthHcCredInfoIdSuccess, checkForHcCredInfoIdFailure);
                        return false;
                    }

                    function checkForAthHcCredInfoIdSuccess(result) {
                        if (result.split("|")[0] == "SUCCESS") {
                            if (result.split("|")[1] > 0) {
                                $find("<%= ucOnboardAthTraInfo.ClientID %>" + "_rwAthTraInfo").set_title("Credentialing Information for Trainer");
                                document.getElementById("<%= ucOnboardAthTraInfo.ClientID %>" + "_hfAthTraId").value = $find("<%= rgOnboardTxn.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("ath_trainer_id");
                                document.getElementById("<%= ucOnboardAthTraInfo.ClientID %>" + "_hfHcId").value = $find("<%= rgOnboardTxn.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("hc_id");
                                document.getElementById("<%= ucOnboardAthTraInfo.ClientID %>" + "_hfContext").value = "TRAINER";
                                document.getElementById("<%= ucOnboardAthTraInfo.ClientID %>" + "_rwAthTraInfo_C_trrcbTrainer").style.display = "none";
                                $find("<%= ucOnboardAthTraInfo.ClientID %>" + "_rwAthTraInfo").show();
                            }
                            else {
                                alert("Please save Facility Credential Information for " + $find("<%= rgOnboardTxn.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("HCName"));
                                return false;
                            }
                        }
                        else {
                            alert(result.split("|")[1]);
                        }
                        return false;
                    }

                    function checkForProvHcCredInfoIdSuccess(result) {
                        if (result.split("|")[0] == "SUCCESS") {
                            if (result.split("|")[1] > 0) {
                                $find("<%= ucOnboardProviderInfo.ClientID %>" + "_rwProviderInfo").set_title("Credentialing Information for Provider - " + $find("<%= rtbValProvider.ClientID %>").get_value());
                                document.getElementById("<% = ucOnboardProviderInfo.ClientID%>" + "_hfPmResId").value = $find("<%= rgOnboardTxn.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("pm_res_id");
                                document.getElementById("<% = ucOnboardProviderInfo.ClientID%>" + "_hfContext").value = "PROVIDER";
                                document.getElementById("<% = ucOnboardProviderInfo.ClientID%>" + "_hfHcId").value = $find("<%= rgOnboardTxn.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("hc_id");
                                document.getElementById("<%= ucOnboardProviderInfo.ClientID %>" + "_rwProviderInfo_C_trNetworkControls").style.display = "none";
                                document.getElementById("<%= ucOnboardProviderInfo.ClientID %>" + "_rwProviderInfo_C_trrcbProvider").style.display = "none";
                                $find("<%= ucOnboardProviderInfo.ClientID %>" + "_rwProviderInfo").show();
                            }
                            else {
                                alert("Please save Facility Credential Information for " + $find("<%= rgOnboardTxn.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("HCName"));
                                return false;
                            }
                        }
                        else {
                            alert(result.split("|")[1]);
                        }
                        return false;
                    }

                    function checkForHcCredInfoIdFailure(result) {
                        alert(result.get_message());
                    }


                    function rgListOfAttach_OnCommand(sender, args) {
                        args.set_cancel(true);
                    }

                    function rgListOfAttach_OnRowDataBound(sender, args) {
                        if (args.get_item().findElement("imgViewIcon") != null) {
                            args.get_item().findElement("imgViewIcon").setAttribute("RowIndex", args.get_item().get_itemIndexHierarchical());
                        }
                    }

                    function rgListOfAttach_OnGridCreated(sender, args) {
                        if ($find("<%= rgListOfAttach.ClientID %>") != null) {
                            var rgListOfAttach = $find("<%= rgListOfAttach.ClientID %>");
                            var scrollArea = rgListOfAttach.GridDataDiv;
                            var provdecidedHt = browserWinHeight * 0.12;
                            if (provdecidedHt < 50)
                                provdecidedHt = 50;

                            if (scrollArea != null) {
                                var dataHeight = rgListOfAttach.get_masterTableView().get_element().clientHeight;
                                if (provdecidedHt > dataHeight) {
                                    scrollArea.style.height = dataHeight + 17 + "px";
                                    rgListOfAttach.GridHeaderDiv.style.marginRight = "0px";
                                    rgListOfAttach.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                                }
                                else {
                                    scrollArea.style.height = provdecidedHt + "px";
                                    rgListOfAttach.GridHeaderDiv.style.marginRight = "17px";
                                    rgListOfAttach.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                                }
                            }
                        }
                    }

                    function imgViewIcon_OnClientClick(sender) {
                        var rgListOfAttach = $find("<%= rgListOfAttach.ClientID %>");
                        var ItemIndex = sender.getAttribute("RowIndex");
                        rgListOfAttach.get_masterTableView().clearSelectedItems();
                        rgListOfAttach.get_masterTableView().get_dataItems()[ItemIndex].set_selected(true);
                        wsBackStage.GetAttachmentImage(rgListOfAttach.get_masterTableView().get_dataItems()[ItemIndex].getDataKeyValue("att_id"), RunAttachmentViewSuccess, RunAttachmentViewFailure);
                    }

                    function RunAttachmentViewSuccess() {
                        if (retval.split("|")[0] == "SUCCESS") {
                            document.getElementById("<%= hfViewAttId.ClientID %>").value = retval.split("|")[1];
                            document.getElementById("<%=btnViewAttach.ClientID %>").click();
                        }
                        else {
                            alert(retval.split("|")[0]);
                        }
                    }

                    function RunAttachmentViewFailure() {
                        alert(retval.get_message());
                    }

                    function BindListOfAttachment(wf_resp_id) {
                        PageMethods.GetListOfAttachment(wf_resp_id, GetListOfAttachmentSuccess, GetListOfAttachmentFailure)
                    }

                    function GetListOfAttachmentSuccess(result) {
                        var rgListOfAttach = $find("<%= rgListOfAttach.ClientID %>").get_masterTableView();
                        if (result.length > 0) {
                            if (result[0].ErrMsg == "SUCCESS") {
                                rgListOfAttach.set_dataSource(result);
                                rgListOfAttach.clearSelectedItems();
                                rgListOfAttach.dataBind();
                                rgListOfAttach_OnGridCreated($find("<%= rgListOfAttach.ClientID %>"), '');
                                if (rgListOfAttach.get_selectedItems().length == 0)
                                    rgListOfAttach.selectItem(rgListOfAttach.get_dataItems()[0].get_element());
                            }
                            else {
                                alert(result[0].ErrMsg);
                            }
                        }
                        else {
                            BindEmptyListOfAttach();
                            return false;
                        }
                    }

                    function GetListOfAttachmentFailure(result) {
                        alert(result.get_message());
                    }

                    function BindEmptyListOfAttach() {
                        var rgListOfAttach = $find("<%= rgListOfAttach.ClientID%>").get_masterTableView();
                        rgListOfAttach.clearSelectedItems();
                        rgListOfAttach.set_dataSource(new Array());
                        rgListOfAttach.dataBind();
                        rgListOfAttach_OnGridCreated($find("<%= rgListOfAttach.ClientID %>"), '');
                    }
                    function rgAttachDocument_OnCommand() { }

                    function rgAttachDocument_OnGridCreated() {
                        if ($find("<%= rgAttachDocument.ClientID %>") != null) {
                            var rgAttachDocument = $find("<%= rgAttachDocument.ClientID %>");
                            var scrollArea = rgAttachDocument.GridDataDiv;
                            var provdecidedHt = browserWinHeight * 0.12;
                            if (provdecidedHt < 50)
                                provdecidedHt = 50;

                            if (scrollArea != null) {
                                var dataHeight = rgAttachDocument.get_masterTableView().get_element().clientHeight;
                                if (provdecidedHt > dataHeight) {
                                    scrollArea.style.height = dataHeight + 17 + "px";
                                    rgAttachDocument.GridHeaderDiv.style.marginRight = "0px";
                                    rgAttachDocument.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                                }
                                else {
                                    scrollArea.style.height = provdecidedHt + "px";
                                    rgAttachDocument.GridHeaderDiv.style.marginRight = "17px";
                                    rgAttachDocument.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                                }
                            }
                        }
                    }

                    function rgAttachDocument_OnBatchEditOpened(sender, args) {
                        args.get_cell().style.backgroundColor = "#FFFF99";
                        args.get_row().style.backgroundColor = "#FFFF99";
                        args.get_row().style.backgroundImage = "none";

                        if (args.get_row().id.split("__")[1] < 0) {  // Insert 
                            if (args.get_columnUniqueName() == "att_type") {
                                var lbatt_type = $telerik.findElement(args.get_cell(), "lbatt_type")
                                if (lbatt_type.innerHTML == "") {
                                    lbatt_type.innerHTML = att_type;
                                    att_type = null;
                                }
                            }
                            if (args.get_columnUniqueName() == "att_description") {
                                var lbatt_description = $telerik.findElement(args.get_cell(), "lbatt_description")
                                if (lbatt_description.innerHTML == "") {
                                    lbatt_description.innerHTML = att_desc;
                                    att_desc = null;
                                }
                            }
                            if (args.get_columnUniqueName() == "att_filename") {
                                var lbatt_filename = $telerik.findElement(args.get_cell(), "lbatt_filename")
                                if (lbatt_filename.innerHTML == "") {
                                    lbatt_filename.innerHTML = att_filenmae;
                                    att_filenmae = null;
                                }
                            }

                            if (args.get_columnUniqueName() == "att_typ_id") {
                                var lblEdatt_typ_id = $telerik.findElement(args.get_cell(), "lblEdatt_typ_id")
                                if (lblEdatt_typ_id.innerHTML == "") {
                                    lblEdatt_typ_id.innerHTML = att_typ_id;
                                    att_typ_id = null;
                                }
                            }
                        }
                    }

                    function rgAttachDocument_OnBatchEditClosed(sender, args) {
                        rgAttachDocument_OnGridCreated($find("<%= rgAttachDocument.ClientID%>"), '');
                    }

                    function BindEmptyAttachDocument() {
                        var rgAttachDocument = $find("<%= rgAttachDocument.ClientID %>").get_masterTableView();
                        rgAttachDocument.clearSelectedItems();
                        rgAttachDocument.set_dataSource(new Array());
                        rgAttachDocument.dataBind();
                        rgAttachDocument_OnGridCreated($find("<%= rgAttachDocument.ClientID%>"), '');
                    }

                    function ibAddAttachDoc_OnClientClick(sender) {
                        if (document.getElementById("<%= hfResponseId.ClientID %>").value == "") {
                            alert("Please select response");
                        }
                        else {
                            $find("<%= rwAttachDocument.ClientID %>").show();
                            $find("<%= rwAttachDocument.ClientID %>").set_title("Add Attachment for Response: " + $find("<%= rtbResponse.ClientID %>").get_value());
                        }
                        return false;
                    }

                    function rbAddAttach_OnClientClicking(sender, args) {
                        if (($find("<%= rcbAttDocType.ClientID %>").get_value() == "") && ($find("<%= rtbDesc.ClientID %>").get_value() == "")) {
                            args.set_cancel(true);
                            return false;
                        }
                        else if ($find("<%= ruAttachment.ClientID %>").getUploadedFiles().length == 0) {
                            alert("Please upload attachment");
                            args.set_cancel(true);
                            return false;
                        }
                        else if ($find("<%= ruAttachment.ClientID %>").getUploadedFiles()[0].length > 60) {
                            alert("This file name including extension ( has " + $find("<%= ruAttachment.ClientID %>").getUploadedFiles()[0].length + " characters ) exceeds the allowed length of 60 characters.  Please fix the file name to attach.");
                            args.set_cancel(true);
                            return false;
                        }
                        else {
                            document.getElementById("<%= hfblobfile.ClientID %>").value = "Y";
                        }
                    }

                    function rbCancelAttach_OnClientClicked(sender, args) {
                        $find("<%= rwAttachDocument.ClientID %>").close();
                    }

                    function rwAttachDocument_OnClientClose(sender, args) {
                        $find("<%= rcbAttDocType.ClientID %>").set_value("");
                        $find("<%= rcbAttDocType.ClientID %>").set_text("");
                        $find("<%= rcbAttDocType.ClientID %>").clearSelection();
                        $find("<%= rcbAttDocType.ClientID %>").get_items().clear();
                        $find("<%= rtbDesc.ClientID %>").set_value("");
                        $find("<%= ruAttachment.ClientID %>").deleteFileInputAt(0);
                    }

                    function ClearBatchEditingChanges(sender) {
                        AttachDocXML = "";
                        sender.get_batchEditingManager()._changes = {};
                        $('#' + sender.get_id() + ' td.rgBatchChanged').removeClass('rgBatchChanged');
                        sender.repaint();
                        return false;
                    }

                    function FormAttachDocumentXML() {
                        AttachDocXML = "";
                        var ReplaceSpecialChars = { "<": "~CHR(60)~", ">": "~CHR(62)~", "&": "~CHR(38)~", '"': "~CHR(34)~", "'": "~CHR(39)~" };
                        // Insert Items
                        var masterTableView = $find("<%= rgAttachDocument.ClientID %>").get_masterTableView();
                        var rgAttachDocument = $find("<%= rgAttachDocument.ClientID %>");
                        var dataItemCount = masterTableView.get_dataItems().length;
                        for (var ItemIndex = 0; ItemIndex < dataItemCount; ItemIndex++) {
                            var dataItem = masterTableView.get_dataItems()[ItemIndex];
                            if (dataItem.get_itemIndexHierarchical() < 0) {
                                var att_typ_id, attachDocDesc, attachDocFilename;
                                var att_typ_id_cell, attachDocDesc_cell, attachDocFilename_cell;
                                att_typ_id_cell = dataItem.get_cell("att_typ_id");
                                att_typ_id = rgAttachDocument.get_batchEditingManager().getCellValue(att_typ_id_cell);
                                attachDocDesc_cell = dataItem.get_cell("att_description");
                                attachDocDesc = rgAttachDocument.get_batchEditingManager().getCellValue(attachDocDesc_cell).replace(",", '');
                                attachDocFilename_cell = dataItem.get_cell("att_filename");
                                attachDocFilename = rgAttachDocument.get_batchEditingManager().getCellValue(attachDocFilename_cell).replace(",", '');

                                AppendAttachDocumentXML(att_typ_id, attachDocDesc, attachDocFilename);
                            }
                            else
                                break;
                        }
                    }

                    function AppendAttachDocumentXML(att_typ_id, attachDocDesc, attachDocFilename) {
                        AttachDocXML = AttachDocXML + "<Att_Dtl><Att_Type>" + att_typ_id + "</Att_Type>";
                        AttachDocXML = AttachDocXML + "<Att_Desc>" + attachDocDesc + "</Att_Desc>";
                        AttachDocXML = AttachDocXML + "<Att_Filename>" + attachDocFilename + "</Att_Filename></Att_Dtl>";
                    }

                    function rbGrpAttach_OnClientClicked(sender, args) {
                        var rgOnboardTxn = $find("<%= rgOnboardTxn.ClientID %>").get_masterTableView();
                        document.getElementById("<%= ucOnboardVWGrpAttach.ClientID %>" + "_hfGrpId").value = "";
                        document.getElementById("<%= ucOnboardVWGrpAttach.ClientID %>" + "_hfTaskTxnId").value = rgOnboardTxn.get_selectedItems()[0].getDataKeyValue("wf_task_txn_id");
                        $find("<%= ucOnboardVWGrpAttach.ClientID %>" + "_rwGrpAttach").set_title("Attached Documents for Group : " + rgOnboardTxn.get_selectedItems()[0].getDataKeyValue("GrpName"));
                        $find("<%= ucOnboardVWGrpAttach.ClientID %>" + "_rwGrpAttach").show();
                        return false;
                    }

                    function rbGrpCredNotes_OnClientClicked(sender, args) {
                        var rgOnboardTxn = $find("<%= rgOnboardTxn.ClientID %>").get_masterTableView();
                        $find("<%= ucOnboardCredNotes.ClientID %>" + "_rwucNotes").set_title("Notes for School: " + rgOnboardTxn.get_selectedItems()[0].getDataKeyValue("GrpName"));
                        $find("<%= ucOnboardCredNotes.ClientID %>" + "_rwucNotes").show();
                        BindUCCredNotes('GROUP', rgOnboardTxn.get_selectedItems()[0].getDataKeyValue("grp_id"));
                        return false;
                    }

                    function imgAssignToMe_OnClientClick(sender) {
                        $find("<%= ralpOnboardTxns.ClientID %>").show("<%= tblOnboardTxns.ClientID %>");
                        var rgOnboardTxn = $find("<%= rgOnboardTxn.ClientID %>");
                        var rowindex = sender.getAttribute("RowIndex");
                        $find("<% =rgOnboardTxn.ClientID %>").clearSelectedItems();
                        rgOnboardTxn.get_masterTableView().get_dataItems()[rowindex].set_selected(true);
                        PageMethods.AssignToMe($find("<%= rgOnboardTxn.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("wf_task_txn_id"), $find("<%= rcbAssignUser.ClientID %>").get_value(), AssignToMeSuccess, AssignToMeFailure);
                        return false;
                    }

                    function AssignToMeSuccess(result) {
                        $find("<%= ralpOnboardTxns.ClientID %>").hide("<%= tblOnboardTxns.ClientID %>");
                        if (result.split("|")[0] == "SUCCESS") {
                            alert("Successfully Assigned");
                            BindTxnOnboard();
                        }
                        else {
                            alert(result.split("|")[1]);
                            return false;
                        }
                    }

                    function AssignToMeFailure(result) {
                        alert(result.get_message());
                    }

                    function rcbAssignUser_OnClientItemsRequested(sender, args) {
                        if (sender.get_items().get_count() != 0) {
                            sender.trackChanges();
                            if (sender.findItemByValue('<%= Session("org_usr_id")%>') != null) {
                                sender.clearSelection();
                                sender.findItemByValue('<%= Session("org_usr_id")%>').select();
                            }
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
                                    if (alertFlag == "YES") {
                                        alertFlag = "NO";
                                        alert(sender.get_items().getItem(0).get_attributes().getAttribute("ErrMsg"));
                                        return false;
                                    }
                                    sender.get_items().clear();
                                    sender.hideDropDown();
                                }
                            }
                        }
                    }

                    function rcbAssignUser_OnClientSelectedIndexChanged(sender, args) {
                        if (sender.get_value() != "") {
                            BindTxnOnboard();
                        }
                    }

                    function rbGrpCarrierHold_OnClientClicked(sender, args) {
                        var rgOnboardTxn = $find("<%= rgOnboardTxn.ClientID %>").get_masterTableView();
                        document.getElementById("<%= ucOnboardHoldClaims.ClientID %>" + "_hfHoldClaimGrpId").value = rgOnboardTxn.get_selectedItems()[0].getDataKeyValue("grp_id");
                        $find("<%= ucOnboardHoldClaims.ClientID %>" + "_rwHoldClaims").set_title("All Carriers Hold for Group : " + rgOnboardTxn.get_selectedItems()[0].getDataKeyValue("GrpName"));
                        document.getElementById("<%= ucOnboardHoldClaims.ClientID %>" + "_hfHoldHcId").value = "";
                        $find("<%= ucOnboardHoldClaims.ClientID %>" + "_rwHoldClaims").show();
                        return false;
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

                    function rcbReason_OnClientDropDownOpening(sender, args) {
                        sender.requestItems();
                    }

                    function rbMassTerm_OnClientClicking(sender, args) {
                        var rfvReason = document.getElementById($find("<%= rcbReason.ClientID%>").get_id().replace("rcbReason", "rfvReason"));
                        var rfvNotes = document.getElementById($find("<%= rtbWriteOffNotes.ClientID%>").get_id().replace("rtbWriteOffNotes", "rfvNotes"));
                        ValidatorEnable(rfvReason, true);
                        ValidatorEnable(rfvNotes, true);
                        var selectcount = $find("<%= rgOnboardTxn.ClientID %>").get_masterTableView().get_selectedItems().length;
                        if (!Page_ClientValidate("valMW")) {
                            args.set_cancel("true");
                        }
                        else if (selectcount == 0) {
                            alert('Please select atleast one record');
                            args.set_cancel(true);
                        }
                    }

                    function rbMassTerm_OnClientClicked(sender, args) {
                        var taskTxnId = "";
                        var i;
                        for (i = 0; i<$find("<%= rgOnboardTxn.ClientID %>").get_masterTableView().get_selectedItems().length; i++) {
                            if (taskTxnId == "") {
                                taskTxnId = $find("<%= rgOnboardTxn.ClientID %>").get_masterTableView().get_selectedItems()[i].getDataKeyValue("wf_task_txn_id");
                            }
                            else {
                                taskTxnId = taskTxnId + "|" + $find("<%= rgOnboardTxn.ClientID %>").get_masterTableView().get_selectedItems()[i].getDataKeyValue("wf_task_txn_id");
                            }
                        }
                        $find('<%= ralpOnboardTxns.ClientID %>').show('<%= tblOnboardTxns.ClientID %>');
                        PageMethods.SaveMassTerm(taskTxnId, $find("<%= rcbReason.ClientId %>").get_value(), $find("<%= rtbWriteOffNotes.ClientID %>").get_value(), SaveMassTermSuccess, SaveMassTermFailure);
                    }

                    function SaveMassTermSuccess(result) {
                        if (result.split("|")[0] == "SUCCESS") {
                            $find('<%= ralpOnboardTxns.ClientID %>').hide('<%= tblOnboardTxns.ClientID %>');
                            $find("<%= rcbReason.ClientId %>").set_value("");
                            $find("<%= rcbReason.ClientId %>").set_text("");
                            $find("<%= rtbWriteOffNotes.ClientID %>").set_value("");
                            var rfvReason = document.getElementById($find("<%= rcbReason.ClientID%>").get_id().replace("rcbReason", "rfvReason"));
                            var rfvNotes = document.getElementById($find("<%= rtbWriteOffNotes.ClientID%>").get_id().replace("rtbWriteOffNotes", "rfvNotes"));
                            ValidatorEnable(rfvReason, false);
                            ValidatorEnable(rfvNotes, false);
                            alert("Mass Termed Successfully.");
                            BindTxnOnboard();
                        }
                        else {
                            $find('<%= ralpOnboardTxns.ClientID %>').hide('<%= tblOnboardTxns.ClientID %>');
                            alert(result.split("|")[1]);
                            return false;
                        }
                    }

                    function SaveMassTermFailure(result) {
                        $find('<%= ralpOnboardTxns.ClientID %>').hide('<%= tblOnboardTxns.ClientID %>');
                        alert(result.get_message());
                    }
                </script>
            </telerik:RadScriptBlock>
            <table id="tblOnboardTxns" runat="server" width="100%" style="table-layout: fixed">
                <tr>
                    <td>
                        <table>
                            <tr>
                                <td valign="top">
                                    <asp:Label ID="lblOverideTerminatingReason" runat="server" Text="Override Terminating Reason"></asp:Label>
                                </td>
                                <td valign="top">
                                    <telerik:RadComboBox ID="rcbReason" runat="server" AppendDataBoundItems="true" EmptyMessage="Select"
                                        Width="335px" DropDownWidth="500px" EnableLoadOnDemand="true" MarkFirstMatch="true"
                                        TabIndex="1" DataTextField="wf_term_reason_desc" OnClientKeyPressing="OnClientKeyPressing" OnClientItemsRequested="rcb_OnClientItemsRequested"
                                        OnClientDropDownOpening="rcbReason_OnClientDropDownOpening" ChangeTextOnKeyBoardNavigation="true" AutoPostBack="false">
                                        <HeaderTemplate>
                                            <table>
                                                <tr>
                                                    <td align="left" style="width: 80px;">
                                                        <asp:Label ID="lblCode" runat="server" Text="Code">
                                                        </asp:Label>
                                                    </td>
                                                    <td align="left">
                                                        <asp:Label ID="lblDesc" runat="server" Text="Description">
                                                        </asp:Label>
                                                    </td>
                                                </tr>
                                            </table>
                                        </HeaderTemplate>
                                        <ClientItemTemplate>
                                        <table>
                                            <tr>
                                                <td align="left" style="width: 80px;">
                                                    #= Attributes.wf_term_reason_code #
                                                </td>
                                                <td align="left">
                                                    #= Text #
                                                </td>
                                            </tr>
                                        </table>
                                        </ClientItemTemplate>
                                        <WebServiceSettings Path="OnboardTxnMassTerm.aspx" Method="GetTermReason">
                                        </WebServiceSettings>
                                    </telerik:RadComboBox>
                                    <asp:Label ID="lblMandReason" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                    <br />
                                    <asp:RequiredFieldValidator ID="rfvReason" runat="server" ControlToValidate="rcbReason"
                                        Display="Dynamic" ErrorMessage="Please select Override Terminating Reason" ForeColor="Red"
                                        ValidationGroup="valMW"></asp:RequiredFieldValidator>
                                </td>
                                <td valign="top">
                                    <asp:Label ID="lblWriteOffNotes" runat="server" Text="Notes:"></asp:Label>
                                </td>
                                <td valign="top">
                                    <telerik:RadTextBox ID="rtbWriteOffNotes" runat="server" MaxLength="4000" ClientEvents-OnKeyPress="RestrictEnterKey"
                                        TextMode="MultiLine" onKeyDown="PreventBackSpaceTemp(this, event);" Width="400px">
                                    </telerik:RadTextBox>
                                    <asp:Label ID="lblMandNotes" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                    <asp:RequiredFieldValidator ID="rfvNotes" runat="server" ControlToValidate="rtbWriteOffNotes"
                                        Display="Dynamic" ErrorMessage="Please enter Notes" ForeColor="Red" ValidationGroup="valMW">
                                    </asp:RequiredFieldValidator>
                                </td>
                                <td valign="top">
                                    <telerik:RadButton ID="rbMassTerm" runat="server" Text="Mass Term" OnClientClicking="rbMassTerm_OnClientClicking" 
                                        OnClientClicked="rbMassTerm_OnClientClicked" AutoPostBack="false" Width="100px"
                                        style="text-align :center">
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
                                <td align="left" valign="top" style="white-space: nowrap;">
                                    <asp:CheckBox ID="cbShowFollowUp" runat="server" AutoPostBack="true" onclick="return cbShowFollowUp_onclick(this);" />
                                </td>
                                <td valign="top" style="width: 180px;">
                                    <asp:Label ID="lblShowFutureFollowup" runat="server" Text="Show Future Follow Up"></asp:Label>
                                </td>
                                <td valign="top">
                                    <asp:Label ID="lblHdrGrp" runat="server" Text="School: "></asp:Label>
                                </td>
                                <td valign="top">
                                    <telerik:RadComboBox ID="rcbHdrGroup" runat="server" DropDownWidth="400" EnableLoadOnDemand="true"
                                        AutoPostBack="false" ChangeTextOnKeyBoardNavigation="true"
                                        EmptyMessage="Select" HighlightTemplatedItems="true" Width="280px" DataValueField="grp_id"
                                        DataTextField="name" OnClientItemsRequested="rcbHdrGroup_OnClientItemsRequested"
                                        OnClientSelectedIndexChanged="rcbHdrGroup_OnClientSelectedIndexChanged" OnClientItemsRequesting="rcbHdrGroup_OnClientItemsRequesting"
                                        OnClientDropDownClosed="rcbHdrGroup_OnClientDropDownClosed">
                                        <ClientItemTemplate>
                                            #= Text #
                                        </ClientItemTemplate>
                                        <WebServiceSettings Path="OnboardTxnMassTerm.aspx" Method="GetHdrGroup">
                                        </WebServiceSettings>
                                    </telerik:RadComboBox>
                                </td>
                                <td valign="top" style="padding-left: 15px"></td>
                                <td valign="top">
                                    <asp:Label ID="lblUser" runat="server" Text="User:"></asp:Label>
                                </td>
                                <td valign="top">
                                    <telerik:RadComboBox ID="rcbUsers" runat="server" DataValueField="org_usr_id" DataTextField="User_Name"
                                        Width="250px" AutoPostBack="false" AppendDataBoundItems="true" EnableLoadOnDemand="true" DropDownWidth="420px"
                                        OnClientKeyPressing="OnClientKeyPressing" MarkFirstMatch="true" OnClientItemsRequested="rcbUsers_OnClientItemsRequested"
                                        OnClientSelectedIndexChanged="rcbUsers_OnClientSelectedIndexChanged" OnClientItemsRequesting="rcbUsers_OnClientItemsRequesting">
                                        <HeaderTemplate>
                                            <table width="400px">
                                                <tr>
                                                    <td align="left" style="width: 150px;">
                                                        <asp:Label ID="lblusrFirstname" runat="server" Text="First Name"></asp:Label>
                                                    </td>
                                                    <td align="left" style="width: 150px;">
                                                        <asp:Label ID="lblusrLastname" runat="server" Text="Last Name"></asp:Label>
                                                    </td>
                                                    <td align="left">
                                                        <asp:Label ID="lblUsername" runat="server" Text="User ID"></asp:Label>
                                                    </td>
                                                </tr>
                                            </table>
                                        </HeaderTemplate>
                                        <ClientItemTemplate>                                            
                                           <table width="400px">
                                                <tr>
                                                    <td align="left" style="width: 150px;">
                                                        #= Attributes.first_name #
                                                    </td>
                                                    <td align="left" style="width: 150px;">
                                                        #= Attributes.last_name #
                                                    </td>
                                                    <td align="left">
                                            #= Text #
                                                    </td>
                                                </tr>
                                           </table>
                                        </ClientItemTemplate>
                                        <WebServiceSettings Path="OnboardTxnMassTerm.aspx" Method="GetUser">
                                        </WebServiceSettings>
                                    </telerik:RadComboBox>
                                </td>
                                <td valign="top" style="padding-left: 15px">
                                    <asp:ImageButton ID="imgOnboardRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                        OnClientClick="return imgOnboardRefresh_OnClientClick(this);" ToolTip="Refresh" Width="20px"
                                        Height="22px" />
                                </td>
                                <td valign="top" style="width: 10px"></td>
                                <td valign="top">
                                    <asp:Label ID="lblAssignToUser" runat="server" Text="Assign to this User:"></asp:Label>
                                </td>
                                <td valign="top">
                                    <telerik:RadComboBox ID="rcbAssignUser" runat="server" DataValueField="org_usr_id" DataTextField="User_Name"
                                        Width="250px" AutoPostBack="false" AppendDataBoundItems="true" EnableLoadOnDemand="true" DropDownWidth="420px"
                                        OnClientKeyPressing="OnClientKeyPressing" MarkFirstMatch="true" OnClientItemsRequested="rcbAssignUser_OnClientItemsRequested"
                                        OnClientSelectedIndexChanged="rcbAssignUser_OnClientSelectedIndexChanged">
                                        <HeaderTemplate>
                                            <table width="400px">
                                                <tr>
                                                    <td align="left" style="width: 150px;">
                                                        <asp:Label ID="lblusrFirstname" runat="server" Text="First Name"></asp:Label>
                                                    </td>
                                                    <td align="left" style="width: 150px;">
                                                        <asp:Label ID="lblusrLastname" runat="server" Text="Last Name"></asp:Label>
                                                    </td>
                                                    <td align="left">
                                                        <asp:Label ID="lblUsername" runat="server" Text="User ID"></asp:Label>
                                                    </td>
                                                </tr>
                                            </table>
                                        </HeaderTemplate>
                                        <ClientItemTemplate>                                            
                                                <table width="400px">
                                                    <tr>
                                                        <td align="left" style="width: 150px;">
                                                            #= Attributes.first_name #
                                                        </td>
                                                        <td align="left" style="width: 150px;">
                                                            #= Attributes.last_name #
                                                        </td>
                                                        <td align="left">
                                                            #= Text #
                                                        </td>
                                                    </tr>
                                                </table>
                                        </ClientItemTemplate>
                                        <WebServiceSettings Path="OnboardTxnMassTerm.aspx" Method="GetAssignUser">
                                        </WebServiceSettings>
                                    </telerik:RadComboBox>
                                </td>
                            </tr>
                        </table>
                    </td>
                </tr>
                <tr>
                    <td>
                        <table width="100%" style="table-layout: fixed">
                            <tr>
                                <td>
                                    <telerik:RadGrid ID="rgOnboardTxn" runat="server" allowmulticolumnsorting="true"
                                        Width="100%" GridLines="None" AllowFilteringByColumn="true" AllowSorting="true" AllowMultiRowSelection="true" 
                                        PageSize="100" AllowPaging="true" PagerStyle-AlwaysVisible="true" PagerStyle-PageSizes="10,20,50,100"
                                        onkeydown="rgOnboardTxn_OnKeyDown(this,event);">
                                        <ClientSettings Selecting-AllowRowSelect="true">
                                            <Scrolling AllowScroll="true" UseStaticHeaders="true" FrozenColumnsCount="5" ScrollHeight="100px" />
                                            <ClientEvents OnGridCreated="rgOnboardTxn_OnGridCreated" OnCommand="rgOnboardTxn_OnCommand"
                                                OnRowDataBound="rgOnboardTxn_OnRowDataBound" />
                                        </ClientSettings>
                                        <MasterTableView AutoGenerateColumns="false" CommandItemDisplay="Top" TableLayout="Fixed"
                                            AllowMultiColumnSorting="true" ClientDataKeyNames="wf_task_id, wf_task_txn_id, wf_proc_txn_id, grp_id, hc_id, pm_res_id, ath_trainer_id,
                                                EntityType, ProcessCode,ProcessDesc, TaskCode, TaskDesc, OwnerName, TaskStartDate,TaskFollowupdate,followup_date, GrpName, HCName, ProvName,TrainerName, CarrierName, state_code,hc_id,state_condition,wf_carr_id,manually_created_flag"
                                            DataKeyNames="wf_task_txn_id">
                                            <CommandItemSettings RefreshText="" ShowRefreshButton="false" ShowAddNewRecordButton="false"
                                                ShowSaveChangesButton="false" ShowCancelChangesButton="false" />
                                            <CommandItemTemplate>
                                                <table id="tblCmdOnboardTxn" runat="server" width="100%">
                                                    <tr>
                                                        <td style="width: 100px;">
                                                            <asp:LinkButton ID="lnkOnboardTxnF8Option" runat="server" Text="Get Record - F8"
                                                                CommandName="Rebind" OnClientClick="return lnkOnboardTxnF8Option_OnClientClick(this);"></asp:LinkButton>
                                                        </td>
                                                        <td style="white-space: nowrap;">
                                                            <asp:LinkButton ID="lnkOnboardClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                                OnClientClick="return lnkOnboardClearFilter_OnClientClick(this);"></asp:LinkButton>
                                                        </td>
                                                    </tr>
                                                </table>
                                            </CommandItemTemplate>
                                            <NoRecordsTemplate>
                                                <div style="text-align: left">
                                                    No records to display
                                                </div>
                                            </NoRecordsTemplate>
                                            <Columns>
                                                <telerik:GridClientSelectColumn UniqueName="Sel?" HeaderText="Sel?">
                                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="50px" />
                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" />
                                                </telerik:GridClientSelectColumn>
                                                <telerik:GridBoundColumn DataField="for_desc" FilterControlAltText="Filter for_desc  column"
                                                    AllowSorting="false" HeaderText="For" SortExpression="for_desc" UniqueName="for_desc"
                                                    AutoPostBackOnFilter="true" FilterControlWidth="80%" AllowFiltering="false">
                                                    <ItemStyle Font-Bold="false" VerticalAlign="Top" HorizontalAlign="left" Wrap="true"
                                                        Width="250px" />
                                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="250px" VerticalAlign="Top"
                                                        Wrap="true" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn DataField="GrpName" FilterControlAltText="Filter GrpName column"
                                                    AllowSorting="true" HeaderText="School" SortExpression="GrpName" UniqueName="GrpName"
                                                    AutoPostBackOnFilter="true" FilterControlWidth="85%" AllowFiltering="true" CurrentFilterFunction="StartsWith">
                                                    <ItemStyle Font-Bold="false" VerticalAlign="Top" HorizontalAlign="left" Wrap="true"
                                                        Width="250px" />
                                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="250px" VerticalAlign="Top"
                                                        Wrap="true" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridTemplateColumn DataField="TaskDesc" FilterControlAltText="Filter TaskDesc column"
                                                    HeaderText="Task" SortExpression="TaskDesc" AutoPostBackOnFilter="true" FilterControlWidth="85%"
                                                    UniqueName="TaskDesc" AllowFiltering="true" CurrentFilterFunction="StartsWith">
                                                    <ClientItemTemplate>
                                                <div style="text-align:center;">
                                                      <a href="javascript:void(0);" style="color: Blue;" id="lnkTaskDesc">#= TaskDesc #</a>
                                                </div>
                                                    </ClientItemTemplate>
                                                    <ItemStyle Font-Bold="false" VerticalAlign="Top" HorizontalAlign="center" Wrap="true"
                                                        Width="250px" />
                                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="250px" VerticalAlign="Top" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridDateTimeColumn DataField="TaskFollowupdate" HeaderText="Followup Date"
                                                    DataFormatString="{0:MM-dd-yyyy}" DataType="System.DateTime" PickerType="none"
                                                    SortExpression="TaskFollowupdate" FilterDateFormat="MM-dd-yyyy" UniqueName="TaskFollowupdate"
                                                    AutoPostBackOnFilter="true" FilterControlWidth="75%" AllowFiltering="true" CurrentFilterFunction="EqualTo">
                                                    <ItemStyle Font-Bold="false" VerticalAlign="Top" HorizontalAlign="Center" Width="120px"
                                                        Wrap="false" />
                                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="120px" VerticalAlign="Top"
                                                        Wrap="true" />
                                                </telerik:GridDateTimeColumn>
                                                <telerik:GridBoundColumn DataField="state_code" FilterControlAltText="Filter state_code column"
                                                    AllowSorting="true" HeaderText="State" SortExpression="GrpName" UniqueName="state_code"
                                                    AutoPostBackOnFilter="true" FilterControlWidth="75%" AllowFiltering="true" CurrentFilterFunction="StartsWith">
                                                    <ItemStyle Font-Bold="false" VerticalAlign="Top" HorizontalAlign="left" Wrap="true"
                                                        Width="100px" />
                                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="100px" VerticalAlign="Top"
                                                        Wrap="true" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn DataField="OwnerName" FilterControlAltText="Filter OwnerName column"
                                                    AllowSorting="true" HeaderText="Owner" SortExpression="OwnerName" UniqueName="OwnerName"
                                                    AutoPostBackOnFilter="true" FilterControlWidth="80%" AllowFiltering="true" CurrentFilterFunction="StartsWith">
                                                    <ItemStyle Font-Bold="false" VerticalAlign="Top" HorizontalAlign="left" Wrap="true"
                                                        Width="150px" />
                                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="150px" VerticalAlign="Top"
                                                        Wrap="true" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridTemplateColumn HeaderText="" ItemStyle-VerticalAlign="Top" Display="true"
                                                    AllowFiltering="false" AllowSorting="false" UniqueName="imgAssignToMeColumn">
                                                    <ItemTemplate>
                                                        <asp:ImageButton ID="imgAssignToMe" runat="server" ToolTip="Assign To User" ImageUrl="~/Picture/Assign.png"
                                                            OnClientClick="return imgAssignToMe_OnClientClick(this);" Width="18px" Style="cursor: pointer"
                                                            Height="18px" />
                                                    </ItemTemplate>
                                                    <HeaderStyle Width="50px" HorizontalAlign="Center"></HeaderStyle>
                                                    <ItemStyle Width="50px" HorizontalAlign="Center" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridBoundColumn DataField="ProcessCode" FilterControlAltText="Filter ProcessCode column"
                                                    AllowSorting="true" HeaderText="Process" SortExpression="ProcessCode" UniqueName="ProcessCode"
                                                    AutoPostBackOnFilter="true" FilterControlWidth="80%" AllowFiltering="true" CurrentFilterFunction="StartsWith">
                                                    <ItemStyle Font-Bold="false" VerticalAlign="Top" HorizontalAlign="left" Wrap="true"
                                                        Width="200px" />
                                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="200px" VerticalAlign="Top"
                                                        Wrap="true" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn DataField="HCName" FilterControlAltText="Filter HCName column"
                                                    AllowSorting="true" HeaderText="Facility" SortExpression="HCName" UniqueName="HCName"
                                                    AutoPostBackOnFilter="true" FilterControlWidth="85%" AllowFiltering="true" CurrentFilterFunction="StartsWith">
                                                    <ItemStyle Font-Bold="false" VerticalAlign="Top" HorizontalAlign="left" Wrap="true"
                                                        Width="250px" />
                                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="250px" VerticalAlign="Top"
                                                        Wrap="true" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn DataField="ProvName" FilterControlAltText="Filter ProvName column"
                                                    AllowSorting="true" HeaderText="Provider" SortExpression="ProvName" UniqueName="ProvName"
                                                    AutoPostBackOnFilter="true" FilterControlWidth="80%" AllowFiltering="true" CurrentFilterFunction="StartsWith">
                                                    <ItemStyle Font-Bold="false" VerticalAlign="Top" HorizontalAlign="left" Wrap="true"
                                                        Width="220px" />
                                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="220px" VerticalAlign="Top"
                                                        Wrap="true" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn DataField="TrainerName" FilterControlAltText="Filter TrainerName column"
                                                    AllowSorting="true" HeaderText="Trainer" SortExpression="TrainerName" UniqueName="TrainerName"
                                                    AutoPostBackOnFilter="true" FilterControlWidth="80%" AllowFiltering="true" CurrentFilterFunction="StartsWith">
                                                    <ItemStyle Font-Bold="false" VerticalAlign="Top" HorizontalAlign="left" Wrap="true"
                                                        Width="220px" />
                                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="220px" VerticalAlign="Top"
                                                        Wrap="true" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn DataField="CarrierName" FilterControlAltText="Filter CarrierName column"
                                                    AllowSorting="true" HeaderText="Carrier" SortExpression="CarrierName" UniqueName="CarrierName"
                                                    AutoPostBackOnFilter="true" FilterControlWidth="80%" AllowFiltering="true" CurrentFilterFunction="StartsWith">
                                                    <ItemStyle Font-Bold="false" VerticalAlign="Top" HorizontalAlign="left" Wrap="true"
                                                        Width="150px" />
                                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="150px" VerticalAlign="Top"
                                                        Wrap="true" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn DataField="EntityType" FilterControlAltText="Filter EntityType column"
                                                    AllowSorting="true" HeaderText="Entity" SortExpression="EntityType" UniqueName="EntityType"
                                                    AutoPostBackOnFilter="true" FilterControlWidth="80%" AllowFiltering="true" CurrentFilterFunction="StartsWith">
                                                    <ItemStyle Font-Bold="false" VerticalAlign="Top" HorizontalAlign="left" Wrap="true"
                                                        Width="150px" />
                                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="150px" VerticalAlign="Top"
                                                        Wrap="true" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridTemplateColumn DataField="manually_created_flag" HeaderText="Manually Created?"
                                                    AutoPostBackOnFilter="true" SortExpression="manually_created_flag" FilterControlAltText="Filter manually_created_flag column"
                                                    UniqueName="manually_created_flag" FilterControlWidth="10%">
                                                    <ItemTemplate>
                                                        <asp:CheckBox ID="cbmnlCreFlagProc" runat="server" Enabled="false" />
                                                    </ItemTemplate>
                                                    <FilterTemplate>
                                                        <telerik:RadComboBox ID="rcbManCreFlag" runat="server" Width="100%" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("manually_created_flag").CurrentFilterValue %>'
                                                            OnClientSelectedIndexChanged="rcbManCreFlag_OnClientSelectedIndexChanged" Filter="StartsWith"
                                                            OnClientKeyPressing="OnClientKeyPressing" MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true">
                                                            <Items>
                                                                <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                                <telerik:RadComboBoxItem runat="server" Text="Yes " Value="Y" />
                                                                <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                                            </Items>
                                                        </telerik:RadComboBox>
                                                        <telerik:RadScriptBlock ID="rsbActiveFlag" runat="server">
                                                            <script type="text/javascript">
                                                                function rcbManCreFlag_OnClientSelectedIndexChanged(sender, args) {
                                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                    if (args.get_item().get_value() == "All")
                                                                        tableView.filter("manually_created_flag", args.get_item().get_value(), "NoFilter");
                                                                    else
                                                                        tableView.filter("manually_created_flag", args.get_item().get_value(), "EqualTo");
                                                                }
                                                            </script>
                                                        </telerik:RadScriptBlock>
                                                    </FilterTemplate>
                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="true" Width="100px"
                                                        Font-Bold="true" />
                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Width="100px" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridBoundColumn DataField="wf_task_txn_id" FilterControlAltText="Filter wf_task_txn_id column"
                                                    AllowSorting="true" HeaderText="Task</br>Ref #" SortExpression="wf_task_txn_id" UniqueName="wf_task_txn_id"
                                                    AutoPostBackOnFilter="true" FilterControlWidth="80%" AllowFiltering="true" CurrentFilterFunction="EqualTo">
                                                    <ItemStyle Font-Bold="false" VerticalAlign="Top" HorizontalAlign="Right" Wrap="true"
                                                        Width="60px" />
                                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="60px" VerticalAlign="Top"
                                                    Wrap="true" />
                                                </telerik:GridBoundColumn>   
                                            </Columns>
                                        </MasterTableView>
                                    </telerik:RadGrid>
                                </td>
                            </tr>
                        </table>
                    </td>
                </tr>
            </table>
            <asp:HiddenField ID="hfwfProcTxnId" runat="server" />
            <asp:HiddenField ID="hfwfTaskTxnId" runat="server" />
            <asp:HiddenField ID="hfResponseId" runat="server" />
            <asp:HiddenField ID="hfViewAttId" runat="server"></asp:HiddenField>
            <asp:HiddenField ID="hfTxnDtlAttDoc" runat="server"></asp:HiddenField>
            <asp:HiddenField ID="hfblobfile" runat="server" Value="N"></asp:HiddenField>
            <asp:HiddenField ID="hfFilename" runat="server" />
            <asp:HiddenField ID="hfPostbackFlag" runat="server" />
            <asp:HiddenField ID="hfHdrGrpId" runat="server" />
            <asp:HiddenField ID="hfHdrUserId" runat="server" />
            <asp:HiddenField ID="hfUsrPostbackFlag" runat="server" />
            <asp:Button ID="btnViewAttach" runat="server" Style="display: none" />
            <telerik:RadWindow ID="rwOnboardTxns" runat="server" Behaviors="Move" Modal="true"
                Opacity="100" VisibleStatusbar="false" KeepInScreenBounds="true" OnClientClose="rwOnboardTxns_OnClientClose"
                OnClientBeforeShow="rwOnboardTxns_OnClientBeforeShow" OnClientShow="rwOnboardTxns_OnClientShow">
                <ContentTemplate>
                    <table id="tblrwTaskDtls" runat="server" class="clsBorderTd">
                        <tr>
                            <td>
                                <table>
                                    <tr>
                                        <td>
                                            <table class="clsBorderTd" width="100%">
                                                <tr>
                                                    <td colspan="3">
                                                        <table id="tblEntity" runat="server">
                                                            <tr>
                                                                <td style="width: 20px;"></td>
                                                                <td style="width: 60px;">
                                                                    <asp:Label ID="lblSchool" runat="server" Text="School:" CssClass="cssLabelValign"></asp:Label>
                                                                </td>
                                                                <td style="width: 340px;">
                                                                    <telerik:RadTextBox ID="rtbSchool" runat="server" ReadOnly="true" SkinID="clsPreAuthrtbFont"
                                                                        ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                                                        Width="320px">
                                                                    </telerik:RadTextBox>
                                                                </td>
                                                                <td style="width: 60px;">
                                                                    <asp:Label ID="lblrwProcess" runat="server" Text="Process: " CssClass="cssLabelValign"></asp:Label>
                                                                </td>
                                                                <td style="width: 340px;">
                                                                    <telerik:RadTextBox ID="rtbValProcess" runat="server" ReadOnly="true" SkinID="clsPreAuthrtbFont"
                                                                        Width="320px" ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                                                    </telerik:RadTextBox>
                                                                </td>
                                                                <td style="width: 60px" valign="top">
                                                                    <asp:Label ID="lblrwTask" runat="server" Text="Task: " CssClass="cssLabelValign"></asp:Label>
                                                                </td>
                                                                <td style="width: 41px;" valign="top">
                                                                    <telerik:RadTextBox ID="rtbValTask" runat="server" ReadOnly="true" SkinID="clsPreAuthrtbFont"
                                                                        Width="320px" ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                                                    </telerik:RadTextBox>
                                                                </td>
                                                            </tr>
                                                            <tr>
                                                                <td style="width: 20px;"></td>
                                                                <td style="width: 60px" valign="top">
                                                                    <asp:Label ID="lblrwEntity" runat="server" Text="Entity: " CssClass="cssLabelValign"></asp:Label>
                                                                </td>
                                                                <td style="width: 340px;">
                                                                    <telerik:RadTextBox ID="rtbValEntity" runat="server" ReadOnly="true" SkinID="clsPreAuthrtbFont"
                                                                        ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                                                        Width="320px">
                                                                    </telerik:RadTextBox>
                                                                </td>
                                                                <td style="width: 60px;" valign="top">
                                                                    <asp:Label ID="lblFacility" runat="server" Text="Facility: " CssClass="cssLabelValign"></asp:Label>
                                                                </td>
                                                                <td style="width: 340px;" valign="top">
                                                                    <telerik:RadTextBox ID="rtbValHCName" runat="server" ReadOnly="true" SkinID="clsPreAuthrtbFont"
                                                                        Width="300px" ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                                                    </telerik:RadTextBox>
                                                                    <asp:ImageButton ID="ibFacilityInfo" runat="server" ToolTip="Credentialing Information for Facility" Width="18px" Height="18px" Style="vertical-align: middle;"
                                                                        ImageUrl="~/Picture/OnboardInfo.png" OnClientClick="return ibFacilityInfo_OnClientClick(this);" />
                                                                </td>
                                                                <td style="width: 65px;" valign="top">
                                                                    <asp:Label ID="lblrwProvider" runat="server" Text="Provider: " CssClass="cssLabelValign"></asp:Label>
                                                                </td>
                                                                <td style="width: 340px;" valign="top">
                                                                    <telerik:RadTextBox ID="rtbValProvider" runat="server" ReadOnly="true" SkinID="clsPreAuthrtbFont"
                                                                        Width="300px" ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                                                    </telerik:RadTextBox>
                                                                    <asp:ImageButton ID="ibProviderInfo" runat="server" ToolTip="Credentialing Information for Provider" Width="18px" Height="18px" Style="vertical-align: middle;"
                                                                        ImageUrl="~/Picture/OnboardInfo.png" OnClientClick="return ibProviderInfo_OnClientClick(this);" />
                                                                    <asp:ImageButton ID="ibTrainerInfo" runat="server" ToolTip="Credentialing Information for Trainer" Width="18px" Height="18px" Style="vertical-align: middle;"
                                                                        ImageUrl="~/Picture/OnboardInfo.png" OnClientClick="return ibTrainerInfo_OnClientClick(this);" />
                                                                </td>
                                                            </tr>
                                                            <tr>
                                                                <td style="width: 20px;"></td>
                                                                <td style="width: 60px;" valign="top">
                                                                    <asp:Label ID="lblCarrier" runat="server" Text="Carrier: " CssClass="cssLabelValign"></asp:Label>
                                                                </td>
                                                                <td style="width: 340px;" valign="top">
                                                                    <telerik:RadTextBox ID="rtbValCarrier" runat="server" ReadOnly="true" SkinID="clsPreAuthrtbFont"
                                                                        Width="320px" ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                                                    </telerik:RadTextBox>
                                                                </td>
                                                                <td style="width: 60px;" valign="top">
                                                                    <asp:Label ID="lblrwOwner" runat="server" Text="Owner: " CssClass="cssLabelValign"></asp:Label>
                                                                </td>
                                                                <td style="width: 340px;" valign="top">
                                                                    <telerik:RadTextBox ID="rtbOwner" runat="server" ReadOnly="true" SkinID="clsPreAuthrtbFont"
                                                                        Width="320px" ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                                                    </telerik:RadTextBox>
                                                                </td>
                                                                <td style="width: 70px;" valign="top">
                                                                    <asp:Label ID="lblrwStartDate" runat="server" Text="Start Date: " CssClass="cssLabelValign"></asp:Label>
                                                                </td>
                                                                <td valign="top" style="float: left;">
                                                                    <telerik:RadTextBox ID="rtbStartDate" runat="server" ReadOnly="true" Enabled="false"
                                                                        Width="80px" ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                                                    </telerik:RadTextBox>
                                                                    <asp:Label ID="lblState" runat="server" Text="State: " CssClass="csslblStateValignWidth" Width="40px"></asp:Label>
                                                                    <telerik:RadTextBox ID="rtbState" runat="server" ReadOnly="true" Enabled="false" CssClass="cssrtbStateValignWidth"
                                                                        Width="50px" ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                                                    </telerik:RadTextBox>
                                                                </td>
                                                            </tr>
                                                            <tr>
                                                                <td style="width: 20px;"></td>
                                                                <td valign="top" style="width: 100px;">
                                                                    <asp:Label ID="lblApplicableFor" runat="server" Text="Applicable For:" Style="vertical-align: top;"></asp:Label>
                                                                </td>
                                                                <td valign="top">
                                                                    <telerik:RadTextBox ID="rtbApplicableFor" runat="server" Width="320px" ReadOnly="true"
                                                                        SkinID="clsPreAuthrtbFont" ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                                                    </telerik:RadTextBox>
                                                                </td>
                                                                <td valign="top" colspan="2">
                                                                    <table>
                                                                        <tr>
                                                                            <td valign="top">
                                                                                <telerik:RadButton ID="rbGrpAttach" runat="server" Text="Attached Documents" AutoPostBack="false" Width="140px"
                                                                                    OnClientClicked="rbGrpAttach_OnClientClicked">
                                                                                </telerik:RadButton>
                                                                            </td>
                                                                            <td valign="top">
                                                                                <telerik:RadButton ID="rbGrpCredNotes" runat="server" Text="Credential Notes" AutoPostBack="false" Width="130px"
                                                                                    OnClientClicked="rbGrpCredNotes_OnClientClicked">
                                                                                </telerik:RadButton>
                                                                            </td>
                                                                            <td valign="top">
                                                                                <telerik:RadButton ID="rbGrpCarrierHold" runat="server" Text="Carrier Hold" AutoPostBack="false" Width="100px"
                                                                                    OnClientClicked="rbGrpCarrierHold_OnClientClicked">
                                                                                </telerik:RadButton>
                                                                            </td>
                                                                        </tr>
                                                                    </table>
                                                                </td>
                                                                <td valign="top" colspan="2">
                                                                    <asp:CheckBox ID="cbManualCreated" runat="server" Enabled="false" Text="Manually Created" Style="vertical-align: top" />
                                                                </td>
                                                            </tr>
                                                        </table>
                                                    </td>
                                                </tr>
                                            </table>
                                        </td>
                                    </tr>
                                </table>
                                <table>
                                    <tr>
                                        <td valign="top">
                                            <table class="clsBorderTd">
                                                <tr>
                                                    <td class="radHeadTxt" valign="top" colspan="3">
                                                        <asp:Label ID="lblOnboardResponse" runat="server" Text="Onboard Response"></asp:Label>
                                                    </td>
                                                </tr>
                                                <tr>
                                                    <td valign="top">
                                                        <table>
                                                            <tr>
                                                                <td valign="top">
                                                                    <asp:ImageButton ID="ibFindResponse" runat="server" ImageUrl="~/Picture/FindImage.jpg"
                                                                        Style="vertical-align: top;" Width="18px" ToolTip="Search Response" OnClientClick=" return ibFindResponse_OnClientClick(this);" />
                                                                </td>
                                                                <td valign="top">
                                                                    <asp:Label ID="lblResponse" runat="server" Text="Response:" CssClass="cssLabelValign"></asp:Label>
                                                                </td>
                                                                <td valign="top">
                                                                    <telerik:RadTextBox ID="rtbResponse" runat="server" ReadOnly="true" AutoPostBack="false" Style="vertical-align: top;"
                                                                        Width="700px" ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);" CssClass="cssLabelValign">
                                                                    </telerik:RadTextBox>
                                                                    <asp:Label ID="lblMandateResponse" runat="server" Text="*" ForeColor="Red" CssClass="cssLabelValign"></asp:Label>
                                                                    <asp:ImageButton ID="imgHelpText" runat="server" ImageUrl="~/Picture/helpIcon.jpg" CssClass="cssLabelValign"
                                                                        ToolTip="Help Text" Width="20px" OnClientClick="return imgHelpText_OnClientClick(this)" />
                                                                </td>
                                                                <td valign="top" style="width: 100px;">
                                                                    <asp:Label ID="lblFollowupDate" runat="server" Text="FollowUp Date:" CssClass="cssLabelValign"></asp:Label>
                                                                </td>
                                                                <td style="width: 100px;" valign="top">
                                                                    <telerik:RadDatePicker ID="rdpfollowupDate" Width="100px" runat="server" SkinID="clsPreAuthrtbFont"
                                                                        DateInput-DateFormat="MM-dd-yyyy">
                                                                        <DateInput ID="diFollowup" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                                            TabIndex="8">
                                                                        </DateInput>
                                                                    </telerik:RadDatePicker>
                                                                </td>
                                                            </tr>
                                                            <tr>
                                                                <td valign="top"></td>
                                                                <td align="left" valign="top" style="width: 100px;">
                                                                    <asp:Label ID="lblTitlenxtProcess" runat="server" CssClass="cssLabelValign"></asp:Label>
                                                                </td>
                                                                <td align="left" valign="top" style="width: 750px;">
                                                                    <telerik:RadTextBox ID="rtbNxtOnboardTask" runat="server" Width="700px" ReadOnly="true"
                                                                        SkinID="clsPreAuthrtbFont" ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                                                    </telerik:RadTextBox>
                                                                </td>
                                                                <td valign="top">
                                                                    <asp:Label ID="lblReportDesc" runat="server" Text="Report Desc: " CssClass="cssLabelValign" ReadOnly="true"></asp:Label>
                                                                </td>
                                                                <td valign="top">
                                                                    <telerik:RadTextBox ID="rtbReportDesc" runat="server" Width="200px" MaxLength="20" ReadOnly="true"
                                                                        SkinID="clsPreAuthrtbFont" ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                                                    </telerik:RadTextBox>
                                                                </td>
                                                            </tr>
                                                            <tr>
                                                                <td valign="top"></td>
                                                                <td valign="top" colspan="5">
                                                                    <table>
                                                                        <tr>
                                                                            <td valign="top" style="width: 135px;">
                                                                                <asp:Label ID="lblNetworkStatus" runat="server" Text="Network Status: " CssClass="cssLabelValign"></asp:Label>
                                                                            </td>
                                                                            <td valign="top">
                                                                                <asp:Label ID="lblNotes" runat="server" Text="Notes: " CssClass="cssLabelValign"></asp:Label>
                                                                            </td>
                                                                        </tr>
                                                                        <tr>
                                                                            <td valign="top" style="width: 427px">
                                                                                <telerik:RadTextBox ID="rtbNetworkStatus" runat="server" Width="465px" MaxLength="80" TextMode="MultiLine" Height="60px"
                                                                                    TabIndex="10">
                                                                                </telerik:RadTextBox>
                                                                            </td>
                                                                            <td valign="top">
                                                                                <telerik:RadTextBox ID="rtbNotes" runat="server" Width="100%" MaxLength="4000" TabIndex="11" Height="60px"
                                                                                    TextMode="MultiLine" Style="vertical-align: middle;">
                                                                                </telerik:RadTextBox>
                                                                                </br>
                                                                            <asp:RequiredFieldValidator ID="rfvMandateNotes" runat="server" Display="Dynamic"
                                                                                ControlToValidate="rtbNotes" ErrorMessage="Please enter Notes" ForeColor="Red"></asp:RequiredFieldValidator>
                                                                            </td>
                                                                        </tr>
                                                                        <tr>
                                                                            <td colspan="2">
                                                                                <table>
                                                                                    <tr>
                                                                                        <td valign="top" style="width: 555px">
                                                                                            <telerik:RadGrid ID="rgListOfAttach" runat="server" AllowSorting="false" AutoGenerateColumns="false" Width="100%" PageSize="100">
                                                                                                <ClientSettings EnablePostBackOnRowClick="false">
                                                                                                    <Selecting AllowRowSelect="true" />
                                                                                                    <ClientEvents OnCommand="rgListOfAttach_OnCommand" OnGridCreated="rgListOfAttach_OnGridCreated" OnRowDataBound="rgListOfAttach_OnRowDataBound" />
                                                                                                </ClientSettings>
                                                                                                <MasterTableView HeaderStyle-HorizontalAlign="Center" AllowMultiColumnSorting="true"
                                                                                                    AutoGenerateColumns="false" CommandItemDisplay="Top" ClientDataKeyNames="att_id">
                                                                                                    <NoRecordsTemplate>
                                                                                                        <div style="text-align: left; height: 35px;">
                                                                                                            No records to display
                                                                                                        </div>
                                                                                                    </NoRecordsTemplate>
                                                                                                    <CommandItemTemplate>
                                                                                                        <table id="tblCmdItmProcess" runat="server" width="100%">
                                                                                                            <tr>
                                                                                                                <td style="width: 20px" valign="top">
                                                                                                                    <asp:Label Text="Documents Required" ID="lblDocReq" runat="server" SkinID="NoBold"></asp:Label>
                                                                                                                </td>
                                                                                                            </tr>
                                                                                                        </table>
                                                                                                    </CommandItemTemplate>
                                                                                                    <Columns>
                                                                                                        <telerik:GridTemplateColumn HeaderText="" ItemStyle-VerticalAlign="Top" Display="true"
                                                                                                            AllowFiltering="false" AllowSorting="false" UniqueName="imgViewIcon">
                                                                                                            <ItemTemplate>
                                                                                                                <asp:ImageButton ID="imgViewIcon" runat="server" ToolTip="View Workflow Chart" ImageUrl="~/Picture/ViewIcon.png"
                                                                                                                    OnClientClick="return imgViewIcon_OnClientClick(this);" Width="18px" Style="cursor: pointer"
                                                                                                                    Height="18px" />
                                                                                                            </ItemTemplate>
                                                                                                            <HeaderStyle Width="50px" HorizontalAlign="Center"></HeaderStyle>
                                                                                                            <ItemStyle Width="50px" HorizontalAlign="Center" />
                                                                                                        </telerik:GridTemplateColumn>
                                                                                                        <telerik:GridBoundColumn HeaderText="Type" UniqueName="att_typ_code" DataField="att_typ_code"
                                                                                                            HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true"
                                                                                                            HeaderStyle-VerticalAlign="Middle" SortExpression="att_typ_code">
                                                                                                            <ItemStyle HorizontalAlign="left" Wrap="true" VerticalAlign="Top" />
                                                                                                        </telerik:GridBoundColumn>
                                                                                                        <telerik:GridBoundColumn HeaderText="Description" UniqueName="description" DataField="description"
                                                                                                            HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true"
                                                                                                            HeaderStyle-VerticalAlign="Middle" SortExpression="description">
                                                                                                            <ItemStyle HorizontalAlign="left" Wrap="true" VerticalAlign="Top" />
                                                                                                        </telerik:GridBoundColumn>
                                                                                                    </Columns>
                                                                                                </MasterTableView>
                                                                                            </telerik:RadGrid>
                                                                                        </td>
                                                                                        <td valign="top" style="width: 600px;">
                                                                                            <telerik:RadGrid ID="rgAttachDocument" runat="server" AllowSorting="false" AllowFilteringByColumn="false"
                                                                                                Width="100%" CommandItemDisplay="Top" AllowAutomaticDeletes="true" AllowAutomaticInserts="true">
                                                                                                <ClientSettings>
                                                                                                    <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                                                                                    <Selecting AllowRowSelect="true" />
                                                                                                    <ClientEvents OnCommand="rgAttachDocument_OnCommand" OnGridCreated="rgAttachDocument_OnGridCreated" OnBatchEditOpened="rgAttachDocument_OnBatchEditOpened"
                                                                                                        OnBatchEditClosed="rgAttachDocument_OnBatchEditClosed" />
                                                                                                </ClientSettings>
                                                                                                <MasterTableView AutoGenerateColumns="false" AllowMultiColumnSorting="true" CommandItemDisplay="Top" EditMode="Batch" TableLayout="Fixed">
                                                                                                    <BatchEditingSettings EditType="Row" OpenEditingEvent="MouseUp" />
                                                                                                    <NoRecordsTemplate>
                                                                                                        <div style="text-align: left">
                                                                                                            No records to display
                                                                                                        </div>
                                                                                                    </NoRecordsTemplate>
                                                                                                    <CommandItemTemplate>
                                                                                                        <table id="tblCmdItmResponse" runat="server" width="100%">
                                                                                                            <tr>
                                                                                                                <td style="width: 20px;">
                                                                                                                    <asp:ImageButton ID="ibAddAttachDoc" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                                                                                        ToolTip="Attach Document" OnClientClick="return ibAddAttachDoc_OnClientClick(this); " />
                                                                                                                </td>
                                                                                                                <td style="white-space: nowrap;">
                                                                                                                    <asp:LinkButton ID="lnkAddAttachDoc" runat="server" Text="Attach Document" SkinID="NoBold"
                                                                                                                        OnClientClick="return ibAddAttachDoc_OnClientClick(this);"></asp:LinkButton>
                                                                                                                </td>
                                                                                                            </tr>
                                                                                                        </table>
                                                                                                    </CommandItemTemplate>
                                                                                                    <Columns>
                                                                                                        <telerik:GridTemplateColumn HeaderText="Type" DataField="att_type" UniqueName="att_type" SortExpression="att_type"
                                                                                                            CurrentFilterFunction="StartsWith" FilterControlAltText="Filter att_type column"
                                                                                                            AutoPostBackOnFilter="true" FilterControlWidth="42px">
                                                                                                            <EditItemTemplate>
                                                                                                                <asp:Label ID="lbatt_type" runat="server" SkinID="NoBold"></asp:Label>
                                                                                                            </EditItemTemplate>
                                                                                                            <ClientItemTemplate>
                                                                                                                #= att_type #
                                                                                                            </ClientItemTemplate>
                                                                                                            <HeaderStyle Width="80px" Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" />
                                                                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="true" Width="80px" />
                                                                                                        </telerik:GridTemplateColumn>
                                                                                                        <telerik:GridTemplateColumn HeaderText="Description" DataField="att_description" UniqueName="att_description" SortExpression="att_description"
                                                                                                            CurrentFilterFunction="StartsWith" FilterControlAltText="Filter att_description column"
                                                                                                            AutoPostBackOnFilter="true" FilterControlWidth="42px">
                                                                                                            <EditItemTemplate>
                                                                                                                <asp:Label ID="lbatt_description" runat="server" SkinID="NoBold"></asp:Label>
                                                                                                            </EditItemTemplate>
                                                                                                            <ClientItemTemplate>
                                                                                                                #= att_description #
                                                                                                            </ClientItemTemplate>
                                                                                                            <HeaderStyle Width="80px" Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" />
                                                                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="true" Width="80px" />
                                                                                                        </telerik:GridTemplateColumn>
                                                                                                        <telerik:GridTemplateColumn HeaderText="Filename" DataField="att_filename" UniqueName="att_filename" SortExpression="att_filename"
                                                                                                            CurrentFilterFunction="StartsWith" FilterControlAltText="Filter att_filename column"
                                                                                                            AutoPostBackOnFilter="true" FilterControlWidth="42px">
                                                                                                            <EditItemTemplate>
                                                                                                                <asp:Label ID="lbatt_filename" runat="server" SkinID="NoBold"></asp:Label>
                                                                                                            </EditItemTemplate>
                                                                                                            <ClientItemTemplate>
                                                                                                                #= att_filename #
                                                                                                            </ClientItemTemplate>
                                                                                                            <HeaderStyle Width="80px" Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" />
                                                                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="true" Width="80px" />
                                                                                                        </telerik:GridTemplateColumn>
                                                                                                        <telerik:GridTemplateColumn DataField="att_typ_id" HeaderText="" SortExpression="att_typ_id"
                                                                                                            UniqueName="att_typ_id">
                                                                                                            <EditItemTemplate>
                                                                                                                <asp:Label ID="lblEdatt_typ_id" runat="server" SkinID="NoBold"></asp:Label>
                                                                                                            </EditItemTemplate>
                                                                                                            <ItemTemplate>
                                                                                                                <asp:Label ID="lblatt_typ_id" runat="server" SkinID="NoBold"></asp:Label>
                                                                                                            </ItemTemplate>
                                                                                                            <HeaderStyle Width="0px" VerticalAlign="Top" HorizontalAlign="Center" Wrap="false" />
                                                                                                            <ItemStyle HorizontalAlign="Center" Width="0px" VerticalAlign="Top" />
                                                                                                        </telerik:GridTemplateColumn>
                                                                                                        <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" Text="Delete"
                                                                                                            UniqueName="Delete">
                                                                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="5%" />
                                                                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="5%" />
                                                                                                        </telerik:GridButtonColumn>
                                                                                                    </Columns>
                                                                                                </MasterTableView>
                                                                                            </telerik:RadGrid>
                                                                                        </td>
                                                                                    </tr>
                                                                                </table>
                                                                            </td>
                                                                        </tr>
                                                                    </table>
                                                                </td>
                                                            </tr>
                                                        </table>
                                                    </td>
                                                    <td valign="top" style="padding-top: 100px">
                                                        <table>
                                                            <tr>
                                                                <td>
                                                                    <asp:Label ID="lblMandateNotes" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                                </td>
                                                            </tr>
                                                        </table>
                                                    </td>
                                                    <td>
                                                        <table>
                                                            <tr>
                                                                <td valign="top">
                                                                    <telerik:RadButton ID="rbTxnSave" runat="server" ToolTip="Save" Text="Save" AutoPostBack="false"
                                                                        Width="70px" ValidationGroup="vgOnboardQueue" TabIndex="12" OnClientClicking="rbTxnSave_OnClientClicking"
                                                                        OnClientClicked="rbTxnSave_OnClientClicked">
                                                                    </telerik:RadButton>
                                                                </td>
                                                            </tr>
                                                            <tr>
                                                                <td valign="top">
                                                                    <telerik:RadButton ID="rbClearAll" runat="server" ToolTip="Clear All" Text="Clear All"
                                                                        Width="70px" AutoPostBack="false" OnClientClicked="rbClearAll_OnClientClicked" TabIndex="13">
                                                                    </telerik:RadButton>
                                                                </td>
                                                            </tr>
                                                            <tr>
                                                                <td valign="top">
                                                                    <telerik:RadButton ID="rbClose" runat="server" ToolTip="Close" Text="Close" AutoPostBack="false"
                                                                        Width="70px" TabIndex="14" OnClientClicked="rbClose_OnClientClicked">
                                                                    </telerik:RadButton>
                                                                </td>
                                                            </tr>
                                                        </table>
                                                    </td>
                                                </tr>
                                            </table>
                                        </td>
                                    </tr>
                                </table>
                                <table width="100%">
                                    <tr>
                                        <td>
                                            <table id="tblRelatedTaskProc" runat="server" width="100%">
                                                <tr>
                                                    <td>
                                                        <table id="tblRelatedTask" runat="server" class="clsBorderTd">
                                                            <tr>
                                                                <td valign="top">
                                                                    <asp:Label ID="lblTxnHistory" runat="server" ForeColor="BlueViolet" Text="Task History"
                                                                        Style="font: 11pt;"></asp:Label>
                                                                </td>
                                                            </tr>
                                                            <tr>
                                                                <td valign="top">
                                                                    <telerik:RadGrid ID="rgTaskTxnDtls" runat="server" AllowSorting="false" AutoGenerateColumns="false"
                                                                        PageSize="50" AllowMultiColumnSorting="true">
                                                                        <ClientSettings EnablePostBackOnRowClick="false">
                                                                            <Scrolling AllowScroll="true" UseStaticHeaders="true" FrozenColumnsCount="4" />
                                                                            <Selecting AllowRowSelect="true" />
                                                                            <ClientEvents OnCommand="rgTaskTxnDtls_OnCommand" OnGridCreated="rgTaskTxnDtls_GridCreated"
                                                                                OnRowDataBound="rgTaskTxnDtls_OnRowDataBound" />
                                                                        </ClientSettings>
                                                                        <MasterTableView HeaderStyle-HorizontalAlign="Center" AllowMultiColumnSorting="true"
                                                                            AutoGenerateColumns="false" ClientDataKeyNames="wf_task_txn_dtl_id,task_desc,att_id">
                                                                            <NoRecordsTemplate>
                                                                                <div style="text-align: left">
                                                                                    No records to display
                                                                                </div>
                                                                            </NoRecordsTemplate>
                                                                            <Columns>
                                                                                <telerik:GridTemplateColumn HeaderText="" AllowFiltering="false" Display="true" UniqueName="imgRelatedTaskAttment">
                                                                                    <ItemTemplate>
                                                                                        <asp:ImageButton ID="ibTaskDtlAttment" runat="server" ToolTip="Attachments" ImageUrl="~/Picture/paper_clip.png"
                                                                                            Width="18px" Height="18px" OnClientClick="return ibTaskDtlAttment_OnClientClick(this);" />
                                                                                    </ItemTemplate>
                                                                                    <HeaderStyle VerticalAlign="Top" HorizontalAlign="Center" Font-Bold="true" Width="40px" />
                                                                                    <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" Font-Bold="false" Width="40px" />
                                                                                </telerik:GridTemplateColumn>
                                                                                <telerik:GridDateTimeColumn DataField="resolvedon" HeaderText="Resolved Date" DataFormatString="{0:MM-dd-yyyy}"
                                                                                    DataType="System.DateTime" PickerType="none" SortExpression="resolvedon" HeaderStyle-Width="120px"
                                                                                    UniqueName="resolvedon" AutoPostBackOnFilter="true">
                                                                                    <ItemStyle Font-Bold="false" VerticalAlign="Top" HorizontalAlign="Center"
                                                                                        Wrap="false" />
                                                                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" VerticalAlign="Top"
                                                                                        Wrap="true" />
                                                                                </telerik:GridDateTimeColumn>
                                                                                <telerik:GridBoundColumn HeaderText="Response" UniqueName="response_desc" DataField="response_desc"
                                                                                    HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true"
                                                                                    HeaderStyle-VerticalAlign="Middle" SortExpression="response">
                                                                                    <ItemStyle HorizontalAlign="left" Wrap="true" VerticalAlign="Top" />
                                                                                </telerik:GridBoundColumn>
                                                                                <telerik:GridBoundColumn HeaderText="Resolver" UniqueName="resolverName" DataField="resolverName"
                                                                                    HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true"
                                                                                    HeaderStyle-VerticalAlign="Middle" SortExpression="resolverName">
                                                                                    <ItemStyle HorizontalAlign="left" Wrap="true" VerticalAlign="Top" />
                                                                                </telerik:GridBoundColumn>
                                                                                <telerik:GridBoundColumn HeaderText="Network Status" UniqueName="network_status" DataField="network_status"
                                                                                    HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true"
                                                                                    HeaderStyle-VerticalAlign="Middle" SortExpression="network_status">
                                                                                    <ItemStyle HorizontalAlign="left" Wrap="true" VerticalAlign="Top" />
                                                                                </telerik:GridBoundColumn>
                                                                                <telerik:GridBoundColumn HeaderText="Notes" UniqueName="notes" DataField="notes"
                                                                                    HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true"
                                                                                    HeaderStyle-VerticalAlign="Middle" SortExpression="notes">
                                                                                    <ItemStyle HorizontalAlign="left" Wrap="true" VerticalAlign="Top" />
                                                                                </telerik:GridBoundColumn>
                                                                                <telerik:GridBoundColumn HeaderText="Process/Task" DataField="task_desc" HeaderStyle-HorizontalAlign="Center"
                                                                                    HeaderStyle-Font-Bold="true" UniqueName="task_desc"
                                                                                    HeaderStyle-VerticalAlign="Middle" SortExpression="task_desc">
                                                                                    <ItemStyle HorizontalAlign="left" Wrap="true" VerticalAlign="Top" />
                                                                                </telerik:GridBoundColumn>
                                                                                <telerik:GridBoundColumn HeaderText="Term Reason" UniqueName="termed_reason" DataField="termed_reason"
                                                                                    HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true"
                                                                                    HeaderStyle-VerticalAlign="Middle" SortExpression="response">
                                                                                    <ItemStyle HorizontalAlign="left" Wrap="true" VerticalAlign="Middle" />
                                                                                </telerik:GridBoundColumn>
                                                                                <telerik:GridTemplateColumn DataField="dtl_manual_create_flag" HeaderText="Manually Created?"
                                                                                    AutoPostBackOnFilter="true" SortExpression="dtl_manual_create_flag" FilterControlAltText="Filter dtl_manual_create_flag column"
                                                                                    UniqueName="dtl_manual_create_flag" FilterControlWidth="10%">
                                                                                    <ItemTemplate>
                                                                                        <asp:CheckBox ID="cbdetmnlCreFlag" runat="server" Enabled="false" />
                                                                                    </ItemTemplate>
                                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="true" Width="100px"
                                                                                        Font-Bold="true" />
                                                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Width="100px" />
                                                                                </telerik:GridTemplateColumn>
                                                                            </Columns>
                                                                        </MasterTableView>
                                                                    </telerik:RadGrid>
                                                                </td>
                                                            </tr>
                                                        </table>
                                                    </td>
                                                </tr>
                                                <tr>
                                                    <td>
                                                        <table id="tblRelatedProc" runat="server" class="clsBorderTd">
                                                            <tr>
                                                                <td valign="top">
                                                                    <asp:Label ID="lblRelatedTask" runat="server" ForeColor="BlueViolet" Text="Process History"
                                                                        Style="font: 11pt;"></asp:Label>
                                                                </td>
                                                            </tr>
                                                            <tr>
                                                                <td style="padding-top: 0px" valign="top">
                                                                    <table style="table-layout: fixed">
                                                                        <tr>
                                                                            <td valign="top">
                                                                                <telerik:RadGrid ID="rgRelatedTask" runat="server" AllowSorting="false" AutoGenerateColumns="false"
                                                                                    PageSize="150" Width="100%">
                                                                                    <ClientSettings EnablePostBackOnRowClick="false">
                                                                                        <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                                                                        <Selecting AllowRowSelect="true" />
                                                                                        <ClientEvents OnCommand="rgRelatedTask_OnCommand" OnGridCreated="rgRelatedTask_OnGridCreated"
                                                                                            OnRowDataBound="rgRelatedTask_OnRowDataBound" />
                                                                                    </ClientSettings>
                                                                                    <MasterTableView HeaderStyle-HorizontalAlign="Center" AllowMultiColumnSorting="true"
                                                                                        AutoGenerateColumns="false" ClientDataKeyNames="wf_task_txn_id, task_desc">
                                                                                        <NoRecordsTemplate>
                                                                                            <div style="text-align: left">
                                                                                                No records to display
                                                                                            </div>
                                                                                        </NoRecordsTemplate>
                                                                                        <Columns>
                                                                                            <telerik:GridTemplateColumn ItemStyle-VerticalAlign="Top" AllowFiltering="false">
                                                                                                <ItemTemplate>
                                                                                                    <asp:ImageButton ID="imgResponse" runat="server" ToolTip="Task History" Width="20px"
                                                                                                        Height="20px" ImageUrl="~/Picture/History.jpg" OnClientClick="return imgResponse_OnClientClick(this);" />
                                                                                                </ItemTemplate>
                                                                                                <ClientItemTemplate> 
                                                                                                </ClientItemTemplate>
                                                                                                <HeaderStyle VerticalAlign="Top" Wrap="false" Width="50px" />
                                                                                                <ItemStyle HorizontalAlign="Center" Wrap="false" Width="50px" />
                                                                                            </telerik:GridTemplateColumn>
                                                                                            <telerik:GridBoundColumn HeaderText="Entity" DataField="entity_type" UniqueName="entity_type"
                                                                                                SortExpression="task_desc">
                                                                                                <ItemStyle HorizontalAlign="left" Wrap="true" />
                                                                                                <HeaderStyle VerticalAlign="Top" Wrap="false" HorizontalAlign="Center" Font-Bold="true" />
                                                                                            </telerik:GridBoundColumn>
                                                                                            <telerik:GridBoundColumn HeaderText="Task" DataField="task_desc" UniqueName="task_desc"
                                                                                                SortExpression="task_desc">
                                                                                                <ItemStyle HorizontalAlign="left" Wrap="true" Width="25%" />
                                                                                                <HeaderStyle VerticalAlign="Top" Wrap="false" HorizontalAlign="Center" Width="25%"
                                                                                                    Font-Bold="true" />
                                                                                            </telerik:GridBoundColumn>
                                                                                            <telerik:GridBoundColumn HeaderText="Start Date" DataField="start_date" UniqueName="start_date"
                                                                                                SortExpression="start_date">
                                                                                                <ItemStyle Font-Bold="false" VerticalAlign="Top" HorizontalAlign="Center"
                                                                                                    Wrap="false" />
                                                                                                <HeaderStyle HorizontalAlign="Center" Font-Bold="true" VerticalAlign="Top"
                                                                                                    Wrap="true" />
                                                                                            </telerik:GridBoundColumn>
                                                                                            <telerik:GridBoundColumn HeaderText="Completion Date" DataField="task_completion_date"
                                                                                                UniqueName="task_completion_date" SortExpression="task_completion_date">
                                                                                                <ItemStyle Font-Bold="false" VerticalAlign="Top" HorizontalAlign="Center"
                                                                                                    Wrap="false" />
                                                                                                <HeaderStyle HorizontalAlign="Center" Font-Bold="true" VerticalAlign="Top"
                                                                                                    Wrap="true" />
                                                                                            </telerik:GridBoundColumn>
                                                                                            <telerik:GridBoundColumn AllowSorting="true" HeaderText="Resolver" SortExpression="ResolvedOwner"
                                                                                                UniqueName="ResolvedOwner" DataField="ResolvedOwner">
                                                                                                <ItemStyle Font-Bold="false" VerticalAlign="Top" HorizontalAlign="left" Wrap="true" />
                                                                                                <HeaderStyle HorizontalAlign="Center" Font-Bold="true" VerticalAlign="Top"
                                                                                                    Wrap="true" />
                                                                                            </telerik:GridBoundColumn>
                                                                                            <telerik:GridBoundColumn HeaderText="Followup Date" DataField="task_followup_date"
                                                                                                UniqueName="task_followup_date" SortExpression="task_followup_date">
                                                                                                <ItemStyle Font-Bold="false" VerticalAlign="Top" HorizontalAlign="Center"
                                                                                                    Wrap="false" />
                                                                                                <HeaderStyle HorizontalAlign="Center" Font-Bold="true" VerticalAlign="Top"
                                                                                                    Wrap="true" />
                                                                                            </telerik:GridBoundColumn>
                                                                                            <telerik:GridBoundColumn AllowSorting="true" HeaderText="Process" DataField="process_desc"
                                                                                                UniqueName="process_desc" SortExpression="process_desc">
                                                                                                <ItemStyle Font-Bold="false" VerticalAlign="Top" HorizontalAlign="left" Wrap="true" Width="25%" />
                                                                                                <HeaderStyle HorizontalAlign="Center" Font-Bold="true" VerticalAlign="Top" Width="25%"
                                                                                                    Wrap="true" />
                                                                                            </telerik:GridBoundColumn>
                                                                                        </Columns>
                                                                                    </MasterTableView>
                                                                                </telerik:RadGrid>
                                                                            </td>
                                                                        </tr>
                                                                    </table>
                                                                </td>
                                                            </tr>
                                                        </table>
                                                    </td>
                                                </tr>
                                            </table>
                                        </td>
                                    </tr>
                                </table>
                            </td>
                        </tr>
                    </table>
                </ContentTemplate>
            </telerik:RadWindow>
            <telerik:RadWindow ID="rwNotes" runat="server" Behaviors="Move" VisibleStatusbar="false"
                Width="550px" Height="200px" Opacity="100" Modal="true" CenterIfModal="true">
                <ContentTemplate>
                    <table id="tblTask" runat="server" style="table-layout: fixed">
                        <tr>
                            <td>
                                <telerik:RadTextBox ID="rtbResponseNotes" runat="server" MaxLength="4000" TextMode="MultiLine"
                                    Width="520" Enabled="false" Height="100px" SkinID="clsPreAuthrtbFont">
                                </telerik:RadTextBox>
                            </td>
                        </tr>
                        <tr>
                            <td align="center" valign="top" style="padding-top: 10px;">
                                <telerik:RadButton ID="rbNotesClose" runat="server" Text="Close" AutoPostBack="false"
                                    OnClientClicking="rbNotesClose_OnClientClicked">
                                </telerik:RadButton>
                            </td>
                        </tr>
                    </table>
                </ContentTemplate>
            </telerik:RadWindow>
            <telerik:RadWindow ID="rwHistory" runat="server" Behaviors="Move,close" Modal="true"
                Opacity="100" Width="1040px" Height="200px" VisibleStatusbar="false" KeepInScreenBounds="true">
                <ContentTemplate>
                    <table id="tblHistory" runat="server" style="table-layout: fixed">
                        <tr style="height: 30px">
                            <td>
                                <telerik:RadGrid ID="rgTaskHistory" runat="server" AllowSorting="false" AutoGenerateColumns="false"
                                    Width="1010px" PageSize="300" AllowMultiColumnSorting="true">
                                    <ClientSettings EnablePostBackOnRowClick="false">
                                        <Scrolling AllowScroll="true" UseStaticHeaders="true" FrozenColumnsCount="3" ScrollHeight="100px" />
                                        <Selecting AllowRowSelect="true" />
                                        <ClientEvents OnCommand="rgTaskHistory_OnCommand" OnGridCreated="rgTaskHistory_GridCreated"
                                            OnRowDataBound="rgTaskHistory_OnRowDataBound" />
                                    </ClientSettings>
                                    <MasterTableView HeaderStyle-HorizontalAlign="Center" AllowMultiColumnSorting="true"
                                        AutoGenerateColumns="false" ClientDataKeyNames="wf_task_txn_dtl_id,task_desc">
                                        <NoRecordsTemplate>
                                            <div style="text-align: left">
                                                No records to display
                                            </div>
                                        </NoRecordsTemplate>
                                        <Columns>
                                            <telerik:GridTemplateColumn HeaderText="" AllowFiltering="false" Display="true" UniqueName="imgHistoryTaskAttment">
                                                <ItemTemplate>
                                                    <asp:ImageButton ID="ibHisTaskDtlAttment" runat="server" ToolTip="Attachments" ImageUrl="~/Picture/paper_clip.png"
                                                        Width="18px" Height="18px" OnClientClick="return ibHisTaskDtlAttment_OnClientClick(this);" />
                                                </ItemTemplate>
                                                <HeaderStyle VerticalAlign="Top" HorizontalAlign="Center" Font-Bold="true" Width="40px" />
                                                <ItemStyle VerticalAlign="Middle" HorizontalAlign="Center" Font-Bold="false" Width="40px" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridDateTimeColumn DataField="resolvedon" HeaderText="Resolved Date" DataFormatString="{0:MM-dd-yyyy}"
                                                DataType="System.DateTime" PickerType="none" SortExpression="resolvedon" HeaderStyle-Width="120px"
                                                UniqueName="resolvedon" AutoPostBackOnFilter="true">
                                                <ItemStyle Font-Bold="false" VerticalAlign="Middle" HorizontalAlign="Center" Width="150px"
                                                    Wrap="false" />
                                                <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="150px" VerticalAlign="Top"
                                                    Wrap="true" />
                                            </telerik:GridDateTimeColumn>
                                            <telerik:GridBoundColumn HeaderText="Response" UniqueName="response_desc" DataField="response_desc"
                                                HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" HeaderStyle-Width="370px"
                                                HeaderStyle-VerticalAlign="Middle" SortExpression="response">
                                                <ItemStyle HorizontalAlign="left" Width="370px" Wrap="true" VerticalAlign="Middle" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn HeaderText="Resolver" UniqueName="resolverName" DataField="resolverName"
                                                HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" HeaderStyle-Width="120px"
                                                HeaderStyle-VerticalAlign="Middle" SortExpression="resolverName">
                                                <ItemStyle HorizontalAlign="left" Width="120px" Wrap="true" VerticalAlign="Middle" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridTemplateColumn DataField="dtl_manual_create_flag" HeaderText="Manually Created?"
                                                AutoPostBackOnFilter="true" SortExpression="dtl_manual_create_flag" FilterControlAltText="Filter dtl_manual_create_flag column"
                                                UniqueName="dtl_manual_create_flag" FilterControlWidth="10%">
                                                <ItemTemplate>
                                                    <asp:CheckBox ID="cbtaskhisdetmnlCreFlag" runat="server" Enabled="false" />
                                                </ItemTemplate>
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="true" Width="100px"
                                                    Font-Bold="true" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Width="100px" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridBoundColumn HeaderText="Network Status" UniqueName="network_status" DataField="network_status"
                                                HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" HeaderStyle-Width="200px"
                                                HeaderStyle-VerticalAlign="Middle" SortExpression="network_status">
                                                <ItemStyle HorizontalAlign="left" Width="200px" Wrap="true" VerticalAlign="Middle" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn HeaderText="Notes" UniqueName="notes" DataField="notes"
                                                HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" HeaderStyle-Width="370px"
                                                HeaderStyle-VerticalAlign="Middle" SortExpression="notes">
                                                <ItemStyle HorizontalAlign="left" Width="370px" Wrap="true" VerticalAlign="Middle" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn HeaderText="Process/Task" DataField="task_desc" HeaderStyle-HorizontalAlign="Center"
                                                HeaderStyle-Font-Bold="true" UniqueName="task_desc" HeaderStyle-Width="320px"
                                                HeaderStyle-VerticalAlign="Middle" SortExpression="task_desc">
                                                <ItemStyle HorizontalAlign="left" Width="320px" Wrap="true" VerticalAlign="Middle" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn HeaderText="Term Reason" UniqueName="termed_reason" DataField="termed_reason"
                                                HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" HeaderStyle-Width="370px"
                                                HeaderStyle-VerticalAlign="Middle" SortExpression="response">
                                                <ItemStyle HorizontalAlign="left" Width="370px" Wrap="true" VerticalAlign="Middle" />
                                            </telerik:GridBoundColumn>
                                        </Columns>
                                    </MasterTableView>
                                </telerik:RadGrid>
                            </td>
                        </tr>
                    </table>
                </ContentTemplate>
            </telerik:RadWindow>
            <telerik:RadWindow ID="rwResponseDtls" runat="server" Behaviors="Move,Close" Modal="true"
                DestroyOnClose="true" Opacity="100" VisibleStatusbar="false" KeepInScreenBounds="true"
                Width="1140px" CenterIfModal="true">
                <ContentTemplate>
                    <table id="tblResponseDtls" runat="server" width="100%">
                        <tr>
                            <td align="center">
                                <telerik:RadGrid ID="rgResponseDtls" runat="server" AllowFilteringByColumn="false"
                                    AllowMultiRowSelection="false" AllowSorting="false" Width="100%">
                                    <ClientSettings Selecting-AllowRowSelect="true">
                                        <Selecting EnableDragToSelectRows="false" />
                                        <Scrolling AllowScroll="True" UseStaticHeaders="True" FrozenColumnsCount="0" />
                                        <ClientEvents OnRowSelected="rgResponseDtls_OnRowSelected" OnCommand="function(){}"
                                            OnGridCreated="rgResponseDtls_OnGridCreated" />
                                    </ClientSettings>
                                    <MasterTableView AllowMultiColumnSorting="true" AutoGenerateColumns="False" CommandItemDisplay="None"
                                        Width="100%" ClientDataKeyNames="wf_resp_id,response_desc,report_desc,followup_days,help_text,followupdesc,next_title">
                                        <NoRecordsTemplate>
                                            <div style="text-align: left">
                                                No records to display
                                            </div>
                                        </NoRecordsTemplate>
                                        <Columns>
                                            <telerik:GridClientSelectColumn ItemStyle-Width="30px" HeaderStyle-Width="30px" ItemStyle-HorizontalAlign="Center">
                                            </telerik:GridClientSelectColumn>
                                            <telerik:GridBoundColumn DataField="response_desc" FilterControlAltText="Filter response_desc column"
                                                HeaderText="Response Desc" SortExpression="response_desc" UniqueName="response_desc">
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="190px" />
                                                <ItemStyle Width="190px" HorizontalAlign="left" VerticalAlign="Top" Wrap="true" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="report_desc" FilterControlAltText="Filter report_desc column"
                                                HeaderText="Report Desc" SortExpression="report_desc" UniqueName="report_desc">
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="170px" />
                                                <ItemStyle Width="170px" HorizontalAlign="left" VerticalAlign="Top" Wrap="true" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="help_text" FilterControlAltText="Filter help_text column"
                                                HeaderText="Help text" SortExpression="help_text" UniqueName="help_text">
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="190px" />
                                                <ItemStyle Width="190px" HorizontalAlign="left" VerticalAlign="Top" Wrap="true" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="followup_days" FilterControlAltText="Filter followup_days column"
                                                HeaderText="Followup Days" SortExpression="followup_days" UniqueName="followup_days">
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="120px" />
                                                <ItemStyle Width="120px" HorizontalAlign="Right" VerticalAlign="Top" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="followupdesc" FilterControlAltText="Filter followupdesc column"
                                                HeaderText="Next Process/Task" SortExpression="followupdesc" UniqueName="followupdesc">
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="180px" />
                                                <ItemStyle Width="180px" HorizontalAlign="left" VerticalAlign="Top" Wrap="true" />
                                            </telerik:GridBoundColumn>
                                        </Columns>
                                    </MasterTableView>
                                </telerik:RadGrid>
                            </td>
                        </tr>
                    </table>
                </ContentTemplate>
            </telerik:RadWindow>
            <telerik:RadWindow ID="rwAttachDocument" runat="server" Behaviors="Move,Close" Modal="true"
                DestroyOnClose="true" Opacity="100" VisibleStatusbar="false" KeepInScreenBounds="true" Height="150px"
                Width="650px" CenterIfModal="true" OnClientClose="rwAttachDocument_OnClientClose">
                <ContentTemplate>
                    <table id="tblAttachDocument" runat="server" style="width: 600px; vertical-align: top;">
                        <tr>
                            <td valign="top">
                                <table width="600px" style="vertical-align: top;">
                                    <tr>
                                        <td valign="top">
                                            <asp:Label ID="lblAttType" runat="server" Text="Type"></asp:Label>
                                        </td>
                                        <td valign="top">
                                            <telerik:RadComboBox ID="rcbAttDocType" runat="server" Width="180px" HighlightTemplatedItems="true"
                                                AutoPostBack="false" ChangeTextOnKeyBoardNavigation="true" TabIndex="501" Filter="StartsWith"
                                                MarkFirstMatch="true" EnableLoadOnDemand="true" OnClientTextChange="rcbAttDocType_OnClientTextChange"
                                                OnClientItemsRequested="rcbAttDocType_OnClientItemsRequested" OnClientItemsRequesting="rcbAttDocType_OnClientItemsRequesting"
                                                OnClientSelectedIndexChanged="rcbAttDocType_OnClientSelectedIndexChanged" DropDownWidth="550px"
                                                DataTextField="att_typ_code" DataValueField="att_typ_id" OnClientKeyPressing="OnClientKeyPressing"
                                                EmptyMessage="Select">
                                                <HeaderTemplate>
                                                    <table width="450px">
                                                        <tr>
                                                            <td align="left" style="width: 100px;">
                                                                <asp:Label ID="lblAttTypeCodeHdr" runat="server" Text="Code"></asp:Label>
                                                            </td>
                                                            <td align="left" style="width: 350px;">
                                                                <asp:Label ID="lblAttTypeDescHdr" runat="server" Text="Description">
                                                                </asp:Label>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </HeaderTemplate>
                                                <ClientItemTemplate>
                                                                <table width="425px">
                                                                    <tr>
                                                                        <td align="left" style="width: 100px;">
                                                                            #= Text #
                                                                        </td>
                                                                        <td align="left" style="width: 325px;">
                                                                            #= Attributes.description #
                                                                        </td>
                                                                    </tr>
                                                                </table>
                                                </ClientItemTemplate>
                                                <WebServiceSettings Method="GetAttachmentType" Path="OnboardTxnMassTerm.aspx">
                                                </WebServiceSettings>
                                            </telerik:RadComboBox>
                                            <br />
                                            <asp:RequiredFieldValidator ID="rfvAttType" runat="server" ControlToValidate="rcbAttDocType"
                                                ForeColor="Red" ValidationGroup="ValidateAttchmt" ErrorMessage="Please select Attachment Type"
                                                Display="Dynamic"></asp:RequiredFieldValidator>
                                        </td>
                                        <td valign="top">
                                            <asp:Label ID="lblDesc" runat="server" Text="Desc"></asp:Label>
                                        </td>
                                        <td>
                                            <telerik:RadTextBox ID="rtbDesc" runat="server" MaxLength="60" TabIndex="503"
                                                Width="300px" ClientEvents-OnKeyPress="RestrictEnterKey" Style="text-transform: uppercase">
                                            </telerik:RadTextBox>
                                            <asp:Label ID="lblAttImpDes" runat="server" Text="*" SkinID="clserror"></asp:Label>
                                            <br />
                                            <asp:RequiredFieldValidator ID="rfvAttDesc" runat="server" EnableClientScript="true"
                                                ControlToValidate="rtbDesc" ForeColor="Red" ValidationGroup="ValidateAttchmt"
                                                ErrorMessage="Please enter Description" Display="Dynamic"></asp:RequiredFieldValidator>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td valign="top">
                                            <asp:Label ID="lblFileName" runat="server" Text="Filename"></asp:Label>
                                        </td>
                                        <td colspan="3">
                                            <telerik:RadAsyncUpload ID="ruAttachment" runat="server" OnClientFileUploadFailed="ruAttachment_OnClientFileUploadFailed"
                                                TabIndex="505" MaxFileInputsCount="1" Width="280px">
                                            </telerik:RadAsyncUpload>
                                            <asp:CustomValidator ID="cvAttachment" runat="server" ClientValidationFunction="validateRadUpload"
                                                Display="Dynamic" ErrorMessage="Please upload the Attachment" ValidateEmptyText="true"
                                                ForeColor="Red" ValidationGroup="ValidateAttchmt">
                                            </asp:CustomValidator>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td align="center" colspan="4">
                                            <telerik:RadButton ID="rbAddAttach" runat="server" AutoPostBack="true"
                                                TabIndex="506" Width="80px" Text="Add" OnClientClicking="rbAddAttach_OnClientClicking">
                                            </telerik:RadButton>
                                            <telerik:RadButton ID="rbCancelAttach" runat="server" Width="80px" AutoPostBack="false"
                                                TabIndex="507" Text="Cancel" OnClientClicked="rbCancelAttach_OnClientClicked">
                                            </telerik:RadButton>
                                        </td>
                                    </tr>
                                </table>
                            </td>
                        </tr>
                    </table>
                </ContentTemplate>
            </telerik:RadWindow>
        </div>
        <div>
            <UC:ucClientAttachments ID="ucClientAttachments" runat="server" />
            <UC:ucOnboardFacilityInfo ID="ucOnboardFacilityInfo" runat="server" />
            <UC:ucOnboardProviderInfo ID="ucOnboardProviderInfo" runat="server" />
            <UC:ucOnboardAthTraInfo ID="ucOnboardAthTraInfo" runat="server" />
            <UC:ucOnboardVWGrpAttach ID="ucOnboardVWGrpAttach" runat="server" />
            <UC:ucOnboardCredNotes ID="ucOnboardCredNotes" runat="server" />
            <UC:ucOnboardHoldClaims ID="ucOnboardHoldClaims" runat="server" />
        </div>
    </form>
</body>
</html>
