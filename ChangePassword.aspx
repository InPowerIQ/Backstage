<%@ Page Title="" Language="VB" AutoEventWireup="false" CodeFile="ChangePassword.aspx.vb"
    Inherits="ChangePassword" EnableSessionState="True" %>

<%@ Register Assembly="Telerik.Web.UI" Namespace="Telerik.Web.UI" TagPrefix="telerik" %>
<html xmlns="http://www.w3.org/1999/xhtml">
<head id="Head1" runat="server">
    <title></title>
</head>
<telerik:RadScriptBlock ID="rsbChangePassword" runat="server">
    <script type="text/javascript">
        // To restrict using enter key
        function rtb_OnKeyPress(sender, args) {
            if (args.get_keyCode() == 10 || args.get_keyCode() == 13) {
                args.set_cancel(true);
            }
        }

        //To redirect to WelcomeScreen.aspx
        function RedirectWelcomeScreen() {
            var url = location.href;
            var urlparts = url.split("/");
            var refloc = '';
            if (urlparts[2].substr(9, 1) == ":") {
                refloc = "/" + urlparts[3];
            }

            window.top.location.href = urlparts[0] + "//" + urlparts[2] + refloc + "/WelcomeScreen.aspx";
        }

        function rtbNewPassword_OnKeyUp(sender, args) {
            if ($find("<%= rtbNewPassword.ClientID %>").get_textBoxValue().trim().length > 0 || $find("<%= rtbConfirmPassword.ClientID %>").get_textBoxValue().trim().length > 0)
                $find('<%=rbCancel.ClientID %>').set_enabled(true);
            else
                $find('<%=rbCancel.ClientID %>').set_enabled(false);

        }

    </script>
</telerik:RadScriptBlock>
<body>
    <form id="form1" runat="server">
    <telerik:RadScriptManager ID="rsmMasterPage" runat="server" EnablePageMethods="true">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js" />
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js" />
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js" />
        </Scripts>
    </telerik:RadScriptManager>
    <div id="divChgPassword" runat="server" style="width: 100%; height: 100%;">
        <table cellpadding="0" cellspacing="0" id="tblChgPassword" width="100%" runat="server"
            style="height: 60%;">
            <tr id="trNewPassword" runat="server" style="padding-top: 20px;">
                <td style="text-align: justify; padding-top: 50px;" valign="top" align="center">
                    <table cellspacing="0" cellpadding="5px" width="575px" style="font-weight: bold;
                        height: 241px; border: 1px solid black;" align="center">
                        <tr>
                            <td style="width: 210px; height: 2%; padding-left: 50px; padding-top: 30px;" valign="top">
                                <asp:Label ID="lblNewPassword" runat="server" Text="New Password: " SkinID="custom"
                                    Font-Size="Large" Font-Names="Segoe UI"></asp:Label>
                            </td>
                            <td style="height: 2%; padding-top: 30px;" valign="middle">
                                <telerik:RadTextBox ID="rtbNewPassword" runat="server" Width="200px" Height="25px"
                                    TextMode="Password" MaxLength="30" ClientEvents-OnKeyPress="rtb_OnKeyPress" onkeyup="rtbNewPassword_OnKeyUp(this,event)">
                                </telerik:RadTextBox>
                                <asp:Label ID="lblNewPasswordMandatory" runat="server" Text="*" ForeColor="red"></asp:Label>
                                <br />
                                <asp:RequiredFieldValidator ID="rfvNewPassword" runat="server" ControlToValidate="rtbNewPassword"
                                    ValidationGroup="vgChangePassword" ErrorMessage="Please enter New Password" ForeColor="Red"></asp:RequiredFieldValidator>
                            </td>
                        </tr>
                        <tr>
                            <td style="width: 210px; height: 2%; padding-left: 50px;" valign="top">
                                <asp:Label ID="lblConfirmPassword" runat="server" Text="Confirm New Password: " SkinID="custom"
                                    Font-Size="Large" Font-Names="Segoe UI"></asp:Label>
                            </td>
                            <td style="height: 2%;" valign="middle">
                                <telerik:RadTextBox ID="rtbConfirmPassword" runat="server" Width="200px" TextMode="Password"
                                    MaxLength="30" onkeyup="rtbNewPassword_OnKeyUp(this,event)">
                                </telerik:RadTextBox>
                                <asp:Label ID="lblConfirmPasswordMandatory" runat="server" Text="*" ForeColor="red"></asp:Label>
                                <br />
                                <asp:RequiredFieldValidator ID="rfvConfirmPassword" runat="server" ControlToValidate="rtbConfirmPassword"
                                    ValidationGroup="vgChangePassword" ErrorMessage="Please enter Confirm Password"
                                    ForeColor="Red"></asp:RequiredFieldValidator>
                                <br />
                                <asp:CompareValidator ID="cvConfirmPassword" runat="server" ControlToValidate="rtbConfirmPassword"
                                    ControlToCompare="rtbNewPassword" ErrorMessage="New Password and Confirm Password<br/>must be same"
                                    ValidationGroup="vgChangePassword" ForeColor="Red"></asp:CompareValidator>
                            </td>
                        </tr>
                        <tr>
                            <td valign="top" colspan="2" align="center" style="padding-right: 40px;">
                                <telerik:RadButton ID="rbChangePassword" runat="server" Text="Change Password" Width="140px"
                                    ValidationGroup="vgChangePassword">
                                </telerik:RadButton>
                                <telerik:RadButton ID="rbCancel" runat="server" Text="Clear" Width="80px" Enabled="false">
                                </telerik:RadButton>
                            </td>
                        </tr>
                        <tr>
                            <td colspan="2" align="center" style="padding-right: 40px;">
                                <asp:Label ID="lblErrMsg" runat="server" CssClass="clsError" ></asp:Label>
                                <br />
                                <asp:Label ID="lblNotification" runat="server" ForeColor="Blue" Text="After you change your password, you will be redirected to login page."
                                    SkinID="custome" Font-Size="Small" Font-Names="Segoe UI"></asp:Label>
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
