<%@ Page Language="VB" AutoEventWireup="false" CodeFile="ClaimsQuery.aspx.vb" Inherits="Claims_ClaimsQuery" %>

<%@ Register Src="~/Tools/ucClaimQuery.ascx" TagName="ucClaimQuery" TagPrefix="uc" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmClaimsQry" runat="server" defaultbutton="btnDummyClaimQuery">
    <telerik:RadScriptManager ID="rsmClaimQuery" runat="server" EnablePageMethods="true">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
            </asp:ScriptReference>
        </Scripts>
    </telerik:RadScriptManager>
    <telerik:RadAjaxManager ID="ramClaimsQry" runat="server">
     <AjaxSettings>
            <telerik:AjaxSetting AjaxControlID="tblAttachmtDetails">
                <UpdatedControls>
                    <telerik:AjaxUpdatedControl ControlID="tblAttachmtDetails" LoadingPanelID="ralpClmQry" />
                    <telerik:AjaxUpdatedControl ControlID="tblAttachmtDtl" />
                </UpdatedControls>
            </telerik:AjaxSetting>
        </AjaxSettings>
        <%--<AjaxSettings>
            <telerik:AjaxSetting AjaxControlID="btnAttch">
                <UpdatedControls>
                    <telerik:AjaxUpdatedControl ControlID="divAttach" />
                </UpdatedControls>
            </telerik:AjaxSetting>
        </AjaxSettings>--%>
        <%--<AjaxSettings>
            <telerik:AjaxSetting AjaxControlID="tblAttachments">
                <UpdatedControls>
                    <telerik:AjaxUpdatedControl ControlID="tblAttachments" />
                </UpdatedControls>
            </telerik:AjaxSetting>
        </AjaxSettings>--%>
    <%--    <AjaxSettings>
            <telerik:AjaxSetting AjaxControlID="btnNotes">
                <UpdatedControls>
                    <telerik:AjaxUpdatedControl ControlID="divNotes" />
                </UpdatedControls>
            </telerik:AjaxSetting>
        </AjaxSettings>--%>
        <AjaxSettings>
            <telerik:AjaxSetting AjaxControlID="divExecute">
                <UpdatedControls>
                    <telerik:AjaxUpdatedControl ControlID="divExecute" />
                </UpdatedControls>
            </telerik:AjaxSetting>
        </AjaxSettings>
        <AjaxSettings>
            <telerik:AjaxSetting AjaxControlID="tblUpdateNotes">
                <UpdatedControls>
                    <telerik:AjaxUpdatedControl ControlID="tblUpdateNotes" LoadingPanelID="ralpClmQry" />
                </UpdatedControls>
            </telerik:AjaxSetting>
        </AjaxSettings>
    </telerik:RadAjaxManager>
    <telerik:RadScriptBlock ID="rsbClaimsQuery" runat="server">
        <script type="text/javascript">
            function btnDummyClaimQuery_OnClientClick(sender) {
                return false;
            }
            function RedirectToWelcomeScreen() {
                var url = location.href;
                var urlparts = url.split("/");
                var refloc = '';
                if (urlparts[2].substr(9, 1) == ":") {
                    refloc = "/" + urlparts[3];
                }
                window.top.location.href = urlparts[0] + "//" + urlparts[2] + refloc + "/WelcomeScreen.aspx";

            }
            $(document).ready(function () { $("input").attr("autocomplete", "off"); });
        </script>
    </telerik:RadScriptBlock>
    <table>
        <tr>
            <td>
                <uc:ucClaimQuery ID="ucClaimQuery" runat="server"></uc:ucClaimQuery>
                <asp:Button ID="btnDummyClaimQuery" runat="server" OnClientClick="return btnDummyClaimQuery_OnClientClick(this)"
                    Style="display: none;" />
            </td>
        </tr>
    </table>
    </form>
</body>
</html>
