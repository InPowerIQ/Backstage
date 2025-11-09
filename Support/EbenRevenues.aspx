<%@ Page Language="VB" AutoEventWireup="false" CodeFile="EbenRevenues.aspx.vb" Inherits="Support_EbenRevenues" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="FrmEbenRevenues" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmEbenRevenues" runat="server" AsyncPostBackTimeout ="9000" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
                </asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpEbenRevenues" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadScriptBlock ID="rsbEbenRevenues" runat="server">
            <script type="text/javascript" language="javascript">


                function pageLoad(sender, args) {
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

                function RestrictEnterKey(sender, args) {
                    if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13)) {
                        args.set_cancel(true);
                    }
                }

                function rbGenerate_OnClientClicking(sender, args) {
                    if (!Page_ClientValidate("Validate")) {
                        args.set_cancel(true);
                    }
                    else {
                        $find("<%= ralpEbenRevenues.ClientID %>").show('<%= tblEbenRevenues.ClientID %>');
                            var PeriodFrom = $find("<%= rdpFromDate.ClientID %>").get_selectedDate();
                            var PeriodTo = $find("<%= rdpToDate.ClientID %>").get_selectedDate();
                            var param = "+P_FROM_DATE=" + PeriodFrom.format("dd-MMM-yy") + "+P_TO_DATE=" + PeriodTo.format("dd-MMM-yy");
                            PageMethods.RunEbenRevenuesReport(param, RunReportSuccess, RunReportFailure);
                        }
                }

                function RunReportSuccess(returnMsg) {
                    if (returnMsg.split("|")[0] == "SUCCESS") {
                        $find('<%= ralpEbenRevenues.ClientID %>').hide('<%= tblEbenRevenues.ClientID %>');
                        document.getElementById("<%= hfParam.ClientID %>").value = returnMsg.split("|")[1];
                        $find("<%= rbFile.ClientID %>").click();
                    }
                    else {
                        alert(returnMsg.split("|")[0]);
                        $find('<%= ralpEbenRevenues.ClientID %>').hide('<%= tblEbenRevenues.ClientID %>');
                    }
                }

                function RunReportFailure(returnMsg) {
                    $find('<%= ralpEbenRevenues.ClientID %>').hide('<%= tblEbenRevenues.ClientID %>');
                    alert(returnMsg.get_message());
                }
            </script>
        </telerik:RadScriptBlock>
        <table id="tblEbenRevenues" runat="server" style ="height:50px">
            <tr>
                <td valign="top">
                    <asp:Label ID="lblFromDate" runat="server" Text="From"></asp:Label>
                </td>
                <td valign="top" style="width: 130px">
                    <telerik:RadDatePicker ID="rdpFromDate" runat="server" Width="110px">
                        <DateInput ID="dirdpFromDate" runat="server" DateFormat="MM-dd-yyyy" TabIndex="1"
                            ClientEvents-OnKeyPress=" RestrictEnterKey">
                        </DateInput>
                    </telerik:RadDatePicker>
                    <asp:Label ID="lbReq" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                    <asp:RequiredFieldValidator ID="rfvFromDate" runat="server" ControlToValidate="rdpFromDate"
                        ValidationGroup="Validate" Display="Dynamic" ErrorMessage="Please enter From date"
                        ForeColor="Red"></asp:RequiredFieldValidator>
                </td>
                <td valign="top">
                    <asp:Label ID="lblToDate" runat="server" Text="To"></asp:Label>
                </td>
                <td valign="top" style="width: 130px">
                    <telerik:RadDatePicker ID="rdpToDate" runat="server" Width="110px">
                        <DateInput ID="dirdpToDate" runat="server" DateFormat="MM-dd-yyyy" TabIndex="2" ClientEvents-OnKeyPress=" RestrictEnterKey">
                        </DateInput>
                    </telerik:RadDatePicker>
                    <asp:Label ID="lblStar" runat="server" ForeColor="Red" Text="*"></asp:Label>
                    <br />
                    <asp:RequiredFieldValidator ID="rfvToDate" runat="server" ControlToValidate="rdpToDate"
                        ValidationGroup="Validate" Display="Dynamic" ErrorMessage="Please enter To date"
                        ForeColor="Red"></asp:RequiredFieldValidator>
                    <asp:CompareValidator ID="cvDate" runat="server" Type="Date" ControlToValidate="rdpToDate"
                        ControlToCompare="rdpFromDate" Operator="GreaterThanEqual" ErrorMessage="To Date should be greater than From Date"
                        ValidationGroup="Validate" Display="Dynamic" Font-Names="Verdana" Font-Size="8pt"
                        ForeColor="Red" Font-Bold="false">
                    </asp:CompareValidator>
                </td>
                <td valign="top" style="padding-left: 10px">
                    <telerik:RadButton ID="rbGenerate" runat="server" Text="Generate" ValidationGroup="Validate" AutoPostBack="false"
                        ToolTip="Enter value for Generate" TabIndex="3" OnClientClicking="rbGenerate_OnClientClicking">
                    </telerik:RadButton>
                </td>
            </tr>
        </table>
        <asp:HiddenField ID="hfParam" runat="server" Value="" />
        <telerik:RadButton ID="rbFile" runat="server" Style="display: none;">
        </telerik:RadButton>
    </div>
    </form>
</body>
</html>
