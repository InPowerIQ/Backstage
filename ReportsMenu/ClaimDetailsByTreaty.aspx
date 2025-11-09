<%@ Page Language="VB" AutoEventWireup="false" CodeFile="ClaimDetailsByTreaty.aspx.vb"
    Inherits="ReportsMenu_ClaimDetailsByTreaty" %>

<%@ Register Src="~/Tools/ucGroupForGrid.ascx" TagName="ucGroupForGrid" TagPrefix="UC" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmClaimDetailsByTreaty" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmClaimDetailsByTreaty" runat="server" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
                </asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpClaimDetailsByTreaty" runat="server" BackgroundPosition="Center"
            IsSticky="false">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadScriptBlock ID="rsbClaimDetailsByTreaty" runat="server">
            <script type="text/javascript" language="javascript">

                var alertFlag = "YES";

                $(document).ready(function () { $("input").attr("autocomplete", "off"); });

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
                        if (args.get_domEvent().keyCode == "9") {
                            sender.set_value(sender.get_highlightedItem().get_value());
                        }
                    }
                }

                function rcbForTreaty_OnClientItemsRequesting(sender, args) {
                    sender.trackChanges();
                    args.get_context()["match"] = sender.get_text();
                }

                function rcbForTreaty_OnClientItemsRequested(sender, args) {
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

                function rcbForTreaty_OnClientDropDownClosed(sender, args) {
                    if (sender.get_text() == "") {
                        sender.set_value("");
                        sender.set_text("");
                    }
                }

                function rcbGroupFrom_OnClientSelectedIndexChanged(sender, args) {
                    if (sender.get_selectedItem() != null) {
                        $find("<%= rtbGroupFromName.ClientID %>").set_value(sender.get_selectedItem().get_attributes().getAttribute("name"));
                        document.getElementById("<%= hfFromGrpID.ClientID %>").value = sender.get_selectedItem().get_value();
                    }
                }

                function rcbGroupFrom_DropDownClosed(sender, args) {
                    if (sender.get_value() == "") {
                        $find("<%= rtbGroupFromName.ClientID %>").set_value("");
                        sender.set_value("");
                        document.getElementById("<%= hfFromGrpID.ClientID %>").value = "";
                    }
                }

                function rcbGroupTo_OnClientSelectedIndexChanged(sender, args) {
                    if (sender.get_selectedItem() != null) {
                        $find("<%= rtbGroupToName.ClientID %>").set_value(sender.get_selectedItem().get_attributes().getAttribute("name"));
                        document.getElementById("<%= hfToGrpID.ClientID %>").value = sender.get_selectedItem().get_value();
                    }
                }

                function rcbGroupTo_DropDownClosed(sender, args) {
                    if (sender.get_value() == "") {
                        $find("<%= rtbGroupToName.ClientID %>").set_value("");
                        sender.set_value("");
                        document.getElementById("<%= hfToGrpID.ClientID %>").value = "";
                    }
                }

                function rcbPlanType_OnClientDropDownClosed(sender, args) {
                    if (sender.get_text() == "") {
                        sender.set_value("");
                        sender.set_text("");
                    }
                }

                function rcbNetwork_OnClientItemsRequesting(sender, args) {
                    sender.trackChanges();
                    args.get_context()["match"] = sender.get_text();
                }

                function rcbNetwork_OnClientItemsRequested(sender, args) {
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

                function rcbNetwork_OnClientSelectedIndexChanged(sender, args) {
                    if (sender.get_selectedItem() != null) {
                        $find("<%= rtbNetwork.ClientID %>").set_value(sender.get_selectedItem().get_attributes().getAttribute("name"));
                    }
                }

                function rcbNetwork_OnClientDropDownClosed(sender, args) {
                    if (sender.get_value() == "") {
                        $find("<%= rtbNetwork.ClientID %>").set_value("");
                        sender.set_value("");
                    }
                }

                function rcbEmpSSN_OnClientItemsRequesting(sender, args) {
                    sender.trackChanges();
                    args.get_context()["match"] = sender.get_text();
                }

                function rcbEmpSSN_OnClientItemsRequested(sender, args) {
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

                function rcbEmpSSN_OnClientSelectedIndexChanged(sender, args) {
                    if (sender.get_selectedItem() != null) {
                        $find("<%= rtbEmpName.ClientID %>").set_value(sender.get_selectedItem().get_attributes().getAttribute("ptyName"));
                    }
                }

                function rcbEmpSSN_OnClientDropDownClosed(sender, args) {
                    if (sender.get_value() == "") {
                        $find("<%= rtbEmpName.ClientID %>").set_value("");
                        sender.set_value("");
                    }
                }

                function rcbClaimType_OnClientSelectedIndexChanged(sender, args) {
                    if (sender.get_selectedItem() != null) {
                        var lblDescription = $telerik.findElement(args.get_item().get_element(), "lblDescription").innerHTML;
                        $find("<%= rtbClaimType.ClientID %>").set_value(lblDescription);
                    }
                }

                function rcbClaimType_OnClientDropDownClosed(sender, args) {
                    if (sender.get_value() == "") {
                        $find("<%= rtbClaimType.ClientID %>").set_value("");
                        sender.set_value("");
                    }
                }

                function rcbBenefit_OnClientItemsRequesting(sender, args) {
                    sender.trackChanges();
                    args.get_context()["match"] = sender.get_text();
                }

                function rcbBenefit_OnClientItemsRequested(sender, args) {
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

                function rcbBenefit_OnClientSelectedIndexChanged(sender, args) {
                    if (sender.get_selectedItem() != null) {
                        $find("<%= rtbBenDesc.ClientID %>").set_value(sender.get_selectedItem().get_attributes().getAttribute("description"));
                    }
                }

                function rcbBenefit_OnClientDropDownClosed(sender, args) {
                    if (sender.get_value() == "") {
                        $find("<%= rtbBenDesc.ClientID %>").set_value("");
                        sender.set_value("");
                    }
                }

                function rcbInelCode_OnClientItemsRequesting(sender, args) {
                    sender.trackChanges();
                    args.get_context()["match"] = sender.get_text();
                }

                function rcbInelCode_OnClientItemsRequested(sender, args) {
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

                function rcbInelCode_OnClientSelectedIndexChanged(sender, args) {
                    if (sender.get_selectedItem() != null) {
                        $find("<%= rtbInelCode.ClientID %>").set_value(sender.get_selectedItem().get_attributes().getAttribute("ine_comment"));
                    }
                }

                function rcbInelCode_OnClientDropDownClosed(sender, args) {
                    if (sender.get_value() == "") {
                        $find("<%= rtbInelCode.ClientID %>").set_value("");
                        sender.set_value("");
                    }
                }

                function rcbComboBox_OnClientDropDownClosed(sender, args) {
                    if (sender.get_text() == "") {
                        sender.set_value("");
                        sender.set_text("");
                    }
                }

                function rbPrint_OnClientClicking(sender, args) {
                    if (!Page_ClientValidate("valClaimDetails")) {
                        args.set_cancel(true);
                    }

                    else if ((document.getElementById("<%= hfFromGrpID.ClientID %>").value == "" && document.getElementById("<%= hfToGrpID.ClientID %>").value != "") || (document.getElementById("<%= hfFromGrpID.ClientID %>").value != "" && document.getElementById("<%= hfToGrpID.ClientID %>").value == "")) {
                        alert("Please enter both Group FROM and TO");
                        args.set_cancel(true);
                    }

                    else if (($find("<%= rdpIncDtFrom.ClientID %>").get_selectedDate() == null && $find("<%= rdpIncDtTo.ClientID %>").get_selectedDate() != null) || ($find("<%= rdpIncDtFrom.ClientID %>").get_selectedDate() != null && $find("<%= rdpIncDtTo.ClientID %>").get_selectedDate() == null)) {
                        alert("Please enter both incurred date FROM and TO");
                        args.set_cancel(true);
                    }
                }

                function rtbProvTIN_OnValueChanged(sender, args) {
                    if (sender.get_value() != "") {
                        var provTIN = sender.get_value();
                        PageMethods.GetProvTIN(provTIN, GetProvTINSuccess, GetProvTINFailure)
                    }
                }

                function GetProvTINSuccess(result) {
                    if (result != "") {
                        alert(result);
                        $find("<%= rtbProvTIN.ClientID %>").focus();
                    }
                }

                function GetProvTINFailure(result) {
                    alert(result.get_message());
                }

                function rbPrint_OnClientClicked(sender, args) {
                    var incurdateformat = "";
                    $find("<%= ralpClaimDetailsByTreaty.ClientID%>").show("<%= tblClaimDetailsByTreaty.ClientID%>");
                    var incurdatefrom = $find("<%= rdpIncDtFrom.ClientID%>").get_selectedDate();
                    var incurdateto = $find("<%= rdpIncDtTo.ClientID%>").get_selectedDate();
                    var fortreaty = $find("<%= rcbForTreaty.ClientID%>").get_value();
                    var fromgrpid = document.getElementById("hfFromGrpID").value;
                    var togrpid = document.getElementById("hfToGrpID").value;
                    var paiddatefrom = $find("<%= rdpPaidDateFrom.ClientID%>").get_selectedDate();
                    var paiddateto = $find("<%= rdpPaidDateTo.ClientID%>").get_selectedDate();
                    var network = $find("<%= rcbNetwork.ClientID%>").get_value();
                    var providertin = $find("<%= rtbProvTIN.ClientID%>").get_value();
                    var providerstate = $find("<%= rtbProvState.ClientID%>").get_value().toUpperCase();
                    var providerzip = $find("<%= rtbProvZip.ClientID%>").get_value();
                    var empssn = $find("<%= rcbEmpSSN.ClientID%>").get_value();
                    var plantype = $find("<%= rcbPlanType.ClientID%>").get_value();
                    var claimtype = $find("<%= rcbClaimType.ClientID%>").get_value();
                    var benefit = $find("<%= rcbBenefit.ClientID%>").get_value();
                    var inelcode = $find("<%= rcbInelCode.ClientID%>").get_value();
                    var pos = $find("<%= rcbPOS.ClientID%>").get_value();
                    var dxcoderange = $find("<%= rtbDXCodeRange.ClientID%>").get_value();
                    var accruallevel = $find("<%= rcbAccrLevel.ClientID%>").get_value();
                    var procedurecode = $find("<%= rcbProcedureCode.ClientID%>").get_value();                   
                    if (incurdatefrom != null && incurdateto != null) {
                        incurdateformat = "+P_INCURRED_DATE_FROM=" + incurdatefrom.format("MM-dd-yyyy") + "+P_INCURRED_DATE_TO=" + incurdateto.format("MM-dd-yyyy");
                    }
                    if (sender.get_id().toString().indexOf("rbPrint") != -1) {
                        var paramlist = "+P_treaty_id=" + fortreaty + "+P_FROM_GRP_ID=" + fromgrpid + "+P_TO_GRP_ID=" + togrpid + "+P_PAID_DATE_FROM=" + paiddatefrom.format("MM-dd-yyyy") + "+P_PAID_DATE_TO=" + paiddateto.format("MM-dd-yyyy") + incurdateformat + "+P_NET_PTY_ID=" + network + "+P_PROV_tin=" + providertin + "+P_PROV_STATE=" + providerstate + "+P_PROV_ZIP=" + providerzip + "+P_EMP_PTY_ID=" + empssn + "+P_PLN_TYP_ID=" + plantype + "+P_FRM_TYP_ID=" + claimtype + "+P_BEN_ID=" + benefit + "+P_INE_ID=" + inelcode + "+P_POS_ID=" + pos + "+P_DX_CODE=" + dxcoderange + "+P_ACC_LVL_ID=" + accruallevel + "+P_PRC_ID=" + procedurecode;
                        if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                            var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                            var i;
                            for (i = 0; i < radioLength; i++) {
                                if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                    if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                        PageMethods.RunClaimDetailsByTreaty(paramlist, RunReportSuccess, RunReportFailure);
                                        // To call new trdx report via webservice call
                                        break;
                                    }
                                    else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                        // To Call  rdf report
                                        wsBackStage.GetReportFileName("clm_det_by_treaty", "PDF", paramlist, RunReportSuccess, RunReportFailure);
                                        break;
                                    }
                                }
                            }
                        }
                        //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"
                        else {
                            if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                                // To Call  rdf report
                                wsBackStage.GetReportFileName("clm_det_by_treaty", "PDF", paramlist, RunReportSuccess, RunReportFailure);
                            }
                            else {
                                PageMethods.RunClaimDetailsByTreaty(paramlist, RunReportSuccess, RunReportFailure);
                                // To call new trdx report via webservice call
                            }
                        }
                    }
                    else {
                        paiddatefrom = paiddatefrom.format("dd-MMM-yyyy");
                        paiddateto = paiddateto.format("dd-MMM-yyyy");
                        if (incurdatefrom == null) {
                            incurdatefrom = "";
                        }
                        else {
                            incurdatefrom = incurdatefrom.format("dd-MMM-yyyy");
                        }
                        if (incurdateto == null) {
                            incurdateto = "";
                        }
                        else {
                            incurdateto = incurdateto.format("dd-MMM-yyyy");
                        }
                        PageMethods.CallTRDXStoredProcedure(incurdatefrom, incurdateto, fortreaty, fromgrpid, togrpid, paiddatefrom, paiddateto,  providertin, providerstate, providerzip, empssn, plantype, claimtype, benefit, inelcode, pos, dxcoderange, accruallevel, procedurecode, RunReportSuccess, RunReportFailure);
                    }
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
                    $find('<%= ralpClaimDetailsByTreaty.ClientID %>').hide('<%= tblClaimDetailsByTreaty.ClientID %>');

                }

                function RunReportFailure(retval) {
                    $find('<%= ralpClaimDetailsByTreaty.ClientID %>').hide('<%= tblClaimDetailsByTreaty.ClientID %>');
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

                    function rcbProcedureCode_OnClientDropDownClosed(sender, args) {
                        if (sender.get_value() == "") {
                            $find("<%= rtbProcedure.ClientID %>").set_value("");
                        }
                    }

                    function rcbProcedureCode_OnClientSelectedIndexChanged(sender, args) {
                        if (sender.get_value() != "") {
                            $find("<%= rtbProcedure.ClientID %>").set_value(sender.get_selectedItem().get_attributes().getAttribute("prc_desc"));
                        }
                    }


                    function rcbProcedureCode_OnClientItemsRequesting(sender, args) {
                        args.get_context()["matchStr"] = sender.get_text();
                    }

                    function rcbProcedureCode_OnClientItemsRequested(sender, args) {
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
        <table id="tblClaimDetailsByTreaty" runat="server" style="table-layout: fixed">
            <tr>
                <td>
                    <table>
                        <tr>
                            <td valign="top">
                                <asp:Label ID="lblMandatory" runat="server" Text="Mandatory"></asp:Label>
                            </td>
                        </tr>
                        <tr>
                            <td style="width: 140px; vertical-align: top">
                                <asp:Label ID="lblPaidDateFrom" runat="server" Text="Paid Date From"></asp:Label>
                            </td>
                            <td valign="top" style="width: 160px">
                                <telerik:RadDatePicker ID="rdpPaidDateFrom" runat="server" Width="110px" MinDate="01-01-1900"
                                    MaxDate="01-01-3000">
                                    <DateInput ID="diPaidDateFrom" runat="server" DateFormat="MM-dd-yyyy" TabIndex="1"
                                        ClientEvents-OnKeyPress="RestrictEnterKey">
                                    </DateInput>
                                </telerik:RadDatePicker>
                                <asp:Label ID="lblrfvPaidFrom" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                <asp:RequiredFieldValidator ID="rfvPaidDateFrom" runat="server" Display="Dynamic"
                                    ForeColor="Red" ErrorMessage="<br/>Please enter Paid date FROM" ValidationGroup="valClaimDetails"
                                    ControlToValidate="rdpPaidDateFrom">
                                </asp:RequiredFieldValidator>
                            </td>
                            <td valign="top" style="width: 30px">
                                <asp:Label ID="lblPaidDateTo" runat="server" Text="To">
                                </asp:Label>
                            </td>
                            <td valign="top">
                                <telerik:RadDatePicker ID="rdpPaidDateTo" runat="server" Width="110px" MinDate="01-01-1900"
                                    MaxDate="01-01-3000">
                                    <DateInput ID="diPaidDateTo" runat="server" DateFormat="MM-dd-yyyy" TabIndex="2"
                                        ClientEvents-OnKeyPress="RestrictEnterKey">
                                    </DateInput>
                                </telerik:RadDatePicker>
                                <asp:Label ID="lblrfvPaidTo" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                <asp:RequiredFieldValidator ID="rfvPaidDateTo" runat="server" Display="Dynamic" ForeColor="Red"
                                    ErrorMessage="<br/>Please enter Paid date TO" ValidationGroup="valClaimDetails"
                                    ControlToValidate="rdpPaidDateTo">
                                </asp:RequiredFieldValidator>
                                <asp:CompareValidator ID="cvPaidDate" runat="server" ControlToCompare="rdpPaidDateFrom"
                                    Operator="GreaterThanEqual" ControlToValidate="rdpPaidDateTo" ForeColor="Red" ValidationGroup="valClaimDetails"
                                    Display="Dynamic" ErrorMessage="<br/>Please check the Date Range"></asp:CompareValidator>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
            <tr>
                <td>
                    <table>
                        <tr>
                            <td valign="top">
                                <asp:Label ID="lblOptional" runat="server" Text="Optional Parameters">
                                </asp:Label>
                            </td>
                        </tr>
                        <tr>
                            <td style="width: 140px; vertical-align: top">
                                <asp:Label ID="lblForTreaty" runat="server"> For Treaty <span style="color :blue">**</span> </asp:Label>
                            </td>
                            <td valign="top">
                                <telerik:RadComboBox ID="rcbForTreaty" runat="server" AppendDataBoundItems="true"
                                    DropDownWidth="530px" MarkFirstMatch="true" Filter="StartsWith" EmptyMessage=""
                                    EnableLoadOnDemand="true" Width="305px" HighlightTemplatedItems="true" TabIndex="3"
                                    OnClientKeyPressing="OnClientKeyPressing" OnClientItemsRequesting="rcbForTreaty_OnClientItemsRequesting"
                                    OnClientItemsRequested="rcbForTreaty_OnClientItemsRequested" OnClientDropDownClosed="rcbForTreaty_OnClientDropDownClosed">
                                    <HeaderTemplate>
                                        <table>
                                            <tr>
                                                <td align="left" valign="top" style="width: 300px">
                                                    <asp:Label ID="lblHdrTretyDesc" runat="server" Text="Description"></asp:Label>
                                                </td>
                                                <td align="left" valign="top" style="width: 110px">
                                                    <asp:Label ID="lblHdrEffDate" runat="server" Text="Eff Date"></asp:Label>
                                                </td>
                                                <td align="left" valign="top">
                                                    <asp:Label ID="lblHdrTermDate" runat="server" Text="Term Date"></asp:Label>
                                                </td>
                                            </tr>
                                        </table>
                                    </HeaderTemplate>
                                    <ClientItemTemplate>
                                        <table>
                                            <tr>
                                                <td align="left" valign="top" style="width: 300px">
                                                    #= Text #
                                                </td>
                                                <td align="left" valign="top" style="width: 110px">
                                                    #= Attributes.effDate #
                                                </td>
                                                <td align="left" valign="top">
                                                    #= Attributes.termDate #
                                                </td>
                                            </tr>
                                        </table>
                                    </ClientItemTemplate>
                                    <WebServiceSettings Path="ClaimDetailsByTreaty.aspx" Method="GetTreaties">
                                    </WebServiceSettings>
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
                            <td style="width: 140px; vertical-align: top">
                                <asp:Label ID="lblGroupFrom" runat="server"> Group From <span style="color :blue">**</span> </asp:Label>
                            </td>
                            <td valign="top" style="width: 160px">
                                <UC:ucGroupForGrid ID="ucGroupForGridFrom" runat="server" />
                            </td>
                            <td valign="top">
                                <telerik:RadTextBox ID="rtbGroupFromName" runat="server" Width="415px" ReadOnly="true"
                                    ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                </telerik:RadTextBox>
                            </td>
                        </tr>
                        <tr>
                            <td valign="top">
                                <asp:Label ID="lblGroupTo" runat="server">  Group To <span style="color :blue">**</span> </asp:Label>
                            </td>
                            <td valign="top">
                                <UC:ucGroupForGrid ID="ucGroupForGridTo" runat="server" />
                            </td>
                            <td valign="top">
                                <telerik:RadTextBox ID="rtbGroupToName" runat="server" Width="415px" ReadOnly="true"
                                    ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                </telerik:RadTextBox>
                            </td>
                        </tr>
                        <tr>
                            <td valign="top">
                                <asp:Label ID="lblPlanType" runat="server" Text="Plan Type"></asp:Label>
                            </td>
                            <td valign="top">
                                <telerik:RadComboBox ID="rcbPlanType" runat="server" TabIndex="6" Width="150px" Filter="StartsWith"
                                    MarkFirstMatch="true" HighlightTemplatedItems="true" ChangeTextOnKeyBoardNavigation="true"
                                    AppendDataBoundItems="true" OnClientKeyPressing="OnClientKeyPressing" DataSourceID="sdsPlanType"
                                    DataTextField="pln_typ_code" DataValueField="pln_typ_id" EmptyMessage="Select"
                                    OnClientDropDownClosed="rcbPlanType_OnClientDropDownClosed">
                                    <Items>
                                        <telerik:RadComboBoxItem runat="server" Text="Select" Value="" />
                                    </Items>
                                </telerik:RadComboBox>
                                <asp:SqlDataSource ID="sdsPlanType" runat="server" ProviderName="System.Data.OracleClient"
                                    SelectCommand="SELECT
	                                                    pln_typ_id
	                                                    , pln_typ_code
                                                    FROM
  	                                                    plan_types
                                                    ORDER BY
  	                                                    pln_typ_code "></asp:SqlDataSource>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
            <tr>
                <td>
                    <table>
                        <tr>
                            <td style="width: 140px; vertical-align: top">
                                <asp:Label ID="lblIncDateFrom" runat="server" Text="Incurred Dt From"></asp:Label>
                            </td>
                            <td valign="top" style="width: 160px">
                                <telerik:RadDatePicker ID="rdpIncDtFrom" runat="server" MinDate="01-01-1900" MaxDate="01-01-3000"
                                    Width="110px">
                                    <DateInput ID="diIncDtFrom" runat="server" DateFormat="MM-dd-yyyy" TabIndex="7" ClientEvents-OnKeyPress="RestrictEnterKey">
                                    </DateInput>
                                </telerik:RadDatePicker>
                            </td>
                            <td valign="top" style="width: 30px; padding-left: 40px">
                                <asp:Label ID="lblIncDateTo" runat="server" Text="To"></asp:Label>
                            </td>
                            <td valign="top">
                                <telerik:RadDatePicker ID="rdpIncDtTo" runat="server" MinDate="01-01-1900" MaxDate="01-01-3000"
                                    Width="110px">
                                    <DateInput ID="diIncDtTo" runat="server" DateFormat="MM-dd-yyyy" TabIndex="8" ClientEvents-OnKeyPress="RestrictEnterKey">
                                    </DateInput>
                                </telerik:RadDatePicker>
                                <asp:CompareValidator ID="cvIncDate" runat="server" ControlToCompare="rdpIncDtFrom"
                                    Operator="GreaterThanEqual" ControlToValidate="rdpIncDtTo" ForeColor="Red" ValidationGroup="valClaimDetails"
                                    Display="Dynamic" ErrorMessage="<br/>Please check the Date Range"></asp:CompareValidator>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
            <tr>
                <td>
                    <table>
                        <tr>
                            <td style="width: 140px; vertical-align: top">
                                 <asp:Label ID="lblNetwork" runat="server"> Network <span style="color :blue">**</span></asp:Label>
                            </td>
                            <td valign="top" style="width: 160px">
                                <telerik:RadComboBox ID="rcbNetwork" runat="server" AppendDataBoundItems="true" DropDownWidth="450px"
                                    Width="150px" MarkFirstMatch="true" Filter="StartsWith" EmptyMessage="" EnableLoadOnDemand="true"
                                    HighlightTemplatedItems="true" TabIndex="9" OnClientKeyPressing="OnClientKeyPressing"
                                    OnClientItemsRequesting="rcbNetwork_OnClientItemsRequesting" OnClientItemsRequested="rcbNetwork_OnClientItemsRequested"
                                    OnClientSelectedIndexChanged="rcbNetwork_OnClientSelectedIndexChanged" OnClientDropDownClosed="rcbNetwork_OnClientDropDownClosed">
                                    <HeaderTemplate>
                                        <table>
                                            <tr>
                                                <td align="left" valign="top" style="width: 150px">
                                                    <asp:Label ID="lblHdrPtyNum" runat="server" Text="Pty Num"></asp:Label>
                                                </td>
                                                <td align="left" valign="top">
                                                    <asp:Label ID="lblHdrName" runat="server" Text="Name"></asp:Label>
                                                </td>
                                            </tr>
                                        </table>
                                    </HeaderTemplate>
                                    <ClientItemTemplate>
                                        <table>
                                            <tr>
                                                <td align="left" valign="top" style="width: 150px">
                                                    #= Text #
                                                </td>
                                                <td align="left" valign="top">
                                                    #= Attributes.name #
                                                </td>                                                
                                            </tr>
                                        </table>
                                    </ClientItemTemplate>
                                    <WebServiceSettings Path="ClaimDetailsByTreaty.aspx" Method="GetNetwork">
                                    </WebServiceSettings>
                                </telerik:RadComboBox>
                            </td>
                            <td valign="top">
                                <telerik:RadTextBox ID="rtbNetwork" runat="server" Width="415px" ReadOnly="true"
                                    ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                </telerik:RadTextBox>
                            </td>
                        </tr>
                        <tr>
                            <td valign="top">
                                <asp:Label ID="lblProvTIN" runat="server" Text="Prov TIN"></asp:Label>
                            </td>
                            <td valign="top">
                                <telerik:RadTextBox ID="rtbProvTIN" runat="server" Width="150px" ClientEvents-OnKeyPress="RestrictEnterKey"
                                    TabIndex="10" ClientEvents-OnValueChanged="rtbProvTIN_OnValueChanged">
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
                            <td style="width: 140px; vertical-align: top">
                                <asp:Label ID="lblProvState" runat="server" Text="Prov State"></asp:Label>
                            </td>
                            <td valign="top" style="width: 160px">
                                <telerik:RadTextBox ID="rtbProvState" runat="server" Width="50px" TabIndex="11" ClientEvents-OnKeyPress="RestrictEnterKey"
                                    Style="text-transform: uppercase">
                                </telerik:RadTextBox>
                            </td>
                            <td valign="top" style="width: 70px; text-align: center">
                                <asp:Label ID="lblProvZip" runat="server" Text="Prov Zip"></asp:Label>
                            </td>
                            <td valign="top">
                                <telerik:RadTextBox ID="rtbProvZip" runat="server" Width="100px" TabIndex="12" ClientEvents-OnKeyPress="RestrictEnterKey">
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
                            <td style="width: 140px; vertical-align: top">
                               <asp:Label ID="lblEmpSSN" runat="server"> Emp SSN <span style="color :blue">**</span> </asp:Label> 
                            </td>
                            <td valign="top" style="width: 160px">
                                <telerik:RadComboBox ID="rcbEmpSSN" runat="server" AppendDataBoundItems="true" DropDownWidth="600px"
                                    Width="150px" MarkFirstMatch="true" Filter="StartsWith" EmptyMessage="" EnableLoadOnDemand="true"
                                    HighlightTemplatedItems="true" TabIndex="13" OnClientKeyPressing="OnClientKeyPressing"
                                    OnClientItemsRequesting="rcbEmpSSN_OnClientItemsRequesting" OnClientItemsRequested="rcbEmpSSN_OnClientItemsRequested"
                                    OnClientSelectedIndexChanged="rcbEmpSSN_OnClientSelectedIndexChanged" OnClientDropDownClosed="rcbEmpSSN_OnClientDropDownClosed">
                                    <HeaderTemplate>
                                        <table>
                                            <tr>
                                                <td align="left" valign="top" style="width: 150px">
                                                    <asp:Label ID="lblHdrEmpSSN" runat="server" Text="SSN"></asp:Label>
                                                </td>
                                                <td align="left" valign="top" style="width: 250px">
                                                    <asp:Label ID="lblHdrEmpName" runat="server" Text="Name"></asp:Label>
                                                </td>
                                                <td align="left" valign="top" style="width: 110px">
                                                    <asp:Label ID="lblHdrEmpDOB" runat="server" Text="DOB"></asp:Label>
                                                </td>
                                                <td align="left" valign="top">
                                                    <asp:Label ID="lblHdrEmpGender" runat="server" Text="Gender"></asp:Label>
                                                </td>
                                            </tr>
                                        </table>
                                    </HeaderTemplate>
                                    <ClientItemTemplate>
                                        <table>
                                            <tr>
                                                <td align="left" valign="top" style="width: 150px">
                                                    #= Text #
                                                </td>
                                                <td align="left" valign="top" style="width: 250px">
                                                    #= Attributes.ptyName #
                                                </td>
                                                <td align="left" valign="top" style="width: 110px">
                                                    #= Attributes.DOB #
                                                </td>
                                                <td align="left" valign="top">
                                                    #= Attributes.gender #
                                                </td>
                                            </tr>
                                        </table>
                                    </ClientItemTemplate>
                                    <WebServiceSettings Path="ClaimDetailsByTreaty.aspx" Method="GetEmpSSN">
                                    </WebServiceSettings>
                                </telerik:RadComboBox>
                            </td>
                            <td valign="top">
                                <telerik:RadTextBox ID="rtbEmpName" runat="server" Width="415px" ReadOnly="true"
                                    ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                </telerik:RadTextBox>
                            </td>
                        </tr>
                        <tr>
                            <td valign="top">
                                <asp:Label ID="lblClaimType" runat="server" Text="Claim Type"></asp:Label>
                            </td>
                            <td valign="top">
                                <telerik:RadComboBox ID="rcbClaimType" runat="server" TabIndex="14" Width="150px"
                                    DropDownWidth="350px" Filter="StartsWith" MarkFirstMatch="true" HighlightTemplatedItems="true"
                                    ChangeTextOnKeyBoardNavigation="true" AppendDataBoundItems="true" OnClientKeyPressing="OnClientKeyPressing"
                                    DataSourceID="sdsClaimType" DataTextField="frm_typ_code" DataValueField="frm_typ_id"
                                    EmptyMessage="Select" OnClientDropDownClosed="rcbClaimType_OnClientDropDownClosed"
                                    OnClientSelectedIndexChanged="rcbClaimType_OnClientSelectedIndexChanged">
                                    <HeaderTemplate>
                                        <table>
                                            <tr>
                                                <td style="width: 100px;" align="left" valign="top">
                                                    <asp:Label ID="lblHdrFrmType" runat="server" Text="Form Type"></asp:Label>
                                                </td>
                                                <td align="left" valign="top">
                                                    <asp:Label ID="lblHdrDescription" runat="server" Text="Description"></asp:Label>
                                                </td>
                                            </tr>
                                        </table>
                                    </HeaderTemplate>
                                    <ItemTemplate>
                                        <table>
                                            <tr>
                                                <td valign="top" style="width: 100px;">
                                                    <asp:Label ID="lblFrmType" runat="server" SkinID="NoBold" Text='<%# Eval("frm_typ_code") %>'></asp:Label>
                                                </td>
                                                <td align="left" valign="top">
                                                    <asp:Label ID="lblDescription" runat="server" SkinID="NoBold" Text='<%# Eval("description") %>'></asp:Label>
                                                </td>
                                                <td style="display: none;">
                                                    <asp:Label ID="lblFrmTypID" runat="server" Text='<%# Eval("frm_typ_id") %>'></asp:Label>
                                                </td>
                                            </tr>
                                        </table>
                                    </ItemTemplate>
                                    <Items>
                                        <telerik:RadComboBoxItem runat="server" Text="" Value="" />
                                    </Items>
                                </telerik:RadComboBox>
                                <asp:SqlDataSource ID="sdsClaimType" runat="server" ProviderName="System.Data.OracleClient"
                                    SelectCommand="SELECT
	                                                    frm_typ_id
	                                                    , frm_typ_code
	                                                    , description
                                                    FROM
	                                                    claim_form_types
                                                    ORDER BY
	                                                    frm_typ_code"></asp:SqlDataSource>
                            </td>
                            <td valign="top">
                                <telerik:RadTextBox ID="rtbClaimType" runat="server" Width="415px" ReadOnly="true"
                                    ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                </telerik:RadTextBox>
                            </td>
                        </tr>
                        <tr>
                            <td valign="top">
                                <asp:Label ID="lblBenefit" runat="server"> Benefit <span style="color :blue">**</span> </asp:Label>
                            </td>
                            <td valign="top">
                                <telerik:RadComboBox ID="rcbBenefit" runat="server" AppendDataBoundItems="true" DropDownWidth="400px"
                                    Width="150px" MarkFirstMatch="true" Filter="StartsWith" EmptyMessage="" EnableLoadOnDemand="true"
                                    HighlightTemplatedItems="true" TabIndex="15" OnClientKeyPressing="OnClientKeyPressing"
                                    OnClientItemsRequesting="rcbBenefit_OnClientItemsRequesting" OnClientItemsRequested="rcbBenefit_OnClientItemsRequested"
                                    OnClientSelectedIndexChanged="rcbBenefit_OnClientSelectedIndexChanged" OnClientDropDownClosed="rcbBenefit_OnClientDropDownClosed">
                                    <HeaderTemplate>
                                        <table>
                                            <tr>
                                                <td align="left" valign="top" style="width: 150px">
                                                    <asp:Label ID="lblHdrBenCode" runat="server" Text="Benefit Code"></asp:Label>
                                                </td>
                                                <td align="left" valign="top">
                                                    <asp:Label ID="lblHdrBenDesc" runat="server" Text="Description"></asp:Label>
                                                </td>
                                            </tr>
                                        </table>
                                    </HeaderTemplate>
                                    <ClientItemTemplate>
                                        <table>
                                            <tr>
                                                <td align="left" valign="top" style="width: 150px">
                                                    #= Text #
                                                </td>
                                                <td align="left" valign="top">
                                                    #= Attributes.description #
                                                </td>                                               
                                            </tr>
                                        </table>
                                    </ClientItemTemplate>
                                    <WebServiceSettings Path="ClaimDetailsByTreaty.aspx" Method="GetBenefitCode">
                                    </WebServiceSettings>
                                </telerik:RadComboBox>
                            </td>
                            <td valign="top">
                                <telerik:RadTextBox ID="rtbBenDesc" runat="server" Width="415px" ReadOnly="true"
                                    ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                </telerik:RadTextBox>
                            </td>
                        </tr>
                        <tr>
                            <td valign="top">
                                <asp:Label ID="lblInelCode" runat="server"> Inel Code <span style="color :blue">**</span></asp:Label>
                            </td>
                            <td valign="top">
                                <telerik:RadComboBox ID="rcbInelCode" runat="server" AppendDataBoundItems="true"
                                    DropDownWidth="400px" Width="150px" MarkFirstMatch="true" Filter="StartsWith"
                                    EmptyMessage="" EnableLoadOnDemand="true" HighlightTemplatedItems="true" TabIndex="16"
                                    OnClientKeyPressing="OnClientKeyPressing" OnClientItemsRequesting="rcbInelCode_OnClientItemsRequesting"
                                    OnClientItemsRequested="rcbInelCode_OnClientItemsRequested" OnClientSelectedIndexChanged="rcbInelCode_OnClientSelectedIndexChanged"
                                    OnClientDropDownClosed="rcbInelCode_OnClientDropDownClosed">
                                    <HeaderTemplate>
                                        <table>
                                            <tr>
                                                <td align="left" valign="top" style="width: 150px">
                                                    <asp:Label ID="lblHdrInelCode" runat="server" Text="Code"></asp:Label>
                                                </td>
                                                <td align="left" valign="top">
                                                    <asp:Label ID="lblHdrInelComment" runat="server" Text="Comment"></asp:Label>
                                                </td>
                                            </tr>
                                        </table>
                                    </HeaderTemplate>
                                    <ClientItemTemplate>
                                        <table>
                                            <tr>
                                                <td align="left" valign="top" style="width: 150px">
                                                    #= Text #
                                                </td>
                                                <td align="left" valign="top">
                                                    #= Attributes.ine_comment #
                                                </td>                                               
                                            </tr>
                                        </table>
                                    </ClientItemTemplate>
                                    <WebServiceSettings Path="ClaimDetailsByTreaty.aspx" Method="GetInelCode">
                                    </WebServiceSettings>
                                </telerik:RadComboBox>
                            </td>
                            <td valign="top">
                                <telerik:RadTextBox ID="rtbInelCode" runat="server" Width="415px" ReadOnly="true"
                                    ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                </telerik:RadTextBox>
                            </td>
                        </tr>
                        <tr>
                            <td valign="top">
                                <asp:Label ID="lblPOS" runat="server" Text="POS"></asp:Label>
                            </td>
                            <td valign="top">
                                <telerik:RadComboBox ID="rcbPOS" runat="server" TabIndex="17" Width="150px" Filter="StartsWith"
                                    MarkFirstMatch="true" HighlightTemplatedItems="true" ChangeTextOnKeyBoardNavigation="true"
                                    AppendDataBoundItems="true" OnClientKeyPressing="OnClientKeyPressing" DataSourceID="sdsPOS"
                                    DataTextField="pos_code" DataValueField="pos_id" EmptyMessage="Select" OnClientDropDownClosed="rcbComboBox_OnClientDropDownClosed">
                                    <Items>
                                        <telerik:RadComboBoxItem runat="server" Text="Select" Value="" />
                                    </Items>
                                </telerik:RadComboBox>
                                <asp:SqlDataSource ID="sdsPOS" runat="server" ProviderName="System.Data.OracleClient"
                                    SelectCommand="SELECT
	                                                    pos_id
	                                                    , pos_code
                                                    FROM
	                                                    place_of_services
                                                    ORDER BY
	                                                    pos_code"></asp:SqlDataSource>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
            <tr>
                <td>
                    <table>
                        <tr>
                            <td style="width: 140px; vertical-align: top">
                                <asp:Label ID="lblDXCodeRange" runat="server" Text="DX Code Range"></asp:Label>
                            </td>
                            <td valign="top" style="width: 160px">
                                <telerik:RadTextBox ID="rtbDXCodeRange" runat="server" Width="150px" TabIndex="18"
                                    ClientEvents-OnKeyPress="RestrictEnterKey">
                                </telerik:RadTextBox>
                            </td>
                            <td valign="top" style="width: 70px">
                                <asp:Label ID="lblAccrLevel" runat="server" Text="Accr Level"></asp:Label>
                            </td>
                            <td valign="top">
                                <telerik:RadComboBox ID="rcbAccrLevel" runat="server" TabIndex="19" Width="140px"
                                    Filter="StartsWith" MarkFirstMatch="true" HighlightTemplatedItems="true" ChangeTextOnKeyBoardNavigation="true"
                                    AppendDataBoundItems="true" OnClientKeyPressing="OnClientKeyPressing" DataSourceID="sdsAccrLevel"
                                    DataTextField="acc_lvl_code" DataValueField="acc_lvl_id" EmptyMessage="Select"
                                    OnClientDropDownClosed="rcbComboBox_OnClientDropDownClosed">
                                    <Items>
                                        <telerik:RadComboBoxItem runat="server" Text="Select" Value="" />
                                    </Items>
                                </telerik:RadComboBox>
                                <asp:SqlDataSource ID="sdsAccrLevel" runat="server" ProviderName="System.Data.OracleClient"
                                    SelectCommand="SELECT
	                                                    acc_lvl_id
	                                                    , acc_lvl_code
                                                    FROM
	                                                    accrual_levels
                                                    ORDER BY
	                                                    acc_lvl_code"></asp:SqlDataSource>
                            </td>
                        </tr>                        
                    </table>
                    <table>
                    <tr>
                            <td valign="top" style="width: 140px;">
                                <asp:Label ID="lblProcedureCode" runat="server" Text="Procedure Code"></asp:Label>
                            </td>
                            <td valign="top" style="width: 162px;">
                                <telerik:RadComboBox ID="rcbProcedureCode" runat="server" TabIndex="20" Width="150px"
                                    DropDownWidth="350px" Filter="StartsWith" MarkFirstMatch="true" HighlightTemplatedItems="true"
                                    ChangeTextOnKeyBoardNavigation="true" AppendDataBoundItems="true" OnClientKeyPressing="OnClientKeyPressing"
                                    DataTextField="prc_code" DataValueField="prc_id"  AutoPostBack="false" EnableLoadOnDemand="true"
                                    EmptyMessage="Select" OnClientDropDownClosed="rcbProcedureCode_OnClientDropDownClosed"
                                    OnClientSelectedIndexChanged="rcbProcedureCode_OnClientSelectedIndexChanged" OnClientItemsRequesting="rcbProcedureCode_OnClientItemsRequesting"
                                    OnClientItemsRequested="rcbProcedureCode_OnClientItemsRequested">
                                     <WebServiceSettings Path="ClaimDetailsByTreaty.aspx" Method="GetPrcCode">
                                            </WebServiceSettings>                                  
                                    <HeaderTemplate>
                                        <table>
                                            <tr>
                                                <td style="width: 100px;" align="left" valign="top">
                                                    <asp:Label ID="lblProCode" runat="server" Text="Code"></asp:Label>
                                                </td>
                                                <td align="left" valign="top">
                                                    <asp:Label ID="lblProDescription" runat="server" Text="Description"></asp:Label>
                                                </td>
                                            </tr>
                                        </table>
                                    </HeaderTemplate>                                
                                            <ClientItemTemplate>
                                                            <table>
                                                                <tr>
                                                                    <td align="left" style="width: 75px;">
                                                                       #= Text #
                                                                    </td>
                                                                    <td align="left">
                                                                        #= Attributes.prc_desc #
                                                                    </td>
                                                                </tr>
                                                            </table>
                                            </ClientItemTemplate>                                                                  
                                </telerik:RadComboBox>                               
                            </td>
                            <td valign="top">
                                <telerik:RadTextBox ID="rtbProcedure" runat="server" Width="415px" ReadOnly="true"
                                    ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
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
                            <td align="right" valign="top" style="width: 610px">
                                <telerik:RadButton ID="rbPrint" runat="server" Text="Print" TabIndex="21" Font-Bold="true"
                                    ValidationGroup="valClaimDetails" OnClientClicking="rbPrint_OnClientClicking"
                                    OnClientClicked="rbPrint_OnClientClicked">
                                </telerik:RadButton>
                                <telerik:RadButton ID="rbExcel" runat="server" Text="Print Excel" TabIndex="22" Font-Bold="true" 
                                    ValidationGroup="valClaimDetails" OnClientClicking="rbPrint_OnClientClicking"  OnClientClicked="rbPrint_OnClientClicked">
                                </telerik:RadButton>
                            </td>
                            <td>
                                <asp:HiddenField ID="hfFromGrpID" runat="server" />
                                <asp:HiddenField ID="hfToGrpID" runat="server" />
                                <asp:HiddenField ID="hfParam" runat="server" />
                                <asp:HiddenField ID="hfDefaultToTrdx" runat="server" />
                                <telerik:RadButton ID="rbFile" runat="server" Style="display: none;">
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
                            <td align = "left" valign="top">
                                <asp:Label ID="lblNote" runat="server"> Note: <span style="color :blue">**</span> - Please enter some criteria to search the records
                                </asp:Label>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
