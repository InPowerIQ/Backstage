<%@ Page Language="VB" AutoEventWireup="false" CodeFile="ClaimDetailsByDepartment.aspx.vb"
    Inherits="ReportsMenu_ClaimDetailsByDepartment" %>

<%@ Register Src="~/Tools/ucGroupForGrid.ascx" TagName="ucGroupForGrid" TagPrefix="UC" %>
<%@ Register Src="~/Tools/ucCBNetworks.ascx" TagName="ucCBNetworks" TagPrefix="UC" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head id="Head1" runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="form1" runat="server">
    <telerik:RadScriptManager ID="rsmClaimDetByDepartment" runat="server" EnablePageMethods="true">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
            </asp:ScriptReference>
        </Scripts>
    </telerik:RadScriptManager>
    <telerik:RadAjaxLoadingPanel ID="ralpClaimDetByDepartment" runat="server" BackgroundPosition="Center"
        IsSticky="false">
    </telerik:RadAjaxLoadingPanel>
    <telerik:RadScriptBlock ID="rsbClaimDetByDepartment" runat="server">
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
                if (sender.get_value() != "") {
                    $find("<%= rtbGroupName.ClientID %>").set_value(sender.get_selectedItem().get_attributes().getAttribute("name"));
                    document.getElementById("<%= hfGrpID.ClientID %>").value = sender.get_selectedItem().get_value();
                }
            }

            function rcbGroupOnClientDropDownClosed(sender, args) {
                if (sender.get_value() == "") {
                    $find("<%= rtbGroupName.ClientID %>").clear();
                    document.getElementById("<%= hfGrpID.ClientID %>").value = "";
                }
            }

            function rcbParties_OnClientItemsRequesting(sender, args) {
                args.get_context()["matchStr"] = sender.get_text();
            }



            function rcbGroup_SelectedIndexChanged(sender, args) {
                if (sender.get_value() != "") {
                    $find("<%= rtbGroupName.ClientID %>").set_value(sender.get_selectedItem().get_attributes().getAttribute("name"));
                    document.getElementById("<%= hfGrpID.ClientID %>").value = sender.get_selectedItem().get_value();
                }
            }

            function rcbGroupOnClientDropDownClosed(sender, args) {
                if (sender.get_value() == "") {
                    $find("<%= rtbGroupName.ClientID %>").clear();
                    document.getElementById("<%= hfGrpID.ClientID %>").value = "";
                }
            }

            function rcbParties_OnClientItemsRequesting(sender, args) {
                args.get_context()["matchStr"] = sender.get_text();
            }





            function rcbParties_OnClientKeyPressing(sender, args) {
                if (sender.get_highlightedItem() != null) {
                    if (args.get_domEvent().keyCode == "9") {
                        sender.set_value(sender.get_highlightedItem().get_value());
                    }
                }
            }

            function rcbParties_OnClientSelectedIndexChanged(sender, args) {
                if (sender.get_value() != "") {
                    $find("<%= rtbEmpName.ClientID %>").set_value(sender.get_selectedItem().get_attributes().getAttribute("PartyName"));
                }
            }

            function rcbParties_OnClientDropDownClosed(sender, args) {
                if (sender.get_value() == "") {
                    $find("<%= rtbEmpName.ClientID %>").clear();
                    sender.clearItems();
                    sender.clearSelection();
                }
            }


            function rcbAccrualLevel_OnClientItemsRequesting(sender, args) {
                args.get_context()["matchStr"] = sender.get_text();
            }

            function rcbAccrualLevel_OnClientDropDownClosed(sender, args) {
                if (sender.get_value() == "") {
                    sender.clearItems();
                    sender.clearSelection();
                }
            }

            function rcbClaimType_OnClientItemsRequesting(sender, args) {
                args.get_context()["matchStr"] = sender.get_text();
            }

            function rcbClaimType_OnClientDropDownClosed(sender, args) {
                if (sender.get_value() == "") {
                    sender.clearItems();
                    sender.clearSelection();
                    $find("<%= rtbClaimFromType.ClientID %>").clear();
                }
            }

            function rcbPlanTypes_OnClientItemsRequesting(sender, args) {
                args.get_context()["matchStr"] = sender.get_text();
            }

            function rcbPlanTypes_OnClientDropDownClosed(sender, args) {
                if (sender.get_value() == "") {
                    sender.clearItems();
                    sender.clearSelection();
                }
            }

            function rcbPOS_OnClientItemsRequesting(sender, args) {
                args.get_context()["matchStr"] = sender.get_text();
            }

            function rcbPOS_OnClientDropDownClosed(sender, args) {
                if (sender.get_value() == "") {
                    sender.clearItems();
                    sender.clearSelection();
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


            function rcbNetworks_OnClientDropDownClosed(sender, args) {
                if (sender.get_value() == "") {
                    sender.clearItems();
                    sender.clearSelection();
                }
            }


            function rcbBenefitCodes_OnClientDropDownClosed(sender, args) {
                if (sender.get_value() == "") {
                    sender.clearItems();
                    sender.clearSelection();
                }
            }


            function rcbIneligbleCode_OnClientDropDownClosed(sender, args) {
                if (sender.get_value() == "") {
                    sender.clearItems();
                    sender.clearSelection();
                }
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


            function rtbProviderTIN_OnValueChanged(sender, args) {
                if (sender.get_value() != "") {
                    PageMethods.GetProvierSSN(sender.get_value(), ProviderSSNSuccess, ProviderSSNFailure);
                }

                function ProviderSSNSuccess(Result) {
                    if (Result.split("|")[0] == "SUCCESS") {
                        var ResultCount = Result.split("|")[1];
                        if (ResultCount == 0) {
                            alert("The Provider TIN is invalid.  Please try again");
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
                var rdpIncurDateFrom = $find("<%= rdpIncurDateFrom.clientID %>").get_dateInput().get_selectedDate();
                var rdpIncurrDateTo = $find("<%= rdpIncurrDateTo.clientID %>").get_dateInput().get_selectedDate();

                if ((rdpIncurDateFrom == null && rdpIncurrDateTo != null) || (rdpIncurDateFrom != null && rdpIncurrDateTo == null) || (rdpIncurDateFrom > rdpIncurrDateTo)) {
                    alert("Please enter both Incurred date FROM and TO");
                    return false;
                }
                else {
                    document.getElementById("<%= rbPrint.ClientID %>").click();
                }
                if (!Page_ClientValidate("vgClmDetbyProv")) {
                    args.set_cancel(true);
                }
                else {
                    $find("<%= ralpClaimDetByDepartment.ClientID %>").show("<%= tblClaimDetByDepartment.ClientID %>");
                    var MantaoryList = "";
                    var ParmValue = "";
                    var PeriodFrom = $find("<%= rdpPaidDateFrom.ClientID %>").get_selectedDate();
                    var PeriodTo = $find("<%= rdpPaidDtTo.ClientID %>").get_selectedDate();
                    var incurdatefrom;
                    if ($find("<%= rdpIncurDateFrom.ClientID %>").get_selectedDate() == null) {
                        incurdatefrom = "";

                    }
                    else {
                        incurdatefrom = $find("<%= rdpIncurDateFrom.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                    }
                    var incurdateto;
                    if ($find("<%= rdpIncurrDateTo.ClientID %>").get_selectedDate() != null) {
                        incurdateto = $find("<%= rdpIncurrDateTo.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                    }
                    else {
                        incurdateto = "";
                    }
                    var Group = $find("<%= ucGroupForGrid.ClientID %>" + "_rcbGroup").get_value();
                    var Networks = $find("<%= ucCBNetworks.ClientID %>" + "_rcbNetworks").get_value();
                    var ProviderTIN = $find("<%= rtbProviderTIN.ClientID %>").get_value();
                    var ProviderState = $find("<%= rtbProviderState.ClientID %>").get_value().toUpperCase();
                    var ProviderZip = $find("<%= rtbProviderZip.ClientID %>").get_value();
                    var Parties = $find("<%= rcbParties.ClientID %>").get_value();
                    var PlanTypes = $find("<%= rcbPlanTypes.ClientID %>").get_value();
                    var ClaimType = $find("<%= rcbClaimType.ClientID %>").get_value();
                    var BenefitCodes = $find("<%= rcbBenefitCodes.ClientID %>").get_value();
                    var IneligbleCode = $find("<%= rcbIneligbleCode.ClientID %>").get_value();
                    var POS = $find("<%= rcbPOS.ClientID %>").get_value();
                    var DxCodeRange = $find("<%= rtbDxCodeRange.ClientID %>").get_value();
                    var ICDType = $find("<%= rcbICDType.ClientID %>").get_value();
                    var AccrualLevel = $find("<%= rcbAccrualLevel.ClientID %>").get_value();
                    MantaoryList = "+P_GRP_ID=" + Group + "+P_PAID_DATE_FROM=" + PeriodFrom.format("MM-dd-yyyy") + "+P_PAID_DATE_TO=" + PeriodTo.format("MM-dd-yyyy");
                    if ((incurdatefrom != "") && (incurdateto != "")) {
                        ParmValue = "+P_INCURRED_DATE_FROM=" + incurdatefrom + "+P_INCURRED_DATE_TO=" + incurdateto;
                    }
                    if (Networks != "") {
                        ParmValue = ParmValue + "+P_NET_PTY_ID=" + Networks;
                    }
                    if (ProviderTIN != "") {
                        ParmValue = ParmValue + "+P_PROV_tin=" + ProviderTIN;
                    }
                    if (ProviderState != "") {
                        ParmValue = ParmValue + "+P_PROV_STATE=" + ProviderState
                    }
                    if (ProviderZip != "") {
                        ParmValue = ParmValue + "+P_PROV_ZIP=" + ProviderZip;
                    }
                    if (Parties != "") {
                        ParmValue = ParmValue + "+P_EMP_PTY_ID=" + Parties;
                    }
                    if (PlanTypes != "") {
                        ParmValue = ParmValue + "+P_PLN_TYP_ID=" + PlanTypes;
                    }
                    if (ClaimType != "") {
                        ParmValue = ParmValue + "+P_FRM_TYP_ID=" + ClaimType;
                    }
                    if (BenefitCodes != "") {
                        ParmValue = ParmValue + "+P_BEN_ID=" + BenefitCodes;
                    }
                    if (IneligbleCode != "") {
                        ParmValue = ParmValue + "+P_INE_ID=" + IneligbleCode;
                    }
                    if (POS != "") {
                        ParmValue = ParmValue + "+P_POS_ID=" + POS;
                    }
                    if (DxCodeRange != "") {
                        ParmValue = ParmValue + "+P_DX_CODE=" + DxCodeRange;
                    }
                    if (ICDType != "") {
                        ParmValue = ParmValue + "+P_ICD_TYPE=" + ICDType;
                    }
                    if (AccrualLevel != "") {
                        ParmValue = ParmValue + "+P_ACC_LVL_ID=" + AccrualLevel;
                    }
                    // Added by Azhagu Subramaniyan on 10-Sep-2020
                    var Param = MantaoryList + ParmValue;                   
                    if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                        var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                        var i;
                        for (i = 0; i < radioLength; i++) {
                            if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                    PageMethods.RunClaimDetailsByDepartmentReport(Param, RunReportSuccess, RunReportFailure);
                                }
                                else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                    wsBackStage.GetReportFileName("claim_det_by_department", "PDF", Param, RunReportSuccess, RunReportFailure);
                                }
                            }
                        }
                    }
                    else {
                            if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                                wsBackStage.GetReportFileName("claim_det_by_department", "PDF", Param, RunReportSuccess, RunReportFailure);
                            }
                            else {
                                PageMethods.RunClaimDetailsByDepartmentReport(Param, RunReportSuccess, RunReportFailure);
                            }
                    }
                }

                function RunReportSuccess(returnMsg) {
                    if (returnMsg.split("|")[0] == "SUCCESS") {
                        document.getElementById("<%= hfParam.ClientID %>").value = returnMsg.split("|")[1];
                        $find("<%= rbfile.ClientID  %>").click();
                    }
                    else {
                        alert(returnMsg.split("|")[1]);

                    }
                    $find('<%= ralpClaimDetByDepartment.ClientID %>').hide('<%= tblClaimDetByDepartment.ClientID %>');
                }

                function RunReportFailure(returnMsg) {
                    $find('<%= ralpClaimDetByDepartment.ClientID %>').hide('<%= tblClaimDetByDepartment.ClientID %>');
                    alert(returnMsg.get_message());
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

            function rcbClaimType_OnClientSelectedIndexChanged(sender, args) {
                if (sender.get_value() != "") {
                    $find("<%= rtbClaimFromType.ClientID %>").set_value(sender.get_selectedItem().get_attributes().getAttribute("description"));
                }
            }



            function ClaimDetailsByDepartment_OnClientItemsRequested(sender, args) {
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
        </script>
    </telerik:RadScriptBlock>
    <div>
        <asp:HiddenField ID="hfGrpID" runat="server" />
        <table id="tblClaimDetByDepartment" runat="server">
            <tr>
                <td valign="top" align="left" style="height: 25px">
                    <asp:Label ID="lblMandatory" runat="server" Text="Mandatory Parameters">
                    </asp:Label>
                </td>
            </tr>
            <tr>
                <td style="padding-left: 25px">
                    <table  class="clsBorderTd" cellspacing="1px">
                        <tr>
                            <td align="left">
                                <asp:Label runat="server" ID="lblGrp" Width="100px" Text="Group"></asp:Label>
                            </td>
                            <td valign="top" style="white-space: nowrap" align="left">
                                <table cellpadding="0">
                                    <tr>
                                        <td style="width: 130px">
                                            <UC:ucGroupForGrid runat="server" ID="ucGroupForGrid" />
                                        </td>
                                        <td>
                                            <asp:Label ID="lblrfvGrp" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        </td>
                                    </tr>
                                </table>
                            </td>
                            <td valign="top" colspan="2">
                                <telerik:RadTextBox runat="server" ID="rtbGroupName" Width="350px" onkeydown="PreventBackSpaceTemp(this, event);"
                                    ClientEvents-OnKeyPress="RestrictEnterKey" ReadOnly="true">
                                </telerik:RadTextBox>
                            </td>
                        </tr>
                        <tr>
                            <td>
                            </td>
                            <td>
                                <asp:CustomValidator ID="cvGroupForGrid" runat="server" ErrorMessage="Please choose a group"
                                    Font-Names="Verdana" Font-Size="8pt" Font-Bold="false" ControlToValidate="" ValidateEmptyText="true"
                                    ClientValidationFunction="cvGroupForGrid_ClientValidationFunction" ForeColor="Red"
                                    ValidationGroup="vgClmDetbyProv" Display="Dynamic"></asp:CustomValidator>
                            </td>
                        </tr>
                        <tr>
                            <td valign="top" align="left">
                                <asp:Label ID="lblPaidDtFrm" runat="server" Text="Paid Dt from">
                                </asp:Label>
                            </td>
                            <td valign="top" align="left">
                                <telerik:RadDatePicker ID="rdpPaidDateFrom" runat="server" Width="100px" MaxDate="01-01-3000"
                                    MinDate="01-01-1800">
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
                            <td valign="top" align="left">
                                <asp:Label ID="lblTo" runat="server" Text="To">
                                </asp:Label>
                                <telerik:RadDatePicker ID="rdpPaidDtTo" runat="server" Culture="en-US" Width="100px"
                                    MaxDate="01-01-3000" MinDate="01-01-1800">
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
                                    ControlToValidate="rdpPaidDtTo" Operator="GreaterThanEqual" ErrorMessage="Paid Date From should be greater than Paid Date To"></asp:CompareValidator>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
            <tr>
                <td style="height: 25px">
                    <asp:Label ID="lblOptionalHdr" runat="server" Text="Optional Parameters"></asp:Label>
                </td>
            </tr>
            <tr>
                <td style="padding-left: 25px">
                    <table width="700px">
                        <tr>
                            <td valign="top" align="left" style="white-space: nowrap">
                                <asp:Label ID="lblInCurrDtFrom" Width="80px" runat="server" Text="Incurred Dt from">
                                </asp:Label>
                            </td>
                            <td valign="top" align="left" colspan="3">
                                <table>
                                    <tr>
                                        <td style="width: 160px">
                                            <telerik:RadDatePicker ID="rdpIncurDateFrom" runat="server" MaxDate="01-01-3000"
                                                MinDate="01-01-1800" Width="100px">
                                                <DateInput ID="diIncurDatefrm" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                                                    TabIndex="4">
                                                    <ClientEvents OnKeyPress="RestrictEnterKey" />
                                                </DateInput>
                                            </telerik:RadDatePicker>
                                        </td>
                                        <td>
                                            <asp:Label ID="lblIncurrTo" runat="server" Text="To">
                                            </asp:Label>
                                        </td>
                                        <td>
                                            <telerik:RadDatePicker ID="rdpIncurrDateTo" runat="server" MaxDate="01-01-3000" MinDate="01-01-1800"
                                                Culture="en-US" Width="100px">
                                                <DateInput ID="diProcTHrough" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                                                    TabIndex="5">
                                                    <ClientEvents OnKeyPress="RestrictEnterKey" />
                                                </DateInput>
                                            </telerik:RadDatePicker>
                                        </td>
                                    </tr>
                                </table>
                            </td>
                        </tr>
                        <tr>
                            <td valign="top" align="left">
                                <asp:Label ID="lblNetwork" runat="server" Text="Network">
                                </asp:Label>
                            </td>
                            <td valign="top" align="left" style="width: 160px">
                                <UC:ucCBNetworks ID="ucCBNetworks" runat="server" />
                            </td>
                        </tr>
                        <tr>
                            <td valign="top" align="left">
                                <asp:Label ID="lblProvTin" runat="server" Text="Prov TIN">
                                </asp:Label>
                            </td>
                            <td valign="top" align="left">
                                <telerik:RadTextBox ID="rtbProviderTIN" TabIndex="7" runat="server" Width="130px"
                                    onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey"
                                    ClientEvents-OnValueChanged="rtbProviderTIN_OnValueChanged">
                                </telerik:RadTextBox>
                            </td>
                        </tr>
                        <tr>
                            <td valign="top" align="left">
                                <asp:Label ID="lblProvState" runat="server" Text="Prov State">
                                </asp:Label>
                            </td>
                            <td valign="top" align="left">
                                <telerik:RadTextBox ID="rtbProviderState" TabIndex="8" runat="server" Width="130px"
                                    Style="text-transform: uppercase" onkeydown="PreventBackSpaceTemp(this, event);"
                                    ClientEvents-OnKeyPress="RestrictEnterKey">
                                </telerik:RadTextBox>
                            </td>
                            <td valign="top" align="left" style="width: 70px">
                                <asp:Label ID="lblProvZip" runat="server" Text="Prov Zip">
                                </asp:Label>
                            </td>
                            <td>
                                <telerik:RadTextBox ID="rtbProviderZip" TabIndex="9" runat="server" Width="130px"
                                    onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                                </telerik:RadTextBox>
                            </td>
                        </tr>
                        <tr>
                            <td valign="top" align="left">
                                <asp:Label ID="lblEmpSSN" runat="server" Text="Emp SSN">
                                </asp:Label>
                            </td>
                            <td valign="top" align="left">
                                <telerik:RadComboBox Filter="StartsWith" HighlightTemplatedItems="true" MarkFirstMatch="true"
                                    DataTextField="fid_ssn" DataValueField="pty_id" ID="rcbParties" TabIndex="10"
                                    runat="server" Width="130px" OnClientKeyPressing="rcbParties_OnClientKeyPressing"
                                    AutoPostBack="false" OnClientItemsRequesting="rcbParties_OnClientItemsRequesting"
                                    OnClientDropDownClosed="rcbParties_OnClientDropDownClosed" OnClientSelectedIndexChanged="rcbParties_OnClientSelectedIndexChanged"
                                    OnClientItemsRequested="ClaimDetailsByDepartment_OnClientItemsRequested" DropDownWidth="600px"
                                    EnableLoadOnDemand="true">
                                    <WebServiceSettings Path="~/wsReportClaims.asmx" Method="GetRepParties">
                                    </WebServiceSettings>
                                    <HeaderTemplate>
                                        <table>
                                            <tr>
                                                <td align="left" style="width: 100px;">
                                                    <asp:Label ID="lblPartyNum" runat="server" Text="SSN">
                                                    </asp:Label>
                                                </td>
                                                <td align="left" style="width: 300px;">
                                                    <asp:Label ID="lblName" runat="server" Text="Name">
                                                    </asp:Label>
                                                </td>
                                                <td align="left" style="width: 100px;">
                                                    <asp:Label ID="lblDOB" runat="server" Text="DOB">
                                                    </asp:Label>
                                                </td>
                                                <td align="left" style="width: 80px;">
                                                    <asp:Label ID="lblGender" runat="server" Text="Gender">
                                                    </asp:Label>
                                                </td>
                                            </tr>
                                        </table>
                                    </HeaderTemplate>
                                    <ClientItemTemplate>
                                                        <table>
                                                            <tr>
                                                                <td align="left" valign="top" style="width: 100px;">
                                                                    #= Text #
                                                                </td>
                                       
                                                                <td align="left" valign="top" style="width: 300px; white-space: normal;">
                                                                    #= Attributes.PartyName #
                                                                </td>
                                                                <td align="left" valign="top" style="width: 100px">
                                                                    #= Attributes.birth_date #
                                                                </td>
                                                                <td align="left" valign="top" style="width: 80px">
                                                                    #= Attributes.gender #
                                                                </td>
                                                            </tr>
                                                        </table>
                                    </ClientItemTemplate>
                                </telerik:RadComboBox>
                            </td>
                            <td colspan="2">
                                <telerik:RadTextBox ID="rtbEmpName" runat="server" Width="350px" onkeydown="PreventBackSpaceTemp(this, event);"
                                    ReadOnly="true" ClientEvents-OnKeyPress="RestrictEnterKey">
                                </telerik:RadTextBox>
                            </td>
                        </tr>
                        <tr>
                            <td valign="top" align="left">
                                <asp:Label ID="lblPlan" runat="server" Text="Plan">
                                </asp:Label>
                            </td>
                            <td valign="top" align="left">
                                <telerik:RadComboBox Filter="StartsWith" ID="rcbPlanTypes" runat="server" MarkFirstMatch="true"
                                    HighlightTemplatedItems="true" AppendDataBoundItems="true" Height="200px" EmptyMessage=" "
                                    TabIndex="11" AutoPostBack="false" EnableLoadOnDemand="true" OnClientItemsRequesting="rcbPlanTypes_OnClientItemsRequesting"
                                    OnClientItemsRequested="ClaimDetailsByDepartment_OnClientItemsRequested" OnClientDropDownClosed="rcbPlanTypes_OnClientDropDownClosed"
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
                            <td valign="top" align="left">
                                <asp:Label ID="lblClaim" runat="server" Text="Claim Type">
                                </asp:Label>
                            </td>
                            <td valign="top" align="left">
                                <telerik:RadComboBox Filter="StartsWith" ID="rcbClaimType" runat="server" MarkFirstMatch="true"
                                    HighlightTemplatedItems="true" AutoPostBack="false" EnableLoadOnDemand="true"
                                    OnClientItemsRequesting="rcbClaimType_OnClientItemsRequesting" OnClientItemsRequested="ClaimDetailsByDepartment_OnClientItemsRequested"
                                    OnClientDropDownClosed="rcbClaimType_OnClientDropDownClosed" AppendDataBoundItems="true"
                                    TabIndex="12" OnClientSelectedIndexChanged="rcbClaimType_OnClientSelectedIndexChanged"
                                    Height="200px" EmptyMessage=" " Width="130px" DropDownWidth="330px">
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
                                <telerik:RadTextBox ID="rtbClaimFromType" runat="server" Width="140px" ReadOnly="true"
                                    onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                                </telerik:RadTextBox>
                            </td>
                        </tr>
                        <tr>
                            <td valign="top" align="left">
                                <asp:Label ID="lblBenCode" runat="server" Text="Benefit">
                                </asp:Label>
                            </td>
                            <td valign="top" align="left">
                                <telerik:RadComboBox Filter="StartsWith" HighlightTemplatedItems="true" ID="rcbBenefitCodes"
                                    runat="server" Width="130px" OnClientKeyPressing="rcbParties_OnClientKeyPressing"
                                    AutoPostBack="false" OnClientItemsRequesting="rcbBenefitCodes_OnClientItemsRequesting"
                                    OnClientItemsRequested="ClaimDetailsByDepartment_OnClientItemsRequested" TabIndex="13"
                                    OnClientDropDownClosed="rcbBenefitCodes_OnClientDropDownClosed" MarkFirstMatch="true"
                                    DropDownWidth="500px" EnableLoadOnDemand="true">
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
                            <td valign="top" align="left">
                                <asp:Label ID="lblInelCode" runat="server" Text="Inel Code">
                                </asp:Label>
                            </td>
                            <td valign="top" align="left">
                                <telerik:RadComboBox Filter="StartsWith" HighlightTemplatedItems="true" ID="rcbIneligbleCode"
                                    runat="server" Width="130px" OnClientKeyPressing="rcbParties_OnClientKeyPressing"
                                    AutoPostBack="false" OnClientItemsRequesting="rcbIneligbleCode_OnClientItemsRequesting"
                                    OnClientItemsRequested="ClaimDetailsByDepartment_OnClientItemsRequested" TabIndex="14"
                                    OnClientDropDownClosed="rcbIneligbleCode_OnClientDropDownClosed" MarkFirstMatch="true"
                                    DropDownWidth="500px" EnableLoadOnDemand="true">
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
                        <tr>
                            <td valign="top" align="left">
                                <asp:Label ID="lblPOS" runat="server" Text="POS">
                                </asp:Label>
                            </td>
                            <td valign="top" align="left" colspan="3">
                                <telerik:RadComboBox Filter="StartsWith" HighlightTemplatedItems="true" ID="rcbPOS"
                                    runat="server" Width="130px" MarkFirstMatch="true" OnClientKeyPressing="rcbParties_OnClientKeyPressing"
                                    EmptyMessage=" " AutoPostBack="false" EnableLoadOnDemand="true" OnClientItemsRequesting="rcbPOS_OnClientItemsRequesting"
                                    OnClientItemsRequested="ClaimDetailsByDepartment_OnClientItemsRequested" TabIndex="15"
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
                        <tr>
                            <td valign="top" align="left">
                                <asp:Label ID="lblICDType" runat="server" Text="DX Code Type">
                                </asp:Label>
                            </td>
                            <td valign="top" align="left" colspan="3 ">
                                <telerik:RadComboBox Filter="StartsWith" ID="rcbICDType" runat="server" Width="130px"
                                    MarkFirstMatch="true" TabIndex="16" HighlightTemplatedItems="true" DropDownWidth="130px">
                                    <Items>
                                        <telerik:RadComboBoxItem Text="ICD09" Value="ICD09" Selected="true" />
                                        <telerik:RadComboBoxItem Text="ICD10" Value="ICD10" />
                                    </Items>
                                </telerik:RadComboBox>
                            </td>
                        </tr>
                        <tr>
                            <td valign="top" align="left">
                                <asp:Label ID="lblDXRange" runat="server" Text="DX Code Range">
                                </asp:Label>
                            </td>
                            <td valign="top" align="left">
                                <telerik:RadTextBox ID="rtbDxCodeRange" runat="server" TabIndex="17" Width="130px"
                                    Style="text-transform: uppercase" onkeydown="PreventBackSpaceTemp(this, event);"
                                    ClientEvents-OnKeyPress="RestrictEnterKey">
                                </telerik:RadTextBox>
                            </td>
                            <td valign="top" align="left">
                                <asp:Label ID="lblAccLevel" runat="server" Text="Accr Level">
                                </asp:Label>
                            </td>
                            <td valign="top" align="left">
                                <telerik:RadComboBox Filter="StartsWith" HighlightTemplatedItems="true" ID="rcbAccrualLevel"
                                    runat="server" Width="130px" OnClientKeyPressing="rcbParties_OnClientKeyPressing"
                                    OnClientItemsRequested="ClaimDetailsByDepartment_OnClientItemsRequested" MarkFirstMatch="true"
                                    DropDownWidth="160px" OnClientDropDownClosed="rcbAccrualLevel_OnClientDropDownClosed"
                                    AutoPostBack="false" TabIndex="18" EnableLoadOnDemand="true" OnClientItemsRequesting="rcbAccrualLevel_OnClientItemsRequesting"
                                    EmptyMessage="Select">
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
            <tr>
                <td valign="top" align="right">
                    <telerik:RadButton ID="rbPrint" runat="server" Text="Print" OnClientClicking="rbPrint_OnClientClicking"
                        ToolTip="Print" TabIndex="19" AutoPostBack="false" ValidationGroup="vgClmDetbyProv">
                    </telerik:RadButton>
                </td>
            </tr>
        </table>
        <asp:HiddenField ID="hfDefaultToTrdx" runat="server" />
        <asp:HiddenField ID="hfParam" runat="server" Value="" />
        <telerik:RadButton ID="rbfile" runat="server" Style="display: none;">
        </telerik:RadButton>
    </div>
    </form>
</body>
</html>
