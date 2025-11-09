<%@ Page Language="VB" AutoEventWireup="false" CodeFile="FlexForfeit.aspx.vb" Inherits="Support_FlexForfeit" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmFlexForfeit" runat="server">
    <div>
      <telerik:RadAjaxLoadingPanel ID="ralpFlexForfeit"  runat="server"/>
        <telerik:RadScriptManager ID="rsmFlexForfeit" runat="server" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
                </asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadScriptBlock ID="rsbFlexForfeit" runat="server">
            <script type="text/javascript" language="javascript">

                function pageLoad() {
                    $(document).ready(function () { $("input").attr("autocomplete", "off"); });
                    $find("<%=rbReporting.ClientID %>").focus();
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

                function rbReporting_OnClientClicked(sender, args) {
                    $find("<%= ralpFlexForfeit.ClientID %>").show("<%=tblForfeitReport.ClientID %>");
                        PageMethods.RunFlexForfeitReport("", RunReportSuccess, RunReportFailure);    
                }

                function RunReportSuccess(retval) {
                    if (retval.split("|")[0] == "SUCCESS") {
                        document.getElementById("<%= hfParam.ClientID %>").value = retval.split("|")[1];
                        $find("<%=rbFile.ClientID %>").click();
                                            }
                    else {
                        alert(retval.split("|")[0]);                        
                    }
                    $find("<%= ralpFlexForfeit.ClientID %>").hide("<%= tblForfeitReport.ClientID %>");
                }

                function RunReportFailure(retval) {
                    $find("<%= ralpFlexForfeit.ClientID %>").hide("<%= tblForfeitReport.ClientID %>");
                    alert(retval.get_message());
                }   
            </script>
        </telerik:RadScriptBlock>
        <table id="tblForfeitReport" runat="server" width="50" cellspacing="10">
            <tr>
                <td>
                    <telerik:RadButton ID="rbReporting" runat="server" TabIndex="1" Text="Print" ToolTip="Enter value for Print"
                        AutoPostBack="false" OnClientClicked="rbReporting_OnClientClicked">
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
