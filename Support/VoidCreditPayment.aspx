<%@ Page Language="VB" AutoEventWireup="false" CodeFile="VoidCreditPayment.aspx.vb"
    Inherits="Support_VoidCreditPayment" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="fmVoidCreditPayment" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmVoidCreditPayment" runat="server">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
                </asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpVoidCredit" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="ramVoidCreditCard" runat="server">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblVoidCreditCard">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblVoidCreditCard" LoadingPanelID="ralpVoidCredit" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbVoidCreditCard" runat="server">
            <script type="text/javascript">
                function pageLoad() {
                    $(document).ready(function () { $("input").attr("autocomplete", "off"); });
                }
            </script>
        </telerik:RadScriptBlock>
        <table id="tblVoidCreditCard" runat="server" width="100%" style="height: 250px; table-layout: fixed">
            <tr>
                <td valign="top" style="width: 5%">
                    <asp:Label ID="lblClaimRef" runat="server" Text="Claim Ref"></asp:Label>
                </td>
                <td valign="top" align="left" style="width: 20%">
                    <telerik:RadTextBox ID="rtbClaimRef" runat="server" Width="240px" MaxLength="20">
                    </telerik:RadTextBox>
                    <asp:Label ID="lblRevisClaim" runat="server" ForeColor="Red" Text="*"></asp:Label>
                    <br />
                    <asp:RequiredFieldValidator ID="rfvReviseMonth" runat="server" Text="Please give a Credit Card Claim"
                        ForeColor="Red" Display="Dynamic" ControlToValidate="rtbClaimRef"></asp:RequiredFieldValidator>
                </td>
                <td valign="top" align="left" style="width: 75%">
                    <telerik:RadButton ID="rbtnVoidCreditCard" runat="server" Text="Void Credit Card Payment"
                        ToolTip="void Credit Card Payment">
                    </telerik:RadButton>
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
