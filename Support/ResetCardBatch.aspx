<%@ Page Language="VB" AutoEventWireup="false" CodeFile="ResetCardBatch.aspx.vb"
    Inherits="Support_ResetCardBatch" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="fmResetBatch" runat="server">
    <telerik:RadScriptManager ID="rsmResetBatch" runat="server">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
            </asp:ScriptReference>
        </Scripts>
    </telerik:RadScriptManager>
    <telerik:RadAjaxLoadingPanel ID="ralpResetCardBatch" runat="server">
    </telerik:RadAjaxLoadingPanel>
    <telerik:RadAjaxManager ID="ramResetCardBatch" runat="server">
        <AjaxSettings>
            <telerik:AjaxSetting AjaxControlID="tblResetCardBatch">
                <UpdatedControls>
                    <telerik:AjaxUpdatedControl ControlID="tblResetCardBatch" LoadingPanelID="ralpResetCardBatch" />
                </UpdatedControls>
            </telerik:AjaxSetting>
        </AjaxSettings>
    </telerik:RadAjaxManager>
    <telerik:RadScriptBlock ID="rsbRefundBatch" runat="server">
        <script type="text/javascript">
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

        </script>
    </telerik:RadScriptBlock>
    <div>
        <table id="tblResetCardBatch" runat="server">
            <tr>
                <td valign="top" style="width: 90px; height: 50px;">
                    <asp:Label ID="lblClaimBatch" runat="server" Text="Card Batch ID"></asp:Label>
                </td>
                <td valign="top" style="width: 150px;">
                    <telerik:RadNumericTextBox ID="rntbPaymentBatch" runat="server" MaxLength="10" Width="120px"
                        TabIndex="1" NumberFormat-GroupSeparator="" NumberFormat-DecimalDigits="0" ClientEvents-OnKeyPress=" RestrictEnterKey">
                    </telerik:RadNumericTextBox>
                    <asp:Label ID="lblCardBatch" runat="server" ForeColor="Red" Text="*"></asp:Label>
                    <br />
                    <asp:RequiredFieldValidator ID="rfvClaimBatch" runat="server" Text="Please enter Card Batch ID"
                        ForeColor="Red" Display="Dynamic" ControlToValidate="rntbPaymentBatch"></asp:RequiredFieldValidator>
                </td>
                <td valign="top" style="padding-left: 23px;">
                    <telerik:RadButton ID="rbResetBatch" runat="server" TabIndex="2" Text="Reset Card Batch">
                    </telerik:RadButton>
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
