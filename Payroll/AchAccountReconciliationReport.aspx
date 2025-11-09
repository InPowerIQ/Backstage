<%@ Page Language="VB" AutoEventWireup="false" CodeFile="AchAccountReconciliationReport.aspx.vb"
    Inherits="Payroll_Ach_Account_Reconciliation" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="fmAchAccountReconciliation" runat="server">
    <div>
        <telerik:RadAjaxLoadingPanel ID="ralpAchAccountReconciliationReport" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadScriptManager ID="rsmAchAccountReconciliation" runat="server" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
                </asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadScriptBlock ID="rsbAchAccountReconciliation" runat="server">
            <script type="text/javascript" language="javascript">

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

                function rbReport_OnClientClicking(sender, args) {
                    if (!Page_ClientValidate("valDate")) {
                        args.set_cancel(true);
                    }
                }

                function rbReport_OnClientClicked(sender, args) {
                    $find('<%= ralpAchAccountReconciliationReport.ClientID %>').show('<%= tblAchAccountReconciliation.ClientID %>');
                    var P_FROM_ACH_SETTLE_DATE = "";
                    var P_TO_ACH_SETTLE_DATE = "";
                    if ($find("<%= rdpFromDate.ClientID %>").get_selectedDate() != null) {
                        P_FROM_ACH_SETTLE_DATE = $find("<%= rdpFromDate.ClientID %>").get_selectedDate().format("yyMMdd");
                    }

                    if ($find("<%= rdptoDate.ClientID %>").get_selectedDate() != null) {
                        P_TO_ACH_SETTLE_DATE = $find("<%= rdptoDate.ClientID %>").get_selectedDate().format("yyMMdd");
                    }
                    var paramlist = "+P_FROM_ACH_SETTLE_DATE=" + P_FROM_ACH_SETTLE_DATE + "+P_TO_ACH_SETTLE_DATE=" + P_TO_ACH_SETTLE_DATE;
                    if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                        var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                        var i;
                        for (i = 0; i < radioLength; i++) {
                            if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                    PageMethods.RunAchAccountReconciliationReport(paramlist, RunReportSuccess, RunReportFailure);
                                    break;
                                }
                                else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                    wsBackStage.GetReportFileName("ach_bank_acc_recon", "DELIMITEDDATA_ONLY", paramlist, RunReportSuccess, RunReportFailure);
                                    break;
                                }
                            }
                        }
                    }
                    else {
                        if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                            wsBackStage.GetReportFileName("ach_bank_acc_recon", "DELIMITEDDATA_ONLY", paramlist, RunReportSuccess, RunReportFailure);
                        }
                        else {
                            PageMethods.RunAchAccountReconciliationReport(paramlist, RunReportSuccess, RunReportFailure);
                        }
                    }
                }

                function RunReportSuccess(retval) {
                    if (retval.split("|")[0] == "SUCCESS") {
                        document.getElementById("<%= hfReportName.ClientID %>").value = retval.split("|")[1];
                        $find('<%= ralpAchAccountReconciliationReport.ClientID %>').hide('<%= tblAchAccountReconciliation.ClientID %>');
                        $find("<%= rbFile.ClientID %>").click();
                    }
                    else {
                        $find('<%= ralpAchAccountReconciliationReport.ClientID %>').hide('<%= tblAchAccountReconciliation.ClientID %>');
                        alert(retval.split("|")[1]);
                    }
                }

                function RunReportFailure(result) {
                    $find('<%= ralpAchAccountReconciliationReport.ClientID %>').hide('<%= tblAchAccountReconciliation.ClientID %>');
                    alert(result.get_message());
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
        <table id="tblAchAccountReconciliation" runat="server">
            <tr align="left">
                <td>
                    <table>
                        <tr>
                            <td width="170px" valign="top">
                                <asp:Label ID="lblACHSettlementFromDate" runat="server" Text="ACH Settlement From Date: "></asp:Label>
                            </td>
                            <td width="160px" height="30px" valign="top" style="white-space: nowrap;">
                                <telerik:RadDatePicker ID="rdpFromDate" runat="server" Width="100px">
                                    <DateInput ID="diFromdate" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                                        TabIndex="1" ClientEvents-OnKeyPress=" RestrictEnterKey">
                                    </DateInput>
                                </telerik:RadDatePicker>
                                <asp:Label ID="lblMandFromdate" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                <br />
                                <asp:RequiredFieldValidator ID="rfvFromDate" runat="server" ControlToValidate="rdpFromDate"
                                    ValidationGroup="valDate" Display="Dynamic" ErrorMessage="Please enter ACH Settlement <br/> - From Date"
                                    ForeColor="Red"></asp:RequiredFieldValidator>
                            </td>
                            <td width="60px" valign="top" style="white-space: nowrap;">
                                <asp:Label ID="lblToDate" runat="server" Text="To Date:"> </asp:Label>
                            </td>
                            <td valign="top" style="white-space: nowrap;">
                                <telerik:RadDatePicker ID="rdptoDate" runat="server" Width="100px">
                                    <DateInput ID="diTodate" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                                        TabIndex="2" ClientEvents-OnKeyPress=" RestrictEnterKey">
                                    </DateInput>
                                </telerik:RadDatePicker>
                                <asp:Label ID="lblManTodate" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                <asp:RequiredFieldValidator ID="rfvToDate" runat="server" ControlToValidate="rdpToDate"
                                    ValidationGroup="valDate" Display="Dynamic" ErrorMessage="<br/>Please enter ACH Settlement <br/> - To Date"
                                    ForeColor="Red"></asp:RequiredFieldValidator>
                                <asp:CompareValidator ID="CVDate" runat="server" Type="Date" ControlToValidate="rdptoDate"
                                    ValidationGroup="valDate" ControlToCompare="rdpFromDate" Operator="GreaterThanEqual"
                                    ErrorMessage="<br/>Please check the Date Range" Display="Dynamic" Font-Bold="false"
                                    ForeColor="Red">             
                                </asp:CompareValidator>
                            </td>
                        </tr>
                    </table>
                    <table>
                        <tr>
                            <td align="center" width="600px">
                                <telerik:RadButton ID="rbReport" runat="server" Text="Generate Report" TabIndex="3"
                                    OnClientClicked="rbReport_OnClientClicked" AutoPostBack="false" Font-Bold="true"
                                    ValidationGroup="valDate" OnClientClicking="rbReport_OnClientClicking">
                                </telerik:RadButton>
                                <telerik:RadButton ID="rbFile" runat="server" Style="display: none;">
                                </telerik:RadButton>
                                <asp:HiddenField ID="hfReportName" runat="server" />
                                <asp:HiddenField ID="hfDefaultToTrdx" runat="server" />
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
