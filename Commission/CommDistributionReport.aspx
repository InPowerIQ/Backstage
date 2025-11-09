<%@ Page Language="VB" AutoEventWireup="false" CodeFile="CommDistributionReport.aspx.vb"
    Inherits="Commission_CommDistributionReport" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmCommDistribution" runat="server">
        <telerik:RadScriptManager ID="rsmCommDisReport" runat="server" EnablePageMethods="true"
            AsyncPostBackTimeout="9000">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js"></asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js"></asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js"></asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpCommDistributionReport" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadScriptBlock ID="rsbCommDistReport" runat="server">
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

                function rbCommPrint_OnClientClicking(sender, args) {
                    if (!Page_ClientValidate("vgCommDistributionRep")) {
                        args.set_cancel(true);
                    }
                    else {
                        if ($find("<%= rdpFromDate.ClientID %>").get_selectedDate() != null && $find("<%= rdpToDate.ClientID %>").get_selectedDate() != null) {
                            $find("<%= ralpCommDistributionReport.ClientID %>").show("<%= tblCommDistributionRep.ClientID %>");
                            var paramlist = "";
                            //If Show_Report_Button="Y" and Default_to_trdx ="Y(or)N"
                            //If NewTechnology and rdf radio buttons are created
                            if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                                var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                                var i;
                                for (i = 0; i < radioLength; i++) {
                                    if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                        if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                            paramlist = "+P_FROM_DATE=" + $find("<%= rdpFromDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy") +
                                                "+P_UPTO_DATE=" + $find("<%= rdpToDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                                            PageMethods.RunCommDistributionReport(paramlist, RunReportSuccess, RunReportFailure);
                                            break;
                                        }
                                        else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                            paramlist = "+P_FROM_DATE=" + $find("<%= rdpFromDate.ClientID %>").get_selectedDate().format("dd-MMM-yy") +
                                                "+P_UPTO_DATE=" + $find("<%= rdpToDate.ClientID %>").get_selectedDate().format("dd-MMM-yy");
                                            wsBackStage.GetReportFileName("comm_distribution_summary", "PDF", paramlist, RunReportSuccess, RunReportFailure);
                                            break;
                                        }
                                    }
                                }
                            }

                            // If Show_Report_Button="N" and Default_to_trdx ="Y (or)N"
                            else {
                                if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                                    paramlist = "+P_FROM_DATE=" + $find("<%= rdpFromDate.ClientID %>").get_selectedDate().format("dd-MMM-yy") +
                                                "+P_UPTO_DATE=" + $find("<%= rdpToDate.ClientID %>").get_selectedDate().format("dd-MMM-yy");
                                    wsBackStage.GetReportFileName("comm_distribution_summary", "PDF", paramlist, RunReportSuccess, RunReportFailure);
                                }
                                else {
                                    paramlist = "+P_FROM_DATE=" + $find("<%= rdpFromDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy") +
                                                "+P_UPTO_DATE=" + $find("<%= rdpToDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                                    PageMethods.RunCommDistributionReport(paramlist, RunReportSuccess, RunReportFailure);
                                }
                            }
                        }
                    }
                }

                function RunReportSuccess(returnMsg) {
                    if (returnMsg.split("|")[0] == "SUCCESS") {
                        document.getElementById("<%= hfParam.ClientId %>").value = returnMsg.split("|")[1];
                        $find("<%= rbFile.ClientID %>").click();
                    }
                    else {
                        alert(returnMsg.split("|")[1]);
                    }
                    $find('<%= ralpCommDistributionReport.ClientID %>').hide('<%= tblCommDistributionRep.ClientID %>');
                }

                function RunReportFailure(returnMsg) {
                    $find('<%= ralpCommDistributionReport.ClientID %>').hide('<%= tblCommDistributionRep.ClientID %>');
                    alert(returnMsg.get_message());
                }

                function getRadWindow() {
                    var oWindow = null;
                    if (window.radWindow)
                        oWindow = window.radWindow;
                    else if (window.frameElement.radWindow)
                        oWindow = window.frameElement.radWindow;
                    return oWindow;
                }

            //
            </script>
        </telerik:RadScriptBlock>
        <table id="tblCommDistributionRep" runat="server" cellspacing="5">
            <tr>
                <td valign="middle">
                    <asp:Label ID="lblFromDate" runat="server" Text="From Date"></asp:Label>
                </td>
                <td valign="middle" id="tblDate">
                    <telerik:RadDatePicker ID="rdpFromDate" runat="server" Width="100px" MinDate="01-01-1800" MaxDate="01-01-3000" >
                        <DateInput ID="diFromDate" runat="server" DateFormat="MM-dd-yyyy" TabIndex="1"></DateInput>
                    </telerik:RadDatePicker>
                    <asp:Label ID="lblReqFromDate" runat="server" Text="*" ForeColor="Red"></asp:Label>                    
                </td>
                <td valign="middle">
                    <asp:Label ID="lblToDate" runat="server" Text="To Date"></asp:Label>
                </td>
                <td valign="middle">
                    <telerik:RadDatePicker ID="rdpToDate" runat="server" Width="100px" MinDate="01-01-1800" MaxDate="01-01-3000" >
                        <DateInput ID="diToDate" runat="server" DateFormat="MM-dd-yyyy" TabIndex="2"></DateInput>
                    </telerik:RadDatePicker>
                    <asp:Label ID="lblReqToDate" runat="server" Text="*" ForeColor="Red"></asp:Label>                    
                </td>
            </tr>
            <tr>
                <td></td>
                <td valign="top" id="tdFromDate">
                    <asp:RequiredFieldValidator ID="rfvFromDate" runat="server" ControlToValidate="rdpFromDate"
                        Display="Dynamic" ForeColor="Red" ValidationGroup="vgCommDistributionRep" ErrorMessage="Please select From Date"></asp:RequiredFieldValidator>
                </td>
                <td></td>
                <td valign="top" id="tdToDate">
                    <asp:RequiredFieldValidator ID="rfvToDate" runat="server" ControlToValidate="rdpToDate"
                        Display="Dynamic" ForeColor="Red" ValidationGroup="vgCommDistributionRep" ErrorMessage="Please select To Date"></asp:RequiredFieldValidator>
                    <asp:CompareValidator ID="cvToDate" runat="server" ControlToCompare="rdpFromDate" ValidationGroup="vgCommDistributionRep"
                        ErrorMessage="To Date should not be greater than From Date." ForeColor="Red" ControlToValidate="rdpToDate"
                        Operator="GreaterThanEqual" Display="Dynamic"></asp:CompareValidator>
                </td>
            </tr>
            <tr>
                <td></td>
                <td valign="middle" style="padding-left: 110px">
                    <telerik:RadButton ID="rbCommPrint" runat="server" Text="Print" AutoPostBack="false" TabIndex="3" OnClientClicking="rbCommPrint_OnClientClicking"
                        ValidationGroup="vgCommDistributionRep">
                    </telerik:RadButton>
                </td>
            </tr>
        </table>
        <asp:HiddenField ID="hfParam" runat="server" />
        <asp:HiddenField ID="hfDefaultToTrdx" runat="server" />
        <telerik:RadButton ID="rbFile" runat="server" Style="display: none;">
        </telerik:RadButton>
    </form>
</body>
</html>
