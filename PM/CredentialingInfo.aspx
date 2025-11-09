<%@ Page Language="VB" AutoEventWireup="false" CodeFile="CredentialingInfo.aspx.vb"
    Inherits="PM_CredentialingInfo" %>
<%@ Register Src="~/Tools/ucSearchGroup.ascx" TagName="ucSearchGroup" TagPrefix="UC" %>
<%@ Register Src="~/Tools/ucGroupForGrid.ascx" TagPrefix="UC" TagName="ucGroupForGrid" %>
<%@ Register Src="~/Tools/ucOnboardVWGrpAttach.ascx" TagName="ucOnboardVWGrpAttach" TagPrefix="UC" %>
<%@ Register Src="~/Tools/ucOnboardHoldClaims.ascx" TagName="ucOnboardHoldClaims"
    TagPrefix="UC" %>
<%@ Register Src="~/Tools/ucOnboardAthTraInfo.ascx" TagName="ucOnboardAthTraInfo"
    TagPrefix="UC" %>
<%@ Register Src="~/Tools/ucOnboardFacilityInfo.ascx" TagName="ucOnboardFacilityInfo"
    TagPrefix="UC" %>
<%@ Register Src="~/Tools/ucOnboardProviderInfo.ascx" TagName="ucOnboardProviderInfo"
    TagPrefix="UC" %>
