<%@ Page Language="VB" AutoEventWireup="false" CodeFile="NetworkPaymentsReport.aspx.vb"
    Inherits="Claims_NetworkPaymentsReport" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmNetworkPaymentsReport" runat="server">
        <telerik:RadScriptManager ID="rsmNetworkPaymentsReport" runat="server" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js"></asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js"></asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js"></asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpNetworkPaymentsReport" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadScriptBlock ID="rsbNetworkPaymentsReport" runat="server">
            <script type="text/javascript">
                function pageLoad() {
                    $(document).ready(function () { $("input").attr("autocomplete", "off"); });
                }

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

                function NetworkPaymentsReport_OnClientKeyPressing(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        if (args.get_domEvent().keyCode == "9" || args.get_domEvent().keyCode == "13") {
                            sender.set_value(sender.get_highlightedItem().get_value());
                        }
                    }
                }

                function rcbFundingType_OnClientSelectedIndexChanged(sender, args) {
                    if (sender.get_text() != "" && sender.get_value() != "") {
                        $find(sender.get_id().replace("rcbFundingType", "rtbFundingType")).set_value(args.get_item().get_attributes().getAttribute("description"));
                    }
                    else {
                        sender.set_text("");
                        sender.set_value("");
                        $find(sender.get_id().replace("rcbFundingType", "rtbFundingType")).set_value("");
                    }
                }
                function rcbFundingType_OnClientDropDownClosed(sender, args) {
                    if (sender.get_value() == "") {
                        $find(sender.get_id().replace("rcbFundingType", "rtbFundingType")).set_value("");
                    }
                }

                function rcbNetwork_OnClientSelectedIndexChanged(sender, args) {
                    if (sender.get_text() != "" && sender.get_value() != "") {
                        $find(sender.get_id().replace("rcbNetwork", "rtbNetwork")).set_value(args.get_item().get_attributes().getAttribute("name"));
                    }
                    else {
                        sender.set_text("");
                        sender.set_value("");
                        $find(sender.get_id().replace("rcbNetwork", "rtbNetwork")).set_value("");
                    }
                }
                function rcbNetwork_OnClientDropDownClosed(sender, args) {
                    if (sender.get_value() == "") {
                        $find(sender.get_id().replace("rcbNetwork", "rtbNetwork")).set_value("");
                    }
                }

                function NetworkPaymentsReport_OnClientItemsRequested(sender, args) {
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
                                sender.get_items().clear();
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

                function rcbGroupNum_OnClientItemsRequesting(sender, args) {
                    args.get_context()["matchStr"] = sender.get_text();
                }

                function rcbGroupNum_OnClientSelectedIndexChanged(sender, args) {
                    if (sender.get_text() != "" && sender.get_value() != "") {
                        $find(sender.get_id().replace("rcbGroupNum", "rtbGroups")).set_value(args.get_item().get_attributes().getAttribute("name"));
                    }
                    else {
                        sender.set_text("");
                        sender.set_value("");
                        $find(sender.get_id().replace("rcbGroupNum", "rtbGroups")).set_value("");
                    }
                }
                function rcbGroupNum_OnClientDropDownClosed(sender, args) {
                    if (sender.get_value() == "") {
                        $find(sender.get_id().replace("rcbGroupNum", "rtbGroups")).set_value("");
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
                //Added by Nandhinidevi(10-14-2016)
                // Modified by Meena(11-Jun-2020)
                function rbPrint_OnClientClicking(sender, args) {                        
                    if (!Page_ClientValidate("VgPaymentReport")) {
                        args.set_cancel(true);
                    }
                    else {
                        $find('<%= ralpNetworkPaymentsReport.ClientID %>').show('<%= tblNetworkPaymentsReport.ClientID %>');
                        var rdpPaidPeriodFrom = $find("<%= rdpPaidPeriodFrom.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                        var rdpPaidPeriodTo = $find("<%= rdpPaidPeriodTo.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                        var rdfparamList = "+P_FROM_DATE=" + rdpPaidPeriodFrom + "+P_END_DATE=" + rdpPaidPeriodTo + "+PARAMFORM=NO" + "+P_SELF_FUNDED_OVER_PAY=N";
                        // Added by Shalini K on 07-09-2020
                        var trdxparamList = "+P_FROM_DATE=" + rdpPaidPeriodFrom + "+P_END_DATE=" + rdpPaidPeriodTo;
                        if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                            var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                            var i;
                            for (i = 0; i < radioLength; i++) {
                                if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                    if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                        PageMethods.RunNetworkPaymentsReport("NetworkFeesSF", trdxparamList, RunReportSuccess, RunReportFailure);
                                        break;
                                    }
                                    else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                       wsBackStage.GetReportFileName("network_fees_SF", "PDF", rdfparamList, RunReportSuccess, RunReportFailure);
                                        break;
                                    }
                                }
                            }
                        }
                        //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"
                        else {
                            if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                               wsBackStage.GetReportFileName("network_fees_SF", "PDF", rdfparamList, RunReportSuccess, RunReportFailure);
                            }
                            else {
                                PageMethods.RunNetworkPaymentsReport("NetworkFeesSF", trdxparamList, RunReportSuccess, RunReportFailure);
                            }
                        }
                    }
                }

                function rbPrintCigna_OnClientClicking(sender, args) {
                    if (!Page_ClientValidate("VgPaymentReport")) {
                        args.set_cancel(true);
                    }
                    else {
                        $find('<%= ralpNetworkPaymentsReport.ClientID %>').show('<%= tblNetworkPaymentsReport.ClientID %>');
                        var rdpPaidPeriodFrom = $find("<%= rdpPaidPeriodFrom.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                        var rdpPaidPeriodTo = $find("<%= rdpPaidPeriodTo.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                        var paramList = "+P_FROM_DATE=" + rdpPaidPeriodFrom + "+P_END_DATE=" + rdpPaidPeriodTo + "+PARAMFORM=NO" + "+P_SELF_FUNDED_OVER_PAY=N" + "+P_EXCEL_FLAG=N";
                        // Added by Bala N on 08-25-2020
                        var trdxparamList = "+P_FROM_DATE=" + rdpPaidPeriodFrom + "+P_END_DATE=" + rdpPaidPeriodTo;
                        if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                            var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                            var i;
                            for (i = 0; i < radioLength; i++) {
                                if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                    if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                        PageMethods.RunNetworkPaymentsReport("NetworkFeesForCigna", trdxparamList, RunReportSuccess, RunReportFailure);
                                        break;
                                    }
                                    else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                        wsBackStage.GetReportFileName("network_fees_for_cigna", "PDF", paramList, RunReportSuccess, RunReportFailure);
                                        break;
                                    }
                                }
                            }
                        }
                        //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"
                        else {
                            if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                                wsBackStage.GetReportFileName("network_fees_for_cigna", "PDF", paramList, RunReportSuccess, RunReportFailure);
                            }
                            else {
                                PageMethods.RunNetworkPaymentsReport("NetworkFeesForCigna", trdxparamList, RunReportSuccess, RunReportFailure);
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
                    }
                    $find('<%= ralpNetworkPaymentsReport.ClientID %>').hide('<%= tblNetworkPaymentsReport.ClientID %>');
                }

                function RunReportFailure(retval) {                     
                    $find('<%= ralpNetworkPaymentsReport.ClientID %>').hide('<%= tblNetworkPaymentsReport.ClientID %>');
                    alert(retval.get_message());
                }
            </script>
        </telerik:RadScriptBlock>
        <table id="tblNetworkPaymentsReport" runat="server">
            <tr>
                <td>
                    <table>
                        <tr>
                            <td>
                                <table>
                                    <tr>
                                        <td valign="top">
                                            <asp:Label ID="lblPaidPeriodFrom" runat="server" Text="Paid Period From"></asp:Label>
                                        </td>
                                        <td valign="top">
                                            <telerik:RadDatePicker ID="rdpPaidPeriodFrom" runat="server" Width="100px" AutoPostBack="false"
                                                MinDate="01/01/1800" MaxDate="01/01/3000" DateInput-DateFormat="MM-dd-yyyy">
                                                <DateInput ID="diPaidPeriodFrom" runat="server" TabIndex="1" DisplayDateFormat="MM-dd-yyyy">
                                                    <ClientEvents OnKeyPress="RestrictEnterKey" />
                                                </DateInput>
                                            </telerik:RadDatePicker>
                                            <asp:Label ID="lblPaidFromDate" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                            <asp:RequiredFieldValidator ID="rfvFromDate" runat="server" ControlToValidate="rdpPaidPeriodFrom"
                                                Display="Dynamic" ErrorMessage="<br/> Please check the From Date" ForeColor="Red"
                                                ValidationGroup="VgPaymentReport">
                                            </asp:RequiredFieldValidator>
                                        </td>
                                        <td valign="top">
                                            <asp:Label ID="lblPaidPeriodTo" runat="server" Text="To"></asp:Label>
                                        </td>
                                        <td valign="top">
                                            <telerik:RadDatePicker ID="rdpPaidPeriodTo" runat="server" Width="100px" AutoPostBack="false"
                                                MinDate="01/01/1800" MaxDate="01/01/3000" DateInput-DateFormat="MM-dd-yyyy">
                                                <DateInput ID="DateInput1" runat="server" TabIndex="2" DisplayDateFormat="MM-dd-yyyy">
                                                    <ClientEvents OnKeyPress="RestrictEnterKey" />
                                                </DateInput>
                                            </telerik:RadDatePicker>
                                            <asp:Label ID="lblPeriodTo" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                            <asp:RequiredFieldValidator ID="rfvToDate" runat="server" ControlToValidate="rdpPaidPeriodTo"
                                                Display="Dynamic" ErrorMessage="<br/> Please check the End Date" ForeColor="Red"
                                                ValidationGroup="VgPaymentReport">
                                            </asp:RequiredFieldValidator>
                                            <br />
                                            <asp:CompareValidator ID="cvAdrToDate" runat="server" ControlToCompare="rdpPaidPeriodFrom"
                                                ErrorMessage="Please check the From date and End Date" Display="Dynamic" Operator="GreaterThan"
                                                ControlToValidate="rdpPaidPeriodTo" ForeColor="Red" ValidationGroup="VgPaymentReport"
                                                Type="Date"></asp:CompareValidator>
                                        </td>
                                    </tr>
                                </table>
                            </td>
                        </tr>
                    </table>
                    <table>
                        <tr align="center">
                            <td style="padding-top: 10px; padding-left:125px">
                                <telerik:RadButton runat="server" ID="rbPrint" Text="Print SF" Width="80"  AutoPostBack="false"
                                    ValidationGroup="VgPaymentReport" TabIndex="7" ToolTip="Enter value for Print"
                                    OnClientClicking="rbPrint_OnClientClicking">
                                </telerik:RadButton>
                                <telerik:RadButton runat="server" ID="rbPrintCigna" AutoPostBack="false" Width="80" Text="Print Cigna"
                                    TabIndex="8" ValidationGroup="VgPaymentReport" ToolTip="Enter value for Print Cigna"
                                    OnClientClicking="rbPrintCigna_OnClientClicking">
                                </telerik:RadButton>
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
    </form>
</body>
</html>
