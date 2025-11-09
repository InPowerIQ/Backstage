<%@ Page Language="VB" AutoEventWireup="false" CodeFile="ChildrenOverAge26Report.aspx.vb"
    Inherits="Support_ChildrenOverAge26Report" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="form1" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmChildrenOverAge26Report" runat="server" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
                </asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpChildrenOverAge26Report" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadScriptBlock ID="rsbChildrenOverAge26Report" runat="server">
            <script type="text/javascript" language="javascript">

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

                function rbPrint_OnClientClicked(sender, args) {
                    if ($find("<%= rdpDate.ClientID %>").get_selectedDate() == null) {
                        ValidatorEnable(rfvDate, true);
                        return false;
                    }
                    else {
                        $find("<%= ralpChildrenOverAge26Report.ClientID %>").show('<%= tblChildrenOverAge26Report.ClientID %>');
                        var param = "+P_AS_OF_DATE=" + $find("<%= rdpDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                        PageMethods.RunChildrenOverAge26Report(param, RunReportSuccess, RunReportFailure);
                    }
                }

                function RunReportSuccess(returnMsg) {
                    if (returnMsg.split("|")[0] == "SUCCESS") {
                        document.getElementById("<%= hfParam.ClientID %>").value = returnMsg.split("|")[1];
                        $find("<%= rbFile.ClientID %>").click();
                    }
                    else {
                        alert(returnMsg.split("|")[1]);
                    }
                    $find('<%= ralpChildrenOverAge26Report.ClientID %>').hide('<%= tblChildrenOverAge26Report.ClientID %>');
                }

                function RunReportFailure(returnMsg) {
                    $find('<%= ralpChildrenOverAge26Report.ClientID %>').hide('<%= tblChildrenOverAge26Report.ClientID %>');
                    alert(returnMsg.get_message());
                }

            </script>
        </telerik:RadScriptBlock>
        <table id="tblChildrenOverAge26Report" runat="server" style="height: 50px">
            <tr>
                <td width="50px" valign="top">
                    <asp:Label ID="lblDate" runat="server" Text="Date :"></asp:Label>
                </td>
                <td valign="top" width="110px">
                    <telerik:RadDatePicker ID="rdpDate" runat="server" DateInput-DateFormat="MM-dd-yyyy" Width="100px" MinDate="01-01-1800" MaxDate="01-01-3000" >
                    <DateInput ID="diDate" runat="server" TabIndex="1" ClientEvents-OnKeyPress="RestrictEnterKey"></DateInput>
                    </telerik:RadDatePicker>
                    <asp:Label ID="lblAsDate" runat="server" ForeColor="Red" Text="*"></asp:Label>
                    <asp:RequiredFieldValidator ID="rfvDate" runat="server" ControlToValidate="rdpDate"
                        Display="Dynamic" ErrorMessage="<br />Please enter Date" ForeColor="Red"
                        ValidationGroup="vgDate">
                        </asp:RequiredFieldValidator>
                 </td>        
                <td style="padding-left: 13px" valign="top">
                    <telerik:RadButton ID="rbPrint" runat="server" AutoPostBack="False" ToolTip="Enter value for Children Over Age26"
                        Text="Print " OnClientClicked="rbPrint_OnClientClicked" TabIndex="2">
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
