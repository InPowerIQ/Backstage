<%@ Page Language="VB" AutoEventWireup="false" CodeFile="ReleaseRefundBatch.aspx.vb"
    Inherits="Support_ReleaseRefundBatch" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="fmRefundBatch" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmRefundBatch" runat="server">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
                </asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpReleaseRefund" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="ramReleaseBatch" runat="server">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblReleaseRefund">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblReleaseRefund" LoadingPanelID="ralpReleaseRefund" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <table id="tblReleaseRefund" runat="server" width="100%" style="table-layout: fixed">
            <tr>
                <td valign="top" style="width: 10%">
                    <asp:Label ID="lblClaimRef" runat="server" Text="Claim Ref :"></asp:Label>
                </td>
                <td style="width: 90%" valign="top" align="left">
                    <telerik:RadTextBox ID="rtbClaimRef" runat="server" Width="240px" MaxLength="20">
                    </telerik:RadTextBox>
                    <asp:Label ID="lblRevisMont" runat="server" ForeColor="Red" Text="*"></asp:Label>
                    <br />
                    <asp:RequiredFieldValidator ID="rfvRevisMont" runat="server" Text="Please enter Cobra Ref"
                        ForeColor="Red" Display="Dynamic" ControlToValidate="rtbClaimRef" ValidationGroup="vgCobra"></asp:RequiredFieldValidator>
                </td>
            </tr>
            <tr>
                <td valign="top" style="width: 10%">
                    <asp:Label ID="lblPaymentBatch" runat="server" Text="Payment Ref :"></asp:Label>
                </td>
                <td style="width: 90%" valign="top" align="left">
                    <telerik:RadTextBox ID="rtbPaymentBatch" runat="server" Width="240px" MaxLength="10">
                    </telerik:RadTextBox>
                    <asp:Label ID="lblRed" runat="server" ForeColor="Red" Text="*"></asp:Label>
                    <br />
                    <asp:RequiredFieldValidator ID="rfvPayment" runat="server" Text="Please enter Payment Ref"
                        ForeColor="Red" Display="Dynamic" ControlToValidate="rtbPaymentBatch" ValidationGroup="vgCobra"></asp:RequiredFieldValidator>
                </td>
            </tr>
            <tr>
                <td style="width: 80%">
                </td>
                <td style="width: 20%" align="left">
                    <telerik:RadButton ID="rbtnPrint" runat="server" Text=" Release Claim" ValidationGroup="vgCobra">
                    </telerik:RadButton>
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
