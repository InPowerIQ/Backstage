<%@ Page Language="VB" AutoEventWireup="false" CodeFile="AdminContactList.aspx.vb" Inherits="Support_GroupAdminContactList" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="form1" runat="server">
        <telerik:RadScriptManager ID="rsmAdminContactList" runat="server" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js"></asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js"></asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js"></asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpAdminContactList" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <div>
            <telerik:RadScriptBlock ID="rsbAdminContactList" runat="server">
                <script type="text/javascript">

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

                    function rbPrint_OnClientClicked(sender, args) {
                        $find('<%= ralpAdminContactList.ClientID %>').show('<%= tblAdminContactList.ClientID %>');
                        PageMethods.RunAdminContactListReport(RunReportSuccess, RunReportFailure);
                    }

                    function RunReportSuccess(retVal) {
                        if (retVal.split("|")[0] == "SUCCESS") {
                            document.getElementById("<%= hfReportName.ClientID %>").value = retVal.split("|")[1];
                            $find("<%= rbFile.ClientID %>").click();
                        }
                        else {
                            alert(retVal.split("|")[1]);
                        }
                        $find('<%= ralpAdminContactList.ClientID %>').hide('<%= tblAdminContactList.ClientID %>');
                    }

                    function RunReportFailure(result) {
                        $find('<%= ralpAdminContactList.ClientID %>').hide('<%= tblAdminContactList.ClientID %>');
                        alert(result.get_message());
                    }

                </script>
            </telerik:RadScriptBlock>
            <table id="tblAdminContactList" runat="server">
                <tr>
                    <td valign="top" align="center" style="padding-top: 30px; padding-left: 60px;">
                        <telerik:RadButton ID="rbPrint" runat="server" Text="Print" Width="100px"
                            OnClientClicked="rbPrint_OnClientClicked" TabIndex="2" ToolTip="Print">
                        </telerik:RadButton>
                        <telerik:RadButton ID="rbFile" runat="server" Style="display: none;">
                        </telerik:RadButton>
                    </td>
                </tr>
            </table>
            <asp:HiddenField ID="hfReportName" runat="server" Value="" />
            <asp:HiddenField ID="hfDefaultToTrdx" runat="server" Value="" />
        </div>
    </form>
</body>
</html>
