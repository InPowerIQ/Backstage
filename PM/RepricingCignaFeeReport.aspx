<%@ Page Language="VB" AutoEventWireup="false" CodeFile="RepricingCignaFeeReport.aspx.vb"
    Inherits="Account_RepricingCignaFeeReport" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head id="Head1" runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="fmCignaFeeReport" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmCignaFeeReport" runat="server" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
                </asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpCignaFee" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadScriptBlock ID="rsbCignaFee" runat="server">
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
                function rbGenReport_OnClientClicking(sender, args) {
                    if (!Page_ClientValidate("vgCignaFee")) {
                        args.set_cancel(true);
                        return false;
                    }
                    $find("<%=ralpCignaFee.ClientID %>").show("<%=tblCignaFee.ClientID %>");
                    var paramlist = "+P_FROM_DATE=" + $find("<%= rdpFromDate.ClientID%>").get_selectedDate().format("MM-dd-yyyy") + "+P_TO_DATE=" + $find("<%= rdpToDate.ClientID%>").get_selectedDate().format("MM-dd-yyyy");
                    var RandomNum = Math.floor(1000 + Math.random() * 1000).toString();
                    PageMethods.RunCignafeeReport(paramlist, RunReportSuccess, RunReportFailure);                   
                    return false;
                }

                function RunReportSuccess(retVal) {
                    if (retVal.split("|")[0] == "SUCCESS") {
                        document.getElementById("<%= hfParam.ClientID %>").value = retVal.split("|")[1];
                        $find("<%=rbFile.ClientID %>").click();
                    }
                    else {
                        alert(retVal.split("|")[0]);
                        $find("<%=ralpCignaFee.ClientID %>").hide("<%=tblCignaFee.ClientID %>");
                        return false;
                    }
                    $find("<%=ralpCignaFee.ClientID %>").hide("<%=tblCignaFee.ClientID %>");
                }

                function RunReportFailure(retVal) {
                    $find("<%=ralpCignaFee.ClientID %>").hide("<%=tblCignaFee.ClientID %>");
                    alert(retVal.get_message());
                }
               
            </script>
        </telerik:RadScriptBlock>
        <table id="tblCignaFee" runat="server">
            <tr>
                <td valign="top" style="white-space: nowrap; width: 100px;">
                    <asp:Label ID="lblInvoice" runat="server" Text="Invoice From Date :"></asp:Label>
                </td>
                <td valign="top" style="white-space: nowrap; width: 100px;">
                    <telerik:RadDatePicker ID="rdpFromDate" runat="server" DateInput-DateFormat="MM-dd-yyyy"
                        DateInput-TabIndex="1" DateInput-DisplayDateFormat="MM-dd-yyyy" Width="100px">
                    </telerik:RadDatePicker>
                </td>
                <td valign="middle" style="white-space: nowrap; width: 25px;">
                    <asp:Label ID="lblReqFrmDate" runat="server" Text="*" ForeColor="Red"></asp:Label>
                </td>
                <td valign="top" style="white-space: nowrap; vertical-align: top; width: 50px;">
                    <asp:Label ID="lblInvoiceTo" runat="server" Text="To Date:"></asp:Label>
                </td>
                <td valign="top" style="white-space: nowrap; width: 100px;">
                    <telerik:RadDatePicker ID="rdpToDate" runat="server" DateInput-DateFormat="MM-dd-yyyy"
                        DateInput-TabIndex="2" DateInput-DisplayDateFormat="MM-dd-yyyy" Width="100px">
                    </telerik:RadDatePicker>
                </td>
                <td valign="middle" style="white-space: nowrap; width: 25px;">
                    <asp:Label ID="lblReqToDate" runat="server" Text="*" ForeColor="Red"></asp:Label>
                </td>
            </tr>
            <tr>
                <td colspan="3" style="white-space: nowrap; vertical-align: top; padding-left: 20px">
                    <asp:RequiredFieldValidator ID="rfvFrmDate" runat="server" ControlToValidate="rdpFromDate"
                        ErrorMessage="Please enter from date" Display="Dynamic" ForeColor="Red" ValidationGroup="vgCignaFee">
                    </asp:RequiredFieldValidator>
                </td>
                <td colspan="4" style="white-space: nowrap; vertical-align: top; padding-left: 20px">
                    <asp:RequiredFieldValidator ID="rfvToDate" runat="server" ControlToValidate="rdpToDate"
                        ErrorMessage="Please enter to date" Display="Dynamic" ForeColor="Red" ValidationGroup="vgCignaFee">
                    </asp:RequiredFieldValidator>
                    <asp:CompareValidator ID="cvToDate" runat="server" Type="Date" ControlToValidate="rdpToDate"
                        ControlToCompare="rdpFromDate" ValidationGroup="vgCignaFee" Operator="GreaterThan"
                        ErrorMessage="To Date should be greater than from Date" Display="Dynamic" Font-Bold="false"
                        Font-Size="10pt" ForeColor="Red">
                    </asp:CompareValidator>
                </td>
            </tr>
            <tr>
                <td colspan="6" align="center" style="white-space: nowrap; vertical-align: top;">
                    <telerik:RadButton runat="server" ID="rbGenReport" Text="Generate Report" OnClientClicking="rbGenReport_OnClientClicking"
                        ValidationGroup="vgCignaFee" TabIndex="3">
                    </telerik:RadButton>
                </td>
                <td colspan="6" align="center" style="white-space: nowrap; vertical-align: top;">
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
