<%@ Page Language="VB" AutoEventWireup="false" CodeFile="InjPreAuthQueue.aspx.vb"
    Inherits="PM_InjPreAuthQueueNew" %>

<%@ Register Src="~/Tools/ucPreAuthCueCard.ascx" TagName="ucPreAuthCueCard" TagPrefix="UC" %>
<%@ Register Src="~/Tools/ucInsuranceInfo.ascx" TagName="ucInsuranceInfo" TagPrefix="UC" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmInjPreAuthQueue" runat="server">
    <telerik:RadScriptManager ID="rsmReceipts" runat="server" EnablePageMethods="true">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
            </asp:ScriptReference>
        </Scripts>
    </telerik:RadScriptManager>
    <telerik:RadAjaxLoadingPanel ID="ralInjPreAuthQueue" runat="server">
    </telerik:RadAjaxLoadingPanel>
    <telerik:RadAjaxManager ID="ramInjPreAuthQueue" runat="server" ClientEvents-OnRequestStart="onRequestStart">
         <AjaxSettings>
            <telerik:AjaxSetting AjaxControlID="tblAttachmtDetails">
                <UpdatedControls>
                    <telerik:AjaxUpdatedControl ControlID="tblAttachmtDetails" LoadingPanelID="ralInjPreAuthQueue" />
                    <telerik:AjaxUpdatedControl ControlID="tblAttachmtDtl" />
                </UpdatedControls>
            </telerik:AjaxSetting>
        </AjaxSettings>
        <AjaxSettings>
            <telerik:AjaxSetting AjaxControlID="divInsurance">
                <UpdatedControls>
                    <telerik:AjaxUpdatedControl ControlID="divInsurance" LoadingPanelID="ralInjPreAuthQueue" />
                    <telerik:AjaxUpdatedControl ControlID="hfBindCall" />
                </UpdatedControls>
            </telerik:AjaxSetting>
        </AjaxSettings>        
        <AjaxSettings>
            <telerik:AjaxSetting AjaxControlID="tblAttachDocument">
                <UpdatedControls>
                    <telerik:AjaxUpdatedControl ControlID="tblAttachDocument" LoadingPanelID="ralInjPreAuthQueue" />
                    <telerik:AjaxUpdatedControl ControlID="hfblobfile" />
                    <telerik:AjaxUpdatedControl ControlID="hfFilename" />
                </UpdatedControls>
            </telerik:AjaxSetting>
        </AjaxSettings>        
    </telerik:RadAjaxManager>
    <telerik:RadScriptBlock ID="rsbSportEvent" runat="server">
        <script type="text/javascript">

            var alertFlag = "YES";
            var BatchPreAuthXML = "";          

            function RedirectToWelcomeScreen() {
                var url = location.href;
                var urlparts = url.split("/");
                var refloc = '';
                if (urlparts[2].substr(9, 1) == ":") {
                    refloc = "/" + urlparts[3];
                }
                window.top.location.href = urlparts[0] + "//" + urlparts[2] + refloc + "/WelcomeScreen.aspx";
            }
            $(document).ready(function () { $("input").attr("autocomplete", "off"); });

            function pageLoad() {                
                if ((!$find("<%= rwInsurance.ClientID%>").isVisible()) && ($find("<%= rcbUsers.ClientID%>").get_value() == "")) {
                    BindPreQueueEmptyGrid();
                    $find("<%= ralInjPreAuthQueue.ClientID%>").show("<%= tblPreQueue.ClientID%>");
                    $find("<%= rcbUsers.ClientID%>").requestItems();
                }
                else if (document.getElementById("<%= ucPreAuthCueCard.ClientID%>_rwPreAuthCue_C_ucResponse_hfblobfile").value == "Y") {
                    BindAddAttachments();
                }
                else {
                    $find('<%= ralInjPreAuthQueue.ClientID %>').hide('<%= divInsurance.ClientID %>');
                    $find("<%= ucInsuranceInfo.ClientID%>_rwImageDetails").set_title("Insurance -" + $find("<%= rgPreAuthQueue.ClientID%>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("studentname") + "(" + $find("<%= rgPreAuthQueue.ClientID%>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("schoolname") + ")");
                }
            }

            function onRequestStart(sender, args) {
                if ((args.get_eventTarget().indexOf("lnkFrontImg") >= 0)
                                    || (args.get_eventTarget().indexOf("lnkBackImg") >= 0)
                                    || (args.get_eventTarget().indexOf("lnkViewImage") >= 0)) {
                    args.set_enableAjax(false);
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

            function rcbOnClientKeyPressing(sender, args) {
                if (sender.get_highlightedItem() != null) {
                    if (args.get_domEvent().keyCode == "38" || args.get_domEvent().keyCode == "40") {
                        sender.showDropDown();
                    }
                    if (args.get_domEvent().keyCode == "9" || args.get_domEvent().keyCode == "13") {
                        sender.set_value(sender.get_highlightedItem().get_value());
                    }
                }
            }

            function rcbUsers_OnClientDropDownOpening(sender, args) {
                if ($find("<%= rgPreAuthQueue.ClientID%>").get_batchEditingManager().hasChanges($find("<%= rgPreAuthQueue.ClientID%>").get_masterTableView()) == true) {
                    alert("Please save or cancel changes");
                    args.set_cancel(true);
                }
            }

            function rcbUsers_OnClientItemsRequesting(sender, args) {
                sender.trackChanges();
                var chkUsrShowFollowUp;
                  if (document.getElementById("<%= cbShowFollowUp.ClientID%>").checked == true)
                        chkUsrShowFollowUp = "Y";
                    else
                        chkUsrShowFollowUp = "N";
                args.get_context()["username"] = '<%= Session("Username")%>';                 
                args.get_context()["cbShowFollowUp"] = chkUsrShowFollowUp;
            }

            function rcbUsers_OnClientItemsRequested(sender, args) {
                if (sender.get_items().get_count() != 0) {
                    sender.trackChanges();
                    if (sender.get_value() == "") {
                        if (sender.findItemByValue('<%= Session("org_usr_id")%>') != null) {
                            sender.clearSelection();
                            sender.findItemByValue('<%= Session("org_usr_id")%>').select();
                        }
                        else {
                            sender.showDropDown();
                            $find("<%= ralInjPreAuthQueue.ClientID%>").hide("<%= tblPreQueue.ClientID%>");
                            BindPreQueueEmptyGrid();
                        }
                    }
                    var comboItem = new Telerik.Web.UI.RadComboBoxItem();
                    comboItem.set_text("ALL USERS");
                    comboItem.set_value("0");
                    sender.get_items().insert(0, comboItem);
                    sender.commitChanges();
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
                    $find("<%= ralInjPreAuthQueue.ClientID%>").hide("<%= tblPreQueue.ClientID%>");
                    BindPreQueueEmptyGrid();
                }
            }

            function rcbUsers_OnClientSelectedIndexChanged(sender, args) {
                if (sender.get_value() != "") {
                    $find("<%= ralInjPreAuthQueue.ClientID%>").hide("<%= tblPreQueue.ClientID%>");
                    $find("<%= rgPreAuthQueue.ClientID%>").get_masterTableView().clearSelectedItems();
                    BindrgPreAuthQueue();
                }
            }

            function rgPreAuthQueue_OnGridCreated(sender, args) {
                var browserWinHeight, browserWinWidth;
                if (typeof (window.innerWidth) == 'number') {
                    browserWinHeight = window.innerHeight;
                    browserWinWidth = window.innerWidth;
                }
                else if (document.documentElement && (document.documentElement.clientWidth || document.documentElement.clientHeight)) {
                    browserWinHeight = document.documentElement.clientHeight;
                    browserWinWidth = document.documentElement.clientWidth;
                }
                else if (document.body && (document.body.clientWidth || document.body.clientHeight)) {
                    browserWinHeight = document.body.clientHeight;
                    browserWinWidth = document.body.clientWidth;
                }
                if ($find("<%= rgPreAuthQueue.ClientID%>") != null) {
                    var decidedHt = browserWinHeight - 150;
                    decidedHt = decidedHt * 0.75;
                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                    if (scrollArea != null) {
                        if (decidedHt > dataHeight) {
                            scrollArea.style.height = dataHeight + 17 + "px";
                            $find("<%= rgPreAuthQueue.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                            $find("<%= rgPreAuthQueue.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }
                        else {
                            scrollArea.style.height = decidedHt + "px";
                            $find("<%= rgPreAuthQueue.ClientID %>").GridHeaderDiv.style.marginRight = "17px";
                            $find("<%= rgPreAuthQueue.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }
                    }
                }
                if ($find("<%= rwInsurance.ClientID%>") != null) {
                    $find("<%= rwInsurance.ClientID%>").set_width(browserWinWidth - 75);
                    $find("<%= rwInsurance.ClientID%>").set_height(browserWinHeight - 50);
                }
            }

            function BindPreQueueEmptyGrid() {
                var rgPreAuthQueue = $find("<%= rgPreAuthQueue.ClientID %>").get_masterTableView();
                rgPreAuthQueue.clearSelectedItems();
                rgPreAuthQueue.set_virtualItemCount(0);
                rgPreAuthQueue.set_dataSource(new Array());
                rgPreAuthQueue.dataBind();
                rgPreAuthQueue_OnGridCreated($find("<%= rgPreAuthQueue.ClientID%>"), '');
            }

            function BindrgPreAuthQueue() {
                var rgPreAuthQueue = $find("<%= rgPreAuthQueue.ClientID %>").get_masterTableView();
                if ($find("<%= rgPreAuthQueue.ClientID%>").get_batchEditingManager().hasChanges(rgPreAuthQueue) == false) {
                    var cbShowFollowUp;
                    if (document.getElementById("<%= cbShowFollowUp.ClientID%>").checked == true)
                        cbShowFollowUp = "Y";
                    else
                        cbShowFollowUp = "N";
                    $find("<%= ralInjPreAuthQueue.ClientID%>").show("<%= tblPreQueue.ClientID%>");
                    PageMethods.GetPreAuthQueue($find("<%= rcbUsers.ClientID%>").get_value(), cbShowFollowUp, rgPreAuthQueue.get_currentPageIndex(), rgPreAuthQueue.get_pageSize(),
                                            rgPreAuthQueue.get_sortExpressions().toString(), rgPreAuthQueue.get_filterExpressions().toList(), GetPreAuthQueueSuccess, GetFailure);
                }
                else {
                    alert("Please save or cancel changes");
                }
                return false;
            }

            function GetPreAuthQueueSuccess(result) {
                var rgPreAuthQueue = $find("<%= rgPreAuthQueue.ClientID%>").get_masterTableView();
                if (result.length > 0) {
                    if (result[0].ErrMsg == "SUCCESS") {
                        rgPreAuthQueue.set_virtualItemCount(result[0].RowCount);
                        rgPreAuthQueue.set_dataSource(result);
                        rgPreAuthQueue.dataBind();
                        rgPreAuthQueue_OnGridCreated($find("<%= rgPreAuthQueue.ClientID%>"), '');
                        if (rgPreAuthQueue.get_selectedItems().length == 0)
                            rgPreAuthQueue.selectItem(rgPreAuthQueue.get_dataItems()[0].get_element());
                    }
                    else {
                        $find("<%= ralInjPreAuthQueue.ClientID%>").hide("<%= tblPreQueue.ClientID%>");
                        alert(result[0].ErrMsg);
                        return false;
                    }
                }
                else {
                    BindPreQueueEmptyGrid();
                }
                $find("<%= ralInjPreAuthQueue.ClientID%>").hide("<%= tblPreQueue.ClientID%>");
                return false;
            }

            function cbShowFollowUp_onclick(sender) {               
                if ($find("<%= rgPreAuthQueue.ClientID%>").get_batchEditingManager().hasChanges($find("<%= rgPreAuthQueue.ClientID%>").get_masterTableView()) == true) {
                    alert("Please save or cancel changes");
                    return false;
                }
                if ($find("<%= rcbUsers.ClientID%>").get_value() == "") {
                    alert("Please select a User");
                    return false;
                }
                $find("<%= rcbUsers.ClientID%>").requestItems();
                $find("<%= rgPreAuthQueue.ClientID%>").get_masterTableView().clearSelectedItems();
                BindrgPreAuthQueue();
            }

            function rgPreAuthQueue_OnRowDataBound(sender, args) {
                var Row = sender.get_masterTableView().get_dataItems()[args.get_item().get_itemIndexHierarchical()];
                sender.get_masterTableView().getCellByColumnUniqueName(Row, "imgInsColumn").onclick = function () { imgbtnInsurance_OnClientClick(args.get_item().get_itemIndexHierarchical()); }
                args.get_item().findElement("lblOwner").innerHTML = args.get_dataItem()["Owner"];
            }

            function rgPreAuthQueue_OnCommand(sender, args) {
                args.set_cancel(true);
                if ($find("<%= rcbUsers.ClientID%>").get_value() == "") {
                    alert("Please select a User");
                    return false;
                }
                if ($find("<%= rgPreAuthQueue.ClientID%>").get_batchEditingManager().hasChanges($find("<%= rgPreAuthQueue.ClientID%>").get_masterTableView()) == true) {
                    alert("Please save or cancel changes");
                    return false;
                }
                if ( args.get_commandName() == "Page" || args.get_commandName() == "PageSize" || args.get_commandName() == "Sort") {
                    $find("<%= rgPreAuthQueue.ClientID%>").get_masterTableView().clearSelectedItems();
                    BindrgPreAuthQueue();
                    return false;
                }
            }

            function lbClear_OnClientClick(sender, args) {
                var rgPreAuthQueue = $find("<%= rgPreAuthQueue.ClientID%>");
                var filterRow = $telerik.$(rgPreAuthQueue.get_element()).find(".rgFilterRow");
                $telerik.findElement(filterRow[0], "Owner").value = "";
                $telerik.findElement(filterRow[0], "injurydate").value = "";
                $telerik.findElement(filterRow[0], "injuryid").value = "";
                $telerik.findElement(filterRow[0], "studentname").value = "";
                $telerik.findElement(filterRow[0], "schoolname").value = "";
                $telerik.findElement(filterRow[0], "PriCarrierName").value = "";
                $telerik.findElement(filterRow[0], "policy_number").value = "";
                $telerik.findElement(filterRow[0], "adspreautquetxnid").value = "";                
                $telerik.findElement(filterRow[0], "record_status").value = "";
                $telerik.findElement(filterRow[0], "car_address_1").value = "";
                $telerik.findElement(filterRow[0], "car_address_2").value = "";
                $telerik.findElement(filterRow[0], "car_city").value = "";
                $telerik.findElement(filterRow[0], "car_state").value = "";
                $telerik.findElement(filterRow[0], "car_zip").value = "";
                rgPreAuthQueue.get_masterTableView().get_filterExpressions().clear();
                rgPreAuthQueue.get_masterTableView().clearSelectedItems();
                BindrgPreAuthQueue();
                return false;
            }

            function rcbOwner_OnClientItemsRequesting(sender, args) {
                sender.trackChanges();
                args.get_context()["inj_inc_id"] = $find("<%= rgPreAuthQueue.ClientID%>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("injuryid");
            }

            function rcbOnClientItemsRequested(sender, args) {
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

            function rcbOwner_OnClientDropDownClosed(sender, args) {
                if (sender.get_value() != "") {
                    document.getElementById(sender.get_id().replace("Owner_rcbOwner", "org_usr_id_hfOrgUsrID")).value = sender.get_value();
                }
                else {
                    sender.findItemByValue(document.getElementById(sender.get_id().replace("Owner_rcbOwner", "org_usr_id_hfOrgUsrID")).value).select();
                }
            }

            function rgPreAuthQueue_OnBatchEditCellValueChanged(sender, args) {             
                if (args.get_columnUniqueName() == "org_usr_id") {
                    var dataItem = args.get_row().control;
                    var injuryid = dataItem.getDataKeyValue("injuryid");
                    var adspreautquetxnid = dataItem.getDataKeyValue("adspreautquetxnid");
                    var PreAuthFlag = dataItem.getDataKeyValue("PreAuthFlag");
                    var oldOrgUsrID = dataItem.getDataKeyValue("org_usr_id");
                    var OrgUsrID = args.get_editorValue();
                    var rlbPreAuthQueue = $find("<%= rlbPreAuthQueue.ClientID%>");
                    var matchItem = rlbPreAuthQueue.findItemByValue(adspreautquetxnid);
                    if (matchItem == null) {
                        var item = new Telerik.Web.UI.RadListBoxItem();
                        item.set_text(OrgUsrID + "|" + PreAuthFlag);
                        item.set_value(adspreautquetxnid);
                        rlbPreAuthQueue.trackChanges();
                        rlbPreAuthQueue.get_items().add(item);
                        rlbPreAuthQueue.commitChanges();
                    }
                    else {
                        if (OrgUsrID != oldOrgUsrID)
                            matchItem.set_text(OrgUsrID);
                        else {
                            rlbPreAuthQueue.trackChanges();
                            rlbPreAuthQueue.get_items().remove(matchItem);
                            rlbPreAuthQueue.commitChanges();
                        }
                    }
                }
            }

            function ibSaveChanges_OnClientClick(sender, args) {             
                $find("<%= ralInjPreAuthQueue.ClientID%>").show("<%= tblPreQueue.ClientID%>");
                BatchPreAuthXML = "";
                var rgPreAuthQueue = $find("<%= rgPreAuthQueue.ClientID%>");
                if (rgPreAuthQueue.get_batchEditingManager().hasChanges(rgPreAuthQueue.get_masterTableView()) != true) {
                    $find("<%= ralInjPreAuthQueue.ClientID%>").hide("<%= tblPreQueue.ClientID%>");
                    alert("No changes to save");
                }
                else {
                    var rlbPreAuthQueue = $find("<%= rlbPreAuthQueue.ClientID%>");
                    var listBoxItemCount = rlbPreAuthQueue.get_items().get_count();
                    var listItemIndex, item;
                    for (listItemIndex = 0; listItemIndex < listBoxItemCount; listItemIndex++) {
                        item = rlbPreAuthQueue.getItem(listItemIndex);
                        AppendPreAuthXML(item.get_value(), item.get_text().split("|")[0], item.get_text().split("|")[1].toString());
                    }
                    PageMethods.savePreAuth("<injury_pre_auth>" + BatchPreAuthXML + "</injury_pre_auth>", savePreAuthSuccess, GetFailure);
                }
                return false;
            }

            function AppendPreAuthXML(adspreautquetxnid, OrgUsrID, PreAuthFlag) {              
                BatchPreAuthXML = BatchPreAuthXML + "<preauth_rec>";
                BatchPreAuthXML = BatchPreAuthXML + "<ads_pre_aut_que_txn_id>" + adspreautquetxnid + "</ads_pre_aut_que_txn_id>";
                BatchPreAuthXML = BatchPreAuthXML + "<preauth_org_usr_id>" + OrgUsrID + "</preauth_org_usr_id>";
                BatchPreAuthXML = BatchPreAuthXML + "<preauth_req_flag>" + PreAuthFlag + "</preauth_req_flag>";
                BatchPreAuthXML = BatchPreAuthXML + "</preauth_rec>";
            }

            function savePreAuthSuccess(result) {
                if (result.split("|")[0] != "SUCCESS") {
                    $find("<%= ralInjPreAuthQueue.ClientID%>").hide("<%= tblPreQueue.ClientID%>");
                    alert(result.split("|")[1]);
                }
                else {
                    ClearBatchEditChanges($find("<%= rgPreAuthQueue.ClientID%>"));
                    $find("<%= ralInjPreAuthQueue.ClientID%>").hide("<%= tblPreQueue.ClientID%>");
                    $find("<%= rgPreAuthQueue.ClientID%>").get_masterTableView().clearSelectedItems();
                    $find("<%= rcbUsers.ClientID%>").requestItems();
                    BindrgPreAuthQueue();

                }
            }

            function ClearBatchEditChanges(sender) {
                $find("<%= rlbPreAuthQueue.ClientId %>").get_items().clear();
                BatchPreAuthXML = "";
                sender.get_batchEditingManager()._changes = {};
                $('#' + sender.get_id() + ' td.rgBatchChanged').removeClass('rgBatchChanged');
                sender.repaint();
                return false;
            }

            function ibCancelChanges_OnClientClick(sender, args) {
                var rgPreAuthQueue = $find("<%= rgPreAuthQueue.ClientID%>");
                if (rgPreAuthQueue.get_masterTableView().get_dataItems().length == 0)
                    return false;
                if (rgPreAuthQueue.get_batchEditingManager().hasChanges(rgPreAuthQueue.get_masterTableView()) == true) {
                    if (confirm("There are unsaved changes. Are you sure you want to continue?") == false)
                        return false;
                }
                ClearBatchEditChanges(rgPreAuthQueue);
                rgPreAuthQueue.get_masterTableView().clearSelectedItems();
                BindrgPreAuthQueue();
                return false;
            }            

            function imgDistribute_OnClientClick(sender, args) {              
                if ($find("<%= rcbUsers.ClientID%>").get_value() == "") {
                    alert("Please select a User");
                    return false;
                }
                if ($find("<%= rgPreAuthQueue.ClientID%>").get_batchEditingManager().hasChanges($find("<%= rgPreAuthQueue.ClientID%>").get_masterTableView()) == true) {
                    alert("Please save or cancel changes");
                    return false;
                }
                wsPreAuthQueue.CheckAccMgrUser($find('<%= rcbUsers.ClientID %>').get_value(), CheckAccMgrUserSuccess, CheckAccMgrUserFailure);
                return false;
            }

            function CheckAccMgrUserSuccess(CheckMgr) {                  
                if (CheckMgr[0]._AlertMsg == "NOT_ACC_MGR") {
                    if (!confirm("Are you sure you want to distribute?"))
                        return false;
                    else {
                        PageMethods.UpdDistributeForwto("", "Y", $find("<%= rcbUsers.ClientID%>").get_value(), UpdDistributeForwtoSuccess, GetFailure);
                        return false;
                    }
                }
                else if (CheckMgr[0]._AlertMsg == "ACC_MGR") {
                    PageMethods.UpdDistributeForwto("", "Y", $find("<%= rcbUsers.ClientID%>").get_value(), UpdDistributeForwtoSuccess, GetFailure);
                    return false;
                }
                else if (CheckMgr[0]._AlertMsg == "ALL") {
                    alert("Cannot distribute ALL USERS records");
                    return false;
                }
            }

            function UpdDistributeForwtoSuccess(result) {
                if (result.split("|")[0] == "SUCCESS") {                                        
                    $find("<%= rgPreAuthQueue.ClientID%>").get_masterTableView().clearSelectedItems();                    
                    $find("<%= rcbUsers.ClientID%>").requestItems();
                    BindrgPreAuthQueue();

                }
            }

            function CheckAccMgrUserFailure() {
                alert("Problem in getting User Info. Please contact administrator.");
                return false;
            }

            window.onresize = function () {
                rgInsuranceInfo_OnGridCreated($find("<%= ucInsuranceInfo.ClientID %>" + "_rgInsurance"), '');
            }

            function imgbtnInsurance_OnClientClick(index) {
                if ($find("<%= rgPreAuthQueue.ClientID%>").get_batchEditingManager().hasChanges($find("<%= rgPreAuthQueue.ClientID%>").get_masterTableView()) == true) {
                    alert("Please save or cancel changes");
                    return false;
                }
                var rgPreAuthQueue = $find("<%= rgPreAuthQueue.ClientID %>").get_masterTableView();
                rgPreAuthQueue.clearSelectedItems();
                rgPreAuthQueue.get_dataItems()[index].set_selected(true);
                document.getElementById("<%= ucInsuranceInfo.ClientID%>_hfShowExternal").value = "No";
                document.getElementById("<%= ucInsuranceInfo.ClientID%>_hfClaimSource").value = "ADS";
                document.getElementById("<%= ucInsuranceInfo.ClientID%>_hfStudentid").value = rgPreAuthQueue.get_selectedItems()[0].getDataKeyValue("stu_id");
                document.getElementById("<%= ucInsuranceInfo.ClientID%>_hfSelectedGrpID").value = rgPreAuthQueue.get_selectedItems()[0].getDataKeyValue("grp_id");
                document.getElementById("<%= ucInsuranceInfo.ClientID%>_hfAddInsurance").value = "Yes";
                $find("<%= ucInsuranceInfo.ClientID %>" + "_rgInsurance").get_masterTableView().rebind();
                $find("<%= rwInsurance.ClientID%>").set_title("Insurance -" + rgPreAuthQueue.get_selectedItems()[0].getDataKeyValue("studentname") + "(" + rgPreAuthQueue.get_selectedItems()[0].getDataKeyValue("schoolname") + ")");
                $find("<%= rwInsurance.ClientID%>").show();
                return false;
            }

            function rwInsurance_OnClientShow(sender, args) {
                $find('<%= ralInjPreAuthQueue.ClientID %>').show('<%= divInsurance.ClientID %>');
                rgInsuranceInfo_OnGridCreated($find("<%= ucInsuranceInfo.ClientID %>" + "_rgInsurance"), '');
            }

            function rwInsurance_OnClientClose(sender, args) {              
                document.getElementById("<%= ucInsuranceInfo.ClientID %>" + "_hfStudentid").value = "";
                if (document.getElementById("<%= hfBindCall.ClientID%>").value == "Y") {                  
                    BindrgPreAuthQueue();                    
                }
            }

            function imgCueCard_OnClientClick(sender) {                 
                if ($find("<%= rgPreAuthQueue.ClientID%>").get_batchEditingManager().hasChanges($find("<%= rgPreAuthQueue.ClientID%>").get_masterTableView()) == true) {
                    alert("Please save or cancel changes");
                    return false;
                }
                var rgPreAuthQueue = $find("<%= rgPreAuthQueue.ClientID %>").get_masterTableView();
                var RowIndex = sender.parentElement.parentElement.rowIndex - 1;
                var injuryid = rgPreAuthQueue.get_dataItems()[RowIndex].getDataKeyValue("injuryid");
                var adspreautquetxnid =rgPreAuthQueue.get_dataItems()[RowIndex].getDataKeyValue("adspreautquetxnid");
                var priinsid = rgPreAuthQueue.get_dataItems()[RowIndex].getDataKeyValue("priinsid"); 
                var policynumber = rgPreAuthQueue.get_dataItems()[RowIndex].getDataKeyValue("policy_number");
                var pminscarid = rgPreAuthQueue.get_dataItems()[RowIndex].getDataKeyValue("pripminscarid");
                var stuid = rgPreAuthQueue.get_dataItems()[RowIndex].getDataKeyValue("stu_id");   
                var grpid = rgPreAuthQueue.get_dataItems()[RowIndex].getDataKeyValue("grp_id"); 
                rgPreAuthQueue.clearSelectedItems();
                rgPreAuthQueue.get_dataItems()[RowIndex].set_selected(true);
                ucPreAuthCueCard(adspreautquetxnid, priinsid, injuryid, policynumber, pminscarid, stuid, "", grpid, "Queue");
                return false;
            }

            function ucPreAuthReturn() {
                BindrgPreAuthQueue();
                $find("<%= rcbUsers.ClientID%>").requestItems();
                return false;
            }

            function imgForwardTo_OnClientClick(sender, args) {            
                if ($find("<%= rgPreAuthQueue.ClientID%>").get_batchEditingManager().hasChanges($find("<%= rgPreAuthQueue.ClientID%>").get_masterTableView()) == true) {
                    alert("Please save or cancel changes");
                    return false;
                }
                $find("<%= rgPreAuthQueue.ClientID%>").get_batchEditingManager()._tryClosedEdits;
                var rgPreAuthQueue = $find("<%= rgPreAuthQueue.ClientID %>").get_masterTableView();
                var RowIndex = sender.parentElement.parentElement.rowIndex - 1;
                rgPreAuthQueue.clearSelectedItems();                
                rgPreAuthQueue.get_dataItems()[RowIndex].set_selected(true);

                if (!confirm("Are you sure you want to forward to Account Manager?"))
                    return false;
                else
                    PageMethods.UpdDistributeForwto(rgPreAuthQueue.get_dataItems()[RowIndex].getDataKeyValue("adspreautquetxnid"), "N", "", UpdDistributeForwtoSuccess, GetFailure);
                return false;
            }

            function rbViewInjury_OnClientClicking(sender, args) {
                if ($find("<%= rgPreAuthQueue.ClientID %>").get_masterTableView().get_selectedItems().length != 1) {
                    alert("Please, select only one claim to see the Injury Details at a time.");
                    args.set_cancel(true);
                }
                if ($find("<%= rgPreAuthQueue.ClientID%>").get_batchEditingManager().hasChanges($find("<%= rgPreAuthQueue.ClientID%>").get_masterTableView()) == true) {
                    alert("Please save or cancel changes");
                    args.set_cancel(true);
                }
            }

            function rgInjDetails_OnGridCreated(sender, args) {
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
                var scrollArea = sender.GridDataDiv;
                var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                var decideHeight = 130;
                if (decideHeight > dataHeight) {
                    scrollArea.style.height = dataHeight + 17 + "px";
                }
                else {
                    scrollArea.style.height = decideHeight + "px";
                }
            }

            function rbViewInjury_OnClientClicked(sender, args) {
                var rgPreAuthQueue = $find("<%= rgPreAuthQueue.ClientID %>");
                if (rgPreAuthQueue.get_selectedItems()[0] == undefined)
                    alert("Please select Injury.");
                else {
                    var masterTableView = $find("<%= rgPreAuthQueue.ClientID %>").get_masterTableView();
                    var inj_inc_id = rgPreAuthQueue.get_selectedItems()[0].getDataKeyValue("injuryid");
                    var inj_date = rgPreAuthQueue.get_selectedItems()[0].getDataKeyValue("injurydate");
                    var stu_name = rgPreAuthQueue.get_selectedItems()[0].getDataKeyValue("studentname");
                    $find("<%= rwInjDetails.ClientID %>").show();
                    $find('<%= ralInjPreAuthQueue.ClientID %>').show('<%= tblInjDetails.ClientID %>');
                    $find("<%= rwInjDetails.ClientID %>").set_title("Inj ID: " + inj_inc_id + ", Date: " + inj_date + ", Name: " + stu_name);
                    wsPreAuthQueue.GetInjDet(inj_inc_id, GetInjuryDetailsSuccess, GetInjuryDetailsFailure);
                }
            }


            function GetInjuryDetailsSuccess(InjDetList) {              
                var rgInjDetails = $find('<%= rgInjDetails.ClientID %>').get_masterTableView();
                if (InjDetList.length > 0) {
                    if (InjDetList[0].ErrMsg == "SUCCESS") {
                        rgInjDetails.set_dataSource(InjDetList);
                        rgInjDetails.dataBind();
                        document.getElementById("<%= lblSportVal.ClientID %>").innerHTML = InjDetList[0].Sport;
                        document.getElementById("<%= lblBodyAreaVal.ClientID %>").innerHTML = InjDetList[0].BodyArea;
                        document.getElementById("<%= lblBodyPartVal.ClientID %>").innerHTML = InjDetList[0].BodyPart;
                        document.getElementById("<%= lblSideVal.ClientID %>").innerHTML = InjDetList[0].InjurySide;
                        document.getElementById("<%= lblPlayStatVal.ClientID %>").innerHTML = InjDetList[0].PlayStatus;
                    }
                    else {
                        alert(InjDetList[0].ErrMsg);
                    }
                }
                else {
                    $find('<%= rgInjDetails.ClientID %>').get_masterTableView().set_dataSource(new Array());
                    $find('<%= rgInjDetails.ClientID %>').get_masterTableView().dataBind();
                }
                var rgPreAuthQueue = $find("<%= rgPreAuthQueue.ClientID %>");
                wsPreAuthQueue.GetTrmtDet(rgPreAuthQueue.get_selectedItems()[0].getDataKeyValue("injuryid"), GetTrmtDetailsSuccess, GetTrmtDetailsFailure);
                rgInjDetails_OnGridCreated($find('<%= rgInjDetails.ClientID %>'), '');
                $find("<%= rwInjDetails.ClientID %>").set_height(document.getElementById("<%= tblInjDetails.ClientID %>").clientHeight + 50);
            }

            function GetInjuryDetailsFailure() {
                alert("Problem in Loading Injury Details. Please contact Administrator.");
                $find('<%= ralInjPreAuthQueue.ClientID %>').hide('<%= tblInjDetails.ClientID %>');
            }

            function GetTrmtDetailsSuccess(TrmtDetList) {               
                var rgTrmtDet = $find('<%= rgTrmtDet.ClientID %>').get_masterTableView();
                if (TrmtDetList.length > 0) {
                    if (TrmtDetList[0].ErrMsg == "SUCCESS") {
                        rgTrmtDet.set_dataSource(TrmtDetList);
                        rgTrmtDet.dataBind();
                    }
                    else {
                        alert(TrmtDetList[0].ErrMsg);
                    }
                }
                else {
                    $find('<%= rgTrmtDet.ClientID %>').get_masterTableView().set_dataSource(new Array());
                    $find('<%= rgTrmtDet.ClientID %>').get_masterTableView().dataBind();
                }
                rgInjDetails_OnGridCreated($find('<%= rgTrmtDet.ClientID %>'), '');
                $find("<%= rwInjDetails.ClientID %>").set_height(document.getElementById("<%= tblInjDetails.ClientID %>").clientHeight + 50);
                $find('<%= ralInjPreAuthQueue.ClientID %>').hide('<%= tblInjDetails.ClientID %>');
            }


            function GetTrmtDetailsFailure() {
                alert("Problem in Loading Treatment Details. Please contact Administrator.");
                $find('<%= ralInjPreAuthQueue.ClientID %>').hide('<%= tblInjDetails.ClientID %>');
            }
           
            function GetFailure(result) {
                $find("<%= ralInjPreAuthQueue.ClientID%>").hide("<%= tblPreQueue.ClientID%>");
                alert(result.get_message());
            }

            function lnkGetRecord_OnClientClick(sender) {
                if ($find("<%= rcbUsers.ClientID%>").get_value() == "") {
                    alert("Please select a User");
                    return false;
                }
                BindrgPreAuthQueue();
                return false;
            }

            function gridKeyDown(evt) {
                if (evt.keyCode == 119) {
                    document.activeElement.blur();
                    setTimeout(function () { BindrgPreAuthQueue() }, 50);
                }
            }

            function imgExpExcel_OnClientClick(sender) {              
                $find("<%= ralInjPreAuthQueue.ClientID%>").show("<%= tblPreQueue.ClientID%>");
                var cbShowFollowUp;
                if (document.getElementById("<%= cbShowFollowUp.ClientID%>").checked == true)
                    cbShowFollowUp = "Y";
                else
                    cbShowFollowUp = "N";
                var paramlist = "+P_USER_ID=" + $find("<%= rcbUsers.ClientID%>").get_value() + "+P_SHOW_FOLLOWUP_FLAG=" + cbShowFollowUp ;                
                var reportname = "Outstanding_Pre_Auth";
                var destformat = "XLSX";
                PageMethods.RunReportExcel(paramlist, reportname, destformat, RunReportSuccess, RunReportFailure);
                return false;
            }

            function RunReportSuccess(retval) {
                if (retval.split("|")[0] == "SUCCESS") {
                    document.getElementById("<%= hfparam.ClientID %>").value = retval.split("|")[1];
                    $find("<%= rbFile.ClientID %>").click();
                }
                else {
                    alert(retval.split("|")[1]);
                }
                 $find("<%= ralInjPreAuthQueue.ClientID%>").hide("<%= tblPreQueue.ClientID%>");
                return false;
            }

            function RunReportFailure(result) {
                $find("<%= ralInjPreAuthQueue.ClientID%>").hide("<%= tblPreQueue.ClientID%>");
                alert(result.get_message());
            }


        </script>
    </telerik:RadScriptBlock>
    <div>
        <table id="tblPreQueue" runat="server" style="table-layout: fixed">
            <tr>
                <td align="right">
                    <table>
                        <tr>
                            <td>
                                <asp:ImageButton ID="imgExpWReminderIcon" runat="server" ImageUrl="~/Picture/ExpExcel.png"
                                    ToolTip="Outstanding Pre Auth" Width="25px" Height="25px" OnClientClick="return imgExpExcel_OnClientClick(this);" />
                            </td>
                            <td align="left" style="width: 200px;">
                                <asp:CheckBox ID="cbShowFollowUp" runat="server" Text="Show Future Follow Up" AutoPostBack="false"
                                    onclick="return cbShowFollowUp_onclick(this);" />
                            </td>                              
                            <td>
                                <asp:Label ID="lblUser" runat="server" Text="User:"></asp:Label>
                            </td>
                            <td>
                                <telerik:RadComboBox ID="rcbUsers" runat="server" DataValueField="org_usr_id" OnClientItemsRequesting="rcbUsers_OnClientItemsRequesting"
                                    DataTextField="username" Width="300px" AutoPostBack="false" AppendDataBoundItems="true"
                                    ChangeTextOnKeyBoardNavigation="false" OnClientItemsRequested="rcbUsers_OnClientItemsRequested"
                                    MarkFirstMatch="true" OnClientDropDownOpening="rcbUsers_OnClientDropDownOpening"
                                    OnClientKeyPressing="rcbOnClientKeyPressing" OnClientSelectedIndexChanged="rcbUsers_OnClientSelectedIndexChanged">
                                    <WebServiceSettings Path="InjPreAuthQueue.aspx" Method="GetUsers">
                                    </WebServiceSettings>
                                    <ClientItemTemplate>
                                        #= Text #                                        
                                    </ClientItemTemplate>
                                </telerik:RadComboBox>
                            </td>
                            <td>
                                <asp:ImageButton ID="imgDistribute" runat="server" ImageUrl="~/Picture/distribute.jpg"
                                    OnClientClick="return imgDistribute_OnClientClick(this);" ToolTip="Distribute"
                                    Width="32px" Height="25px" />
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
            <tr>
                <td>
                    <table id="tblPreAuth" runat="server" style="table-layout: fixed" width="100%">
                        <tr>
                            <td>
                                <telerik:RadGrid ID="rgPreAuthQueue" runat="server" AllowFilteringByColumn="true"
                                PagerStyle-AlwaysVisible="true" PageSize="100" AllowSorting="true" AllowPaging="true" OnkeyDown="gridKeyDown(event);">
                                    <ClientSettings Selecting-AllowRowSelect="true">
                                        <ClientEvents OnCommand="rgPreAuthQueue_OnCommand" OnGridCreated="rgPreAuthQueue_OnGridCreated"
                                            OnRowDataBound="rgPreAuthQueue_OnRowDataBound" OnBatchEditCellValueChanged="rgPreAuthQueue_OnBatchEditCellValueChanged" />
                                        <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                    </ClientSettings>
                                    <GroupingSettings CaseSensitive="false" />
                                    <MasterTableView AutoGenerateColumns="false" AllowMultiColumnSorting="true" EditMode="Batch"
                                        CommandItemDisplay="Top" ClientDataKeyNames="studentname,schoolname,stu_id,grp_id,injuryid,injurydate,PreAuthFlag,org_usr_id,priinsid,preAuthFollowDate,adspreautquetxnid,policy_number,pripminscarid,stu_id">
                                        <BatchEditingSettings OpenEditingEvent="Click" EditType="Row" />
                                        <CommandItemTemplate>
                                            <table id="tblInjPreAuth" runat="server" width="100%" style="white-space: nowrap">
                                                <tr>
                                                    <td style="width: 20px">
                                                        <asp:ImageButton ID="ibSaveChanges" runat="server" ImageUrl="~/Picture/Update.gif"
                                                            ToolTip="Save Changes" OnClientClick="return ibSaveChanges_OnClientClick(this);" />
                                                    </td>
                                                    <td style="width: 75px; white-space: nowrap">
                                                        <asp:LinkButton ID="lbSaveChanges" runat="server" Text="Save Changes" OnClientClick="return ibSaveChanges_OnClientClick(this);">
                                                        </asp:LinkButton>
                                                    </td>
                                                    <td style="width: 20px">
                                                        <asp:ImageButton ID="ibCancelChanges" runat="server" ImageUrl="~/Picture/Cancel.gif"
                                                            ToolTip="Cancel changes" OnClientClick="return ibCancelChanges_OnClientClick(this);" />
                                                    </td>
                                                    <td align="left" style="white-space: nowrap;">
                                                        <asp:LinkButton ID="lbCancelChanges" runat="server" Text="Cancel Changes" OnClientClick="return ibCancelChanges_OnClientClick(this);"></asp:LinkButton>
                                                    </td>
                                                    <td style="white-space: nowrap">
                                                        <asp:LinkButton ID="lnkGetRecord" runat="server" Text="Get Record (F8)" AutoPostBack="false"
                                                            ToolTip="Get Record (F8)" OnClientClick="return lnkGetRecord_OnClientClick(this)" CommandName="Rebind">
                                                        </asp:LinkButton>
                                                    </td>
                                                    <td align="right" width="70px" style="white-space: nowrap">
                                                        <asp:LinkButton ID="lbClear" runat="server" Text="Clear Filter" SkinID="NoBold" OnClientClick="return lbClear_OnClientClick(this);"></asp:LinkButton>
                                                    </td>
                                                </tr>
                                            </table>
                                        </CommandItemTemplate>
                                        <Columns>
                                            <telerik:GridTemplateColumn HeaderText="" AllowFiltering="false" UniqueName="cueCardColumn"
                                                Display="true" AllowSorting="false">
                                                <ItemTemplate>
                                                    <asp:ImageButton ID="imgCueCard" runat="server" ImageUrl="~/Picture/telphone.png"
                                                        ToolTip="Cue Card" Width="18px" Height="18px" OnClientClick="return imgCueCard_OnClientClick(this);" />
                                                </ItemTemplate>
                                                <HeaderStyle VerticalAlign="Top" HorizontalAlign="Center" Font-Bold="true" Width="30px" />
                                                <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" Font-Bold="false" Width="30px" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn HeaderText="" ItemStyle-VerticalAlign="Top" Display="true"
                                                AllowFiltering="false" AllowSorting="false" UniqueName="imgInsColumn">
                                                <ClientItemTemplate>
                                                    <img id="imgbtnInsurance" src="../Picture/InsuranceIcon.png" title="Insurance" width="20px" style="cursor:pointer" height="20px"></img>
                                                </ClientItemTemplate>
                                                <HeaderStyle Width="30px" VerticalAlign="Top" HorizontalAlign="Center"></HeaderStyle>
                                                <ItemStyle Width="30px" VerticalAlign="Top" HorizontalAlign="Center" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn HeaderText="Owner" DataField="Owner" AutoPostBackOnFilter="true"
                                                SortExpression="Owner" FilterControlAltText="Filter Owner column" CurrentFilterFunction="StartsWith"
                                                FilterControlWidth="60%" UniqueName="Owner">
                                                <ItemTemplate>
                                                    <asp:Label ID="lblOwner" runat="server" SkinID="NoBold"></asp:Label>
                                                </ItemTemplate>
                                                <EditItemTemplate>
                                                    <telerik:RadComboBox ID="rcbOwner" runat="server" MarkFirstMatch="true" OnClientItemsRequesting="rcbOwner_OnClientItemsRequesting"
                                                        OnClientKeyPressing="rcbOnClientKeyPressing" OnClientItemsRequested="rcbOnClientItemsRequested"
                                                        ChangeTextOnKeyBoardNavigation="false" EnableLoadOnDemand="true" AppendDataBoundItems="true"
                                                        DataTextField="username" OnClientDropDownClosed="rcbOwner_OnClientDropDownClosed"
                                                        DataValueField="org_usr_id" AutoPostBack="false" Width="100%">
                                                        <WebServiceSettings Path="InjPreAuthQueue.aspx" Method="GetOwner">
                                                        </WebServiceSettings>
                                                        <ClientItemTemplate>
                                                            #= Text #
                                                        </ClientItemTemplate>
                                                    </telerik:RadComboBox>
                                                </EditItemTemplate>
                                                <ItemStyle Font-Bold="false" VerticalAlign="Top" HorizontalAlign="left" Width="100px"
                                                    Wrap="true" />
                                                <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="100px" VerticalAlign="Top" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn HeaderText="" UniqueName="org_usr_id" DataField="org_usr_id"
                                                AllowFiltering="false" AllowSorting="false">
                                                <EditItemTemplate>
                                                    <asp:HiddenField ID="hfOrgUsrID" runat="server" />
                                                </EditItemTemplate>
                                                <ClientItemTemplate>
                                                    #= org_usr_id #
                                                </ClientItemTemplate>
                                                <HeaderStyle Width="0px"></HeaderStyle>
                                                <ItemStyle Width="0px" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridDateTimeColumn DataField="injurydate" DataType="System.DateTime" FilterControlAltText="Filter injurydate column"
                                                HeaderText="Injury Date" SortExpression="injurydate" UniqueName="injurydate"
                                                CurrentFilterFunction="EqualTo" PickerType="None" FilterDateFormat="MM-dd-yyyy"
                                                ReadOnly="true" DataFormatString="{0:MM-dd-yyyy}" AutoPostBackOnFilter="true"
                                                FilterControlWidth="80%">
                                                <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="110px"
                                                    Wrap="false" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="110px" Wrap="false" />
                                            </telerik:GridDateTimeColumn>
                                            <telerik:GridBoundColumn DataField="injuryid" FilterControlAltText="Filter injuryid column"
                                                DataType="System.Int64" ReadOnly="true" HeaderText="Injury ID" SortExpression="injuryid"
                                                UniqueName="injuryid" FilterControlWidth="60%" CurrentFilterFunction="EqualTo"
                                                AutoPostBackOnFilter="true">
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="80px" />
                                                <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="80px" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="studentname" FilterControlAltText="Filter studentname column"
                                                HeaderText="Student Name" SortExpression="studentname" UniqueName="studentname"
                                                ReadOnly="true" FilterControlWidth="70%" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="150px" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="150px" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="schoolname" FilterControlAltText="Filter schoolname column"
                                                HeaderText="School Name" SortExpression="schoolname" UniqueName="schoolname"
                                                ReadOnly="true" FilterControlWidth="70%" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="200px" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="200px" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="PriCarrierName" FilterControlAltText="Filter PriCarrierName column"
                                                HeaderText="Carrier Name" SortExpression="PriCarrierName" UniqueName="PriCarrierName"
                                                ReadOnly="true" FilterControlWidth="70%" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="250px" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="250px" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="policy_number" FilterControlAltText="Filter policy_number column"
                                                HeaderText="Policy Number" SortExpression="policy_number" UniqueName="policy_number"
                                                ReadOnly="true" FilterControlWidth="70%" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="200px" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="200px" />
                                            </telerik:GridBoundColumn>                                         
                                            <telerik:GridBoundColumn DataField="record_status" FilterControlAltText="Filter record_status column"
                                                HeaderText="Record Status" SortExpression="record_status" UniqueName="record_status"
                                                ReadOnly="true" FilterControlWidth="70%" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="270px" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="270px" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="adspreautquetxnid" FilterControlAltText="Filter adspreautquetxnid column"
                                                HeaderText="Pre Auth Txn#" SortExpression="adspreautquetxnid" UniqueName="adspreautquetxnid"
                                                ReadOnly="true" FilterControlWidth="70%" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="110px" />
                                                <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="200px" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridTemplateColumn HeaderText="" AllowFiltering="false" UniqueName="imgForwrdToColumn">
                                                <ItemTemplate>
                                                    <asp:ImageButton ID="imgForwardTo" runat="server" ImageUrl="~/Picture/forwardto.png"
                                                        ToolTip="Forward to Account Manager" Width="17px" Height="17px" OnClientClick="return imgForwardTo_OnClientClick(this);" />
                                                </ItemTemplate>
                                                <HeaderStyle VerticalAlign="Top" HorizontalAlign="Center" Font-Bold="true" Width="30px" />
                                                <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" Font-Bold="false" Width="30px" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridBoundColumn DataField="car_address_1" FilterControlAltText="Filter car_address_1 column"
                                                HeaderText="Carrier Address 1" SortExpression="car_address_1" UniqueName="car_address_1"
                                                ReadOnly="true" FilterControlWidth="70%" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="250px" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="250px" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="car_address_2" FilterControlAltText="Filter car_address_2 column"
                                                HeaderText="Carrier Address 2" SortExpression="car_address_2" UniqueName="car_address_2"
                                                ReadOnly="true" FilterControlWidth="70%" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="250px" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="250px" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="car_city" FilterControlAltText="Filter car_city column"
                                                ReadOnly="true" HeaderText="Carrier City" SortExpression="car_city" UniqueName="car_city"
                                                FilterControlWidth="70%" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="180px" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="180px" Wrap="true" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="car_state" FilterControlAltText="Filter car_state column"
                                                HeaderText="Carrier State" SortExpression="car_state" UniqueName="car_state"
                                                ReadOnly="true" FilterControlWidth="60%" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="70px" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="70px" Wrap="true" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="car_zip" FilterControlAltText="Filter car_zip column"
                                                ReadOnly="true" HeaderText="Carrier Zip" SortExpression="car_zip" UniqueName="car_zip"
                                                FilterControlWidth="60%" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="85px" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="85px" Wrap="true" />
                                            </telerik:GridBoundColumn>
                                        </Columns>
                                    </MasterTableView>
                                </telerik:RadGrid>
                                <telerik:RadListBox ID="rlbPreAuthQueue" runat="server" Style="display: none;">
                                </telerik:RadListBox>
                            </td>
                        </tr>
                        <tr>
                            <td align="center">
                                <table>
                                    <tr>
                                        <td>
                                            <telerik:RadButton ID="rbViewInjury" runat="server" Text="Injury Details" Width="150px"
                                                AutoPostBack="false" OnClientClicked="rbViewInjury_OnClientClicked" OnClientClicking="rbViewInjury_OnClientClicking">
                                            </telerik:RadButton>
                                            <telerik:RadButton ID="rbFile" runat="server" Style="display: none;">
                                            </telerik:RadButton>
                                             <asp:HiddenField ID="hfparam" runat="server" />
                                        </td>
                                    </tr>
                                </table>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
            <tr>
                <td align="center">
                    <asp:Label ID="lblError" runat="server" Font-Bold="true" ForeColor="Red"></asp:Label>
                    <asp:HiddenField ID="hfReminderClose" runat="server" />                  
                    <asp:Button ID="btnExport" runat="server" Style="display: none;" />
                </td>
            </tr>
            <tr>
                <td style="width: 100%;">
                    <telerik:RadWindow ID="rwInsurance" runat="server" Modal="true" Height="750px" KeepInScreenBounds="true"
                        Behaviors="Close, Move" Width="900px" VisibleStatusbar="false" OnClientShow="rwInsurance_OnClientShow"
                        OnClientClose="rwInsurance_OnClientClose">
                        <ContentTemplate>
                            <div id="divInsurance" runat="server">
                                <UC:ucInsuranceInfo ID="ucInsuranceInfo" runat="server" />
                            </div>
                        </ContentTemplate>
                    </telerik:RadWindow>
                </td>
            </tr>
        </table>
        <UC:ucPreAuthCueCard ID="ucPreAuthCueCard" runat="server" />
        <asp:HiddenField ID="hfBindCall" Value="N" runat="server" />
        <telerik:RadWindow ID="rwInjDetails" runat="server" Behaviors="Close,Move" EnableShadow="true"
            Modal="true" VisibleStatusbar="false" Opacity="100" Width="740px">
            <ContentTemplate>
                <table id="tblInjDetails" runat="server" width="100%" style="table-layout: fixed;">
                    <tr>
                        <td style="width: 40px;">
                            <asp:Label ID="lblSport" runat="server" Text="Sport:"></asp:Label>
                        </td>
                        <td style="width: 150px;">
                            <asp:Label ID="lblSportVal" runat="server" SkinID="NoBold"></asp:Label>
                        </td>
                        <td style="width: 70px;">
                            <asp:Label ID="lblBodyArea" runat="server" Text="Body Area:"></asp:Label>
                        </td>
                        <td style="width: 130px;">
                            <asp:Label ID="lblBodyAreaVal" runat="server" SkinID="NoBold"></asp:Label>
                        </td>
                        <td style="width: 60px;">
                            <asp:Label ID="lblBodyPart" runat="server" Text="Body Part:"></asp:Label>
                        </td>
                        <td>
                            <asp:Label ID="lblBodyPartVal" runat="server" SkinID="NoBold"></asp:Label>
                        </td>
                    </tr>
                    <tr>
                        <td>
                            <asp:Label ID="lblSide" runat="server" Text="Side:"></asp:Label>
                        </td>
                        <td>
                            <asp:Label ID="lblSideVal" runat="server" SkinID="NoBold"></asp:Label>
                        </td>
                        <td>
                            <asp:Label ID="lblPlayStat" runat="server" Text="Play Status:"></asp:Label>
                        </td>
                        <td colspan="3">
                            <asp:Label ID="lblPlayStatVal" runat="server" SkinID="NoBold"></asp:Label>
                        </td>
                    </tr>
                    <tr>
                        <td colspan="6">
                            <asp:Label ID="lblInjDet" runat="server" Text="Injury Details"></asp:Label>
                        </td>
                    </tr>
                    <tr>
                        <td colspan="6">
                            <telerik:RadGrid ID="rgInjDetails" runat="server" AutoGenerateColumns="false" Width="100%"
                                AllowSorting="false">
                                <ClientSettings>
                                    <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                    <ClientEvents OnGridCreated="rgInjDetails_OnGridCreated" OnCommand="function(){}" />
                                </ClientSettings>
                                <MasterTableView Width="100%">
                                    <NoRecordsTemplate>
                                        No records to display.
                                    </NoRecordsTemplate>
                                    <Columns>
                                        <telerik:GridBoundColumn DataField="Injury" HeaderText="Injury" UniqueName="Injury">
                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="245px" />
                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" Width="245px" />
                                        </telerik:GridBoundColumn>
                                        <telerik:GridBoundColumn DataField="Site" HeaderText="Site" UniqueName="Site">
                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="245px" />
                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" Width="245px" />
                                        </telerik:GridBoundColumn>
                                        <telerik:GridBoundColumn DataField="Severity" HeaderText="Severity" UniqueName="Severity">
                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" />
                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" />
                                        </telerik:GridBoundColumn>
                                    </Columns>
                                </MasterTableView>
                            </telerik:RadGrid>
                        </td>
                    </tr>
                    <tr>
                        <td colspan="6">
                            <asp:Label ID="lblTrmtDet" runat="server" Text="Treatment Details"></asp:Label>
                        </td>
                    </tr>
                    <tr>
                        <td colspan="6">
                            <telerik:RadGrid ID="rgTrmtDet" runat="server" AutoGenerateColumns="false" Width="100%"
                                AllowSorting="false">
                                <ClientSettings>
                                    <Scrolling AllowScroll="true" UseStaticHeaders="true" SaveScrollPosition="true" />
                                    <ClientEvents OnGridCreated="rgInjDetails_OnGridCreated" OnCommand="function(){}" />
                                </ClientSettings>
                                <MasterTableView Width="100%">
                                    <NoRecordsTemplate>
                                        No records to display.
                                    </NoRecordsTemplate>
                                    <Columns>
                                        <telerik:GridBoundColumn DataField="TrmtDate" HeaderText="Date" UniqueName="TrmtDate">
                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="100px" />
                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" />
                                        </telerik:GridBoundColumn>
                                        <telerik:GridBoundColumn DataField="Treatment" HeaderText="Treatment" UniqueName="Treatment">
                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="300px" />
                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" />
                                        </telerik:GridBoundColumn>
                                        <telerik:GridBoundColumn DataField="TrmtType" HeaderText="Type" UniqueName="TrmtType">
                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="110px" />
                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" />
                                        </telerik:GridBoundColumn>
                                        <telerik:GridBoundColumn DataField="ProcCode" HeaderText="CPT Code" UniqueName="ProcCode">
                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="100px" />
                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" />
                                        </telerik:GridBoundColumn>
                                        <telerik:GridBoundColumn DataField="Units" HeaderText="Units" UniqueName="Units">
                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" />
                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Right" />
                                        </telerik:GridBoundColumn>
                                    </Columns>
                                </MasterTableView>
                            </telerik:RadGrid>
                        </td>                    
                    </tr>
                </table>
            </ContentTemplate>
        </telerik:RadWindow>
    </div>
    </form>
</body>
</html>
