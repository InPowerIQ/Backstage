<%@ Page Language="VB" AutoEventWireup="false" CodeFile="ViewOpenReceipts.aspx.vb"
    Inherits="PM_ViewOpenReceipts" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="fmViewOpenReceipts" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmViewOpenReceipts" runat="server" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
                </asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpViewOpenReceipts" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadScriptBlock ID="rsbViewOpenReceipts" runat="server">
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


                function rbReport_OnClientClicking(sender, args) {
                    $find("<%=ralpViewOpenReceipts.ClientID %>").show("<%=tblViewOpenReceipts.ClientID %>");
                    var viewopen = new Date;
                    var receiptDate = viewopen.format("MMddHmmss");
                    PageMethods.CallTRDXStoredProcedure(RunReportSuccess, RunReportFailure);
                }

          
                function RunReportSuccess(retval) {
                    if (retval.split("|")[0] == "SUCCESS") {
                        document.getElementById("<%=hfparam.ClientID %>").value = retval.split("|")[1];
                        $find("<%= rbFile.ClientID %>").click();
                    }
                    else {
                        alert(retval.split("|")[0]);
                    }
                    $find("<%= ralpViewOpenReceipts.ClientID %>").hide("<%= tblViewOpenReceipts.ClientID %>");
                }

                function RunReportFailure(retval) {
                    $find("<%= ralpViewOpenReceipts.ClientID %>").hide("<%= tblViewOpenReceipts.CLientID %>");
                    alert(retval.get_messsage());
                }
            </script>
        </telerik:RadScriptBlock>
        <table id="tblViewOpenReceipts" runat="server">
            <tr>
                <td style="height: 50px">
                    <telerik:RadButton ID="rbReport" runat="server" Text="Export To Excel" OnClientClicking="rbReport_OnClientClicking"
                        AutoPostBack="false">
                    </telerik:RadButton>
                    <telerik:RadButton ID="rbFile" runat="server" Style="display: none;">
                    </telerik:RadButton>
                    <asp:HiddenField ID="hfParam" runat="server" />
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
