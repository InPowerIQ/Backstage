<%@ Page Language="VB" AutoEventWireup="false" CodeFile="RepricingUnbilledClaimsReport.aspx.vb"
    Inherits="PM_RepricingUnbilledClaimsReport" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head id="Head1" runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="fmRepricingUnbilledClaimsReport" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmRepricingUnbilledClaimsReport" runat="server" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
                </asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpRepricingUnbilledClaimsReport" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadScriptBlock ID="rsbRepricingUnbilledClaimsReport" runat="server">
            <script type="text/javascript" language="javascript">

                function pageLoad() {
                    $(document).ready(function () { $("input").attr("autocomplete", "off"); });
                }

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

                //To get Report xls
                function rbGenerateReport_OnClientClicking(sender, args) {
                    if (!Page_ClientValidate("vgClaimsReport")) {
                        args.set_cancel(true);
                        return false;
                    }
                    $find("<%=ralpRepricingUnbilledClaimsReport.ClientID %>").show("<%=tblRepricingUnbilledClaimsReport.ClientID %>");
                    var paramlist = "+P_FROM_DATE=" + $find("<%= rdpFromDate.ClientID%>").get_selectedDate().format("MM-dd-yyyy") + "+P_TO_DATE=" + $find("<%= rdpToDate.ClientID%>").get_selectedDate().format("MM-dd-yyyy");
                    var RandomNum = Math.floor(1000 + Math.random() * 1000).toString();
                    PageMethods.RunUnBilledClaimsReport(paramlist, RunReportSuccess, RunReportFailure);                   
                    return false;
                }

                function RunReportSuccess(result) {
                    if (result.split("|")[0] == "SUCCESS") {
                        document.getElementById("<%= hfParam.ClientID %>").value = result.split("|")[1];
                        $find("<%=rbFile.ClientID %>").click();
                    }
                    else {
                        alert(result.split("|")[0]);
                        return false;
                    }
                    $find("<%=ralpRepricingUnbilledClaimsReport.ClientID %>").hide("<%=tblRepricingUnbilledClaimsReport.ClientID %>");
                }

                function RunReportFailure(result) {
                    $find("<%=ralpRepricingUnbilledClaimsReport.ClientID %>").hide("<%=tblRepricingUnbilledClaimsReport.ClientID %>");
                    alert(result.get_message());
                }

                
            </script>
        </telerik:RadScriptBlock>
        <table id="tblRepricingUnbilledClaimsReport" runat="server">
            <tr>
                <td valign="top" style="white-space: nowrap; width: 60px;">
                    <asp:Label ID="lblFromDate" runat="server" Text="Process From Date :"></asp:Label>
                </td>
                <td valign="top" style="white-space: nowrap; width: 100px;">
                    <telerik:RadDatePicker ID="rdpFromDate" runat="server" DateInput-DateFormat="MM-dd-yyyy"
                        DateInput-TabIndex="1" DateInput-DisplayDateFormat="MM-dd-yyyy" Width="100px">
                    </telerik:RadDatePicker>
                </td>
                <td valign="middle" style="white-space: nowrap; width: 25px;">
                    <asp:Label ID="lblrfFromDate" runat="server" ForeColor="Red" Text="*"></asp:Label>
                </td>
                <td valign="top" style="white-space: nowrap; vertical-align: top; width: 50px;">
                    <asp:Label ID="lblToDate" runat="server" Text="To Date:"></asp:Label>
                </td>
                <td valign="top" style="white-space: nowrap; width: 100px;">
                    <telerik:RadDatePicker ID="rdpToDate" runat="server" DateInput-DateFormat="MM-dd-yyyy"
                        DateInput-DisplayDateFormat="MM-dd-yyyy" Width="100px" DateInput-TabIndex="2">
                    </telerik:RadDatePicker>
                </td>
                <td valign="middle" style="white-space: nowrap; width: 25px;">
                    <asp:Label ID="LblrfToDate" runat="server" ForeColor="Red" Text="*"></asp:Label>
                </td>
            </tr>
            <tr>
                <td colspan="3" style="white-space: nowrap; vertical-align: top; padding-left: 10px">
                    <asp:RequiredFieldValidator ID="rfvFromDate" runat="server" ControlToValidate="rdpFromDate"
                        Display="dynamic" ErrorMessage="Please enter from  date" ForeColor="Red" ValidationGroup="vgClaimsReport"></asp:RequiredFieldValidator>
                </td>
                <td colspan="4" style="white-space: nowrap; vertical-align: top; padding-left: 10px">
                    <asp:RequiredFieldValidator ID="rfvToDate" runat="server" ControlToValidate="rdpToDate"
                        Display="dynamic" ErrorMessage="Please enter to  date" ForeColor="Red" ValidationGroup="vgClaimsReport"></asp:RequiredFieldValidator>
                    <asp:CompareValidator ID="cvToDate" runat="server" Type="Date" ControlToValidate="rdpToDate"
                        ControlToCompare="rdpFromDate" ValidationGroup="vgClaimsReport" Operator="GreaterThan"
                        ErrorMessage="To Date should be greater than from Date" Display="Dynamic" Font-Bold="false"
                        Font-Size="10pt" ForeColor="Red">
                    </asp:CompareValidator>
                </td>
            </tr>
            <tr>
                <td colspan="6" align="center" style="padding-top: 10px">
                    <telerik:RadButton runat="server" ID="rbGenerateReport" Text="Generate Report" OnClientClicking="rbGenerateReport_OnClientClicking"
                        TabIndex="3">
                    </telerik:RadButton>
                </td>
                <td colspan="6" align="center" style="padding-top: 10px">
                    <asp:HiddenField ID="hfParam" runat="server" />
                    <telerik:RadButton ID="rbFile" runat="server" Style="display: none;">
                    </telerik:RadButton>
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
