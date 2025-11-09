<%@ Page Language="VB" AutoEventWireup="false" CodeFile="InEligibleCodes.aspx.vb"
    Inherits="Support_InEligibleCodes" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmIneligibleCodes" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmIneligibleCodes" runat="server" EnablePageMethods="true" >
             <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
                </asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpIneligibleCodes" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadScriptBlock ID="rsbIneligibleCodes" runat="server">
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

                function rbPrint_OnClientClicked(sender, args) {
                    $find('<%= ralpIneligibleCodes.ClientID %>').show('<%= tblInEligibleCodes.ClientID %>');
                    PageMethods.RunInEligibleCodes("", RunReportSuccess, RunReportFailure);
                }

                function RunReportSuccess(retval) {
                    if (retval.split("|")[0] == "SUCCESS") {
                        document.getElementById("<%= hfParam.ClientID %>").value = retval.split("|")[1];
                        $find("<%=rbFile.ClientID %>").click();
                    }
                    else {
                        alert(retval.split("|")[0]);
                    }
                    $find('<%= ralpIneligibleCodes.ClientID %>').hide('<%= tblInEligibleCodes.ClientID %>');
                }

                function RunReportFailure(retval) {
                    $find('<%= ralpIneligibleCodes.ClientID %>').hide('<%= tblInEligibleCodes.ClientID %>');
                    alert(retval.get_message());
                }
                                               
            </script>
        </telerik:RadScriptBlock>
        <table id="tblInEligibleCodes" runat="server">
            <tr>
                <td style="padding-left: 13px; vertical-align: top; width: 60px; height: 35px">
                    <telerik:RadButton ID="rbPrint" runat="server" ToolTip="Enter value for Print Ineligible Codes"
                        Text="Print Ineligible Codes" AutoPostBack="false" OnClientClicked="rbPrint_OnClientClicked">
                    </telerik:RadButton>
                </td>
            </tr>
        </table>
        <asp:HiddenField ID="hfParam" runat="server" Value="" />
        <telerik:RadButton ID="rbFile" runat="server" Style="display: none;">
        </telerik:RadButton>
    </div>
    </form>
</body>
</html>
