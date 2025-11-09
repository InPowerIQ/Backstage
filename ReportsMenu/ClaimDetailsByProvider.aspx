<%@ Page Language="VB" AutoEventWireup="false" CodeFile="ClaimDetailsByProvider.aspx.vb"
    Inherits="ReportsMenu_ClaimDetailsByProvider" %>

<%@ Register Src="~/Tools/ucGroupForGrid.ascx" TagName="ucGroupForGrid" TagPrefix="UC" %>
<%@ Register Src="~/Tools/ucCBNetworks.ascx" TagName="ucCBNetworks" TagPrefix="UC" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmClmDetByProvider" runat="server">
    <telerik:RadScriptManager ID="rsmClmDetByProvider" runat="server" EnablePageMethods="true">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
            </asp:ScriptReference>
        </Scripts>
    </telerik:RadScriptManager>
    <telerik:RadAjaxLoadingPanel ID="ralpClmDetByProvide" runat="server" BackgroundPosition="Center"
        IsSticky="false">
    </telerik:RadAjaxLoadingPanel>
    <telerik:RadScriptBlock ID="rsbClaimDetByProvider" runat="server">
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
            function rcbPOS_OnClientKeyPressing(sender, args) {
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
            function rcbNetworks_OnClientDropDownClosed(sender, args) {
                if (sender.get_value() == "") {
                    $find("<%= hfNetPtyId.ClientID %>").clearSelection();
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
                var IncuredEffDate = $find("<%= rdpIncurDateFrom.ClientID%>").get_selectedDate();
                var IncuredTermDate = $find("<%= rdpIncurrDateTo.ClientID%>").get_selectedDate();
                if ((IncuredEffDate != null) && (IncuredTermDate == null)) {
                    alert("Please enter both Incurred Date FROM and TO")
                    args.set_cancel(true);
                }
                else if ((IncuredEffDate == null) && (IncuredTermDate != null)) {
                    alert("Please enter both Incurred Date FROM and TO")
                    args.set_cancel(true);
                }
                else {
                    if ($find("<%= rtbProviderTIN.ClientID%>").get_value() != null) {
                        if ($find("<%= rdpPaidDateFrom.ClientID%>").get_selectedDate() != null && $find("<%= rdpPaidDtTo.ClientID%>").get_selectedDate() != null) {
                            $find("<%= ralpClmDetByProvide.ClientID%>").show("<%= tblclaimdetprovider.ClientID%>");
                            var MantaoryList = "";
                            var ParmValue = "";
                            var providertin = $find("<%= rtbProviderTIN.ClientID%>").get_value();
                            var paiddateform = $find("<%= rdpPaidDateFrom.ClientID%>").get_selectedDate();
                            var paidto = $find("<%= rdpPaidDtTo.ClientID%>").get_selectedDate();
                            MantaoryList = "+P_PROV_TIN=" + providertin + "+P_PAID_DATE_FROM=" + paiddateform.format("MM-dd-yyyy") + "+P_PAID_DATE_TO=" + paidto.format("MM-dd-yyyy");
                            var incurdatefrom = $find("<%= rdpIncurDateFrom.ClientID%>").get_selectedDate();
                            var incurdateto = $find("<%= rdpIncurrDateTo.ClientID%>").get_selectedDate();
                            var grpid = document.getElementById("<%= hfGrpID.ClientID%>").value;
                            var netptyid = document.getElementById("<%= hfNetPtyId.ClientID%>").value;
                            var providerstate = $find("<%= rtbProviderState.ClientID%>").get_value().toUpperCase();
                            var providerzip = $find("<%= rtbProviderZip.ClientID%>").get_value();
                            var selptyid = document.getElementById("<%= hfSelPtyID.ClientID%>").value;
                            var plantype = $find("<%= rcbPlanTypes.ClientID%>").get_value();
                            var claimtype = $find("<%= rcbClaimType.ClientID%>").get_value();
                            var benid = document.getElementById("<%= hfBenId.ClientID%>").value;
                            var nelcode = document.getElementById("<%= hfInelCode.ClientID%>").value;
                            var pos = $find("<%= rcbPOS.ClientID%>").get_value();
                            var dxcoderange = $find("<%= rtbDxCodeRange.ClientID%>").get_value();
                            var icdtype = $find("<%= rcbICDType.ClientID%>").get_value();
                            var accrualvalue = $find("<%= rcbAccrualLevel.ClientID%>").get_value();
                            if (grpid != "") {
                                if (ParmValue == "") {
                                    ParmValue = MantaoryList + "+P_GRP_ID=" + grpid;
                                }
                                else {
                                    ParmValue = ParmValue + "+P_GRP_ID=" + grpid;
                                }
                            }
                            if ($find("<%= rdpIncurDateFrom.ClientID%>").get_selectedDate() != null && $find("<%= rdpIncurrDateTo.ClientID%>").get_selectedDate() != null) {
                                if (ParmValue == "") {
                                    ParmValue = MantaoryList + "+P_INCURRED_DATE_FROM=" + incurdatefrom.format("MM-dd-yyyy") + "+P_INCURRED_DATE_TO=" + incurdateto.format("MM-dd-yyyy");
                                }
                                else {
                                    ParmValue = ParmValue + "+P_INCURRED_DATE_FROM=" + incurdatefrom.format("MM-dd-yyyy") + "+P_INCURRED_DATE_TO=" + incurdateto.format("MM-dd-yyyy");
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
                            if (nelcode != "") {
                                if (ParmValue == "") {
                                    ParmValue = MantaoryList + "+P_INE_ID=" + nelcode;
                                }
                                else {
                                    ParmValue = ParmValue + "+P_INE_ID=" + nelcode;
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
                            if (accrualvalue != "") {
                                if (ParmValue == "") {
                                    ParmValue = MantaoryList + "+P_ACC_LVL_ID=" + accrualvalue;
                                }
                                else {
                                    ParmValue = ParmValue + "+P_ACC_LVL_ID=" + accrualvalue;
                                }
                            }
                            if (ParmValue == "") {
                                ParmValue = MantaoryList;
                            }
                            else {
                                ParmValue = ParmValue;
                            }
                            // If Show_Report_Button="Y" and Default_to_trdx ="Y(or)N"
                            // If NewTechnolgy and rdf radio buttons are created
                            if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                                var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                                var i;
                                for (i = 0; i < radioLength; i++) {
                                    if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                        if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                            PageMethods.RunClaimDetailsByProvider(ParmValue, RunReportSuccess, RunReportFailure);
                                        }
                                        else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                            wsBackStage.GetReportFileName("claim_det_by_provider", "PDF", ParmValue, RunReportSuccess, RunReportFailure);
                                        }
                                    }
                                }
                            }
                            else {
                                if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                                    wsBackStage.GetReportFileName("claim_det_by_provider", "PDF", ParmValue, RunReportSuccess, RunReportFailure);
                                }

                                else {
                                    PageMethods.RunClaimDetailsByProvider(ParmValue, RunReportSuccess, RunReportFailure);
                                }
                            }
                        }
                     }
            
                    if (!Page_ClientValidate("vgClmDetbyProv")) {
                        return false;
                    }
                    else {

                        var ProviderTIN = $find("<%= rtbProviderTIN.ClientID%>").get_value();
                        if (ProviderTIN != "") {
                            wsReportClaims.GetProvierSSN(ProviderTIN, ProviderSSNSuccess, ProviderSSNFailure)
                        }

                        function ProviderSSNSuccess(Result) {
                            if (Result.split("|")[0] == "SUCCESS") {
                                var ResultCount = Result.split("|")[1]
                                if (ResultCount == 0) {
                                    alert("The Provider TIN is invalid.  Please try again")
                                    return false;
                                }
                                else {
//                                    document.getElementById("<%= btnReport.ClientID %>").click();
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
            }

            function rcbClaimType_OnClientSelectedIndexChanged(sender, args) {
                if (sender.get_value() != "") {
                    var lblBenClsDescription = sender.get_selectedItem().get_attributes().getAttribute("description")
                    $find("<%= rtbClaimFromType.ClientID %>").set_value(lblBenClsDescription);
                }
            }

            function RunReportSuccess(retval) {
                if (retval.split("|")[0] == "SUCCESS") {
                    document.getElementById("<%= hfParam.ClientID %>").value = retval.split("|")[1];
                    $find('<%= ralpClmDetByProvide.ClientID %>').hide('<%= tblclaimdetprovider.ClientID %>');
                    $find('<%=rbfile.ClientID %>').click();
                }
                else {
                    $find('<%= ralpClmDetByProvide.ClientID %>').hide('<%= tblclaimdetprovider.ClientID %>');
                    alert(retval.get_message());
                }

            }

            function RunReportFailure(retval) {
                $find('<%= ralpClmDetByProvide.ClientID %>').hide('<%= tblclaimdetprovider.ClientID %>');
                alert(retval.get_message());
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
    <div>
        <table id="tblclaimdetprovider" runat="server">
            <tr>
                <td>
                    <asp:HiddenField ID="hfSelPtyID" runat="server" />
                    <asp:HiddenField ID="hfGrpID" runat="server" />
                    <asp:HiddenField ID="hfNetPtyId" runat="server" />
                    <asp:HiddenField ID="hfBenId" runat="server" />
                    <asp:HiddenField ID="hfInelCode" runat="server" />
                    <%--<asp:Button ID="btnHidden" runat="server" Style="display: none" />--%>
                    <table id="tblClmDetProvider" runat="server">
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
                                                        <asp:Label ID="lblProvTin" runat="server" Text="Provider TIN">
                                                        </asp:Label>
                                                    </td>
                                                    <td valign="top" align="left">
                                                        <telerik:RadTextBox ID="rtbProviderTIN" runat="server" Width="130px" TabIndex="1"
                                                            ClientEvents-OnValueChanged="OnValueChanged" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                        </telerik:RadTextBox>
                                                        <asp:Label ID="lblTINReq" runat="server" Text="*" ForeColor="Red">
                                                        </asp:Label>
                                                        <br />
                                                        <asp:RequiredFieldValidator ID="rfvProvTIN" runat="server" ControlToValidate="rtbProviderTIN"
                                                            Display="Dynamic" ErrorMessage="Please enter Provider TIN" ForeColor="Red" ValidationGroup="vgClmDetbyProv"></asp:RequiredFieldValidator>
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
                                                            ValidationGroup="vgClmDetbyProv"></asp:RequiredFieldValidator>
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
                                                            ErrorMessage="Please enter Paid Date To" Display="Dynamic" ForeColor="Red" ValidationGroup="vgClmDetbyProv"></asp:RequiredFieldValidator>
                                                        <asp:CompareValidator ID="cvPaidDtTo" runat="server" ControlToCompare="rdpPaidDateFrom"
                                                            ForeColor="Red" Type="Date" Display="Dynamic" ValidationGroup="vgClmDetbyProv"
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
                            <td style="padding-top: 25px">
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
                                                        <asp:Label ID="lblGroup" runat="server" Text="Group">
                                                        </asp:Label>
                                                    </td>
                                                    <td valign="top" align="left">
                                                        <UC:ucGroupForGrid ID="ucGroupForGrid" runat="server" />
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
                                                        <asp:Label ID="lblInCurrDtFrom" runat="server" Text="Incurred Dt From">
                                                        </asp:Label>
                                                    </td>
                                                    <td valign="top" align="left">
                                                        <telerik:RadDatePicker ID="rdpIncurDateFrom" runat="server" Width="130px">
                                                            <DateInput ID="diIncurDatefrm" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                                                                TabIndex="5">
                                                                <ClientEvents OnKeyPress="RestrictEnterKey" />
                                                            </DateInput>
                                                        </telerik:RadDatePicker>
                                                    </td>
                                                    <td valign="top" align="left" style="width: 80px;">
                                                        <asp:Label ID="lblIncurrTo" runat="server" Text="To">
                                                        </asp:Label>
                                                    </td>
                                                    <td valign="top" align="left">
                                                        <telerik:RadDatePicker ID="rdpIncurrDateTo" runat="server" Culture="en-US" Width="130px">
                                                            <DateInput ID="diProcTHrough" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                                                                TabIndex="6">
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
                                                        <asp:Label ID="lblProvState" runat="server" Text="Provider State">
                                                        </asp:Label>
                                                    </td>
                                                    <td valign="top" align="left">
                                                        <telerik:RadTextBox ID="rtbProviderState" runat="server" Width="130px" TabIndex="8"
                                                            ClientEvents-OnKeyPress="RestrictEnterKey" Style="text-transform: uppercase">
                                                        </telerik:RadTextBox>
                                                    </td>
                                                    <td valign="top" align="left" style="width: 80px;">
                                                        <asp:Label ID="lblProvZip" runat="server" Text="Provider Zip">
                                                        </asp:Label>
                                                    </td>
                                                    <td valign="top" align="left">
                                                        <telerik:RadTextBox ID="rtbProviderZip" runat="server" Width="130px" TabIndex="9"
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
                                                    <td valign="top" align="left">
                                                        <telerik:RadComboBox ID="rcbParties" runat="server" Width="130px" OnClientKeyPressing="rcbParties_OnClientKeyPressing"
                                                            AutoPostBack="false" OnClientItemsRequesting="rcbParties_OnClientItemsRequesting"
                                                            TabIndex="10" OnClientTextChange="rcbParties_OnClientTextChange" OnClientSelectedIndexChanged="rcbParties_OnClientSelectedIndexChanged"
                                                            OnClientItemsRequested="rcbParties_OnClientItemsRequested" DropDownWidth="500px"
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
                                                            Filter="StartsWith" AppendDataBoundItems="true" Height="200px" EmptyMessage=""
                                                            OnClientKeyPressing="rcbParties_OnClientKeyPressing" OnClientItemsRequested="rcbParties_OnClientItemsRequested"
                                                            TabIndex="11" AutoPostBack="false" EnableLoadOnDemand="true" OnClientItemsRequesting="rcbPlanTypes_OnClientItemsRequesting"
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
                                                            OnClientKeyPressing="rcbParties_OnClientKeyPressing" OnClientItemsRequested="rcbParties_OnClientItemsRequested"
                                                            TabIndex="12" OnClientSelectedIndexChanged="rcbClaimType_OnClientSelectedIndexChanged"
                                                            Height="200px" EmptyMessage="" Width="130px" DropDownWidth="330px">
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
                                                            OnClientItemsRequested="rcbParties_OnClientItemsRequested" TabIndex="13" OnClientSelectedIndexChanged="rcbBenefitCodes_OnClientSelectedIndexChanged"
                                                            OnClientTextChange="rcbBenefitCodes_OnClientTextChange" MarkFirstMatch="true"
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
                                                    <td valign="top" align="left" style="width: 80px;">
                                                        <asp:Label ID="lblInelCode" runat="server" Text="Inel Code">
                                                        </asp:Label>
                                                    </td>
                                                    <td valign="top" align="left">
                                                        <telerik:RadComboBox ID="rcbIneligbleCode" runat="server" Width="130px" OnClientKeyPressing="rcbParties_OnClientKeyPressing"
                                                            AutoPostBack="false" OnClientItemsRequesting="rcbIneligbleCode_OnClientItemsRequesting"
                                                            OnClientItemsRequested="rcbParties_OnClientItemsRequested" TabIndex="14" OnClientSelectedIndexChanged="rcbIneligbleCode_OnClientSelectedIndexChanged"
                                                            OnClientTextChange="rcbIneligbleCode_OnClientTextChange" MarkFirstMatch="true"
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
                                                        <asp:Label ID="lblPOS" runat="server" Text="POS">
                                                        </asp:Label>
                                                    </td>
                                                    <td valign="top" align="left">
                                                        <telerik:RadComboBox ID="rcbPOS" runat="server" Width="130px" MarkFirstMatch="true"
                                                            OnClientKeyPressing="rcbParties_OnClientKeyPressing" EmptyMessage="" HighlightTemplatedItems="true"
                                                            AutoPostBack="false" EnableLoadOnDemand="true" OnClientItemsRequesting="rcbPOS_OnClientItemsRequesting"
                                                            OnClientItemsRequested="rcbParties_OnClientItemsRequested" TabIndex="15" Filter="StartsWith"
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
                                                            TabIndex="16" HighlightTemplatedItems="true" Filter="StartsWith" DropDownWidth="130px">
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
                                                        <telerik:RadTextBox ID="rtbDxCodeRange" runat="server" Width="130px" TabIndex="17"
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
                                                            OnClientItemsRequested="rcbParties_OnClientItemsRequested" OnClientDropDownClosed="rcbAccrualLevel_OnClientDropDownClosed"
                                                            AutoPostBack="false" TabIndex="18" EnableLoadOnDemand="true" OnClientItemsRequesting="rcbAccrualLevel_OnClientItemsRequesting"
                                                            EmptyMessage="">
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
                            <td valign="top" align="right" style="width: 400px; padding-top: 20px">
                                <telerik:RadButton ID="rbPrint" runat="server" Text="Print" ValidationGroup="vgClmDetbyProv"
                                    OnClientClicking="rbPrint_OnClientClicking" TabIndex="19" AutoPostBack="false">
                                </telerik:RadButton>
                                <asp:Button ID="btnReport" runat="server" Style="display: none" />
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
        </table>
        <telerik:RadButton ID="rbFile" runat="server" Style="display: none;">
        </telerik:RadButton>
          <asp:HiddenField ID="hfParam" runat="server" />
          <asp:HiddenField ID="hfDefaultToTrdx" runat="server" />
    </div>
    </form>
</body>
</html>