<%@ Register Src="~/Tools/ucOnboardCredNotes.ascx" TagName="ucCredOnboardCredNotes"
    TagPrefix="UC" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head id="Head1" runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
    <style type="text/css">
        .rgFilterBox 
        {
            text-transform: uppercase;
        }
    </style>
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
                    $telerik.findElement($find("<%= rgProvider.ClientID %>").get_element(), "tdProviderShowAll").style.width = "0px";
                    $telerik.findElement($find("<%= rgProvider.ClientID %>").get_element(), "lnkProviderClearFilter").style.display = "none";
                    $find("<%= rgNetwork.ClientID %>").get_masterTableView().hideFilterItem();
                    $telerik.findElement($find("<%= rgNetwork.ClientID %>").get_element(), "lnkNetworkClearFilter").style.display = "none";
                    $find("<%= rgTrainer.ClientID %>").get_masterTableView().hideFilterItem();
                    $telerik.findElement($find("<%= rgTrainer.ClientID %>").get_element(), "tdTrainerShowAll").style.width = "0px";
                    $telerik.findElement($find("<%= rgTrainer.ClientID %>").get_element(), "lnkTrainerClearFilter").style.display = "none";
                    $find("<%= rgTrainerNetwork.ClientID %>").get_masterTableView().hideFilterItem();
                    $telerik.findElement($find("<%= rgTrainerNetwork.ClientID %>").get_element(), "lnkTrainerNetworkClearFilter").style.display = "none";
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

                function ibGrpAttachment_OnClientClick(sender) {
                    var rgGroup = $find("<%= rgGroup.ClientID %>").get_masterTableView();
                    var rowindex = sender.parentNode.parentNode.rowIndex;
                    $find("<%= rgGroup.ClientID %>").get_masterTableView().selectItem(rowindex - 1);
                    document.getElementById("<%= ucOnboardVWGrpAttach.ClientID %>" + "_hfGrpId").value = $find("<%= rgGroup.ClientID  %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("grp_id");
                    document.getElementById("<%= ucOnboardVWGrpAttach.ClientID %>" + "_hfTaskTxnId").value = "";
                    $find("<%= ucOnboardVWGrpAttach.ClientID %>" + "_rwGrpAttach").set_title("Attached Documents for Group : "+ $find("<%= rgGroup.ClientID  %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("name"));
                    $find("<%= ucOnboardVWGrpAttach.ClientID %>" + "_rwGrpAttach").show();
                    return false;
                }

                function ucSearchGroupResult(GrpNum, GrpID, grpname, context) {
                    document.getElementById("<%= hfGrpId.ClientID %>").value = GrpID;
                    $find("<%= ucGroupForGrid.ClientID %>" + "_rcbGroup").set_value(GrpID);
                    $find("<%= ucGroupForGrid.ClientID %>" + "_rcbGroup").set_text(GrpNum);
                    $find("<%= ucGroupForGrid.ClientID %>" + "_rcbGroup").commitChanges();
                    $find("<%= rtbGrpName.ClientID %>").set_value(context);
                    var rgGroup = $find("<%= rgGroup.ClientID %>").get_masterTableView();
                    var length = rgGroup.get_dataItems().length;
                    for (i = 0; i < length; i++) {
                        var GrpId = rgGroup.get_dataItems()[i].getDataKeyValue("grp_id");
                        if (document.getElementById("<%= hfGrpId.ClientID %>").value == GrpId) {
                            rgGroup.selectItem(rgGroup.get_dataItems()[i].get_element());
                            BindFacility();
                            break;
                        }
                        else {
                            rgGroup.clearSelectedItems();
                            BindEmptyFacility();
                            BindEmptyPayer();
                            BindEmptyProvider();
                            BindEmptyNetwork();
                            BindEmptyTrainer();
                            BindEmptyTrainerNetwork();
                        }
                    }
                }

                function rcbGrp_SelectedIndexChanged(sender, args) {
                    if (sender.get_value() != "") {
                        document.getElementById("<%= hfGrpId.ClientID %>").value = sender.get_value();
                        $find("<%= rtbGrpName.ClientID %>").set_value(args.get_item().get_attributes().getAttribute("name"));
                        var rgGroup = $find("<%= rgGroup.ClientID %>").get_masterTableView();
                        var length = rgGroup.get_dataItems().length;
                        for (i = 0; i < length; i++) {
                            var GrpId = rgGroup.get_dataItems()[i].getDataKeyValue("grp_id");
                            if (document.getElementById("<%= hfGrpId.ClientID %>").value == GrpId) {
                                rgGroup.selectItem(rgGroup.get_dataItems()[i].get_element());
                                BindFacility();
                                BindProvider();
                                BindTrainer();
                                break;
                            }
                            else {
                                rgGroup.clearSelectedItems();
                                BindEmptyFacility();
                                BindEmptyPayer();
                                BindEmptyProvider();
                                BindEmptyNetwork();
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
                    BindEmptyTrainerNetwork();
                    return false;
                }

                function rgGroup_OnGridCreated(sender, args) {
                    var browserWinHeight = document.body.clientHeight;
                    var decidedHt = browserWinHeight - 150;
                    decidedHt = 75;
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
                        if (sender.get_masterTableView().get_selectedItems().length > 0) {
                            scrollArea.scrollTop = sender.get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                        }
                    }
                }

                function rgGroup_OnCommand(sender, args) {
                    args.set_cancel(true);
                    if (args.get_commandName() == "Sort" || args.get_commandName() == "Filter" || args.get_commandName() == "Page" || args.get_commandName() == "PageSize") {
                        BindGroup();
                        return false;
                    }
                }

                function rgGroup_OnRowSelected(sender, args) {
                    document.getElementById("<%= trGrpInfo.ClientID %>").style.display = "none";
                    if (document.getElementById("<%= hfAddWhereRowSel.ClientID%>").value == "true") {
                        allGridRefresh($find("<%= rgFacility.ClientID%>"), "lnkFacilityClearFilter", "lnkFacilityShowFilter", document.getElementById("<%= hfAddWhereFacTin.ClientID%>").value, "tin");
                    }
                    else {
                        BindFacility();
                    }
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
                    PageMethods.GetGroup(rgGroup.get_currentPageIndex().toString(), rgGroup.get_pageSize().toString(), rgGroup.get_sortExpressions().toString(),
                        rgGroup.get_filterExpressions().toList(), GetGroupSuccess, GetGroupFailure);
                    return false;
                }

                function GetGroupSuccess(result) {
                    var rgGroup = $find("<%= rgGroup.ClientID %>").get_masterTableView();
                    if (result.length > 0) {
                        if (result[0].ErrMsg == "SUCCESS") {
                            rgGroup.set_virtualItemCount(result[0].RowCount);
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
                        BindEmptyFacility();
                        BindEmptyPayer();
                        BindEmptyProvider();
                        BindEmptyNetwork();
                        BindEmptyTrainer();
                        BindEmptyTrainerNetwork();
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
                    rgGroup.set_virtualItemCount(0);
                    rgGroup.set_dataSource(new Array());
                    rgGroup.dataBind();
                    rgGroup_OnGridCreated($find("<%= rgGroup.ClientID %>"), '');
                }

                function rgGroup_OnRowDataBound(sender, args) {
                    if (document.getElementById("<%= hfGrpId.ClientID %>").value == args.get_item().get_dataItem().grp_id)
                        sender.get_masterTableView().selectItem(args.get_item().get_element());
                    var Row = sender.get_masterTableView().get_dataItems()[args.get_item().get_itemIndexHierarchical()];
                    var ibGrpAttachment = sender.get_masterTableView().getCellByColumnUniqueName(Row, "ibGrpAttachment");
                    var imgGroupCredNotes = sender.get_masterTableView().getCellByColumnUniqueName(Row, "imgGroupCredNotes");
                    var imgGroupHoldClaims = sender.get_masterTableView().getCellByColumnUniqueName(Row, "imgGroupHoldClaims");
                    if (args.get_dataItem().att_cnt != 0)
                        ibGrpAttachment.style.backgroundColor = "#FFB6C1";
                    else
                        ibGrpAttachment.style.backgroundColor = "";
                    if (args.get_dataItem().Notes_count != 'N')
                        imgGroupCredNotes.style.backgroundColor = "#FFB6C1";
                    else
                        imgGroupCredNotes.style.backgroundColor = "";

                    if (args.get_dataItem().claimholdcnt >= 1) {
                        imgGroupHoldClaims.style.backgroundColor = "#FFB6C1";
                    }
                    else {
                        imgGroupHoldClaims.style.backgroundColor = "";
                    }
                    if (args.get_item().findElement("imgGroupHoldClaims") != null) {
                        args.get_item().findElement("imgGroupHoldClaims").setAttribute("RowIndex", args.get_item().get_itemIndexHierarchical());
                    }
                }

                // Facility

                function imgAddFacility_OnClientClick(sender) {
                    if ($find("<%= rgGroup.ClientID %>").get_masterTableView().get_selectedItems().length == 0) {
                        if (document.getElementById("<%= hfGrpId.ClientID %>").value == "") {
                            alert("Please Select Group");
                            return false;
                        }
                    }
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
                            document.getElementById("<%= ucOnboardFacilityInfo.ClientID %>" + "_hfGroupId").value = document.getElementById("<%= hfGrpId.ClientID %>").value;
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
                    decidedHt = 70;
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
                        if (sender.get_masterTableView().get_selectedItems().length > 0) {
                            scrollArea.scrollTop = sender.get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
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
                        document.getElementById("<%= hfFacilityId.ClientID %>").value = masterTableView.get_selectedItems()[0].getDataKeyValue("hc_cred_info_id");
                        document.getElementById("<%= ucOnboardFacilityInfo.ClientID %>" + "_hfFacilityId").value = masterTableView.get_selectedItems()[0].getDataKeyValue("hc_id");
                        document.getElementById("<%= ucOnboardFacilityInfo.ClientID %>" + "_hfContext").value = "FACILITY";
                        document.getElementById("<%= ucOnboardFacilityInfo.ClientID %>" + "_hfGroupId").value = $find("<%= ucGroupForGrid.ClientID %>" + "_rcbGroup").get_value();
                        document.getElementById("<%= ucOnboardFacilityInfo.ClientID %>" + "_rwFacilityInfo_C_trEFTControls").style.display = "none";
                        <%--$find("<%= ucOnboardFacilityInfo.ClientID %>" + "_rwFacilityInfo_C_rcbHealthCenter").get_element().style.display = "none";
                        $find("<%= ucOnboardFacilityInfo.ClientID %>/*" + "_rwFacilityInfo_C_rtbHealthCenter")._textBoxElement.style.display = "";--%>
                        $find("<%= ucOnboardFacilityInfo.ClientID %>" + "_rwFacilityInfo_C_rtbHealthCenter").set_value(masterTableView.get_selectedItems()[0].getDataKeyValue("hc_name"));
                        document.getElementById("<%= ucOnboardFacilityInfo.ClientID %>" + "_rwFacilityInfo_C_lblMandFacility").style.display = "none";
                        $find("<%= ucOnboardFacilityInfo.ClientID %>" + "_rwFacilityInfo").show();
                        return false;
                    }
                    if (args.get_commandName() == "Delete") {
                        var hc_cred_info_id = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("hc_cred_info_id");
                        var dba_name = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("dba_name");
                        mode = "DELETE";
                        if (confirm("Are you sure you want to delete the Facility - " + dba_name + "?"))
                            PageMethods.FacilitySave(hc_cred_info_id, mode, FacilitySaveSuccess, FacilitySaveFailure);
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
                    if (document.getElementById("<%= hfAddWhereType.ClientID%>").value == "PROVIDER") {
                        $find("<%= rtsCredentialInfo.ClientID%>").findTabByValue("PROVIDER").set_selected(true);
                        if (document.getElementById("<%= hfAddWhereRowSel.ClientID%>").value == "true") {
                            allGridRefresh($find("<%= rgProvider.ClientID%>"), "lnkProviderClearFilter", "lnkProviderShowFilter", document.getElementById("<%= hfAddWhereNPI.ClientID%>").value, "npi");
                            document.getElementById("<%= hfAddWhereRowSel.ClientID%>").value = "false";
                            document.getElementById("<%= hfAddWhereGrpNum.ClientID%>").value = "";
                            document.getElementById("<%= hfAddWhereFacTin.ClientID%>").value = "";
                            document.getElementById("<%= hfAddWhereNPI.ClientID%>").value = "";
                            document.getElementById("<%= hfAddWhereType.ClientID%>").value = "";
                        }
                        else {
                            BindProvider();
                        }
                    }
                    else if (document.getElementById("<%= hfAddWhereType.ClientID%>").value == "TRAINER") {
                        $find("<%= rtsCredentialInfo.ClientID%>").findTabByValue("TRAINER").set_selected(true);
                        if (document.getElementById("<%= hfAddWhereRowSel.ClientID%>").value == "true") {
                            allGridRefresh($find("<%= rgTrainer.ClientID%>"), "lnkTrainerClearFilter", "lnkTrainerShowFilter", document.getElementById("<%= hfAddWhereNPI.ClientID%>").value, "npi");
                            document.getElementById("<%= hfAddWhereRowSel.ClientID%>").value = "false";
                            document.getElementById("<%= hfAddWhereGrpNum.ClientID%>").value = "";
                            document.getElementById("<%= hfAddWhereFacTin.ClientID%>").value = "";
                            document.getElementById("<%= hfAddWhereNPI.ClientID%>").value = "";
                            document.getElementById("<%= hfAddWhereType.ClientID%>").value = "";
                        }
                        else {
                            BindTrainer();
                        }
                    }
                    else {
                        BindProvider();
                        BindTrainer();
                        $find("<%= rtsCredentialInfo.ClientID%>").findTabByValue("PROVIDER").set_selected(true);
                    }
                }

                function rgFacility_OnRowDataBound(sender, args) {
                    var Row = sender.get_masterTableView().get_dataItems()[args.get_item().get_itemIndexHierarchical()];
                    var imgFacilityHoldClaims = sender.get_masterTableView().getCellByColumnUniqueName(Row, "imgFacilityHoldClaims");
                    if (document.getElementById("<%= hfFacilityId.ClientID %>").value == args.get_item().get_dataItem().hc_cred_info_id) {
                        sender.get_masterTableView().selectItem(args.get_item().get_element());
                    }

                    if (args.get_dataItem().cnt >= 1) {
                        imgFacilityHoldClaims.style.backgroundColor = "#FFB6C1";
                    }
                    else {
                        imgFacilityHoldClaims.style.backgroundColor = "";
                    }

                    if (args.get_item().findElement("imgFacilityHoldClaims") != null) {
                        args.get_item().findElement("imgFacilityHoldClaims").setAttribute("RowIndex", args.get_item().get_itemIndexHierarchical());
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
                        BindEmptyProvider();
                        BindEmptyNetwork();
                        BindEmptyTrainer();
                        BindEmptyTrainerNetwork();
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
                    if ($find("<%= rgGroup.ClientID %>").get_masterTableView().get_selectedItems().length == 0) {
                        alert("Please select Group");
                        return false;
                    }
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
                        $find("<%= ucOnboardFacilityInfo.ClientID %>" + "_rwFacilityInfo_C_rtbHealthCenter").set_value($find("<%= rgFacility.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("hc_name"));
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
                        if (sender.get_masterTableView().get_selectedItems().length > 0) {
                            scrollArea.scrollTop = sender.get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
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
                        document.getElementById("<%= hfPayerId.ClientID %>").value = sender.get_masterTableView().get_selectedItems()[0].getDataKeyValue("hc_payer_cred_info_id");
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
                        var hc_name = $find("<%= rgFacility.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("hc_name");
                        mode = "DELETE";
                        if (confirm("Are you sure you want to delete the Payer - " + wf_carr_name + " for Facility - " + hc_name + "?"))
                            PageMethods.PayerSave(hc_payer_cred_info_id, mode, PayerSaveSuccess, PayerSaveFailure);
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
                    if ($find("<%= rgFacility.ClientID %>").get_masterTableView().get_dataItems().length != 0) {
                        var FacilityId = $find("<%= rgFacility.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("hc_cred_info_id");
                        PageMethods.GetPayer(FacilityId, rgPayer.get_sortExpressions().toString(),
                            rgPayer.get_filterExpressions().toList(), GetPayerGridSuccess, GetPayerGridFailure);
                    }
                    else {
                        BindEmptyPayer();
                    }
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

                function rgPayer_OnRowDataBound(sender, args) {
                    if (document.getElementById("<%= hfPayerId.ClientID %>").value == args.get_item().get_dataItem().hc_payer_cred_info_id) {
                        sender.get_masterTableView().selectItem(args.get_item().get_element());
                    }
                }

                // Provider

                function imgAddProvider_OnClientClick(sender) {
                    if ($find("<%= rgGroup.ClientID %>").get_masterTableView().get_selectedItems().length == 0) {
                        alert("Please select Group");
                        return false;
                    }
                    if ($find("<%= rgFacility.ClientID %>").get_masterTableView().get_dataItems().length == 0) {
                        alert("Please select Facility");
                        return false;
                    }
                    var rgGroup = $find("<%= rgGroup.ClientID %>").get_masterTableView();
                    var GrpNum = "";
                    document.getElementById("<%= hfProviderId.ClientID %>").set_value = "";
                    document.getElementById("<%= ucOnboardProviderInfo.ClientID %>" + "_hfHcCredInfoId").value = $find("<%= rgFacility.ClientID  %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("hc_cred_info_id");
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
                    document.getElementById("<%= ucOnboardProviderInfo.ClientID %>" + "_hfHcId").value = $find("<%= rgFacility.ClientID  %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("hc_id");
                    $find("<%= ucOnboardProviderInfo.ClientID %>" + "_rwProviderInfo_C_rtbSchoolContext").set_value($find("<% =rgGroup.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("name"));
                    $find("<%= ucOnboardProviderInfo.ClientID %>" + "_rwProviderInfo_C_rtbFacilityContext").set_value($find("<% =rgFacility.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("dba_name"));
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
                        $telerik.findElement($find("<%= rgProvider.ClientID %>").get_element(), "tdProviderShowAll").style.width = "70px";
                    }
                    else {
                        $find("<%= rgProvider.ClientID%>").get_masterTableView().hideFilterItem();
                        sender.innerHTML = "Show Filter";
                        $telerik.findElement($find("<%= rgProvider.ClientID%>").get_element(), "lnkProviderClearFilter").style.display = "none";
                        $telerik.findElement($find("<%= rgProvider.ClientID %>").get_element(), "tdProviderShowAll").style.width = "0px";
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
                    $telerik.findElement(filterRow[0], "med_licence_number").value = "";
                    $telerik.findElement(filterRow[0], "med_licence_exp_dt").value = "";
                    $telerik.findElement(filterRow[0], "dea_number").value = "";
                    $telerik.findElement(filterRow[0], "dea_exp_dt").value = "";
                    $telerik.findElement(filterRow[0], "csr_licence_number").value = "";
                    $telerik.findElement(filterRow[0], "csr_licence_exp_dt").value = "";
                    $telerik.findControl(filterRow[0], "cbProvDisplayFlag").set_text("All");
                    rgProvider.get_masterTableView().get_filterExpressions().clear();
                    rgProvider.get_masterTableView().clearSelectedItems();
                    BindProvider();
                }

                function imgProviderRefresh_OnClientClick(sender) {
                    BindProvider();
                    return false;
                }

                function cbshowallprovider_OnClick(sender) {
                    BindProvider();
                }

                function rgProvider_OnGridCreated(sender, args) {
                    var browserWinHeight = document.body.clientHeight;
                    var decidedHt = browserWinHeight - 150;
                    decidedHt = 80;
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
                        if (sender.get_masterTableView().get_selectedItems().length > 0) {
                            scrollArea.scrollTop = sender.get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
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
                        document.getElementById("<%= hfProviderId.ClientID %>").value = masterTableView.get_selectedItems()[0].getDataKeyValue("prov_cred_info_id");
                        document.getElementById("<%= hfFacilityId.ClientID %>").value = $find("<%= rgFacility.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("hc_cred_info_id");
                        document.getElementById("<%= ucOnboardProviderInfo.ClientID %>" + "_hfContext").value = "PROVIDER";
                        document.getElementById("<%= ucOnboardProviderInfo.ClientID %>" + "_hfGroupId").value = $find("<%= ucGroupForGrid.ClientID %>" + "_rcbGroup").get_value();
                        document.getElementById("<%= ucOnboardProviderInfo.ClientID %>" + "_rwProviderInfo_C_trNetworkControls").style.display = "none";
                        document.getElementById("<%= ucOnboardProviderInfo.ClientID %>" + "_hfHcId").value = $find("<%= rgFacility.ClientID  %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("hc_id");
                        $find("<%= ucOnboardProviderInfo.ClientID %>" + "_rwProviderInfo").show();
                        return false;
                    }
                    if (args.get_commandName() == "Delete") {
                        var prov_cred_info_id = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("prov_cred_info_id");
                        var pm_res_name = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("pm_res_name");
                        mode = "DELETE";
                        if (confirm("Are you sure you want to delete the Provider - " + pm_res_name + "?"))
                            PageMethods.ProviderSave(prov_cred_info_id, mode, ProviderSaveSuccess, ProviderSaveFailure);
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
                    var hc_cred_info_id = "";
                    $find("<%= ralpSetupCredInfo.ClientID  %>").show("<%= tblSetupCredInfoNew.ClientID %>");
                    var rgProvider = $find("<%= rgProvider.ClientID %>").get_masterTableView();
                    var rgFacility = $find("<%= rgFacility.ClientID %>").get_masterTableView();
                    if (rgFacility.get_dataItems().length != 0) {
                        if (rgFacility.get_selectedItems().length > 0) {
                            hc_cred_info_id = $find("<%= rgFacility.ClientID  %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("hc_cred_info_id");
                            var hc_id = $find("<%= rgFacility.ClientID  %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("hc_id");
                            var display_flag_value = "N";
                            var display_flag = $telerik.findElement($find("<%= rgProvider.ClientID%>").get_element(), "cbshowallprovider");
                            if (display_flag.checked == true)
                                display_flag_value = "Y"
                            PageMethods.GetProvider(hc_cred_info_id, hc_id, display_flag_value, rgProvider.get_sortExpressions().toString(),
                                rgProvider.get_filterExpressions().toList(), GetProviderGridSuccess, GetProviderGridFailure);
                        }
                        else {
                            BindEmptyProvider();
                            BindEmptyNetwork();
                        }
                    }
                    else {
                        BindEmptyProvider();
                        BindEmptyNetwork();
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
                        BindEmptyNetwork();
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
                    $find("<%= ralpSetupCredInfo.ClientID %>").hide("<%= tblSetupCredInfoNew.ClientID %>");
                }

                function rgProvider_OnRowDataBound(sender, args) {                  
                    if (document.getElementById("<%= hfProviderId.ClientID %>").value == args.get_item().get_dataItem().prov_cred_info_id) {
                        sender.get_masterTableView().selectItem(args.get_item().get_element());
                    }
                     var cbProvDisplayFlag = args.get_item().findElement("cbProvDisplayFlag");
                        if (args.get_item().get_dataItem().display_flag == "Y")
                            cbProvDisplayFlag.checked = true;
                        else
                            cbProvDisplayFlag.checked = false;
                    if (document.getElementById("<%= hfView.ClientID %>").value != "View") {                       
                        var ProvEditButton = args.get_item().findElement("EditButton");
                        var ProvDeleteButton = args.get_item().findElement("DeleteProvider");
                        if (args.get_dataItem().display_flag == "N") {
                            ProvEditButton.style.visibility = "hidden";
                            ProvDeleteButton.style.visibility = "hidden";
                        }
                        else {
                            ProvEditButton.style.visibility = "";
                            ProvDeleteButton.style.visibility = "";
                        }
                    }
                }

                // Network 

                function imgAddNetworkGrid_OnClientClick(sender) {
                    if ($find("<%= rgGroup.ClientID %>").get_masterTableView().get_selectedItems().length == 0) {
                        alert("Please select Group");
                        return false;
                    }
                    if ($find("<%= rgFacility.ClientID %>").get_masterTableView().get_dataItems().length == 0) {
                        alert("Please select Facility");
                        return false;
                    }
                    if ($find("<%= rgProvider.ClientID %>").get_masterTableView().get_dataItems().length == 0) {
                        alert("Please select Provider");
                        return false;
                    }
                    if($find("<%= rgProvider.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("display_flag") == "N"){
                        return false;
                    }
                    else {
                        var rgGroup = $find("<%= rgGroup.ClientID %>").get_masterTableView();
                        var GrpNum = "";
                        if (rgGroup.get_selectedItems().length == 0)
                            GrpNum = $find("<%= ucGroupForGrid.ClientID %>" + "_rcbGroup").get_text();
                        else
                            GrpNum = rgGroup.get_selectedItems()[0].get_dataItem(0).grp_num
                        $find("<%= ucOnboardProviderInfo.ClientID %>" + "_rwProviderInfo").set_title("Add Network Credentialing Information for" + GrpNum);
                        document.getElementById("<%= ucOnboardProviderInfo.ClientID %>" + "_hfPmResId").value = $find("<% =rgProvider.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("pm_res_id");
                        document.getElementById("<%= ucOnboardProviderInfo.ClientID %>" + "_hfContext").value = "NETWORK";
                        document.getElementById("<%= ucOnboardProviderInfo.ClientID %>" + "_hfGroupId").value = $find("<%= ucGroupForGrid.ClientID %>" + "_rcbGroup").get_value();
                        document.getElementById("<%= ucOnboardProviderInfo.ClientID %>" + "_hfProvCarrCredInfoId").value = "";
                        document.getElementById("<%= ucOnboardProviderInfo.ClientID %>" + "_hfHcId").value = $find("<%= rgFacility.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("hc_id");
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
                        document.getElementById("<%= hfProviderId.ClientID %>").value = $find("<%= rgProvider.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("prov_cred_info_id");
                        document.getElementById("<%= hfNetworkId.ClientID %>").value = sender.get_masterTableView().get_selectedItems()[0].getDataKeyValue("prov_carr_cred_info_id");
                        document.getElementById("<%= ucOnboardProviderInfo.ClientID %>" + "_hfPmResId").value = $find("<%= rgProvider.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("pm_res_id");
                        document.getElementById("<%= ucOnboardProviderInfo.ClientID %>" + "_hfHcId").value = $find("<%= rgFacility.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("hc_id");
                        document.getElementById("<%= ucOnboardProviderInfo.ClientID %>" + "_hfProvCarrCredInfoId").value = sender.get_masterTableView().get_selectedItems()[0].getDataKeyValue("prov_carr_cred_info_id");
                        $find("<%= ucOnboardProviderInfo.ClientID %>" + "_rwProviderInfo_C_rcbNetwork").disable();
                        $find("<%= ucOnboardProviderInfo.ClientID %>" + "_rwProviderInfo_C_rcbNetwork").set_text(sender.get_masterTableView().get_selectedItems()[0].getDataKeyValue("wf_carr_code"));
                        $find("<%= ucOnboardProviderInfo.ClientID %>" + "_rwProviderInfo_C_rcbNetwork").set_value(sender.get_masterTableView().get_selectedItems()[0].getDataKeyValue("wf_carr_id"));
                        $find("<%= ucOnboardProviderInfo.ClientID %>" + "_rwProviderInfo_C_rtbNetworkStatus").set_value(sender.get_masterTableView().get_selectedItems()[0].getDataKeyValue("network_status"));
                        if (sender.get_masterTableView().get_selectedItems()[0].getDataKeyValue("effective_date") != null)
                            EffDate = new Date(sender.get_masterTableView().get_selectedItems()[0].getDataKeyValue("effective_date"));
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
                        var pm_res_name = $find("<%= rgProvider.ClientID%>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("pm_res_name");
                        mode = "DELETE";
                        if (confirm("Are you sure you want to delete the Network - " + wf_carr_name + " for Provider - " + pm_res_name + "?"))
                            PageMethods.NetworkSave(prov_carr_cred_info_id, mode, NetworkSaveSuccess, NetworkSaveFailure);
                    }
                }

                function rgNetwork_OnRowDataBound(sender, args) {                   
                    if (args.get_item().findElement("imgNetworkCredNotes") != null)
                        args.get_item().findElement("imgNetworkCredNotes").setAttribute("RowIndex", args.get_item().get_itemIndexHierarchical());
                    var Row = sender.get_masterTableView().get_dataItems()[args.get_item().get_itemIndexHierarchical()]
                    var imgNetworkCredNotes = sender.get_masterTableView().getCellByColumnUniqueName(Row, "imgNetworkCredNotes");
                    if (args.get_dataItem().prov_notes_cnt != 'N')
                        imgNetworkCredNotes.style.backgroundColor = "#FFB6C1";
                    else
                        imgNetworkCredNotes.style.backgroundColor = "";
                    if (document.getElementById("<%= hfNetworkId.ClientID %>").value == args.get_item().get_dataItem().prov_carr_cred_info_id) {
                        sender.get_masterTableView().selectItem(args.get_item().get_element());
                    }                   
                    if (document.getElementById("<%= hfView.ClientID %>").value != "View") {
                        var displayFlagNetwork = $find("<%= rgProvider.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("display_flag");
                        var EditButtonNetwork = args.get_item().findElement("EditButton");
                        var DeleteButtonNetwork = args.get_item().findElement("DeleteNetwork");
                        if (displayFlagNetwork == "Y") {
                            EditButtonNetwork.style.visibility = "";
                            DeleteButtonNetwork.style.visibility = "";
                        }
                        else {
                            EditButtonNetwork.style.visibility = "hidden";
                            DeleteButtonNetwork.style.visibility = "hidden";
                        }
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
                    decidedHt = 70;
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
                        if (sender.get_masterTableView().get_selectedItems().length > 0) {
                            scrollArea.scrollTop = sender.get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                        }
                    }
                }

                function rgProvider_OnRowSelected(sender, args) {                       
                    if (document.getElementById("<%= hfView.ClientID %>").value != "View") {
                        var provImgAddNetworkGrid = $telerik.findElement($find("<%= rgNetwork.ClientID%>").get_element(), "imgAddNetworkGrid");
                        var provLnkAddNetworkGrid = $telerik.findElement($find("<%= rgNetwork.ClientID%>").get_element(), "lnkAddNetworkGrid");
                        var displayFlagProv = $find("<%= rgProvider.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("display_flag");
                        if (displayFlagProv == "Y") {
                            provImgAddNetworkGrid.style.display = "";
                            provLnkAddNetworkGrid.style.cursor = "";
                            provLnkAddNetworkGrid.disabled = false;
                        }
                        else {
                            provImgAddNetworkGrid.style.display = "none";
                            provLnkAddNetworkGrid.style.cursor = "default";
                            provLnkAddNetworkGrid.OnClientClick = "";
                            provLnkAddNetworkGrid.disabled = true;
                        }
                    }
                     BindNetwork();           
                }

                function BindNetwork() {                   
                    $find("<%= ralpSetupCredInfo.ClientID  %>").show("<%= tblSetupCredInfoNew.ClientID %>");
                    var rgNetwork = $find("<%= rgNetwork.ClientID %>").get_masterTableView();
                    if ($find("<% =rgProvider.ClientID %>").get_masterTableView().get_dataItems().length != 0) {
                        var ProviderId = $find("<% =rgProvider.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("prov_cred_info_id");
                    }
                    else {
                        BindEmptyProvider();
                        BindEmptyNetwork();
                        return false;
                    }
                    PageMethods.GetNetwork(ProviderId, "", rgNetwork.get_sortExpressions().toString(),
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
                    $find("<%= ralpSetupCredInfo.ClientID %>").hide("<%= tblSetupCredInfoNew.ClientID %>");
                    var rgNetwork = $find("<%= rgNetwork.ClientID %>").get_masterTableView();
                    rgNetwork.clearSelectedItems();
                    rgNetwork.set_dataSource(new Array());
                    rgNetwork.dataBind();
                    rgNetwork_OnGridCreated($find("<%= rgNetwork.ClientID %>"), '');
                }

                // Trainer

                function imgAddTrainer_OnClientClick(sender) {
                    if ($find("<%= rgGroup.ClientID %>").get_masterTableView().get_selectedItems().length == 0) {
                        alert("Please select Group");
                        return false;
                    }
                    if ($find("<%= rgFacility.ClientID %>").get_masterTableView().get_dataItems().length == 0) {
                        alert("Please select Facility");
                        return false;
                    }
                    var rgGroup = $find("<%= rgGroup.ClientID %>").get_masterTableView();
                    var GrpNum = "";
                    document.getElementById("<%= hfAthTraId.ClientID %>").set_value = "";
                    if (rgGroup.get_selectedItems().length == 0)
                        GrpNum = $find("<%= ucGroupForGrid.ClientID %>" + "_rcbGroup").get_text();
                    else
                        GrpNum = rgGroup.get_selectedItems()[0].get_dataItem(0).grp_num
                    $find("<%= ucOnboardAthTraInfo.ClientID %>" + "_rwAthTraInfo").set_title("Add Trainer Credentialing Information for " + GrpNum);
                    document.getElementById("<%= ucOnboardAthTraInfo.ClientID %>" + "_hfHcCredInfoId").value = $find("<%= rgFacility.ClientID  %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("hc_cred_info_id");
                    document.getElementById("<%= ucOnboardAthTraInfo.ClientID %>" + "_hfAthTraId").value = "";
                    if (rgGroup.get_dataItems().length != 0) {
                        if (rgGroup.get_selectedItems().length != 0)
                            document.getElementById("<%= ucOnboardAthTraInfo.ClientID %>" + "_hfGrpId").value = $find("<%= rgGroup.ClientID  %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("grp_id");
                        else
                            document.getElementById("<%= ucOnboardAthTraInfo.ClientID %>" + "_hfGrpId").value = $find("<%= ucGroupForGrid.ClientID %>" + "_rcbGroup").get_value();
                    }
                    else
                        document.getElementById("<%= ucOnboardAthTraInfo.ClientID %>" + "_hfGrpId").value = $find("<%= ucGroupForGrid.ClientID %>" + "_rcbGroup").get_value();
                    document.getElementById("<%= ucOnboardAthTraInfo.ClientID %>" + "_hfHcId").value = $find("<%= rgFacility.ClientID  %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("hc_id");
                    $find("<%= ucOnboardAthTraInfo.ClientID %>" + "_rwAthTraInfo_C_rtbAthSchoolContext").set_value($find("<% =rgGroup.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("name"));
                    $find("<%= ucOnboardAthTraInfo.ClientID %>" + "_rwAthTraInfo_C_rtbAthFacilityContext").set_value($find("<% =rgFacility.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("dba_name"));
                    document.getElementById("<%= ucOnboardAthTraInfo.ClientID %>" + "_hfContext").value = "TRAINER";
                    document.getElementById("<%= ucOnboardAthTraInfo.ClientID %>" + "_hfathBilFlag").value = $find("<%= rgFacility.ClientID  %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("athletic_billing_center_flag");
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
                        $telerik.findElement($find("<%= rgTrainer.ClientID %>").get_element(), "tdTrainerShowAll").style.width = "70px";
                    }
                    else {
                        $find("<%= rgTrainer.ClientID%>").get_masterTableView().hideFilterItem();
                        sender.innerHTML = "Show Filter";
                        $telerik.findElement($find("<%= rgTrainer.ClientID%>").get_element(), "lnkTrainerClearFilter").style.display = "none";
                        $telerik.findElement($find("<%= rgTrainer.ClientID %>").get_element(), "tdTrainerShowAll").style.width = "0px";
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
                    $telerik.findElement(filterRow[0], "expiry_date").value = "";
                    $telerik.findElement(filterRow[0], "licence_number").value = "";
                    $telerik.findElement(filterRow[0], "caqh_id").value = "";
                    $telerik.findElement(filterRow[0], "caqh_username").value = "";
                    $telerik.findElement(filterRow[0], "caqh_password").value = "";
                    $telerik.findElement(filterRow[0], "status").value = "";
                    $telerik.findElement(filterRow[0], "caqh_reattestation_date").value = "";
                    $telerik.findElement(filterRow[0], "next_reattestation_date").value = "";
                    $telerik.findElement(filterRow[0], "term_date").value = "";
                    $telerik.findControl(filterRow[0], "cbTraDisplayFlag").set_text("All");
                    $telerik.findElement(filterRow[0], "notes").value = "";
                    rgTrainer.get_masterTableView().get_filterExpressions().clear();
                    BindTrainer();
                }

                function imgTrainerRefresh_OnClientClick(sender) {
                    BindTrainer();
                    return false;
                }

                function cbshowalltrainer_OnClick(sender) {
                    BindTrainer();
                }

                function rgTrainer_OnCommand(sender, args) {
                    args.set_cancel(true);
                    if (args.get_commandName() == "Sort" || args.get_commandName() == "Filter") {
                        BindTrainer();
                    }
                    if (args.get_commandName() == "Edit") {
                        sender.get_masterTableView().selectItem(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].get_element());
                        $find("<%= ucOnboardAthTraInfo.ClientID %>" + "_rwAthTraInfo").set_title("Edit Credentialing Information for Trainer: " + $find("<% =rgTrainer.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("ath_train_name"));
                        document.getElementById("<%= ucOnboardAthTraInfo.ClientID %>" + "_hfAthTraId").value = $find("<% =rgTrainer.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("ath_trainer_id");
                        document.getElementById("<%= hfAthTraId.ClientID %>").value = sender.get_masterTableView().get_selectedItems()[0].getDataKeyValue("ath_tra_cred_info_id");
                        document.getElementById("<%= hfFacilityId.ClientID %>").value = $find("<%= rgFacility.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("hc_cred_info_id");
                        document.getElementById("<%= ucOnboardAthTraInfo.ClientID %>" + "_hfGrpId").value = $find("<%= ucGroupForGrid.ClientID %>" + "_rcbGroup").get_value();
                        $find("<%= ucOnboardAthTraInfo.ClientID %>" + "_rwAthTraInfo_C_rcbTrainer").disable();
                        $find("<%= ucOnboardAthTraInfo.ClientID %>" + "_rwAthTraInfo_C_rcbTrainer").set_text($find("<% =rgTrainer.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("ath_train_name"));
                        $find("<%= ucOnboardAthTraInfo.ClientID %>" + "_rwAthTraInfo_C_rcbTrainer").set_value($find("<% =rgTrainer.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("ath_trainer_id"));
                        document.getElementById("<%= ucOnboardAthTraInfo.ClientID %>" + "_hfHcId").value = $find("<%= rgFacility.ClientID  %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("hc_id");
                        document.getElementById("<%= ucOnboardAthTraInfo.ClientID %>" + "_hfContext").value = "TRAINER";
                        $find("<%= ucOnboardAthTraInfo.ClientID %>" + "_rwAthTraInfo").show();
                        return false;
                    }

                    if (args.get_commandName() == "Delete") {
                        sender.get_masterTableView().selectItem(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].get_element());
                        var ath_tra_cred_info_id = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("ath_tra_cred_info_id");
                        var ath_train_name = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("ath_train_name");
                        mode = "DELETE";
                        if (confirm("Are you sure you want to delete the Trainer - " + ath_train_name + "?"))
                            PageMethods.TrainerSave(ath_tra_cred_info_id, mode, TrainerSaveSuccess, TrainerSaveFailure);
                    }
                }

                function rgTrainer_OnRowDataBound(sender, args) {
                    if (document.getElementById("<%= hfAthTraId.ClientID %>").value == args.get_item().get_dataItem().ath_tra_cred_info_id) {
                        sender.get_masterTableView().selectItem(args.get_item().get_element());
                    }
                     var cbTraDisplayFlag = args.get_item().findElement("cbTraDisplayFlag");
                        if (args.get_item().get_dataItem().display_flag == "Y")
                            cbTraDisplayFlag.checked = true;
                        else
                            cbTraDisplayFlag.checked = false;
                    if (document.getElementById("<%= hfView.ClientID %>").value != "View") {                       
                        var TraEditButton = args.get_item().findElement("EditButton");
                        var TraDeleteButton = args.get_item().findElement("DeleteTrainer");
                        if (args.get_dataItem().display_flag == "N") {
                            TraEditButton.style.visibility = "hidden";
                            TraDeleteButton.style.visibility = "hidden";
                        }
                        else {
                            TraEditButton.style.visibility = "";
                            TraDeleteButton.style.visibility = "";
                        }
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
                    decidedHt = 250;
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
                        if (sender.get_masterTableView().get_selectedItems().length > 0) {
                            scrollArea.scrollTop = sender.get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                        }
                    }
                }
                function BindTrainer() {                    
                    var hc_cred_info_id = "";
                    var rgTrainer = $find("<%= rgTrainer.ClientID %>").get_masterTableView();
                    var rgFacility = $find("<%= rgFacility.ClientID %>").get_masterTableView();
                    if (rgFacility.get_dataItems().length != 0) {
                        if (rgFacility.get_selectedItems().length > 0) {
                            hc_cred_info_id = $find("<%= rgFacility.ClientID  %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("hc_cred_info_id");
                            $find("<%= ralpSetupCredInfo.ClientID  %>").show("<%= tblSetupCredInfoNew.ClientID %>");
                            var display_flag_value = "N";
                            var display_flag = $telerik.findElement($find("<%= rgTrainer.ClientID%>").get_element(), "cbshowalltrainer");
                            if (display_flag.checked == true)
                                display_flag_value = "Y"
                            PageMethods.GetTrainer(hc_cred_info_id, display_flag_value, rgTrainer.get_sortExpressions().toString(),
                                rgTrainer.get_filterExpressions().toList(), GetTrainerSuccess, GetTrainerFailure);
                        }
                        else {
                            BindEmptyTrainer();
                            BindEmptyTrainerNetwork();
                        }
                    }
                    else {
                        BindEmptyTrainer();
                        BindEmptyTrainerNetwork();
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
                            rgTrainer_OnGridCreated($find("<%= rgTrainer.ClientID %>"), '');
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
                        BindEmptyTrainerNetwork();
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
                    document.getElementById("<%= hfAthTraId.ClientID %>").value = document.getElementById("<%= ucOnboardAthTraInfo.ClientID %>" + "_hfAthTraCredInfoId").value;
                    document.getElementById("<%= hfFacilityId.ClientID %>").value = document.getElementById("<%= ucOnboardAthTraInfo.ClientID %>" + "_hfHcCredInfoId").value;
                    if (document.getElementById("<%= hfGrpId.ClientID %>").value != "") {
                        PageMethods.GetGrpRebind(document.getElementById("<%= hfGrpId.ClientID %>").value, GetGrpRebindSuccess, GetGrpRebindFailure);
                        return false;
                    }
                    BindTrainer();
                }

                function rwFacilityInfo_OnClientClose(sender, args) {
                    document.getElementById("<%= hfFacilityId.ClientID %>").value = document.getElementById("<%= ucOnboardFacilityInfo.ClientID %>" + "_hfHCCredInfoId").value;
                    document.getElementById("<%= hfPayerId.ClientID %>").value = document.getElementById("<%= ucOnboardFacilityInfo.ClientID %>" + "_hfHcPayerCredInfoId").value;
                    if (document.getElementById("<%= hfGrpId.ClientID %>").value != "") {
                        PageMethods.GetGrpRebind(document.getElementById("<%= hfGrpId.ClientID %>").value, GetGrpRebindSuccess, GetGrpRebindFailure);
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
                    document.getElementById("<%= hfProviderId.ClientID %>").value = document.getElementById("<%= ucOnboardProviderInfo.ClientID %>" + "_hfProvCredInfoId").value;
                    document.getElementById("<%= hfNetworkId.ClientID %>").value = document.getElementById("<%= ucOnboardProviderInfo.ClientID %>" + "_hfProvCarrCredInfoId").value;
                    document.getElementById("<%= hfFacilityId.ClientID %>").value = document.getElementById("<%= ucOnboardProviderInfo.ClientID %>" + "_hfHcCredInfoId").value;
                    if (document.getElementById("<%= hfGrpId.ClientID %>").value != "") {
                        PageMethods.GetGrpRebind(document.getElementById("<%= hfGrpId.ClientID %>").value, GetGrpRebindSuccess, GetGrpRebindFailure);
                        return false;
                    }
                    BindProvider();
                }

                function imgCredNotes_OnClientClick(sender, args) {                      
                    var grpName = $find("<%= rgGroup.ClientID  %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("name");
                    var hc_name = $find("<%= rgFacility.ClientID  %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("dba_name");
                   
                    var Context = "", ContextID = "", ActiveFlag="N";
                    if (sender.id.split("_")[3] == "imgNetworkCredNotes") {                         
                        $find("<%= rgNetwork.ClientID  %>").get_masterTableView().clearSelectedItems();
                        var rowindex = sender.parentNode.parentNode.rowIndex;
                        $find("<%= rgNetwork.ClientID %>").get_masterTableView().selectItem(rowindex - 1);
                        Context = "NETWORK";
                        ContextID = $find("<%= rgNetwork.ClientID  %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("prov_carr_cred_info_id");
                        var pm_res_name = $find("<%= rgProvider.ClientID  %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("pm_res_name");
                        var wf_carr_name = $find("<%= rgNetwork.ClientID  %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("wf_carr_name");
                        $find("<%= ucOnboardCredNotes.ClientID %>" + "_rwucNotes_C_rtbCredProvider").set_value(pm_res_name);
                        $find("<%= ucOnboardCredNotes.ClientID %>" + "_rwucNotes_C_rtbNetwork").set_value(wf_carr_name);
                        document.getElementById("<%= ucOnboardCredNotes.ClientID %>" + "_rwucNotes_C_trucCredProvider").style.display = "";
                        document.getElementById("<%= ucOnboardCredNotes.ClientID %>" + "_rwucNotes_C_trucCredNetwork").style.display = "";
                        document.getElementById("<%= ucOnboardCredNotes.ClientID %>" + "_rwucNotes_C_trucCredTrainer").style.display = "none";
                        document.getElementById("<%= hfNetworkId.ClientID %>").value = $find("<%= rgNetwork.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("prov_carr_cred_info_id");
                        $find("<%= ucOnboardCredNotes.ClientID %>" + "_rwucNotes").show();
                        if (document.getElementById("<%= hfView.ClientID %>").value != "View") {
                            var displayFlagProv = $find("<%= rgProvider.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("display_flag");
                            if (displayFlagProv == "Y") {
                                ActiveFlag = "Y";                               
                            }                           
                        }
                    }
                    if (sender.id.split("_")[3] == "imgTrainerCredNotes") {                        
                        $find("<%= rgTrainerNetwork.ClientID  %>").get_masterTableView().clearSelectedItems();
                        var rowindex = sender.parentNode.parentNode.rowIndex;
                        $find("<%= rgTrainerNetwork.ClientID %>").get_masterTableView().selectItem(rowindex - 1);
                        Context = 'TRAINER';
                        ContextID = $find("<%= rgTrainerNetwork.ClientID  %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("prov_carr_cred_info_id");
                        var ath_train_name = $find("<%= rgTrainer.ClientID  %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("ath_train_name");
                        var wf_carr_name = $find("<%= rgTrainerNetwork.ClientID  %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("wf_carr_name");
                        $find("<%= ucOnboardCredNotes.ClientID %>" + "_rwucNotes_C_rtbTrainer").set_value(ath_train_name);
                        $find("<%= ucOnboardCredNotes.ClientID %>" + "_rwucNotes_C_rtbNetwork").set_value(wf_carr_name);
                        document.getElementById("<%= ucOnboardCredNotes.ClientID %>" + "_rwucNotes_C_trucCredProvider").style.display = "none";
                        document.getElementById("<%= ucOnboardCredNotes.ClientID %>" + "_rwucNotes_C_trucCredNetwork").style.display = "";
                        document.getElementById("<%= ucOnboardCredNotes.ClientID %>" + "_rwucNotes_C_trucCredTrainer").style.display = "";
                        document.getElementById("<%= hfAthTraId.ClientID %>").value = $find("<%= rgTrainer.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("ath_tra_cred_info_id");
                        $find("<%= ucOnboardCredNotes.ClientID %>" + "_rwucNotes").show();     
                        if (document.getElementById("<%= hfView.ClientID %>").value != "View") {
                            var displayFlagTra = $find("<%= rgTrainer.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("display_flag");
                            if (displayFlagTra == "Y") {
                                ActiveFlag = "Y";                               
                            }                            
                        }
                    }
                    if (sender.id.split("_")[3] == "imgGroupCredNotes") {
                        $find("<%= rgGroup.ClientID  %>").get_masterTableView().clearSelectedItems();
                        var rowindex = sender.parentNode.parentNode.rowIndex;
                        $find("<%= rgGroup.ClientID %>").get_masterTableView().selectItem(rowindex - 1);
                        Context = 'GROUP';
                        ContextID = $find("<%= rgGroup.ClientID  %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("grp_id");
                        $find("<%= ucOnboardCredNotes.ClientID %>" + "_rwucNotes").set_title("Notes for School: " + $find("<%= rgGroup.ClientID  %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("name"));
                        $find("<%= ucOnboardCredNotes.ClientID %>" + "_rwucNotes").show();
                        BindUCCredNotes(Context, ContextID, ActiveFlag);
                        return false;
                    }                                   
                    $find("<%= ucOnboardCredNotes.ClientID %>" + "_rwucNotes").set_title("Manage Notes");
                    $find("<%= ucOnboardCredNotes.ClientID %>" + "_rwucNotes_C_rtbucCredSchool").set_value($find("<%= rgGroup.ClientID  %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("grp_num"));
                    $find("<%= ucOnboardCredNotes.ClientID %>" + "_rwucNotes_C_rtbucFacility").set_value(hc_name);
                    BindUCCredNotes(Context, ContextID, ActiveFlag);
                    return false;
                }


                function rwCredNotes_OnClientClose(sender, args) {
                    BindNetwork();
                    BindTrainer();
                }

                function rtsCredentialInfo_OnClientTabSelected(sender, args) {
                    var SelTab = sender.get_selectedTab().get_value();
                    if (SelTab == "PROVIDER") {
                        rgProvider_OnGridCreated($find("<%= rgProvider.ClientID %>"), '');
                        BindProvider();
                    }
                    if (SelTab == "TRAINER") {
                        rgTrainer_OnGridCreated($find("<%= rgTrainer.ClientID %>"), '');
                        BindTrainer();
                    }
                    if (SelTab == "PAYER") {
                        rgPayer_OnGridCreated($find("<%= rgTrainer.ClientID %>"), '');
                        BindPayer();
                    }
                }

                function imgGroupHoldClaims_OnClientClick(sender) {
                    var rgGroup = $find("<%= rgGroup.ClientID %>").get_masterTableView();
                    var rowindex = sender.parentNode.parentNode.rowIndex;
                    rgGroup.clearSelectedItems();
                    $find("<%= rgGroup.ClientID %>").get_masterTableView().selectItem(rowindex - 1);
                    document.getElementById("<%= ucOnboardHoldClaims.ClientID %>" + "_hfHoldClaimGrpId").value = $find("<%= rgGroup.ClientID  %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("grp_id");
                    document.getElementById("<%= ucOnboardHoldClaims.ClientID %>" + "_hfHoldHcId").value = "";
                    $find("<%= ucOnboardHoldClaims.ClientID %>" + "_rwHoldClaims").set_title("All Carriers Hold for Group : " + $find("<%= rgGroup.ClientID  %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("name"));
                    $find("<%= ucOnboardHoldClaims.ClientID %>" + "_rwHoldClaims").show();
                    return false;
                }

                function imgFacilityHoldClaims_OnClientClick(sender) {
                    var rgFacility = $find("<%= rgFacility.ClientID %>").get_masterTableView();
                    var applicationName = "";
                    var rowindex = sender.parentNode.parentNode.rowIndex;
                    rgFacility.clearSelectedItems();
                    $find("<%= rgFacility.ClientID %>").get_masterTableView().selectItem(rowindex - 1);
                    document.getElementById("<%= ucOnboardHoldClaims.ClientID %>" + "_hfHoldClaimGrpId").value = $find("<%= rgGroup.ClientID  %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("grp_id");
                    document.getElementById("<%= ucOnboardHoldClaims.ClientID %>" + "_hfHoldHcId").value = $find("<%= rgFacility.ClientID  %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("hc_id");
                    $find("<%= ucOnboardHoldClaims.ClientID %>" + "_rwHoldClaims").set_title("All Carriers Hold for Group : " + $find("<%= rgGroup.ClientID  %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("name") + ' / ' + "Facility : " + $find("<%= rgFacility.ClientID  %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("dba_name"));
                    $find("<%= ucOnboardHoldClaims.ClientID %>" + "_rwHoldClaims").show();
                    return false;
                }

                //Trainer - Network

                function imgAddTrainerNetworkGrid_OnClientClick(sender) {
                    if ($find("<%= rgGroup.ClientID %>").get_masterTableView().get_selectedItems().length == 0) {
                        alert("Please select Group");
                        return false;
                    }
                    if ($find("<%= rgFacility.ClientID %>").get_masterTableView().get_dataItems().length == 0) {
                        alert("Please select Facility");
                        return false;
                    }
                    if ($find("<%= rgTrainer.ClientID %>").get_masterTableView().get_dataItems().length == 0) {
                        alert("Please select Trainer");
                        return false;
                    }
                    if ($find("<%= rgTrainer.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("display_flag") == "N") {
                        return false;
                    }
                    else {
                        var rgGroup = $find("<%= rgGroup.ClientID %>").get_masterTableView();
                        var GrpNum = "";
                        if (rgGroup.get_selectedItems().length == 0)
                            GrpNum = $find("<%= ucGroupForGrid.ClientID %>" + "_rcbGroup").get_text();
                        else
                            GrpNum = rgGroup.get_selectedItems()[0].get_dataItem(0).grp_num;
                        document.getElementById("<%= ucOnboardAthTraInfo.ClientID %>" + "_hfAthTraId").value = $find("<% =rgTrainer.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("ath_trainer_id");
                        document.getElementById("<%= ucOnboardAthTraInfo.ClientID %>" + "_hfContext").value = "NETWORK";
                        document.getElementById("<%= ucOnboardAthTraInfo.ClientID %>" + "_hfGrpId").value = $find("<%= ucGroupForGrid.ClientID %>" + "_rcbGroup").get_value();
                        document.getElementById("<%= ucOnboardAthTraInfo.ClientID %>" + "_hfTraCarrCredInfoId").value = "";
                        document.getElementById("<%= ucOnboardAthTraInfo.ClientID %>" + "_hfHcId").value = $find("<%= rgFacility.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("hc_id");
                        $find("<%= ucOnboardAthTraInfo.ClientID %>" + "_rwAthTraInfo").set_title("Add Network Credentialing Information for " + GrpNum);
                        $find("<%= ucOnboardAthTraInfo.ClientID %>" + "_rwAthTraInfo").show();
                        return false;
                    }
                }

                function lnkTrainerNetworkClearFilter_OnClientClick(sender) {
                    ClearTrainerNetwork();
                    return false;
                }

                function lnkTrainerNetworkShowFilter_OnClientClick(sender) {
                    if (sender.innerHTML == "Show Filter") {
                        $find("<%= rgTrainerNetwork.ClientID%>").get_masterTableView().showFilterItem();
                        sender.innerHTML = "Hide Filter";
                        $telerik.findElement($find("<%= rgTrainerNetwork.ClientID%>").get_element(), "lnkTrainerNetworkClearFilter").style.display = "";
                    }
                    else {
                        $find("<%= rgTrainerNetwork.ClientID%>").get_masterTableView().hideFilterItem();
                        sender.innerHTML = "Show Filter";
                        $telerik.findElement($find("<%= rgTrainerNetwork.ClientID%>").get_element(), "lnkTrainerNetworkClearFilter").style.display = "none";
                        ClearTrainerNetwork();
                    }
                    return false;
                }

                function ClearTrainerNetwork() {
                    var rgTrainerNetwork = $find("<%= rgTrainerNetwork.ClientID %>");
                    var filterRow = $telerik.$(rgTrainerNetwork.get_element()).find(".rgFilterRow");
                    $telerik.findElement(filterRow[0], "wf_carr_name").value = "";
                    $telerik.findElement(filterRow[0], "network_status").value = "";
                    $telerik.findElement(filterRow[0], "effective_date").value = "";
                    $telerik.findElement(filterRow[0], "term_date").value = "";
                    rgTrainerNetwork.get_masterTableView().get_filterExpressions().clear();
                    rgTrainerNetwork.get_masterTableView().clearSelectedItems();
                    BindTrainerNetwork();
                }

                function imgTrainerTrainerNetworkRefresh_OnClientClick(sender) {
                    BindTrainerNetwork();
                    return false;
                }

                function rgTrainerNetwork_OnCommand(sender, args) {
                    args.set_cancel(true);
                    if (args.get_commandName() == "Sort" || args.get_commandName() == "Filter") {
                        BindTrainerNetwork();
                    }
                    if (args.get_commandName() == "Edit") {
                        var EffDate = "", TermDate = "";
                        sender.get_masterTableView().selectItem(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].get_element());
                        document.getElementById("<%= ucOnboardAthTraInfo.ClientID %>" + "_hfContext").value = "NETWORK";
                        document.getElementById("<%= hfAthTraId.ClientID %>").value = $find("<%= rgTrainer.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("ath_tra_cred_info_id");
                        document.getElementById("<%= hfAthNetworkId.ClientID %>").value = sender.get_masterTableView().get_selectedItems()[0].getDataKeyValue("prov_carr_cred_info_id");
                        document.getElementById("<%= ucOnboardAthTraInfo.ClientID %>" + "_hfAthTraId").value = $find("<%= rgTrainer.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("ath_trainer_id");
                        document.getElementById("<%= ucOnboardAthTraInfo.ClientID %>" + "_hfHcId").value = $find("<%= rgFacility.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("hc_id");
                        $find("<%= ucOnboardAthTraInfo.ClientID %>" + "_rwAthTraInfo_C_rcbTrainerNetwork").disable();
                        $find("<%= ucOnboardAthTraInfo.ClientID %>" + "_rwAthTraInfo_C_rcbTrainerNetwork").set_text(sender.get_masterTableView().get_selectedItems()[0].getDataKeyValue("wf_carr_code"));
                        $find("<%= ucOnboardAthTraInfo.ClientID %>" + "_rwAthTraInfo_C_rcbTrainerNetwork").set_value(sender.get_masterTableView().get_selectedItems()[0].getDataKeyValue("wf_carr_id"));
                        document.getElementById("<%= ucOnboardAthTraInfo.ClientID %>" + "_hfTraCarrCredInfoId").value = sender.get_masterTableView().get_selectedItems()[0].getDataKeyValue("prov_carr_cred_info_id");
                        $find("<%= ucOnboardAthTraInfo.ClientID %>" + "_rwAthTraInfo_C_rtbTraNetworkStatus").set_value(sender.get_masterTableView().get_selectedItems()[0].getDataKeyValue("network_status"));
                        if (sender.get_masterTableView().get_selectedItems()[0].getDataKeyValue("effective_date") != null)
                            EffDate = new Date(sender.get_masterTableView().get_selectedItems()[0].getDataKeyValue("effective_date"));
                        if (sender.get_masterTableView().get_selectedItems()[0].getDataKeyValue("term_date") != null)
                            TermDate = new Date(sender.get_masterTableView().get_selectedItems()[0].getDataKeyValue("term_date"));
                        $find("<%= ucOnboardAthTraInfo.ClientID %>" + "_rwAthTraInfo_C_rdpTraEffectivedate").set_selectedDate(EffDate);
                        $find("<%= ucOnboardAthTraInfo.ClientID %>" + "_rwAthTraInfo_C_rdpTraNetTermDate").set_selectedDate(TermDate);
                        $find("<%= ucOnboardAthTraInfo.ClientID %>" + "_rwAthTraInfo").set_title("Edit Credentialing Information for Trainer : " + $find("<%= rgTrainer.ClientID%>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("ath_train_name") + " \ " + " Network : " + sender.get_masterTableView().get_selectedItems()[0].getDataKeyValue("wf_carr_code"));
                        $find("<%= ucOnboardAthTraInfo.ClientID %>" + "_rwAthTraInfo").show();
                        return false;

                    }
                    if (args.get_commandName() == "Delete") {
                        sender.get_masterTableView().selectItem(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].get_element());
                        var prov_carr_cred_info_id = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("prov_carr_cred_info_id");
                        var wf_carr_name = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("wf_carr_name");
                        var ath_train_name = $find("<%= rgTrainer.ClientID%>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("ath_train_name");
                        mode = "DELETE";
                        if (confirm("Are you sure you want to delete the Network - " + wf_carr_name + " for Trainer - " + ath_train_name + "?"))
                            PageMethods.NetworkSave(prov_carr_cred_info_id, mode, TrainerNetworkSaveSuccess, TrainerNetworkSaveFailure);
                    }
                }

                function rgTrainerNetwork_OnRowDataBound(sender, args) {
                    if (args.get_item().findElement("imgTrainerCredNotes") != null)
                        args.get_item().findElement("imgTrainerCredNotes").setAttribute("RowIndex", args.get_item().get_itemIndexHierarchical());
                    var Row = sender.get_masterTableView().get_dataItems()[args.get_item().get_itemIndexHierarchical()]
                    var imgTrainerCredNotes = sender.get_masterTableView().getCellByColumnUniqueName(Row, "imgTrainerCredNotes");
                    if (args.get_dataItem().ath_notes_cnt != 'N')
                        imgTrainerCredNotes.style.backgroundColor = "#FFB6C1";
                    else
                        imgTrainerCredNotes.style.backgroundColor = "";
                    if (document.getElementById("<%= hfAthNetworkId.ClientID %>").value == args.get_item().get_dataItem().prov_carr_cred_info_id) {
                        sender.get_masterTableView().selectItem(args.get_item().get_element());
                    }
                    if (document.getElementById("<%= hfView.ClientID %>").value != "View") {
                        var displayFlagTrainerNetwork = $find("<% =rgTrainer.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("display_flag");
                        var EditButtonTrainerNetwork = args.get_item().findElement("EditButton");
                        var DeleteTrainerNetwork = args.get_item().findElement("DeleteTrainerNetwork");
                        if (displayFlagTrainerNetwork == "Y") {
                            EditButtonTrainerNetwork.style.visibility = "";
                            DeleteTrainerNetwork.style.visibility = "";
                        }
                        else {
                            EditButtonTrainerNetwork.style.visibility = "hidden";
                            DeleteTrainerNetwork.style.visibility = "hidden";
                        }
                    }
                }


                function TrainerNetworkSaveSuccess(result) {
                    if (result.split("|")[0] == "SUCCESS") {
                        $find("<%= ralpSetupCredInfo.ClientID%>").hide("<%= tblSetupCredInfoNew.ClientID%>");
                        if (mode != "DELETE")
                            document.getElementById("<%= hfFacilityId.ClientID %>").value = result.split("|")[1];
                        else {
                            document.getElementById("<%= hfFacilityId.ClientID %>").value = "";
                            BindTrainerNetwork();
                        }
                    }
                    else {
                        $find("<%= ralpSetupCredInfo.ClientID%>").hide("<%= tblSetupCredInfoNew.ClientID%>");
                        alert(result.split("|")[1]);
                    }
                }

                function TrainerNetworkSaveFailure(result) {
                    $find("<%= ralpSetupCredInfo.ClientID%>").hide("<%= tblSetupCredInfoNew.ClientID%>");
                    alert(result.get_message());
                }


                function rgTrainerNetwork_OnGridCreated(sender, args) {
                    var browserWinHeight = document.body.clientHeight;
                    var decidedHt = browserWinHeight - 150;
                    decidedHt = 70;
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
                            $find("<%= rgTrainerNetwork.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                            $find("<%= rgTrainerNetwork.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }
                        else {
                            scrollArea.style.height = decidedHt + "px";
                            $find("<%= rgTrainerNetwork.ClientID %>").GridHeaderDiv.style.marginRight = "17px";
                            $find("<%= rgTrainerNetwork.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }
                        if (sender.get_masterTableView().get_selectedItems().length > 0) {
                            scrollArea.scrollTop = sender.get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                        }
                    }
                }


                function BindTrainerNetwork() {
                    $find("<%= ralpSetupCredInfo.ClientID  %>").show("<%= tblSetupCredInfoNew.ClientID %>");
                    var rgTrainerNetwork = $find("<%= rgTrainerNetwork.ClientID %>").get_masterTableView();
                    if ($find("<% =rgTrainer.ClientID %>").get_masterTableView().get_selectedItems().length != 0) {
                        var TrainerId = $find("<% =rgTrainer.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("ath_tra_cred_info_id");
                    }
                    else {
                        BindEmptyTrainerNetwork();
                        return false;
                    }
                    PageMethods.GetNetwork("", TrainerId, rgTrainerNetwork.get_sortExpressions().toString(),
                        rgTrainerNetwork.get_filterExpressions().toList(), GetTrainerNetworkGridSuccess, GetTrainerNetworkGridFailure);
                    return false;
                }

                function GetTrainerNetworkGridSuccess(result) {
                    var rgTrainerNetwork = $find("<%= rgTrainerNetwork.ClientID %>").get_masterTableView();
                    if (result.length > 0) {
                        if (result[0].ErrMsg == "SUCCESS") {
                            rgTrainerNetwork.set_dataSource(result);
                            rgTrainerNetwork.clearSelectedItems();
                            rgTrainerNetwork.dataBind();
                            rgTrainerNetwork_OnGridCreated($find("<%= rgTrainerNetwork.ClientID %>"), '');
                            if (rgTrainerNetwork.get_selectedItems().length == 0)
                                rgTrainerNetwork.selectItem(rgTrainerNetwork.get_dataItems()[0].get_element());
                        }
                        else {
                            alert(result[0].ErrMsg);
                        }
                    }
                    else {
                        BindEmptyTrainerNetwork();
                        $find("<%= ralpSetupCredInfo.ClientID  %>").hide("<%= tblSetupCredInfoNew.ClientID %>");
                        return false;
                    }
                    $find("<%= ralpSetupCredInfo.ClientID  %>").hide("<%= tblSetupCredInfoNew.ClientID %>");
                }

                function GetTrainerNetworkGridFailure(result) {
                    $find("<%= ralpSetupCredInfo.ClientID %>").hide("<%= tblSetupCredInfoNew.ClientID %>");
                    alert(result.get_message());
                }

                function BindEmptyTrainerNetwork() {
                    $find("<%= ralpSetupCredInfo.ClientID %>").hide("<%= tblSetupCredInfoNew.ClientID %>");
                    var rgTrainerNetwork = $find("<%= rgTrainerNetwork.ClientID %>").get_masterTableView();
                    rgTrainerNetwork.clearSelectedItems();
                    rgTrainerNetwork.set_dataSource(new Array());
                    rgTrainerNetwork.dataBind();
                    rgTrainerNetwork_OnGridCreated($find("<%= rgNetwork.ClientID %>"), '');
                }

                function rgTrainer_OnRowSelected(sender, args) {
                    if (document.getElementById("<%= hfView.ClientID %>").value != "View") {                       
                        var displayFlagTra = $find("<% =rgTrainer.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("display_flag");
                        var traImgAddTrainerNetworkGrid = $telerik.findElement($find("<%= rgTrainerNetwork.ClientID%>").get_element(), "imgAddTrainerNetworkGrid");
                        var tralnkAddTrainerNetworkGrid = $telerik.findElement($find("<%= rgTrainerNetwork.ClientID%>").get_element(), "lnkAddTrainerNetworkGrid");
                        if (displayFlagTra == "Y") {
                            traImgAddTrainerNetworkGrid.style.display = "";
                            tralnkAddTrainerNetworkGrid.style.cursor = "";
                            tralnkAddTrainerNetworkGrid.disabled = false;
                        }
                        else {
                            traImgAddTrainerNetworkGrid.style.display = "none";
                            tralnkAddTrainerNetworkGrid.style.cursor = "default";
                            tralnkAddTrainerNetworkGrid.OnClientClick = "";
                            tralnkAddTrainerNetworkGrid.disabled = true;
                        }
                    }
                    BindTrainerNetwork();
                }

                function imgTrainerNetworkRefresh_OnClientClick(sender) {
                    BindTrainerNetwork();
                    return false;
                }

                function rbtnFindProvider_OnClientClicked(sender, args) {
                    $find("<%=rwFindProvider.ClientID%>").show();
                    $find("<%= rwFindProvider.ClientID %>").set_title("Find Provider/Trainer");                    
                    BindEmptyFindProvider();
                    ClearFindProvider();
                }

                function rgFindProvider_OnGridCreated(sender, args) {
                    if ($find("<%= rgFindProvider.ClientID %>") != null) {
                        var scrollArea = sender.GridDataDiv;
                        var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                        var decideHeight = 280;
                        if (decideHeight > dataHeight)
                            scrollArea.style.height = dataHeight + 17 + "px";
                        else
                            scrollArea.style.height = decideHeight + "px";
                    }
                }

                function rgFindProvider_OnCommand(sender, args) {
                    args.set_cancel(true);
                    if (args.get_commandName() == "Sort" || args.get_commandName() == "Filter" || args.get_commandName() == "Page" || args.get_commandName() == "PageSize") {
                        BindFindProvider();
                        return false;
                    }
                }

                function imgFindProviderRefresh_OnClientClick(sender, agrs) {
                    if ($find("<%= rgFindProvider.ClientID %>").get_masterTableView().get_dataItems() == 0) {
                        BindEmptyFindProvider();
                        return false;
                    }
                    else {
                        BindFindProvider();
                        return false;
                    }
                }

                function lnkFindProviderClearFilter_OnClientClick(sender) {
                    if ($find("<%= rgFindProvider.ClientID %>").get_masterTableView().get_dataItems() == 0) {
                        BindEmptyFindProvider();
                        return false;
                    }
                    else {
                        ClearFindProvider();
                        BindFindProvider();
                        return false;
                    }
                }

                function ClearFindProvider() {
                    var rgFindProvider = $find("<%= rgFindProvider.ClientID%>");
                    var filterRow = $telerik.$(rgFindProvider.get_element()).find(".rgFilterRow");
                    $telerik.findElement(filterRow[0], "type").value = "";
                    $telerik.findElement(filterRow[0], "last_name").value = "";
                    $telerik.findElement(filterRow[0], "first_name").value = "";
                    $telerik.findElement(filterRow[0], "npi").value = "";
                    $telerik.findElement(filterRow[0], "facility_name").value = "";
                    $telerik.findElement(filterRow[0], "tin").value = "";
                    $telerik.findElement(filterRow[0], "grp_num").value = "";
                    $telerik.findElement(filterRow[0], "grp_name").value = "";
                    rgFindProvider.get_masterTableView().get_filterExpressions().clear();
                    return false;
                }

                function BindFindProvider() {
                   $find("<%= ralpSetupCredInfo.ClientID  %>").show("<%= tblFindProvider.ClientID %>");
                     var rgFindProvider = $find("<%= rgFindProvider.ClientID %>").get_masterTableView();
                    PageMethods.GetFindProvider(rgFindProvider.get_currentPageIndex().toString(), rgFindProvider.get_pageSize().toString(), rgFindProvider.get_sortExpressions().toString(), rgFindProvider.get_filterExpressions().toList(), GetFindProviderSuccess, GetFindProviderFailure);
                    return false;
                }

                function GetFindProviderSuccess(result) {
                    var rgFindProvider = $find("<%= rgFindProvider.ClientID %>").get_masterTableView();
                    if (result.length > 0) {
                        if (result[0].ErrMsg == "SUCCESS") {
                            rgFindProvider.set_virtualItemCount(result[0].RowCount);
                            rgFindProvider.set_dataSource(result);
                            rgFindProvider.clearSelectedItems();
                            rgFindProvider.dataBind();
                            rgFindProvider_OnGridCreated($find("<%= rgFindProvider.ClientID %>"), '');                            
                        }
                        else {
                            $find("<%= ralpSetupCredInfo.ClientID %>").hide("<%= tblFindProvider.ClientID %>");
                            alert(result[0].ErrMsg);
                        }
                    }
                    else {
                        BindEmptyFindProvider();
                        $find("<%= ralpSetupCredInfo.ClientID %>").hide("<%= tblFindProvider.ClientID %>");
                        return false;
                    }
                    $find("<%= ralpSetupCredInfo.ClientID %>").hide("<%= tblFindProvider.ClientID %>"); 
                    $find("<%= rwFindProvider.ClientID %>").set_height(document.getElementById("<%= tblFindProvider.ClientID %>").clientHeight + 60);
                }

                function GetFindProviderFailure(result) {
                    $find("<%= ralpSetupCredInfo.ClientID %>").hide("<%= tblFindProvider.ClientID %>");
                    alert(result.get_message());
                }

                function rgFindProvider_OnRowSelected(sender, args) {
                    var rgFindProvider = $find("<%= rgFindProvider.ClientID %>").get_masterTableView();
                    document.getElementById("<%= hfAddWhereGrpNum.ClientID%>").value = rgFindProvider.get_selectedItems()[0].getDataKeyValue("grp_num");
                    document.getElementById("<%= hfAddWhereFacTin.ClientID%>").value = rgFindProvider.get_selectedItems()[0].getDataKeyValue("tin");
                    document.getElementById("<%= hfAddWhereNPI.ClientID%>").value = rgFindProvider.get_selectedItems()[0].getDataKeyValue("npi");
                    document.getElementById("<%= hfAddWhereType.ClientID%>").value = rgFindProvider.get_selectedItems()[0].getDataKeyValue("type");
                    document.getElementById("<%= hfAddWhereRowSel.ClientID%>").value = "true";
                    $find("<%= rwFindProvider.ClientID%>").close();                    
                    allGridRefresh($find("<%= rgGroup.ClientID%>"), "lnkGroupClearFilter", "lnkGroupShowFilter", document.getElementById("<%= hfAddWhereGrpNum.ClientID%>").value, "grp_num");                    
                }

                function BindEmptyFindProvider() {
                    var rgFindProvider = $find("<%= rgFindProvider.ClientID %>").get_masterTableView();
                    rgFindProvider.clearSelectedItems();
                    rgFindProvider.set_virtualItemCount(0);
                    rgFindProvider.set_dataSource(new Array());
                    rgFindProvider.dataBind();
                    $find("<%= rwFindProvider.ClientID %>").set_height(230);
                    rgFindProvider_OnGridCreated($find("<%= rgFindProvider.ClientID %>"), '');
                    $find("<%= ralpSetupCredInfo.ClientID %>").hide("<%= tblFindProvider.ClientID %>");

                } 

                function allGridRefresh(gridName, clearfilter, showfilter, filtertext, filtercolumn) {                    
                    gridName.get_masterTableView().showFilterItem();
                    $telerik.findElement(gridName.get_element(), clearfilter).style.display = "";
                    $telerik.findElement(gridName.get_element(), showfilter).innerHTML = "Hide Filter";
                    var filterRow = $telerik.$(gridName.get_element()).find(".rgFilterRow");
                    $telerik.findElement(filterRow[0], filtercolumn).value = filtertext;
                    var masterTable = gridName.get_masterTableView();
                    masterTable.filter(filtercolumn, filtertext, Telerik.Web.UI.GridFilterFunction.StartsWith, true);
                }
                     </script>
        </telerik:RadScriptBlock>
        <div>            
            <table id="tblSetupCredInfoNew" runat="server" width="100%" style="table-layout: fixed;">
                <tr>
                    <td style="vertical-align: top;">
                        <telerik:RadButton ID="rbtnFindProvider" runat="server" Text="Find Provider/Trainer" Width="120px" OnClientClicked="rbtnFindProvider_OnClientClicked" AutoPostBack="false"></telerik:RadButton>
                    </td>
                </tr>

                <tr id="trGrpInfo" runat="server">
                    <td style="vertical-align: top;">
                        <table>
                            <tr>
                                <td style="vertical-align: top;">
                                    <asp:ImageButton ID="ibFind" runat="server" Height="20px" Width="20px" ImageUrl="~/Picture/FindImage.jpg"
                                        ToolTip="Search Groups" OnClientClick="return ibFind_OnClientClick(this);" />
                                </td>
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
                            GridLines="None" AllowSorting="true" Width="100%" PageSize="50" AllowPaging="true" PagerStyle-AlwaysVisible="true">
                            <ClientSettings>
                                <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                <Selecting AllowRowSelect="true" />
                                <ClientEvents OnGridCreated="rgGroup_OnGridCreated" OnCommand="rgGroup_OnCommand"
                                    OnRowSelected="rgGroup_OnRowSelected" OnRowDataBound="rgGroup_OnRowDataBound"/>
                            </ClientSettings>
                            <MasterTableView AutoGenerateColumns="false" AllowMultiColumnSorting="true" CommandItemDisplay="Top"
                                ClientDataKeyNames="grp_id,name,att_cnt, grp_num, claimholdcnt">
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
                                        <HeaderStyle VerticalAlign="Top" Wrap="false" Width="20px"></HeaderStyle>
                                        <ItemStyle HorizontalAlign="Center" Wrap="false" Width="20px" VerticalAlign="Top" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn HeaderText="" ItemStyle-VerticalAlign="Top" Display="true"
                                        AllowFiltering="false" AllowSorting="false" UniqueName="imgGroupCredNotes">
                                        <ItemTemplate>
                                            <asp:ImageButton ID="imgGroupCredNotes" Style="vertical-align: top" runat="server" ImageUrl="~/Picture/Notes.png" Width="18px"
                                                ToolTip="Notes" Height="18px" OnClientClick="return imgCredNotes_OnClientClick(this);" />
                                        </ItemTemplate>
                                        <HeaderStyle Width="20px" HorizontalAlign="Center"></HeaderStyle>
                                        <ItemStyle Width="20px" HorizontalAlign="Center" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn HeaderText="" ItemStyle-VerticalAlign="Top" Display="true"
                                        AllowFiltering="false" AllowSorting="false" UniqueName="imgGroupHoldClaims">
                                        <ItemTemplate>
                                            <asp:ImageButton ID="imgGroupHoldClaims" Style="vertical-align: top" runat="server" ImageUrl="~/Picture/ClaimHold.png" Width="20px"
                                                ToolTip="All Carrier Holds" Height="20px" OnClientClick="return imgGroupHoldClaims_OnClientClick(this);" />
                                        </ItemTemplate>
                                        <HeaderStyle Width="15px" HorizontalAlign="Center"></HeaderStyle>
                                        <ItemStyle Width="15px" HorizontalAlign="Center" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridBoundColumn DataField="grp_num" FilterControlAltText="Filter grp_num column"
                                        FilterControlWidth="75%" CurrentFilterFunction="Contains" HeaderText="Group Num"
                                        SortExpression="grp_num" UniqueName="grp_num" AutoPostBackOnFilter="true">
                                        <HeaderStyle Width="145px" Font-Bold="true" HorizontalAlign="Center" VerticalAlign="top"
                                            Wrap="False" />
                                        <ItemStyle Width="145px" HorizontalAlign="Left" VerticalAlign="top" Wrap="False" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn DataField="name" FilterControlAltText="Filter name column"
                                        FilterControlWidth="75%" CurrentFilterFunction="Contains" HeaderText="Name"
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
                    <td style="vertical-align: top;">
                        <telerik:RadGrid ID="rgFacility" runat="server" AllowSorting="true" AllowFilteringByColumn="true"
                            Width="100%" PageSize="20" GridLines="None">
                            <ValidationSettings ValidationGroup="vgFacility" />
                            <ClientSettings>
                                <Scrolling AllowScroll="true" UseStaticHeaders="true" FrozenColumnsCount="5" />
                                <Selecting AllowRowSelect="true" />
                                <ClientEvents OnCommand="rgFacility_OnCommand" OnGridCreated="rgFacility_OnGridCreated"
                                    OnRowSelected="rgFacility_OnRowSelected" OnRowDataBound="rgFacility_OnRowDataBound" />
                            </ClientSettings>
                            <MasterTableView AutoGenerateColumns="false" CommandItemDisplay="Top" AllowMultiColumnSorting="true" PageSize="20"
                                ClientDataKeyNames="hc_cred_info_id,dba_name,hc_name,enrollhub_username,enrollhub_password,tin,npi,county,practice_location,remit_address,GrpRecordID,hc_id, cnt,
                                              counseling_center_flag, athletic_billing_center_flag">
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
                                    <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="EditFacility">
                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Width="50px" />
                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Width="50px" />
                                    </telerik:GridEditCommandColumn>
                                    <telerik:GridTemplateColumn HeaderText="" ItemStyle-VerticalAlign="Top" Display="true"
                                        AllowFiltering="false" AllowSorting="false" UniqueName="imgFacilityHoldClaims">
                                        <ItemTemplate>
                                            <asp:ImageButton ID="imgFacilityHoldClaims" Style="vertical-align: top" runat="server" ImageUrl="~/Picture/ClaimHold.png" Width="20px"
                                                ToolTip="All Carrier Holds" Height="20px" OnClientClick="return imgFacilityHoldClaims_OnClientClick(this);" />
                                        </ItemTemplate>
                                        <HeaderStyle Width="50px" HorizontalAlign="Center"></HeaderStyle>
                                        <ItemStyle Width="50px" HorizontalAlign="Center" />
                                    </telerik:GridTemplateColumn>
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
                                        UniqueName="DeleteFacility">
                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" />
                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" />
                                    </telerik:GridButtonColumn>
                                </Columns>
                            </MasterTableView>
                        </telerik:RadGrid>
                    </td>
                </tr>
                <tr>
                    <td valign="top">
                        <telerik:RadTabStrip ID="rtsCredentialInfo" runat="server" MultiPageID="rmpCredentialInfo"
                            OnClientTabSelected="rtsCredentialInfo_OnClientTabSelected" SelectedIndex="0">
                            <Tabs>
                                <telerik:RadTab Text="Provider" Value="PROVIDER" PageViewID="rpvProvider">
                                </telerik:RadTab>
                                <telerik:RadTab Text="Trainer" Value="TRAINER" PageViewID="rpvTrainer">
                                </telerik:RadTab>
                                <telerik:RadTab Text="Payer" Value="PAYER" PageViewID="rpvPayer">
                                </telerik:RadTab>
                            </Tabs>
                        </telerik:RadTabStrip>
                    </td>
                </tr>
                <tr>
                    <td>
                        <telerik:RadMultiPage ID="rmpCredentialInfo" runat="server" SelectedIndex="0">
                            <telerik:RadPageView ID="rpvProvider" runat="server" Width="100%">
                                <table runat="server" width="100%" style="table-layout: fixed; border-color: Black"
                                    frame="box">
                                    <tr>
                                        <td style="vertical-align: top;">
                                            <telerik:RadGrid ID="rgProvider" runat="server" AllowSorting="true" AllowFilteringByColumn="true"
                                                Width="100%" GridLines="None">
                                                <ClientSettings>
                                                    <Scrolling AllowScroll="true" UseStaticHeaders="true" FrozenColumnsCount="4" />
                                                    <Selecting AllowRowSelect="true" />
                                                    <ClientEvents OnCommand="rgProvider_OnCommand" OnGridCreated="rgProvider_OnGridCreated"
                                                        OnRowSelected="rgProvider_OnRowSelected" OnRowDataBound="rgProvider_OnRowDataBound" />
                                                </ClientSettings>
                                                <MasterTableView AutoGenerateColumns="false" CommandItemDisplay="Top" AllowMultiColumnSorting="true"
                                                    ClientDataKeyNames="prov_cred_info_id,pm_res_name,pm_res_id,display_flag">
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
                                                                <td align="right" style="white-space: nowrap;">
                                                                    <asp:CheckBox ID="cbshowallprovider" runat="server" Checked="false" valign="top" OnClick="return cbshowallprovider_OnClick(this);" />
                                                                </td>
                                                                <td align="left" width="40px"  style="white-space:nowrap;">
                                                                    <asp:Label ID="lblShowAll" runat="server" Text="Show All"></asp:Label>
                                                                </td>
                                                                <td ID="tdProviderShowAll" runat="server" align="right" style="white-space: nowrap;" valign="top">                                                               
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
                                                        <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="EditProvider">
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
                                                        <telerik:GridBoundColumn DataField="last_name" HeaderText="Last Name" SortExpression="last_name"
                                                            UniqueName="last_name" FilterControlAltText="Filter last_name column" FilterControlWidth="75%"
                                                            CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false"
                                                                Width="160px" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="true" Width="160px" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="first_name" HeaderText="First Name" SortExpression="first_name"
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
                                                        <telerik:GridBoundColumn DataField="caqh_reattestation_date" HeaderText="CAQH</br> Reattestation Date"
                                                            SortExpression="caqh_reattestation_date" UniqueName="caqh_reattestation_date"
                                                            FilterControlAltText="Filter caqh_reattestation_date column" FilterControlWidth="75%"
                                                            CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Wrap="true"
                                                                Width="150px" />
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="true" Width="150px" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="status" HeaderText="Status" SortExpression="status"
                                                            UniqueName="status" FilterControlAltText="Filter status column" FilterControlWidth="75%"
                                                            CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Wrap="true"
                                                                Width="200px" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="true" Width="200px" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="next_reattestation_date" HeaderText="Next</br> Reattestation Date"
                                                            SortExpression="next_reattestation_date" UniqueName="next_reattestation_date"
                                                            FilterControlAltText="Filter next_reattestation_date column" FilterControlWidth="75%"
                                                            CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Wrap="true"
                                                                Width="150px" />
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="true" Width="150px" />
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
                                                                Width="120px" />
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="true" Width="120px" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="term_date" HeaderText="Term Date" SortExpression="term_date"
                                                            UniqueName="term_date" FilterControlAltText="Filter term_date column" FilterControlWidth="75%"
                                                            CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Wrap="true"
                                                                Width="120px" />
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="true" Width="120px" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="taxonomy" HeaderText="Taxonomy" SortExpression="taxonomy"
                                                            UniqueName="taxonomy" FilterControlAltText="Filter taxonomy column" FilterControlWidth="75%"
                                                            CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Wrap="true"
                                                                Width="150px" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="true" Width="150px" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="cred_start_date" HeaderText="Credentialing </br>Start Date"
                                                            SortExpression="cred_start_date" UniqueName="cred_start_date" FilterControlAltText="Filter cred_start_date column"
                                                            FilterControlWidth="75%" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Wrap="true"
                                                                Width="120px" />
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="true" Width="120px" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="bcbs_tx_ind_prov_id" HeaderText="BCBS TX Individual </br> Provider ID"
                                                            SortExpression="bcbs_tx_ind_prov_id" UniqueName="bcbs_tx_ind_prov_id" FilterControlAltText="Filter bcbs_tx_ind_prov_id column"
                                                            FilterControlWidth="75%" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Wrap="true"
                                                                Width="190px" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="true" Width="179px" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="med_licence_number" HeaderText="Medical Licence #"
                                                            SortExpression="med_licence_number" UniqueName="med_licence_number" FilterControlAltText="Filter med_licence_number column"
                                                            FilterControlWidth="75%" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Wrap="true"
                                                                Width="200px" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="true" Width="200px" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="med_licence_exp_dt" HeaderText="Medical Licence </br> Exp Date"
                                                            SortExpression="med_licence_exp_dt" UniqueName="med_licence_exp_dt" FilterControlAltText="Filter med_licence_exp_dt column"
                                                            FilterControlWidth="75%" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Wrap="true"
                                                                Width="120px" />
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="true" Width="120px" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="dea_number" HeaderText="DEA #"
                                                            SortExpression="dea_number" UniqueName="dea_number" FilterControlAltText="Filter dea_number column"
                                                            FilterControlWidth="75%" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Wrap="true"
                                                                Width="200px" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="true" Width="200px" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="dea_exp_dt" HeaderText="DEA</br> Exp Date"
                                                            SortExpression="dea_exp_dt" UniqueName="dea_exp_dt" FilterControlAltText="Filter  dea_exp_dt column"
                                                            FilterControlWidth="75%" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Wrap="true"
                                                                Width="120px" />
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="true" Width="120px" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="csr_licence_number" HeaderText="CSR Licence #"
                                                            SortExpression="csr_licence_number" UniqueName="csr_licence_number" FilterControlAltText="Filter csr_licence_number column"
                                                            FilterControlWidth="75%" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Wrap="true"
                                                                Width="200px" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="true" Width="200px" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="csr_licence_exp_dt" HeaderText="CSR Licence</br> Exp Date"
                                                            SortExpression="csr_licence_exp_dt" UniqueName="csr_licence_exp_dt" FilterControlAltText="Filter csr_licence_exp_dt column"
                                                            FilterControlWidth="75%" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Wrap="true"
                                                                Width="120px" />
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="true" Width="120px" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridTemplateColumn DataField="display_flag" HeaderText="Active?" AutoPostBackOnFilter="true"
                                                            SortExpression="display_flag" FilterControlAltText="Filter display_flag column"
                                                            UniqueName="display_flag" FilterControlWidth="125%">
                                                            <ItemTemplate>
                                                                <asp:CheckBox ID="cbProvDisplayFlag" runat="server" Enabled="false"/>
                                                            </ItemTemplate>
                                                            <FilterTemplate>
                                                                <telerik:RadComboBox ID="rcbProvDisplayFlag" runat="server" Width="100%" SelectedValue='<%# TryCast(Container, GridItem).OwnerTableView.GetColumn("display_flag").CurrentFilterValue %>'
                                                                    OnClientSelectedIndexChanged="rcbProvDisplayFlag_OnClientSelectedIndexChanged" Filter="StartsWith"
                                                                    OnClientKeyPressing="OnClientKeyPressing" MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true">
                                                                    <Items>
                                                                        <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                                        <telerik:RadComboBoxItem runat="server" Text="Yes " Value="Y" />
                                                                        <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                                                    </Items>
                                                                </telerik:RadComboBox>
                                                                <telerik:RadScriptBlock ID="rsbDisplayFlag" runat="server">
                                                                    <script type="text/javascript">
                                                                        function rcbProvDisplayFlag_OnClientSelectedIndexChanged(sender, args) {                                                                           
                                                                            var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                            if (args.get_item().get_value() == "All")
                                                                                tableView.filter("display_flag", args.get_item().get_value(), "NoFilter");
                                                                            else
                                                                                tableView.filter("display_flag", args.get_item().get_value(), "EqualTo");
                                                                        }
                                                                    </script>
                                                                </telerik:RadScriptBlock>
                                                            </FilterTemplate>
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Width="100px"
                                                                Font-Bold="true" />
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Width="100px" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" Text="Delete"
                                                            UniqueName="DeleteProvider">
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
                                                Width="100%" GridLines="None" PageSize="50">
                                                <ClientSettings>
                                                    <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                                    <Selecting AllowRowSelect="true" />
                                                    <ClientEvents OnCommand="rgNetwork_OnCommand" OnGridCreated="rgNetwork_OnGridCreated" OnRowDataBound="rgNetwork_OnRowDataBound" />
                                                </ClientSettings>
                                                <MasterTableView AutoGenerateColumns="false" CommandItemDisplay="Top" AllowMultiColumnSorting="true" PageSize="50"
                                                    ClientDataKeyNames="prov_carr_cred_info_id,wf_carr_name,network_status,effective_date,term_date,wf_carr_id,wf_carr_name,wf_carr_code, prov_notes_cnt,pm_res_name">
                                                    <NoRecordsTemplate>
                                                        No records to display
                                                    </NoRecordsTemplate>
                                                    <CommandItemTemplate>
                                                        <table id="tblCmdItmNetwork" runat="server" width="100%">
                                                            <tr>
                                                                <td style="vertical-align: top; width: 20px;">
                                                                    <asp:ImageButton ID="imgAddNetworkGrid" runat="server" ToolTip="Provider Network Credential" ImageUrl="~/Picture/AddRecord.gif"
                                                                        OnClientClick="return imgAddNetworkGrid_OnClientClick(this);" />
                                                                </td>
                                                                <td style="white-space: nowrap" valign="top">
                                                                    <asp:LinkButton ID="lnkAddNetworkGrid" runat="server" Text="Provider Network Credential" OnClientClick="return imgAddNetworkGrid_OnClientClick(this);"></asp:LinkButton>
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
                                                        <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="EditNetwork">
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Width="50px" />
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Width="50px" />
                                                        </telerik:GridEditCommandColumn>
                                                        <telerik:GridTemplateColumn HeaderText="" ItemStyle-VerticalAlign="Top" Display="true"
                                                            AllowFiltering="false" AllowSorting="false" UniqueName="imgNetworkCredNotes">
                                                            <ItemTemplate>
                                                                <asp:ImageButton ID="imgNetworkCredNotes" Style="vertical-align: top" runat="server" ImageUrl="~/Picture/Notes.png" Width="18px"
                                                                    ToolTip="Notes" Height="18px" OnClientClick="return imgCredNotes_OnClientClick(this);" />
                                                            </ItemTemplate>
                                                            <HeaderStyle Width="35px" HorizontalAlign="Center"></HeaderStyle>
                                                            <ItemStyle Width="35px" HorizontalAlign="Center" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridBoundColumn DataField="wf_carr_name" HeaderText="Carrier Name" SortExpression="wf_carr_name"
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
                                                            <HeaderStyle HorizontalAlign="Center" Font-Bold="true" VerticalAlign="Top" Width="120px"
                                                                Wrap="false" />
                                                            <ItemStyle Font-Bold="false" VerticalAlign="Top" Width="120px" HorizontalAlign="Center"
                                                                Wrap="false" />
                                                        </telerik:GridDateTimeColumn>
                                                        <telerik:GridDateTimeColumn DataField="term_date" HeaderText="Term Date" DataFormatString="{0:MM-dd-yyyy}"
                                                            DataType="System.DateTime" PickerType="none" SortExpression="term_date" FilterDateFormat="MM-dd-yyyy"
                                                            UniqueName="term_date" AutoPostBackOnFilter="true" FilterControlWidth="87%" AllowFiltering="true"
                                                            CurrentFilterFunction="EqualTo" FilterControlAltText="Filter term_date column">
                                                            <HeaderStyle HorizontalAlign="Center" Font-Bold="true" VerticalAlign="Top" Width="120px"
                                                                Wrap="false" />
                                                            <ItemStyle Font-Bold="false" VerticalAlign="Top" Width="120px" HorizontalAlign="Center"
                                                                Wrap="false" />
                                                        </telerik:GridDateTimeColumn>
                                                        <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" Text="Delete"
                                                            UniqueName="DeleteNetwork">
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" />
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" />
                                                        </telerik:GridButtonColumn>
                                                    </Columns>
                                                </MasterTableView>
                                            </telerik:RadGrid>
                                        </td>
                                    </tr>
                                </table>
                            </telerik:RadPageView>
                            <telerik:RadPageView ID="rpvTrainer" runat="server" Width="100%">
                                <table runat="server" width="100%" style="table-layout: fixed; border-color: Black">
                                    <tr>
                                        <td style="vertical-align: top;">
                                            <telerik:RadGrid ID="rgTrainer" runat="server" AllowSorting="true" AllowFilteringByColumn="true" Width="100%" GridLines="None" PageSize="50">
                                                <ValidationSettings ValidationGroup="vgTrainer" />
                                                <ClientSettings>
                                                    <Scrolling AllowScroll="true" UseStaticHeaders="true" FrozenColumnsCount="5" />
                                                    <Selecting AllowRowSelect="true" />
                                                    <ClientEvents OnCommand="rgTrainer_OnCommand" OnGridCreated="rgTrainer_OnGridCreated" OnRowDataBound="rgTrainer_OnRowDataBound" OnRowSelected="rgTrainer_OnRowSelected" />
                                                </ClientSettings>
                                                <MasterTableView AutoGenerateColumns="false" CommandItemDisplay="Top" AllowMultiColumnSorting="true" PageSize="50" ClientDataKeyNames="ath_trainer_id,ath_train_name,ath_tra_cred_info_id,last_name,first_name,title,specialty,npi,softcare_detail_report,added_date, licence_number, expiry_date, caqh_id, caqh_username, caqh_password, status, caqh_reattestation_date, next_reattestation_date, term_date, display_flag">
                                                    <NoRecordsTemplate>
                                                        No records to display
                                                    </NoRecordsTemplate>
                                                    <CommandItemTemplate>
                                                        <table id="tblCmdItmTrainer" runat="server" width="100%">
                                                            <tr>
                                                                <td style="vertical-align: top; width: 20px;">
                                                                    <asp:ImageButton ID="imgAddTrainer" runat="server" ToolTip="Trainer Credential" ImageUrl="~/Picture/AddRecord.gif" OnClientClick="return imgAddTrainer_OnClientClick(this);" />
                                                                </td>
                                                                <td style="white-space: nowrap" valign="top">
                                                                    <asp:LinkButton ID="lnkAddTrainer" runat="server" Text="Trainer Credential" OnClientClick="return imgAddTrainer_OnClientClick(this);"></asp:LinkButton>
                                                                </td>
                                                                <td align="right" style="white-space: nowrap;">
                                                                    <asp:CheckBox ID="cbshowalltrainer" runat="server" Checked="false" valign="top" OnClick="return cbshowalltrainer_OnClick(this);" />
                                                                </td>
                                                                <td align="left" width="40px"  style="white-space:nowrap;">
                                                                    <asp:Label ID="lblShowAll" runat="server" Text="Show All"></asp:Label>
                                                                </td>
                                                                <td ID="tdTrainerShowAll" runat="server" align="right" style="white-space: nowrap;" valign="top">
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
                                                        <telerik:GridBoundColumn DataField="last_name" HeaderText="Last Name" SortExpression="last_name"
                                                            UniqueName="last_name" FilterControlAltText="Filter last_name column" FilterControlWidth="75%"
                                                            CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false"
                                                                Width="200px" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="true" Width="200px" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="first_name" HeaderText="First Name" SortExpression="first_name"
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
                                                        <telerik:GridBoundColumn DataField="softcare_detail_report" HeaderText="Softcare TIN Extension"
                                                            SortExpression="softcare_detail_report" UniqueName="softcare_detail_report" FilterControlAltText="Filter softcare_detail_report column"
                                                            FilterControlWidth="75%" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Wrap="true"
                                                                Width="250px" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="true" Width="250px" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridDateTimeColumn DataField="added_date" HeaderText="Date Added"
                                                            DataFormatString="{0:MM-dd-yyyy}" DataType="System.DateTime" PickerType="none"
                                                            SortExpression="added_date" FilterDateFormat="MM-dd-yyyy" UniqueName="added_date"
                                                            AutoPostBackOnFilter="true" FilterControlWidth="83%" AllowFiltering="true" CurrentFilterFunction="EqualTo"
                                                            FilterControlAltText="Filter added_date column">
                                                            <HeaderStyle HorizontalAlign="Center" Font-Bold="true" VerticalAlign="Top" Width="120px"
                                                                Wrap="false" />
                                                            <ItemStyle Font-Bold="false" VerticalAlign="Top" Width="120px" HorizontalAlign="Center"
                                                                Wrap="false" />
                                                        </telerik:GridDateTimeColumn>
                                                          <telerik:GridDateTimeColumn DataField="term_date" HeaderText="Term Date"
                                                            DataFormatString="{0:MM-dd-yyyy}" DataType="System.DateTime" PickerType="none"
                                                            SortExpression="term_date" FilterDateFormat="MM-dd-yyyy" UniqueName="term_date"
                                                            AutoPostBackOnFilter="true" FilterControlWidth="83%" AllowFiltering="true" CurrentFilterFunction="EqualTo"
                                                            FilterControlAltText="Filter term_date column">
                                                            <HeaderStyle HorizontalAlign="Center" Font-Bold="true" VerticalAlign="Top" Width="120px"
                                                                Wrap="false" />
                                                            <ItemStyle Font-Bold="false" VerticalAlign="Top" Width="120px" HorizontalAlign="Center"
                                                                Wrap="false" />
                                                        </telerik:GridDateTimeColumn>
                                                        <telerik:GridBoundColumn DataField="licence_number" HeaderText="Licence #" SortExpression="licence_number"
                                                            UniqueName="licence_number" FilterControlAltText="Filter licence_number column" FilterControlWidth="75%"
                                                            CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false"
                                                                Width="200px" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="true" Width="200px" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridDateTimeColumn DataField="expiry_date" HeaderText="Expiry Date"
                                                            DataFormatString="{0:MM-dd-yyyy}" DataType="System.DateTime" PickerType="none"
                                                            SortExpression="expiry_date" FilterDateFormat="MM-dd-yyyy" UniqueName="expiry_date"
                                                            AutoPostBackOnFilter="true" FilterControlWidth="87%" AllowFiltering="true" CurrentFilterFunction="EqualTo"
                                                            FilterControlAltText="Filter expiry_date column">
                                                            <HeaderStyle HorizontalAlign="Center" Font-Bold="true" VerticalAlign="Top" Width="120px"
                                                                Wrap="false" />
                                                            <ItemStyle Font-Bold="false" VerticalAlign="Top" Width="120px" HorizontalAlign="Center"
                                                                Wrap="false" />
                                                        </telerik:GridDateTimeColumn>
                                                        <telerik:GridBoundColumn DataField="caqh_id" HeaderText="CAQH ID Number" SortExpression="caqh_id"
                                                            UniqueName="caqh_id" FilterControlAltText="Filter caqh_id column" FilterControlWidth="75%"
                                                            CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Wrap="true"
                                                                Width="200px" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="true" Width="200px" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="caqh_username" HeaderText="CAQH Username" SortExpression="caqh_username"
                                                            UniqueName="caqh_username" FilterControlAltText="Filter caqh_username column" FilterControlWidth="75%"
                                                            CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Wrap="true"
                                                                Width="200px" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="true" Width="200px" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="caqh_password" HeaderText="CAQH Password" SortExpression="caqh_password"
                                                            UniqueName="caqh_password" FilterControlAltText="Filter caqh_password column" FilterControlWidth="75%"
                                                            CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Wrap="true"
                                                                Width="200px" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="true" Width="200px" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridDateTimeColumn DataField="caqh_reattestation_date" HeaderText="CAQH</br> Reattestation Date"
                                                            DataFormatString="{0:MM-dd-yyyy}" DataType="System.DateTime" PickerType="none"
                                                            SortExpression="caqh_reattestation_date" FilterDateFormat="MM-dd-yyyy" UniqueName="caqh_reattestation_date"
                                                            AutoPostBackOnFilter="true" FilterControlWidth="87%" AllowFiltering="true" CurrentFilterFunction="EqualTo"
                                                            FilterControlAltText="Filter caqh_reattestation_date column">
                                                            <HeaderStyle HorizontalAlign="Center" Font-Bold="true" VerticalAlign="Top" Width="150px"
                                                                Wrap="true" />
                                                            <ItemStyle Font-Bold="false" VerticalAlign="Top" Width="120px" HorizontalAlign="Center"
                                                                Wrap="true" />
                                                        </telerik:GridDateTimeColumn>
                                                        <telerik:GridBoundColumn DataField="status" HeaderText="Status" SortExpression="status"
                                                            UniqueName="status" FilterControlAltText="Filter status column" FilterControlWidth="75%"
                                                            CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Wrap="true"
                                                                Width="200px" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="true" Width="200px" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridDateTimeColumn DataField="next_reattestation_date" HeaderText="Next</br> Reattestation Date"
                                                            DataFormatString="{0:MM-dd-yyyy}" DataType="System.DateTime" PickerType="none"
                                                            SortExpression="next_reattestation_date" FilterDateFormat="MM-dd-yyyy" UniqueName="next_reattestation_date"
                                                            AutoPostBackOnFilter="true" FilterControlWidth="75%" AllowFiltering="true" CurrentFilterFunction="EqualTo"
                                                            FilterControlAltText="Filter next_reattestation_date column">
                                                            <HeaderStyle HorizontalAlign="Center" Font-Bold="true" VerticalAlign="Top" Width="150px"
                                                                Wrap="true" />
                                                            <ItemStyle Font-Bold="false" VerticalAlign="Top" Width="120px" HorizontalAlign="Center"
                                                                Wrap="true" />
                                                        </telerik:GridDateTimeColumn>
                                                        <telerik:GridBoundColumn DataField="notes" HeaderText="Notes" SortExpression="notes"
                                                            UniqueName="notes" FilterControlAltText="Filter notes column" FilterControlWidth="75%"
                                                            CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Wrap="true"
                                                                Width="280px" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="true" Width="280px" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridTemplateColumn DataField="display_flag" HeaderText="Active?" AutoPostBackOnFilter="true"
                                                            SortExpression="display_flag" FilterControlAltText="Filter display_flag column"
                                                            UniqueName="display_flag" FilterControlWidth="125%">
                                                            <ItemTemplate>
                                                                <asp:CheckBox ID="cbTraDisplayFlag" runat="server" Enabled="false"/>
                                                            </ItemTemplate>
                                                            <FilterTemplate>
                                                                <telerik:RadComboBox ID="rcbTraDisplayFlag" runat="server" Width="100%" SelectedValue='<%# TryCast(Container, GridItem).OwnerTableView.GetColumn("display_flag").CurrentFilterValue %>'
                                                                    OnClientSelectedIndexChanged="rcbTraDisplayFlag_OnClientSelectedIndexChanged" Filter="StartsWith"
                                                                    OnClientKeyPressing="OnClientKeyPressing" MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true">
                                                                <Items>
                                                                    <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                                    <telerik:RadComboBoxItem runat="server" Text="Yes " Value="Y" />
                                                                    <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                                                </Items>
                                                                </telerik:RadComboBox>
                                                        <telerik:RadScriptBlock ID="rsbDisplayFlag" runat="server">
                                                            <script type="text/javascript">
                                                                function rcbTraDisplayFlag_OnClientSelectedIndexChanged(sender, args) {
                                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                    if (args.get_item().get_value() == "All")
                                                                        tableView.filter("display_flag", args.get_item().get_value(), "NoFilter");
                                                                    else
                                                                        tableView.filter("display_flag", args.get_item().get_value(), "EqualTo");
                                                                }
                                                            </script>
                                                        </telerik:RadScriptBlock>
                                                        </FilterTemplate>
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Width="100px"
                                                            Font-Bold="true" />
                                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Width="100px" />
                                                        </telerik:GridTemplateColumn>   
                                                        <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" Text="Delete"
                                                            UniqueName="DeleteTrainer">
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
                                            <telerik:RadGrid ID="rgTrainerNetwork" runat="server" AllowSorting="true" AllowFilteringByColumn="true"
                                                Width="100%" GridLines="None" PageSize="50">
                                                <ClientSettings>
                                                    <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                                    <Selecting AllowRowSelect="true" />
                                                    <ClientEvents OnCommand="rgTrainerNetwork_OnCommand" OnGridCreated="rgTrainerNetwork_OnGridCreated" OnRowDataBound="rgTrainerNetwork_OnRowDataBound" />
                                                </ClientSettings>
                                                <MasterTableView AutoGenerateColumns="false" CommandItemDisplay="Top" AllowMultiColumnSorting="true" PageSize="50"
                                                    ClientDataKeyNames="prov_carr_cred_info_id,wf_carr_name,network_status,effective_date,term_date,wf_carr_id,wf_carr_name,wf_carr_code, prov_notes_cnt,pm_res_name, ath_tra_cred_info_id, ath_notes_cnt">
                                                    <NoRecordsTemplate>
                                                        No records to display
                                                    </NoRecordsTemplate>
                                                    <CommandItemTemplate>
                                                        <table id="tblCmdItmNetwork" runat="server" width="100%">
                                                            <tr>
                                                                <td style="vertical-align: top; width: 20px;">
                                                                    <asp:ImageButton ID="imgAddTrainerNetworkGrid" runat="server" ToolTip="Trainer Network Credential" ImageUrl="~/Picture/AddRecord.gif"
                                                                        OnClientClick="return imgAddTrainerNetworkGrid_OnClientClick(this);" />
                                                                </td>
                                                                <td style="white-space: nowrap" valign="top">
                                                                    <asp:LinkButton ID="lnkAddTrainerNetworkGrid" runat="server" Text="Trainer Network Credential" OnClientClick="return imgAddTrainerNetworkGrid_OnClientClick(this);"></asp:LinkButton>
                                                                </td>
                                                                <td align="right" style="white-space: nowrap; width: 70px" valign="top">
                                                                    <asp:LinkButton ID="lnkTrainerNetworkClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                                        OnClientClick="return lnkTrainerNetworkClearFilter_OnClientClick(this);"></asp:LinkButton>
                                                                </td>
                                                                <td align="right" style="white-space: nowrap; width: 63px" valign="top">
                                                                    <asp:LinkButton ID="lnkTrainerNetworkShowFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"
                                                                        OnClientClick="return lnkTrainerNetworkShowFilter_OnClientClick(this);"></asp:LinkButton>
                                                                </td>
                                                                <td align="right" width="20px" style="white-space: nowrap" valign="top">
                                                                    <asp:ImageButton ID="imgTrainerNetworkRefresh" runat="server" ToolTip="Refresh" ImageUrl="~/Picture/Refresh.png"
                                                                        OnClientClick="return imgTrainerNetworkRefresh_OnClientClick(this);" />
                                                                </td>
                                                            </tr>
                                                        </table>
                                                    </CommandItemTemplate>
                                                    <Columns>
                                                        <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="EditTrainerNetwork">
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Width="50px" />
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Width="50px" />
                                                        </telerik:GridEditCommandColumn>
                                                        <telerik:GridTemplateColumn HeaderText="" ItemStyle-VerticalAlign="Top" Display="true"
                                                            AllowFiltering="false" AllowSorting="false" UniqueName="imgTrainerCredNotes">
                                                            <ItemTemplate>
                                                                <asp:ImageButton ID="imgTrainerCredNotes" Style="vertical-align: top" runat="server" ImageUrl="~/Picture/Notes.png" Width="18px"
                                                                    ToolTip="Notes" Height="18px" OnClientClick="return imgCredNotes_OnClientClick(this);" />
                                                            </ItemTemplate>
                                                            <HeaderStyle Width="35px" HorizontalAlign="Center"></HeaderStyle>
                                                            <ItemStyle Width="35px" HorizontalAlign="Center" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridBoundColumn DataField="wf_carr_name" HeaderText="Carrier Name" SortExpression="wf_carr_name"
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
                                                            <HeaderStyle HorizontalAlign="Center" Font-Bold="true" VerticalAlign="Top" Width="120px"
                                                                Wrap="false" />
                                                            <ItemStyle Font-Bold="false" VerticalAlign="Top" Width="120px" HorizontalAlign="Center"
                                                                Wrap="false" />
                                                        </telerik:GridDateTimeColumn>
                                                        <telerik:GridDateTimeColumn DataField="term_date" HeaderText="Term Date" DataFormatString="{0:MM-dd-yyyy}"
                                                            DataType="System.DateTime" PickerType="none" SortExpression="term_date" FilterDateFormat="MM-dd-yyyy"
                                                            UniqueName="term_date" AutoPostBackOnFilter="true" FilterControlWidth="87%" AllowFiltering="true"
                                                            CurrentFilterFunction="EqualTo" FilterControlAltText="Filter term_date column">
                                                            <HeaderStyle HorizontalAlign="Center" Font-Bold="true" VerticalAlign="Top" Width="120px"
                                                                Wrap="false" />
                                                            <ItemStyle Font-Bold="false" VerticalAlign="Top" Width="120px" HorizontalAlign="Center"
                                                                Wrap="false" />
                                                        </telerik:GridDateTimeColumn>
                                                        <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" Text="Delete"
                                                            UniqueName="DeleteTrainerNetwork">
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" />
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" />
                                                        </telerik:GridButtonColumn>
                                                    </Columns>
                                                </MasterTableView>
                                            </telerik:RadGrid>
                                        </td>
                                    </tr>
                                </table>
                            </telerik:RadPageView>
                            <telerik:RadPageView ID="rpvPayer" runat="server" Width="100%">
                                <table>
                                    <tr>
                                        <td style="vertical-align: top;">
                                            <telerik:RadGrid ID="rgPayer" runat="server" AllowSorting="true" AllowFilteringByColumn="true"
                                                Width="100%" GridLines="None">
                                                <ClientSettings>
                                                    <Scrolling AllowScroll="true" UseStaticHeaders="true" FrozenColumnsCount="4" />
                                                    <Selecting AllowRowSelect="true" />
                                                    <ClientEvents OnCommand="rgPayer_OnCommand" OnGridCreated="rgPayer_OnGridCreated" OnRowDataBound="rgPayer_OnRowDataBound" />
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
                                                        <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="EditPayer">
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Width="50px" />
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Width="50px" />
                                                        </telerik:GridEditCommandColumn>
                                                        <telerik:GridBoundColumn DataField="wf_carr_name" HeaderText="Payer Name" SortExpression="wf_carr_name"
                                                            UniqueName="wf_carr_name" FilterControlAltText="Filter wf_carr_name column" FilterControlWidth="75%"
                                                            CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Wrap="true"
                                                                Width="190px" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="190px" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="RemitAppDate" HeaderText="Remittance</br> Applied Date"
                                                            SortExpression="RemitAppDate" UniqueName="RemitAppDate" FilterControlAltText="Filter RemitAppDate column"
                                                            FilterControlWidth="75%" CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true">
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="120px" />
                                                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Wrap="true" Width="120px" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="RemitAuthDate" HeaderText="Remittance</br> Authorized Date"
                                                            SortExpression="RemitAuthDate" UniqueName="RemitAuthDate" FilterControlAltText="Filter RemitAuthDate column"
                                                            FilterControlWidth="75%" CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true">
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="true" Width="120px" />
                                                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Wrap="true" Width="120px" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="ClaimsAppDate" HeaderText="Claims</br> Applied Date"
                                                            SortExpression="ClaimsAppDate" UniqueName="ClaimsAppDate" FilterControlAltText="Filter ClaimsAppDate column"
                                                            FilterControlWidth="75%" CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true">
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="true" Width="120px" />
                                                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Wrap="true" Width="120px" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="ClaimsAuthDate" HeaderText="Claims</br> Authorized Date"
                                                            SortExpression="ClaimsAuthDate" UniqueName="ClaimsAuthDate" FilterControlAltText="Filter ClaimsAuthDate column"
                                                            FilterControlWidth="75%" CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true">
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="true" Width="120px" />
                                                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Wrap="true" Width="120px" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="EftAppDate" HeaderText="EFT</br> Applied Date" SortExpression="EftAppDate"
                                                            UniqueName="EftAppDate" FilterControlAltText="Filter EftAppDate column" FilterControlWidth="75%"
                                                            CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true">
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="true" Width="120px" />
                                                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Wrap="true" Width="120px" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="EftAuthDate" HeaderText="EFT</br> Authorized Date"
                                                            SortExpression="EftAuthDate" UniqueName="EftAuthDate" FilterControlAltText="Filter EftAuthDate column"
                                                            FilterControlWidth="75%" CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true">
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="true" Width="120px" />
                                                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Wrap="true" Width="120px" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="DeniedDate" HeaderText="Denied Date" SortExpression="DeniedDate"
                                                            UniqueName="DeniedDate" FilterControlAltText="Filter DeniedDate column" FilterControlWidth="75%"
                                                            CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true">
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="true" Width="120px" />
                                                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Wrap="true" Width="120px" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" Text="Delete"
                                                            UniqueName="DeletePayer">
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" />
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" />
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
                <tr>
                    <td>
                        <asp:HiddenField ID="hfGrpId" runat="server" />
                        <asp:HiddenField ID="hfFacilityId" runat="server" />
                        <asp:HiddenField ID="hfPayerId" runat="server" />
                        <asp:HiddenField ID="hfProviderId" runat="server" />
                        <asp:HiddenField ID="hfAthTraId" runat="server" />
                        <asp:HiddenField ID="hfNetworkId" runat="server" />
                        <asp:HiddenField ID="hfAthNetworkId" runat="server" />
                        <asp:HiddenField ID="hfAddWhereGrpNum" runat="server" />
                        <asp:HiddenField ID="hfAddWhereFacTin" runat="server" />
                        <asp:HiddenField ID="hfAddWhereNPI" runat="server" />
                        <asp:HiddenField ID="hfAddWhereType" runat="server" />
                        <asp:HiddenField ID="hfAddWhereRowSel" runat="server" />
                         <asp:HiddenField ID="hfView" runat="server" />
                    </td>
                </tr>
            </table>
            <telerik:RadWindow ID="rwFindProvider" runat="server" Modal="true" VisibleStatusbar="false"
                Behaviors="move,Close" AutoSize="true" KeepInScreenBounds="true">
                <ContentTemplate>
                    <table id="tblFindProvider" runat="server">
                        <tr>
                            <td valign="top">
                                <telerik:RadGrid ID="rgFindProvider" runat="server" AutoGenerateColumns="false" AllowSorting="true"
                                    AllowFilteringByColumn="true" PageSize="10" AllowPaging="true" GridLines="None" Width="1200px"
                                    PagerStyle-AlwaysVisible="true">
                                    <ClientSettings>
                                        <Scrolling AllowScroll="true" UseStaticHeaders="true" SaveScrollPosition="true" FrozenColumnsCount="4" />
                                        <Selecting AllowRowSelect="true" />
                                        <ClientEvents OnGridCreated="rgFindProvider_OnGridCreated" OnCommand="rgFindProvider_OnCommand" OnRowSelected="rgFindProvider_OnRowSelected"/>
                                    </ClientSettings>
                                    <MasterTableView AutoGenerateColumns="false" AllowSorting="true" AllowMultiColumnSorting="true" CommandItemDisplay="Top"
                                        ClientDataKeyNames="type,last_name,first_name,npi,facility_name,tin,grp_num,grp_name,grp_id">
                                        <NoRecordsTemplate>
                                            No records to display.                                                                                                                                        
                                        </NoRecordsTemplate>
                                        <CommandItemTemplate>
                                            <table runat="server" width="100%">
                                                <tr>
                                                    <td align="right" style="white-space: nowrap" valign="top">
                                                        <asp:LinkButton ID="lnkFindProviderClearFilter" runat="server" Text="Clear Filter"
                                                            OnClientClick="return lnkFindProviderClearFilter_OnClientClick(this);"></asp:LinkButton>
                                                    </td>
                                                    <td align="right" width="20px" style="white-space: nowrap" valign="top">
                                                        <asp:ImageButton ID="imgFindProviderRefresh" runat="server" ToolTip="Refresh" ImageUrl="~/Picture/Refresh.png"
                                                            OnClientClick="return imgFindProviderRefresh_OnClientClick(this);" />
                                                    </td>
                                                </tr>
                                            </table>
                                        </CommandItemTemplate>
                                        <Columns>
                                            <telerik:GridClientSelectColumn UniqueName="Sel?">
                                                <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="30px" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="30px" />
                                            </telerik:GridClientSelectColumn>
                                            <telerik:GridBoundColumn DataField="type"
                                                AllowSorting="true" HeaderText="Type" AutoPostBackOnFilter="true"
                                                SortExpression="type" UniqueName="type" CurrentFilterFunction="Contains" FilterControlWidth="80%">
                                                <HeaderStyle Width="90px" Font-Bold="true" HorizontalAlign="Center" VerticalAlign="top"
                                                    Wrap="False" />
                                                <ItemStyle Width="90px" HorizontalAlign="Left" VerticalAlign="top" Wrap="False" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="last_name" AllowSorting="true" HeaderText="Last Name"
                                                SortExpression="last_name" UniqueName="last_name" AutoPostBackOnFilter="true" CurrentFilterFunction="Contains" FilterControlWidth="80%">
                                                <HeaderStyle Width="160px" Font-Bold="true" HorizontalAlign="Center" VerticalAlign="top"
                                                    Wrap="False" />
                                                <ItemStyle Width="160px" HorizontalAlign="Left" VerticalAlign="top" Wrap="False" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="first_name"
                                                AllowSorting="true" HeaderText="First Name"
                                                SortExpression="first_name" UniqueName="first_name" AutoPostBackOnFilter="true" CurrentFilterFunction="Contains" FilterControlWidth="80%">
                                                <HeaderStyle Width="160px" Font-Bold="true" HorizontalAlign="Center" VerticalAlign="top"
                                                    Wrap="False" />
                                                <ItemStyle Width="160px" HorizontalAlign="Left" VerticalAlign="top" Wrap="False" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="npi"
                                                AllowSorting="true" HeaderText="NPI"
                                                SortExpression="npi" UniqueName="npi" AutoPostBackOnFilter="true" CurrentFilterFunction="Contains" FilterControlWidth="80%">
                                                <HeaderStyle Width="90px" Font-Bold="true" HorizontalAlign="Center" VerticalAlign="top"
                                                    Wrap="False" />
                                                <ItemStyle Width="90px" HorizontalAlign="Left" VerticalAlign="top" Wrap="False" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="facility_name"
                                                AllowSorting="true" HeaderText="Facility Name"
                                                SortExpression="facility_name" UniqueName="facility_name" AutoPostBackOnFilter="true" CurrentFilterFunction="Contains" FilterControlWidth="80%">
                                                <HeaderStyle Width="180px" Font-Bold="true" HorizontalAlign="Center" VerticalAlign="top"
                                                    Wrap="False" />
                                                <ItemStyle Width="180px" HorizontalAlign="Left" VerticalAlign="top" Wrap="True" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="tin"
                                                AllowSorting="true" HeaderText="Facility TIN"
                                                SortExpression="tin" UniqueName="tin" AutoPostBackOnFilter="true" CurrentFilterFunction="Contains" FilterControlWidth="80%">
                                                <HeaderStyle Width="90px" Font-Bold="true" HorizontalAlign="Center" VerticalAlign="top"
                                                    Wrap="False" />
                                                <ItemStyle Width="90px" HorizontalAlign="Left" VerticalAlign="top" Wrap="False" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="grp_name"
                                                AllowSorting="true" HeaderText="Group Name"
                                                SortExpression="grp_name" UniqueName="grp_name" AutoPostBackOnFilter="true" CurrentFilterFunction="Contains" FilterControlWidth="80%">
                                                <HeaderStyle Width="180px" Font-Bold="true" HorizontalAlign="Center" VerticalAlign="top"
                                                    Wrap="False" />
                                                <ItemStyle Width="180px" HorizontalAlign="Left" VerticalAlign="top" Wrap="True" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="grp_num"
                                                AllowSorting="true" HeaderText="Group Num"
                                                SortExpression="grp_num" UniqueName="grp_num" AutoPostBackOnFilter="true" CurrentFilterFunction="Contains" FilterControlWidth="80%">
                                                <HeaderStyle Width="90px" Font-Bold="true" HorizontalAlign="Center" VerticalAlign="top"
                                                    Wrap="False" />
                                                <ItemStyle Width="90px" HorizontalAlign="Left" VerticalAlign="top" Wrap="False" />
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
        <div>
            <UC:ucOnboardVWGrpAttach ID="ucOnboardVWGrpAttach" runat="server" />
            <UC:ucOnboardFacilityInfo ID="ucOnboardFacilityInfo" runat="server" />
            <UC:ucOnboardAthTraInfo ID="ucOnboardAthTraInfo" runat="server" />
            <UC:ucOnboardProviderInfo ID="ucOnboardProviderInfo" runat="server" />
            <UC:ucCredOnboardCredNotes ID="ucOnboardCredNotes" runat="server" />
            <UC:ucOnboardHoldClaims ID="ucOnboardHoldClaims" runat="server" />
        </div>
    </form>
</body>
</html>
