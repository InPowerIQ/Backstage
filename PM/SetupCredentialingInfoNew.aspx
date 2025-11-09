<%@ Page Language="VB" AutoEventWireup="false" CodeFile="SetupCredentialingInfoNew.aspx.vb"
    Inherits="PM_SetupCredentialingInfoNew" %>

<%@ Register Src="~/Tools/ucGroupForGrid.ascx" TagPrefix="UC" TagName="ucGroupForGrid" %>
<%@ Register Src="~/Tools/ucSearchGroup.ascx" TagName="ucSearchGroup" TagPrefix="UC" %>
<%@ Register Src="~/Tools/ucOnboardVWGrpAttach.ascx" TagName="ucOnboardVWGrpAttach"
    TagPrefix="UC" %>
<%@ Register Src="~/Tools/ucOnboardAthTraInfo.ascx" TagName="ucOnboardAthTraInfo"
    TagPrefix="UC" %>
<%@ Register Src="~/Tools/ucOnboardFacilityInfo.ascx" TagName="ucOnboardFacilityInfo"
    TagPrefix="UC" %>
<%@ Register Src="~/Tools/ucOnboardProviderInfo.ascx" TagName="ucOnboardProviderInfo"
    TagPrefix="UC" %>
<!DOCTYPE html>
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmSetupCredInfoNew" runat="server">
        <telerik:RadScriptManager ID="rsmSetupCredInfoNew" runat="server" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js"></asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js"></asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js"></asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpSetupCredInfo" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadScriptBlock ID="rsbSetupCredInfoNew" runat="server">
            <script type="text/javascript" lang="javascript">


                function RedirectToWelcomeScreen() {
                    var url = location.href;
                    var urlparts = url.split("/");
                    var refloc = '';
                    if (urlparts[2].substr(9, 1) == ":") {
                        refloc = "/" + urparts[3];
                    }
                    window.top.location.href = urlparts[0] + "//" + urlparts[2] + refloc + "/WelcomeScreen.aspx";
                }

                function pageLoad() {
                    $(document).ready(function () { $("input").attr("autocomplete", "off"); });
                    document.getElementById("<%= trGrpInfo.ClientID %>").style.display = "none";
                    $find("<%= rgGroup.ClientID %>").get_masterTableView().hideFilterItem();
                    $telerik.findElement($find("<%= rgGroup.ClientID %>").get_element(), "lnkGroupClearFilter").style.display = "none";
                    $find("<%= rgFacility.ClientID %>").get_masterTableView().hideFilterItem();
                    $telerik.findElement($find("<%= rgFacility.ClientID %>").get_element(), "lnkFacilityClearFilter").style.display = "none";
                    $find("<%= rgPayer.ClientID %>").get_masterTableView().hideFilterItem();
                    $telerik.findElement($find("<%= rgPayer.ClientID %>").get_element(), "lnkPayerClearFilter").style.display = "none";
                    $find("<%= rgProvider.ClientID %>").get_masterTableView().hideFilterItem();
                    $telerik.findElement($find("<%= rgProvider.ClientID %>").get_element(), "lnkProviderClearFilter").style.display = "none";
                    $find("<%= rgNetwork.ClientID %>").get_masterTableView().hideFilterItem();
                    $telerik.findElement($find("<%= rgNetwork.ClientID %>").get_element(), "lnkNetworkClearFilter").style.display = "none";
                    $find("<%= rgTrainer.ClientID %>").get_masterTableView().hideFilterItem();
                    $telerik.findElement($find("<%= rgTrainer.ClientID %>").get_element(), "lnkTrainerClearFilter").style.display = "none";
                    BindGroup();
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

                // Group

                function ibFind_OnClientClick(sender, args) {
                    ucSearchGroup("", "N");
                    return false;
                }

                function imgAttachement_OnClientClick(sender) {
                    <%--if ($find("<%= ucGroupForGrid.ClientID %>" + "_rcbGroup").get_value() == "") {
                        alert("Please select Group");
                        return false;
                    }
                    else {
                        document.getElementById("<%= ucOnboardVWGrpAttach.ClientID %>" + "_hfGrpId").value = $find("<%= ucGroupForGrid.ClientID %>" + "_rcbGroup").get_value();
                        document.getElementById("<%= ucOnboardVWGrpAttach.ClientID %>" + "_hfTaskTxnId").value = " NULL ";
                        $find("<%= ucOnboardVWGrpAttach.ClientID %>" + "_rwGrpAttach").show();
                        return false;
                    }--%>
                }

                function ibGrpAttachment_OnClientClick(sender) {
                    document.getElementById("<%= ucOnboardVWGrpAttach.ClientID %>" + "_hfGrpId").value = $find("<%= rgGroup.ClientID  %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("grp_id");
                    document.getElementById("<%= ucOnboardVWGrpAttach.ClientID %>" + "_hfTaskTxnId").value = " NULL ";
                    $find("<%= ucOnboardVWGrpAttach.ClientID %>" + "_rwGrpAttach").show();
                    return false;

                }

                function ucSearchGroupResult(GrpNum, GrpID, grpname, context) {
                    document.getElementById("<%= hfGrpId.ClientID %>").value = GrpID;
                    $find("<%= ucGroupForGrid.ClientID %>" + "_rcbGroup").set_value(GrpID);
                    $find("<%= ucGroupForGrid.ClientID %>" + "_rcbGroup").set_text(GrpNum);
                    $find("<%= ucGroupForGrid.ClientID %>" + "_rcbGroup").commitChanges();
                    $find("<%= rtbGrpName.ClientID %>").set_value(context);
                    BindFacility();
                    BindProvider();
                    BindTrainer();
                }

                function rcbGrp_SelectedIndexChanged(sender, args) {
                    if (sender.get_value() != "") {
                        document.getElementById("<%= hfGrpId.ClientID %>").value = sender.get_value();
                        $find("<%= rtbGrpName.ClientID %>").set_value(args.get_item().get_attributes().getAttribute("name"));
                        var rgGroup = $find("<%= rgGroup.ClientID %>").get_masterTableView();
                        for (i = 0; i < rgGroup.get_dataItems().length != 0; i++) {
                            var GrpId = rgGroup.get_dataItems()[i].getDataKeyValue("grp_id");
                            if (document.getElementById("<%= hfGrpId.ClientID %>").value != GrpId) {
                                rgGroup.clearSelectedItems();
                                BindEmptyFacility();
                                BindEmptyPayer();
                                BindEmptyProvider();
                                BindEmptyNetwork();
                                BindEmptyTrainer();
                                break;
                            }
                            else {
                                rgGroup.selectItem(rgGroup.get_dataItems()[0].get_element());
                                BindFacility();
                                BindProvider();
                                BindTrainer();
                                break;
                            }
                        }
                    }
                }

                function rcbGrp_OnClientDropDownClosed(sender, args) {
                    if (sender.get_value() == "")
                        $find("<%= rtbGrpName.ClientID %>").set_value("");
                }

                function imgAddGroup_OnClientClick(sender) {
                    document.getElementById("<%= trGrpInfo.ClientID %>").style.display = "";
                    document.getElementById("<%= hfGrpId.ClientID %>").set_value = "";
                    if ($find("<%= ucGroupForGrid.ClientID %>" + "_rcbGroup").get_value != "") {
                        $find("<%= ucGroupForGrid.ClientID %>" + "_rcbGroup").set_text("");
                        $find("<%= ucGroupForGrid.ClientID %>" + "_rcbGroup").set_value("");
                        $find("<%= rtbGrpName.ClientID %>").set_value("");
                    }
                    $find("<%= rgGroup.ClientID %>").clearSelectedItems();
                    BindEmptyFacility();
                    BindEmptyPayer();
                    BindEmptyProvider();
                    BindEmptyNetwork();
                    BindEmptyTrainer();
                    return false;
                }

                function rgGroup_OnGridCreated(sender, args) {
                    var browserWinHeight = document.body.clientHeight;
                    var decidedHt = browserWinHeight - 150;
                    decidedHt = 120;
                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;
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
                    if (scrollArea != null) {
                        if (decidedHt > dataHeight) {
                            scrollArea.style.height = dataHeight + 20 + "px";
                            $find("<%= rgGroup.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                            $find("<%= rgGroup.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }
                        else {
                            scrollArea.style.height = decidedHt + "px";
                            $find("<%= rgGroup.ClientID %>").GridHeaderDiv.style.marginRight = "17px";
                            $find("<%= rgGroup.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }
                    }
                }

                function rgGroup_OnCommand(sender, args) {
                    args.set_cancel(true);
                    if (args.get_commandName() == "Sort" || args.get_commandName() == "Filter") {
                        BindGroup();
                    }
                }

                function rgGroup_OnRowSelected(sender, args) {
                    document.getElementById("<%= trGrpInfo.ClientID %>").style.display = "none";
                    BindFacility();
                    BindProvider()
                    BindTrainer();
                }

                function lnkGroupShowFilter_OnClientClick(sender, args) {
                    if (sender.innerHTML == "Show Filter") {
                        $find("<%= rgGroup.ClientID%>").get_masterTableView().showFilterItem();
                        sender.innerHTML = "Hide Filter";
                        $telerik.findElement($find("<%= rgGroup.ClientID%>").get_element(), "lnkGroupClearFilter").style.display = "";
                    }
                    else {
                        $find("<%= rgGroup.ClientID%>").get_masterTableView().hideFilterItem();
                        sender.innerHTML = "Show Filter";
                        $telerik.findElement($find("<%= rgGroup.ClientID%>").get_element(), "lnkGroupClearFilter").style.display = "none";
                        ClearGroup();
                    }
                    return false;
                }

                function lnkGroupClearFilter_OnClientClick(sender, args) {
                    ClearGroup();
                    return false;
                }

                function ClearGroup() {
                    var rgGroup = $find("<%= rgGroup.ClientID%>");
                    var filterRow = $telerik.$(rgGroup.get_element()).find(".rgFilterRow");
                    $telerik.findElement(filterRow[0], "grp_num").value = "";
                    $telerik.findElement(filterRow[0], "name").value = "";
                    rgGroup.get_masterTableView().get_filterExpressions().clear();
                    BindGroup();
                }

                function imgGroupRefresh_OnClientClick(sender, args) {
                    BindGroup();
                    return false;
                }

                function BindGroup() {
                    $find("<%= ralpSetupCredInfo.ClientID  %>").show("<%= tblSetupCredInfoNew.ClientID %>");
                    var rgGroup = $find("<%= rgGroup.ClientID %>").get_masterTableView();
                    PageMethods.GetGroup(rgGroup.get_sortExpressions().toString(),
                        rgGroup.get_filterExpressions().toList(), GetGroupSuccess, GetGroupFailure);
                    return false;
                }

                function GetGroupSuccess(result) {                    
                    var rgGroup = $find("<%= rgGroup.ClientID %>").get_masterTableView();
                    if (result.length > 0) {
                        if (result[0].ErrMsg == "SUCCESS") {
                            rgGroup.clearSelectedItems();
                            rgGroup.set_dataSource(result);
                            rgGroup.dataBind();
                            rgGroup_OnGridCreated($find("<%= rgGroup.ClientID %>"), '');
                            if (rgGroup.get_selectedItems().length == 0)
                                rgGroup.selectItem(rgGroup.get_dataItems()[0].get_element());
                            document.getElementById("<%= hfGrpId.ClientID %>").value = "";
                        }
                        else {
                            alert(result[0].ErrMsg);
                        }
                    }
                    else {
                        BindEmptyGroup();
                        $find("<%= ralpSetupCredInfo.ClientID  %>").hide("<%= tblSetupCredInfoNew.ClientID %>");
                        return false;
                    }
                    $find("<%= ralpSetupCredInfo.ClientID  %>").hide("<%= tblSetupCredInfoNew.ClientID %>");
                }

                function GetGroupFailure(result) {
                    $find("<%= ralpSetupCredInfo.ClientID %>").hide("<%= tblSetupCredInfoNew.ClientID %>");
                    alert(result.get_message());
                }

                function BindEmptyGroup() {
                    var rgGroup = $find("<%= rgGroup.ClientID %>").get_masterTableView();
                    rgGroup.clearSelectedItems();
                    rgGroup.set_dataSource(new Array());
                    rgGroup.dataBind();
                    rgGroup_OnGridCreated($find("<%= rgGroup.ClientID %>"), '');
                }

                function rgGroup_OnRowDataBound(sender, args) {
                    if (document.getElementById("<%= hfGrpId.ClientID %>").value == args.get_item().get_dataItem().grp_id)
                    sender.get_masterTableView().selectItem(args.get_item().get_element());
                }

                // Facility

                function imgAddFacility_OnClientClick(sender) {                     
                    var rgGroup = $find("<%= rgGroup.ClientID %>").get_masterTableView();
                    var GrpNum = "";
                    document.getElementById("<%= hfFacilityId.ClientID %>").set_value = "";
                    if (rgGroup.get_selectedItems().length == 0)
                        GrpNum = $find("<%= ucGroupForGrid.ClientID %>" + "_rcbGroup").get_text();
                    else
                        GrpNum = rgGroup.get_selectedItems()[0].get_dataItem(0).grp_num
                    $find("<%= ucOnboardFacilityInfo.ClientID %>" + "_rwFacilityInfo").set_title("Add Facility Credentialing Information for " + GrpNum);
                    document.getElementById("<%= ucOnboardFacilityInfo.ClientID %>" + "_hfFacilityId").value = "";
                    document.getElementById("<%= ucOnboardFacilityInfo.ClientID %>" + "_hfContext").value = "FACILITY";
                    if (rgGroup.get_dataItems().length != 0) {
                        if (rgGroup.get_selectedItems().length != 0)
                            document.getElementById("<%= ucOnboardFacilityInfo.ClientID %>" + "_hfGroupId").value = $find("<%= rgGroup.ClientID  %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("grp_id");
                        else
                            document.getElementById("<%= ucOnboardFacilityInfo.ClientID %>" + "_hfGroupId").value = $find("<%= ucGroupForGrid.ClientID %>" + "_rcbGroup").get_value();
                    }
                    else
                        document.getElementById("<%= ucOnboardFacilityInfo.ClientID %>" + "_hfGroupId").value = $find("<%= ucGroupForGrid.ClientID %>" + "_rcbGroup").get_value();                    
                    $find("<%= ucOnboardFacilityInfo.ClientID %>" + "_rwFacilityInfo").show();
                    return false;
                }

                function lnkFacilityClearFilter_OnClientClick(sender) {
                    ClearFacility();
                    return false;
                }

                function lnkFacilityShowFilter_OnClientClick(sender) {
                    if (sender.innerHTML == "Show Filter") {
                        $find("<%= rgFacility.ClientID%>").get_masterTableView().showFilterItem();
                        sender.innerHTML = "Hide Filter";
                        $telerik.findElement($find("<%= rgFacility.ClientID%>").get_element(), "lnkFacilityClearFilter").style.display = "";
                    }
                    else {
                        $find("<%= rgFacility.ClientID%>").get_masterTableView().hideFilterItem();
                        sender.innerHTML = "Show Filter";
                        $telerik.findElement($find("<%= rgFacility.ClientID%>").get_element(), "lnkFacilityClearFilter").style.display = "none";
                        ClearFacility();
                    }
                    return false;
                }

                function ClearFacility() {
                    var rgFacility = $find("<%= rgFacility.ClientID %>");
                    var filterRow = $telerik.$(rgFacility.get_element()).find(".rgFilterRow");
                    $telerik.findElement(filterRow[0], "hc_name").value = "";
                    $telerik.findElement(filterRow[0], "dba_name").value = "";
                    $telerik.findElement(filterRow[0], "tin").value = "";
                    $telerik.findElement(filterRow[0], "npi").value = "";
                    $telerik.findElement(filterRow[0], "county").value = "";
                    $telerik.findElement(filterRow[0], "practice_location").value = "";
                    $telerik.findElement(filterRow[0], "remit_address").value = "";
                    $telerik.findElement(filterRow[0], "enrollhub_username").value = "";
                    $telerik.findElement(filterRow[0], "enrollhub_password").value = "";
                    $telerik.findElement(filterRow[0], "GrpRecordID").value = "";
                    rgFacility.get_masterTableView().get_filterExpressions().clear();
                    rgFacility.get_masterTableView().clearSelectedItems();
                    BindFacility();
                }

                function imgFacilityRefresh_OnClientClick(sender) {
                    BindFacility();
                    return false;
                }

                function rgFacility_OnGridCreated(sender, args) {
                    var browserWinHeight = document.body.clientHeight;
                    var decidedHt = browserWinHeight - 150;
                    decidedHt = 120;
                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;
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
                    if (scrollArea != null) {
                        if (decidedHt > dataHeight) {
                            scrollArea.style.height = dataHeight + 20 + "px";
                            $find("<%= rgFacility.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                            $find("<%= rgFacility.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }
                        else {
                            scrollArea.style.height = decidedHt + "px";
                            $find("<%= rgFacility.ClientID %>").GridHeaderDiv.style.marginRight = "17px";
                            $find("<%= rgFacility.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }
                    }
                }

                function rgFacility_OnCommand(sender, args) {
                    args.set_cancel(true);
                    if (args.get_commandName() == "Sort" || args.get_commandName() == "Filter") {
                        BindFacility();
                    }
                    if (args.get_commandName() == "Edit") {
                        var masterTableView = $find("<% =rgFacility.ClientID %>").get_masterTableView();
                        sender.get_masterTableView().selectItem(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].get_element());
                        $find("<%= ucOnboardFacilityInfo.ClientID %>" + "_rwFacilityInfo").set_title("Edit Credentialing Information for Facility: " + masterTableView.get_selectedItems()[0].getDataKeyValue("hc_name"));
                        document.getElementById("<%= ucOnboardFacilityInfo.ClientID %>" + "_hfFacilityId").value = masterTableView.get_selectedItems()[0].getDataKeyValue("hc_id");
                        document.getElementById("<%= ucOnboardFacilityInfo.ClientID %>" + "_hfContext").value = "FACILITY";
                        document.getElementById("<%= ucOnboardFacilityInfo.ClientID %>" + "_hfGroupId").value = $find("<%= ucGroupForGrid.ClientID %>" + "_rcbGroup").get_value();
                        document.getElementById("<%= ucOnboardFacilityInfo.ClientID %>" + "_rwFacilityInfo_C_trEFTControls").style.display = "none";
                        <%--$find("<%= ucOnboardFacilityInfo.ClientID %>" + "_rwFacilityInfo_C_rcbHealthCenter").get_element().style.display = "none";
                        $find("<%= ucOnboardFacilityInfo.ClientID %>/*" + "_rwFacilityInfo_C_rtbHealthCenter")._textBoxElement.style.display = "";--%>
                        $find("<%= ucOnboardFacilityInfo.ClientID %>" + "_rwFacilityInfo_C_rtbHealthCenter").set_value(masterTableView.get_selectedItems()[0].getDataKeyValue("hc_name"));
                        $find("<%= ucOnboardFacilityInfo.ClientID %>" + "_rwFacilityInfo").show();
                        return false;
                    }
                    if (args.get_commandName() == "Delete") {
                        var hc_cred_info_id = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("hc_cred_info_id");
                        var dba_name = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("dba_name");
                        mode = "DELETE";
                        if (confirm("Are you sure you want to delete the Facility - " + dba_name + "?"))
                            PageMethods.FacilitySave(hc_cred_info_id, "", "", "", "", "", "", "", "", "", "", mode, FacilitySaveSuccess, FacilitySaveFailure);
                    }
                }

                function FacilitySaveSuccess(result) {
                    if (result.split("|")[0] == "SUCCESS") {
                        $find("<%= ralpSetupCredInfo.ClientID%>").hide("<%= tblSetupCredInfoNew.ClientID%>");
                        if (mode != "DELETE")
                            document.getElementById("<%= hfFacilityId.ClientID %>").value = result.split("|")[1];
                        else {
                            document.getElementById("<%= hfFacilityId.ClientID %>").value = "";
                            BindFacility();
                            BindGroup();
                        }
                    }
                    else {
                        $find("<%= ralpSetupCredInfo.ClientID%>").hide("<%= tblSetupCredInfoNew.ClientID%>");
                        alert(result.split("|")[1]);
                    }
                }

                function FacilitySaveFailure(result) {
                    $find("<%= ralpSetupCredInfo.ClientID%>").hide("<%= tblSetupCredInfoNew.ClientID%>");
                    alert(result.get_message());
                }

                function rgFacility_OnRowSelected(sender, args) {
                    BindPayer();
                }

                function rgFacility_OnRowDataBound(sender, args) {                    
                    if (document.getElementById("<%= hfFacilityId.ClientID %>").value == args.get_item().get_dataItem().hc_cred_info_id) {
                        sender.get_masterTableView().selectItem(args.get_item().get_element());
                    }
                }

                function BindFacility() {
                    var GrpId = "";
                    $find("<%= ralpSetupCredInfo.ClientID  %>").show("<%= tblSetupCredInfoNew.ClientID %>");
                    var rgGroup = $find("<%= rgGroup.ClientID %>").get_masterTableView();
                    var rgFacility = $find("<%= rgFacility.ClientID %>").get_masterTableView();
                    if (rgGroup.get_dataItems().length != 0) {
                        if (rgGroup.get_selectedItems().length == 0)
                            GrpId = $find("<%= ucGroupForGrid.ClientID %>" + "_rcbGroup").get_value();
                        else
                            GrpId = $find("<%= rgGroup.ClientID  %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("grp_id");
                        PageMethods.GetFacility(GrpId, rgFacility.get_sortExpressions().toString(),
                            rgFacility.get_filterExpressions().toList(), GetFacilityGridSuccess, GetFacilityGridFailure);
                    }
                    return false;
                }

                function GetFacilityGridSuccess(result) {                    
                    var rgFacility = $find("<%= rgFacility.ClientID %>").get_masterTableView();
                    if (result.length > 0) {
                        if (result[0].ErrMsg == "SUCCESS") {
                            rgFacility.clearSelectedItems();
                            rgFacility.set_dataSource(result);
                            rgFacility.dataBind();
                            rgFacility_OnGridCreated($find("<%= rgFacility.ClientID %>"), '');
                            if (rgFacility.get_selectedItems().length == 0)
                                rgFacility.selectItem(rgFacility.get_dataItems()[0].get_element());
                            document.getElementById("<%= hfFacilityId.ClientID %>").value = "";
                        }
                        else {
                            alert(result[0].ErrMsg);
                        }
                    }
                    else {
                        BindEmptyFacility();
                        BindEmptyPayer();
                        $find("<%= ralpSetupCredInfo.ClientID  %>").hide("<%= tblSetupCredInfoNew.ClientID %>");
                        return false;
                    }
                    $find("<%= ralpSetupCredInfo.ClientID  %>").hide("<%= tblSetupCredInfoNew.ClientID %>");
                }

                function GetFacilityGridFailure(result) {
                    $find("<%= ralpSetupCredInfo.ClientID %>").hide("<%= tblSetupCredInfoNew.ClientID %>");
                    alert(result.get_message());
                }

                function BindEmptyFacility() {
                    var rgFacility = $find("<%= rgFacility.ClientID %>").get_masterTableView();
                    rgFacility.clearSelectedItems();
                    rgFacility.set_dataSource(new Array());
                    rgFacility.dataBind();
                    rgFacility_OnGridCreated($find("<%= rgFacility.ClientID %>"), '');
                }

                // Payer

                function imgAddPayerGrid_OnClientClick(sender) {                    
                    if ($find("<%= rgFacility.ClientID %>").get_masterTableView().get_dataItems().length == 0) {
                        alert("Please select Facility");
                        return false;
                    }
                    else {
                        var rgGroup = $find("<%= rgGroup.ClientID %>").get_masterTableView();
                        var GrpNum = "";
                        if (rgGroup.get_selectedItems().length == 0)
                            GrpNum = $find("<%= ucGroupForGrid.ClientID %>" + "_rcbGroup").get_text();
                        else
                            GrpNum = rgGroup.get_selectedItems()[0].get_dataItem(0).grp_num
                        $find("<%= ucOnboardFacilityInfo.ClientID %>" + "_rwFacilityInfo").set_title("Add Payer Credentialing Information for " + GrpNum);
                        document.getElementById("<%= ucOnboardFacilityInfo.ClientID %>" + "_hfFacilityId").value = $find("<% =rgFacility.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("hc_id");
                        document.getElementById("<%= ucOnboardFacilityInfo.ClientID %>" + "_hfContext").value = "PAYER";
                        document.getElementById("<%= ucOnboardFacilityInfo.ClientID %>" + "_hfGroupId").value = $find("<%= ucGroupForGrid.ClientID %>" + "_rcbGroup").get_value();
                        document.getElementById("<%= ucOnboardFacilityInfo.ClientID %>" + "_hfHcPayerCredInfoId").value = "";                        
                        $find("<%= ucOnboardFacilityInfo.ClientID %>" + "_rwFacilityInfo").show();
                        return false;
                    }
                }

                function lnkPayerClearFilter_OnClientClick(sender) {
                    ClearPayer();
                    return false;
                }

                function lnkPayerShowFilter_OnClientClick(sender) {
                    if (sender.innerHTML == "Show Filter") {
                        $find("<%= rgPayer.ClientID%>").get_masterTableView().showFilterItem();
                        sender.innerHTML = "Hide Filter";
                        $telerik.findElement($find("<%= rgPayer.ClientID%>").get_element(), "lnkPayerClearFilter").style.display = "";
                    }
                    else {
                        $find("<%= rgPayer.ClientID%>").get_masterTableView().hideFilterItem();
                        sender.innerHTML = "Show Filter";
                        $telerik.findElement($find("<%= rgPayer.ClientID%>").get_element(), "lnkPayerClearFilter").style.display = "none";
                        ClearPayer();
                    }
                    return false;
                }

                function ClearPayer() {
                    var rgPayer = $find("<%= rgPayer.ClientID %>");
                    var filterRow = $telerik.$(rgPayer.get_element()).find(".rgFilterRow");
                    $telerik.findElement(filterRow[0], "wf_carr_name").value = "";
                    $telerik.findElement(filterRow[0], "RemitAppDate").value = "";
                    $telerik.findElement(filterRow[0], "RemitAuthDate").value = "";
                    $telerik.findElement(filterRow[0], "ClaimsAppDate").value = "";
                    $telerik.findElement(filterRow[0], "ClaimsAuthDate").value = "";
                    $telerik.findElement(filterRow[0], "EftAppDate").value = "";
                    $telerik.findElement(filterRow[0], "EftAuthDate").value = "";
                    $telerik.findElement(filterRow[0], "DeniedDate").value = "";
                    rgPayer.get_masterTableView().get_filterExpressions().clear();
                    rgPayer.get_masterTableView().clearSelectedItems();
                    BindPayer();
                }

                function imgPayerRefresh_OnClientClick(sender) {
                    BindPayer();
                    return false;
                }

                function rgPayer_OnGridCreated(sender, args) {
                    var browserWinHeight = document.body.clientHeight;
                    var decidedHt = browserWinHeight - 150;
                    decidedHt = 120;
                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;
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
                    if (scrollArea != null) {
                        if (decidedHt > dataHeight) {
                            scrollArea.style.height = dataHeight + 20 + "px";
                            $find("<%= rgPayer.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                            $find("<%= rgPayer.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }
                        else {
                            scrollArea.style.height = decidedHt + "px";
                            $find("<%= rgPayer.ClientID %>").GridHeaderDiv.style.marginRight = "17px";
                            $find("<%= rgPayer.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }
                    }
                }

                function rgPayer_OnCommand(sender, args) {                    
                    args.set_cancel(true);
                    if (args.get_commandName() == "Sort" || args.get_commandName() == "Filter") {
                        BindPayer();
                    }
                    if (args.get_commandName() == "Edit") {
                        var RemAppDate = "", RemAuthDate = "", ClaimAppDate = "", ClaimsAuthDate = "", EFTAppDate = "", EFTAuthDate = "", DeniedDate = "";
                        sender.get_masterTableView().selectItem(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].get_element());
                        document.getElementById("<%= ucOnboardFacilityInfo.ClientID %>" + "_hfContext").value = "PAYER";
                        document.getElementById("<%= ucOnboardFacilityInfo.ClientID %>" + "_hfFacilityId").value = $find("<%= rgFacility.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("hc_id");
                        document.getElementById("<%= ucOnboardFacilityInfo.ClientID %>" + "_hfHcPayerCredInfoId").value = sender.get_masterTableView().get_selectedItems()[0].getDataKeyValue("hc_payer_cred_info_id");
                        $find("<%= ucOnboardFacilityInfo.ClientID %>" + "_rwFacilityInfo_C_rtbHealthCenter").set_value($find("<%= rgFacility.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("hc_name"));                        
                        $find("<%= ucOnboardFacilityInfo.ClientID %>" + "_rwFacilityInfo_C_rcbCarrier").set_text(sender.get_masterTableView().get_selectedItems()[0].getDataKeyValue("wf_carr_code"));
                        $find("<%= ucOnboardFacilityInfo.ClientID %>" + "_rwFacilityInfo_C_rcbCarrier").set_value(sender.get_masterTableView().get_selectedItems()[0].getDataKeyValue("wf_carr_id"));
                        $find("<%= ucOnboardFacilityInfo.ClientID %>" + "_rwFacilityInfo_C_rcbCarrier").disable();
                        $find("<%= ucOnboardFacilityInfo.ClientID %>" + "_rwFacilityInfo_C_rtbPayerDesc").set_value(sender.get_masterTableView().get_selectedItems()[0].getDataKeyValue("wf_carr_name"));
                        if (sender.get_masterTableView().get_selectedItems()[0].getDataKeyValue("RemitAppDate") != null)
                            RemAppDate = new Date(sender.get_masterTableView().get_selectedItems()[0].getDataKeyValue("RemitAppDate"));
                        if (sender.get_masterTableView().get_selectedItems()[0].getDataKeyValue("RemitAuthDate") != null)
                            RemAuthDate = new Date(sender.get_masterTableView().get_selectedItems()[0].getDataKeyValue("RemitAuthDate"));
                        if (sender.get_masterTableView().get_selectedItems()[0].getDataKeyValue("ClaimsAppDate") != null)
                            ClaimAppDate = new Date(sender.get_masterTableView().get_selectedItems()[0].getDataKeyValue("ClaimsAppDate"));
                        if (sender.get_masterTableView().get_selectedItems()[0].getDataKeyValue("ClaimsAuthDate") != null)
                            ClaimsAuthDate = new Date(sender.get_masterTableView().get_selectedItems()[0].getDataKeyValue("ClaimsAuthDate"));
                        if (sender.get_masterTableView().get_selectedItems()[0].getDataKeyValue("EftAppDate") != null)
                            EFTAppDate = new Date(sender.get_masterTableView().get_selectedItems()[0].getDataKeyValue("EftAppDate"));
                        if (sender.get_masterTableView().get_selectedItems()[0].getDataKeyValue("EftAuthDate") != null)
                            EFTAuthDate = new Date(sender.get_masterTableView().get_selectedItems()[0].getDataKeyValue("EftAuthDate"));
                        if (sender.get_masterTableView().get_selectedItems()[0].getDataKeyValue("DeniedDate") != null)
                            DeniedDate = new Date(sender.get_masterTableView().get_selectedItems()[0].getDataKeyValue("DeniedDate"));
                        $find("<%= ucOnboardFacilityInfo.ClientID %>" + "_rwFacilityInfo_C_rdpRemAppDate").set_selectedDate(RemAppDate);
                        $find("<%= ucOnboardFacilityInfo.ClientID %>" + "_rwFacilityInfo_C_rdpAuthorizedDate").set_selectedDate(RemAuthDate);
                        $find("<%= ucOnboardFacilityInfo.ClientID %>" + "_rwFacilityInfo_C_rdpClaimsAppliedDate").set_selectedDate(ClaimAppDate);
                        $find("<%= ucOnboardFacilityInfo.ClientID %>" + "_rwFacilityInfo_C_rdpClaimsAuthorizedDate").set_selectedDate(ClaimsAuthDate);
                        $find("<%= ucOnboardFacilityInfo.ClientID %>" + "_rwFacilityInfo_C_rdpEFTAppDate").set_selectedDate(EFTAppDate);
                        $find("<%= ucOnboardFacilityInfo.ClientID %>" + "_rwFacilityInfo_C_rdpEFTAuthDate").set_selectedDate(EFTAuthDate);
                        $find("<%= ucOnboardFacilityInfo.ClientID %>" + "_rwFacilityInfo_C_rdpDeniedDate").set_selectedDate(DeniedDate);
                        document.getElementById("<%= ucOnboardFacilityInfo.ClientID %>" + "_rwFacilityInfo_C_lblPayer").innerHTML = "[ Edit Payer: " + sender.get_masterTableView().get_selectedItems()[0].getDataKeyValue("wf_carr_code") + " ]";
                        $find("<%= ucOnboardFacilityInfo.ClientID %>" + "_rwFacilityInfo").show();
                        return false;
                    }
                    if (args.get_commandName() == "Delete") {
                        var hc_payer_cred_info_id = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("hc_payer_cred_info_id");
                        var wf_carr_name = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("wf_carr_name");
                        mode = "DELETE";
                        if (confirm("Are you sure you want to delete the Payer - " + wf_carr_name + "?"))
                            PageMethods.PayerSave(hc_payer_cred_info_id, "", "", "", "", "", "", "", "", "", mode, PayerSaveSuccess, PayerSaveFailure);
                    }
                }

                function PayerSaveSuccess(result) {
                    if (result.split("|")[0] == "SUCCESS") {
                        $find("<%= ralpSetupCredInfo.ClientID%>").hide("<%= tblSetupCredInfoNew.ClientID%>");
                        if (mode != "DELETE")
                            document.getElementById("<%= hfFacilityId.ClientID %>").value = result.split("|")[1];
                        else {
                            document.getElementById("<%= hfFacilityId.ClientID %>").value = "";
                            BindPayer();
                        }
                    }
                    else {
                        $find("<%= ralpSetupCredInfo.ClientID%>").hide("<%= tblSetupCredInfoNew.ClientID%>");
                        alert(result.split("|")[1]);
                    }
                }

                function PayerSaveFailure(result) {
                    $find("<%= ralpSetupCredInfo.ClientID%>").hide("<%= tblSetupCredInfoNew.ClientID%>");
                    alert(result.get_message());
                }

                function BindPayer() {
                    $find("<%= ralpSetupCredInfo.ClientID  %>").show("<%= tblSetupCredInfoNew.ClientID %>");
                    var rgPayer = $find("<%= rgPayer.ClientID %>").get_masterTableView();
                    var FacilityId = $find("<%= rgFacility.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("hc_cred_info_id");
                    PageMethods.GetPayer(FacilityId, rgPayer.get_sortExpressions().toString(),
                        rgPayer.get_filterExpressions().toList(), GetPayerGridSuccess, GetPayerGridFailure);
                    return false;

                }

                function GetPayerGridSuccess(result) {
                    var rgPayer = $find("<%= rgPayer.ClientID %>").get_masterTableView();
                    if (result.length > 0) {
                        if (result[0].ErrMsg == "SUCCESS") {
                            rgPayer.clearSelectedItems();
                            rgPayer.set_dataSource(result);
                            rgPayer.dataBind();
                            rgPayer_OnGridCreated($find("<%= rgPayer.ClientID %>"), '');
                            if (rgPayer.get_selectedItems().length == 0)
                                rgPayer.selectItem(rgPayer.get_dataItems()[0].get_element());
                        }
                        else {
                            $find("<%= ralpSetupCredInfo.ClientID  %>").hide("<%= tblSetupCredInfoNew.ClientID %>");
                            alert(result[0].ErrMsg);
                        }
                    }
                    else {
                        BindEmptyPayer();

                        $find("<%= ralpSetupCredInfo.ClientID  %>").hide("<%= tblSetupCredInfoNew.ClientID %>");
                        return false;
                    }
                    $find("<%= ralpSetupCredInfo.ClientID  %>").hide("<%= tblSetupCredInfoNew.ClientID %>");

                }

                function GetPayerGridFailure(result) {
                    $find("<%= ralpSetupCredInfo.ClientID %>").hide("<%= tblSetupCredInfoNew.ClientID %>");
                    alert(result.get_message());
                }

                function BindEmptyPayer() {
                    var rgPayer = $find("<%= rgPayer.ClientID %>").get_masterTableView();
                    rgPayer.clearSelectedItems();
                    rgPayer.set_dataSource(new Array());
                    rgPayer.dataBind();
                    rgPayer_OnGridCreated($find("<%= rgPayer.ClientID %>"), '');
                    $find("<%= ralpSetupCredInfo.ClientID %>").hide("<%= tblSetupCredInfoNew.ClientID %>");
                }

                // Provider

                function imgAddProvider_OnClientClick(sender) {                    
                    var rgGroup = $find("<%= rgGroup.ClientID %>").get_masterTableView();
                    var GrpNum = "";
                    document.getElementById("<%= hfProviderId.ClientID %>").set_value = "";
                    if (rgGroup.get_selectedItems().length == 0)
                        GrpNum = $find("<%= ucGroupForGrid.ClientID %>" + "_rcbGroup").get_text();
                    else
                        GrpNum = rgGroup.get_selectedItems()[0].get_dataItem(0).grp_num
                    $find("<%= ucOnboardProviderInfo.ClientID %>" + "_rwProviderInfo").set_title("Add Provider Credentialing Information for " + GrpNum);
                    document.getElementById("<%= ucOnboardProviderInfo.ClientID %>" + "_hfPmResId").value = "";
                    document.getElementById("<%= ucOnboardProviderInfo.ClientID %>" + "_hfContext").value = "PROVIDER";
                    if (rgGroup.get_dataItems().length != 0) {
                        if (rgGroup.get_selectedItems().length != 0)
                            document.getElementById("<%= ucOnboardProviderInfo.ClientID %>" + "_hfGroupId").value = $find("<%= rgGroup.ClientID  %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("grp_id");
                        else
                            document.getElementById("<%= ucOnboardProviderInfo.ClientID %>" + "_hfGroupId").value = $find("<%= ucGroupForGrid.ClientID %>" + "_rcbGroup").get_value();
                    }
                    else
                        document.getElementById("<%= ucOnboardProviderInfo.ClientID %>" + "_hfGroupId").value = $find("<%= ucGroupForGrid.ClientID %>" + "_rcbGroup").get_value();
                    $find("<%= ucOnboardProviderInfo.ClientID %>" + "_rwProviderInfo").show();
                    return false;
                }

                function lnkProviderClearFilter_OnClientClick(sender) {
                    ClearProvider();
                    return false;
                }

                function lnkProviderShowFilter_OnClientClick(sender) {
                    if (sender.innerHTML == "Show Filter") {
                        $find("<%= rgProvider.ClientID%>").get_masterTableView().showFilterItem();
                        sender.innerHTML = "Hide Filter";
                        $telerik.findElement($find("<%= rgProvider.ClientID%>").get_element(), "lnkProviderClearFilter").style.display = "";
                    }
                    else {
                        $find("<%= rgProvider.ClientID%>").get_masterTableView().hideFilterItem();
                        sender.innerHTML = "Show Filter";
                        $telerik.findElement($find("<%= rgProvider.ClientID%>").get_element(), "lnkProviderClearFilter").style.display = "none";
                        ClearProvider();
                    }
                    return false;
                }

                function ClearProvider() {
                    var rgProvider = $find("<%= rgProvider.ClientID %>");
                    var filterRow = $telerik.$(rgProvider.get_element()).find(".rgFilterRow");
                    $telerik.findElement(filterRow[0], "pm_res_name").value = "";
                    $telerik.findElement(filterRow[0], "last_name").value = "";
                    $telerik.findElement(filterRow[0], "first_name").value = "";
                    $telerik.findElement(filterRow[0], "title").value = "";
                    $telerik.findElement(filterRow[0], "specialty").value = "";
                    $telerik.findElement(filterRow[0], "npi").value = "";
                    $telerik.findElement(filterRow[0], "caqh_id").value = "";
                    $telerik.findElement(filterRow[0], "caqh_username").value = "";
                    $telerik.findElement(filterRow[0], "caqh_password").value = "";
                    $telerik.findElement(filterRow[0], "caqh_reattestation_date").value = "";
                    $telerik.findElement(filterRow[0], "next_reattestation_date").value = "";
                    $telerik.findElement(filterRow[0], "status").value = "";
                    $telerik.findElement(filterRow[0], "added_date").value = "";
                    $telerik.findElement(filterRow[0], "term_date").value = "";
                    $telerik.findElement(filterRow[0], "notes").value = "";
                    $telerik.findElement(filterRow[0], "taxonomy").value = "";
                    $telerik.findElement(filterRow[0], "cred_start_date").value = "";
                    $telerik.findElement(filterRow[0], "bcbs_tx_ind_prov_id").value = "";
                    rgProvider.get_masterTableView().get_filterExpressions().clear();
                    rgProvider.get_masterTableView().clearSelectedItems();
                    BindProvider();
                }

                function imgProviderRefresh_OnClientClick(sender) {
                    BindProvider();
                    return false;
                }

                function rgProvider_OnGridCreated(sender, args) {
                    var browserWinHeight = document.body.clientHeight;
                    var decidedHt = browserWinHeight - 150;
                    decidedHt = 120;
                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;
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
                    if (scrollArea != null) {
                        if (decidedHt > dataHeight) {
                            scrollArea.style.height = dataHeight + 20 + "px";
                            $find("<%= rgProvider.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                            $find("<%= rgProvider.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }
                        else {
                            scrollArea.style.height = decidedHt + "px";
                            $find("<%= rgProvider.ClientID %>").GridHeaderDiv.style.marginRight = "17px";
                            $find("<%= rgProvider.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }
                    }
                }

                function rgProvider_OnCommand(sender, args) {
                    args.set_cancel(true);
                    if (args.get_commandName() == "Sort" || args.get_commandName() == "Filter") {
                        BindProvider();
                    }
                    if (args.get_commandName() == "Edit") {
                        var masterTableView = $find("<% =rgProvider.ClientID %>").get_masterTableView();
                        sender.get_masterTableView().selectItem(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].get_element());
                        $find("<%= ucOnboardProviderInfo.ClientID %>" + "_rwProviderInfo").set_title("Edit Credentialing Information for Provider: " + masterTableView.get_selectedItems()[0].getDataKeyValue("pm_res_name"));
                        document.getElementById("<%= ucOnboardProviderInfo.ClientID %>" + "_hfPmResId").value = masterTableView.get_selectedItems()[0].getDataKeyValue("pm_res_id");
                        document.getElementById("<%= ucOnboardProviderInfo.ClientID %>" + "_hfContext").value = "PROVIDER";
                        document.getElementById("<%= ucOnboardProviderInfo.ClientID %>" + "_hfGroupId").value = $find("<%= ucGroupForGrid.ClientID %>" + "_rcbGroup").get_value();
                        document.getElementById("<%= ucOnboardProviderInfo.ClientID %>" + "_rwProviderInfo_C_trNetworkControls").style.display = "none";
                        $find("<%= ucOnboardProviderInfo.ClientID %>" + "_rwProviderInfo").show();
                        return false;
                    }
                    if (args.get_commandName() == "Delete") {
                        var prov_cred_info_id = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("prov_cred_info_id");
                        var pm_res_name = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("pm_res_name");
                        mode = "DELETE";
                        if (confirm("Are you sure you want to delete the Provider - " + pm_res_name + "?"))
                            PageMethods.ProviderSave(prov_cred_info_id, "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", mode, ProviderSaveSuccess, ProviderSaveFailure);
                    }

                }

                function ProviderSaveSuccess(result) {
                    if (result.split("|")[0] == "SUCCESS") {
                        $find("<%= ralpSetupCredInfo.ClientID%>").hide("<%= tblSetupCredInfoNew.ClientID%>");
                        if (mode != "DELETE")
                            document.getElementById("<%= hfPayerId.ClientID %>").value = result.split("|")[1];
                        else {
                            document.getElementById("<%= hfPayerId.ClientID %>").value = "";
                            BindProvider();
                            BindGroup();
                        }
                    }
                    else {
                        $find("<%= ralpSetupCredInfo.ClientID%>").hide("<%= tblSetupCredInfoNew.ClientID%>");
                        alert(result.split("|")[1]);
                    }
                }


                function ProviderSaveFailure(result) {
                    $find("<%= ralpSetupCredInfo.ClientID%>").hide("<%= tblSetupCredInfoNew.ClientID%>");
                    alert(result.get_message());
                }

                function BindProvider(sender, args) {
                    var GrpId = "";
                    $find("<%= ralpSetupCredInfo.ClientID  %>").show("<%= tblSetupCredInfoNew.ClientID %>");
                    var rgGroup = $find("<%= rgGroup.ClientID %>").get_masterTableView();
                    var rgProvider = $find("<%= rgProvider.ClientID %>").get_masterTableView();
                    if (rgGroup.get_dataItems().length != 0) {
                        if (rgGroup.get_selectedItems().length == 0)
                            GrpId = $find("<%= ucGroupForGrid.ClientID %>" + "_rcbGroup").get_value();
                        else
                            GrpId = $find("<%= rgGroup.ClientID  %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("grp_id");
                        PageMethods.GetProvider(GrpId, rgProvider.get_sortExpressions().toString(),
                            rgProvider.get_filterExpressions().toList(), GetProviderGridSuccess, GetProviderGridFailure);
                    }
                    return false;
                }

                function GetProviderGridSuccess(result) {
                    var rgProvider = $find("<%= rgProvider.ClientID %>").get_masterTableView();
                    if (result.length > 0) {
                        if (result[0].ErrMsg == "SUCCESS") {
                            rgProvider.set_dataSource(result);
                            rgProvider.clearSelectedItems();
                            rgProvider.dataBind();
                            rgProvider_OnGridCreated($find("<%= rgProvider.ClientID %>"), '');
                            if (rgProvider.get_selectedItems().length == 0)
                                rgProvider.selectItem(rgProvider.get_dataItems()[0].get_element());
                            document.getElementById("<%= hfProviderId.ClientID %>").value = "";
                        }
                        else {
                            alert(result[0].ErrMsg);
                        }
                    }
                    else {
                        BindEmptyProvider();
                        $find("<%= ralpSetupCredInfo.ClientID  %>").hide("<%= tblSetupCredInfoNew.ClientID %>");
                        return false;
                    }
                    $find("<%= ralpSetupCredInfo.ClientID  %>").hide("<%= tblSetupCredInfoNew.ClientID %>");
                }

                function GetProviderGridFailure(result) {
                    $find("<%= ralpSetupCredInfo.ClientID %>").hide("<%= tblSetupCredInfoNew.ClientID %>");
                    alert(result.get_message());
                }

                function BindEmptyProvider() {
                    var rgProvider = $find("<%= rgProvider.ClientID %>").get_masterTableView();
                    rgProvider.clearSelectedItems();
                    rgProvider.set_dataSource(new Array());
                    rgProvider.dataBind();
                    rgProvider_OnGridCreated($find("<%= rgProvider.ClientID %>"), '');
                }

                function rgProvider_OnRowDataBound(sender, args) {
                    if (document.getElementById("<%= hfProviderId.ClientID %>").value == args.get_item().get_dataItem().prov_cred_info_id) {
                        sender.get_masterTableView().selectItem(args.get_item().get_element());
                    }
                }

                // Network 

                function imgAddNetworkGrid_OnClientClick(sender) {                    
                    if ($find("<%= rgProvider.ClientID %>").get_masterTableView().get_dataItems().length == 0) {
                        alert("Please select Provider");
                        return false;
                    }
                    else {
                        var rgGroup = $find("<%= rgGroup.ClientID %>").get_masterTableView();
                        var GrpNum = "";
                        if (rgGroup.get_selectedItems().length == 0)
                            GrpNum = $find("<%= ucGroupForGrid.ClientID %>" + "_rcbGroup").get_text();
                        else
                            GrpNum = rgGroup.get_selectedItems()[0].get_dataItem(0).grp_num
                        $find("<%= ucOnboardFacilityInfo.ClientID %>" + "_rwFacilityInfo").set_title("Add Network Credentialing Information for " + GrpNum);
                        $find("<%= ucOnboardProviderInfo.ClientID %>" + "_rwProviderInfo").set_title("Add Credentialing Information for Payer");
                        document.getElementById("<%= ucOnboardProviderInfo.ClientID %>" + "_hfPmResId").value = $find("<% =rgProvider.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("pm_res_id");
                        document.getElementById("<%= ucOnboardProviderInfo.ClientID %>" + "_hfContext").value = "NETWORK";
                        document.getElementById("<%= ucOnboardProviderInfo.ClientID %>" + "_hfGroupId").value = $find("<%= ucGroupForGrid.ClientID %>" + "_rcbGroup").get_value();
                        document.getElementById("<%= ucOnboardProviderInfo.ClientID %>" + "_hfProvCarrCredInfoId").value = "";
                        $find("<%= ucOnboardProviderInfo.ClientID %>" + "_rwProviderInfo").show();
                        return false;
                    }
                }

                function lnkNetworkClearFilter_OnClientClick(sender) {
                    ClearNetwork();
                    return false;
                }

                function lnkNetworkShowFilter_OnClientClick(sender) {
                    if (sender.innerHTML == "Show Filter") {
                        $find("<%= rgNetwork.ClientID%>").get_masterTableView().showFilterItem();
                        sender.innerHTML = "Hide Filter";
                        $telerik.findElement($find("<%= rgNetwork.ClientID%>").get_element(), "lnkNetworkClearFilter").style.display = "";
                    }
                    else {
                        $find("<%= rgNetwork.ClientID%>").get_masterTableView().hideFilterItem();
                        sender.innerHTML = "Show Filter";
                        $telerik.findElement($find("<%= rgNetwork.ClientID%>").get_element(), "lnkNetworkClearFilter").style.display = "none";
                        ClearNetwork();
                    }
                    return false;
                }

                function ClearNetwork() {
                    var rgNetwork = $find("<%= rgNetwork.ClientID %>");
                    var filterRow = $telerik.$(rgNetwork.get_element()).find(".rgFilterRow");
                    $telerik.findElement(filterRow[0], "wf_carr_name").value = "";
                    $telerik.findElement(filterRow[0], "network_status").value = "";
                    $telerik.findElement(filterRow[0], "effective_date").value = "";
                    $telerik.findElement(filterRow[0], "term_date").value = "";
                    rgNetwork.get_masterTableView().get_filterExpressions().clear();
                    rgNetwork.get_masterTableView().clearSelectedItems();
                    BindNetwork();
                }

                function imgNetworkRefresh_OnClientClick(sender) {
                    BindNetwork();
                    return false;
                }

                function rgNetwork_OnCommand(sender, args) {                   
                    args.set_cancel(true);
                    if (args.get_commandName() == "Sort" || args.get_commandName() == "Filter") {
                        BindNetwork();
                    }
                    if (args.get_commandName() == "Edit") {
                        var EffDate = "", TermDate = "";
                        sender.get_masterTableView().selectItem(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].get_element());
                        document.getElementById("<%= ucOnboardProviderInfo.ClientID %>" + "_hfContext").value = "NETWORK";
                        document.getElementById("<%= ucOnboardProviderInfo.ClientID %>" + "_hfPmResId").value = $find("<%= rgProvider.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("pm_res_id");
                        document.getElementById("<%= ucOnboardProviderInfo.ClientID %>" + "_hfProvCarrCredInfoId").value = sender.get_masterTableView().get_selectedItems()[0].getDataKeyValue("prov_carr_cred_info_id");
                        $find("<%= ucOnboardProviderInfo.ClientID %>" + "_rwProviderInfo_C_rcbNetwork").disable();
                        $find("<%= ucOnboardProviderInfo.ClientID %>" + "_rwProviderInfo_C_rcbNetwork").set_text(sender.get_masterTableView().get_selectedItems()[0].getDataKeyValue("wf_carr_code"));
                        $find("<%= ucOnboardProviderInfo.ClientID %>" + "_rwProviderInfo_C_rcbNetwork").set_value(sender.get_masterTableView().get_selectedItems()[0].getDataKeyValue("wf_carr_id"));
                        $find("<%= ucOnboardProviderInfo.ClientID %>" + "_rwProviderInfo_C_rtbNetworkStatus").set_value(sender.get_masterTableView().get_selectedItems()[0].getDataKeyValue("status"));
                        if (sender.get_masterTableView().get_selectedItems()[0].getDataKeyValue("EffDate") != null)
                            EffDate = new Date(sender.get_masterTableView().get_selectedItems()[0].getDataKeyValue("EffDate"));
                        if (sender.get_masterTableView().get_selectedItems()[0].getDataKeyValue("term_date") != null)
                            TermDate = new Date(sender.get_masterTableView().get_selectedItems()[0].getDataKeyValue("term_date"));
                        $find("<%= ucOnboardProviderInfo.ClientID %>" + "_rwProviderInfo_C_rdpEffectivedate").set_selectedDate(EffDate);
                        $find("<%= ucOnboardProviderInfo.ClientID %>" + "_rwProviderInfo_C_rdpNetTermDate").set_selectedDate(TermDate);
                        $find("<%= ucOnboardProviderInfo.ClientID %>" + "_rwProviderInfo").show();
                        return false;
                    }
                    if (args.get_commandName() == "Delete") {
                        var prov_carr_cred_info_id = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("prov_carr_cred_info_id");
                        var wf_carr_name = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("wf_carr_name");
                        mode = "DELETE";
                        if (confirm("Are you sure you want to delete the Network - " + wf_carr_name + "?"))
                            PageMethods.NetworkSave(prov_carr_cred_info_id, "", "", "", "", "", mode, NetworkSaveSuccess, NetworkSaveFailure);
                    }
                }

                function NetworkSaveSuccess(result) {
                    if (result.split("|")[0] == "SUCCESS") {
                        $find("<%= ralpSetupCredInfo.ClientID%>").hide("<%= tblSetupCredInfoNew.ClientID%>");
                        if (mode != "DELETE")
                            document.getElementById("<%= hfFacilityId.ClientID %>").value = result.split("|")[1];
                        else {
                            document.getElementById("<%= hfFacilityId.ClientID %>").value = "";
                            BindNetwork();
                        }
                    }
                    else {
                        $find("<%= ralpSetupCredInfo.ClientID%>").hide("<%= tblSetupCredInfoNew.ClientID%>");
                        alert(result.split("|")[1]);
                    }
                }

                function NetworkSaveFailure(result) {
                    $find("<%= ralpSetupCredInfo.ClientID%>").hide("<%= tblSetupCredInfoNew.ClientID%>");
                    alert(result.get_message());
                }


                function rgNetwork_OnGridCreated(sender, args) {
                    var browserWinHeight = document.body.clientHeight;
                    var decidedHt = browserWinHeight - 150;
                    decidedHt = 120;
                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;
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
                    if (scrollArea != null) {
                        if (decidedHt > dataHeight) {
                            scrollArea.style.height = dataHeight + 20 + "px";
                            $find("<%= rgNetwork.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                            $find("<%= rgNetwork.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }
                        else {
                            scrollArea.style.height = decidedHt + "px";
                            $find("<%= rgNetwork.ClientID %>").GridHeaderDiv.style.marginRight = "17px";
                            $find("<%= rgNetwork.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }
                    }
                }

                function rgProvider_OnRowSelected(sender, args) {
                    BindNetwork();
                }

                function BindNetwork() {
                    $find("<%= ralpSetupCredInfo.ClientID  %>").show("<%= tblSetupCredInfoNew.ClientID %>");
                    var rgNetwork = $find("<%= rgNetwork.ClientID %>").get_masterTableView();
                    var ProviderId = $find("<% =rgProvider.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("prov_cred_info_id");
                    PageMethods.GetNetwork(ProviderId, rgNetwork.get_sortExpressions().toString(),
                        rgNetwork.get_filterExpressions().toList(), GetNetworkGridSuccess, GetNetworkGridFailure);
                    return false;
                }

                function GetNetworkGridSuccess(result) {
                    var rgNetwork = $find("<%= rgNetwork.ClientID %>").get_masterTableView();
                    if (result.length > 0) {
                        if (result[0].ErrMsg == "SUCCESS") {
                            rgNetwork.set_dataSource(result);
                            rgNetwork.clearSelectedItems();
                            rgNetwork.dataBind();
                            rgNetwork_OnGridCreated($find("<%= rgNetwork.ClientID %>"), '');
                            if (rgNetwork.get_selectedItems().length == 0)
                                rgNetwork.selectItem(rgNetwork.get_dataItems()[0].get_element());
                        }
                        else {
                            alert(result[0].ErrMsg);
                        }
                    }
                    else {
                        BindEmptyNetwork();
                        $find("<%= ralpSetupCredInfo.ClientID  %>").hide("<%= tblSetupCredInfoNew.ClientID %>");
                        return false;
                    }
                    $find("<%= ralpSetupCredInfo.ClientID  %>").hide("<%= tblSetupCredInfoNew.ClientID %>");
                }

                function GetNetworkGridFailure(result) {
                    $find("<%= ralpSetupCredInfo.ClientID %>").hide("<%= tblSetupCredInfoNew.ClientID %>");
                    alert(result.get_message());
                }

                function BindEmptyNetwork() {
                    var rgNetwork = $find("<%= rgNetwork.ClientID %>").get_masterTableView();
                    rgNetwork.clearSelectedItems();
                    rgNetwork.set_dataSource(new Array());
                    rgNetwork.dataBind();
                    rgNetwork_OnGridCreated($find("<%= rgNetwork.ClientID %>"), '');
                }

                // Trainer

                function imgAddTrainer_OnClientClick(sender) {
                    var rgGroup = $find("<%= rgGroup.ClientID %>").get_masterTableView();
                    var GrpNum = "";
                    document.getElementById("<%= hfAthTraId.ClientID %>").set_value = "";
                    if (rgGroup.get_selectedItems().length == 0)
                        GrpNum = $find("<%= ucGroupForGrid.ClientID %>" + "_rcbGroup").get_text();
                    else
                        GrpNum = rgGroup.get_selectedItems()[0].get_dataItem(0).grp_num
                    $find("<%= ucOnboardAthTraInfo.ClientID %>" + "_rwAthTraInfo").set_title("Add Trainer Credentialing Information for " + GrpNum);
                    document.getElementById("<%= ucOnboardAthTraInfo.ClientID %>" + "_hfAthTraId").value = "";
                    if (rgGroup.get_dataItems().length != 0) {
                        if (rgGroup.get_selectedItems().length != 0)
                            document.getElementById("<%= ucOnboardAthTraInfo.ClientID %>" + "_hfGrpId").value = $find("<%= rgGroup.ClientID  %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("grp_id");
                        else
                            document.getElementById("<%= ucOnboardAthTraInfo.ClientID %>" + "_hfGrpId").value = $find("<%= ucGroupForGrid.ClientID %>" + "_rcbGroup").get_value();
                    }
                    else
                        document.getElementById("<%= ucOnboardAthTraInfo.ClientID %>" + "_hfGrpId").value = $find("<%= ucGroupForGrid.ClientID %>" + "_rcbGroup").get_value();
                    $find("<%= ucOnboardAthTraInfo.ClientID %>" + "_rwAthTraInfo").show();
                    return false;
                }

                function lnkTrainerClearFilter_OnClientClick(sender) {
                    ClearTrainer();
                    return false;
                }

                function lnkTrainerShowFilter_OnClientClick(sender) {
                    if (sender.innerHTML == "Show Filter") {
                        $find("<%= rgTrainer.ClientID%>").get_masterTableView().showFilterItem();
                        sender.innerHTML = "Hide Filter";
                        $telerik.findElement($find("<%= rgTrainer.ClientID%>").get_element(), "lnkTrainerClearFilter").style.display = "";
                    }
                    else {
                        $find("<%= rgTrainer.ClientID%>").get_masterTableView().hideFilterItem();
                        sender.innerHTML = "Show Filter";
                        $telerik.findElement($find("<%= rgTrainer.ClientID%>").get_element(), "lnkTrainerClearFilter").style.display = "none";
                        ClearTrainer();
                    }
                    return false;
                }

                function ClearTrainer() {
                    var rgTrainer = $find("<%= rgTrainer.ClientID %>");
                    var filterRow = $telerik.$(rgTrainer.get_element()).find(".rgFilterRow");
                    $telerik.findElement(filterRow[0], "ath_train_name").value = "";
                    $telerik.findElement(filterRow[0], "last_name").value = "";
                    $telerik.findElement(filterRow[0], "first_name").value = "";
                    $telerik.findElement(filterRow[0], "title").value = "";
                    $telerik.findElement(filterRow[0], "specialty").value = "";
                    $telerik.findElement(filterRow[0], "npi").value = "";
                    $telerik.findElement(filterRow[0], "softcare_detail_report").value = "";
                    $telerik.findElement(filterRow[0], "added_date").value = "";
                    rgTrainer.get_masterTableView().get_filterExpressions().clear();
                    rgTrainer.get_masterTableView().clearSelectedItems();
                    BindTrainer();
                }

                function imgTrainerRefresh_OnClientClick(sender) {
                    BindTrainer();
                    return false;
                }

                function rgTrainer_OnCommand(sender, args) {
                    args.set_cancel(true);
                    if (args.get_commandName() == "Sort" || args.get_commandName() == "Filter") {
                        BindTrainer();
                    }
                    if (args.get_commandName() == "Edit") {
                        sender.get_masterTableView().selectItem(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].get_element());
                        var DateAdded = "";
                        $find("<%= ucOnboardAthTraInfo.ClientID %>" + "_rwAthTraInfo").set_title("Edit Credentialing Information for Trainer: " + $find("<% =rgTrainer.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("ath_train_name"));
                        document.getElementById("<%= ucOnboardAthTraInfo.ClientID %>" + "_hfAthTraId").value = $find("<% =rgTrainer.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("ath_trainer_id");
                        document.getElementById("<%= ucOnboardAthTraInfo.ClientID %>" + "_hfGrpId").value = $find("<%= ucGroupForGrid.ClientID %>" + "_rcbGroup").get_value();
                        $find("<%= ucOnboardAthTraInfo.ClientID %>" + "_rwAthTraInfo_C_rcbTrainer").disable();
                        $find("<%= ucOnboardAthTraInfo.ClientID %>" + "_rwAthTraInfo_C_rcbTrainer").set_text($find("<% =rgTrainer.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("ath_train_name"));
                        $find("<%= ucOnboardAthTraInfo.ClientID %>" + "_rwAthTraInfo_C_rcbTrainer").set_value($find("<% =rgTrainer.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("ath_trainer_id"));

                        $find("<%= ucOnboardAthTraInfo.ClientID %>" + "_rwAthTraInfo_C_rtbLastName").set_value($find("<% =rgTrainer.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("last_name"))
                        $find("<%= ucOnboardAthTraInfo.ClientID %>" + "_rwAthTraInfo_C_rtbLastName")._textBoxElement.setAttribute("OldValue", $find("<% =rgTrainer.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("last_name"));

                        $find("<%= ucOnboardAthTraInfo.ClientID %>" + "_rwAthTraInfo_C_rtbFirstName").set_value($find("<% =rgTrainer.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("first_name"))
                        $find("<%= ucOnboardAthTraInfo.ClientID %>" + "_rwAthTraInfo_C_rtbFirstName")._textBoxElement.setAttribute("OldValue", $find("<% =rgTrainer.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("first_name"));

                        $find("<%= ucOnboardAthTraInfo.ClientID %>" + "_rwAthTraInfo_C_rtbTitle").set_value($find("<% =rgTrainer.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("title"))
                        $find("<%= ucOnboardAthTraInfo.ClientID %>" + "_rwAthTraInfo_C_rtbTitle")._textBoxElement.setAttribute("OldValue", $find("<% =rgTrainer.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("title"));

                        $find("<%= ucOnboardAthTraInfo.ClientID %>" + "_rwAthTraInfo_C_rtbTrnSpecialty").set_value($find("<% =rgTrainer.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("specialty"))
                        $find("<%= ucOnboardAthTraInfo.ClientID %>" + "_rwAthTraInfo_C_rtbTrnSpecialty")._textBoxElement.setAttribute("OldValue", $find("<% =rgTrainer.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("specialty"));

                        $find("<%= ucOnboardAthTraInfo.ClientID %>" + "_rwAthTraInfo_C_rtbNPI").set_value($find("<% =rgTrainer.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("npi"))
                        $find("<%= ucOnboardAthTraInfo.ClientID %>" + "_rwAthTraInfo_C_rtbNPI")._textBoxElement.setAttribute("OldValue", $find("<% =rgTrainer.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("npi"));

                        if (sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("added_date") != null)
                            DateAdded = new Date(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("added_date"));
                        $find("<%= ucOnboardAthTraInfo.ClientID %>" + "_rwAthTraInfo_C_rdpDateAdded").set_selectedDate(DateAdded);
                        if (DateAdded != "")
                            document.getElementById($find("<%= ucOnboardAthTraInfo.ClientID %>" + "_rwAthTraInfo_C_rdpDateAdded").get_element().id.replace("_dateInput", "") + "_wrapper").setAttribute("OldValue", $find("<%= ucOnboardAthTraInfo.ClientID %>" + "_rwAthTraInfo_C_rdpDateAdded").get_selectedDate().format("MM-dd-yyyy"));
                        else
                            document.getElementById($find("<%= ucOnboardAthTraInfo.ClientID %>" + "_rwAthTraInfo_C_rdpDateAdded").get_element().id.replace("_dateInput", "") + "_wrapper").setAttribute("OldValue", "");

                        $find("<%= ucOnboardAthTraInfo.ClientID %>" + "_rwAthTraInfo_C_rtbSoftCareDetailReport").set_value($find("<% =rgTrainer.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("softcare_detail_report"))
                        $find("<%= ucOnboardAthTraInfo.ClientID %>" + "_rwAthTraInfo_C_rtbSoftCareDetailReport")._textBoxElement.setAttribute("OldValue", $find("<% =rgTrainer.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("softcare_detail_report"));
                        $find("<%= ucOnboardAthTraInfo.ClientID %>" + "_rwAthTraInfo").show();
                        return false;
                    }

                    if (args.get_commandName() == "Delete") {
                        //sender.get_masterTableView().selectItem(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].get_element());
                        var ath_tra_cred_info_id = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("ath_tra_cred_info_id");
                        var ath_train_name = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("ath_train_name");
                        mode = "DELETE";
                        if (confirm("Are you sure you want to delete the Trainer - " + ath_train_name + "?"))
                            PageMethods.TrainerSave(ath_tra_cred_info_id, "", "", "", "", "", "", "", "", mode, TrainerSaveSuccess, TrainerSaveFailure);
                    }
                }

                function TrainerSaveSuccess(result) {
                    if (result.split("|")[0] == "SUCCESS") {
                        $find("<%= ralpSetupCredInfo.ClientID%>").hide("<%= tblSetupCredInfoNew.ClientID%>");
                        if (mode != "DELETE")
                            document.getElementById("<%= hfFacilityId.ClientID %>").value = result.split("|")[1];
                        else {
                            document.getElementById("<%= hfFacilityId.ClientID %>").value = "";
                            BindTrainer();
                            BindGroup();
                        }
                    }
                    else {
                        $find("<%= ralpSetupCredInfo.ClientID%>").hide("<%= tblSetupCredInfoNew.ClientID%>");
                        alert(result.split("|")[1]);
                    }
                }

                function TrainerSaveFailure(result) {
                    $find("<%= ralpSetupCredInfo.ClientID%>").hide("<%= tblSetupCredInfoNew.ClientID%>");
                    alert(result.get_message());
                }

                function rgTrainer_OnGridCreated(sender, args) {
                    var browserWinHeight = document.body.clientHeight;
                    var decidedHt = browserWinHeight - 150;
                    decidedHt = 120;
                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;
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
                    if (scrollArea != null) {
                        if (decidedHt > dataHeight) {
                            scrollArea.style.height = dataHeight + 20 + "px";
                            $find("<%= rgTrainer.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                            $find("<%= rgTrainer.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }
                        else {
                            scrollArea.style.height = decidedHt + "px";
                            $find("<%= rgTrainer.ClientID %>").GridHeaderDiv.style.marginRight = "17px";
                            $find("<%= rgTrainer.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }
                    }
                }

                function BindTrainer() {
                    $find("<%= ralpSetupCredInfo.ClientID  %>").show("<%= tblSetupCredInfoNew.ClientID %>");
                    var rgGroup = $find("<%= rgGroup.ClientID %>").get_masterTableView();
                    var rgTrainer = $find("<%= rgTrainer.ClientID %>").get_masterTableView();
                    if (rgGroup.get_dataItems().length != 0) {
                        if (rgGroup.get_selectedItems().length == 0)
                            GrpId = $find("<%= ucGroupForGrid.ClientID %>" + "_rcbGroup").get_value();
                        else
                            GrpId = $find("<%= rgGroup.ClientID  %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("grp_id");
                        PageMethods.GetTrainer(GrpId, rgTrainer.get_sortExpressions().toString(),
                            rgTrainer.get_filterExpressions().toList(), GetTrainerSuccess, GetTrainerFailure);
                    }
                    return false;
                }

                function GetTrainerSuccess(result) {
                    var rgTrainer = $find("<%= rgTrainer.ClientID %>").get_masterTableView();
                    if (result.length > 0) {
                        if (result[0].ErrMsg == "SUCCESS") {
                            rgTrainer.clearSelectedItems();
                            rgTrainer.set_dataSource(result);
                            rgTrainer.dataBind();
                            rgTrainer_OnGridCreated($find("<%= rgFacility.ClientID %>"), '');
                            if (rgTrainer.get_selectedItems().length == 0)
                                rgTrainer.selectItem(rgTrainer.get_dataItems()[0].get_element());
                            document.getElementById("<%= hfAthTraId.ClientID %>").value = "";
                        }
                        else {
                            alert(result[0].ErrMsg);
                        }
                    }
                    else {
                        BindEmptyTrainer();
                        $find("<%= ralpSetupCredInfo.ClientID  %>").hide("<%= tblSetupCredInfoNew.ClientID %>");
                        return false;
                    }
                    $find("<%= ralpSetupCredInfo.ClientID  %>").hide("<%= tblSetupCredInfoNew.ClientID %>");
                }

                function GetTrainerFailure(result) {
                    $find("<%= ralpSetupCredInfo.ClientID %>").hide("<%= tblSetupCredInfoNew.ClientID %>");
                    alert(result.get_message());
                }

                function BindEmptyTrainer() {
                    var rgTrainer = $find("<%= rgTrainer.ClientID %>").get_masterTableView();
                    rgTrainer.clearSelectedItems();
                    rgTrainer.set_dataSource(new Array());
                    rgTrainer.dataBind();
                    rgTrainer_OnGridCreated($find("<%= rgTrainer.ClientID %>"), '');
                }

                function rwAthTraInfo_OnClientClose(sender, args) {
                    document.getElementById("<%= hfGrpId.ClientID %>").value = $find("<%= ucGroupForGrid.ClientID %>" + "_rcbGroup").get_value();
                    if ($find("<%= ucGroupForGrid.ClientID %>" + "_rcbGroup").get_value() != "") {
                        PageMethods.GetGrpRebind($find("<%= ucGroupForGrid.ClientID %>" + "_rcbGroup").get_value(), GetGrpRebindSuccess, GetGrpRebindFailure);
                        return false;
                    }
                    BindTrainer();
                }

                function rwFacilityInfo_OnClientClose(sender, args) {                     
                    document.getElementById("<%= hfGrpId.ClientID %>").value = $find("<%= ucGroupForGrid.ClientID %>" + "_rcbGroup").get_value();
                    if ($find("<%= ucGroupForGrid.ClientID %>" + "_rcbGroup").get_value() != "") {
                        PageMethods.GetGrpRebind($find("<%= ucGroupForGrid.ClientID %>" + "_rcbGroup").get_value(), GetGrpRebindSuccess, GetGrpRebindFailure);
                        return false;
                    }
                    BindFacility();
                }

                function GetGrpRebindSuccess(result) {                                       
                    if (result.length > 0) {
                        BindGroup();
                    }                    
                }

                function GetGrpRebindFailure(result) {
                    $find("<%= ralpSetupCredInfo.ClientID %>").hide("<%= tblSetupCredInfoNew.ClientID %>");
                    alert(result.get_message());
                }

                function rwProviderInfo_OnClientClose(sender, args) {
                    document.getElementById("<%= hfGrpId.ClientID %>").value = $find("<%= ucGroupForGrid.ClientID %>" + "_rcbGroup").get_value();
                    if ($find("<%= ucGroupForGrid.ClientID %>" + "_rcbGroup").get_value() != "") {
                        PageMethods.GetGrpRebind($find("<%= ucGroupForGrid.ClientID %>" + "_rcbGroup").get_value(), GetGrpRebindSuccess, GetGrpRebindFailure);
                        return false;
                    }
                    BindProvider();
                }

            </script>
        </telerik:RadScriptBlock>
        <div>
            <table id="tblSetupCredInfoNew" runat="server" width="100%" style="table-layout: fixed;">
                <tr id="trGrpInfo" runat="server">
                    <td style="vertical-align: top;">
                        <table>
                            <tr>
                                <td style="vertical-align: top;">
                                    <asp:ImageButton ID="ibFind" runat="server" Height="20px" Width="20px" ImageUrl="~/Picture/FindImage.jpg"
                                        ToolTip="Search Groups" OnClientClick="return ibFind_OnClientClick(this);" />
                                </td>
                                <%--<td>
                                    <asp:ImageButton ID="imgAttachement" runat="server" ImageUrl="~/Picture/paper_clip.png"
                                        Width="18px" ToolTip="Attachments" Height="18px" OnClientClick="return imgAttachement_OnClientClick(this);" />
                                </td>--%>
                                <td style="vertical-align: top;">
                                    <asp:Label ID="lblGrpNum" runat="server" Text="Group Num"> </asp:Label>
                                </td>
                                <td style="vertical-align: top;">
                                    <UC:ucGroupForGrid ID="ucGroupForGrid" runat="server" />
                                </td>
                                <td style="vertical-align: top;">
                                    <asp:Label ID="lblGrpName" runat="server" Text="Name"> </asp:Label>
                                </td>
                                <td style="vertical-align: top;">
                                    <telerik:RadTextBox ID="rtbGrpName" runat="server" ReadOnly="true" Width="300px"
                                        ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                    </telerik:RadTextBox>
                                </td>
                                <td style="vertical-align: top;">
                                    <UC:ucSearchGroup ID="ucSearchGroup" runat="server" />
                                </td>
                            </tr>
                        </table>
                    </td>
                </tr>
                <tr>
                    <td style="vertical-align: top;">
                        <telerik:RadGrid ID="rgGroup" runat="server" AllowFilteringByColumn="true"
                            GridLines="None" AllowSorting="true" Width="100%">
                            <ClientSettings>
                                <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                <Selecting AllowRowSelect="true" />
                                <ClientEvents OnGridCreated="rgGroup_OnGridCreated" OnCommand="rgGroup_OnCommand"
                                    OnRowSelected="rgGroup_OnRowSelected" OnRowDataBound="rgGroup_OnRowDataBound" />
                            </ClientSettings>
                            <MasterTableView AutoGenerateColumns="false" AllowMultiColumnSorting="true" CommandItemDisplay="Top"
                                ClientDataKeyNames="grp_id,name">
                                <NoRecordsTemplate>
                                    No records to display
                                </NoRecordsTemplate>
                                <CommandItemTemplate>
                                    <table id="tblCmdItmGroup" runat="server" width="100%">
                                        <tr>
                                            <td style="width: 20px" valign="top">
                                                <asp:ImageButton ID="imgAddGroup" runat="server" ToolTip="Add Group" ImageUrl="~/Picture/AddRecord.gif"
                                                    OnClientClick="return imgAddGroup_OnClientClick(this);" />
                                            </td>
                                            <td style="white-space: nowrap" valign="top">
                                                <asp:LinkButton ID="lnkAddGroup" runat="server" Text="Add Group" OnClientClick="return imgAddGroup_OnClientClick(this);"></asp:LinkButton>
                                            </td>
                                            <td align="right" style="white-space: nowrap; width: 70px" valign="top">
                                                <asp:LinkButton ID="lnkGroupClearFilter" runat="server" Text="Clear Filter"
                                                    CommandName="ClearFilter" OnClientClick="return lnkGroupClearFilter_OnClientClick(this);"></asp:LinkButton>
                                            </td>
                                            <td align="right" style="white-space: nowrap; width: 63px" valign="top">
                                                <asp:LinkButton ID="lnkGroupShowFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"
                                                    OnClientClick="return lnkGroupShowFilter_OnClientClick(this);"></asp:LinkButton>
                                            </td>
                                            <td align="right" width="20px" style="white-space: nowrap" valign="top">
                                                <asp:ImageButton ID="imgGroupRefresh" runat="server" ToolTip="Refresh" ImageUrl="~/Picture/Refresh.png"
                                                    OnClientClick="return imgGroupRefresh_OnClientClick(this);" />
                                            </td>
                                        </tr>
                                    </table>
                                </CommandItemTemplate>
                                <Columns>
                                    <telerik:GridTemplateColumn HeaderText="" ItemStyle-VerticalAlign="Top" UniqueName="ibGrpAttachment"
                                        AllowFiltering="false" Display="true">
                                        <ItemTemplate>
                                            <asp:ImageButton ID="ibGrpAttachment" runat="server" ToolTip="Attachments" ImageUrl="~/Picture/paper_clip.png"
                                                Width="18px" Height="18px" OnClientClick="return ibGrpAttachment_OnClientClick(this);" />
                                        </ItemTemplate>
                                        <HeaderStyle VerticalAlign="Top" Wrap="false" Width="3%"></HeaderStyle>
                                        <ItemStyle HorizontalAlign="Center" Wrap="false" Width="3%" VerticalAlign="Top" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridBoundColumn DataField="grp_num" FilterControlAltText="Filter grp_num column"
                                        FilterControlWidth="75%" CurrentFilterFunction="StartsWith" HeaderText="Group Num"
                                        SortExpression="grp_num" UniqueName="grp_num" AutoPostBackOnFilter="true">
                                        <HeaderStyle Width="145px" Font-Bold="true" HorizontalAlign="Center" VerticalAlign="top"
                                            Wrap="False" />
                                        <ItemStyle Width="145px" HorizontalAlign="Left" VerticalAlign="top" Wrap="False" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn DataField="name" FilterControlAltText="Filter name column"
                                        FilterControlWidth="75%" CurrentFilterFunction="StartsWith" HeaderText="Name"
                                        SortExpression="name" UniqueName="name" AutoPostBackOnFilter="true">
                                        <HeaderStyle Width="350px" Font-Bold="true" HorizontalAlign="Center" VerticalAlign="top"
                                            Wrap="False" />
                                        <ItemStyle Width="350px" HorizontalAlign="Left" VerticalAlign="top" Wrap="True" />
                                    </telerik:GridBoundColumn>
                                </Columns>
                            </MasterTableView>
                        </telerik:RadGrid>
                    </td>
                </tr>
                <tr>
                    <td>
                        <table runat="server" width="100%" style="table-layout: fixed; border-color: Black"
                            frame="box">
                            <tr>
                                <td style="vertical-align: top;">
                                    <telerik:RadGrid ID="rgFacility" runat="server" AllowSorting="true" AllowFilteringByColumn="true"
                                        Width="100%" GridLines="None">
                                        <ValidationSettings ValidationGroup="vgFacility" />
                                        <ClientSettings>
                                            <Scrolling AllowScroll="true" UseStaticHeaders="true" FrozenColumnsCount="5" />
                                            <Selecting AllowRowSelect="true" />
                                            <ClientEvents OnCommand="rgFacility_OnCommand" OnGridCreated="rgFacility_OnGridCreated"
                                                OnRowSelected="rgFacility_OnRowSelected" OnRowDataBound="rgFacility_OnRowDataBound" />
                                        </ClientSettings>
                                        <MasterTableView AutoGenerateColumns="false" CommandItemDisplay="Top" AllowMultiColumnSorting="true"
                                            ClientDataKeyNames="hc_cred_info_id,dba_name,hc_name,enrollhub_username,enrollhub_password,tin,npi,county,practice_location,remit_address,GrpRecordID,hc_id">
                                            <NoRecordsTemplate>
                                                No records to display
                                            </NoRecordsTemplate>
                                            <CommandItemTemplate>
                                                <table id="tblCmdItmFacility" runat="server" width="100%">
                                                    <tr>
                                                        <td style="vertical-align: top; width: 20px;">
                                                            <asp:ImageButton ID="imgAddFacility" runat="server" ToolTip="Facility Credential"
                                                                ImageUrl="~/Picture/AddRecord.gif" OnClientClick="return imgAddFacility_OnClientClick(this);" />
                                                        </td>
                                                        <td style="white-space: nowrap" valign="top">
                                                            <asp:LinkButton ID="lnkAddFacility" runat="server" Text="Facility Credential" OnClientClick="return imgAddFacility_OnClientClick(this);"></asp:LinkButton>
                                                        </td>
                                                        <td align="right" style="white-space: nowrap; width: 70px" valign="top">
                                                            <asp:LinkButton ID="lnkFacilityClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                                OnClientClick="return lnkFacilityClearFilter_OnClientClick(this);"></asp:LinkButton>
                                                        </td>
                                                        <td align="right" style="white-space: nowrap; width: 63px" valign="top">
                                                            <asp:LinkButton ID="lnkFacilityShowFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"
                                                                OnClientClick="return lnkFacilityShowFilter_OnClientClick(this);"></asp:LinkButton>
                                                        </td>
                                                        <td align="right" width="20px" style="white-space: nowrap" valign="top">
                                                            <asp:ImageButton ID="imgFacilityRefresh" runat="server" ToolTip="Refresh" ImageUrl="~/Picture/Refresh.png"
                                                                OnClientClick="return imgFacilityRefresh_OnClientClick(this);" />
                                                        </td>
                                                    </tr>
                                                </table>
                                            </CommandItemTemplate>
                                            <Columns>
                                                <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="EdiltClmn">
                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Width="50px" />
                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Width="50px" />
                                                </telerik:GridEditCommandColumn>
                                                <telerik:GridBoundColumn HeaderText="Facility Name" DataField="hc_name" CurrentFilterFunction="StartsWith"
                                                    AutoPostBackOnFilter="true" SortExpression="hc_name" FilterControlAltText="Filter hc_name column"
                                                    FilterControlWidth="70%" UniqueName="hc_name">
                                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false"
                                                        Width="230px" />
                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="true" Width="230px" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn DataField="dba_name" HeaderText="DBA Name" SortExpression="dba_name"
                                                    UniqueName="dba_name" FilterControlAltText="Filter dba_name column" FilterControlWidth="75%"
                                                    CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false"
                                                        Width="230px" />
                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="true" Width="230px" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn DataField="tin" HeaderText="TIN" SortExpression="tin" UniqueName="tin"
                                                    FilterControlAltText="Filter tin column" FilterControlWidth="75%" CurrentFilterFunction="StartsWith"
                                                    AutoPostBackOnFilter="true">
                                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false"
                                                        Width="120px" />
                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="true" Width="120px" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn DataField="npi" HeaderText="Group NPI" SortExpression="npi"
                                                    UniqueName="npi" FilterControlAltText="Filter npi column" FilterControlWidth="75%"
                                                    CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false"
                                                        Width="120px" />
                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="true" Width="120px" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn DataField="county" HeaderText="County" SortExpression="county"
                                                    UniqueName="county" FilterControlAltText="Filter county column" FilterControlWidth="75%"
                                                    CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false"
                                                        Width="200px" />
                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="true" Width="200px" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn DataField="practice_location" HeaderText="Practice Location"
                                                    SortExpression="practice_location" UniqueName="practice_location" FilterControlAltText="Filter practice_location column"
                                                    FilterControlWidth="75%" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Wrap="true"
                                                        Width="280px" />
                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="true" Width="280px" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn DataField="remit_address" HeaderText="Remit Address" SortExpression="remit_address"
                                                    UniqueName="remit_address" FilterControlAltText="Filter remit_address column"
                                                    FilterControlWidth="75%" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Wrap="true"
                                                        Width="280px" />
                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="true" Width="280px" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn DataField="GrpRecordID" HeaderText="BCBS TX Group Record ID"
                                                    SortExpression="GrpRecordID" UniqueName="GrpRecordID" FilterControlAltText="Filter GrpRecordID column"
                                                    FilterControlWidth="75%" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Wrap="true"
                                                        Width="200px" />
                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="true" Width="200px" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn DataField="enrollhub_username" HeaderText="CAQH UserName"
                                                    SortExpression="enrollhub_username" UniqueName="enrollhub_username" FilterControlAltText="Filter enrollhub_username column"
                                                    FilterControlWidth="75%" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Wrap="true"
                                                        Width="200px" />
                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="true" Width="200px" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn DataField="enrollhub_password" HeaderText="CAQH Password"
                                                    SortExpression="enrollhub_password" UniqueName="enrollhub_password" FilterControlAltText="Filter enrollhub_password column"
                                                    FilterControlWidth="75%" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Wrap="true"
                                                        Width="200px" />
                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="true" Width="200px" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" Text="Delete"
                                                    UniqueName="Delete">
                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="40px" />
                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="40px" />
                                                </telerik:GridButtonColumn>
                                            </Columns>
                                        </MasterTableView>
                                    </telerik:RadGrid>
                                </td>
                            </tr>
                            <tr>
                                <td style="vertical-align: top;">
                                    <telerik:RadGrid ID="rgPayer" runat="server" AllowSorting="true" AllowFilteringByColumn="true"
                                        Width="100%" GridLines="None">
                                        <ClientSettings>
                                            <Scrolling AllowScroll="true" UseStaticHeaders="true" FrozenColumnsCount="4" />
                                            <Selecting AllowRowSelect="true" />
                                            <ClientEvents OnCommand="rgPayer_OnCommand" OnGridCreated="rgPayer_OnGridCreated" />
                                        </ClientSettings>
                                        <MasterTableView AutoGenerateColumns="false" CommandItemDisplay="Top" AllowMultiColumnSorting="true"
                                            ClientDataKeyNames="hc_payer_cred_info_id,wf_carr_name,RemitAppDate,RemitAuthDate,ClaimsAppDate,ClaimsAuthDate,
                                                                EftAppDate,EftAuthDate,DeniedDate,wf_carr_id,wf_carr_code">
                                            <NoRecordsTemplate>
                                                No records to display
                                            </NoRecordsTemplate>
                                            <CommandItemTemplate>
                                                <table id="tblCmdItmPayer" runat="server" width="100%">
                                                    <tr>
                                                        <td style="vertical-align: top; width: 20px;">
                                                            <asp:ImageButton ID="imgAddPayerGrid" runat="server" ToolTip="Payer Credential" ImageUrl="~/Picture/AddRecord.gif"
                                                                OnClientClick="return imgAddPayerGrid_OnClientClick(this);" />
                                                        </td>
                                                        <td style="white-space: nowrap" valign="top">
                                                            <asp:LinkButton ID="lnkAddPayer" runat="server" Text="Payer Credential" OnClientClick="return imgAddPayerGrid_OnClientClick(this);"></asp:LinkButton>
                                                        </td>
                                                        <td align="right" style="white-space: nowrap; width: 70px" valign="top">
                                                            <asp:LinkButton ID="lnkPayerClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                                OnClientClick="return lnkPayerClearFilter_OnClientClick(this);"></asp:LinkButton>
                                                        </td>
                                                        <td align="right" style="white-space: nowrap; width: 63px" valign="top">
                                                            <asp:LinkButton ID="lnkPayerShowFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"
                                                                OnClientClick="return lnkPayerShowFilter_OnClientClick(this);"></asp:LinkButton>
                                                        </td>
                                                        <td align="right" width="20px" style="white-space: nowrap" valign="top">
                                                            <asp:ImageButton ID="imgPayerRefresh" runat="server" ToolTip="Refresh" ImageUrl="~/Picture/Refresh.png"
                                                                OnClientClick="return imgPayerRefresh_OnClientClick(this);" />
                                                        </td>
                                                    </tr>
                                                </table>
                                            </CommandItemTemplate>
                                            <Columns>
                                                <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="EdiltClmn">
                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Width="5%" />
                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Width="5%" />
                                                </telerik:GridEditCommandColumn>
                                                <telerik:GridBoundColumn DataField="wf_carr_name" HeaderText="Payer Name" SortExpression="wf_carr_name"
                                                    UniqueName="wf_carr_name" FilterControlAltText="Filter wf_carr_name column" FilterControlWidth="75%"
                                                    CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false"
                                                        Width="190px" />
                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="190px" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn DataField="RemitAppDate" HeaderText="Remittance Applied Date"
                                                    SortExpression="RemitAppDate" UniqueName="RemitAppDate" FilterControlAltText="Filter RemitAppDate column"
                                                    FilterControlWidth="75%" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" />
                                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Wrap="true" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn DataField="RemitAuthDate" HeaderText="Remittance Authorized Date"
                                                    SortExpression="RemitAuthDate" UniqueName="RemitAuthDate" FilterControlAltText="Filter RemitAuthDate column"
                                                    FilterControlWidth="75%" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="true" />
                                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Wrap="true" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn DataField="ClaimsAppDate" HeaderText="Claims Applied Date"
                                                    SortExpression="ClaimsAppDate" UniqueName="ClaimsAppDate" FilterControlAltText="Filter ClaimsAppDate column"
                                                    FilterControlWidth="75%" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="true" />
                                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Wrap="true" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn DataField="ClaimsAuthDate" HeaderText="Claims Authorized Date"
                                                    SortExpression="ClaimsAuthDate" UniqueName="ClaimsAuthDate" FilterControlAltText="Filter ClaimsAuthDate column"
                                                    FilterControlWidth="75%" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="true" />
                                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Wrap="true" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn DataField="EftAppDate" HeaderText="EFT Applied Date" SortExpression="EftAppDate"
                                                    UniqueName="EftAppDate" FilterControlAltText="Filter EftAppDate column" FilterControlWidth="75%"
                                                    CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="true" />
                                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Wrap="true" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn DataField="EftAuthDate" HeaderText="EFT Authorized Date"
                                                    SortExpression="EftAuthDate" UniqueName="EftAuthDate" FilterControlAltText="Filter EftAuthDate column"
                                                    FilterControlWidth="75%" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="true" />
                                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Wrap="true" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn DataField="DeniedDate" HeaderText="Denied Date" SortExpression="DeniedDate"
                                                    UniqueName="DeniedDate" FilterControlAltText="Filter DeniedDate column" FilterControlWidth="75%"
                                                    CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="true" />
                                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Wrap="true" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" Text="Delete"
                                                    UniqueName="Delete">
                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="40px" />
                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="40px" />
                                                </telerik:GridButtonColumn>
                                            </Columns>
                                        </MasterTableView>
                                    </telerik:RadGrid>
                                </td>
                            </tr>
                        </table>
                    </td>
                </tr>
                <tr style="height: 3px">
                </tr>
                <tr>
                    <td>
                        <table runat="server" width="100%" style="table-layout: fixed; border-color: Black"
                            frame="box">
                            <tr>
                                <td style="vertical-align: top;">
                                    <telerik:RadGrid ID="rgProvider" runat="server" AllowSorting="true" AllowFilteringByColumn="true"
                                        Width="100%" GridLines="None">
                                        <ClientSettings>
                                            <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                            <Selecting AllowRowSelect="true" />
                                            <ClientEvents OnCommand="rgProvider_OnCommand" OnGridCreated="rgProvider_OnGridCreated"
                                                OnRowSelected="rgProvider_OnRowSelected" OnRowDataBound="rgProvider_OnRowDataBound" />
                                        </ClientSettings>
                                        <MasterTableView AutoGenerateColumns="false" CommandItemDisplay="Top" AllowMultiColumnSorting="true"
                                            ClientDataKeyNames="prov_cred_info_id,pm_res_name,last_name,first_name,title,specialty,npi,caqh_id,caqh_username,caqh_password,
                                        caqh_reattestation_date,status,next_reattestation_date,notes,added_date,term_date,taxonomy,pm_res_id,bcbs_tx_ind_prov_id,cred_start_date">
                                            <NoRecordsTemplate>
                                                No records to display
                                            </NoRecordsTemplate>
                                            <CommandItemTemplate>
                                                <table id="tblCmdItmFacility" runat="server" width="100%">
                                                    <tr>
                                                        <td style="vertical-align: top; width: 20px;">
                                                            <asp:ImageButton ID="imgAddProvider" runat="server" ToolTip="Provider Credential"
                                                                ImageUrl="~/Picture/AddRecord.gif" OnClientClick="return imgAddProvider_OnClientClick(this);" />
                                                        </td>
                                                        <td style="white-space: nowrap" valign="top">
                                                            <asp:LinkButton ID="lnkAddProvider" runat="server" Text="Provider Credential" OnClientClick="return imgAddProvider_OnClientClick(this);"></asp:LinkButton>
                                                        </td>
                                                        <td align="right" style="white-space: nowrap; width: 70px" valign="top">
                                                            <asp:LinkButton ID="lnkProviderClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                                OnClientClick="return lnkProviderClearFilter_OnClientClick(this);"></asp:LinkButton>
                                                        </td>
                                                        <td align="right" style="white-space: nowrap; width: 63px" valign="top">
                                                            <asp:LinkButton ID="lnkProviderShowFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"
                                                                OnClientClick="return lnkProviderShowFilter_OnClientClick(this);"></asp:LinkButton>
                                                        </td>
                                                        <td align="right" width="20px" style="white-space: nowrap" valign="top">
                                                            <asp:ImageButton ID="imgProviderRefresh" runat="server" ToolTip="Refresh" ImageUrl="~/Picture/Refresh.png"
                                                                OnClientClick="return imgProviderRefresh_OnClientClick(this);" />
                                                        </td>
                                                    </tr>
                                                </table>
                                            </CommandItemTemplate>
                                            <Columns>
                                                <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="EdiltClmn">
                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Width="50px" />
                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Width="50px" />
                                                </telerik:GridEditCommandColumn>
                                                <telerik:GridBoundColumn DataField="pm_res_name" HeaderText="Provider Name"
                                                    SortExpression="pm_res_name" UniqueName="pm_res_name" FilterControlAltText="Filter pm_res_name column"
                                                    FilterControlWidth="75%" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Wrap="true"
                                                        Width="300px" />
                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="true" Width="300px" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn DataField="last_name" HeaderText="LastName" SortExpression="last_name"
                                                    UniqueName="last_name" FilterControlAltText="Filter last_name column" FilterControlWidth="75%"
                                                    CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false"
                                                        Width="160px" />
                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="true" Width="160px" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn DataField="first_name" HeaderText="FirstName" SortExpression="first_name"
                                                    UniqueName="first_name" FilterControlAltText="Filter first_name column" FilterControlWidth="75%"
                                                    CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false"
                                                        Width="160px" />
                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="true" Width="160px" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn DataField="title" HeaderText="Title" SortExpression="title"
                                                    UniqueName="title" FilterControlAltText="Filter title column" FilterControlWidth="75%"
                                                    CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false"
                                                        Width="150px" />
                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="true" Width="150px" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn DataField="specialty" HeaderText="Speciality" SortExpression="specialty"
                                                    UniqueName="specialty" FilterControlAltText="Filter specialty column" FilterControlWidth="75%"
                                                    CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Wrap="true"
                                                        Width="150px" />
                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="true" Width="150px" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn DataField="npi" HeaderText="NPI" SortExpression="npi" UniqueName="npi"
                                                    FilterControlAltText="Filter npi column" FilterControlWidth="75%" CurrentFilterFunction="StartsWith"
                                                    AutoPostBackOnFilter="true">
                                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Wrap="true"
                                                        Width="100px" />
                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="true" Width="100px" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn DataField="caqh_id" HeaderText="CAQH ID Number" SortExpression="caqh_id"
                                                    UniqueName="caqh_id" FilterControlAltText="Filter caqh_id column" FilterControlWidth="75%"
                                                    CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Wrap="true"
                                                        Width="140px" />
                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="true" Width="140px" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn DataField="caqh_username" HeaderText="CAQH Username" SortExpression=""
                                                    UniqueName="caqh_username" FilterControlAltText="Filter caqh_username column"
                                                    FilterControlWidth="75%" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Wrap="true"
                                                        Width="150px" />
                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="true" Width="150px" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn DataField="caqh_password" HeaderText="CAQH Password" SortExpression=""
                                                    UniqueName="caqh_password" FilterControlAltText="Filter caqh_password column"
                                                    FilterControlWidth="75%" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Wrap="true"
                                                        Width="150px" />
                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="true" Width="150px" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn DataField="caqh_reattestation_date" HeaderText="CAQH Reattestation Date"
                                                    SortExpression="caqh_reattestation_date" UniqueName="caqh_reattestation_date"
                                                    FilterControlAltText="Filter caqh_reattestation_date column" FilterControlWidth="75%"
                                                    CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Wrap="true"
                                                        Width="200px" />
                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="true" Width="200px" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn DataField="status" HeaderText="Status" SortExpression="status"
                                                    UniqueName="status" FilterControlAltText="Filter status column" FilterControlWidth="75%"
                                                    CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Wrap="true"
                                                        Width="200px" />
                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="true" Width="200px" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn DataField="next_reattestation_date" HeaderText="Next Reattestation Date"
                                                    SortExpression="next_reattestation_date" UniqueName="next_reattestation_date"
                                                    FilterControlAltText="Filter next_reattestation_date column" FilterControlWidth="75%"
                                                    CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Wrap="true"
                                                        Width="200px" />
                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="true" Width="200px" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn DataField="notes" HeaderText="Notes" SortExpression="notes"
                                                    UniqueName="notes" FilterControlAltText="Filter notes column" FilterControlWidth="75%"
                                                    CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Wrap="true"
                                                        Width="280px" />
                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="true" Width="280px" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn DataField="added_date" HeaderText="Date Added" SortExpression="added_date"
                                                    UniqueName="added_date" FilterControlAltText="Filter added_date column" FilterControlWidth="75%"
                                                    CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Wrap="true"
                                                        Width="130px" />
                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="true" Width="130px" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn DataField="term_date" HeaderText="Term Added" SortExpression="term_date"
                                                    UniqueName="term_date" FilterControlAltText="Filter term_date column" FilterControlWidth="75%"
                                                    CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Wrap="true"
                                                        Width="130px" />
                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="true" Width="130px" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn DataField="taxonomy" HeaderText="Taxonomy" SortExpression="taxonomy"
                                                    UniqueName="taxonomy" FilterControlAltText="Filter taxonomy column" FilterControlWidth="75%"
                                                    CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Wrap="true"
                                                        Width="150px" />
                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="true" Width="150px" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn DataField="cred_start_date" HeaderText="Credentialing Start Date"
                                                    SortExpression="cred_start_date" UniqueName="cred_start_date" FilterControlAltText="Filter cred_start_date column"
                                                    FilterControlWidth="75%" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Wrap="true"
                                                        Width="170px" />
                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="true" Width="170px" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn DataField="bcbs_tx_ind_prov_id" HeaderText="BCBS TX Individual Provider ID"
                                                    SortExpression="bcbs_tx_ind_prov_id" UniqueName="bcbs_tx_ind_prov_id" FilterControlAltText="Filter bcbs_tx_ind_prov_id column"
                                                    FilterControlWidth="75%" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Wrap="true"
                                                        Width="190px" />
                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="true" Width="179px" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" Text="Delete"
                                                    UniqueName="Delete">
                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" />
                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" />
                                                </telerik:GridButtonColumn>
                                            </Columns>
                                        </MasterTableView>
                                    </telerik:RadGrid>
                                </td>
                            </tr>
                            <tr>
                                <td style="vertical-align: top;">
                                    <telerik:RadGrid ID="rgNetwork" runat="server" AllowSorting="true" AllowFilteringByColumn="true"
                                        Width="100%" GridLines="None">
                                        <ClientSettings>
                                            <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                            <Selecting AllowRowSelect="true" />
                                            <ClientEvents OnCommand="rgNetwork_OnCommand" OnGridCreated="rgNetwork_OnGridCreated" />
                                        </ClientSettings>
                                        <MasterTableView AutoGenerateColumns="false" CommandItemDisplay="Top" AllowMultiColumnSorting="true"
                                            ClientDataKeyNames="prov_carr_cred_info_id,wf_carr_name,network_status,effective_date,term_date,wf_carr_id,wf_carr_name,wf_carr_code">
                                            <NoRecordsTemplate>
                                                No records to display
                                            </NoRecordsTemplate>
                                            <CommandItemTemplate>
                                                <table id="tblCmdItmNetwork" runat="server" width="100%">
                                                    <tr>
                                                        <td style="vertical-align: top; width: 20px;">
                                                            <asp:ImageButton ID="imgAddNetworkGrid" runat="server" ToolTip="Network Credential" ImageUrl="~/Picture/AddRecord.gif"
                                                                OnClientClick="return imgAddNetworkGrid_OnClientClick(this);" />
                                                        </td>
                                                        <td style="white-space: nowrap" valign="top">
                                                            <asp:LinkButton ID="lnkAddNetworkGrid" runat="server" Text="Network Credential" OnClientClick="return imgAddNetworkGrid_OnClientClick(this);"></asp:LinkButton>
                                                        </td>
                                                        <td align="right" style="white-space: nowrap; width: 70px" valign="top">
                                                            <asp:LinkButton ID="lnkNetworkClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                                OnClientClick="return lnkNetworkClearFilter_OnClientClick(this);"></asp:LinkButton>
                                                        </td>
                                                        <td align="right" style="white-space: nowrap; width: 63px" valign="top">
                                                            <asp:LinkButton ID="lnkNetworkShowFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"
                                                                OnClientClick="return lnkNetworkShowFilter_OnClientClick(this);"></asp:LinkButton>
                                                        </td>
                                                        <td align="right" width="20px" style="white-space: nowrap" valign="top">
                                                            <asp:ImageButton ID="imgNetworkRefresh" runat="server" ToolTip="Refresh" ImageUrl="~/Picture/Refresh.png"
                                                                OnClientClick="return imgNetworkRefresh_OnClientClick(this);" />
                                                        </td>
                                                    </tr>
                                                </table>
                                            </CommandItemTemplate>
                                            <Columns>
                                                <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="EdiltClmn">
                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Width="5%" />
                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Width="5%" />
                                                </telerik:GridEditCommandColumn>
                                                <telerik:GridBoundColumn DataField="wf_carr_name" HeaderText="Carreier Name" SortExpression="wf_carr_name"
                                                    UniqueName="wf_carr_name" FilterControlAltText="Filter wf_carr_name column" FilterControlWidth="75%"
                                                    CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" />
                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="true" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn DataField="network_status" HeaderText="Network Status" SortExpression="network_status"
                                                    UniqueName="network_status" FilterControlAltText="Filter network_status column"
                                                    FilterControlWidth="75%" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" />
                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="true" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridDateTimeColumn DataField="effective_date" HeaderText="Effective Date"
                                                    DataFormatString="{0:MM-dd-yyyy}" DataType="System.DateTime" PickerType="none"
                                                    SortExpression="effective_date" FilterDateFormat="MM-dd-yyyy" UniqueName="effective_date"
                                                    AutoPostBackOnFilter="true" FilterControlWidth="87%" AllowFiltering="true" CurrentFilterFunction="EqualTo"
                                                    FilterControlAltText="Filter effective_date column">
                                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" VerticalAlign="Top" Width="170px"
                                                        Wrap="false" />
                                                    <ItemStyle Font-Bold="false" VerticalAlign="Top" Width="170px" HorizontalAlign="Center"
                                                        Wrap="false" />
                                                </telerik:GridDateTimeColumn>
                                                <telerik:GridDateTimeColumn DataField="term_date" HeaderText="Term Date" DataFormatString="{0:MM-dd-yyyy}"
                                                    DataType="System.DateTime" PickerType="none" SortExpression="term_date" FilterDateFormat="MM-dd-yyyy"
                                                    UniqueName="term_date" AutoPostBackOnFilter="true" FilterControlWidth="87%" AllowFiltering="true"
                                                    CurrentFilterFunction="EqualTo" FilterControlAltText="Filter term_date column">
                                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" VerticalAlign="Top" Width="170px"
                                                        Wrap="false" />
                                                    <ItemStyle Font-Bold="false" VerticalAlign="Top" Width="170px" HorizontalAlign="Center"
                                                        Wrap="false" />
                                                </telerik:GridDateTimeColumn>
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
                <tr style="height: 3px">
                </tr>
                <tr>
                    <td>
                        <table runat="server" width="100%" style="table-layout: fixed; border-color: Black"
                            frame="box">
                            <tr>
                                <td style="vertical-align: top;">
                                    <telerik:RadGrid ID="rgTrainer" runat="server" AllowSorting="true" AllowFilteringByColumn="true"
                                        Width="100%" GridLines="None">
                                        <ValidationSettings ValidationGroup="vgTrainer" />
                                        <ClientSettings>
                                            <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                            <Selecting AllowRowSelect="true" />
                                            <ClientEvents OnCommand="rgTrainer_OnCommand" OnGridCreated="rgTrainer_OnGridCreated" />
                                        </ClientSettings>
                                        <MasterTableView AutoGenerateColumns="false" CommandItemDisplay="Top" AllowMultiColumnSorting="true"
                                            ClientDataKeyNames="ath_trainer_id,ath_train_name,ath_tra_cred_info_id,last_name,first_name,title,specialty,npi,softcare_detail_report,added_date">
                                            <NoRecordsTemplate>
                                                No records to display
                                            </NoRecordsTemplate>
                                            <CommandItemTemplate>
                                                <table id="tblCmdItmTrainer" runat="server" width="100%">
                                                    <tr>
                                                        <td style="vertical-align: top; width: 20px;">
                                                            <asp:ImageButton ID="imgAddTrainer" runat="server" ToolTip="Trainer Credential" ImageUrl="~/Picture/AddRecord.gif"
                                                                OnClientClick="return imgAddTrainer_OnClientClick(this);" />
                                                        </td>
                                                        <td style="white-space: nowrap" valign="top">
                                                            <asp:LinkButton ID="lnkAddTrainer" runat="server" Text="Trainer Credential" OnClientClick="return imgAddTrainer_OnClientClick(this);"></asp:LinkButton>
                                                        </td>
                                                        <td align="right" style="white-space: nowrap; width: 70px" valign="top">
                                                            <asp:LinkButton ID="lnkTrainerClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                                OnClientClick="return lnkTrainerClearFilter_OnClientClick(this);"></asp:LinkButton>
                                                        </td>
                                                        <td align="right" style="white-space: nowrap; width: 63px" valign="top">
                                                            <asp:LinkButton ID="lnkTrainerShowFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"
                                                                OnClientClick="return lnkTrainerShowFilter_OnClientClick(this);"></asp:LinkButton>
                                                        </td>
                                                        <td align="right" width="20px" style="white-space: nowrap" valign="top">
                                                            <asp:ImageButton ID="imgTrainerRefresh" runat="server" ToolTip="Refresh" ImageUrl="~/Picture/Refresh.png"
                                                                OnClientClick="return imgTrainerRefresh_OnClientClick(this);" />
                                                        </td>
                                                    </tr>
                                                </table>
                                            </CommandItemTemplate>
                                            <Columns>
                                                <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="EditTrainer">
                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Width="50px" />
                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Width="50px" />
                                                </telerik:GridEditCommandColumn>
                                                <telerik:GridBoundColumn DataField="ath_train_name" HeaderText="Trainer Name" SortExpression="ath_train_name"
                                                    UniqueName="ath_train_name" FilterControlAltText="Filter ath_train_name column"
                                                    FilterControlWidth="75%" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false"
                                                        Width="200px" />
                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="true" Width="200px" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn DataField="last_name" HeaderText="LastName" SortExpression="last_name"
                                                    UniqueName="last_name" FilterControlAltText="Filter last_name column" FilterControlWidth="75%"
                                                    CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false"
                                                        Width="200px" />
                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="true" Width="200px" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn DataField="first_name" HeaderText="FirstName" SortExpression="first_name"
                                                    UniqueName="first_name" FilterControlAltText="Filter first_name column" FilterControlWidth="75%"
                                                    CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false"
                                                        Width="200px" />
                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="true" Width="200px" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn DataField="title" HeaderText="Title" SortExpression="title"
                                                    UniqueName="title" FilterControlAltText="Filter title column" FilterControlWidth="75%"
                                                    CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false"
                                                        Width="150px" />
                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="true" Width="150px" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn DataField="specialty" HeaderText="Speciality" SortExpression="specialty"
                                                    UniqueName="specialty" FilterControlAltText="Filter specialty column" FilterControlWidth="75%"
                                                    CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false"
                                                        Width="250px" />
                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="true" Width="250px" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn DataField="npi" HeaderText="NPI" SortExpression="npi" UniqueName="npi"
                                                    FilterControlAltText="Filter npi column" FilterControlWidth="75%" CurrentFilterFunction="StartsWith"
                                                    AutoPostBackOnFilter="true">
                                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false"
                                                        Width="150px" />
                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="true" Width="150px" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn DataField="softcare_detail_report" HeaderText="SoftCare Detail Report"
                                                    SortExpression="softcare_detail_report" UniqueName="softcare_detail_report" FilterControlAltText="Filter softcare_detail_report column"
                                                    FilterControlWidth="75%" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Wrap="true"
                                                        Width="250px" />
                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="true" Width="250px" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn DataField="added_date" HeaderText="Date Added" SortExpression="added_date"
                                                    UniqueName="added_date" FilterControlAltText="Filter added_date column" FilterControlWidth="75%"
                                                    CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Wrap="true"
                                                        Width="110px" />
                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="true" Width="110px" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" Text="Delete"
                                                    UniqueName="Delete">
                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="40px" />
                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="40px" />
                                                </telerik:GridButtonColumn>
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
                        <asp:HiddenField ID="hfGrpId" runat="server" />
                        <asp:HiddenField ID="hfFacilityId" runat="server" />
                        <asp:HiddenField ID="hfPayerId" runat="server" />
                        <asp:HiddenField ID="hfProviderId" runat="server" />
                        <asp:HiddenField ID="hfAthTraId" runat="server" />
                    </td>
                </tr>
            </table>
        </div>
        <div>
            <UC:ucOnboardVWGrpAttach ID="ucOnboardVWGrpAttach" runat="server" />
            <UC:ucOnboardFacilityInfo ID="ucOnboardFacilityInfo" runat="server" />
            <UC:ucOnboardAthTraInfo ID="ucOnboardAthTraInfo" runat="server" />
            <UC:ucOnboardProviderInfo ID="ucOnboardProviderInfo" runat="server" />
        </div>
    </form>
</body>
</html>
