<%@ Page Language="VB" AutoEventWireup="false" CodeFile="ClaimDetailsByPlan.aspx.vb"
    Inherits="ReportsMenu_ClaimDetailsByPlan" %>

<%@ Register Src="~/Tools/ucGroupForGrid.ascx" TagName="ucGroupForGrid" TagPrefix="UC" %>
<%@ Register Src="~/Tools/ucCBNetworks.ascx" TagName="ucCBNetworks" TagPrefix="UC" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="fmClmDetByPlan" runat="server">
    <telerik:RadScriptManager ID="rsmClmDetByPlan" runat="server" EnablePageMethods="true">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
            </asp:ScriptReference>
        </Scripts>
    </telerik:RadScriptManager>
    <telerik:RadAjaxLoadingPanel ID="ralpClaimDetailsbyPlan" runat="server">
    </telerik:RadAjaxLoadingPanel>
    <div>
        <telerik:RadScriptBlock ID="rsbClmDetByPlan" runat="server">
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
                        document.getElementById("<%= hfGrpID.ClientID %>").value = sender.get_value();
                    }
                }

                function rcbGroup_DropDownClosed(sender, args) {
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
                    var IncurredDtFrom = $find("<%= rdpIncurDateFrom.ClientID%>").get_selectedDate();
                    var IncurredDtTo = $find("<%= rdpIncurrDateTo.ClientID%>").get_selectedDate();

                    if (document.getElementById("<%= hfGrpID.ClientID %>").value == "") {
                        alert("Please select Group");
                        args.set_cancel(true);
                    }
                    else if ((IncurredDtFrom == null) && (IncurredDtTo != null)) {
                        alert("Please enter Incurred Date From ");
                        args.set_cancel(true);
                    }
                    else if ((IncurredDtFrom != null) && (IncurredDtTo == null)) {
                        alert("Please enter Incurred To");
                        args.set_cancel(true);
                    }
                    else if (!Page_ClientValidate("vgclmDetByPlan")) {
                        args.set_cancel(true);
                    }
                    else {
                        $find("<%=ralpClaimDetailsbyPlan.ClientID%>").show("<%=tblClmDetByEmp.ClientID%>");
                        var MantaoryList = "";
                        var ParmValue = "";
                        var paiddatefrom = "";
                        var paiddateto = "";
                        var grpid = "";
                        var incurreddatefrom = $find("<%=rdpIncurDateFrom.ClientID%>").get_selectedDate();
                        var incurreddateto = $find("<%=rdpIncurrDateTo.ClientID%>").get_selectedDate();
                        var grpid = $find("<%=ucGroupForGrid.ClientID%>" + "_rcbGroup").get_value();
                        var netptyid = $find("<%=ucCBNetworks.ClientID%>" + "_rcbNetworks").get_value();
                        var providerTN = $find("<%=rtbProviderTIN.ClientID%>").get_value();
                        var providerstate = $find("<%=rtbProviderState.ClientID%>").get_value().toUpperCase();
                        var providerzip = $find("<%=rtbProviderZip.ClientID%>").get_value();
                        var SelPtyID = document.getElementById("<%= hfSelPtyID.ClientID%>").value;
                        var plantypes = $find("<%=rcbPlanTypes.ClientID%>").get_value();
                        var claimtype = $find("<%=rcbClaimType.ClientID%>").get_value();
                        var benid = $find("<%=rcbBenefitCodes.ClientID%>").get_value();
                        var inelcode = $find("<%=rcbIneligbleCode.ClientID%>").get_value();
                        var Dxcoderange = $find("<%=rtbDxCodeRange.ClientID%>").get_value();
                        var ICDtype = $find("<%=rcbICDType.ClientID%>").get_value();
                        var pos = $find("<%=rcbPOS.ClientID%>").get_value();
                        var accruallevel = $find("<%=rcbAccrualLevel.ClientID%>").get_value();

                        if ($find("<%=rdpPaidDateFrom.ClientID%>").get_selectedDate() != null) {
                            paiddatefrom = $find("<%=rdpPaidDateFrom.ClientID%>").get_selectedDate().format("MM-dd-yyyy");
                        }

                        if ($find("<%=rdpPaidDtTo.ClientID%>").get_selectedDate() != null) {
                            paiddateto = $find("<%=rdpPaidDtTo.ClientID%>").get_selectedDate().format("MM-dd-yyyy");
                        }

                        MantaoryList = "+P_GRP_ID=" + grpid + "+P_PAID_DATE_FROM=" + paiddatefrom + "+P_PAID_DATE_TO=" + paiddateto;

                        if ($find("<%=rdpIncurDateFrom.ClientID%>").get_selectedDate() != null && $find("<%=rdpIncurrDateTo.ClientID%>").get_selectedDate() != null) {
                            if (ParmValue == "") {
                                ParmValue = MantaoryList + "+P_INCURRED_DATE_FROM=" + incurreddatefrom.format("MM-dd-yyyy") + "+P_INCURRED_DATE_TO=" + incurreddateto.format("MM-dd-yyyy");
                            }
                            else
                                ParmValue = ParmValue + "+P_INCURRED_DATE_FROM=" + incurreddatefrom.format("MM-dd-yyyy") + "+P_INCURRED_DATE_TO=" + incurreddateto.format("MM-dd-yyyy");
                        }

                        if (netptyid != null) {
                            if (ParmValue == "") {
                                ParmValue = MantaoryList + "+P_NET_PTY_ID=" + netptyid;
                            }
                            else {
                                ParmValue = ParmValue + "+P_NET_PTY_ID=" + netptyid;
                            }
                        }

                        if (providerTN != null) {
                            if (ParmValue == "") {
                                ParmValue = MantaoryList + "+P_PROV_TIN=" + providerTN;
                            }
                            else {
                                ParmValue = ParmValue + "+P_PROV_TIN=" + providerTN;
                            }
                        }

                        if (providerstate != null) {
                            if (ParmValue == "") {
                                ParmValue = MantaoryList + "+P_PROV_STATE=" + providerstate;
                            }
                            else {
                                ParmValue = ParmValue + "+P_PROV_STATE=" + providerstate;
                            }
                        }

                        if (providerzip != null) {
                            if (ParmValue == "") {
                                ParmValue = MantaoryList + "+P_PROV_ZIP=" + providerzip;
                            }
                            else {
                                ParmValue = ParmValue + "+P_PROV_ZIP=" + providerzip;
                            }
                        }

                        if (SelPtyID != null) {
                            if (ParmValue == "") {
                                ParmValue = MantaoryList + "+P_EMP_PTY_ID=" + SelPtyID;
                            }
                            else {
                                ParmValue = ParmValue + "+P_EMP_PTY_ID=" + SelPtyID;
                            }
                        }

                        if (plantypes != null) {
                            if (ParmValue == "") {
                                ParmValue = MantaoryList + "+P_PLN_TYP_ID=" + plantypes;
                            }
                            else {
                                ParmValue = ParmValue + "+P_PLN_TYP_ID=" + plantypes;
                            }
                        }

                        if (claimtype != null) {
                            if (ParmValue == "") {
                                ParmValue = MantaoryList + "+P_FRM_TYP_ID=" + claimtype;
                            }
                            else {
                                ParmValue = ParmValue + "+P_FRM_TYP_ID=" + claimtype;
                            }
                        }

                        if (benid != null) {
                            if (ParmValue == "")
                                ParmValue = MantaoryList + "+P_BEN_ID=" + benid;
                            else
                                ParmValue = ParmValue + "+P_BEN_ID=" + benid;
                        }

                        if (inelcode != null) {
                            if (ParmValue == "")
                                ParmValue = MantaoryList + "+P_INE_ID=" + inelcode;
                            else
                                ParmValue = ParmValue + "+P_INE_ID=" + inelcode;
                        }

                        if (pos != null) {
                            if (ParmValue == "")
                                ParmValue = MantaoryList + "+P_POS_ID=" + pos;
                            else
                                ParmValue = ParmValue + "+P_POS_ID=" + pos;
                        }

                        if (Dxcoderange != null) {
                            if (ICDtype != null) {
                                if (ParmValue == "")
                                    ParmValue = MantaoryList + "+P_DX_CODE=" + Dxcoderange + "+P_ICD_TYPE=" + ICDtype;
                                else
                                    ParmValue = ParmValue + "+P_DX_CODE=" + Dxcoderange + "+P_ICD_TYPE=" + ICDtype;
                            }
                        }

                        if (accruallevel != null) {
                            if (ParmValue == "")
                                ParmValue = MantaoryList + "+P_ACC_LVL_ID=" + accruallevel;
                            else
                                ParmValue = ParmValue + "+P_ACC_LVL_ID=" + accruallevel;
                        }

                        if (ParmValue == "") {
                            ParmValue = MantaoryList;
                        }                        

                        if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                            var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                            var i;
                            for (i = 0; i < radioLength; i++) {
                                if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                    if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                        PageMethods.RunClaimDetByPlanReport(ParmValue, RunReportSuccess, RunReportFailure);
                                        break;
                                    }
                                    else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                        wsBackStage.GetReportFileName("claim_det_by_plan", "PDF", ParmValue, RunReportSuccess, RunReportFailure);
                                        break;
                                    }
                                }

                            }
                        }
                        //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"
                        else {
                            if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                                wsBackStage.GetReportFileName("claim_det_by_plan", "PDF", ParmValue, RunReportSuccess, RunReportFailure);
                            }
                            else {
                                PageMethods.RunClaimDetByPlanReport(ParmValue, RunReportSuccess, RunReportFailure);
                            }
                        }
                    }
                }

                function RunReportSuccess(retval) {
                    if (retval.split("|")[0] == "SUCCESS") {
                        document.getElementById("<%= hfParam.ClientID %>").value = retval.split("|")[1];
                        $find("<%=rbFile.ClientID %>").click();
                    }
                    else {
                        alert(retval.split("|")[1]);
                        return false;
                    }
                    $find('<%= ralpClaimDetailsbyPlan.ClientID %>').hide('<%= tblClmDetByEmp.ClientID %>');
                }

                function RunReportFailure(retval) {
                    $find('<%= ralpClaimDetailsbyPlan.ClientID %>').hide('<%= tblClmDetByEmp.ClientID %>');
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
        <asp:HiddenField ID="hfSelPtyID" runat="server" />
        <asp:HiddenField ID="hfGrpID" runat="server" />
        <table id="tblClmDetByEmp" runat="server">
            <tr>
                <td valign="top" align="left">
                    <asp:Label ID="lblMandatory" runat="server" Text="Mandatory Parameters">
                    </asp:Label>
                </td>
            </tr>
            <tr>
                <td>
                    <table>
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
                                        <td valign="middle" align="left" style="white-space: nowrap">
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
                                            <asp:Label ID="lblPaidDtFrm" runat="server" Text="Paid Dt from">
                                            </asp:Label>
                                        </td>
                                        <td valign="top" align="left">
                                            <telerik:RadDatePicker ID="rdpPaidDateFrom" runat="server" Width="130px">
                                                <DateInput ID="diPaidDtFrm" runat="server" MaxDate="01-01-3000" MinDate="01-01-1800"
                                                    DateFormat="MM-dd-yyyy" TabIndex="2">
                                                    <ClientEvents OnKeyPress="RestrictEnterKey" />
                                                </DateInput>
                                            </telerik:RadDatePicker>
                                            <asp:Label ID="lblReqAuditrom" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                            <br />
                                            <asp:RequiredFieldValidator ID="rfvPaidDtFrom" runat="server" ControlToValidate="rdpPaidDateFrom"
                                                ErrorMessage="Please enter Paid Date From" Display="Dynamic" ForeColor="Red"
                                                ValidationGroup="vgclmDetByPlan"></asp:RequiredFieldValidator>
                                        </td>
                                        <td valign="top" align="left" style="width: 2px">
                                            <asp:Label ID="lblTo" runat="server" Text="To">
                                            </asp:Label>
                                        </td>
                                        <td valign="top" align="left">
                                            <telerik:RadDatePicker ID="rdpPaidDtTo" runat="server" Culture="en-US" Width="130px">
                                                <DateInput ID="diPaidDtTo" runat="server" MaxDate="01-01-3000" MinDate="01-01-1800"
                                                    DateFormat="MM-dd-yyyy" TabIndex="3">
                                                    <ClientEvents OnKeyPress="RestrictEnterKey" />
                                                </DateInput>
                                            </telerik:RadDatePicker>
                                            <asp:Label ID="lblReqPaidDtTo" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                            <br />
                                            <asp:RequiredFieldValidator ID="rfvPaidDtTo" runat="server" ControlToValidate="rdpPaidDtTo"
                                                ErrorMessage="Please enter Paid Date To" Display="Dynamic" ForeColor="Red" ValidationGroup="vgclmDetByPlan"></asp:RequiredFieldValidator>
                                            <asp:CompareValidator ID="cvPaidDtTo" runat="server" ControlToCompare="rdpPaidDateFrom"
                                                ForeColor="Red" Type="Date" Display="Dynamic" ValidationGroup="vgclmDetByPlan"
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
                    <table>
                        <tr>
                            <td>
                                <table>
                                    <tr>
                                        <td valign="top" align="left" style="width: 120px; padding-left: 30px">
                                            <asp:Label ID="lblInCurrDtFrom" runat="server" Text="Incurred Dt from">
                                            </asp:Label>
                                        </td>
                                        <td valign="top" align="left" width="140px">
                                            <telerik:RadDatePicker ID="rdpIncurDateFrom" runat="server" Width="130px">
                                                <DateInput ID="diIncurDatefrm" runat="server" MaxDate="01-01-3000" MinDate="01-01-1800"
                                                    DateFormat="MM-dd-yyyy" TabIndex="4">
                                                    <ClientEvents OnKeyPress="RestrictEnterKey" />
                                                </DateInput>
                                            </telerik:RadDatePicker>
                                        </td>
                                        <td valign="top" align="left" style="width: 6px;">
                                            <asp:Label ID="lblIncurrTo" runat="server" Text="To">
                                            </asp:Label>
                                        </td>
                                        <td valign="top" align="left">
                                            <telerik:RadDatePicker ID="rdpIncurrDateTo" runat="server" Culture="en-US" Width="130px">
                                                <DateInput ID="diProcTHrough" runat="server" MaxDate="01-01-3000" MinDate="01-01-1800"
                                                    DateFormat="MM-dd-yyyy" TabIndex="5">
                                                    <ClientEvents OnKeyPress="RestrictEnterKey" />
                                                </DateInput>
                                            </telerik:RadDatePicker>
                                            <br />
                                            <asp:CompareValidator ID="cvIncurredDate" runat="server" ControlToCompare="rdpIncurDateFrom"
                                                ForeColor="Red" Type="Date" Display="Dynamic" ValidationGroup="vgclmDetByPlan"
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
                                            <asp:Label ID="lblProvTin" runat="server" Text="Prov TIN">
                                            </asp:Label>
                                        </td>
                                        <td valign="top" align="left">
                                            <telerik:RadTextBox ID="rtbProviderTIN" runat="server" Width="130px" TabIndex="9"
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
                                            <asp:Label ID="lblProvState" runat="server" Text="Prov State">
                                            </asp:Label>
                                        </td>
                                        <td valign="top" align="left" width="140px">
                                            <telerik:RadTextBox ID="rtbProviderState" runat="server" Width="130px" TabIndex="10"
                                                Style="text-transform: uppercase" ClientEvents-OnKeyPress="RestrictEnterKey">
                                            </telerik:RadTextBox>
                                        </td>
                                        <td valign="top" align="left" style="width: 80px;">
                                            <asp:Label ID="lblProvZip" runat="server" Text="Prov Zip">
                                            </asp:Label>
                                        </td>
                                        <td valign="top" align="left">
                                            <telerik:RadTextBox ID="rtbProviderZip" runat="server" Width="130px" TabIndex="11"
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
                                                TabIndex="12" OnClientItemsRequested="rcbParties_OnClientItemsRequested" OnClientDropDownClosed="rcbParties_OnClientDropDownClosed"
                                                OnClientSelectedIndexChanged="rcbParties_OnClientSelectedIndexChanged" DropDownWidth="500px"
                                                EnableLoadOnDemand="true">
                                                <WebServiceSettings Path="~/wsReportClaims.asmx" Method="GetRepParties">
                                                </WebServiceSettings>
                                                <HeaderTemplate>
                                                    <table width="470px">
                                                        <tr>
                                                            <td align="left" style="width: 80px;">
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
                                            <asp:Label ID="lblName" runat="server" Text="">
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
                                                OnClientKeyPressing="rcbParties_OnClientKeyPressing" TabIndex="13" AutoPostBack="false"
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
                                                OnClientItemsRequested="rcbParties_OnClientItemsRequested" TabIndex="14" OnClientSelectedIndexChanged="rcbClaimType_OnClientSelectedIndexChanged"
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
                                                TabIndex="15" MarkFirstMatch="true" OnClientItemsRequested="rcbParties_OnClientItemsRequested"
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
                                                TabIndex="16" OnClientItemsRequested="rcbParties_OnClientItemsRequested" MarkFirstMatch="true"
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
                                                OnClientItemsRequested="rcbParties_OnClientItemsRequested" TabIndex="18" Filter="StartsWith"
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
                                                TabIndex="21" HighlightTemplatedItems="true" Filter="StartsWith" DropDownWidth="130px">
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
                                            <telerik:RadTextBox ID="rtbDxCodeRange" runat="server" Width="130px" TabIndex="22"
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
                                                OnClientItemsRequested="rcbParties_OnClientItemsRequested" TabIndex="23" EnableLoadOnDemand="true"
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
                    <table width="699px">
                        <tr>
                            <td align="right" valign="top">
                                <telerik:RadButton ID="rbPrint" runat="server" Text="Print" ValidationGroup="vgclmDetByPlan"
                                    TabIndex="24" AutoPostBack="false" OnClientClicking="rbPrint_OnClientClicking"
                                    Font-Bold="true">
                                </telerik:RadButton>
                                <asp:HiddenField ID="hfParam" runat="server" Value="" />
                                <telerik:RadButton ID="rbFile" runat="server" Style="display: none;">
                                </telerik:RadButton>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
        </table>
        <asp:HiddenField ID="hfDefaultToTrdx" runat="server" />
    </div>
    </form>
</body>
</html>
