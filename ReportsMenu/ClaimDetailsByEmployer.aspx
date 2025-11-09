<%@ Page Language="VB" AutoEventWireup="false" CodeFile="ClaimDetailsByEmployer.aspx.vb"
    Inherits="ReportsMenu_ClaimDetailsByEmployer" %>

<%@ Register Src="~/Tools/ucGroupForGrid.ascx" TagName="ucGroupForGrid" TagPrefix="UC" %>
<%@ Register Src="~/Tools/ucCBNetworks.ascx" TagName="ucCBNetworks" TagPrefix="UC" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="fmClmDetByEmp" runat="server">
    <telerik:RadScriptManager ID="rsmClmDetByEmp" runat="server" EnablePageMethods="true" AsyncPostBackTimeout="9000">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
            </asp:ScriptReference>
        </Scripts>
    </telerik:RadScriptManager>
    <telerik:RadAjaxLoadingPanel ID="ralpClmDetByEmp" runat="server" BackgroundPosition="Center"
        IsSticky="false">
    </telerik:RadAjaxLoadingPanel>
    <div>
        <telerik:RadScriptBlock ID="rsbClaimDetByProvider" runat="server">
            <script type="text/javascript">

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

                function rcbGroup_SelectedIndexChanged(sender, args) {
                    if (sender.get_selectedItem() != null) {
                        var grpname = sender.get_selectedItem().get_attributes().getAttribute("name");
                        $find("<%= rtbGroupName.ClientID %>").set_value(grpname);
                        document.getElementById("<%= hfGrpID.ClientID %>").value = sender.get_selectedItem().get_value();
                    }
                }

                function rcbGroup_OnClientTextChange(sender, args) {
                    if (sender.get_value() == "") {
                        $find("<%= rtbGroupName.ClientID %>").clear();
                        document.getElementById("<%= hfGrpID.ClientID %>").value = "";
                    }
                }

                function rcbParties_OnClientItemsRequesting(sender, args) {
                    args.get_context()["matchStr"] = sender.get_text();
                }


                function rcbParties_OnClientItemsRequested(sender, args) {
                    if (sender.get_items().get_count() != 0) {
                        if (sender.get_items().getItem(0).get_text() != "Error" && sender.get_items().getItem(0).get_text() != "Session Expired") {
                            var item = sender.findItemByValue(sender.get_value());
                            if (item != null) {
                                item.select();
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
                                    alert(sender.get_items().getItem(0).get_attributes().getAttribute("ErrorMsg"));
                                    return false;
                                }
                            }
                        }
                    }
                }

                function rcbParties_OnClientKeyPressing(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        if (args.get_domEvent().keyCode == "9") {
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
                        document.getElementById("<%= hfSelPtyID.ClientID %>").value = sender.get_selectedItem().get_value();
                        var EmpName = sender.get_selectedItem().get_attributes().getAttribute("PartyName");
                        $find("<%= rtbEmpName.ClientID %>").set_value(EmpName);
                    }
                }

                function rcbParties_OnClientTextChange(sender, args) {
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

                function rcbBenefitCodes_OnClientSelectedIndexChanged(sender, args) {
                    if (sender.get_selectedItem() != null) {
                        document.getElementById("<%= hfBenId.ClientID %>").value = sender.get_selectedItem().get_value();
                    }
                }

                function rcbBenefitCodes_OnClientTextChange(sender, args) {
                    if (sender.get_value() == "") {
                        document.getElementById("<%= hfBenId.ClientID %>").value = "";
                    }
                }

                function rcbIneligbleCode_OnClientSelectedIndexChanged(sender, args) {
                    if (sender.get_selectedItem() != null) {
                        document.getElementById("<%= hfInelCode.ClientID %>").value = sender.get_selectedItem().get_value();
                    }
                }

                function rcbIneligbleCode_OnClientTextChange(sender, args) {
                    if (sender.get_value() == "") {
                        document.getElementById("<%= hfInelCode.ClientID %>").value = "";
                    }
                }

                function OnValueChanged(sender, args) {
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
                            alert(Result.split("|")[1])
                            return false;
                        }

                    }
                    function ProviderSSNFailure(Result) {
                        alert(Result.get_message());
                    }
                }


                function rbPrint_OnClientClicking(sender, args) {
                    var InjuryDtFrom = $find("<%= rdpInjurDateFrom.ClientID%>").get_selectedDate();
                    var InjuryDtTo = $find("<%= rdpInjurDateTo.ClientID%>").get_selectedDate();
                    var IncurredDtFrom = $find("<%= rdpIncurDateFrom.ClientID%>").get_selectedDate();
                    var IncurredDtTo = $find("<%= rdpIncurrDateTo.ClientID%>").get_selectedDate();
                    var ReceivedDatFrom = $find("<%= rdpReceivedDate.ClientID%>").get_selectedDate();
                    var ReceivedToDate = $find("<%= rdpReceivedTo.ClientID%>").get_selectedDate();

                    if (document.getElementById("<%= hfGrpID.ClientID %>").value == "") {
                        alert("Please select Group")
                        args.set_cancel(true);
                    }
                    else if ((InjuryDtFrom == null) && (InjuryDtTo != null)) {
                        alert("Please enter both Injury Date From and To")
                        args.set_cancel(true);
                    }
                    else if ((InjuryDtFrom != null) && (InjuryDtTo == null)) {
                        alert("Please enter both Injury Date From and To")
                        args.set_cancel(true);
                    }
                    else if ((IncurredDtFrom == null) && (IncurredDtTo != null)) {
                        alert("Please enter both Incurred Date From and To")
                        args.set_cancel(true);
                    }
                    else if ((IncurredDtFrom != null) && (IncurredDtTo == null)) {
                        alert("Please enter both Incurred Date From and To")
                        args.set_cancel(true);
                    }
                    else if ((ReceivedDatFrom == null) && (ReceivedToDate != null)) {
                        alert("Please enter both Received Date From and To")
                        args.set_cancel(true);
                    }
                    else if ((ReceivedDatFrom != null) && (ReceivedToDate == null)) {
                        alert("Please enter both Received Date From and To")
                        args.set_cancel(true);
                    }
                }


                function rbPrintXLS_OnClientClicked(sender, args) {    
                   if ($find("<%= ucGroupForGrid.ClientID%>" + "_rcbGroup").get_value() != null) {
                        if ($find("<%= rdpPaidDateFrom.ClientID%>").get_selectedDate() != null && $find("<%= rdpPaidDtTo.ClientID%>").get_selectedDate() != null) {
                            $find("<%= ralpClmDetByEmp.ClientID%>").show("<%= tblclmdetailbyemp.ClientID%>");
                            var paiddatefrom = $find("<%= rdpPaidDateFrom.ClientID%>").get_selectedDate();
                            var paiddateto = $find("<%= rdpPaidDtTo.ClientID%>").get_selectedDate();
                            var grpid = document.getElementById("<%= hfGrpID.ClientID%>").value;
                            var MantaoryList = "";
                            var ParmValue = "";
                            MantaoryList = "+P_GRP_ID=" + grpid + "+P_PAID_DATE_FROM=" + paiddatefrom.format("MM-dd-yyyy") + "+P_PAID_DATE_TO=" + paiddateto.format("MM-dd-yyyy");
                            var injurydatefrom = $find("<%= rdpInjurDateFrom.ClientID%>").get_selectedDate();
                            var injurydateto = $find("<%= rdpInjurDateTo.ClientID%>").get_selectedDate();
                            var incurdatefrom = $find("<%= rdpIncurDateFrom.ClientID%>").get_selectedDate();
                            var incurdateto = $find("<%= rdpIncurrDateTo.ClientID%>").get_selectedDate();
                            var receiveddate = $find("<%= rdpReceivedDate.ClientID%>").get_selectedDate();
                            var receivedto = $find("<%= rdpReceivedTo.ClientID%>").get_selectedDate();
                            var netptyid = document.getElementById("<%= hfNetPtyId.ClientID%>").value;
                            var providertin = $find("<%= rtbProviderTIN.ClientID%>").get_value();
                            var providerstate = $find("<%= rtbProviderState.ClientID%>").get_value().toUpperCase();
                            var providerzip = $find("<%= rtbProviderZip.ClientID%>").get_value();
                            var selptyid = document.getElementById("<%= hfSelPtyID.ClientID%>").value;
                            var plantype = $find("<%= rcbPlanTypes.ClientID%>").get_value();
                            var claimtype = $find("<%= rcbClaimType.ClientID%>").get_value();
                            var benid = document.getElementById("<%= hfBenId.ClientID%>").value;
                            var inelcode = document.getElementById("<%= hfInelCode.ClientID%>").value;
                            var pos = $find("<%= rcbPOS.ClientID%>").get_value();
                            var dxcoderange = $find("<%= rtbDxCodeRange.ClientID%>").get_value();
                            var icdtype = $find("<%= rcbICDType.ClientID%>").get_value();
                            var accruallevel = $find("<%= rcbAccrualLevel.ClientID%>").get_value();
                            var procedurecode = $find("<%= rcbProcedureCode.ClientID%>").get_value();
                            var maskSSN;
                            var trdxparam = "+P_FOR_EXCEL=Y" + "+P_REP_LOC_ID=";
                            if (document.getElementById("<%= cbMaskSSN.ClientID %>").checked == true)
                                maskSSN = "Y";
                            else
                                maskSSN = "N";                                                                                    
                            if (injurydatefrom != null && injurydateto != null) {
                                if (ParmValue == "") {
                                    ParmValue = MantaoryList + "+P_INJURY_DATE_FROM=" + injurydatefrom.format("MM-dd-yyyy") + "+P_INJURY_DATE_TO=" + injurydateto.format("MM-dd-yyyy");
                                }
                                else {
                                    ParmValue = ParmValue + "+P_INJURY_DATE_FROM=" + injurydatefrom.format("MM-dd-yyyy") + "+P_INJURY_DATE_TO=" + injurydateto.format("MM-dd-yyyy");
                                }
                            }
                            if (incurdatefrom != null && incurdateto != null) {
                                if (ParmValue == "") {
                                    ParmValue = MantaoryList + "+P_INCURRED_DATE_FROM=" + incurdatefrom.format("MM-dd-yyyy") + "+P_INCURRED_DATE_TO=" + incurdateto.format("MM-dd-yyyy");
                                }
                                else {
                                    ParmValue = ParmValue + "+P_INCURRED_DATE_FROM=" + incurdatefrom.format("MM-dd-yyyy") + "+P_INCURRED_DATE_TO=" + incurdateto.format("MM-dd-yyyy");
                                }
                            }
                            if (receiveddate != null && receivedto != null) {
                                if (ParmValue == "") {
                                    ParmValue = MantaoryList + "+P_RECEIVED_DATE_FROM=" + receiveddate.format("MM-dd-yyyy") + "+P_RECEIVED_DATE_TO=" + receivedto.format("MM-dd-yyyy");
                                }
                                else {
                                    ParmValue = ParmValue + "+P_RECEIVED_DATE_FROM=" + receiveddate.format("MM-dd-yyyy") + "+P_RECEIVED_DATE_TO=" + receivedto.format("MM-dd-yyyy");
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
                            trdxparam = ParmValue + trdxparam;

                            // If Show_Report_Button="Y" and Default_to_trdx ="Y(or)N"
                            // If NewTechnolgy and rdf radio buttons are created
                            if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                                var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                                var i;
                                for (i = 0; i < radioLength; i++) {
                                    if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                        if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                            PageMethods.RunClaimDetailsByEmployerReport(trdxparam, "xlsx", RunReportSuccess, RunReportFailure);
                                        }
                                        else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                            wsBackStage.GetReportFileName("claim_det_by_employer_xls", "EXCEL", ParmValue, RunReportSuccess, RunReportFailure);
                                        }
                                    }
                                }
                            }
                            else {
                                if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                                    wsBackStage.GetReportFileName("claim_det_by_employer_xls", "EXCEL", ParmValue, RunReportSuccess, RunReportFailure);
                                }

                                else {
                                    PageMethods.RunClaimDetailsByEmployerReport(trdxparam, "xlsx", RunReportSuccess, RunReportFailure);
                                }
                            }
                        }
                    }  
                    PrintValues()
                }


                function rbPrintPDF_OnClientClicked(sender, args) {  
                    if ($find("<%= ucGroupForGrid.ClientID%>" + "_rcbGroup").get_value() != null) {
                        if ($find("<%= rdpPaidDateFrom.ClientID%>").get_selectedDate() != null && $find("<%= rdpPaidDtTo.ClientID%>").get_selectedDate() != null) {
                            $find("<%= ralpClmDetByEmp.ClientID%>").show("<%= tblclmdetailbyemp.ClientID%>");
                            var paiddatefrom = $find("<%= rdpPaidDateFrom.ClientID%>").get_selectedDate().format("MM-dd-yyyy");
                            var paiddateto = $find("<%= rdpPaidDtTo.ClientID%>").get_selectedDate().format("MM-dd-yyyy");
                            var grpid = document.getElementById("<%= hfGrpID.ClientID%>").value;
                            var MantaoryList = "";
                            var ParmValue = "";
                            MantaoryList = MantaoryList + "+P_GRP_ID=" + grpid + "+P_PAID_DATE_FROM=" + paiddatefrom + "+P_PAID_DATE_TO=" + paiddateto;
                            var incurdatefrom = $find("<%= rdpIncurDateFrom.ClientID%>").get_selectedDate();
                            var incurdateto = $find("<%= rdpIncurrDateTo.ClientID%>").get_selectedDate();
                            var receiveddate = $find("<%= rdpReceivedDate.ClientID%>").get_selectedDate();
                            var receivedto = $find("<%= rdpReceivedTo.ClientID%>").get_selectedDate();
                            var netptyid = document.getElementById("<%= hfNetPtyId.ClientID%>").value;
                            var providertin = $find("<%= rtbProviderTIN.ClientID%>").get_value();
                            var providerstate = $find("<%= rtbProviderState.ClientID%>").get_value().toUpperCase();
                            var providerzip = $find("<%= rtbProviderZip.ClientID%>").get_value();
                            var selptyid = document.getElementById("<%= hfSelPtyID.ClientID%>").value;
                            var plantype = $find("<%= rcbPlanTypes.ClientID%>").get_value();
                            var claimtype = $find("<%= rcbClaimType.ClientID%>").get_value();
                            var benid = document.getElementById("<%= hfBenId.ClientID%>").value;
                            var inelcode = document.getElementById("<%= hfInelCode.ClientID%>").value;
                            var pos = $find("<%= rcbPOS.ClientID%>").get_value();
                            var dxcoderange = $find("<%= rtbDxCodeRange.ClientID%>").get_value();
                            var icdtype = $find("<%= rcbICDType.ClientID%>").get_value();
                            var accruallevel = $find("<%= rcbAccrualLevel.ClientID%>").get_value();
                            var procedurecode = $find("<%= rcbProcedureCode.ClientID%>").get_value();
                            var maskSSN;
                            var trdxparam = "+P_FOR_EXCEL=N" + "+P_REP_LOC_ID=";
                            if (document.getElementById("<%= cbMaskSSN.ClientID %>").checked == true)
                                maskSSN = "Y";
                            else
                                maskSSN = "N"; 
                            if (incurdatefrom != null && incurdateto != null) {
                                if (ParmValue == "") {
                                    ParmValue = MantaoryList + "+P_INCURRED_DATE_FROM=" + incurdatefrom.format("MM-dd-yyyy") + "+P_INCURRED_DATE_TO=" + incurdateto.format("MM-dd-yyyy");
                                }
                                else {
                                    ParmValue = ParmValue + "+P_INCURRED_DATE_FROM=" + incurdatefrom.format("MM-dd-yyyy") + "+P_INCURRED_DATE_TO=" + incurdateto.format("MM-dd-yyyy");
                                }
                            }
                            if (receiveddate != null && receivedto != null) {
                                if (ParmValue == "") {
                                    ParmValue = MantaoryList + "+P_RECEIVED_DATE_FROM=" + receiveddate.format("MM-dd-yyyy") + "+P_RECEIVED_DATE_TO=" + receivedto.format("MM-dd-yyyy");
                                }
                                else {
                                    ParmValue = ParmValue + "+P_RECEIVED_DATE_FROM=" + receiveddate.format("MM-dd-yyyy") + "+P_RECEIVED_DATE_TO=" + receivedto.format("MM-dd-yyyy");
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
                            trdxparam = ParmValue + trdxparam;
                           
                            // If Show_Report_Button="Y" and Default_to_trdx ="Y(or)N"
                            // If NewTechnolgy and rdf radio buttons are created
                            if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                                var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                                var i;
                                for (i = 0; i < radioLength; i++) {
                                    if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                        if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                            PageMethods.RunClaimDetailsByEmployerReport(trdxparam, "PDF", RunReportSuccess, RunReportFailure);
                                        }
                                        else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                            wsBackStage.GetReportFileName("claim_det_by_employer", "PDF", ParmValue, RunReportSuccess, RunReportFailure);
                                        }
                                    }
                                }
                            }

                            //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"
                            else {
                                if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                                    wsBackStage.GetReportFileName("claim_det_by_employer", "PDF", ParmValue, RunReportSuccess, RunReportFailure);
                                }
                                else {
                                    PageMethods.RunClaimDetailsByEmployerReport(trdxparam, "PDF", RunReportSuccess, RunReportFailure);
                                }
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
                        alert(retval.split("|")[1]);
                        return false;
                    }
                    $find('<%= ralpClmDetByEmp.ClientID %>').hide('<%= tblclmdetailbyemp.ClientID %>');

                }

                function RunReportFailure(retval) {
                    $find('<%= ralpClmDetByEmp.ClientID %>').hide('<%= tblclmdetailbyemp.ClientID %>');
                    alert(retval.get_message());
                }


                function PrintValues() {
                    if (!Page_ClientValidate("vgClmDetByEmp")) {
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
        <asp:HiddenField ID="hfSelPtyID" runat="server" />
        <asp:HiddenField ID="hfGrpID" runat="server" />
        <asp:HiddenField ID="hfNetPtyId" runat="server" />
        <asp:HiddenField ID="hfBenId" runat="server" />
        <asp:HiddenField ID="hfInelCode" runat="server" />
        <table id="tblclmdetailbyemp" runat="server">
            <tr>
                <td>
                    <table id="tblClmDetByEmp" runat="server" width="100%">
                        <tr>
                            <td valign="top" align="left">
                                <asp:Label ID="lblMandatory" runat="server" Text="Mandatory Parameters">
                                </asp:Label>
                            </td>
                        </tr>
                        <tr>
                            <td>
                                <table width="820px" class="clsBorderTd">
                                    <tr>
                                        <td>
                                            <table>
                                                <tr>
                                                    <td valign="top" align="left" style="width: 120px; padding-left: 30px">
                                                        <asp:Label ID="lblGroup" runat="server" Text="Group">
                                                        </asp:Label>
                                                    </td>
                                                    <td valign="top" align="left">
                                                        <UC:ucGroupForGrid ID="ucGroupForGrid" runat="server" />
                                                    </td>
                                                    <td valign="top" align="left" style="white-space: nowrap">
                                                        <asp:Label ID="lblGrpReq" runat="server" Text="*" ForeColor="Red">
                                                        </asp:Label>
                                                    </td>
                                                    <td valign="top" align="left">
                                                        <telerik:RadTextBox ID="rtbGroupName" runat="server" Width="320px" ReadOnly="true"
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
                                                        <asp:Label ID="lblPaidDtFrm" runat="server" Text="Paid Date From">
                                                        </asp:Label>
                                                    </td>
                                                    <td valign="top" align="left">
                                                        <telerik:RadDatePicker ID="rdpPaidDateFrom" runat="server" Width="130px">
                                                            <DateInput ID="diPaidDtFrm" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                                                                TabIndex="2">
                                                                <ClientEvents OnKeyPress="RestrictEnterKey" />
                                                            </DateInput>
                                                        </telerik:RadDatePicker>
                                                        <asp:Label ID="lblReqAuditrom" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                        <br />
                                                        <asp:RequiredFieldValidator ID="rfvPaidDtFrom" runat="server" ControlToValidate="rdpPaidDateFrom"
                                                            ErrorMessage="Please enter Paid Date From" Display="Dynamic" ForeColor="Red"
                                                            ValidationGroup="vgClmDetByEmp"></asp:RequiredFieldValidator>
                                                    </td>
                                                    <td valign="top" align="left" style="width: 70px">
                                                        <asp:Label ID="lblTo" runat="server" Text="To">
                                                        </asp:Label>
                                                    </td>
                                                    <td valign="top" align="left">
                                                        <telerik:RadDatePicker ID="rdpPaidDtTo" runat="server" Culture="en-US" Width="130px">
                                                            <DateInput ID="diPaidDtTo" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                                                                TabIndex="3">
                                                                <ClientEvents OnKeyPress="RestrictEnterKey" />
                                                            </DateInput>
                                                        </telerik:RadDatePicker>
                                                        <asp:Label ID="lblReqPaidDtTo" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                        <br />
                                                        <asp:RequiredFieldValidator ID="rfvPaidDtTo" runat="server" ControlToValidate="rdpPaidDtTo"
                                                            ErrorMessage="Please enter Paid Date To" Display="Dynamic" ForeColor="Red" ValidationGroup="vgClmDetByEmp"></asp:RequiredFieldValidator>
                                                        <asp:CompareValidator ID="cvPaidDtTo" runat="server" ControlToCompare="rdpPaidDateFrom"
                                                            ForeColor="Red" Type="Date" Display="Dynamic" ValidationGroup="vgClmDetByEmp"
                                                            ControlToValidate="rdpPaidDtTo" Operator="GreaterThanEqual" ErrorMessage="Paid Date To should be greater than Paid Date From"></asp:CompareValidator>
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
                                <table width="820px" class="clsBorderTd">
                                    <tr>
                                        <td>
                                            <table>
                                                <tr>
                                                    <td valign="top" align="left" style="width: 120px; padding-left: 30px">
                                                        <asp:Label ID="lblInjurDtFrom" runat="server" Text="Injury Dt From">
                                                        </asp:Label>
                                                    </td>
                                                    <td valign="top" align="left">
                                                        <telerik:RadDatePicker ID="rdpInjurDateFrom" runat="server" Width="130px">
                                                            <DateInput ID="diInjurDatefrm" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                                                                TabIndex="4">
                                                                <ClientEvents OnKeyPress="RestrictEnterKey" />
                                                            </DateInput>
                                                        </telerik:RadDatePicker>
                                                    </td>
                                                    <td width="6px">
                                                    </td>
                                                    <td valign="top" align="left" style="width: 80px;">
                                                        <asp:Label ID="lblInjurDtTo" runat="server" Text="To">
                                                        </asp:Label>
                                                    </td>
                                                    <td valign="top" align="left">
                                                        <telerik:RadDatePicker ID="rdpInjurDateTo" runat="server" Culture="en-US" Width="130px">
                                                            <DateInput ID="diInjurDtTo" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                                                                TabIndex="5">
                                                                <ClientEvents OnKeyPress="RestrictEnterKey" />
                                                            </DateInput>
                                                        </telerik:RadDatePicker>
                                                        <br />
                                                        <asp:CompareValidator ID="cvInjuredDate" runat="server" ControlToCompare="rdpInjurDateFrom"
                                                            ForeColor="Red" Type="Date" Display="Dynamic" ValidationGroup="vgClmDetByEmp"
                                                            ControlToValidate="rdpInjurDateTo" Operator="GreaterThanEqual" ErrorMessage="Injury Date To should be greater than Injury Date From"></asp:CompareValidator>
                                                    </td>
                                                    <td valign="top" align="left" style="width: 120px;">
                                                        <asp:Label ID="lblDisplay" runat="server" Text="(For Excel Only)" SkinID="NoBold"></asp:Label>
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
                                                        <asp:Label ID="lblInCurrDtFrom" runat="server" Text="Incurred Dt From">
                                                        </asp:Label>
                                                    </td>
                                                    <td valign="top" align="left">
                                                        <telerik:RadDatePicker ID="rdpIncurDateFrom" runat="server" Width="130px">
                                                            <DateInput ID="diIncurDatefrm" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                                                                TabIndex="6">
                                                                <ClientEvents OnKeyPress="RestrictEnterKey" />
                                                            </DateInput>
                                                        </telerik:RadDatePicker>
                                                    </td>
                                                    <td width="6px"></td>                                                   
                                                    <td valign="top" align="left" style="width: 80px;">
                                                        <asp:Label ID="lblIncurrTo" runat="server" Text="To">
                                                        </asp:Label>
                                                    </td>
                                                    <td valign="top" align="left">
                                                        <telerik:RadDatePicker ID="rdpIncurrDateTo" runat="server" Culture="en-US" Width="130px">
                                                            <DateInput ID="diProcTHrough" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                                                                TabIndex="7">
                                                                <ClientEvents OnKeyPress="RestrictEnterKey" />
                                                            </DateInput>
                                                        </telerik:RadDatePicker>
                                                        <br />
                                                        <asp:CompareValidator ID="cvIncurredDate" runat="server" ControlToCompare="rdpIncurDateFrom"
                                                            ForeColor="Red" Type="Date" Display="Dynamic" ValidationGroup="vgClmDetByEmp"
                                                            ControlToValidate="rdpIncurrDateTo" Operator="GreaterThanEqual" ErrorMessage="Incurred Date To should be greater than Incurred Date From"></asp:CompareValidator>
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
                                                        <asp:Label ID="lblRecivedDate" runat="server" Text="Received Dt From">
                                                        </asp:Label>
                                                    </td>
                                                    <td valign="top" align="left">
                                                        <telerik:RadDatePicker ID="rdpReceivedDate" runat="server" Width="130px">
                                                            <DateInput ID="diRcviedDate" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                                                                TabIndex="8">
                                                                <ClientEvents OnKeyPress="RestrictEnterKey" />
                                                            </DateInput>
                                                        </telerik:RadDatePicker>
                                                    </td>
                                                    <td width="6px"></td>                                                    
                                                    <td valign="top" align="left" style="width: 80px;">
                                                        <asp:Label ID="lblRecvedTo" runat="server" Text="To">
                                                        </asp:Label>
                                                    </td>
                                                    <td valign="top" align="left">
                                                        <telerik:RadDatePicker ID="rdpReceivedTo" runat="server" Culture="en-US" Width="130px">
                                                            <DateInput ID="diTo" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                                                                TabIndex="9">
                                                                <ClientEvents OnKeyPress="RestrictEnterKey" />
                                                            </DateInput>
                                                        </telerik:RadDatePicker>
                                                        <br />
                                                        <asp:CompareValidator ID="cvReceivedDate" runat="server" ControlToCompare="rdpReceivedDate"
                                                            ForeColor="Red" Type="Date" Display="Dynamic" ValidationGroup="vgClmDetByEmp"
                                                            ControlToValidate="rdpReceivedTo" Operator="GreaterThanEqual" ErrorMessage="Received Date To should be greater than Received Date From"></asp:CompareValidator>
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
                                                            ClientEvents-OnKeyPress="RestrictEnterKey" ClientEvents-OnValueChanged="OnValueChanged">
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
                                                    <td valign="top" align="left">
                                                        <telerik:RadTextBox ID="rtbProviderState" runat="server" Width="130px" TabIndex="12"
                                                            ClientEvents-OnKeyPress="RestrictEnterKey" Style="text-transform: uppercase">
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
                                                        <asp:Label ID="lblEmpSSN" runat="server" Text="Emp Member ID / SSN">
                                                        </asp:Label>
                                                    </td>
                                                    <td valign="top" align="left">
                                                        <telerik:RadComboBox ID="rcbParties" runat="server" Width="130px" OnClientKeyPressing="rcbParties_OnClientKeyPressing"
                                                            AutoPostBack="false" OnClientItemsRequesting="rcbParties_OnClientItemsRequesting"
                                                            TabIndex="14" OnClientTextChange="rcbParties_OnClientTextChange" OnClientSelectedIndexChanged="rcbParties_OnClientSelectedIndexChanged"
                                                            OnClientItemsRequested="rcbParties_OnClientItemsRequested" DropDownWidth="560px"
                                                            EnableLoadOnDemand="true">
                                                            <WebServiceSettings Path="~/wsReportClaims.asmx" Method="GetRepParties">
                                                            </WebServiceSettings>
                                                            <HeaderTemplate>
                                                                <table width="530px">
                                                                    <tr>
                                                                        <td align="left" style="width: 100px;">
                                                                            <asp:Label ID="lblPartyNum" runat="server" Text="Member ID">
                                                                            </asp:Label>
                                                                        </td>
                                                                        <td align="left" style="width: 80px;">
                                                                            <asp:Label ID="lblSSN" runat="server" Text="SSN">
                                                                            </asp:Label>
                                                                        </td>
                                                                        <td align="left" style="width: 180px;">
                                                                            <asp:Label ID="lblName" runat="server" Text="Name">
                                                                            </asp:Label>
                                                                        </td>
                                                                        <td align="left" style="width: 100px;">
                                                                            <asp:Label ID="lblDOB" runat="server" Text="DOB">
                                                                            </asp:Label>
                                                                        </td>
                                                                        <td align="left" style="width: 60px;">
                                                                            <asp:Label ID="lblGender" runat="server" Text="Gender">
                                                                            </asp:Label>
                                                                        </td>
                                                                    </tr>
                                                                </table>
                                                            </HeaderTemplate>
                                                            <ClientItemTemplate>
                                                        <table width="530px">
                                                            <tr>
                                                                <td align="left" valign="top" style="width: 100px;">
                                                                    #= Text #
                                                                </td>
                                                                <td align="left" valign="top" style="width: 80px; white-space: normal;">
                                                                    #= Attributes.fid_ssn #
                                                                </td>
                                                                <td align="left" valign="top" style="width: 180px; white-space: normal;">
                                                                    #= Attributes.PartyName #
                                                                </td>
                                                                <td align="left" valign="top" style="width: 100px">
                                                                    #= Attributes.birth_date #
                                                                </td>
                                                                <td align="left" valign="top" style="width: 60px">
                                                                    #= Attributes.gender #
                                                                </td>
                                                            </tr>
                                                        </table>
                                                            </ClientItemTemplate>
                                                        </telerik:RadComboBox>
                                                    </td>
                                                    <td valign="top" align="left" style="width: 80px;">
                                                        <asp:Label ID="lblName" runat="server" Text="Emp Name">
                                                        </asp:Label>
                                                    </td>
                                                    <td valign="top" align="left">
                                                        <telerik:RadTextBox ID="rtbEmpName" runat="server" Width="290px" ReadOnly="true"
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
                                                    <td valign="top" align="left">
                                                        <telerik:RadComboBox ID="rcbPlanTypes" runat="server" MarkFirstMatch="true" HighlightTemplatedItems="true"
                                                            OnClientKeyPressing="rcbParties_OnClientKeyPressing" Filter="StartsWith" Height="200px"
                                                            TabIndex="15" AutoPostBack="false" EnableLoadOnDemand="true" EmptyMessage=""
                                                            OnClientItemsRequesting="rcbPlanTypes_OnClientItemsRequesting" OnClientItemsRequested="rcbParties_OnClientItemsRequested"
                                                            OnClientDropDownClosed="rcbPlanTypes_OnClientDropDownClosed" Width="130px" DropDownWidth="150px">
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
                                                    <td valign="top" align="left" style="width: 80px;">
                                                        <asp:Label ID="lblClaim" runat="server" Text="Claim Type">
                                                        </asp:Label>
                                                    </td>
                                                    <td valign="top" align="left">
                                                        <telerik:RadComboBox ID="rcbClaimType" runat="server" MarkFirstMatch="true" HighlightTemplatedItems="true"
                                                            Filter="StartsWith" AutoPostBack="false" EnableLoadOnDemand="true" OnClientItemsRequesting="rcbClaimType_OnClientItemsRequesting"
                                                            OnClientDropDownClosed="rcbClaimType_OnClientDropDownClosed" AppendDataBoundItems="true"
                                                            OnClientKeyPressing="rcbParties_OnClientKeyPressing" TabIndex="16" OnClientSelectedIndexChanged="rcbClaimType_OnClientSelectedIndexChanged"
                                                            nClientItemsRequested="rcbParties_OnClientItemsRequested" Height="200px" EmptyMessage=""
                                                            Width="130px" DropDownWidth="330px">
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
                                                    <td valign="top" align="left">
                                                        <telerik:RadComboBox ID="rcbBenefitCodes" runat="server" Width="130px" OnClientKeyPressing="rcbParties_OnClientKeyPressing"
                                                            AutoPostBack="false" OnClientItemsRequesting="rcbBenefitCodes_OnClientItemsRequesting"
                                                            TabIndex="17" OnClientSelectedIndexChanged="rcbBenefitCodes_OnClientSelectedIndexChanged"
                                                            nClientItemsRequested="rcbParties_OnClientItemsRequested" OnClientTextChange="rcbBenefitCodes_OnClientTextChange"
                                                            MarkFirstMatch="true" Filter="StartsWith" DropDownWidth="500px" EnableLoadOnDemand="true">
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
                                                    <td valign="top" align="left" style="width: 80px;">
                                                        <asp:Label ID="lblInelCode" runat="server" Text="Inel Code">
                                                        </asp:Label>
                                                    </td>
                                                    <td valign="top" align="left">
                                                        <telerik:RadComboBox ID="rcbIneligbleCode" runat="server" Width="130px" OnClientKeyPressing="rcbParties_OnClientKeyPressing"
                                                            AutoPostBack="false" OnClientItemsRequesting="rcbIneligbleCode_OnClientItemsRequesting"
                                                            TabIndex="18" OnClientSelectedIndexChanged="rcbIneligbleCode_OnClientSelectedIndexChanged"
                                                            nClientItemsRequested="rcbParties_OnClientItemsRequested" OnClientTextChange="rcbIneligbleCode_OnClientTextChange"
                                                            MarkFirstMatch="true" Filter="StartsWith" DropDownWidth="500px" EnableLoadOnDemand="true">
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
                                                    <td valign="top" align="left">
                                                        <telerik:RadComboBox ID="rcbProcedureCode" runat="server" Width="130px" MarkFirstMatch="true"
                                                            OnClientKeyPressing="rcbParties_OnClientKeyPressing" EmptyMessage="" HighlightTemplatedItems="true"
                                                            OnClientItemsRequested="rcbParties_OnClientItemsRequested" AutoPostBack="false"
                                                            EnableLoadOnDemand="true" OnClientItemsRequesting="rcbProcedureCode_OnClientItemsRequesting"
                                                            TabIndex="19" Filter="StartsWith" DropDownWidth="550px" OnClientDropDownClosed="rcbProcedureCode_OnClientDropDownClosed">
                                                            <WebServiceSettings Path="~/wsReportClaims.asmx" Method="GetProccodes">
                                                            </WebServiceSettings>
                                                            <HeaderTemplate>
                                                                <table width="520px">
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
                                                        <table width="520px">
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
                                                    <td valign="top" align="left" style="width: 80px;">
                                                        <asp:Label ID="lblPOS" runat="server" Text="POS">
                                                        </asp:Label>
                                                    </td>
                                                    <td valign="top" align="left">
                                                        <telerik:RadComboBox ID="rcbPOS" runat="server" Width="130px" MarkFirstMatch="true"
                                                            OnClientKeyPressing="rcbParties_OnClientKeyPressing" EmptyMessage="" HighlightTemplatedItems="true"
                                                            AutoPostBack="false" EnableLoadOnDemand="true" OnClientItemsRequesting="rcbPOS_OnClientItemsRequesting"
                                                            OnClientItemsRequested="rcbParties_OnClientItemsRequested" TabIndex="20" Filter="StartsWith"
                                                            DropDownWidth="130px" OnClientDropDownClosed="rcbPOS_OnClientDropDownClosed">
                                                            <WebServiceSettings Path="~/wsReportClaims.asmx" Method="GetPlaceofServices">
                                                            </WebServiceSettings>
                                                            <HeaderTemplate>
                                                                <table width="100px">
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
                                                    <td valign="top" align="left">
                                                        <telerik:RadTextBox ID="rtbDxCodeRange" runat="server" Width="130px" TabIndex="24"
                                                            ClientEvents-OnKeyPress="RestrictEnterKey">
                                                        </telerik:RadTextBox>
                                                    </td>
                                                    <td valign="top" align="left" style="width: 80px;">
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
                        <tr>
                            <td style="padding-top: 10px">
                                <table width="820px">
                                    <tr>
                                        <td valign="top" colspan="2" style="padding-left: 30px;">
                                            <asp:CheckBox ID="cbMaskSSN" runat="server" Checked="false" TabIndex="26" Text=" Mask SSN ?"
                                                Style="vertical-align: top;" />
                                        </td>
                                        <td align="right" valign="top">
                                            <telerik:RadButton ID="rbPrintXLS" runat="server" Text="Print ( xls )" ValidationGroup="vgClmDetByEmp"
                                                TabIndex="27" AutoPostBack="false" OnClientClicked="rbPrintXLS_OnClientClicked"
                                                OnClientClicking="rbPrint_OnClientClicking" Font-Bold="true" Width="90px">
                                            </telerik:RadButton>
                                            <asp:Button ID="btnReport" runat="server" Style="display: none" />
                                            <telerik:RadButton ID="rbPrintPDF" runat="server" Text="Print ( pdf )" ValidationGroup="vgClmDetByEmp"
                                                TabIndex="28" AutoPostBack="false" OnClientClicked="rbPrintPDF_OnClientClicked"
                                                OnClientClicking="rbPrint_OnClientClicking" Font-Bold="true" Width="90px">
                                            </telerik:RadButton>
                                            <asp:HiddenField ID="hfFormat" runat="server" />
                                        </td>
                                    </tr>
                                </table>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
        </table>
        <asp:HiddenField ID="hfParam" runat="server" Value="" />
        <asp:HiddenField ID="hfDefaultToTrdx" runat="server" />
        <telerik:RadButton ID="rbFile" runat="server" Style="display: none;">
        </telerik:RadButton>
    </div>
    </form>
</body>
</html>
