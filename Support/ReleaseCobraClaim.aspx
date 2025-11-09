<%@ Page Language="VB" AutoEventWireup="false" CodeFile="ReleaseCobraClaim.aspx.vb"
    Inherits="Support_ReleaseCobraClaim" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="fmReleaseCobra" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmReleaseCobra" runat="server">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
                </asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpReleaseCobra" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="ramReleaseCobra" runat="server">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblReleaseCobra">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblReleaseCobra" LoadingPanelID="ralpReleaseCobra" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <table id="tblReleaseCobra" runat="server">
            <tr>
                <td valign="top">
                    <asp:Label ID="lblClaimRef" runat="server" Text="Claim Ref :"></asp:Label>
                </td>
                <td>
                    <telerik:RadTextBox ID="rtbClaimRef" runat="server" Width="240px" MaxLength="20">
                    </telerik:RadTextBox>
                    <asp:Label ID="lblMand" runat="server" ForeColor="Red" Text="*"></asp:Label>
                    <br />
                    <asp:RequiredFieldValidator ID="rfvClaimRef" runat="server" ErrorMessage="Please giva a COBRA claim"
                        ForeColor="Red" Display="Dynamic" ControlToValidate="rtbClaimRef" ValidationGroup="vgCobra"></asp:RequiredFieldValidator>
                </td>
                <td style="padding-left: 33px">
                    <telerik:RadButton ID="rbtnPrint" runat="server" Text=" Release Claim" ValidationGroup="vgCobra"
                        ToolTip="ReleaseClaim">
                    </telerik:RadButton>
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
