<%@ Page Language="VB" AutoEventWireup="false" CodeFile="ProvidedServices.aspx.vb" Inherits="Groups_ProvidedServices" %>

<!DOCTYPE html>

<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmProvidedServices" runat="server">
        <telerik:RadScriptManager ID="rsmProvidedServices" runat="server" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js"></asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js"></asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js"></asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpProvServ" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadScriptBlock ID="rsbProvServ" runat="server">
            <script type="text/javascript" language="javascript">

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

                function rbPrint_OnClientClicking(sender, args) {
                    $find('<%= ralpProvServ.ClientID %>').show('<%=tblProvServ.ClientID %>');
                    PageMethods.CallTRDXStoredProcedure(document.getElementById("chkActive").checked, GetReportFileNameSuccess, GetReportFileNameFailure);
                    args.set_cancel(true);
                }

                function GetReportFileNameSuccess(retVal) {
                    retVal = retVal.split("|");
                    if (retVal[0] == "SUCCESS") {
                        document.getElementById("<%= hfReportName.ClientID %>").value = retVal[1];
                        $find("<%= rbFile.ClientID %>").click();
                    }
                    else {
                        alert(retVal[1]);
                    }
                    $find('<%= ralpProvServ.ClientID %>').hide('<%=tblProvServ.ClientID %>');
                }

                function GetReportFileNameFailure(result) {
                    $find('<%= ralpProvServ.ClientID %>').hide('<%=tblProvServ.ClientID %>');
                    alert(result.get_message());
                }
            </script>
        </telerik:RadScriptBlock>        
        <table id="tblProvServ" runat="server">
            <tr>
                <td style="vertical-align: top;">
                    <telerik:RadButton ID="rbPrint" runat="server" Text="Generate Excel" TabIndex="1"
                        OnClientClicking="rbPrint_OnClientClicking" AutoPostBack="false">
                    </telerik:RadButton>
                    <asp:CheckBox ID="chkActive" runat="server" Checked="true" Text="Show Active only" TabIndex="2"/>
                </td>
            </tr>
            <tr>
                <td>
                    <telerik:RadButton ID="rbFile" runat="server" Style="display: none;">
                    </telerik:RadButton>
                    <asp:HiddenField ID="hfReportName" runat="server" />
                </td>
            </tr>
        </table>
    </form>
</body>
</html>
