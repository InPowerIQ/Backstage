<%@ Page Language="VB" AutoEventWireup="false" CodeFile="RenewalPremiumComparison.aspx.vb"
    Inherits="ReportsMenu_RenewalPremiumComparison" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="formRenewalPremiumComparison" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmRenewalPremiumComparison" runat="server" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
                </asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpRenewalPremiumComparison" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadScriptBlock ID="rsbRenewalPremiumComparison" runat="server">
            <script type="text/javascript" language="javascript">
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
                    window.top.location.href = urlparts[0] + "/" + urlparts[2] + refloc + "/WelcomeScreen.aspx";
                }

                function RestrictEnterKey(sender, args) {
                    if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13)) {
                        args.set_cancel(true);
                    }
                }
                function rbGenerateReport_OnClientClicked(sender, args) {                    
                    if ($find("<%=rdpRenewalMonth.ClientID%>").get_selectedDate() != null) {
                        $find("<%=ralpRenewalPremiumComparison.ClientID %>").show("<%=tblRenewalPremiumComparison.ClientID %>");
                        var p_renewal_month = $find("<%= rdpRenewalMonth.ClientID %>").get_selectedDate().format("MMM-yyyy");
                        var paramList ="+P_RENEWAL_MONTH=" + p_renewal_month;                        
                        //Report Conversion
                        // If Show_Report_Button="Y" and Default_to_trdx ="Y(or)N"
                        // If NewTechnolgy and rdf radio buttons are created
                        if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                            var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                            var i;
                            for (i = 0; i < radioLength; i++) {
                                if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                    if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                        PageMethods.RunRenewalPremiumComparisonReport(paramList, RunReportSuccess, RunReportFailure);
                                        break;
                                    }
                                    else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                        wsBackStage.GetReportFileName("renewal_premium_comparison", "PDF", paramList, RunReportSuccess, RunReportFailure);
                                        break;
                                    }
                                }

                            }
                        }
                        //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"
                        else {
                            if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                                wsBackStage.GetReportFileName("renewal_premium_comparison", "PDF", paramList, RunReportSuccess, RunReportFailure);
                            }
                            else {
                                PageMethods.RunRenewalPremiumComparisonReport(paramList, RunReportSuccess, RunReportFailure);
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
                
                        $find("<%= ralpRenewalPremiumComparison.ClientID %>").hide("<%= tblRenewalPremiumComparison.ClientID %>");
                }

                function RunReportFailure(retval) {
                    $find("<%= ralpRenewalPremiumComparison.ClientID %>").hide("<%= tblRenewalPremiumComparison.ClientID %>");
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
        <table id="tblRenewalPremiumComparison" runat="server" style="table-layout: fixed" >
            <tr>
                <td width="100px" valign="top">
                    <asp:Label ID="lblRenewalMonth" runat="server" Text="Renewal Month"></asp:Label>
                </td>
                <td valign="top" width="120px">
                    <telerik:RadDatePicker ID="rdpRenewalMonth" runat="server" DateInput-DateFormat="MMM-yyyy"
                        Width="100px">
                        <DateInput ID="diRenewalMonth" runat="server" TabIndex="1" ClientEvents-OnKeyPress="RestrictEnterKey"
                            Style="text-transform: uppercase">
                        </DateInput>
                    </telerik:RadDatePicker>
                    <asp:Label ID="lblAsDate" runat="server" ForeColor="Red" Text="*"></asp:Label>
                    <asp:RequiredFieldValidator ID="rfvRenewalMonth" runat="server" ControlToValidate="rdpRenewalMonth"
                        Display="Dynamic" ErrorMessage="<br/> Please Enter Renewal Month in MON-YYYY Format"
                        ForeColor="Red" ValidationGroup="vgRenewalMonth">
                    </asp:RequiredFieldValidator>
                </td>
                <td height="60px" valign="top">
                    <telerik:RadButton ID="rbGenerateReport" runat="server" TabIndex="2" ValidationGroup="vgRenewalMonth"
                        Text="Generate Report" ToolTip="Enter value for Generate Report" OnClientClicked="rbGenerateReport_OnClientClicked">
                    </telerik:RadButton>
                    <telerik:RadButton ID="rbFile" runat="server" Style="display: none;">
                    </telerik:RadButton>
                    <asp:HiddenField ID="hfParam" runat="server"/>
                </td>
            </tr>
        </table>
                <asp:HiddenField ID="hfDefaultToTrdx" runat="server" />
    </div>
    </form>
</body>
</html>
