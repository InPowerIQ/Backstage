<%@ Page Language="VB" AutoEventWireup="false" CodeFile="AccumulatorQuery.aspx.vb"
    Inherits="Claims_AccumulatorQuery" %>

<%@ Register Src="~/Tools/ucAccumulatorQuery.ascx" TagName="ucAccumulatorQuery" TagPrefix="uc" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmAccumulatorQuery" runat="server">
    <telerik:RadScriptManager ID="rsmAccumulatorQuery" runat="server">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
            </asp:ScriptReference>
        </Scripts>
    </telerik:RadScriptManager>
    <telerik:RadAjaxManager ID="ramAccumQuery" runat="server">
    </telerik:RadAjaxManager>
    <telerik:RadScriptBlock ID="rsbAccumulatorQuery" runat="server">
        <script language="javascript" type="text/javascript">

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
    <table id="tblAccumulatorQuery" runat="server">
        <tr>
            <td>
                <uc:ucAccumulatorQuery ID="ucAccumulatorQuery" runat="server"></uc:ucAccumulatorQuery>
            </td>
        </tr>
    </table>
    </form>
</body>
</html>
