<%@ Page Language="VB" AutoEventWireup="false" CodeFile="GroupPayrollTxnClient.aspx.vb"
    Inherits="ASO_GroupPayrollTxn" %>

<%@ Register Src="~/Tools/ucClientAttachments.ascx" TagName="ucClientAttachments"
    TagPrefix="uc" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
    <style type="text/css">
        .RadGrid .rgBatchChanged
        {
            text-transform: uppercase !important;
        }
    </style>
</head>
<body>
    <form id="frmGroupPayrollTxn" runat="server">
    <telerik:RadScriptManager ID="rsmGroupPayrollTxn" runat="server" EnablePageMethods="true">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
            </asp:ScriptReference>
        </Scripts>
    </telerik:RadScriptManager>
    <telerik:RadAjaxLoadingPanel ID="ralpGroupPayrollTxn" runat="server">
    </telerik:RadAjaxLoadingPanel>
    <telerik:RadAjaxManager ID="ramGroupPayrollTxn" runat="server">
        <AjaxSettings>
            <telerik:AjaxSetting AjaxControlID="tblAttachmtDetails">
                <UpdatedControls>
                    <telerik:AjaxUpdatedControl ControlID="tblAttachmtDetails" LoadingPanelID="ralpGroupPayrollTxn" />
                    <telerik:AjaxUpdatedControl ControlID="tblAttachmtDtl" />
                </UpdatedControls>
            </telerik:AjaxSetting>
        </AjaxSettings>
    </telerik:RadAjaxManager>
    <telerik:RadScriptBlock ID="rsbGroupPayrollTxn" runat="server">
        <script type="text/javascript" language="javascript">
            var alertFlag = "YES";
            var ASOSevice_XML = "";
            var OnProgressFlag = "Y";

            function pageLoad() {
                $(document).ready(function () { $("input").attr("autocomplete", "off"); });
                $find("<%= rntbTotSerAmt.ClientID %>").set_value("0.00");
                $find("<%= rntbASODraftAmt.ClientID %>").set_value("0.00");
                $find("<%= rntbPayrollDraftAmt.ClientID %>").set_value("0.00");
                BindEmptyASOServices();
                $find("<%= rcbGroup.ClientID %>").get_inputDomElement().focus();
                $telerik.findElement($find("<%= rgASOServices.ClientID %>").get_element(), "lnkAsoClearFilter").style.display = "none";
                $find("<%= rgASOServices.ClientID %>").get_masterTableView().hideFilterItem();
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

            function OnClientKeyPressing(sender, args) {
                if (sender.get_highlightedItem() != null) {
                    if ((args.get_domEvent().keyCode == "9") || (args.get_domEvent().keyCode == "13")) {
                        sender.set_value(sender.get_highlightedItem().get_value());
                    }
                }
            }

            function FilterRestrictEnterKey(sender, args) {
                if ((args.keyCode == 10) || (args.keyCode == 13)) {
                    if (document.activeElement.className == "riTextBox riFocused riHover")
                        document.activeElement.blur();
                    if (document.activeElement.className == "riTextBox riFocused")
                        document.activeElement.blur();
                    if (document.activeElement.className == "rgFilterBox")
                        document.activeElement.control.get_element().blur();
                    setTimeout(function () {
                        BindGroups();
                    }, 50);
                    return false;
                }
            }

            function OnClientItemsRequested(sender, args) {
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
                            if (alertFlag == "YES") {
                                alertFlag = "NO";
                                alert(sender.get_items().getItem(0).get_attributes().getAttribute("ErrorMsg"));
                                return false;
                            }
                            sender.get_items().clear();
                            sender.hideDropDown();
                        }
                    }
                }
            }

            // Find Button - Start

            function ibFindGroups_OnClientClick(sender) {
                if ($find("<%= rgASOServices.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgASOServices.ClientID %>").get_masterTableView()) == true) {
                    alert("Please save or cancel the changes.");
                    return false;
                }
                else {
                    $find("<%= rtbGroup.ClientID%>").set_value("");
                    $find("<%= rtbGroupNo.ClientID%>").set_value("");
                    $find("<%= rdpPayrollDate.ClientID%>").set_selectedDate("");
                    $find("<%= rwGroups.ClientID %>").show();
                    $find("<%= rtbGroup.ClientID%>").focus();
                    BindEmptyGroups();
                }
                return false;
            }

            function BindGroups() {
                $find("<%= ralpGroupPayrollTxn.ClientID %>").show("<%= rgGroups.ClientID %>");
                var filterCond = "";
                var masterTableView = $find("<%= rgGroups.ClientID %>").get_masterTableView();

                if ($find("<%= rtbGroup.ClientID%>").get_value() != "") {
                    filterCond = filterCond + " AND grp.NAME like '" + $find("<%= rtbGroup.ClientID %>").get_value() + "%'";
                }

                if ($find("<%= rtbGroupNo.ClientID%>").get_value() != "") {
                    filterCond = filterCond + " AND grp.GRP_NUM like '" + $find("<%= rtbGroupNo.ClientID %>").get_value() + "%'";
                }

                if ($find("<%= rdpPayrollDate.ClientID%>").get_selectedDate() != null) {
                    filterCond = filterCond + " AND gash.PAYROLL_DATE  = '" + $find("<%= rdpPayrollDate.ClientID %>").get_selectedDate().format("dd-MMM-yyyy") + " ' ";
                }
                PageMethods.GetGroups(masterTableView.get_sortExpressions().toString(), filterCond, GetGroupsSuccess, GetGroupsFailure);
            }

            function GetGroupsSuccess(GrpList) {
                var rgGroups = $find("<%= rgGroups.ClientID %>").get_masterTableView();
                if (GrpList.length > 0) {
                    if (GrpList[0].errMsg == "SUCCESS") {
                        rgGroups.clearSelectedItems();
                        rgGroups.set_dataSource(GrpList)
                        rgGroups.dataBind();
                    }
                    else
                        alert(GrpList[0].errMsg);
                }
                else
                    BindEmptyGroups();
                $find('<%= ralpGroupPayrollTxn.ClientID %>').hide('<%= rgGroups.ClientID %>');
                return false;
            }

            function GetGroupsFailure(GrpList) {
                $find('<%= ralpGroupPayrollTxn.ClientID %>').hide('<%= rgGroups.ClientID %>');
                alert(GrpList.get_message());
            }

            function rbFindGroups_OnClientClicked(sender, args) {
                if ($find("<%= rtbGroup.ClientID%>").get_value() != "" || $find("<%= rtbGroupNo.ClientID%>").get_value() != "" || $find("<%= rdpPayrollDate.ClientID%>").get_selectedDate() != null) {
                    BindGroups();
                }
                else
                    BindEmptyGroups();
            }

            function BindEmptyGroups() {
                $find("<%= rgGroups.ClientID %>").get_masterTableView().set_virtualItemCount(0);
                $find("<%= rgGroups.ClientID %>").get_masterTableView().set_dataSource(new Array());
                $find("<%= rgGroups.ClientID %>").get_masterTableView().dataBind();
            }

            function rgGroups_OnCommand(sender, args) {
                if ($find("<%= rtbGroup.ClientID%>").get_value() != "" || $find("<%= rtbGroupNo.ClientID%>").get_value() != "" || $find("<%= rdpPayrollDate.ClientID%>").get_selectedDate() != null) {
                    BindGroups();
                }
                args.set_cancel(true);
            }

            function rgGroups_OnRowSelected(sender, args) {
                document.getElementById("<%= hfGRPID.ClientID %>").value = sender.get_masterTableView().get_selectedItems()[0].getDataKeyValue("grp_id");
                document.getElementById("<%= hfGrpASOHdrId.ClientID %>").value = sender.get_masterTableView().get_selectedItems()[0].getDataKeyValue("grp_aso_hdr_id");
                $find("<%= rwGroups.ClientID%>").close();
                OnProgressFlag = "Y";
                $find("<%= ralpGroupPayrollTxn.ClientID %>").show("<%=tblGroupPayrollTxn.ClientID %>");
                BindASOGroup();
                BindASOServices();
            }

            // Find Button - End

            // Header Section - Start

            function ibAddRec_OnClientClick(sender, args) {
                var rgASOServices = $find("<%= rgASOServices.ClientID %>");
                if (rgASOServices.get_batchEditingManager().hasChanges(rgASOServices.get_masterTableView()) == true) {
                    alert("Please save or cancel the changes.");
                }
                else {
                    ClearHeaderControls();
                    $find("<%= rcbGroup.ClientID %>").get_inputDomElement().focus();
                    $find("<%= rbInsUpd.ClientID %>").set_text("Save");
                    $find("<%= rbInsUpd.ClientID %>").set_toolTip("Save");
                    $find("<%= rntbTotSerAmt.ClientID %>").set_value("0.00");
                    $find("<%= rntbASODraftAmt.ClientID %>").set_value("0.00");
                    $find("<%= rntbPayrollDraftAmt.ClientID %>").set_value("0.00");
                    BindEmptyASOServices();
                    $telerik.findElement(rgASOServices.get_element(), "ibSaveCommChanges").style.display = "none";
                    $telerik.findElement(rgASOServices.get_element(), "lnkSaveCommChanges").style.display = "none";
                    $telerik.findElement(rgASOServices.get_element(), "ibCancelChanges").style.display = "none";
                    $telerik.findElement(rgASOServices.get_element(), "lnkCancelChanges").style.display = "none";
                }
                return false;
            }

            function BindASOGroup() {
                if (document.getElementById("<%= hfGRPID.ClientID %>").value != "")
                    PageMethods.GetASOGroup(document.getElementById("<%= hfGRPID.ClientID %>").value, document.getElementById("<%= hfGrpASOHdrId.ClientID %>").value, BindASOGroupSuccess, BindASOGroupFailure);
                return false;
            }

            function BindASOGroupSuccess(result) {
                if (result.length > 0) {
                    if (result[0].ErrMsg == "SUCCESS") {
                        var rcbGroup = $find("<%= rcbGroup.ClientID %>");
                        var rcbPayrollDate = $find("<%= rcbPayrollDate.ClientID %>");
                        var rcbStatus = $find("<%= rcbStatus.ClientID %>");
                        var rbInsUpd = $find("<%= rbInsUpd.ClientID %>");
                        document.getElementById("<%= ibAddRec.ClientID %>").style.display = "";
                        rcbGroup.set_text(result[0].name);
                        rcbGroup.set_value(result[0].grp_id);
                        rcbGroup.disable();
                        $find("<%= rtbGroupNum.ClientID %>").set_value(result[0].grp_num);
                        rcbPayrollDate.set_text(new Date(result[0].payroll_date).format("MM-dd-yyyy"));
                        rcbPayrollDate.set_value(result[0].aso_pay_sch_id);
                        rcbPayrollDate.disable();
                        $find("<%= rtbCycle.ClientID %>").set_value(result[0].cycle);
                        rcbStatus.set_text(result[0].status);
                        rcbStatus.set_value(result[0].status);
                        rcbStatus.get_attributes().setAttribute("OldValue", result[0].status);
                        $find("<%= rtbASOFeeMethod.ClientID %>").set_value(result[0].edas_fee_method);

                        if (result[0].edas_fee_method == "HEADCOUNT") {
                            document.getElementById("<%= lblHeadCount.ClientID %>").innerHTML = "HeadCount";
                            $find("<%= rntbHeadCount.ClientID%>").set_value(result[0].headcount_percentage);
                            document.getElementById("<%= tdHeadcount.ClientID %>").style.display = "";
                            document.getElementById("<%= tdPercentage.ClientID %>").style.display = "none";
                        }
                        else {
                            document.getElementById("<%= lblHeadCount.ClientID %>").innerHTML = "Percentage";
                            $find("<%= rntbPercentage.ClientID%>").set_value(result[0].headcount_percentage);
                            document.getElementById("<%= tdHeadcount.ClientID %>").style.display = "none";
                            document.getElementById("<%= tdPercentage.ClientID %>").style.display = "";
                        }
                        $find("<%= rdpASODraftDate.ClientID%>").set_selectedDate(new Date(result[0].edas_draft_date));
                        $find("<%= rdpPayDraftDate.ClientID%>").set_selectedDate(new Date(result[0].pay_prov_draft_date));
                        $find("<%= rtbDescription.ClientID %>").set_value(result[0].description);
                        if (result[0].status != "NEW") {
                            rcbStatus.disable();
                            $find("<%= rtbDescription.ClientID %>").disable();
                            rbInsUpd.set_enabled(false);
                            rbInsUpd.set_text("Update");
                            rbInsUpd.set_toolTip("Update");
                            $find("<%= rbCancel.ClientID %>").set_enabled(false);

                            if (result[0].edas_fee_method == "HEADCOUNT")
                                $find("<%= rntbHeadCount.ClientID %>").disable();
                            else
                                $find("<%= rntbPercentage.ClientID %>").disable();
                        }
                        else {
                            rcbStatus.enable();
                            $find("<%= rtbDescription.ClientID %>").enable();
                            rbInsUpd.set_enabled(true);
                            rbInsUpd.set_text("Update");
                            rbInsUpd.set_toolTip("Update");
                            $find("<%= rbCancel.ClientID %>").set_enabled(true);

                            if (result[0].edas_fee_method == "HEADCOUNT")
                                $find("<%= rntbHeadCount.ClientID %>").enable();
                            else
                                $find("<%= rntbPercentage.ClientID %>").enable();
                        }
                    }
                    else {
                        $find("<%=ralpGroupPayrollTxn.ClientID %>").hide("<%=tblGroupPayrollTxn.ClientID %>");
                        alert(result[0].ErrMsg);
                    }
                }
                if (OnProgressFlag == "N")
                    $find("<%=ralpGroupPayrollTxn.ClientID %>").hide("<%=tblGroupPayrollTxn.ClientID %>");
                else
                    OnProgressFlag = "N";
            }

            function BindASOGroupFailure(ASOServicesList) {
                $find("<%=ralpGroupPayrollTxn.ClientID %>").hide("<%=tblGroupPayrollTxn.ClientID %>");
                alert(result.get_message());
            }

            function rcbGroup_ClientItemsRequesting(sender, args) {
                sender.trackChanges();
                args.get_context()["matchStr"] = sender.get_text();
            }

            function rcbGroup_OnClientDropDownClosed(sender, args) {
                if (sender.get_value() == "") {
                    document.getElementById("<%= hfGRPID.ClientID %>").value = "";
                    $find("<%= rtbGroupNum.ClientID %>").set_value("");
                    $find("<%= rcbPayrollDate.ClientID %>").set_value("");
                    $find("<%= rcbPayrollDate.ClientID %>").set_text("");
                    $find("<%= rcbPayrollDate.ClientID %>").get_items().clear();
                    $find("<%= rtbCycle.ClientID %>").set_value("");
                    $find("<%= rtbASOFeeMethod.ClientID %>").set_value("");
                    $find("<%= rntbHeadCount.ClientID%>").set_value("");
                    $find("<%= rntbPercentage.ClientID%>").set_value("");
                    $find("<%= rdpASODraftDate.ClientID %>").set_selectedDate("");
                    $find("<%= rdpPayDraftDate.ClientID %>").set_selectedDate("");
                    $find("<%= rtbDescription.ClientID %>").set_value("");
                    $find("<%= rbInsUpd.ClientID %>").set_enabled(true);
                }
            }

            function rcbGroup_OnClientSelectedIndexChanged(sender, args) {
                if (sender.get_selectedItem() != null) {
                    document.getElementById("<%= hfGRPID.ClientID %>").value = sender.get_value();
                    $find(sender.get_id().replace("rcbGroup", "rtbGroupNum")).set_value(args.get_item().get_attributes().getAttribute("GRP_NUM"));
                    $find("<%= rcbPayrollDate.ClientID %>").set_value("");
                    $find("<%= rcbPayrollDate.ClientID %>").set_text("");
                    $find("<%= rcbPayrollDate.ClientID %>").get_items().clear();
                    $find("<%= rtbCycle.ClientID %>").set_value("");
                    $find("<%= rtbASOFeeMethod.ClientID %>").set_value("");
                    $find("<%= rntbHeadCount.ClientID%>").set_value("");
                    $find("<%= rntbPercentage.ClientID%>").set_value("");
                    $find("<%= rdpASODraftDate.ClientID %>").set_selectedDate("");
                    $find("<%= rdpPayDraftDate.ClientID %>").set_selectedDate("");
                    $find("<%= rtbDescription.ClientID %>").set_value("");
                    $find("<%= rbInsUpd.ClientID %>").set_enabled(true);
                }
            }

            function rcbPayrollDate_OnClientDropDownOpening(sender, args) {
                if ($find("<%= rcbGroup.ClientID %>").get_text() == "") {
                    alert("Please select a Group");
                    args.set_cancel(true);
                }
                else {
                    sender.get_items().clear();
                    sender.requestItems("", true);
                }
            }

            function rcbPayrollDate_OnClientItemsRequesting(sender, args) {
                sender.trackChanges();
                args.get_context()["GrpID"] = $find("<%= rcbGroup.ClientID %>").get_value();
                args.get_context()["matchStr"] = sender.get_text();
            }

            function rcbPayrollDate_OnClientDropDownClosed(sender, args) {
                if (sender.get_value() == "") {
                    $find("<%= rtbCycle.ClientID %>").set_value("");
                    $find("<%= rtbASOFeeMethod.ClientID %>").set_value("");
                    $find("<%= rntbHeadCount.ClientID%>").set_value("");
                    $find("<%= rntbPercentage.ClientID%>").set_value("");
                    $find("<%= rdpASODraftDate.ClientID %>").set_selectedDate("");
                    $find("<%= rdpPayDraftDate.ClientID %>").set_selectedDate("");
                }
            }

            function rcbPayrollDate_OnClientSelectedIndexChanged(sender, args) {
                if (sender.get_selectedItem() != null) {
                    $find("<%= rtbCycle.ClientID %>").set_value(args.get_item().get_attributes().getAttribute("CycleType"));
                    PageMethods.GetPayrollDetails(sender.get_value(), GetPayrollDetailsSuccess, GetPayrollDetailsFailure);
                }
            }

            function GetPayrollDetailsSuccess(returnvalue) {
                if (returnvalue.split("|")[0] == "SUCCESS") {
                    if (returnvalue.split("|")[3] != "") {
                        $find("<%= rdpPayDraftDate.ClientID%>").set_selectedDate(new Date(returnvalue.split("|")[3]));
                    }
                    $find("<%= rtbASOFeeMethod.ClientID%>").set_value(returnvalue.split("|")[4]);
                    if (returnvalue.split("|")[4] == "HEADCOUNT") {
                        document.getElementById("<%= lblHeadCount.ClientID %>").innerHTML = "HeadCount";
                        $find("<%= rntbHeadCount.ClientID%>").set_value(returnvalue.split("|")[5]);
                        document.getElementById("<%= tdHeadcount.ClientID %>").style.display = "";
                        document.getElementById("<%= tdPercentage.ClientID %>").style.display = "none";
                    }
                    else {
                        document.getElementById("<%= lblHeadCount.ClientID %>").innerHTML = "Percentage";
                        $find("<%= rntbPercentage.ClientID%>").set_value(returnvalue.split("|")[5]);
                        document.getElementById("<%= tdHeadcount.ClientID %>").style.display = "none";
                        document.getElementById("<%= tdPercentage.ClientID %>").style.display = "";
                    }
                    if (returnvalue.split("|")[2] != "") {
                        $find("<%= rdpASODraftDate.ClientID%>").set_selectedDate(new Date(returnvalue.split("|")[2]));
                    }
                    $find("<%= rbInsUpd.ClientID %>").set_enabled(true);
                }
                else if (returnvalue.split("|")[0] == "ERROR") {
                    alert(returnvalue.split("|")[1]);
                    $find("<%= rbInsUpd.ClientID %>").set_enabled(false);
                }
            }

            function GetPayrollDetailsFailure(returnvalue) {
                alert(returnvalue.get_message());
            }

            function rcbStatus_OnClientDropDownOpening(sender, args) {
                if ($find("<%= rgASOServices.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgASOServices.ClientID %>").get_masterTableView()) == true) {
                    alert("Please save or cancel the changes.");
                    args.set_cancel(true);
                    return false;
                }
            }

            function rbInsUpd_OnClientClicking(sender, args) {
                var HeadCount = "";
                var rcbGroup = $find("<%= rcbGroup.ClientID %>").get_value();
                var rcbPayrollDate = $find("<%= rcbPayrollDate.ClientID %>").get_value();
                var rcbPayrollDateText = $find("<%= rcbPayrollDate.ClientID %>").get_text();
                var rcbStatus = $find("<%= rcbStatus.ClientID %>").get_text();
                var rtbDescription = $find("<%= rtbDescription.ClientID %>").get_value();
                var rdpASODraftDate = $find("<%= rdpASODraftDate.ClientID %>").get_selectedDate();
                var rdpPayDraftDate = $find("<%= rdpPayDraftDate.ClientID %>").get_selectedDate();
                var rtbASOFeeMethod = $find("<%= rtbASOFeeMethod.ClientID %>").get_value();

                if ($find("<%= rgASOServices.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgASOServices.ClientID %>").get_masterTableView()) == true) {
                    alert("Please save or cancel the changes.");
                    return false;
                }

                if ($find("<%= rtbASOFeeMethod.ClientID %>").get_value() == "HEADCOUNT")
                    HeadCount = $find("<%= rntbHeadCount.ClientID %>").get_value();
                else
                    HeadCount = $find("<%= rntbPercentage.ClientID %>").get_value();

                if (rcbGroup == "" || rcbPayrollDate == "" || rtbDescription == "" || rdpASODraftDate == null || rdpPayDraftDate == null || rtbASOFeeMethod == "" || HeadCount == "") {
                    Page_BlockSubmit = false;
                    return false;
                }
                $find("<%=ralpGroupPayrollTxn.ClientID %>").show("<%=tblGroupPayrollTxn.ClientID %>");
                if (sender.get_text() == "Save") {
                    PageMethods.InsertUpdateHdr("", rcbGroup, rcbPayrollDate, rcbPayrollDateText, rcbStatus, HeadCount
                                      , rtbDescription, rdpASODraftDate.format("dd-MMM-yy"), rdpPayDraftDate.format("dd-MMM-yy"), rtbASOFeeMethod
                                      , "INSERT", InsertUpdateHdrSuccess, InsertUpdateHdrFailure);
                }
                else {
                    PageMethods.InsertUpdateHdr(document.getElementById("<%= hfGrpASOHdrId.ClientID %>").value, rcbGroup, rcbPayrollDate, rcbPayrollDateText, rcbStatus, HeadCount
                                      , rtbDescription, rdpASODraftDate.format("dd-MMM-yy"), rdpPayDraftDate.format("dd-MMM-yy"), rtbASOFeeMethod
                                      , "UPDATE", InsertUpdateHdrSuccess, InsertUpdateHdrFailure);
                }
            }

            function InsertUpdateHdrSuccess(Result) {
                if (Result.split("|")[0] == "SUCCESS") {
                    document.getElementById("<%= hfGrpASOHdrId.ClientID %>").value = Result.split("|")[1];
                    $find("<%= rcbStatus.ClientID %>").get_attributes().setAttribute("OldValue", $find("<%= rcbStatus.ClientID %>").get_text());
                    if ($find("<%= rbInsUpd.ClientID%>").get_text() == "Save")
                        PageMethods.Aso_Payroll_Pkg(Result.split("|")[1], ASOPayrollSuccess, ASOPayrollFailure);
                    else
                        BindASOServices();

                    if ($find("<%= rcbStatus.ClientID %>").get_text() != "NEW") {
                        $find("<%= rcbStatus.ClientID %>").disable();
                        $find("<%= rntbHeadCount.ClientID %>").disable();
                        $find("<%= rtbDescription.ClientID %>").disable();
                        $find("<%= rbInsUpd.ClientID %>").set_enabled(false);
                        $find("<%= rbCancel.ClientID %>").set_enabled(false);
                    }
                    else {
                        $find("<%= rcbStatus.ClientID %>").enable();
                        $find("<%= rntbHeadCount.ClientID %>").set_enabled(true);
                        $find("<%= rtbDescription.ClientID %>").set_enabled(true);
                        $find("<%= rbInsUpd.ClientID %>").set_enabled(true);
                        $find("<%= rbCancel.ClientID %>").set_enabled(true);
                    }
                    $find("<%= rbInsUpd.ClientID %>").set_text("Update");
                    $find("<%= rbInsUpd.ClientID %>").set_toolTip("Update");
                    $find("<%= rcbGroup.ClientID %>").disable();
                    $find("<%= rcbPayrollDate.ClientID %>").disable();
                }
                else {
                    if (Result.split("|")[0] == "ERROR") {
                        alert(Result.split("|")[1]);
                    }
                }
            }

            function InsertUpdateHdrFailure(Result) {
                $find("<%=ralpGroupPayrollTxn.ClientID %>").hide("<%=tblGroupPayrollTxn.ClientID %>");
                alert(Result.get_message());
            }

            function ASOPayrollSuccess(ReturnVal) {
                if (ReturnVal.split("|")[0] == "SUCCESS") {                    
                    $find("<%= rcbGroup.ClientID %>").set_enabled(false);
                    $find("<%= rcbPayrollDate.ClientID %>").set_enabled(false);
                    document.getElementById("<%= ibAddRec.ClientID %>").style.display = "inline";                     
                    BindASOServices();
                }
                else if (ReturnVal.split("|")[0] == "ERROR") {
                    alert(ReturnVal.split("|")[1]);
                }
            }

            function ASOPayrollFailure(ReturnVal) {
                alert(ReturnVal.get_message());
            }

            function rbCancel_OnClientClicking(sender) {
                if ($find("<%= rgASOServices.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgASOServices.ClientID %>").get_masterTableView()) == true) {
                    alert("Please save or cancel the changes.");
                    return false;
                }
                if (document.getElementById("<%= hfGrpASOHdrId.ClientID %>").value != "") {
                    $find("<%=ralpGroupPayrollTxn.ClientID %>").show("<%=tblGroupPayrollTxn.ClientID %>")
                    PageMethods.GetASOGroup(document.getElementById("<%= hfGRPID.ClientID %>").value, document.getElementById("<%= hfGrpASOHdrId.ClientID %>").value, BindASOGroupSuccess, BindASOGroupFailure);
                    return false;
                }
                else {
                    ClearHeaderControls();
                    $find("<%= rntbTotSerAmt.ClientID %>").set_value("0.00");
                    $find("<%= rntbASODraftAmt.ClientID %>").set_value("0.00");
                    $find("<%= rntbPayrollDraftAmt.ClientID %>").set_value("0.00");
                    BindEmptyASOServices();
                }
            }

            function ClearHeaderControls() {
                document.getElementById("<%= hfGRPID.ClientID %>").value = "";
                document.getElementById("<%= hfGrpASOHdrId.ClientID %>").value = "";
                document.getElementById("<%= ibAddRec.ClientID %>").style.display = "none";
                $find("<%= rcbGroup.ClientID %>").get_inputDomElement().focus();
                $find("<%= rcbGroup.ClientID %>").set_value("");
                $find("<%= rcbGroup.ClientID %>").set_text("");
                $find("<%= rcbGroup.ClientID %>").get_items().clear();
                $find("<%= rcbGroup.ClientID %>").enable();
                $find("<%= rtbGroupNum.ClientID %>").set_value("");
                $find("<%= rcbPayrollDate.ClientID %>").set_value("");
                $find("<%= rcbPayrollDate.ClientID %>").set_text("");
                $find("<%= rcbPayrollDate.ClientID %>").get_items().clear();
                $find("<%= rcbPayrollDate.ClientID %>").enable();
                $find("<%= rtbCycle.ClientID %>").set_value("");
                $find("<%= rcbStatus.ClientID %>").enable();
                $find("<%= rcbStatus.ClientID %>").set_text("NEW");
                $find("<%= rtbASOFeeMethod.ClientID %>").set_value("");
                document.getElementById("<%= tdHeadcount.ClientID %>").style.display = "";
                document.getElementById("<%= tdPercentage.ClientID %>").style.display = "none";
                document.getElementById("<%= lblHeadCount.ClientID %>").innerHTML = "HeadCount";
                $find("<%= rntbHeadCount.ClientID%>").set_value("");
                $find("<%= rntbHeadCount.ClientID %>").enable();
                $find("<%= rntbPercentage.ClientID%>").disable();
                $find("<%= rdpASODraftDate.ClientID %>").set_selectedDate("");
                $find("<%= rdpPayDraftDate.ClientID %>").set_selectedDate("");
                $find("<%= rtbDescription.ClientID %>").set_value("");
                $find("<%= rtbDescription.ClientID %>").enable();
                $find("<%= rbInsUpd.ClientID %>").set_enabled(true);
                $find("<%= rbCancel.ClientID %>").set_enabled(true);
                $find("<%= rntbTotSerAmt.ClientID %>").set_value("0.00");
                $find("<%= rntbASODraftAmt.ClientID %>").set_value("0.00");
                $find("<%= rntbPayrollDraftAmt.ClientID %>").set_value("0.00");
            }

            //Header Section - End

            //Header History - Start

            function rgHistory_OnGridCreated(sender, args) {
                var decidedHt = 250;
                var scrollArea = sender.GridDataDiv;
                var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                var rwHistory = $find("<%= rwHistory.ClientID %>");
                if (scrollArea != null) {
                    if (decidedHt > dataHeight) {
                        scrollArea.style.height = dataHeight + 17 + "px";
                    }
                    else {
                        scrollArea.style.height = decidedHt + "px";
                    }
                }
                if ($find("<%= rwHistory.ClientID %>") != null) {
                    $find("<%= rwHistory.ClientID %>").set_height(document.getElementById("<%= tblSchedule.ClientID %>").clientHeight + 50);
                }
            }

            function rwHistory_OnClientShow(sender, args) {
                rgHistory_OnGridCreated($find("<%= rgHistory.ClientID %>"), '');
                $find("<%= rwHistory.ClientID %>").set_height(document.getElementById("<%= tblSchedule.ClientID %>").clientHeight + 65 + "px");
            }

            function rgHistory_OnComand(sender, args) {
                args.set_cancel(true);
                if (args.get_commandName() == "Filter" || args.get_commandName() == "Sort") {
                    BindPayrollHistory();
                }
            }

            function rbHistory_OnClientClicking(sender, args) {
                if (document.getElementById("<%=hfGrpASOHdrId.ClientID %>").value == "") {
                    alert("Please select a Group");
                    args.set_cancel(true);
                    return false;
                }
                if ($find("<%= rgASOServices.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgASOServices.ClientID %>").get_masterTableView()) == true) {
                    alert("Please save or cancel the changes.");
                    args.set_cancel(true);
                    return false;
                }
            }

            function rbHistory_OnClientClicked(sender, args) {
                $telerik.findElement($find("<%= rgHistory.ClientID %>").get_element(), "lnkPayClearFilter").style.display = "none";
                $find("<%= rgHistory.ClientID %>").get_masterTableView().hideFilterItem();
                $telerik.findElement($find("<%= rgHistory.ClientID %>").get_element(), "lnkPayShowHideFilter").innerHTML = "Show Filter";
                ClearHistoryPayroll();
            }

            function BindPayrollHistory() {
                $find("<%=ralpGroupPayrollTxn.ClientID %>").show("<%=rgHistory.ClientID %>");
                var filterExpressions = $find("<%= rgHistory.ClientID %>").get_masterTableView().get_filterExpressions();
                var sortExpressions = $find("<%= rgHistory.ClientID %>").get_masterTableView().get_sortExpressions();
                PageMethods.GetPayrollHistory(document.getElementById("<%= hfGrpASOHdrId.ClientID %>").value, sortExpressions.toString(), filterExpressions.toList(), GetPayrollHistorySuccess, GetPayrollHistoryFailure);
                return false;
            }

            function GetPayrollHistorySuccess(PayrollHistoryList) {
                var rgHistory = $find("<%= rgHistory.ClientID%>").get_masterTableView();
                if (PayrollHistoryList.length > 0) {
                    if (PayrollHistoryList[0].ErrMsg == "SUCCESS") {
                        rgHistory.set_dataSource(PayrollHistoryList);
                        rgHistory.dataBind();
                        rgHistory.selectItem(rgHistory.get_dataItems()[0].get_element());
                    }
                    else {
                        $find("<%= ralpGroupPayrollTxn.ClientID %>").hide("<%=rgHistory.ClientID %>");
                        alert(PayrollHistoryList[0].ErrMsg);
                    }
                }
                else {
                    BindrgHistoryEmptyGrid();
                }
                rgHistory_OnGridCreated($find("<%= rgHistory.ClientID %>"), '');
                $find("<%= rwHistory.ClientID %>").show();
                $find("<%= ralpGroupPayrollTxn.ClientID %>").hide("<%=rgHistory.ClientID %>");
            }

            function GetPayrollHistoryFailure(PayrollHistoryList) {
                $find("<%= ralpGroupPayrollTxn.ClientID %>").hide("<%=rgHistory.ClientID %>");
                alert(PayrollHistoryList.get_message());
            }

            function BindrgHistoryEmptyGrid() {
                var rgHistory = $find("<%= rgHistory.ClientID%>").get_masterTableView();
                rgHistory.clearSelectedItems();
                rgHistory.set_virtualItemCount(0);
                rgHistory.set_dataSource(new Array());
                rgHistory.dataBind();
                rgHistory_OnGridCreated($find("<%= rgHistory.ClientID %>"), '');
            }

            function lnkPayShowHideFilter_OnClientClick(sender) {
                if (sender.innerHTML == "Show Filter") {
                    $find("<%= rgHistory.ClientID %>").get_masterTableView().showFilterItem();
                    sender.innerHTML = "Hide Filter";
                    $telerik.findElement($find("<%= rgHistory.ClientID %>").get_element(), "lnkPayClearFilter").style.display = "";
                }
                else {
                    $find("<%= rgHistory.ClientID %>").get_masterTableView().hideFilterItem();
                    sender.innerHTML = "Show Filter";
                    $telerik.findElement($find("<%= rgHistory.ClientID %>").get_element(), "lnkPayClearFilter").style.display = "none";
                    ClearHistoryPayroll();
                }
                rgHistory_OnGridCreated($find("<%= rgHistory.ClientID %>"), '');
                return false;
            }

            function lnkPayClearFilter_OnClientClick(sender) {
                ClearHistoryPayroll();
                return false;
            }

            function ClearHistoryPayroll() {
                var rgHistory = $find("<%= rgHistory.ClientID %>");
                var filterRow = $telerik.$(rgHistory.get_element()).find(".rgFilterRow");
                $telerik.findElement(filterRow[0], "txn_datetime").value = "";
                $telerik.findElement(filterRow[0], "status").value = "";
                $telerik.findElement(filterRow[0], "created_by").value = "";
                rgHistory.get_masterTableView().get_filterExpressions().clear();
                BindPayrollHistory();
            }

            function imgPayRefresh_OnClientClick(sender) {
                BindPayrollHistory();
                return false;
            }

            //Header History - End

            //rgASOService - Start

            function rgASOServices_OnGridCreated(sender, args) {
                var decidedHt, browserWinHeight;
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
                if ($telerik.findElement($find("<%= rgASOServices.ClientID%>").get_element(), "lnkAsoShowHideFilter").innerHTML == "Show Filter") {
                    decidedHt = browserWinHeight * 0.37;
                }
                else {
                    decidedHt = browserWinHeight - 34;
                    decidedHt = decidedHt * 0.25;
                }
                if (decidedHt < 50)
                    decidedHt = 50;
                var scrollArea = sender.GridDataDiv;
                var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                if (scrollArea != null) {
                    if (decidedHt > dataHeight) {
                        scrollArea.style.height = dataHeight + 17 + "px";
                    }
                    else {
                        scrollArea.style.height = decidedHt + "px";
                    }
                }
            }

            function rgASOServices_OnCommand(sender, args) {
                args.set_cancel(true);
                var rgASOServices = $find("<%= rgASOServices.ClientID %>");
                if (args.get_commandName() == "Filter" || args.get_commandName() == "Sort") {
                    if (rgASOServices.get_batchEditingManager().hasChanges(rgASOServices.get_masterTableView()) == true) {
                        alert("Please save or cancel the changes.");
                        args.set_cancel(true);
                        return false;
                    }
                    else {
                        $find("<%=ralpGroupPayrollTxn.ClientID %>").show("<%=tblGroupPayrollTxn.ClientID %>")
                        BindASOServices();
                    }
                }
            }

            function rgASOServices_OnRowDataBound(sender, args) {
                if (args.get_item().findElement("ibASOAttachment") != null) {
                    args.get_item().findElement("ibASOAttachment").setAttribute("RowIndex", args.get_item().get_itemIndexHierarchical());
                }
                var lblServiceamount = args.get_item().findElement("lblServiceamount");
                var lblStatusCode = args.get_item().findElement("lblStatusCode");
                var lblRemarks = args.get_item().findElement("lblRemarks");
                var cbDocReq = args.get_item().findElement("cbDocReq");
                var cbASOFlag = args.get_item().findElement("cbASOFlag");
                var cbPayFlag = args.get_item().findElement("cbPayFlag");
                var cbPaidFlag = args.get_item().findElement("cbPaidFlag");

                if (args.get_dataItem()["ServiceAmount"] != null) {
                    lblServiceamount.innerHTML = args.get_dataItem()["ServiceAmount"];
                }
                else {
                    lblServiceamount.innerHTML = "";
                }

                if (args.get_dataItem()["status"] != null) {
                    lblStatusCode.innerHTML = args.get_dataItem()["status"];
                }
                else {
                    lblStatusCode.innerHTML = "";
                }

                if (args.get_dataItem()["Remarks"] != null) {
                    lblRemarks.innerHTML = args.get_dataItem()["Remarks"];
                }
                else {
                    lblRemarks.innerHTML = "";
                }

                if (args.get_dataItem()["DocReq"] == "Y")
                    cbDocReq.checked = true;
                else
                    cbDocReq.checked = false;

                if (args.get_dataItem()["ASODraft"] == "Y")
                    cbASOFlag.checked = true;
                else
                    cbASOFlag.checked = false;

                if (args.get_dataItem()["PayDraft"] == "Y")
                    cbPayFlag.checked = true;
                else
                    cbPayFlag.checked = false;

                if (args.get_dataItem()["Paid"] == "Y")
                    cbPaidFlag.checked = true;
                else
                    cbPaidFlag.checked = false;

                if ($find("<%= rgASOServices.ClientID %>").get_masterTableView().get_dataItems().length == 0) {
                    $telerik.findElement($find("<%= rgASOServices.ClientID %>").get_element(), "ibSaveCommChanges").style.display = "none";
                    $telerik.findElement($find("<%= rgASOServices.ClientID %>").get_element(), "lnkSaveCommChanges").style.display = "none";
                    $telerik.findElement($find("<%= rgASOServices.ClientID %>").get_element(), "ibCancelChanges").style.display = "none";
                    $telerik.findElement($find("<%= rgASOServices.ClientID %>").get_element(), "lnkCancelChanges").style.display = "none";
                }
                else if (($find("<%= rgASOServices.ClientID %>").get_masterTableView().get_dataItems().length != 0) && ($find("<%= rcbStatus.ClientID %>").get_attributes().getAttribute("OldValue") == "NEW")) {
                    $telerik.findElement($find("<%= rgASOServices.ClientID %>").get_element(), "ibSaveCommChanges").style.display = "";
                    $telerik.findElement($find("<%= rgASOServices.ClientID %>").get_element(), "lnkSaveCommChanges").style.display = "";
                    $telerik.findElement($find("<%= rgASOServices.ClientID %>").get_element(), "ibCancelChanges").style.display = "";
                    $telerik.findElement($find("<%= rgASOServices.ClientID %>").get_element(), "lnkCancelChanges").style.display = "";
                }
                else if (($find("<%= rgASOServices.ClientID %>").get_masterTableView().get_dataItems().length != 0) && ($find("<%= rcbStatus.ClientID %>").get_attributes().getAttribute("OldValue") != "NEW")) {
                    $telerik.findElement($find("<%= rgASOServices.ClientID %>").get_element(), "ibSaveCommChanges").style.display = "none";
                    $telerik.findElement($find("<%= rgASOServices.ClientID %>").get_element(), "lnkSaveCommChanges").style.display = "none";
                    $telerik.findElement($find("<%= rgASOServices.ClientID %>").get_element(), "ibCancelChanges").style.display = "none";
                    $telerik.findElement($find("<%= rgASOServices.ClientID %>").get_element(), "lnkCancelChanges").style.display = "none";
                }
            }

            function lnkAsoShowHideFilter_OnClientClick(sender, args) {
                if ($find("<%= rgASOServices.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgASOServices.ClientID %>").get_masterTableView()) == true) {
                    alert("Please save or cancel changes.");
                    return false;
                }
                if (sender.innerHTML == "Show Filter") {
                    $find("<%= rgASOServices.ClientID%>").get_masterTableView().showFilterItem();
                    sender.innerHTML = "Hide Filter";
                    $telerik.findElement($find("<%= rgASOServices.ClientID%>").get_element(), "lnkAsoClearFilter").style.display = "";
                    rgASOServices_OnGridCreated($find("<%= rgASOServices.ClientID %>"), '');
                }
                else {
                    $find("<%= rgASOServices.ClientID%>").get_masterTableView().hideFilterItem();
                    sender.innerHTML = "Show Filter";
                    $telerik.findElement($find("<%= rgASOServices.ClientID%>").get_element(), "lnkAsoClearFilter").style.display = "none";
                    ClearAsoServices();
                }
                return false;
            }

            function lnkAsoClearFilter_OnClientClick(sender, args) {
                if ($find("<%= rgASOServices.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgASOServices.ClientID %>").get_masterTableView()) == true) {
                    alert("Please save or cancel the changes.");
                }
                else
                    ClearAsoServices();
                return false;
            }

            function ClearAsoServices() {
                $find("<%=ralpGroupPayrollTxn.ClientID %>").show("<%=tblGroupPayrollTxn.ClientID %>");
                var rgASOServices = $find("<%= rgASOServices.ClientID%>");
                var filterRow = $telerik.$(rgASOServices.get_element()).find(".rgFilterRow");
                $telerik.findElement(filterRow[0], "Service").value = "";
                $telerik.findElement(filterRow[0], "ServiceAmount").value = "";
                $telerik.findElement(filterRow[0], "status").value = "";
                $telerik.findElement(filterRow[0], "Remarks").value = "";
                $telerik.findControl(filterRow[0], "rcbDocReq").set_text("All");
                $telerik.findControl(filterRow[0], "rcbASO").set_text("All");
                $telerik.findControl(filterRow[0], "rcbPay").set_text("All");
                $telerik.findControl(filterRow[0], "rcbPaid").set_text("All");
                $telerik.findElement(filterRow[0], "recipient").value = "";
                $telerik.findElement(filterRow[0], "Address").value = "";
                $telerik.findElement(filterRow[0], "SchDays").value = "";
                $telerik.findElement(filterRow[0], "PaymentMethod").value = "";
                rgASOServices.get_masterTableView().get_filterExpressions().clear();
                BindASOServices();
            }

            function ibAsoRefresh_OnClientClick(sender, args) {
                if ($find("<%= rgASOServices.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgASOServices.ClientID %>").get_masterTableView()) == true) {
                    alert("Please save or cancel the changes.");
                }
                else {
                    $find("<%=ralpGroupPayrollTxn.ClientID %>").show("<%=tblGroupPayrollTxn.ClientID %>");
                    BindASOServices();
                }
                return false;
            }

            function rgASOServices_OnBatchEditOpening(sender, args) {
                if ($find("<%= rcbStatus.ClientID%>").get_text() != "NEW") {
                    args.set_cancel(true);
                    return false;
                }
            }

            function rgASOServices_OnBatchEditOpened(sender, args) {
                if (args.get_columnUniqueName() == "ServiceAmount") {
                    var rntbEditAmount = $telerik.findControl(args.get_cell(), "rntbEditAmount");
                    if (rntbEditAmount.get_value() == "")
                        rntbEditAmount.set_value("0");
                }
            }

            function rgASOServices_OnBatchEditCellValueChanged(sender, args) {
                if (args.get_row().id.toString().indexOf("-") == -1) {
                    if (args.get_columnUniqueName() == "ServiceAmount" || args.get_columnUniqueName() == "status" || args.get_columnUniqueName() == "Remarks") {
                        var dataItem = sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1];
                        var oldGrp_aso_txn_id = dataItem.getDataKeyValue("grp_aso_txn_id");
                        var oldServiceAmount = dataItem.getDataKeyValue("ServiceAmount");
                        var oldStatus = dataItem.getDataKeyValue("status");
                        var oldRemarks = dataItem.getDataKeyValue("Remarks");

                        if (args.get_columnUniqueName() == "ServiceAmount") {
                            var NewServiceAmount = args.get_editorValue();
                            var Newstatus = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "status"));
                            var NewRemarks = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "Remarks"));
                        }
                        else if (args.get_columnUniqueName() == "status") {
                            var NewServiceAmount = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "ServiceAmount"));
                            var Newstatus = args.get_editorValue();
                            var NewRemarks = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "Remarks"));
                        }
                        else {
                            var NewServiceAmount = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "ServiceAmount"));
                            var Newstatus = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "status"));
                            var NewRemarks = args.get_editorValue();
                        }

                        if (NewServiceAmount == "")
                            NewServiceAmount = "0";

                        var rlbGroupPayrollTxn = $find("<%= rlbGroupPayrollTxn.ClientID %>");
                        var matchItem = rlbGroupPayrollTxn.findItemByValue(oldGrp_aso_txn_id);

                        if (matchItem == null) {
                            var item = new Telerik.Web.UI.RadListBoxItem();
                            item.set_text(NewServiceAmount + "|" + Newstatus + "|" + NewRemarks);
                            item.set_value(oldGrp_aso_txn_id);
                            rlbGroupPayrollTxn.trackChanges();
                            rlbGroupPayrollTxn.get_items().add(item);
                            rlbGroupPayrollTxn.commitChanges();
                        }
                        else {
                            if (NewServiceAmount != oldServiceAmount || Newstatus != oldStatus || NewRemarks != oldRemarks) {
                                matchItem.set_text(NewServiceAmount + "|" + Newstatus + "|" + NewRemarks);
                            }
                            else {
                                rlbGroupPayrollTxn.trackChanges();
                                rlbGroupPayrollTxn.get_items().remove(matchItem);
                                rlbGroupPayrollTxn.commitChanges();
                            }
                        }
                    }
                }
            }

            function ibSaveCommChanges_Click(sender, args) {
                var DataItems = $find('<%=rgASOServices.ClientID %>').get_masterTableView().get_dataItems();
                var TotalCount = 0;
                var ApproveCount = 0;
                var VerifyCount = 0;
                var item;
                for (item = 0; item < DataItems.length; item++) {
                    TotalCount = TotalCount + 1;
                    if (DataItems[item].findElement("lblStatusCode").innerHTML == "VERIFIED") {
                        VerifyCount = VerifyCount + 1;
                    }
                    else if (DataItems[item].findElement("lblStatusCode").innerHTML == "APPROVED") {
                        ApproveCount = ApproveCount + 1;
                    }
                }
                if (ApproveCount != 0 && TotalCount != ApproveCount) {
                    alert("Please Approve ALL the Services");
                    return false;
                }
                if (VerifyCount != 0 && TotalCount != VerifyCount) {
                    alert("Please Verify ALL the Services");
                    return false;
                }
                if (!$find('<%=rgASOServices.ClientID %>').get_batchEditingManager().hasChanges($find('<%=rgASOServices.ClientID %>').get_masterTableView())) {
                    alert("No changes to save");
                    return false;
                }
                else {
                    if ($find('<%=rgASOServices.ClientID %>').get_batchEditingManager().hasChanges($find('<%=rgASOServices.ClientID %>').get_masterTableView()) == true) {
                        if (FormASOServiceXML() == false) {
                            return false;
                        }
                        $find("<%=ralpGroupPayrollTxn.ClientID %>").show("<%=tblGroupPayrollTxn.ClientID %>");
                        PageMethods.UptASOService("<ASO_SERVICES>" + ASOSevice_XML + "</ASO_SERVICES>", UptASOServiceSuccess, UptASOServiceFailure);
                    }
                    return false;
                }
            }

            function UptASOServiceSuccess(returnvalue) {
                if (returnvalue.length > 0) {
                    if (returnvalue.split("|")[0] == "SUCCESS") {
                        ClearBatchEditingChanges($find("<%= rgASOServices.ClientID %>"));
                        OnProgressFlag = "Y";
                        BindASOGroup();
                        BindASOServices();
                    }
                    else {
                        $find("<%=ralpGroupPayrollTxn.ClientID %>").hide("<%=tblGroupPayrollTxn.ClientID %>");
                        alert(returnvalue.split("|")[1]);
                    }
                }
            }

            function UptASOServiceFailure(returnvalue) {
                $find("<%=ralpGroupPayrollTxn.ClientID %>").hide("<%=tblGroupPayrollTxn.ClientID %>");
                alert(returnvalue.get_message());
            }

            function FormASOServiceXML() {
                ASOSevice_XML = "";
                var ReplaceSpecialChars = { "<": "~CHR(60)~", ">": "~CHR(62)~", "&": "~CHR(38)~", '"': "~CHR(34)~", "'": "~CHR(39)~" };
                //update items
                var rlbGroupPayrollTxn = $find("<%=rlbGroupPayrollTxn.ClientID %>");
                var ListBoxItemCount = rlbGroupPayrollTxn.get_items().get_count();
                if (ListBoxItemCount > 0) {
                    for (var ListItemIndex = 0; ListItemIndex < ListBoxItemCount; ListItemIndex++) {
                        var item = rlbGroupPayrollTxn.getItem(ListItemIndex);
                        AppendASOServiceXML(item.get_value(), item.get_text().split("|")[0].replace(",", ""), item.get_text().split("|")[1], item.get_text().split("|")[2].replace(/<|>|&|"|'/g, function (match) { return ReplaceSpecialChars[match] }));
                    }
                }
            }

            function AppendASOServiceXML(grp_aso_txn_id, ServiceAmount, Status, Remarks) {
                ASOSevice_XML = ASOSevice_XML + "<ASO_SERVICE><GRP_ASO_HDR_ID>" + document.getElementById("<%= hfGrpASOHdrId.ClientID %>").value + "</GRP_ASO_HDR_ID>";
                ASOSevice_XML = ASOSevice_XML + "<GRP_ASO_TXN_ID>" + grp_aso_txn_id + "</GRP_ASO_TXN_ID>";
                ASOSevice_XML = ASOSevice_XML + "<SERVICE_AMOUNT>" + ServiceAmount + "</SERVICE_AMOUNT>";
                ASOSevice_XML = ASOSevice_XML + "<ASO_STATUS_CODE>" + Status + "</ASO_STATUS_CODE>";
                ASOSevice_XML = ASOSevice_XML + "<REMARKS>" + Remarks + "</REMARKS></ASO_SERVICE>";
            }

            function ibCancelChanges_OnClientClick(sender, args) {
                var rgASOServices = $find("<%= rgASOServices.ClientID %>");
                if (rgASOServices.get_batchEditingManager().hasChanges(rgASOServices.get_masterTableView())) {
                    if (!confirm("There are Unsaved changes. Are you sure you want to continue?")) {
                        return false;
                    }
                }
                ClearBatchEditingChanges(rgASOServices);
                $find("<%=ralpGroupPayrollTxn.ClientID %>").show("<%=tblGroupPayrollTxn.ClientID %>");
                BindASOServices();
                return false;
            }

            function ClearBatchEditingChanges(sender) {
                $find("<%= rlbGroupPayrollTxn.ClientID %>").get_items().clear();
                sender.get_batchEditingManager()._changes = {};
                $('#' + sender.get_id() + ' td.rgBatchChanged').removeClass('rgBatchChanged');
                sender.repaint();
                return false;
            }

            function BindASOServices() {
                var sortExpressions = $find("<%= rgASOServices.ClientID %>").get_masterTableView().get_sortExpressions();
                var filterExpressions = $find("<%= rgASOServices.ClientID %>").get_masterTableView().get_filterExpressions();
                ClearBatchEditingChanges($find("<%= rgASOServices.ClientID %>"));
                if (document.getElementById("<%= hfGrpASOHdrId.ClientID %>").value != "") {
                    PageMethods.GetASOService(document.getElementById("<%= hfGrpASOHdrId.ClientID %>").value, sortExpressions.toString(), filterExpressions.toList(), BindASOServicesSuccess, BindASOServicesFailure);
                }
                else {
                    $find("<%= rntbTotSerAmt.ClientID %>").set_value("0.00");
                    $find("<%= rntbASODraftAmt.ClientID %>").set_value("0.00");
                    $find("<%= rntbPayrollDraftAmt.ClientID %>").set_value("0.00");
                    BindEmptyASOServices();
                    $find("<%=ralpGroupPayrollTxn.ClientID %>").hide("<%=tblGroupPayrollTxn.ClientID %>");
                }
                return false;
            }

            function BindASOServicesSuccess(ASOServicesList) {
                var rgASOServices = $find("<%= rgASOServices.ClientID%>").get_masterTableView();
                if (ASOServicesList.length > 0) {
                    if (ASOServicesList[0].ErrMsg == "SUCCESS") {
                        $find("<%= rntbTotSerAmt.ClientID %>").set_value(ASOServicesList[0].TotalService);
                        $find("<%= rntbASODraftAmt.ClientID %>").set_value(ASOServicesList[0].aso_amount);
                        $find("<%= rntbPayrollDraftAmt.ClientID %>").set_value(ASOServicesList[0].pay_amount);
                        rgASOServices.set_virtualItemCount(ASOServicesList[0].RowCount);
                        rgASOServices.set_dataSource(ASOServicesList);
                        rgASOServices.clearSelectedItems();
                        rgASOServices.dataBind();
                        rgASOServices_OnGridCreated($find("<%= rgASOServices.ClientID %>"), '');
                        if (rgASOServices.get_selectedItems().length == 0)
                            rgASOServices.get_dataItems()[0].set_selected(true);
                    }
                    else {
                        $find("<%=ralpGroupPayrollTxn.ClientID %>").hide("<%=tblGroupPayrollTxn.ClientID %>");
                        alert(ASOServicesList[0].ErrMsg);
                    }
                }
                else {
                    $find("<%= rntbTotSerAmt.ClientID %>").set_value("0.00");
                    $find("<%= rntbASODraftAmt.ClientID %>").set_value("0.00");
                    $find("<%= rntbPayrollDraftAmt.ClientID %>").set_value("0.00");
                    BindEmptyASOServices();
                }
                if (OnProgressFlag == "N")
                    $find("<%=ralpGroupPayrollTxn.ClientID %>").hide("<%=tblGroupPayrollTxn.ClientID %>");
                else
                    OnProgressFlag = "N";
            }

            function BindASOServicesFailure(ASOServicesList) {
                $find("<%=ralpGroupPayrollTxn.ClientID %>").hide("<%=tblGroupPayrollTxn.ClientID %>");
                alert(ASOServicesList.get_message());
            }

            function BindEmptyASOServices() {
                var rgASOServices = $find("<%= rgASOServices.ClientID %>").get_masterTableView();
                rgASOServices.clearSelectedItems();
                rgASOServices.set_virtualItemCount(0);
                rgASOServices.set_dataSource(new Array());
                rgASOServices.dataBind();
                rgASOServices_OnGridCreated($find("<%= rgASOServices.ClientID %>"), '');
                if (OnProgressFlag == "N")
                    $find("<%=ralpGroupPayrollTxn.ClientID %>").hide("<%=tblGroupPayrollTxn.ClientID %>");
                else
                    OnProgressFlag = "N";
            }

            function rcbIStatus_OnClientSelectedIndexChanged(sender, args) {
                if (sender.get_text() == "NEW") {
                    $find(sender.get_id().replace("status_rcbIStatus", "ServiceAmount_rntbEditAmount"))._textBoxElement.readOnly = false;
                }
                else
                    $find(sender.get_id().replace("status_rcbIStatus", "ServiceAmount_rntbEditAmount"))._textBoxElement.readOnly = true;
            }

            function rntbEditAmount_OnBlur(sender, args) {
                var TotalServiceAmt = 0;
                var TotalAsoDraftAmt = 0;
                var TotalPayrollAmt = 0;
                var i, row, ServiceAmtCell, ServiceAmtCellValue;
                var rgASOServices = $find('<%=rgASOServices.ClientID %>');
                if (rgASOServices.get_masterTableView().get_dataItems().length != 0) {
                    for (i = 0; i < rgASOServices.get_masterTableView().get_dataItems().length; i++) {
                        row = rgASOServices.get_masterTableView().get_dataItems()[i];
                        ServiceAmtCell = row.get_cell("ServiceAmount");
                        ServiceAmtCellValue = rgASOServices.get_batchEditingManager().getCellValue(ServiceAmtCell);

                        if ($telerik.findControl(rgASOServices.get_masterTableView().get_dataItems()[i].get_element(), "rntbEditAmount") != undefined) {
                            TotalServiceAmt = parseFloat(TotalServiceAmt) + $telerik.findControl(rgASOServices.get_masterTableView().get_dataItems()[i].get_element(), "rntbEditAmount").get_value();
                        }
                        else {
                            var ServiceAmt = 0;
                            if (ServiceAmtCellValue != "")
                                ServiceAmt = ServiceAmtCellValue

                            TotalServiceAmt = parseFloat(TotalServiceAmt) + parseFloat(numberFormat(ServiceAmt));
                        }
                        if ($telerik.findElement(rgASOServices.get_masterTableView().get_dataItems()[i].get_element(), "cbASOFlag").checked == true) {
                            row = rgASOServices.get_masterTableView().get_dataItems()[i];
                            ServiceAmtCell = row.get_cell("ServiceAmount");
                            ServiceAmtCellValue = rgASOServices.get_batchEditingManager().getCellValue(ServiceAmtCell);

                            if ($telerik.findControl(rgASOServices.get_masterTableView().get_dataItems()[i].get_element(), "rntbEditAmount") != undefined) {
                                TotalAsoDraftAmt = parseFloat(TotalAsoDraftAmt) + $telerik.findControl(rgASOServices.get_masterTableView().get_dataItems()[i].get_element(), "rntbEditAmount").get_value();
                            }
                            else {
                                var ServiceAmt = 0;
                                if (ServiceAmtCellValue != "")
                                    ServiceAmt = ServiceAmtCellValue

                                TotalAsoDraftAmt = parseFloat(TotalAsoDraftAmt) + parseFloat(numberFormat(ServiceAmt));
                            }
                        }
                        if ($telerik.findElement(rgASOServices.get_masterTableView().get_dataItems()[i].get_element(), "cbPayFlag").checked == true) {
                            row = rgASOServices.get_masterTableView().get_dataItems()[i];
                            ServiceAmtCell = row.get_cell("ServiceAmount");
                            ServiceAmtCellValue = rgASOServices.get_batchEditingManager().getCellValue(ServiceAmtCell);

                            if ($telerik.findControl(rgASOServices.get_masterTableView().get_dataItems()[i].get_element(), "rntbEditAmount") != undefined) {
                                TotalPayrollAmt = parseFloat(TotalPayrollAmt) + $telerik.findControl(rgASOServices.get_masterTableView().get_dataItems()[i].get_element(), "rntbEditAmount").get_value();
                            }
                            else {
                                var ServiceAmt = 0;
                                if (ServiceAmtCellValue != "")
                                    ServiceAmt = ServiceAmtCellValue

                                TotalPayrollAmt = parseFloat(TotalPayrollAmt) + parseFloat(numberFormat(ServiceAmt));
                            }
                        }
                    }
                    $find("<%= rntbTotSerAmt.ClientID %>").set_value(TotalAsoDraftAmt);
                    $find("<%= rntbASODraftAmt.ClientID %>").set_value(TotalServiceAmt);
                    $find("<%= rntbPayrollDraftAmt.ClientID %>").set_value(TotalPayrollAmt);
                }
            }

            function numberFormat(currency) {
                var curr = currency.toString().split(".");
                var number = curr[0].replace(/[^0-9]/g, '');
                if (curr[0].indexOf("-") != -1)
                    number = "-" + number;
                if (curr[1] != undefined)
                    return number + "." + curr[1];
                else
                    return number;
            }

            function ibASOAttachment_OnClientClick(sender) {
                var rgASOServices = $find("<%= rgASOServices.ClientID %>");
                if (rgASOServices.get_batchEditingManager().hasChanges(rgASOServices.get_masterTableView()) == true) {
                    alert("Please save or cancel the changes.");
                    return false;
                }
                else {
                    var rowindex = sender.getAttribute("RowIndex");
                    var rgASOServices = $find("<%= rgASOServices.ClientID%>").get_masterTableView();
                    $find("<% =rgASOServices.ClientID %>").clearSelectedItems();
                    rgASOServices.get_dataItems()[rowindex].set_selected(true);
                    var GrpASOTxnId = rgASOServices.get_selectedItems()[0].getDataKeyValue("grp_aso_txn_id");
                    document.getElementById("<%= ucClientAttachments.ClientID %>" + "_hfCurrentContextAttchmtId").value = "GRP_ASO_TXN_ID"
                    document.getElementById("<%= ucClientAttachments.ClientID %>" + "_hfGrpASOTxnId").value = GrpASOTxnId;
                    document.getElementById("<%= ucClientAttachments.ClientID %>" + "_hfShowHierarchy").value = "N";
                    $find("<%= ucClientAttachments.ClientID %>_rwAttachment").show();
                    GetBindAttachments();
                    return false;
                }
            }

            //rgASOService - End

            //TxnHistory - Start

            function rgTxnHistory_OnGridCreated(sender, args) {
                var decidedHt = 250;
                var scrollArea = sender.GridDataDiv;
                var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                if (scrollArea != null) {
                    if (decidedHt > dataHeight) {
                        scrollArea.style.height = dataHeight + 17 + "px";
                    }
                    else {
                        scrollArea.style.height = decidedHt + "px";
                    }
                }
                if ($find("<%= rwTxnHistory.ClientID %>") != null) {
                    $find("<%= rwTxnHistory.ClientID %>").set_height(document.getElementById("<%= tblTxnHistory.ClientID %>").clientHeight + 50);
                }
            }

            function rgTxnHistory_OnComand(sender, args) {
                args.set_cancel(true);
                if (args.get_commandName() == "Filter" || args.get_commandName() == "Sort") {
                    BindTxnHistory();
                }
            }

            function rbTxnHistory_OnClientClicking(sender, args) {
                var rgASOServices = $find("<%= rgASOServices.ClientID %>");
                if (rgASOServices.get_batchEditingManager().hasChanges(rgASOServices.get_masterTableView()) == true) {
                    alert("Please save or cancel the changes.");
                    args.set_cancel(true);
                }
                else if (document.getElementById("<%= hfGrpASOHdrId.ClientID %>").value == "") {
                    alert("Please select a Aso Service Txns");
                    args.set_cancel(true);
                }
            }

            function rbTxnHistory_OnClientClicked(sender, args) {
                $telerik.findElement($find("<%= rgTxnHistory.ClientID %>").get_element(), "lnkClearFilter").style.display = "none";
                $find("<%= rgTxnHistory.ClientID %>").get_masterTableView().hideFilterItem();
                $telerik.findElement($find("<%= rgTxnHistory.ClientID %>").get_element(), "lnkShowHideFilter").innerHTML = "Show Filter";
                ClearTxnHistory();
            }

            function BindTxnHistory() {
                $find("<%=ralpGroupPayrollTxn.ClientID %>").show("<%=rgTxnHistory.ClientID %>");
                var P_GRP_ASO_TXN_ID = $find("rgASOServices").get_masterTableView().get_selectedItems()[0].getDataKeyValue("grp_aso_txn_id");
                var filterExpressions = $find("<%= rgTxnHistory.ClientID %>").get_masterTableView().get_filterExpressions();
                var sortExpressions = $find("<%= rgTxnHistory.ClientID %>").get_masterTableView().get_sortExpressions();
                PageMethods.GetTxnHistory(P_GRP_ASO_TXN_ID, sortExpressions.toString(), filterExpressions.toList(), GetTxnHistorySuccess, GetTxnHistoryFailure);
            }

            function GetTxnHistorySuccess(TxnHistoryList) {
                var rgTxnHistory = $find("<%= rgTxnHistory.ClientID%>").get_masterTableView();
                if (TxnHistoryList.length > 0) {
                    if (TxnHistoryList[0].ErrMsg == "SUCCESS") {
                        rgTxnHistory.set_dataSource(TxnHistoryList);
                        rgTxnHistory.dataBind();
                        rgTxnHistory.selectItem(rgTxnHistory.get_dataItems()[0].get_element());
                    }
                    else {
                        alert(TxnHistoryList[0].ErrMsg);
                    }
                }
                else {
                    BindrgTxnHistoryEmptyGrid();
                }
                rgTxnHistory_OnGridCreated($find("<%= rgTxnHistory.ClientID %>"), '');
                $find("<%= rwTxnHistory.ClientID %>").show();
                $find("<%=ralpGroupPayrollTxn.ClientID %>").hide("<%=rgTxnHistory.ClientID %>");
            }

            function GetTxnHistoryFailure(PayrollHistoryList) {
                $find("<%=ralpGroupPayrollTxn.ClientID %>").hide("<%=rgTxnHistory.ClientID %>");
                alert(PayrollHistoryList.get_message());
            }

            function rwTxnHistory_OnClientShow(sender, args) {
                rgTxnHistory_OnGridCreated($find("<%= rgTxnHistory.ClientID %>"), '');
                $find("<%= rwTxnHistory.ClientID %>").set_height(document.getElementById("<%= tblTxnHistory.ClientID %>").clientHeight + 65 + "px");
            }

            function lnkShowHideFilter_OnClientClick(sender) {
                if (sender.innerHTML == "Show Filter") {
                    $find("<%= rgTxnHistory.ClientID %>").get_masterTableView().showFilterItem();
                    sender.innerHTML = "Hide Filter";
                    $telerik.findElement($find("<%= rgTxnHistory.ClientID %>").get_element(), "lnkClearFilter").style.display = "";
                }
                else {
                    $find("<%= rgTxnHistory.ClientID %>").get_masterTableView().hideFilterItem();
                    sender.innerHTML = "Show Filter";
                    $telerik.findElement($find("<%= rgTxnHistory.ClientID %>").get_element(), "lnkClearFilter").style.display = "none";
                    ClearTxnHistory();
                }
                rgTxnHistory_OnGridCreated($find("<%= rgTxnHistory.ClientID %>"), '');
                return false;
            }

            function lnkClearFilter_OnClientClick(sender) {
                ClearTxnHistory();
                return false;
            }

            function ClearTxnHistory() {
                var rgTxnHistory = $find("<%= rgTxnHistory.ClientID %>");
                var filterRow = $telerik.$(rgTxnHistory.get_element()).find(".rgFilterRow");
                $telerik.findElement(filterRow[0], "txnhis_datetime").value = "";
                $telerik.findElement(filterRow[0], "aso_status_code").value = "";
                $telerik.findElement(filterRow[0], "Txncreated_by").value = "";
                rgTxnHistory.get_masterTableView().get_filterExpressions().clear();
                BindTxnHistory();
            }

            function imgRefresh_OnClientClick(sender) {
                BindTxnHistory();
                return false;
            }

            function BindrgTxnHistoryEmptyGrid() {
                $find("<%= rgTxnHistory.ClientID %>").get_masterTableView().set_virtualItemCount(0);
                $find("<%= rgTxnHistory.ClientID %>").get_masterTableView().set_dataSource(new Array());
                $find("<%= rgTxnHistory.ClientID %>").get_masterTableView().dataBind();
                $find("<%= rwTxnHistory.ClientID %>").set_height(230);
                $find("<%= rgTxnHistory.ClientID %>").GridDataDiv.style.height = "50px"
            }

            //TxnHistory - End
        </script>
    </telerik:RadScriptBlock>
    <div>
        <table id="tblGroupPayrollTxn" runat="server" width="100%" style="table-layout: fixed">
            <tr>
                <td>
                    <asp:HiddenField ID="hfGRPID" runat="server" />
                    <asp:HiddenField ID="hfGrpASOHdrId" runat="server" />
                </td>
            </tr>
            <tr>
                <td>
                    <table>
                        <tr>
                            <td>
                                <table width="100%" id="tblGroupAsoHdr">
                                    <tr>
                                        <td valign="top">
                                            <asp:ImageButton ID="ibFindGroups" runat="server" ImageUrl="~/Picture/FindImage.jpg"
                                                Width="18px" Height="18px" ToolTip="Search Group" OnClientClick=" return ibFindGroups_OnClientClick(this);" />
                                        </td>
                                        <td valign="top">
                                            <asp:Label ID="lbGroup" runat="server" Text="Group"></asp:Label>
                                        </td>
                                        <td valign="top">
                                            <telerik:RadComboBox ID="rcbGroup" runat="server" Width="260px" MarkFirstMatch="true"
                                                Filter="StartsWith" DropDownWidth="450px" HighlightTemplatedItems="true" ChangeTextOnKeyBoardNavigation="true"
                                                OnClientKeyPressing="OnClientKeyPressing" TabIndex="1" AppendDataBoundItems="true"
                                                AutoPostBack="false" OnClientDropDownClosed="rcbGroup_OnClientDropDownClosed"
                                                DataValueField="GRP_ID" DataTextField="NAME" OnClientSelectedIndexChanged="rcbGroup_OnClientSelectedIndexChanged"
                                                OnClientItemsRequesting="rcbGroup_ClientItemsRequesting" OnClientItemsRequested="OnClientItemsRequested"
                                                EnableLoadOnDemand="true">
                                                <HeaderTemplate>
                                                    <table width="100%">
                                                        <tr>
                                                            <td align="left" style="width: 250px;" valign="top">
                                                                <asp:Label ID="lblLOVName" runat="server" Text="Name"></asp:Label>
                                                            </td>
                                                            <td align="left" valign="top">
                                                                <asp:Label ID="lblLOVGrpNum" runat="server" Text="Group Num"></asp:Label>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </HeaderTemplate>
                                                <ClientItemTemplate>
                                                      <table width="100%">
                                                         <tr>
                                                            <td align="left" style="width: 250px;" valign="top">
                                                                   #= Attributes.NAME #
                                                            </td>                                                                   
                                                            <td align="left" valign="top">
                                                                   #= Attributes.GRP_NUM #
                                                            </td>
                                                         </tr>
                                                       </table>
                                                </ClientItemTemplate>
                                                <WebServiceSettings Path="GroupPayrollTxnClient.aspx" Method="GetGrp">
                                                </WebServiceSettings>
                                            </telerik:RadComboBox>
                                            <asp:Label ID="lblGrp" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                            <asp:RequiredFieldValidator ID="rfvGroup" runat="server" Display="Dynamic" ControlToValidate="rcbGroup"
                                                ErrorMessage="<br>Please select Group" ForeColor="Red" ValidationGroup="valGrpPayrollHdr"></asp:RequiredFieldValidator>
                                        </td>
                                        <td style="width: 80px;" valign="top">
                                            <asp:Label ID="lblGroupNum" runat="server" Text="Group Num"></asp:Label>
                                        </td>
                                        <td width="150px" valign="top">
                                            <telerik:RadTextBox ID="rtbGroupNum" runat="server" ReadOnly="true" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                Enabled="false" Width="140px" onkeydown="PreventBackSpaceTemp(this, event);">
                                            </telerik:RadTextBox>
                                        </td>
                                        <td valign="top" style="white-space: nowrap">
                                            <asp:Label ID="lbPayrollDate" runat="server" Text="Payroll Date"></asp:Label>
                                        </td>
                                        <td valign="top">
                                            <telerik:RadComboBox ID="rcbPayrollDate" runat="server" Width="100px" MarkFirstMatch="true"
                                                TabIndex="2" AutoPostBack="false" EnableLoadOnDemand="true" HighlightTemplatedItems="true"
                                                Filter="StartsWith" ChangeTextOnKeyBoardNavigation="true" Height="200px" DropDownWidth="340px"
                                                AppendDataBoundItems="true" DataTextField="PayrollDate" DataValueField="aso_pay_sch_id"
                                                OnClientItemsRequesting="rcbPayrollDate_OnClientItemsRequesting" OnClientItemsRequested="OnClientItemsRequested"
                                                OnClientKeyPressing="OnClientKeyPressing" OnClientDropDownClosed="rcbPayrollDate_OnClientDropDownClosed"
                                                OnClientSelectedIndexChanged="rcbPayrollDate_OnClientSelectedIndexChanged" OnClientDropDownOpening="rcbPayrollDate_OnClientDropDownOpening">
                                                <HeaderTemplate>
                                                    <table>
                                                        <tr>
                                                            <td style="width: 100px;" align="left" valign="top">
                                                                <asp:Label ID="lblHdrDay" runat="server" Text="Day"></asp:Label>
                                                            </td>
                                                            <td style="width: 100px;" align="left" valign="top">
                                                                <asp:Label ID="lblHdrPayrollDate" runat="server" Text="Payroll Date"></asp:Label>
                                                            </td>
                                                            <td align="left" valign="top">
                                                                <asp:Label ID="lblHdrCycleType" runat="server" Text="Cycle Type"></asp:Label>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </HeaderTemplate>
                                                <ClientItemTemplate>
                                                    <table width="100%" style="table-layout: fixed;">
                                                         <tr>
                                                            <td style="width: 100px;" align="left" valign="top">
                                                                   #= Attributes.schedule_date #
                                                            </td>                                                                   
                                                            <td style="width: 100px;" align="left" valign="top">
                                                                   #= Attributes.PayrollDate #
                                                            </td>
                                                             <td align="left" valign="top">
                                                                   #= Attributes.CycleType #
                                                            </td>
                                                         </tr>
                                                       </table>
                                                </ClientItemTemplate>
                                                <WebServiceSettings Path="GroupPayrollTxnClient.aspx" Method="GetPayrollDate">
                                                </WebServiceSettings>
                                            </telerik:RadComboBox>
                                            <asp:Label ID="lblPayroll" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                            <br />
                                            <asp:RequiredFieldValidator ID="rfvPayrollDate" runat="server" ErrorMessage="Please select Payroll Date"
                                                ValidationGroup="valGrpPayrollHdr" ControlToValidate="rcbPayrollDate" Display="Dynamic"
                                                ForeColor="Red"></asp:RequiredFieldValidator>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td>
                                            <asp:ImageButton ID="ibAddRec" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                Style="display: none" OnClientClick="return ibAddRec_OnClientClick(this);" CommandName="InitInsert"
                                                ToolTip="Insert" Width="18px" Height="18px" />
                                        </td>
                                        <td valign="top">
                                            <asp:Label ID="lblCycle" runat="server" Text="Cycle"></asp:Label>
                                        </td>
                                        <td valign="top">
                                            <telerik:RadTextBox ID="rtbCycle" runat="server" ReadOnly="true" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                Enabled="false" Width="100px" onkeydown="PreventBackSpaceTemp(this, event);">
                                            </telerik:RadTextBox>
                                        </td>
                                        <td valign="top" style="white-space: nowrap">
                                            <asp:Label ID="lblStatus" runat="server" Text="Status"></asp:Label>
                                        </td>
                                        <td valign="top">
                                            <telerik:RadComboBox ID="rcbStatus" runat="server" Width="140px" MarkFirstMatch="true"
                                                TabIndex="3" HighlightTemplatedItems="true" ChangeTextOnKeyBoardNavigation="true"
                                                Filter="StartsWith" DropDownWidth="200px" OnClientKeyPress="OnClientKeyPressing"
                                                OnClientDropDownOpening="rcbStatus_OnClientDropDownOpening" AppendDataBoundItems="true"
                                                AutoPostBack="false" EnableLoadOnDemand="true">
                                                <Items>
                                                    <telerik:RadComboBoxItem runat="server" Text="NEW" Value="NEW" Selected="true" />
                                                    <telerik:RadComboBoxItem runat="server" Text="IN-PROCESS" Value="IN-PROCESS" />
                                                    <telerik:RadComboBoxItem runat="server" Text="COMPLETED" Value="COMPLETED" />
                                                    <telerik:RadComboBoxItem runat="server" Text="CANCELLED" Value="CANCELLED" />
                                                </Items>
                                            </telerik:RadComboBox>
                                        </td>
                                        <td valign="top" style="white-space: nowrap">
                                            <asp:Label ID="lblASOFeeMethod" runat="server" Text="ASO Fee Method"></asp:Label>
                                        </td>
                                        <td valign="top">
                                            <telerik:RadTextBox ID="rtbASOFeeMethod" runat="server" ReadOnly="true" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                Width="100px" onkeydown="PreventBackSpaceTemp(this, event);" Enabled="false">
                                            </telerik:RadTextBox>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td>
                                        </td>
                                        <td valign="top">
                                            <asp:Label ID="lblHeadCount" runat="server" Text="Headcount"></asp:Label>
                                        </td>
                                        <td id="tdHeadcount" runat="server" valign="top">
                                            <telerik:RadNumericTextBox ID="rntbHeadCount" runat="server" TabIndex="4" Style="text-align: right;"
                                                MaxLength="5" NumberFormat-DecimalDigits="0" Width="100px" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                onkeydown="PreventBackSpaceTemp(this, event);" NumberFormat-GroupSeparator="">
                                            </telerik:RadNumericTextBox>
                                            <asp:Label ID="lblHead" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                            <asp:RequiredFieldValidator ID="rfvHeadCount" runat="server" Display="Dynamic" ValidationGroup="valGrpPayrollHdr"
                                                ErrorMessage="<br>Please enter HeadCount" ControlToValidate="rntbHeadCount" ForeColor="Red"></asp:RequiredFieldValidator>
                                            <asp:RangeValidator ID="rvHeadCount" runat="server" Display="Dynamic" ValidationGroup="valGrpPayrollHdr"
                                                Font-Size="Small" ForeColor="Red" ControlToValidate="rntbHeadCount" MinimumValue="-9999"
                                                MaximumValue="9999" Type="Currency" ErrorMessage="<br>Field must be of form 9999"></asp:RangeValidator>
                                        </td>
                                        <td id="tdPercentage" runat="server" valign="top" style="display: none;">
                                            <telerik:RadNumericTextBox ID="rntbPercentage" runat="server" TabIndex="4" Style="text-align: right;"
                                                MaxLength="7" NumberFormat-DecimalDigits="2" Width="100px" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                onkeydown="PreventBackSpaceTemp(this, event);" NumberFormat-GroupSeparator="">
                                            </telerik:RadNumericTextBox>
                                            <asp:Label ID="lblPercentage" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                            <asp:RequiredFieldValidator ID="rfvPercentage" runat="server" Display="Dynamic" ValidationGroup="valGrpPayrollHdr"
                                                ErrorMessage="<br>Please enter Percentage" ControlToValidate="rntbPercentage"
                                                ForeColor="Red"></asp:RequiredFieldValidator>
                                            <asp:RangeValidator ID="rvPercentage" runat="server" Display="Dynamic" ValidationGroup="valGrpPayrollHdr"
                                                Font-Size="Small" ForeColor="Red" ControlToValidate="rntbPercentage" MinimumValue="-999.99"
                                                MaximumValue="999.99" Type="Currency" ErrorMessage="<br>Field must be of form 999.99"></asp:RangeValidator>
                                        </td>
                                        <td valign="top" width="100px">
                                            <asp:Label ID="lblASODraftDate" runat="server" Text="ASO Draft Date"></asp:Label>
                                        </td>
                                        <td valign="top">
                                            <telerik:RadDatePicker ID="rdpASODraftDate" runat="server" DateInput-DateFormat="MM-dd-yyyy"
                                                MaxDate="01-01-3000" MinDate="01-01-1800" Enabled="false" Width="100px">
                                                <DateInput ID="diDate" runat="server" ClientEvents-OnKeyPress="FilterRestrictEnterKey"
                                                    ReadOnly="true">
                                                </DateInput>
                                            </telerik:RadDatePicker>
                                            <asp:Label ID="lblAsoDraft" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                            <asp:RequiredFieldValidator ID="rfvIAsoDraft" Display="Dynamic" runat="server" ForeColor="Red"
                                                ValidationGroup="valGrpPayrollHdr" ControlToValidate="rdpASODraftDate" ErrorMessage="<br/>Please select ASO Draft Date"></asp:RequiredFieldValidator>
                                        </td>
                                        <td valign="top">
                                            <asp:Label ID="lblPayDraftDate" runat="server" Text="Pay Draft Date"></asp:Label>
                                        </td>
                                        <td valign="top">
                                            <telerik:RadDatePicker ID="rdpPayDraftDate" runat="server" Enabled="false" DateInput-DateFormat="MM-dd-yyyy"
                                                Width="100px" MaxDate="01-01-3000" MinDate="01-01-1800">
                                                <DateInput ID="diPayDraft" runat="server" ClientEvents-OnKeyPress="FilterRestrictEnterKey"
                                                    ReadOnly="true">
                                                </DateInput>
                                            </telerik:RadDatePicker>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td valign="top" colspan="2" align="right">
                                            <asp:Label ID="lblDescription" runat="server" Text="Description"></asp:Label>
                                        </td>
                                        <td valign="top">
                                            <telerik:RadTextBox ID="rtbDescription" runat="server" MaxLength="80" Style="text-transform: uppercase"
                                                TabIndex="5" ClientEvents-OnKeyPress="RestrictEnterKey" Width="300px" onkeydown="PreventBackSpaceTemp(this, event);">
                                            </telerik:RadTextBox>
                                            <asp:Label ID="lblDes" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                            <asp:RequiredFieldValidator ID="rfvDescription" runat="server" ForeColor="Red" ControlToValidate="rtbDescription"
                                                Display="Dynamic" ValidationGroup="valGrpPayrollHdr" ErrorMessage="<br>Please enter Description"></asp:RequiredFieldValidator>
                                        </td>
                                        <td valign="top">
                                            <telerik:RadButton ID="rbInsUpd" runat="server" Text="Save" ValidationGroup="valGrpPayrollHdr"
                                                AutoPostBack="false" Width="45px" ToolTip="Save" TabIndex="6" OnClientClicking="rbInsUpd_OnClientClicking">
                                            </telerik:RadButton>
                                            <telerik:RadButton ID="rbCancel" runat="server" Text="Cancel" TabIndex="7" ToolTip="Cancel"
                                                AutoPostBack="false" OnClientClicking="rbCancel_OnClientClicking" Width="45px">
                                            </telerik:RadButton>
                                        </td>
                                        <td valign="top">
                                            <telerik:RadButton ID="rbHistory" runat="server" Text="History" TabIndex="8" AutoPostBack="false"
                                                ToolTip="Enter value for History" Width="45px" OnClientClicked="rbHistory_OnClientClicked"
                                                OnClientClicking="rbHistory_OnClientClicking">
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
                    <table width="100%" style="table-layout: fixed">
                        <tr>
                            <td>
                                <telerik:RadGrid ID="rgASOServices" runat="server" AllowSorting="True" AllowPaging="false"
                                    Width="100%" AllowFilteringByColumn="true" GroupPanelPosition="Top" ResolvedRenderMode="Classic">
                                    <GroupingSettings CaseSensitive="false" />
                                    <ClientSettings EnablePostBackOnRowClick="false">
                                        <Selecting AllowRowSelect="true" />
                                        <ClientEvents OnGridCreated="rgASOServices_OnGridCreated" OnCommand="rgASOServices_OnCommand"
                                            OnBatchEditOpening="rgASOServices_OnBatchEditOpening" OnBatchEditOpened="rgASOServices_OnBatchEditOpened"
                                            OnRowDataBound="rgASOServices_OnRowDataBound" OnBatchEditCellValueChanged="rgASOServices_OnBatchEditCellValueChanged" />
                                        <Scrolling AllowScroll="True" UseStaticHeaders="True" FrozenColumnsCount="2" />
                                    </ClientSettings>
                                    <ValidationSettings ValidationGroup="valGrpPayroll" />
                                    <MasterTableView AutoGenerateColumns="False" EditMode="Batch" AllowMultiColumnSorting="true"
                                        ClientDataKeyNames="ServiceAmount,Remarks,status,recipient,DocReq,ASODraft,PayDraft,Paid,SchDays,PaymentMethod,Service,Address,add_id,grp_aso_id,grp_aso_txn_id,grp_aso_hdr_id"
                                        CommandItemDisplay="Top">
                                        <BatchEditingSettings EditType="Row" OpenEditingEvent="Click" />
                                        <CommandItemTemplate>
                                            <table width="100%">
                                                <tr>
                                                    <td style="padding-left: 10px; white-space: nowrap; width: 3px" valign="top">
                                                        <asp:Label ID="lblASOServices" runat="server" Text="ASO Services"></asp:Label>
                                                    </td>
                                                    <td style="width: 10px; white-space: nowrap;" valign="top">
                                                        <asp:ImageButton ID="ibSaveCommChanges" runat="server" CommandName="Update" ImageUrl="~/Picture/Save.gif"
                                                            ToolTip="Save changes" Style="display: none" OnClientClick="return ibSaveCommChanges_Click(this);" />
                                                    </td>
                                                    <td style="white-space: nowrap; width: 75px" valign="top">
                                                        <asp:LinkButton ID="lnkSaveCommChanges" runat="server" Text="Save changes" CommandName="Update"
                                                            Style="display: none" OnClientClick="return ibSaveCommChanges_Click(this);"></asp:LinkButton>
                                                    </td>
                                                    <td style="white-space: nowrap; width: 10px" valign="top">
                                                        <asp:ImageButton ID="ibCancelChanges" runat="server" ImageUrl="~/Picture/Cancel.gif"
                                                            ToolTip="Cancel changes" Style="display: none" CommandName="Cancel" OnClientClick="return ibCancelChanges_OnClientClick(this);" />
                                                    </td>
                                                    <td style="white-space: nowrap;" valign="top">
                                                        <asp:LinkButton ID="lnkCancelChanges" runat="server" Text="Cancel changes" CommandName="Cancel"
                                                            Style="display: none" OnClientClick="return ibCancelChanges_OnClientClick(this);"></asp:LinkButton>
                                                    </td>
                                                    <td align="right" width="70px" style="white-space: nowrap" valign="top">
                                                        <asp:LinkButton ID="lnkAsoClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                            OnClientClick="return lnkAsoClearFilter_OnClientClick(this);">
                                                        </asp:LinkButton>
                                                    </td>
                                                    <td align="right" width="63px" style="white-space: nowrap" valign="top">
                                                        <asp:LinkButton ID="lnkAsoShowHideFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"
                                                            OnClientClick="return lnkAsoShowHideFilter_OnClientClick(this);">
                                                        </asp:LinkButton>
                                                    </td>
                                                    <td align="right" width="20px" style="white-space: nowrap;" valign="top">
                                                        <asp:ImageButton ID="ibAsoRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                            Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" OnClientClick="return ibAsoRefresh_OnClientClick(this)" />
                                                    </td>
                                                </tr>
                                            </table>
                                        </CommandItemTemplate>
                                        <Columns>
                                            <telerik:GridTemplateColumn HeaderText="" ItemStyle-VerticalAlign="Top" UniqueName="RepAttachmentColumn"
                                                AllowFiltering="false" Display="true">
                                                <ItemTemplate>
                                                    <asp:ImageButton ID="ibASOAttachment" runat="server" ToolTip="Attachments" ImageUrl="~/Picture/paper_clip.png"
                                                        Width="18px" Height="18px" OnClientClick="return ibASOAttachment_OnClientClick(this);" />
                                                </ItemTemplate>
                                                <HeaderStyle VerticalAlign="Top" Wrap="false" Width="50px"></HeaderStyle>
                                                <ItemStyle HorizontalAlign="Center" Wrap="false" Width="50px" VerticalAlign="Top" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridBoundColumn DataField="Service" FilterControlAltText="Filter Service column"
                                                AutoPostBackOnFilter="True" CurrentFilterFunction="StartsWith" HeaderText="Service"
                                                ReadOnly="true" SortExpression="Service" UniqueName="Service" FilterControlWidth="70%">
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="100px" Wrap="false" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridTemplateColumn DataField="ServiceAmount" FilterControlAltText="Filter ServiceAmount column"
                                                AutoPostBackOnFilter="True" DataType="System.Decimal" CurrentFilterFunction="EqualTo"
                                                HeaderText="Service Amount" SortExpression="ServiceAmount" UniqueName="ServiceAmount"
                                                FilterControlWidth="70%">
                                                <ItemTemplate>
                                                    <asp:Label ID="lblServiceamount" SkinID="NoBold" runat="server" Style="text-align: right;"></asp:Label>
                                                </ItemTemplate>
                                                <EditItemTemplate>
                                                    <asp:Label ID="lblServAmt" runat="server" SkinID="NoBold" Style="text-align: right;"></asp:Label>
                                                    <telerik:RadNumericTextBox ID="rntbEditAmount" MaxLength="10" Width="80%" runat="server"
                                                        NumberFormat-DecimalDigits="2" EnabledStyle-HorizontalAlign="Right" onkeydown="PreventBackSpaceTemp(this, event);"
                                                        ClientEvents-OnKeyPress="RestrictEnterKey" ClientEvents-OnBlur="rntbEditAmount_OnBlur">
                                                    </telerik:RadNumericTextBox>
                                                    <asp:RangeValidator ID="rvServiceAmount" runat="server" ControlToValidate="rntbEditAmount"
                                                        Display="Dynamic" ValidationGroup="valGrpPayroll" ErrorMessage="<br/>Field must be of form<br/>999,999.99"
                                                        MinimumValue="-999999.99" MaximumValue="999999.99" ForeColor="Red" Type="Currency"></asp:RangeValidator>
                                                </EditItemTemplate>
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="130px" />
                                                <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="130px" Wrap="false" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="status" FilterControlAltText="Filter status column"
                                                AutoPostBackOnFilter="True" CurrentFilterFunction="StartsWith" FilterControlWidth="70%"
                                                HeaderText="Status" SortExpression="status" UniqueName="status">
                                                <ItemTemplate>
                                                    <asp:Label ID="lblStatusCode" runat="server" SkinID="NoBold"></asp:Label>
                                                </ItemTemplate>
                                                <EditItemTemplate>
                                                    <telerik:RadComboBox ID="rcbIStatus" runat="server" Width="95%" OnClientSelectedIndexChanged="rcbIStatus_OnClientSelectedIndexChanged"
                                                        HighlightTemplatedItems="true" DataTextField="aso_status_code" DataValueField="aso_status_code"
                                                        ChangeTextOnKeyBoardNavigation="true" AutoPostBack="false" OnClientKeyPressing="OnClientKeyPressing"
                                                        DropDownWidth="200px" AppendDataBoundItems="true" EnableLoadOnDemand="true">
                                                        <HeaderTemplate>
                                                            <table width="100%" style="table-layout: fixed;">
                                                                <tr>
                                                                    <td align="left" style="width: 80px" valign="top">
                                                                        <asp:Label ID="lblLOVStatus" runat="server" Text="Status"></asp:Label>
                                                                    </td>
                                                                    <td align="left" valign="top">
                                                                        <asp:Label ID="lblLOVDesc" runat="server" Text="Description"></asp:Label>
                                                                    </td>
                                                                </tr>
                                                            </table>
                                                        </HeaderTemplate>
                                                        <ClientItemTemplate>
                                                            <table width="100%" style="table-layout: fixed;">
                                                                <tr>
                                                                 <td align="left" style="width: 60%;" valign="top">
                                                                   #= Attributes.aso_status_code #
                                                                 </td>                                                                   
                                                                 <td align="left" valign="top">
                                                                   #= Attributes.description #
                                                                 </td>
                                                               </tr>
                                                            </table>
                                                        </ClientItemTemplate>
                                                        <WebServiceSettings Path="GroupPayrollTxnClient.aspx" Method="GetStatus">
                                                        </WebServiceSettings>
                                                    </telerik:RadComboBox>
                                                </EditItemTemplate>
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="120px" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="120px" Wrap="false" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="Remarks" FilterControlAltText="Filter Remarks column"
                                                AutoPostBackOnFilter="True" CurrentFilterFunction="StartsWith" FilterControlWidth="70%"
                                                HeaderText="Remarks" SortExpression="Remarks" UniqueName="Remarks">
                                                <ItemTemplate>
                                                    <asp:Label ID="lblRemarks" runat="server" SkinID="NoBold"></asp:Label>
                                                </ItemTemplate>
                                                <EditItemTemplate>
                                                    <telerik:RadTextBox ID="rtbRemarks" runat="server" MaxLength="80" Style="text-transform: uppercase"
                                                        ClientEvents-OnKeyPress="RestrictEnterKey" Width="200px" onkeydown="PreventBackSpaceTemp(this, event);">
                                                    </telerik:RadTextBox>
                                                </EditItemTemplate>
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="250px" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="250px" Wrap="false" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="DocReq" FilterControlAltText="Filter DocReq column"
                                                AutoPostBackOnFilter="True" CurrentFilterFunction="EqualTo" FilterControlWidth="70%"
                                                ReadOnly="true" HeaderText="Doc</br>Req?" SortExpression="DocReq" UniqueName="DocReq">
                                                <FilterTemplate>
                                                    <telerik:RadComboBox ID="rcbDocReq" runat="server" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("DocReq").CurrentFilterValue %>'
                                                        OnClientSelectedIndexChanged="rcbDocReq_OnClientSelectedIndexChanged" Width="50px"
                                                        OnClientKeyPressing="OnClientKeyPressing" MarkFirstMatch="true" HighlightTemplatedItems="true"
                                                        CurrentFilterFunction="StartsWith" ChangeTextOnKeyBoardNavigation="true">
                                                        <Items>
                                                            <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                            <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                            <telerik:RadComboBoxItem Text="No" Value="N" />
                                                        </Items>
                                                    </telerik:RadComboBox>
                                                    <telerik:RadScriptBlock ID="rsbDocReq" runat="server">
                                                        <script type="text/javascript">
                                                            function rcbDocReq_OnClientSelectedIndexChanged(sender, args) {
                                                                var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                if (args.get_item().get_value() == "All")
                                                                    tableView.filter("DocReq", args.get_item().get_value(), "NoFilter");
                                                                else
                                                                    tableView.filter("DocReq", args.get_item().get_value(), "EqualTo");

                                                            }
                                                        </script>
                                                    </telerik:RadScriptBlock>
                                                </FilterTemplate>
                                                <ItemTemplate>
                                                    <asp:CheckBox ID="cbDocReq" runat="server" Enabled="false" SkinID="NoBold" />
                                                </ItemTemplate>
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="60px" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="80px" Wrap="false" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="ASODraft" FilterControlAltText="Filter ASODraft column"
                                                AutoPostBackOnFilter="True" CurrentFilterFunction="EqualTo" FilterControlWidth="70%"
                                                ReadOnly="true" HeaderText="ASO</br>Draft" SortExpression="ASODraft" UniqueName="ASODraft">
                                                <FilterTemplate>
                                                    <telerik:RadComboBox ID="rcbASO" runat="server" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("ASODraft").CurrentFilterValue %>'
                                                        OnClientSelectedIndexChanged="rcbConfirmASO_OnClientSelectedIndexChanged" Width="50px"
                                                        OnClientKeyPressing="OnClientKeyPressing" Filter="StartsWith" MarkFirstMatch="true"
                                                        HighlightTemplatedItems="true" CurrentFilterFunction="StartsWith" ChangeTextOnKeyBoardNavigation="true">
                                                        <Items>
                                                            <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                            <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                            <telerik:RadComboBoxItem Text="No" Value="N" />
                                                        </Items>
                                                    </telerik:RadComboBox>
                                                    <telerik:RadScriptBlock ID="rsbASO" runat="server">
                                                        <script type="text/javascript">
                                                            function rcbConfirmASO_OnClientSelectedIndexChanged(sender, args) {
                                                                var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                if (args.get_item().get_value() == "All")
                                                                    tableView.filter("ASODraft", args.get_item().get_value(), "NoFilter");
                                                                else
                                                                    tableView.filter("ASODraft", args.get_item().get_value(), "EqualTo");

                                                            }
                                                        </script>
                                                    </telerik:RadScriptBlock>
                                                </FilterTemplate>
                                                <ItemTemplate>
                                                    <asp:CheckBox ID="cbASOFlag" runat="server" Enabled="false" SkinID="NoBold" />
                                                </ItemTemplate>
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="60px" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="80px" Wrap="false" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="PayDraft" FilterControlAltText="Filter PayDraft column"
                                                AutoPostBackOnFilter="True" CurrentFilterFunction="EqualTo" FilterControlWidth="70%"
                                                ReadOnly="true" HeaderText="Pay</br>Draft?" SortExpression="PayDraft" UniqueName="PayDraft">
                                                <ItemTemplate>
                                                    <asp:CheckBox ID="cbPayFlag" runat="server" Enabled="false" SkinID="NoBold" />
                                                </ItemTemplate>
                                                <FilterTemplate>
                                                    <telerik:RadComboBox ID="rcbPay" runat="server" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("PayDraft").CurrentFilterValue %>'
                                                        OnClientSelectedIndexChanged="rcbPay_OnClientSelectedIndexChanged" Width="50px"
                                                        OnClientKeyPressing="OnClientKeyPressing" Filter="StartsWith" MarkFirstMatch="true"
                                                        HighlightTemplatedItems="true" CurrentFilterFunction="StartsWith" ChangeTextOnKeyBoardNavigation="true">
                                                        <Items>
                                                            <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                            <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                            <telerik:RadComboBoxItem Text="No" Value="N" />
                                                        </Items>
                                                    </telerik:RadComboBox>
                                                    <telerik:RadScriptBlock ID="rsbPay" runat="server">
                                                        <script type="text/javascript">
                                                            function rcbPay_OnClientSelectedIndexChanged(sender, args) {
                                                                var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                if (args.get_item().get_value() == "All")
                                                                    tableView.filter("PayDraft", args.get_item().get_value(), "NoFilter");
                                                                else
                                                                    tableView.filter("PayDraft", args.get_item().get_value(), "EqualTo");

                                                            }
                                                        </script>
                                                    </telerik:RadScriptBlock>
                                                </FilterTemplate>
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="70px" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="90px" Wrap="false" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="Paid" FilterControlAltText="Filter Paid column"
                                                AutoPostBackOnFilter="True" CurrentFilterFunction="EqualTo" FilterControlWidth="70%"
                                                ReadOnly="true" HeaderText="Paid</br>Out?" SortExpression="Paid" UniqueName="Paid">
                                                <ItemTemplate>
                                                    <asp:CheckBox ID="cbPaidFlag" runat="server" Enabled="false" SkinID="NoBold" />
                                                </ItemTemplate>
                                                <FilterTemplate>
                                                    <telerik:RadComboBox ID="rcbPaid" runat="server" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("Paid").CurrentFilterValue %>'
                                                        OnClientSelectedIndexChanged="rcbPaid_OnClientSelectedIndexChanged" Width="50px"
                                                        OnClientKeyPressing="OnClientKeyPressing" Filter="StartsWith" MarkFirstMatch="true"
                                                        HighlightTemplatedItems="true" CurrentFilterFunction="StartsWith" ChangeTextOnKeyBoardNavigation="true">
                                                        <Items>
                                                            <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                            <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                            <telerik:RadComboBoxItem Text="No" Value="N" />
                                                        </Items>
                                                    </telerik:RadComboBox>
                                                    <telerik:RadScriptBlock ID="rsbPaid" runat="server">
                                                        <script type="text/javascript">
                                                            function rcbPaid_OnClientSelectedIndexChanged(sender, args) {
                                                                var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                if (args.get_item().get_value() == "All")
                                                                    tableView.filter("Paid", args.get_item().get_value(), "NoFilter");
                                                                else
                                                                    tableView.filter("Paid", args.get_item().get_value(), "EqualTo");

                                                            }
                                                        </script>
                                                    </telerik:RadScriptBlock>
                                                </FilterTemplate>
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="60px" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="80px" Wrap="false" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridBoundColumn DataField="recipient" FilterControlAltText="Filter recipient column"
                                                AutoPostBackOnFilter="True" CurrentFilterFunction="StartsWith" FilterControlWidth="80%"
                                                ReadOnly="true" HeaderText="Recipient" SortExpression="recipient" UniqueName="recipient">
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="200px" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="200px" Wrap="true" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="Address" FilterControlAltText="Filter Address column"
                                                AutoPostBackOnFilter="True" CurrentFilterFunction="StartsWith" FilterControlWidth="80%"
                                                ReadOnly="true" HeaderText="Recipient Address" SortExpression="Address" UniqueName="Address">
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="350px" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="200px" Wrap="true" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="SchDays" FilterControlAltText="Filter SchDays column"
                                                DataType="System.Int32" AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo"
                                                FilterControlWidth="70%" ReadOnly="true" HeaderText="Sch Days" SortExpression="SchDays"
                                                UniqueName="SchDays">
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="80px" />
                                                <ItemStyle HorizontalAlign="right" VerticalAlign="Top" Width="80px" Wrap="false" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="PaymentMethod" FilterControlAltText="Filter PaymentMethod column"
                                                AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" FilterControlWidth="70%"
                                                ReadOnly="true" HeaderText="Payment Method" SortExpression="PaymentMethod" UniqueName="PaymentMethod">
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="100px" Wrap="false" />
                                            </telerik:GridBoundColumn>
                                        </Columns>
                                    </MasterTableView>
                                </telerik:RadGrid>
                            </td>
                        </tr>
                        <tr>
                            <td align="right">
                                <telerik:RadButton ID="rbTxnHistory" runat="server" Text="History" OnClientClicking="rbTxnHistory_OnClientClicking"
                                    Width="45px" OnClientClicked="rbTxnHistory_OnClientClicked" AutoPostBack="false">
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
                            <td>
                                <table id="tblTotalAmt" runat="server">
                                    <tr>
                                        <td width="120px" align="left" valign="top">
                                            <asp:Label ID="lblTotSerAmt" runat="server" Text="Total Service Amt"></asp:Label>
                                        </td>
                                        <td width="130px" align="left" valign="top">
                                            <telerik:RadNumericTextBox ID="rntbTotSerAmt" runat="server" ReadOnly="true" Style="text-align: right;"
                                                NumberFormat-DecimalDigits="2" Width="100px" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                Text='<%# Bind("TotalService") %>' onkeydown="PreventBackSpaceTemp(this, event);"
                                                MaxLength="12">
                                            </telerik:RadNumericTextBox>&nbsp;
                                        </td>
                                        <td align="left" width="120px" valign="top">
                                            <asp:Label ID="lblASODraftAmt" runat="server" Text="ASO Draft Amt"></asp:Label>&nbsp;
                                        </td>
                                        <td align="left" width="130px" valign="top">
                                            <telerik:RadNumericTextBox ID="rntbASODraftAmt" runat="server" Style="text-align: right;"
                                                Width="100px" ClientEvents-OnKeyPress="RestrictEnterKey" ReadOnly="true" Text='<%# Bind("aso_amount") %>'
                                                NumberFormat-DecimalDigits="2" onkeydown="PreventBackSpaceTemp(this, event);"
                                                MaxLength="12">
                                            </telerik:RadNumericTextBox>&nbsp;
                                        </td>
                                        <td width="120px" align="left" valign="top">
                                            <asp:Label ID="lblPayrollDraftAmt" runat="server" Text="Payroll Draft Amt"></asp:Label>&nbsp;
                                        </td>
                                        <td align="left" width="130px" valign="top">
                                            <telerik:RadNumericTextBox ID="rntbPayrollDraftAmt" runat="server" Style="text-align: right;"
                                                Width="100px" ClientEvents-OnKeyPress="RestrictEnterKey" ReadOnly="true" Text='<%# Bind("pay_amount") %>'
                                                NumberFormat-DecimalDigits="2" onkeydown="PreventBackSpaceTemp(this, event);"
                                                MaxLength="12">
                                            </telerik:RadNumericTextBox>&nbsp;
                                        </td>
                                    </tr>
                                </table>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
        </table>
        <table id="tblGroup" runat="server" width="100%">
            <tr>
                <td>
                    <telerik:RadWindow ID="rwGroups" runat="server" Behaviors="Move,Close" DestroyOnClose="true"
                        EnableViewState="false" Modal="True" Title="Find Groups" KeepInScreenBounds="true"
                        VisibleStatusbar="false" Width="760px" Height="440px">
                        <ContentTemplate>
                            <table id="tblGroups" runat="server">
                                <tr>
                                    <td valign="top" style="width: 50px">
                                        &nbsp;<asp:Label ID="lblGroup" runat="server" Text="Group">
                                        </asp:Label>
                                    </td>
                                    <td valign="top" style="width: 170px">
                                        <telerik:RadTextBox ID="rtbGroup" runat="server" TabIndex="1" onkeydown="return FilterRestrictEnterKey(this,event);">
                                        </telerik:RadTextBox>
                                    </td>
                                    <td valign="top" style="width: 70px">
                                        <asp:Label ID="lblGrpNum" runat="server" Text="Group #">
                                        </asp:Label>
                                    </td>
                                    <td valign="top" style="width: 185px">
                                        <telerik:RadTextBox ID="rtbGroupNo" runat="server" TabIndex="2" onkeydown="return FilterRestrictEnterKey(this,event);">
                                        </telerik:RadTextBox>
                                    </td>
                                    <td valign="top" style="width: 75px">
                                        <asp:Label ID="lblPayrollDate" runat="server" Text="Payroll Date">
                                        </asp:Label>
                                    </td>
                                    <td valign="top" style="width: 200px">
                                        <telerik:RadDatePicker ID="rdpPayrollDate" runat="server" MaxDate="01-01-3000" MinDate="01-01-1800"
                                            Width="100px">
                                            <DateInput ID="DIPayrolldate" runat="server" DateFormat="MM-dd-yyyy" TabIndex="3"
                                                onkeydown="return FilterRestrictEnterKey(this,event);">
                                            </DateInput>
                                        </telerik:RadDatePicker>
                                    </td>
                                </tr>
                                <tr style="height: 30px">
                                    <td colspan="6" align="center" style="height: 30px">
                                        <telerik:RadButton ID="rbFindGroups" runat="server" AutoPostBack="false" Text="Find"
                                            Width="50px" TabIndex="4" OnClientClicked="rbFindGroups_OnClientClicked">
                                        </telerik:RadButton>
                                    </td>
                                </tr>
                                <tr>
                                    <td colspan="6">
                                        <telerik:RadGrid ID="rgGroups" runat="server" AllowFilteringByColumn="false" AllowMultiRowSelection="false"
                                            AllowSorting="true">
                                            <ClientSettings Selecting-AllowRowSelect="true">
                                                <Selecting AllowRowSelect="True" EnableDragToSelectRows="false" />
                                                <Scrolling AllowScroll="True" UseStaticHeaders="True" />
                                                <ClientEvents OnRowSelected="rgGroups_OnRowSelected" OnCommand="rgGroups_OnCommand" />
                                            </ClientSettings>
                                            <MasterTableView AllowMultiColumnSorting="true" AutoGenerateColumns="False" CommandItemDisplay="None"
                                                ClientDataKeyNames="grp_id,grp_aso_hdr_id">
                                                <NoRecordsTemplate>
                                                    <center>
                                                        No records to display.
                                                    </center>
                                                </NoRecordsTemplate>
                                                <Columns>
                                                    <telerik:GridClientSelectColumn HeaderStyle-Width="25px" ItemStyle-Width="25px" ItemStyle-Wrap="false">
                                                    </telerik:GridClientSelectColumn>
                                                    <telerik:GridBoundColumn DataField="grp_aso_hdr_id" FilterControlAltText="Filter grp_aso_hdr_id column"
                                                        HeaderText="Grp aso ID" SortExpression="grp_aso_hdr_id" UniqueName="grp_aso_hdr_id"
                                                        Visible="false">
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="80px" />
                                                        <ItemStyle Width="80px" HorizontalAlign="Center" VerticalAlign="Top" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="grp_id" FilterControlAltText="Filter grp_id column"
                                                        HeaderText="Grp ID" SortExpression="grp_id" UniqueName="grp_id" Visible="false">
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="90px" />
                                                        <ItemStyle Width="90px" HorizontalAlign="Center" VerticalAlign="Top" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="name" FilterControlAltText="Filter name column"
                                                        HeaderText="Group" SortExpression="name" UniqueName="name">
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="190px" />
                                                        <ItemStyle Width="190px" HorizontalAlign="left" VerticalAlign="Top" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="grp_num" FilterControlAltText="Filter grp_num column"
                                                        HeaderText="Group #" SortExpression="grp_num" UniqueName="grp_num">
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                                        <ItemStyle Width="100px" HorizontalAlign="left" VerticalAlign="Top" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="payroll_date" FilterControlAltText="Filter payroll_date column"
                                                        HeaderText="Payroll Date" SortExpression="payroll_date" UniqueName="payroll_date"
                                                        DataFormatString="{0:dd-MON-yy}">
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                                        <ItemStyle Width="100px" HorizontalAlign="Center" VerticalAlign="Top" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="status" FilterControlAltText="Filter status column"
                                                        HeaderText="Status" SortExpression="status" UniqueName="status" Visible="false">
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="80px" />
                                                        <ItemStyle Width="80px" HorizontalAlign="Center" VerticalAlign="Top" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="edas_fee_method" FilterControlAltText="Filter edas_fee_method column"
                                                        HeaderText="Aso Fee Method" SortExpression="edas_fee_method" UniqueName="edas_fee_method"
                                                        Visible="false">
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="80px" />
                                                        <ItemStyle Width="80px" HorizontalAlign="Center" VerticalAlign="Top" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="headcount_percentage" FilterControlAltText="Filter headcount_percentage column"
                                                        HeaderText="Head Count" SortExpression="headcount_percentage" UniqueName="headcount_percentage"
                                                        Visible="false">
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="80px" />
                                                        <ItemStyle Width="80px" HorizontalAlign="Center" VerticalAlign="Top" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="edas_draft_date" FilterControlAltText="Filter edas_draft_date column"
                                                        HeaderText="ASO Draft Date" SortExpression="edas_draft_date" UniqueName="edas_draft_date"
                                                        Visible="false">
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="80px" />
                                                        <ItemStyle Width="80px" HorizontalAlign="Center" VerticalAlign="Top" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="pay_prov_draft_date" FilterControlAltText="Filter pay_prov_draft_date column"
                                                        HeaderText="Pay Draft Date" SortExpression="pay_prov_draft_date" UniqueName="pay_prov_draft_date"
                                                        Visible="false">
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="80px" />
                                                        <ItemStyle Width="80px" HorizontalAlign="Center" VerticalAlign="Top" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="description" FilterControlAltText="Filter description column"
                                                        HeaderText="Description" SortExpression="description" UniqueName="description"
                                                        Visible="false">
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="80px" />
                                                        <ItemStyle Width="80px" HorizontalAlign="Center" VerticalAlign="Top" />
                                                    </telerik:GridBoundColumn>
                                                </Columns>
                                            </MasterTableView>
                                        </telerik:RadGrid>
                                    </td>
                                </tr>
                            </table>
                        </ContentTemplate>
                    </telerik:RadWindow>
                </td>
            </tr>
        </table>
        <table id="tblHist" runat="server" width="100%" style="table-layout: fixed;">
            <tr>
                <td>
                    <telerik:RadWindow ID="rwHistory" runat="server" Title="Payroll History" Width="610px"
                        AutoSize="true" Behaviors="Close, Move" Modal="true" VisibleStatusbar="false"
                        Visible="true" OnClientShow="rwHistory_OnClientShow">
                        <ContentTemplate>
                            <table id="tblSchedule" runat="server" width="100%" style="table-layout: fixed;">
                                <tr>
                                    <td>
                                        <telerik:RadGrid ID="rgHistory" runat="server" Width="530px" GroupPanelPosition="Top"
                                            ResolvedRenderMode="Classic" GridLines="None" AllowSorting="true" AllowFilteringByColumn="true">
                                            <ClientSettings>
                                                <Selecting AllowRowSelect="true" />
                                                <Scrolling UseStaticHeaders="true" AllowScroll="true" />
                                                <ClientEvents OnGridCreated="rgHistory_OnGridCreated" OnCommand="rgHistory_OnComand" />
                                            </ClientSettings>
                                            <MasterTableView AutoGenerateColumns="false" AllowSorting="true" ClientDataKeyNames="grp_srv_hist_id,txn_datetime,status,created_by,grp_aso_hdr_id"
                                                AllowMultiColumnSorting="true" CommandItemDisplay="Top">
                                                <CommandItemTemplate>
                                                    <td align="right" style="white-space: nowrap; width: 70px" valign="top">
                                                        <asp:LinkButton ID="lnkPayClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                            OnClientClick="return lnkPayClearFilter_OnClientClick(this);">
                                                        </asp:LinkButton>
                                                    </td>
                                                    <td align="right" style="white-space: nowrap; width: 63px" valign="top">
                                                        <asp:LinkButton ID="lnkPayShowHideFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"
                                                            OnClientClick="return lnkPayShowHideFilter_OnClientClick(this);">
                                                        </asp:LinkButton>
                                                    </td>
                                                    <td align="right" width="5%" style="white-space: nowrap; width: 20px" valign="top">
                                                        <asp:ImageButton ID="imgPayRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                            Width="18px" Height="18px" ToolTip="Refresh" OnClientClick="return imgPayRefresh_OnClientClick(this);"
                                                            CommandName="RebindGrid" />
                                                    </td>
                                                </CommandItemTemplate>
                                                <CommandItemSettings ShowAddNewRecordButton="false" />
                                                <NoRecordsTemplate>
                                                    <div style="text-align: left">
                                                        No Records to display.
                                                    </div>
                                                </NoRecordsTemplate>
                                                <Columns>
                                                    <telerik:GridBoundColumn DataField="txn_datetime" DataType="System.String" FilterControlAltText="Filter txn_datetime column"
                                                        HeaderText="Txn Datetime" SortExpression="txn_datetime" UniqueName="txn_datetime"
                                                        FilterControlWidth="80%" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="120px" />
                                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="120px" Wrap="false" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="status" FilterControlAltText="Filter status column"
                                                        HeaderText="Status" SortExpression="status" UniqueName="status" AllowFiltering="True"
                                                        AutoPostBackOnFilter="true" FilterControlWidth="80%" CurrentFilterFunction="StartsWith"
                                                        AllowSorting="true">
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                            Width="100px" />
                                                        <ItemStyle HorizontalAlign="left" VerticalAlign="Top" Width="100px" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="created_by" FilterControlAltText="Filter created_by column"
                                                        HeaderText="User" SortExpression="created_by" UniqueName="created_by" AllowFiltering="True"
                                                        AutoPostBackOnFilter="true" FilterControlWidth="80%" CurrentFilterFunction="StartsWith"
                                                        AllowSorting="true">
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                            Width="150px" />
                                                        <ItemStyle HorizontalAlign="left" VerticalAlign="Top" Width="150px" />
                                                    </telerik:GridBoundColumn>
                                                </Columns>
                                            </MasterTableView>
                                        </telerik:RadGrid>
                                    </td>
                                </tr>
                            </table>
                        </ContentTemplate>
                    </telerik:RadWindow>
                </td>
            </tr>
        </table>
        <table id="tblTxnHist" runat="server" width="100%">
            <tr>
                <td>
                    <telerik:RadWindow ID="rwTxnHistory" runat="server" Title="Txn History" AutoSize="true"
                        Width="500px" Behaviors="Close, Move" Modal="true" VisibleStatusbar="false" DestroyOnClose="true"
                        Top="10" KeepInScreenBounds="true" OnClientShow="rwTxnHistory_OnClientShow" Visible="true">
                        <ContentTemplate>
                            <table id="tblTxnHistory" runat="server" width="100%" style="table-layout: fixed;">
                                <tr>
                                    <td>
                                        <telerik:RadGrid ID="rgTxnHistory" runat="server" GroupPanelPosition="Top" Width="470px"
                                            AllowFilteringByColumn="true" AllowSorting="true" ResolvedRenderMode="Classic">
                                            <ClientSettings>
                                                <Selecting AllowRowSelect="true" />
                                                <Scrolling UseStaticHeaders="true" AllowScroll="true" />
                                                <ClientEvents OnGridCreated="rgTxnHistory_OnGridCreated" OnCommand="rgTxnHistory_OnComand" />
                                            </ClientSettings>
                                            <MasterTableView AutoGenerateColumns="false" ClientDataKeyNames="Txncreated_by,aso_txn_hist_id,txnhis_datetime,aso_status_code"
                                                CommandItemDisplay="Top" AllowMultiColumnSorting="true">
                                                <CommandItemSettings ShowAddNewRecordButton="false" />
                                                <CommandItemTemplate>
                                                    <td align="right" style="white-space: nowrap; width: 70px" valign="top">
                                                        <asp:LinkButton ID="lnkClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                            OnClientClick="return lnkClearFilter_OnClientClick(this);">
                                                        </asp:LinkButton>
                                                    </td>
                                                    <td align="right" style="white-space: nowrap; width: 63px" valign="top">
                                                        <asp:LinkButton ID="lnkShowHideFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"
                                                            OnClientClick="return lnkShowHideFilter_OnClientClick(this);">
                                                        </asp:LinkButton>
                                                    </td>
                                                    <td align="right" width="20px" style="white-space: nowrap;">
                                                        <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                            Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" OnClientClick="return imgRefresh_OnClientClick(this);" />
                                                    </td>
                                                </CommandItemTemplate>
                                                <NoRecordsTemplate>
                                                    <div style="text-align: left">
                                                        No Records to display.
                                                    </div>
                                                </NoRecordsTemplate>
                                                <Columns>
                                                    <telerik:GridBoundColumn DataField="txnhis_datetime" DataType="System.String" FilterControlAltText="Filter txnhis_datetime column"
                                                        HeaderText="Date" SortExpression="txnhis_datetime" UniqueName="txnhis_datetime"
                                                        FilterControlWidth="80%" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="150px"
                                                            Wrap="False" />
                                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="150px" Wrap="False" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="aso_status_code" FilterControlAltText="Filter aso_status_code column"
                                                        HeaderText="Status" SortExpression="aso_status_code" UniqueName="aso_status_code"
                                                        CurrentFilterFunction="StartsWith" AllowFiltering="True" AutoPostBackOnFilter="true"
                                                        FilterControlWidth="80%" AllowSorting="true">
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                            Width="150px" />
                                                        <ItemStyle HorizontalAlign="left" VerticalAlign="Top" Width="150px" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="Txncreated_by" FilterControlAltText="Filter Txncreated_by column"
                                                        HeaderText="User" SortExpression="Txncreated_by" UniqueName="Txncreated_by" AllowFiltering="True"
                                                        AutoPostBackOnFilter="true" FilterControlWidth="70%" AllowSorting="true" CurrentFilterFunction="StartsWith">
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                            Width="150px" />
                                                        <ItemStyle HorizontalAlign="left" VerticalAlign="Top" Width="150px" />
                                                    </telerik:GridBoundColumn>
                                                </Columns>
                                            </MasterTableView>
                                        </telerik:RadGrid>
                                        <telerik:RadListBox ID="rlbGroupPayrollTxn" runat="server" Style="display: none;">
                                        </telerik:RadListBox>
                                    </td>
                                </tr>
                            </table>
                        </ContentTemplate>
                    </telerik:RadWindow>
                </td>
            </tr>
        </table>
    </div>
    <div id="divAttachment" runat="server">
        <uc:ucClientAttachments ID="ucClientAttachments" runat="server" />
    </div>
    </form>
</body>
</html>
