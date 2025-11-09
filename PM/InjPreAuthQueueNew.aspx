<%@ Page Language="VB" AutoEventWireup="false" CodeFile="InjPreAuthQueueNew.aspx.vb"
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
            <telerik:AjaxSetting AjaxControlID="divInsurance">
                <UpdatedControls>
                    <telerik:AjaxUpdatedControl ControlID="divInsurance" LoadingPanelID="ralInjPreAuthQueue" />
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
                args.get_context()["username"] = '<%= Session("Username")%>';
            }

            function rcbUsers_OnClientItemsRequested(sender, args) {
                if (sender.get_items().get_count() != 0) {
                    sender.trackChanges();
                    if (sender.findItemByValue('<%= Session("org_usr_id")%>') != null) {
                        sender.clearSelection();
                        sender.findItemByValue('<%= Session("org_usr_id")%>').select();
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
                if ($find("<%= rgPreAuthQueue.ClientID%>").get_batchEditingManager().hasChanges($find("<%= rgPreAuthQueue.ClientID%>").get_masterTableView()) == true) {
                    alert("Please save or cancel changes");
                    return false;
                }
                if (args.get_commandName() == "Filter" || args.get_commandName() == "Page" || args.get_commandName() == "PageSize" || args.get_commandName() == "Sort") {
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
                    var PreAuthFlag = dataItem.getDataKeyValue("PreAuthFlag");
                    var oldOrgUsrID = dataItem.getDataKeyValue("org_usr_id");
                    var OrgUsrID = args.get_editorValue();
                    var rlbPreAuthQueue = $find("<%= rlbPreAuthQueue.ClientID%>");
                    var matchItem = rlbPreAuthQueue.findItemByValue(injuryid);
                    if (matchItem == null) {
                        var item = new Telerik.Web.UI.RadListBoxItem();
                        item.set_text(OrgUsrID + "|" + PreAuthFlag);
                        item.set_value(injuryid);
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

            function AppendPreAuthXML(injuryid, OrgUsrID, PreAuthFlag) {
                BatchPreAuthXML = BatchPreAuthXML + "<preauth_rec>";
                BatchPreAuthXML = BatchPreAuthXML + "<inj_inc_id>" + injuryid + "</inj_inc_id>";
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

            function imgExpExcel_OnClientClick(sender) {
                if ($find("<%= rgPreAuthQueue.ClientID%>").get_batchEditingManager().hasChanges($find("<%= rgPreAuthQueue.ClientID%>").get_masterTableView()) == true) {
                    alert("Please save or cancel changes");
                    return false;
                }
                wsPreAuthQueue.CheckAccMgrUser('<%= Session("org_usr_id") %>', ExportMgrUserSuccess, CheckAccMgrUserFailure);
                return false;
            }

            function ExportMgrUserSuccess(CheckMgr) {
                if (CheckMgr[0]._AlertMsg == "NOT_ACC_MGR") {
                    alert("Not an Account Manager. Cannot Export.");
                }
                else {
                    document.getElementById("<%= hfReminderClose.ClientID %>").value = "";
                    $find("<%= rcbGroup.ClientID %>").clearSelection();
                    $find("<%= rcbGroup.ClientID %>").clearItems();
                    $find("<%= rtbGroupName.ClientID %>").set_value("");
                    wsBackStage.GetServerCurrentDate(GetServerCurrentDateSuccess, GetFailure);
                }
                return false;
            }

            function GetServerCurrentDateSuccess(retDate) {
                var rdpReminderDate = $find("<%= rdpReminderDate.ClientID %>");
                rdpReminderDate.set_minDate(new Date(retDate.getFullYear(), retDate.getMonth(), retDate.getDate() + 1));
                rdpReminderDate.set_selectedDate(new Date(retDate.getFullYear(), retDate.getMonth(), retDate.getDate() + 7));
                $find("<%= rwExcelWReminder.ClientID %>").show();
            }

            function rbExpWReminder_OnClientClicked(sender, args) {
                if ($find("<%= rcbGroup.ClientID %>").get_value() == "") {
                    alert("Please select School");
                    return false;
                }

                if ($find("<%= rdpReminderDate.ClientID %>").get_selectedDate() == null) {
                    alert("Please select Reminder Date");
                    return false;
                }
                PageMethods.ExpReminder($find("<%= rcbGroup.ClientID%>").get_value(), '<%= Session("org_usr_id")%>', $find("<%= rdpReminderDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy"),
                                        ExpReminderSuccess, GetFailure);
            }

            function ExpReminderSuccess(result) {
                if (result.split("|")[0] == "SUCCESS") {
                    document.getElementById("<%= hfReminderClose.ClientID %>").value = "Rebind";
                    document.getElementById("<%= btnExport.ClientID%>").click();
                }
                else {
                    alert(result.split("|")[1]);
                }
            }

            function rwExcelWReminder_OnClientClose(sender, args) {
                if (document.getElementById("<%= hfReminderClose.ClientID %>").value != "") {
                    $find("<%= rgPreAuthQueue.ClientID%>").get_masterTableView().clearSelectedItems();
                    BindrgPreAuthQueue();
                }                    
            }

            function rcbGroup_OnClientItemsRequesting(sender, args) {
                sender.trackChanges();
                args.get_context()["matchStr"] = sender.get_text();
            }

            function rcbGroup_SelectedIndexChanged(sender, args) {
                if (sender.get_selectedItem() != null) {
                    $find("<%= rtbGroupName.ClientID%>").set_value(sender.get_selectedItem().get_attributes().getAttribute("name"));
                }
            }

            function rcbGroup_OnClientDropDownClosed(sender, args) {
                if (sender.get_value() == "") {
                    $find("<%= rtbGroupName.ClientID%>").set_value("");
                }
            }

            function imgDistribute_OnClientClick(sender, args) {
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
                }
                else if (CheckMgr[0]._AlertMsg == "ALL") {
                    alert("Cannot distribute ALL USERS records");
                    return false;
                }
                PageMethods.UpdDistributeForwto("", "Y", $find("<%= rcbUsers.ClientID%>").get_value(), UpdDistributeForwtoSuccess, GetFailure);
                return false;
            }

            function UpdDistributeForwtoSuccess(result) {
                if (result.split("|")[0] == "SUCCESS") {
                    $find("<%= rgPreAuthQueue.ClientID%>").get_masterTableView().clearSelectedItems();
                    BindrgPreAuthQueue();
                }
                else {
                    alert(result.split("|")[1]);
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
            }

            function imgCueCard_OnClientClick(sender) {
                if ($find("<%= rgPreAuthQueue.ClientID%>").get_batchEditingManager().hasChanges($find("<%= rgPreAuthQueue.ClientID%>").get_masterTableView()) == true) {
                    alert("Please save or cancel changes");
                    return false;
                }
                var rgPreAuthQueue = $find("<%= rgPreAuthQueue.ClientID %>").get_masterTableView();
                var RowIndex = sender.parentElement.parentElement.rowIndex - 1;
                var injuryid = rgPreAuthQueue.get_dataItems()[RowIndex].getDataKeyValue("injuryid");
                var priinsid = rgPreAuthQueue.get_dataItems()[RowIndex].getDataKeyValue("priinsid");
                var injurydate = rgPreAuthQueue.get_dataItems()[RowIndex].getDataKeyValue("injurydate");
                rgPreAuthQueue.clearSelectedItems();
                rgPreAuthQueue.get_dataItems()[RowIndex].set_selected(true);
                ucPreAuthCueCard(injuryid, priinsid, injurydate);
                return false;
            }

            function ucPreAuthReturn() {
                BindrgPreAuthQueue();
                return false;
            }

            function imgForwardTo_OnClientClick(sender, args) {
                if ($find("<%= rgPreAuthQueue.ClientID%>").get_batchEditingManager().hasChanges($find("<%= rgPreAuthQueue.ClientID%>").get_masterTableView()) == true) {
                    alert("Please save or cancel changes");
                    return false;
                }
                var rgPreAuthQueue = $find("<%= rgPreAuthQueue.ClientID %>").get_masterTableView();
                var RowIndex = sender.parentElement.parentElement.rowIndex - 1;
                rgPreAuthQueue.clearSelectedItems();
                rgPreAuthQueue.get_dataItems()[RowIndex].set_selected(true);

                if (!confirm("Are you sure you want to forward to Account Manager?"))
                    return false;
                else
                    PageMethods.UpdDistributeForwto(rgPreAuthQueue.get_dataItems()[RowIndex].getDataKeyValue("injuryid"), "N", "", UpdDistributeForwtoSuccess, GetFailure);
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
                    wsPreAuthQueue.GetInjDet(inj_inc_id, GetInjDetSuccess, GetInjDetFailure);
                }
            }

            function GetInjDetSuccess(InjDetList) {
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
                wsPreAuthQueue.GetTrmtDet(rgPreAuthQueue.get_selectedItems()[0].getDataKeyValue("injuryid"), GetTrmtDetSuccess, GetTrmtDetFailure);
                rgInjDetails_OnGridCreated($find('<%= rgInjDetails.ClientID %>'), '');
                $find("<%= rwInjDetails.ClientID %>").set_height(document.getElementById("<%= tblInjDetails.ClientID %>").clientHeight + 50);
            }

            function GetInjDetFailure() {
                alert("Problem in Loading Injury Details. Please contact Administrator.");
                $find('<%= ralInjPreAuthQueue.ClientID %>').hide('<%= tblInjDetails.ClientID %>');
            }

            function GetTrmtDetSuccess(TrmtDetList) {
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

            function GetTrmtDetFailure() {
                alert("Problem in Loading Treatment Details. Please contact Administrator.");
                $find('<%= ralInjPreAuthQueue.ClientID %>').hide('<%= tblInjDetails.ClientID %>');
            }

            function GetFailure(result) {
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
                            <td align="left" style="width: 200px;">
                                <asp:CheckBox ID="cbShowFollowUp" runat="server" Text="Show Future Follow Up" AutoPostBack="false"
                                    onclick="return cbShowFollowUp_onclick(this);" />
                            </td>
                            <td>
                                <asp:ImageButton ID="imgExpWReminderIcon" runat="server" ImageUrl="~/Picture/ExpExcelrem.png"
                                    ToolTip="Export to Excel with Reminder" Width="42px" Height="25px" OnClientClick="return imgExpExcel_OnClientClick(this);" />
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
                                    <WebServiceSettings Path="InjPreAuthQueueNew.aspx" Method="GetUsers">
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
                                    PagerStyle-AlwaysVisible="true" PageSize="100" AllowSorting="true" AllowPaging="true">
                                    <ClientSettings Selecting-AllowRowSelect="true">
                                        <ClientEvents OnCommand="rgPreAuthQueue_OnCommand" OnGridCreated="rgPreAuthQueue_OnGridCreated"
                                            OnRowDataBound="rgPreAuthQueue_OnRowDataBound" OnBatchEditCellValueChanged="rgPreAuthQueue_OnBatchEditCellValueChanged" />
                                        <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                    </ClientSettings>
                                    <GroupingSettings CaseSensitive="false" />
                                    <MasterTableView AutoGenerateColumns="false" AllowMultiColumnSorting="true" EditMode="Batch"
                                        CommandItemDisplay="Top" ClientDataKeyNames="studentname,schoolname,stu_id,grp_id,injuryid,injurydate,PreAuthFlag,org_usr_id,priinsid,preAuthFollowDate">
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
                                                        <WebServiceSettings Path="InjPreAuthQueueNew.aspx" Method="GetOwner">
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
                                            <telerik:GridBoundColumn DataField="record_status" FilterControlAltText="Filter record_status column"
                                                HeaderText="Record Status" SortExpression="record_status" UniqueName="record_status"
                                                ReadOnly="true" FilterControlWidth="70%" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="200px" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="200px" />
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
        <telerik:RadWindow ID="rwExcelWReminder" runat="server" Behaviors="Close,Move" EnableShadow="true"
            Modal="true" VisibleStatusbar="false" Opacity="100" Width="550px" Height="140px"
            OnClientClose="rwExcelWReminder_OnClientClose">
            <ContentTemplate>
                <table>
                    <tr>
                        <td>
                            <asp:Label ID="lblGroup" runat="server" Text="School: "></asp:Label>
                        </td>
                        <td style="white-space: normal">
                            <telerik:RadComboBox ID="rcbGroup" runat="server" AppendDataBoundItems="true" Width="150px"
                                DropDownWidth="400px" EnableLoadOnDemand="true" MarkFirstMatch="true" HighlightTemplatedItems="true"
                                OnClientKeyPressing="rcbOnClientKeyPressing" DataTextField="grp_num" DataValueField="grp_id"
                                OnClientItemsRequesting="rcbGroup_OnClientItemsRequesting" OnClientItemsRequested="rcbOnClientItemsRequested"
                                AutoPostBack="false" OnClientSelectedIndexChanged="rcbGroup_SelectedIndexChanged"
                                OnClientDropDownClosed="rcbGroup_OnClientDropDownClosed">
                                <HeaderTemplate>
                                    <table>
                                        <tr>
                                            <td align="left" style="width: 80px;">
                                                <asp:Label ID="lblGrpNum" runat="server" Text="Group Num">
                                                </asp:Label>
                                            </td>
                                            <td align="left">
                                                <asp:Label ID="lblName" runat="server" Text="Name">
                                                </asp:Label>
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
                                <WebServiceSettings Path="InjPreAuthQueueNew.aspx" Method="GetGroups">
                                </WebServiceSettings>
                            </telerik:RadComboBox>
                        </td>
                        <td>
                            <asp:Label ID="lblGrpStar" Text="*" runat="server" ForeColor="Red" SkinID="NoBold"></asp:Label>
                        </td>
                        <td>
                            <telerik:RadTextBox ID="rtbGroupName" runat="server" Width="250px" ReadOnly="true"
                                onkeydown="PreventBackSpaceTemp(this, event);">
                            </telerik:RadTextBox>
                        </td>
                    </tr>
                    <tr>
                        <td>
                            <asp:Label ID="lblReminderDate" runat="server" Text="Reminder Date: "></asp:Label>
                        </td>
                        <td>
                            <telerik:RadDatePicker ID="rdpReminderDate" runat="server" DateInput-DateFormat="MM-dd-yyyy"
                                Width="120px">
                            </telerik:RadDatePicker>
                            <asp:Label ID="lblDateStar" Text="*" runat="server" ForeColor="Red" SkinID="NoBold"></asp:Label>
                        </td>
                        <td>
                        </td>
                        <td align="left">
                            <telerik:RadButton ID="rbExpWReminder" runat="server" ToolTip="Export to Excel with Reminder"
                                AutoPostBack="false" Text="Export" OnClientClicked="rbExpWReminder_OnClientClicked" />
                        </td>
                    </tr>
                    <tr>
                        <td colspan="4" align="center" style="padding-top: 5px;">
                            <table>
                                <tr>
                                    <asp:Label ID="lblReminderMsg" runat="server" Text="This option will only export records with insurance errors."
                                        ForeColor="Red"></asp:Label>
                                </tr>
                            </table>
                        </td>
                    </tr>
                </table>
            </ContentTemplate>
        </telerik:RadWindow>
    </div>
    </form>
</body>
</html>
