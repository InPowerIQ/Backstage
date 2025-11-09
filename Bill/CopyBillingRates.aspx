<%@ Page Language="VB" AutoEventWireup="false" CodeFile="CopyBillingRates.aspx.vb"
    Inherits="Billing_CopyBillingRates" %>

<%@ Register Src="~/Tools/ucCopyBillingRate.ascx" TagName="CopyBillingRate" TagPrefix="uc" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="form1" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmEnrollment" runat="server">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
                </asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpCopyBillRate" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="ramADSGrplist" runat="server">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblCopyRates">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblCopyRates" LoadingPanelID="ralpCopyBillRate" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbGenBill" runat="server">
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
            </script>
        </telerik:RadScriptBlock>
        <table id="tblCopyRates" cellpadding="0" cellspacing="0" runat="server" width="100%"
            style="table-layout: fixed;">
            <tr>
                <td>
                    <uc:CopyBillingRate ID="ucCopyBillingRate" runat="server" />
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
