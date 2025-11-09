<%@ Page Language="VB" AutoEventWireup="false" CodeFile="ClaimDetailsByGroupProvider.aspx.vb"
    Inherits="ReportsMenu_ClaimDetailsByGroupProvider" %>

<%@ Register Src="~/Tools/ucCBNetworks.ascx" TagName="ucCBNetworks" TagPrefix="UC" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="fmClmDetByPlan" runat="server">
    <telerik:RadScriptManager ID="rsmClmDetByGrpProv" runat="server" EnablePageMethods="true">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
            </asp:ScriptReference>
        </Scripts>
    </telerik:RadScriptManager>
    <telerik:RadAjaxLoadingPanel ID="ralpClmDetByGrpProv" runat="server">
    </telerik:RadAjaxLoadingPanel>
    <div>
        <telerik:RadScriptBlock ID="rsbClmDetByGrpProv" runat="server">
            <script type="text/javascript">
                var alertFlag = "YES";

                $(document).ready(function () { $("input").attr("autocomplete", "off"); });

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

                function rcbGroup_OnClientItemsRequested(sender, args) {
                    if (sender.get_items().get_count() != 0) {
                        if (sender.get_items().getItem(0).get_text() != "Error" && sender.get_items().getItem(0).get_text() != "Session Expired") {
                            var item = sender.findItemByValue(sender.get_value());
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

                function rcbGroup_OnClientItemsRequesting(sender, args) {
                    sender.trackChanges();
                    args.get_context()["matchStr"] = sender.get_text();
                }

                function rcbGroup_OnClientDropDownOpening(sender, args) {
                    sender.requestItems(sender.get_text());
                }

                function rcbGroup_OnClientDropDownClosed(sender, args) {
                    if (sender.get_value() == "") {
                        $find("<%= rtbName.ClientID %>").set_value("");
                        document.getElementById("<%= hfGrpID.ClientID %>").value = "";
                    }
                }

                function rcbGroup_OnClientKeyPressing(sender, args) {
                    if (args.get_domEvent().keyCode == "38" || args.get_domEvent().keyCode == "40") {
                        sender.showDropDown();
                    }
                    if (sender.get_highlightedItem() != null) {
                        if ((args.get_domEvent().keyCode == "9") || (args.get_domEvent().keyCode == "10") || (args.get_domEvent().keyCode == "13")) {
                            sender.set_text(sender.get_highlightedItem().get_text());
                        }
                    }
                }

                function rcbGroup_OnClientSelectedIndexChanged(sender, args) {
                    if (sender.get_selectedItem() != null) {
                        document.getElementById("<%= hfGrpID.ClientID %>").value = sender.get_value();
                        $find("<%= rtbName.ClientID %>").set_value(sender.get_selectedItem().get_attributes().getAttribute("name"));
                    }
                }

                function OnClientKeyPressing(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        if (args.get_domEvent().keyCode == "9") {
                            sender.set_text(sender.get_highlightedItem().get_text());


                        }
                    }
                }


                function rcbParties_OnClientItemsRequesting(sender, args) {
                    args.get_context()["matchStr"] = sender.get_text();
                }

                function rcbParties_OnClientItemsRequested(sender, args) {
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
                                    alert(sender.get_items().getItem(0).get_attributes().getAttribute("ErrorMsg"));
                                    sender.get_items().clear();
                                    return false;
                                }
                            }
                        }
                    }
                }

                function rcbParties_OnClientKeyPressing(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        if ((args.get_domEvent().keyCode == "9") || (args.get_domEvent().keyCode == "13")) {
                            sender.set_value(sender.get_highlightedItem().get_value());

                        }
                    }
                }

                function rcbAccrualLevel_OnClientItemsRequesting(sender, args) {
                    args.get_context()["matchStr"] = sender.get_text();
                }

                function rcbAccrualLevel_OnClientDropDownClosed(sender, args) {
                    if (sender.get_value() == "") {
                        $find("<%= rcbAccrualLevel.ClientID %>").clearSelection();
                    }
                }

                function rcbClaimType_OnClientItemsRequesting(sender, args) {
                    args.get_context()["matchStr"] = sender.get_text();
                }

                function rcbClaimType_OnClientSelectedIndexChanged(sender, args) {
                    if (sender.get_value() != "") {
                        var lblBenClsDescription = sender.get_selectedItem().get_attributes().getAttribute("description")
                        $find("<%= rtbClaimFromType.ClientID %>").set_value(lblBenClsDescription);
                    }
                }

                function rcbClaimType_OnClientDropDownClosed(sender, args) {
                    if (sender.get_value() == "") {
                        $find("<%= rcbClaimType.ClientID %>").clearSelection();
                        $find("<%= rtbClaimFromType.ClientID %>").clear();
                    }
                }

                function rcbPlanTypes_OnClientItemsRequesting(sender, args) {
                    args.get_context()["matchStr"] = sender.get_text();
                }

                function rcbPlanTypes_OnClientDropDownClosed(sender, args) {
                    if (sender.get_value() == "") {
                        $find("<%= rcbPlanTypes.ClientID %>").clearSelection();
                    }
                }

                function rcbPOS_OnClientItemsRequesting(sender, args) {
                    args.get_context()["matchStr"] = sender.get_text();
                }

                function rcbPOS_OnClientDropDownClosed(sender, args) {
                    if (sender.get_value() == "") {
                        $find("<%= rcbPOS.ClientID %>").clearSelection();
                    }
                }

                function rcbParties_OnClientSelectedIndexChanged(sender, args) {
                    if (sender.get_selectedItem() != null) {
                        document.getElementById("<%= hfSelPtyID.ClientID %>").value = sender.get_value();
                        var EmpName = sender.get_selectedItem().get_attributes().getAttribute("PartyName");
                        $find("<%= rtbEmpName.ClientID %>").set_value(EmpName);
                    }
                }

                function rcbParties_OnClientDropDownClosed(sender, args) {
                    if (sender.get_value() == "") {
                        document.getElementById("<%= hfSelPtyID.ClientID %>").value = "";
                        $find("<%= rtbEmpName.ClientID %>").clear();
                    }
                }

                function rcbBenefitCodes_OnClientItemsRequesting(sender, args) {
                    sender.trackChanges();
                    args.get_context()["matchStr"] = sender.get_text();
                }

                function rcbIneligbleCode_OnClientItemsRequesting(sender, args) {
                    sender.trackChanges();
                    args.get_context()["matchStr"] = sender.get_text();
                }


                function cvGroupForGrid_ClientValidationFunction(sender, args) {
                    var rcbGroups = $find(sender.id.replace("cvGroupForGrid", "ucGroupForGrid_rcbGroup"));
                    if (rcbGroups.get_text() == "" || rcbGroups.get_text() == "Select") {
                        document.getElementById("<%= hfGrpID.clientID%>").value = "";
                        args.IsValid = false;
                    }
                    else {
                        args.IsValid = true;
                    }
                }

                function rcbNetworks_SelectedIndexChanged(sender, args) {
                    if (sender.get_selectedItem() != null) {
                        document.getElementById("<%= hfNetPtyId.ClientID %>").value = sender.get_selectedItem().get_value();
                    }
                }
                function rcbNetworks_OnClientTextChange(sender, args) {
                    if (sender.get_value() == "") {
                        document.getElementById("<%= hfNetPtyId.ClientID %>").value = "";
                    }
                }

                function rtbProviderTIN_OnValueChanged(sender, args) {
                    if (sender.get_value() != "") {
                        wsReportClaims.GetProvierSSN(sender.get_value(), ProviderSSNSuccess, ProviderSSNFailure)
                    }

                    function ProviderSSNSuccess(Result) {
                        if (Result.split("|")[0] == "SUCCESS") {
                            var ResultCount = Result.split("|")[1]
                            if (ResultCount == 0) {
                                alert("The Provider TIN is invalid.  Please try again")
                                return false;
                            }
                        }
                        else if (Result.split("|")[0] == "ERROR") {
                            alert(Result.split("|")[1]);
                            return false;
                        }

                    }
                    function ProviderSSNFailure(Result) {
                        alert(Result.get_message());
                    }
                }


                function rbPrint_OnClientClicking(sender, args) {
                    var IncurredDateFrom = $find("<%= rdpIncurredDateFrom.ClientID%>").get_selectedDate();
                    var IncurredDateTo = $find("<%= rdpIncurredDateTo.ClientID%>").get_selectedDate();
                    var ReceivedDateFrom = $find("<%= rdpReceivedDateFrom.ClientID%>").get_selectedDate();
                    var ReceivedDateTo = $find("<%= rdpReceivedDateTo.ClientID%>").get_selectedDate();
                    if (document.getElementById("<%= hfGrpID.ClientID %>").value == "") {
                        alert("Please select Group")
                        args.set_cancel(true);
                    }
                    else if ((IncurredDateFrom == null) && (IncurredDateTo != null)) {
                        alert("Please enter both Incurred Date From and To")
                        args.set_cancel(true);
                    }
                    else if ((IncurredDateFrom != null) && (IncurredDateTo == null)) {
                        alert("Please enter both Incurred Date From and To")
                        args.set_cancel(true);
                    }
                    else if ((ReceivedDateFrom == null) && (ReceivedDateTo != null)) {
                        alert("Please enter both Received Date From and To")
                        args.set_cancel(true);
                    }
                    else if ((ReceivedDateFrom != null) && (ReceivedDateTo == null)) {
                        alert("Please enter both Received Date From and To")
                        args.set_cancel(true);
                    }
                }


                function rbPrintXLS_OnClientClicked(sender, args) {
                    if ($find("<%= rcbGroup.ClientID%>").get_value() != null) {
                        if ($find("<%= rdpPaidDateFrom.ClientID%>").get_selectedDate() != null && $find("<%= rdpPaidDateTo.ClientID%>").get_selectedDate() != null) {
                            if ($find("<%= rdpInjuryDateFrom.ClientID%>").get_selectedDate() != null && $find("<%= rdpInjuryDateTo.ClientID%>").get_selectedDate() != null) {
                                $find("<%= ralpClmDetByGrpProv.ClientID%>").show("<%= tblClmDetByGrpProv.ClientID%>");
                                var paiddatefrom = $find("<%= rdpPaidDateFrom.ClientID%>").get_selectedDate().format("MM-dd-yyyy");
                                var paiddateto = $find("<%= rdpPaidDateTo.ClientID%>").get_selectedDate().format("MM-dd-yyyy");
                                var grpid = document.getElementById("<%= hfGrpID.ClientID%>").value;
                                var injurydatefrom = $find("<%= rdpInjuryDateFrom.ClientID%>").get_selectedDate().format("MM-dd-yyyy");
                                var injurydateto = $find("<%= rdpInjuryDateTo.ClientID%>").get_selectedDate().format("MM-dd-yyyy");
                                var MantaoryList = "";
                                var ParmValue = "";
                                MantaoryList = "+P_GRP_ID=" + grpid + "+P_PAID_DATE_FROM=" + paiddatefrom + "+P_PAID_DATE_TO=" + paiddateto + "+P_INJURY_DATE_FROM=" + injurydatefrom + "+P_INJURY_DATE_TO=" + injurydateto;
                                var incurreddatefrom = $find("<%= rdpIncurredDateFrom.ClientID%>").get_selectedDate();
                                var incurreddateto = $find("<%= rdpIncurredDateTo.ClientID%>").get_selectedDate();
                                var receiveddatefrom = $find("<%= rdpReceivedDateFrom.ClientID%>").get_selectedDate();
                                var receiveddateto = $find("<%= rdpReceivedDateTo.ClientID%>").get_selectedDate();
                                var netptyid = $find("<%=ucCBNetworks.ClientID%>" + "_rcbNetworks").get_value();
                                var providertin = $find("<%= rtbProviderTIN.ClientID%>").get_value();
                                var providerstate = $find("<%= rtbProviderState.ClientID%>").get_value().toUpperCase();
                                var providerzip = $find("<%= rtbProviderZip.ClientID%>").get_value();
                                var selptyid = document.getElementById("<%= hfSelPtyID.ClientID%>").value;
                                var plantype = $find("<%= rcbPlanTypes.ClientID%>").get_value();
                                var claimtype = $find("<%= rcbClaimType.ClientID%>").get_value();
                                var benid = $find("<%=rcbBenefitCodes.ClientID%>").get_value();
                                var inelcode = $find("<%=rcbIneligbleCode.ClientID%>").get_value();
                                var pos = $find("<%= rcbPOS.ClientID%>").get_value();
                                var dxcoderange = $find("<%= rtbDxCodeRange.ClientID%>").get_value();
                                var icdtype = $find("<%= rcbICDType.ClientID%>").get_value();
                                var accruallevel = $find("<%= rcbAccrualLevel.ClientID%>").get_value();
                                var procedurecode = $find("<%= rcbProcedureCode.ClientID%>").get_value();
                                var maskSSN;
                                if (document.getElementById("<%= cbMaskSSN.ClientID %>").checked == true)
                                    maskSSN = "Y";
                                else
                                    maskSSN = "N";
                                if (incurreddatefrom != null && incurreddateto != null) {
                                    if (ParmValue == "") {
                                        ParmValue = MantaoryList + "+P_INCURRED_DATE_FROM=" + incurreddatefrom.format("MM-dd-yyyy") + "+P_INCURRED_DATE_TO=" + incurreddateto.format("MM-dd-yyyy");
                                    }
                                    else {
                                        ParmValue = ParmValue + "+P_INCURRED_DATE_FROM=" + incurreddatefrom.format("MM-dd-yyyy") + "+P_INCURRED_DATE_TO=" + incurreddateto.format("MM-dd-yyyy");
                                    }
                                }
                                if (receiveddatefrom != null && receiveddateto != null) {
                                    if (ParmValue == "") {
                                        ParmValue = MantaoryList + "+P_RECEIVED_DATE_FROM=" + receiveddatefrom.format("MM-dd-yyyy") + "+P_RECEIVED_DATE_TO=" + receiveddateto.format("MM-dd-yyyy");
                                    }
                                    else {
                                        ParmValue = ParmValue + "+P_RECEIVED_DATE_FROM=" + receiveddatefrom.format("MM-dd-yyyy") + "+P_RECEIVED_DATE_TO=" + receiveddateto.format("MM-dd-yyyy");
                                    }
                                }
                                if (netptyid != "") {
                                    if (ParmValue == "") {
                                        ParmValue = MantaoryList + "+P_NET_PTY_ID=" + netptyid;
                                    }
                                    else {
                                        ParmValue = ParmValue + "+P_NET_PTY_ID=" + netptyid;
                                    }
                                }
                                if (providertin != "") {
                                    if (ParmValue == "") {
                                        ParmValue = MantaoryList + "+P_PROV_TIN=" + providertin;
                                    }
                                    else {
                                        ParmValue = ParmValue + "+P_PROV_TIN=" + providertin;
                                    }
                                }
                                if (providerstate != "") {
                                    if (ParmValue == "") {
                                        ParmValue = MantaoryList + "+P_PROV_STATE=" + providerstate;
                                    }
                                    else {
                                        ParmValue = ParmValue + "+P_PROV_STATE=" + providerstate;
                                    }
                                }
                                if (providerzip != "") {
                                    if (ParmValue == "") {
                                        ParmValue = MantaoryList + "+P_PROV_ZIP=" + providerzip;
                                    }
                                    else {
                                        ParmValue = ParmValue + "+P_PROV_ZIP=" + providerzip;
                                    }
                                }
                                if (selptyid != "") {
                                    if (ParmValue == "") {
                                        ParmValue = MantaoryList + "+P_EMP_PTY_ID=" + selptyid;
                                    }
                                    else {
                                        ParmValue = ParmValue + "+P_EMP_PTY_ID=" + selptyid;
                                    }
                                }
                                if (plantype != "") {
                                    if (ParmValue == "") {
                                        ParmValue = MantaoryList + "+P_PLN_TYP_ID=" + plantype;
                                    }
                                    else {
                                        ParmValue = ParmValue + "+P_PLN_TYP_ID=" + plantype;
                                    }
                                }
                                if (claimtype != "") {
                                    if (ParmValue == "") {
                                        ParmValue = MantaoryList + "+P_FRM_TYP_ID=" + claimtype;
                                    }
                                    else {
                                        ParmValue = ParmValue + "+P_FRM_TYP_ID=" + claimtype;
                                    }
                                }
                                if (benid != "") {
                                    if (ParmValue == "") {
                                        ParmValue = MantaoryList + "+P_BEN_ID=" + benid;
                                    }
                                    else {
                                        ParmValue = ParmValue + "+P_BEN_ID=" + benid;
                                    }
                                }
                                if (inelcode != "") {
                                    if (ParmValue == "") {
                                        ParmValue = MantaoryList + "+P_INE_ID=" + inelcode;
                                    }
                                    else {
                                        ParmValue = ParmValue + "+P_INE_ID=" + inelcode;
                                    }
                                }
                                if (pos != "") {
                                    if (ParmValue == "") {
                                        ParmValue = MantaoryList + "+P_POS_ID=" + pos;
                                    }
                                    else {
                                        ParmValue = ParmValue + "+P_POS_ID=" + pos;
                                    }
                                }
                                if (dxcoderange != "" && icdtype != "") {
                                    if (ParmValue == "") {
                                        ParmValue = MantaoryList + "+P_DX_CODE=" + dxcoderange + "+P_ICD_TYPE=" + icdtype;
                                    }
                                    else {
                                        ParmValue = ParmValue + "+P_DX_CODE=" + dxcoderange + "+P_ICD_TYPE=" + icdtype;
                                    }
                                }
                                if (accruallevel != "") {
                                    if (ParmValue == "") {
                                        ParmValue = MantaoryList + "+P_ACC_LVL_ID=" + accruallevel;
                                    }
                                    else {
                                        ParmValue = ParmValue + "+P_ACC_LVL_ID=" + accruallevel;
                                    }
                                }
                                if (procedurecode != "") {
                                    if (ParmValue == "") {
                                        ParmValue = MantaoryList + "+P_PRC_ID=" + procedurecode;
                                    }
                                    else {
                                        ParmValue = ParmValue + "+P_PRC_ID=" + procedurecode;
                                    }
                                }

                                if (ParmValue == "") {
                                    ParmValue = MantaoryList + "+P_MASK_SSN=" + maskSSN;
                                }
                                else {
                                    ParmValue = ParmValue + "+P_MASK_SSN=" + maskSSN;
                                }
                                wsBackStage.GetReportFileName("claim_det_by_employer_xls", "EXCEL", ParmValue, RunReportSuccess, RunReportFailure);
                            }
                        }
                    }

                    PrintValues()
                }


                function rbPrintPDF_OnClientClicked(sender, args) {
                    if ($find("<%= rcbGroup.ClientID%>").get_value() != null) {
                        if ($find("<%= rdpPaidDateFrom.ClientID%>").get_selectedDate() != null && $find("<%= rdpPaidDateTo.ClientID%>").get_selectedDate() != null) {
                            if ($find("<%= rdpInjuryDateFrom.ClientID%>").get_selectedDate() != null && $find("<%= rdpInjuryDateTo.ClientID%>").get_selectedDate() != null) {
                                $find("<%= ralpClmDetByGrpProv.ClientID%>").show("<%= tblClmDetByGrpProv.ClientID%>");
                                var paiddatefrom = $find("<%= rdpPaidDateFrom.ClientID%>").get_selectedDate().format("MM-dd-yyyy");
                                var paiddateto = $find("<%= rdpPaidDateTo.ClientID%>").get_selectedDate().format("MM-dd-yyyy");
                                var grpid = document.getElementById("<%= hfGrpID.ClientID%>").value;
                                var injurydatefrom = $find("<%= rdpInjuryDateFrom.ClientID%>").get_selectedDate().format("MM-dd-yyyy");
                                var injurydateto = $find("<%= rdpInjuryDateTo.ClientID%>").get_selectedDate().format("MM-dd-yyyy");
                                var MantaoryList = "";
                                var ParmValue = "";
                                MantaoryList = MantaoryList + "+P_GRP_ID=" + grpid + "+P_PAID_DATE_FROM=" + paiddatefrom + "+P_PAID_DATE_TO=" + paiddateto + "+P_INJURY_DATE_FROM=" + injurydatefrom + "+P_INJURY_DATE_TO=" + injurydateto;
                                var incurreddatefrom = $find("<%= rdpIncurredDateFrom.ClientID%>").get_selectedDate();
                                var incurreddateto = $find("<%= rdpIncurredDateTo.ClientID%>").get_selectedDate();
                                var receiveddatefrom = $find("<%= rdpReceivedDateFrom.ClientID%>").get_selectedDate();
                                var receiveddateto = $find("<%= rdpReceivedDateTo.ClientID%>").get_selectedDate();
                                var netptyid = $find("<%=ucCBNetworks.ClientID%>" + "_rcbNetworks").get_value();
                                var providertin = $find("<%= rtbProviderTIN.ClientID%>").get_value();
                                var providerstate = $find("<%= rtbProviderState.ClientID%>").get_value().toUpperCase();
                                var providerzip = $find("<%= rtbProviderZip.ClientID%>").get_value();
                                var selptyid = document.getElementById("<%= hfSelPtyID.ClientID%>").value;
                                var plantype = $find("<%= rcbPlanTypes.ClientID%>").get_value();
                                var claimtype = $find("<%= rcbClaimType.ClientID%>").get_value();
                                var benid = $find("<%=rcbBenefitCodes.ClientID%>").get_value();
                                var inelcode = $find("<%=rcbIneligbleCode.ClientID%>").get_value();
                                var pos = $find("<%= rcbPOS.ClientID%>").get_value();
                                var dxcoderange = $find("<%= rtbDxCodeRange.ClientID%>").get_value();
                                var icdtype = $find("<%= rcbICDType.ClientID%>").get_value();
                                var accruallevel = $find("<%= rcbAccrualLevel.ClientID%>").get_value();
                                var procedurecode = $find("<%= rcbProcedureCode.ClientID%>").get_value();
                                var maskSSN;
                                if (document.getElementById("<%= cbMaskSSN.ClientID %>").checked == true)
                                    maskSSN = "Y";
                                else
                                    maskSSN = "N";
                                if (incurreddatefrom != null && incurreddateto != null) {
                                    if (ParmValue == "") {
                                        ParmValue = MantaoryList + "+P_INCURRED_DATE_FROM=" + incurreddatefrom.format("MM-dd-yyyy") + "+P_INCURRED_DATE_TO=" + incurreddateto.format("MM-dd-yyyy");
                                    }
                                    else {
                                        ParmValue = ParmValue + "+P_INCURRED_DATE_FROM=" + incurreddatefrom.format("MM-dd-yyyy") + "+P_INCURRED_DATE_TO=" + incurreddateto.format("MM-dd-yyyy");
                                    }
                                }
                                if (receiveddatefrom != null && receiveddateto != null) {
                                    if (ParmValue == "") {
                                        ParmValue = MantaoryList + "+P_RECEIVED_DATE_FROM=" + receiveddatefrom.format("MM-dd-yyyy") + "+P_RECEIVED_DATE_TO=" + receiveddateto.format("MM-dd-yyyy");
                                    }
                                    else {
                                        ParmValue = ParmValue + "+P_RECEIVED_DATE_FROM=" + receiveddatefrom.format("MM-dd-yyyy") + "+P_RECEIVED_DATE_TO=" + receiveddateto.format("MM-dd-yyyy");
                                    }
                                }
                                if (netptyid != "") {
                                    if (ParmValue == "") {
                                        ParmValue = MantaoryList + "+P_NET_PTY_ID=" + netptyid;
                                    }
                                    else {
                                        ParmValue = ParmValue + "+P_NET_PTY_ID=" + netptyid;
                                    }
                                }
                                if (providertin != "") {
                                    if (ParmValue == "") {
                                        ParmValue = MantaoryList + "+P_PROV_TIN=" + providertin;
                                    }
                                    else {
                                        ParmValue = ParmValue + "+P_PROV_TIN=" + providertin;
                                    }
                                }
                                if (providerstate != "") {
                                    if (ParmValue == "") {
                                        ParmValue = MantaoryList + "+P_PROV_STATE=" + providerstate;
                                    }
                                    else {
                                        ParmValue = ParmValue + "+P_PROV_STATE=" + providerstate;
                                    }
                                }
                                if (providerzip != "") {
                                    if (ParmValue == "") {
                                        ParmValue = MantaoryList + "+P_PROV_ZIP=" + providerzip;
                                    }
                                    else {
                                        ParmValue = ParmValue + "+P_PROV_ZIP=" + providerzip;
                                    }
                                }
                                if (selptyid != "") {
                                    if (ParmValue == "") {
                                        ParmValue = MantaoryList + "+P_EMP_PTY_ID=" + selptyid;
                                    }
                                    else {
                                        ParmValue = ParmValue + "+P_EMP_PTY_ID=" + selptyid;
                                    }
                                }
                                if (plantype != "") {
                                    if (ParmValue == "") {
                                        ParmValue = MantaoryList + "+P_PLN_TYP_ID=" + plantype;
                                    }
                                    else {
                                        ParmValue = ParmValue + "+P_PLN_TYP_ID=" + plantype;
                                    }
                                }
                                if (claimtype != "") {
                                    if (ParmValue == "") {
                                        ParmValue = MantaoryList + "+P_FRM_TYP_ID=" + claimtype;
                                    }
                                    else {
                                        ParmValue = ParmValue + "+P_FRM_TYP_ID=" + claimtype;
                                    }
                                }
                                if (benid != "") {
                                    if (ParmValue == "") {
                                        ParmValue = MantaoryList + "+P_BEN_ID=" + benid;
                                    }
                                    else {
                                        ParmValue = ParmValue + "+P_BEN_ID=" + benid;
                                    }
                                }
                                if (inelcode != "") {
                                    if (ParmValue == "") {
                                        ParmValue = MantaoryList + "+P_INE_ID=" + inelcode;
                                    }
                                    else {
                                        ParmValue = ParmValue + "+P_INE_ID=" + inelcode;
                                    }
                                }
                                if (pos != "") {
                                    if (ParmValue == "") {
                                        ParmValue = MantaoryList + "+P_POS_ID=" + pos;
                                    }
                                    else {
                                        ParmValue = ParmValue + "+P_POS_ID=" + pos;
                                    }
                                }
                                if (dxcoderange != "" && icdtype != "") {
                                    if (ParmValue == "") {
                                        ParmValue = MantaoryList + "+P_DX_CODE=" + dxcoderange + "+P_ICD_TYPE=" + icdtype;
                                    }
                                    else {
                                        ParmValue = ParmValue + "+P_DX_CODE=" + dxcoderange + "+P_ICD_TYPE=" + icdtype;
                                    }
                                }
                                if (accruallevel != "") {
                                    if (ParmValue == "") {
                                        ParmValue = MantaoryList + "+P_ACC_LVL_ID=" + accruallevel;
                                    }
                                    else {
                                        ParmValue = ParmValue + "+P_ACC_LVL_ID=" + accruallevel;
                                    }
                                }
                                if (procedurecode != "") {
                                    if (ParmValue == "") {
                                        ParmValue = MantaoryList + "+P_PRC_ID=" + procedurecode;
                                    }
                                    else {
                                        ParmValue = ParmValue + "+P_PRC_ID=" + procedurecode;
                                    }
                                }
                                if (ParmValue == "") {
                                    ParmValue = MantaoryList + "+P_MASK_SSN=" + maskSSN;
                                }
                                else {
                                    ParmValue = ParmValue + "+P_MASK_SSN=" + maskSSN;
                                }
                                PageMethods.RunClaimDetailsByGroupProviderReport(ParmValue, RunReportSuccess, RunReportFailure);
                            }
                        }
                    }

                    PrintValues()
                }

                function RunReportSuccess(retval) {
                    if (retval.split("|")[0] == "SUCCESS") {
                        document.getElementById("<%= hfParam.ClientID %>").value = retval.split("|")[1];
                        $find('<%=rbfile.ClientID %>').click();
                    }
                    else {
                        alert(retval.split("|")[0]);
                        return false;
                    }
                    $find('<%= ralpClmDetByGrpProv.ClientID %>').hide('<%= tblClmDetByGrpProv.ClientID %>');

                }

                function RunReportFailure(retval) {
                    $find('<%= ralpClmDetByGrpProv.ClientID %>').hide('<%= tblClmDetByGrpProv.ClientID %>');
                    alert(retval.get_message());
                }


                function PrintValues() {
                    if (!Page_ClientValidate("vgClmDetByGrpProv")) {
                        return false;
                    }
                    else {

                        var ProviderTIN = $find("<%= rtbProviderTIN.ClientID%>").get_value();
                        if (ProviderTIN != "") {
                            wsReportClaims.GetProvierSSN(ProviderTIN, ProviderSSNSuccess, ProviderSSNFailure)
                        }
                        else {
                            document.getElementById("<%= btnReport.ClientID %>").click();
                        }

                        function ProviderSSNSuccess(Result) {
                            if (Result.split("|")[0] == "SUCCESS") {
                                var ResultCount = Result.split("|")[1]
                                if (ResultCount == 0) {
                                    alert("The Provider TIN is invalid.  Please try again")
                                    return false;
                                }
                                else {
                                    document.getElementById("<%= btnReport.ClientID %>").click();
                                }
                            }
                            else if (Result.split("|")[0] == "ERROR") {
                                alert(Result.split("|")[1])
                                return false;
                            }

                        }
                        function ProviderSSNFailure(Result) {
                            alert(Result.get_message());
                        }
                    }
                    return false
                }


                function rcbClaimType_OnClientSelectedIndexChanged(sender, args) {
                    if (sender.get_value() != "") {
                        var lblBenClsDescription = sender.get_selectedItem().get_attributes().getAttribute("description")
                        $find("<%= rtbClaimFromType.ClientID %>").set_value(lblBenClsDescription);
                    }
                }

                function rcbProcedureCode_OnClientItemsRequesting(sender, args) {
                    sender.trackChanges();
                    args.get_context()["matchStr"] = sender.get_text();
                }

                function rcbProcedureCode_OnClientDropDownClosed(sender, args) {
                    if (sender.get_value() == "") {
                        $find("<%= rcbProcedureCode.ClientID %>").clearSelection();

                    }
                }

            </script>
        </telerik:RadScriptBlock>
        <asp:HiddenField ID="hfSelPtyID" runat="server" />
        <asp:HiddenField ID="hfGrpID" runat="server" />
        <asp:HiddenField ID="hfNetPtyId" runat="server" />
        <asp:HiddenField ID="hfBenId" runat="server" />
        <asp:HiddenField ID="hfInelCode" runat="server" />
        <table id="tblClmDetByGrpProv" runat="server">
            <tr>
                <td valign="top" align="left">
                    <asp:Label ID="lblMandatory" runat="server" Text="Mandatory Parameters">
                    </asp:Label>
                </td>
            </tr>
            <tr>
                <td>
                    <table width="820px">
                        <tr>
                            <td>
                                <table>
                                    <tr>
                                        <td valign="top" align="left" style="width: 120px; padding-left: 30px">
                                            <asp:Label ID="lblGroupNum" runat="server" Text="Group">
                                            </asp:Label>
                                        </td>
                                        <td valign="top" align="left">
                                            <telerik:RadComboBox ID="rcbGroup" runat="server" Width="180px" DropDownWidth="300px"
                                                TabIndex="1" OnClientItemsRequested="rcbGroup_OnClientItemsRequested" AppendDataBoundItems="true"
                                                HighlightTemplatedItems="true" OnClientDropDownOpening="rcbGroup_OnClientDropDownOpening"
                                                OnClientItemsRequesting="rcbGroup_OnClientItemsRequesting" OnClientKeyPressing="rcbGroup_OnClientKeyPressing"
                                                OnClientDropDownClosed="rcbGroup_OnClientDropDownClosed" EnableLoadOnDemand="true"
                                                OnClientSelectedIndexChanged="rcbGroup_OnClientSelectedIndexChanged" MarkFirstMatch="true"
                                                AutoPostBack="false" ChangeTextOnKeyBoardNavigation="true" Filter="Contains">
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
                                                <WebServiceSettings Path="ClaimDetailsByGroupProvider.aspx" Method="GetGroups">
                                                </WebServiceSettings>
                                            </telerik:RadComboBox>
                                            <asp:Label ID="lblGrpReq" runat="server" Text="*" ForeColor="Red">
                                            </asp:Label>
                                        </td>
                                        <td valign="top" align="left">
                                            <telerik:RadTextBox ID="rtbName" runat="server" Width="320px" ReadOnly="true" onkeydown="PreventBackSpaceTemp(this, event);"
                                                ClientEvents-OnKeyPress="RestrictEnterKey">
                                            </telerik:RadTextBox>
                                        </td>
                                    </tr>
                                </table>
                            </td>
                        </tr>
                        <tr>
                            <td>
                                <table>
                                    <tr>
                                        <td valign="top" align="left" style="width: 120px; padding-left: 30px">
                                            <asp:Label ID="lblPaidDateFrom" runat="server" Text="Paid Date From">
                                            </asp:Label>
                                        </td>
                                        <td valign="top" align="left">
                                            <telerik:RadDatePicker ID="rdpPaidDateFrom" runat="server" Width="130px">
                                                <DateInput ID="diPaidDateFrom" runat="server" MaxDate="01-01-3000" MinDate="01-01-1800"
                                                    DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy" TabIndex="2">
                                                    <ClientEvents OnKeyPress="RestrictEnterKey" />
                                                </DateInput>
                                            </telerik:RadDatePicker>
                                            <asp:Label ID="lblReqPaidDateFrom" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                            <br />
                                            <asp:RequiredFieldValidator ID="rfvPaidDateFrom" runat="server" ControlToValidate="rdpPaidDateFrom"
                                                ErrorMessage="Please enter Paid Date From" Display="Dynamic" ForeColor="Red"
                                                ValidationGroup="vgClmDetByGrpProv"></asp:RequiredFieldValidator>
                                        </td>
                                        <td valign="top" align="left" style="width: 80px">
                                            <asp:Label ID="lblPaidDateTo" runat="server" Text="To">
                                            </asp:Label>
                                        </td>
                                        <td valign="top" align="left">
                                            <telerik:RadDatePicker ID="rdpPaidDateTo" runat="server" Culture="en-US" Width="130px">
                                                <DateInput ID="diPaidDateTo" runat="server" MaxDate="01-01-3000" MinDate="01-01-1800"
                                                    DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy" TabIndex="3">
                                                    <ClientEvents OnKeyPress="RestrictEnterKey" />
                                                </DateInput>
                                            </telerik:RadDatePicker>
                                            <asp:Label ID="lblReqPaidDateTo" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                            <br />
                                            <asp:RequiredFieldValidator ID="rfvPaidDateTo" runat="server" ControlToValidate="rdpPaidDateTo"
                                                ErrorMessage="Please enter Paid Date To" Display="Dynamic" ForeColor="Red" ValidationGroup="vgClmDetByGrpProv"></asp:RequiredFieldValidator>
                                            <asp:CompareValidator ID="cvPaidDtTo" runat="server" ControlToCompare="rdpPaidDateFrom"
                                                ForeColor="Red" Type="Date" Display="Dynamic" ValidationGroup="vgClmDetByGrpProv"
                                                ControlToValidate="rdpPaidDateTo" Operator="GreaterThanEqual" ErrorMessage="Paid Date To should be greater than Paid Date From"></asp:CompareValidator>
                                        </td>
                                    </tr>
                                </table>
                            </td>
                        </tr>
                        <tr>
                            <td>
                                <table>
                                    <tr>
                                        <td valign="top" align="left" style="width: 120px; padding-left: 30px">
                                            <asp:Label ID="lblInjuryDateFrom" runat="server" Text="Injury Date From">
                                            </asp:Label>
                                        </td>
                                        <td valign="top" align="left">
                                            <telerik:RadDatePicker ID="rdpInjuryDateFrom" runat="server" Width="130px">
                                                <DateInput ID="diInjuryDateFrom" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                                                    TabIndex="4" MaxDate="01-01-3000" MinDate="01-01-1800">
                                                    <ClientEvents OnKeyPress="RestrictEnterKey" />
                                                </DateInput>
                                            </telerik:RadDatePicker>
                                            <asp:Label ID="lblReqInjuryDateFrom" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                            <br />
                                            <asp:RequiredFieldValidator ID="rfvInjuryDateFrom" runat="server" ControlToValidate="rdpInjuryDateFrom"
                                                ErrorMessage="Please enter Injury Date From" Display="Dynamic" ForeColor="Red"
                                                ValidationGroup="vgClmDetByGrpProv"></asp:RequiredFieldValidator>
                                        </td>
                                        <td valign="top" align="left" style="width: 80px">
                                            <asp:Label ID="lblInjuryDateTo" runat="server" Text="To">
                                            </asp:Label>
                                        </td>
                                        <td valign="top" align="left">
                                            <telerik:RadDatePicker ID="rdpInjuryDateTo" runat="server" Culture="en-US" Width="130px">
                                                <DateInput ID="diInjuryDateTo" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                                                    TabIndex="5" MaxDate="01-01-3000" MinDate="01-01-1800">
                                                    <ClientEvents OnKeyPress="RestrictEnterKey" />
                                                </DateInput>
                                            </telerik:RadDatePicker>
                                            <asp:Label ID="lblReqInjuryDateTo" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                            <br />
                                            <asp:RequiredFieldValidator ID="rfvInjuryDateTo" runat="server" ControlToValidate="rdpInjuryDateTo"
                                                ErrorMessage="Please enter Injury Date To" Display="Dynamic" ForeColor="Red"
                                                ValidationGroup="vgClmDetByGrpProv"></asp:RequiredFieldValidator>
                                            <asp:CompareValidator ID="cvInjuredDate" runat="server" ControlToCompare="rdpInjuryDateFrom"
                                                ForeColor="Red" Type="Date" Display="Dynamic" ValidationGroup="vgClmDetByGrpProv"
                                                ControlToValidate="rdpInjuryDateTo" Operator="GreaterThanEqual" ErrorMessage="Injury Date To should be greater than Injury Date From"></asp:CompareValidator>
                                        </td>
                                    </tr>
                                </table>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
            <tr>
                <td style="padding-top: 15px">
                    <asp:Label ID="lblOptionalHdr" runat="server" Text="Optional Parameters"></asp:Label>
                </td>
            </tr>
            <tr>
                <td>
                    <table width="820px">
                        <tr>
                            <td>
                                <table>
                                    <tr>
                                        <td valign="top" align="left" style="width: 120px; padding-left: 30px">
                                            <asp:Label ID="lblInCurredDateFrom" runat="server" Text="Incurred Date From">
                                            </asp:Label>
                                        </td>
                                        <td valign="top" align="left">
                                            <telerik:RadDatePicker ID="rdpIncurredDateFrom" runat="server" Width="130px">
                                                <DateInput ID="diIncurredDateFrom" runat="server" MaxDate="01-01-3000" MinDate="01-01-1800"
                                                    DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy" TabIndex="6">
                                                    <ClientEvents OnKeyPress="RestrictEnterKey" />
                                                </DateInput>
                                            </telerik:RadDatePicker>
                                        </td>
                                        <td width="6px">
                                        </td>
                                        <td valign="top" align="left" style="width: 80px">
                                            <asp:Label ID="lblIncurredTo" runat="server" Text="To">
                                            </asp:Label>
                                        </td>
                                        <td valign="top" align="left">
                                            <telerik:RadDatePicker ID="rdpIncurredDateTo" runat="server" Culture="en-US" Width="130px">
                                                <DateInput ID="diIncurredDateTo" runat="server" MaxDate="01-01-3000" MinDate="01-01-1800"
                                                    DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy" TabIndex="7">
                                                    <ClientEvents OnKeyPress="RestrictEnterKey" />
                                                </DateInput>
                                            </telerik:RadDatePicker>
                                            <br />
                                            <asp:CompareValidator ID="cvIncurredDate" runat="server" ControlToCompare="rdpIncurredDateFrom"
                                                ForeColor="Red" Type="Date" Display="Dynamic" ValidationGroup="vgClmDetByGrpProv"
                                                ControlToValidate="rdpIncurredDateTo" Operator="GreaterThanEqual" ErrorMessage="Incurred Date To should be greater than Incurred Date From"></asp:CompareValidator>
                                        </td>
                                    </tr>
                                </table>
                            </td>
                        </tr>
                        <tr>
                            <td>
                                <table>
                                    <tr>
                                        <td valign="top" align="left" style="width: 120px; padding-left: 30px">
                                            <asp:Label ID="lblReceivedDate" runat="server" Text="Received Date From">
                                            </asp:Label>
                                        </td>
                                        <td valign="top" align="left">
                                            <telerik:RadDatePicker ID="rdpReceivedDateFrom" runat="server" Width="130px">
                                                <DateInput ID="diReceivedDateFrom" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                                                    TabIndex="8" MaxDate="01-01-3000" MinDate="01-01-1800">
                                                    <ClientEvents OnKeyPress="RestrictEnterKey" />
                                                </DateInput>
                                            </telerik:RadDatePicker>
                                        </td>
                                        <td width="6px">
                                        </td>
                                        <td valign="top" align="left" style="width: 80px">
                                            <asp:Label ID="lblReceivedDateTo" runat="server" Text="To"></asp:Label>
                                        </td>
                                        <td valign="top" align="left">
                                            <telerik:RadDatePicker ID="rdpReceivedDateTo" runat="server" Culture="en-US" Width="130">
                                                <DateInput ID="diTo" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                                                    TabIndex="9" MaxDate="01-01-3000" MinDate="01-01-1800">
                                                    <ClientEvents OnKeyPress="RestrictEnterKey" />
                                                </DateInput>
                                            </telerik:RadDatePicker>
                                            <br />
                                            <asp:CompareValidator ID="cvReceivedDate" runat="server" ControlToCompare="rdpReceivedDateFrom"
                                                ForeColor="Red" Type="Date" Display="Dynamic" ValidationGroup="vgClmDetByGrpProv"
                                                ControlToValidate="rdpReceivedDateTo" Operator="GreaterThanEqual" ErrorMessage="Received Date To should be greater than Received Date From"></asp:CompareValidator>
                                        </td>
                                    </tr>
                                </table>
                            </td>
                        </tr>
                        <tr>
                            <td>
                                <table>
                                    <tr>
                                        <td valign="top" align="left" style="width: 120px; padding-left: 30px">
                                            <asp:Label ID="lblNetwork" runat="server" Text="Network">
                                            </asp:Label>
                                        </td>
                                        <td valign="top" align="left">
                                            <UC:ucCBNetworks ID="ucCBNetworks" runat="server" />
                                        </td>
                                    </tr>
                                </table>
                            </td>
                        </tr>
                        <tr>
                            <td>
                                <table>
                                    <tr>
                                        <td valign="top" align="left" style="width: 120px; padding-left: 30px">
                                            <asp:Label ID="lblProvTin" runat="server" Text="Provider TIN">
                                            </asp:Label>
                                        </td>
                                        <td valign="top" align="left">
                                            <telerik:RadTextBox ID="rtbProviderTIN" runat="server" Width="130px" TabIndex="11"
                                                ClientEvents-OnValueChanged="rtbProviderTIN_OnValueChanged" ClientEvents-OnKeyPress="RestrictEnterKey">
                                            </telerik:RadTextBox>
                                        </td>
                                    </tr>
                                </table>
                            </td>
                        </tr>
                        <tr>
                            <td>
                                <table>
                                    <tr>
                                        <td valign="top" align="left" style="width: 120px; padding-left: 30px">
                                            <asp:Label ID="lblProvState" runat="server" Text="Provider State">
                                            </asp:Label>
                                        </td>
                                        <td valign="top" align="left" width="140px">
                                            <telerik:RadTextBox ID="rtbProviderState" runat="server" Width="130px" TabIndex="12"
                                                Style="text-transform: uppercase" ClientEvents-OnKeyPress="RestrictEnterKey">
                                            </telerik:RadTextBox>
                                        </td>
                                        <td valign="top" align="left" style="width: 80px;">
                                            <asp:Label ID="lblProvZip" runat="server" Text="Provider Zip">
                                            </asp:Label>
                                        </td>
                                        <td valign="top" align="left">
                                            <telerik:RadTextBox ID="rtbProviderZip" runat="server" Width="130px" TabIndex="13"
                                                ClientEvents-OnKeyPress="RestrictEnterKey">
                                            </telerik:RadTextBox>
                                        </td>
                                    </tr>
                                </table>
                            </td>
                        </tr>
                        <tr>
                            <td>
                                <table>
                                    <tr>
                                        <td valign="top" align="left" style="width: 120px; padding-left: 30px">
                                            <asp:Label ID="lblEmpSSN" runat="server" Text="Emp SSN">
                                            </asp:Label>
                                        </td>
                                        <td valign="top" align="left" width="140px">
                                            <telerik:RadComboBox ID="rcbParties" runat="server" Width="130px" OnClientKeyPressing="rcbParties_OnClientKeyPressing"
                                                AutoPostBack="false" OnClientItemsRequesting="rcbParties_OnClientItemsRequesting"
                                                TabIndex="14" OnClientItemsRequested="rcbParties_OnClientItemsRequested" OnClientDropDownClosed="rcbParties_OnClientDropDownClosed"
                                                OnClientSelectedIndexChanged="rcbParties_OnClientSelectedIndexChanged" DropDownWidth="500px"
                                                EnableLoadOnDemand="true">
                                                <WebServiceSettings Path="~/wsReportClaims.asmx" Method="GetRepParties">
                                                </WebServiceSettings>
                                                <HeaderTemplate>
                                                    <table width="470px">
                                                        <tr>
                                                            <td align="left" style="width: 110px;">
                                                                <asp:Label ID="lblPartyNum" runat="server" Text="SSN">
                                                                </asp:Label>
                                                            </td>
                                                            <td align="left" style="width: 170px;">
                                                                <asp:Label ID="lblName" runat="server" Text="Name">
                                                                </asp:Label>
                                                            </td>
                                                            <td align="left" style="width: 100px;">
                                                                <asp:Label ID="lblDOB" runat="server" Text="DOB">
                                                                </asp:Label>
                                                            </td>
                                                            <td align="left" style="width: 90px;">
                                                                <asp:Label ID="lblGender" runat="server" Text="Gender">
                                                                </asp:Label>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </HeaderTemplate>
                                                <ClientItemTemplate>
                                                        <table width="470px">
                                                            <tr>
                                                                <td align="left" valign="top" style="width: 110px;">
                                                                    #= Text #
                                                                </td>
                                       
                                                                <td align="left" valign="top" style="width: 170px; white-space: normal;">
                                                                    #= Attributes.PartyName #
                                                                </td>
                                                                <td align="left" valign="top" style="width: 100px">
                                                                    #= Attributes.birth_date #
                                                                </td>
                                                                <td align="left" valign="top" style="width: 90px">
                                                                    #= Attributes.gender #
                                                                </td>
                                                            </tr>
                                                        </table>
                                                </ClientItemTemplate>
                                            </telerik:RadComboBox>
                                        </td>
                                        <td valign="top" align="left" style="width: 80px; padding-right: 3px;">
                                            <asp:Label ID="lblName" runat="server" Text="Emp Name">
                                            </asp:Label>
                                        </td>
                                        <td valign="top" align="left">
                                            <telerik:RadTextBox ID="rtbEmpName" runat="server" Width="305px" ReadOnly="true"
                                                onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                                            </telerik:RadTextBox>
                                        </td>
                                    </tr>
                                </table>
                            </td>
                        </tr>
                        <tr>
                            <td>
                                <table>
                                    <tr>
                                        <td valign="top" align="left" style="width: 120px; padding-left: 30px">
                                            <asp:Label ID="lblPlan" runat="server" Text="Plan">
                                            </asp:Label>
                                        </td>
                                        <td valign="top" align="left" width="140px">
                                            <telerik:RadComboBox ID="rcbPlanTypes" runat="server" MarkFirstMatch="true" HighlightTemplatedItems="true"
                                                Filter="StartsWith" AppendDataBoundItems="true" Height="200px" EmptyMessage=""
                                                OnClientKeyPressing="rcbParties_OnClientKeyPressing" TabIndex="15" AutoPostBack="false"
                                                EnableLoadOnDemand="true" OnClientItemsRequesting="rcbPlanTypes_OnClientItemsRequesting"
                                                OnClientItemsRequested="rcbParties_OnClientItemsRequested" OnClientDropDownClosed="rcbPlanTypes_OnClientDropDownClosed"
                                                Width="130px" DropDownWidth="150px">
                                                <WebServiceSettings Path="~/wsReportClaims.asmx" Method="GetPlanTypes">
                                                </WebServiceSettings>
                                                <HeaderTemplate>
                                                    <table width="120px">
                                                        <tr>
                                                            <td valign="top" align="left" style="width: 120px">
                                                                <asp:Label ID="lblPlnTYpe" runat="server" Text="Plan Type"></asp:Label>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </HeaderTemplate>
                                                <ClientItemTemplate>
                                                        <table width="120px">
                                                            <tr>
                                                                <td align="left" valign="top" style="width: 120px;">
                                                                    #= Text #
                                                                </td>
                                                            </tr>
                                                        </table>
                                                </ClientItemTemplate>
                                            </telerik:RadComboBox>
                                        </td>
                                        <td valign="top" align="left" style="width: 80px; padding-right: 3px;">
                                            <asp:Label ID="lblClaim" runat="server" Text="Claim Type">
                                            </asp:Label>
                                        </td>
                                        <td valign="top" align="left">
                                            <telerik:RadComboBox ID="rcbClaimType" runat="server" MarkFirstMatch="true" HighlightTemplatedItems="true"
                                                OnClientKeyPressing="rcbParties_OnClientKeyPressing" Filter="StartsWith" AutoPostBack="false"
                                                EnableLoadOnDemand="true" OnClientItemsRequesting="rcbClaimType_OnClientItemsRequesting"
                                                OnClientDropDownClosed="rcbClaimType_OnClientDropDownClosed" AppendDataBoundItems="true"
                                                OnClientItemsRequested="rcbParties_OnClientItemsRequested" TabIndex="16" OnClientSelectedIndexChanged="rcbClaimType_OnClientSelectedIndexChanged"
                                                Height="200px" EmptyMessage="" Width="140px" DropDownWidth="330px">
                                                <WebServiceSettings Path="~/wsReportClaims.asmx" Method="GetClaimFormTypes">
                                                </WebServiceSettings>
                                                <HeaderTemplate>
                                                    <table width="300px">
                                                        <tr>
                                                            <td valign="top" align="left" style="width: 120px">
                                                                <asp:Label ID="lblfrmTyp" runat="server" Text="Form Type"></asp:Label>
                                                            </td>
                                                            <td valign="top" align="left" style="width: 180px">
                                                                <asp:Label ID="lblDescHdr" runat="server" Text="Description"></asp:Label>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </HeaderTemplate>
                                                <ClientItemTemplate>
                                                        <table width="300px">
                                                            <tr>
                                                                <td align="left" valign="top" style="width: 120px;">
                                                                    #= Text #
                                                                </td>
                                       
                                                                <td align="left" valign="top" style="width: 180px; white-space: normal;">
                                                                    #= Attributes.description #
                                                                </td>
                                                            </tr>
                                                        </table>
                                                </ClientItemTemplate>
                                            </telerik:RadComboBox>
                                        </td>
                                        <td valign="top" align="left">
                                            <telerik:RadTextBox ID="rtbClaimFromType" runat="server" ReadOnly="true" onkeydown="PreventBackSpaceTemp(this, event);"
                                                ClientEvents-OnKeyPress="RestrictEnterKey">
                                            </telerik:RadTextBox>
                                        </td>
                                    </tr>
                                </table>
                            </td>
                        </tr>
                        <tr>
                            <td>
                                <table>
                                    <tr>
                                        <td valign="top" align="left" style="width: 120px; padding-left: 30px">
                                            <asp:Label ID="lblBenCode" runat="server" Text="Benefit">
                                            </asp:Label>
                                        </td>
                                        <td valign="top" align="left" width="140px">
                                            <telerik:RadComboBox ID="rcbBenefitCodes" runat="server" Width="130px" OnClientKeyPressing="rcbParties_OnClientKeyPressing"
                                                AutoPostBack="false" OnClientItemsRequesting="rcbBenefitCodes_OnClientItemsRequesting"
                                                TabIndex="17" MarkFirstMatch="true" OnClientItemsRequested="rcbParties_OnClientItemsRequested"
                                                Filter="StartsWith" DropDownWidth="500px" EnableLoadOnDemand="true">
                                                <WebServiceSettings Path="~/wsReportClaims.asmx" Method="GetBenefitCode">
                                                </WebServiceSettings>
                                                <HeaderTemplate>
                                                    <table width="410px">
                                                        <tr>
                                                            <td align="left" style="width: 110px;">
                                                                <asp:Label ID="lblBenCodeHdr" runat="server" Text="Benefit Code">
                                                                </asp:Label>
                                                            </td>
                                                            <td align="left" style="width: 300px;">
                                                                <asp:Label ID="lblBenCodeDesc" runat="server" Text="Description">
                                                                </asp:Label>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </HeaderTemplate>
                                                <ClientItemTemplate>
                                                        <table width="410px">
                                                            <tr>
                                                                <td align="left" valign="top" style="width: 110px;">
                                                                    #= Text #
                                                                </td>
                                       
                                                                <td align="left" valign="top" style="width: 300px; white-space: normal;">
                                                                    #= Attributes.description #
                                                                </td>
                                                            </tr>
                                                        </table>
                                                </ClientItemTemplate>
                                            </telerik:RadComboBox>
                                        </td>
                                        <td valign="top" align="left" style="width: 80px; padding-right: 3px;">
                                            <asp:Label ID="lblInelCode" runat="server" Text="Inel Code">
                                            </asp:Label>
                                        </td>
                                        <td valign="top" align="right">
                                            <telerik:RadComboBox ID="rcbIneligbleCode" runat="server" Width="140px" OnClientKeyPressing="rcbParties_OnClientKeyPressing"
                                                AutoPostBack="false" OnClientItemsRequesting="rcbIneligbleCode_OnClientItemsRequesting"
                                                TabIndex="18" OnClientItemsRequested="rcbParties_OnClientItemsRequested" MarkFirstMatch="true"
                                                Filter="StartsWith" DropDownWidth="500px" EnableLoadOnDemand="true">
                                                <WebServiceSettings Path="~/wsReportClaims.asmx" Method="GetIneligibleCode">
                                                </WebServiceSettings>
                                                <HeaderTemplate>
                                                    <table width="410px">
                                                        <tr>
                                                            <td align="left" style="width: 110px;">
                                                                <asp:Label ID="lblBenCodeHdr" runat="server" Text="Code">
                                                                </asp:Label>
                                                            </td>
                                                            <td align="left" style="width: 300px;">
                                                                <asp:Label ID="lblBenCodeDesc" runat="server" Text="Comment">
                                                                </asp:Label>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </HeaderTemplate>
                                                <ClientItemTemplate>
                                                        <table width="410px">
                                                            <tr>
                                                                <td align="left" valign="top" style="width: 110px;">
                                                                    #= Text #
                                                                </td>
                                       
                                                                <td align="left" valign="top" style="width: 300px; white-space: normal;">
                                                                    #= Attributes.Ine_comment #
                                                                </td>
                                                            </tr>
                                                        </table>
                                                </ClientItemTemplate>
                                            </telerik:RadComboBox>
                                        </td>
                                    </tr>
                                </table>
                            </td>
                        </tr>
                        <tr>
                            <td>
                                <table>
                                    <tr>
                                        <td valign="top" align="left" style="width: 120px; padding-left: 30px">
                                            <asp:Label ID="lblProcCode" runat="server" Text="Procedure Code">
                                            </asp:Label>
                                        </td>
                                        <td valign="top" align="left" width="140px">
                                            <telerik:RadComboBox ID="rcbProcedureCode" runat="server" Width="130px" MarkFirstMatch="true"
                                                OnClientKeyPressing="rcbParties_OnClientKeyPressing" EmptyMessage="" HighlightTemplatedItems="true"
                                                OnClientItemsRequested="rcbParties_OnClientItemsRequested" AutoPostBack="false"
                                                EnableLoadOnDemand="true" OnClientItemsRequesting="rcbProcedureCode_OnClientItemsRequesting"
                                                TabIndex="19" Filter="StartsWith" DropDownWidth="550px" OnClientDropDownClosed="rcbProcedureCode_OnClientDropDownClosed">
                                                <WebServiceSettings Path="~/wsReportClaims.asmx" Method="GetProccodes">
                                                </WebServiceSettings>
                                                <HeaderTemplate>
                                                    <table width="410px">
                                                        <tr>
                                                            <td align="left" style="width: 110px;">
                                                                <asp:Label ID="lblhdrCode" runat="server" Text="Code">
                                                                </asp:Label>
                                                            </td>
                                                            <td align="left" style="width: 340px;">
                                                                <asp:Label ID="lblprcDesc" runat="server" Text="Description">
                                                                </asp:Label>
                                                            </td>
                                                            <td align="left" style="width: 70px;">
                                                                <asp:Label ID="lblDOB" runat="server" Text="Type">
                                                                </asp:Label>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </HeaderTemplate>
                                                <ClientItemTemplate>
                                                     <table width="410px">
                                                            <tr>
                                                                <td align="left" valign="top" style="width: 110px;">
                                                                    #= Text #
                                                                </td>
                                       
                                                                <td align="left" valign="top" style="width: 340px">
                                                                    #= Attributes.description #
                                                                </td>
                                                                <td align="left" valign="top" style="width: 70px">
                                                                    #= Attributes.Prc_type #
                                                                </td>
                                                            </tr>
                                                     </table>
                                                </ClientItemTemplate>
                                            </telerik:RadComboBox>
                                        </td>
                                        <td valign="top" align="left" style="width: 80px; padding-right: 3px;">
                                            <asp:Label ID="lblPOS" runat="server" Text="POS">
                                            </asp:Label>
                                        </td>
                                        <td valign="top" align="right">
                                            <telerik:RadComboBox ID="rcbPOS" runat="server" Width="140px" MarkFirstMatch="true"
                                                OnClientKeyPressing="rcbParties_OnClientKeyPressing" EmptyMessage="" HighlightTemplatedItems="true"
                                                AutoPostBack="false" EnableLoadOnDemand="true" OnClientItemsRequesting="rcbPOS_OnClientItemsRequesting"
                                                OnClientItemsRequested="rcbParties_OnClientItemsRequested" TabIndex="20" Filter="StartsWith"
                                                DropDownWidth="130px" OnClientDropDownClosed="rcbPOS_OnClientDropDownClosed">
                                                <WebServiceSettings Path="~/wsReportClaims.asmx" Method="GetPlaceofServices">
                                                </WebServiceSettings>
                                                <HeaderTemplate>
                                                    <table width="410px">
                                                        <tr>
                                                            <td align="left" style="width: 100px;">
                                                                <asp:Label ID="lblPoSHdr" runat="server" Text="Place of Srv">
                                                                </asp:Label>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </HeaderTemplate>
                                                <ClientItemTemplate>
                                                      <table width="100px">
                                                            <tr>
                                                                <td align="left" valign="top" style="width: 100px;">
                                                                    #= Text #
                                                                </td>
                                                            </tr>
                                                        </table>
                                                </ClientItemTemplate>
                                            </telerik:RadComboBox>
                                        </td>
                                    </tr>
                                </table>
                            </td>
                        </tr>
                        <tr>
                            <td>
                                <table>
                                    <tr>
                                        <td valign="top" align="left" style="width: 120px; padding-left: 30px">
                                            <asp:Label ID="lblICDType" runat="server" Text="DX Code Type">
                                            </asp:Label>
                                        </td>
                                        <td valign="top" align="left">
                                            <telerik:RadComboBox ID="rcbICDType" runat="server" Width="130px" MarkFirstMatch="true"
                                                TabIndex="23" HighlightTemplatedItems="true" Filter="StartsWith" DropDownWidth="130px">
                                                <Items>
                                                    <telerik:RadComboBoxItem Text="ICD09" Value="ICD09" Selected="true" />
                                                    <telerik:RadComboBoxItem Text="ICD10" Value="ICD10" />
                                                </Items>
                                            </telerik:RadComboBox>
                                        </td>
                                    </tr>
                                </table>
                            </td>
                        </tr>
                        <tr>
                            <td>
                                <table>
                                    <tr>
                                        <td valign="top" align="left" style="width: 120px; padding-left: 30px">
                                            <asp:Label ID="lblDXRange" runat="server" Text="DX Code Range">
                                            </asp:Label>
                                        </td>
                                        <td valign="top" align="left" width="140px">
                                            <telerik:RadTextBox ID="rtbDxCodeRange" runat="server" Width="130px" TabIndex="24"
                                                ClientEvents-OnKeyPress="RestrictEnterKey">
                                            </telerik:RadTextBox>
                                        </td>
                                        <td valign="top" align="left" style="width: 80px; padding-right: 3px;">
                                            <asp:Label ID="lblAccLevel" runat="server" Text="Accr Level">
                                            </asp:Label>
                                        </td>
                                        <td valign="top" align="left">
                                            <telerik:RadComboBox ID="rcbAccrualLevel" runat="server" Width="130px" OnClientKeyPressing="rcbParties_OnClientKeyPressing"
                                                HighlightTemplatedItems="true" MarkFirstMatch="true" Filter="StartsWith" DropDownWidth="160px"
                                                OnClientDropDownClosed="rcbAccrualLevel_OnClientDropDownClosed" AutoPostBack="false"
                                                OnClientItemsRequested="rcbParties_OnClientItemsRequested" TabIndex="25" EnableLoadOnDemand="true"
                                                OnClientItemsRequesting="rcbAccrualLevel_OnClientItemsRequesting" EmptyMessage="">
                                                <WebServiceSettings Path="~/wsReportClaims.asmx" Method="GetAccurualLevel">
                                                </WebServiceSettings>
                                                <HeaderTemplate>
                                                    <table width="130px">
                                                        <tr>
                                                            <td align="left" style="width: 130px;">
                                                                <asp:Label ID="lblAccLevel" runat="server" Text="Accrual Level">
                                                                </asp:Label>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </HeaderTemplate>
                                                <ClientItemTemplate>
                                                        <table width="130px">
                                                            <tr>
                                                                <td align="left" valign="top" style="width: 130px;">
                                                                    #= Text #
                                                                </td>
                                                            </tr>
                                                        </table>
                                                </ClientItemTemplate>
                                            </telerik:RadComboBox>
                                        </td>
                                    </tr>
                                </table>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
            <tr runat="server">
                <td style="padding-top: 10px">
                    <table width="820px">
                        <tr>
                            <td valign="top" colspan="2" style="padding-left: 30px;">
                                <asp:CheckBox ID="cbMaskSSN" runat="server" Checked="false" TabIndex="26" Text=" Mask SSN ?"
                                    Style="vertical-align: top;" />
                            </td>
                            <td align="right" valign="top" runat="server">
                                <telerik:RadButton ID="rbPrintPDF" runat="server" Text="Print ( pdf )" ValidationGroup="vgClmDetByGrpProv"
                                    TabIndex="27" AutoPostBack="false" OnClientClicking="rbPrint_OnClientClicking"
                                    OnClientClicked="rbPrintPDF_OnClientClicked" Font-Bold="true" Width="90px">
                                </telerik:RadButton>
                                <asp:Button ID="btnReport" runat="server" Style="display: none" />
                                <telerik:RadButton ID="rbPrintXLS" runat="server" Text="Print ( xls )" ValidationGroup="vgClmDetByGrpProv"
                                    TabIndex="28" AutoPostBack="false" OnClientClicking="rbPrint_OnClientClicking"
                                    OnClientClicked="rbPrintXLS_OnClientClicked" Font-Bold="true" Width="90px">
                                </telerik:RadButton>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
        </table>
        <asp:HiddenField ID="hfParam" runat="server" Value="" />
        <telerik:RadButton ID="rbFile" runat="server" Style="display: none;">
        </telerik:RadButton>
    </div>
    </form>
</body>
</html>
