<%@ Page Language="VB" AutoEventWireup="false" CodeFile="ActiveFlexPlans.aspx.vb" 
Inherits="Support_ActiveFlexPlans" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">

<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="fmActiveFlexPlans" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmActiveFlexPlans" runat="server" EnablePageMethods ="true">
        <scripts>
        <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
        </asp:ScriptReference>
        <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
        </asp:ScriptReference>
        <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
        </asp:ScriptReference>
        </scripts>
         </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpActiveFlexPlans" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadScriptBlock ID="rsbActiveFlexPlans" runat="server">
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
                    $find("<%= ralpActiveFlexPlans.ClientID %>").show("<%=tblActiveFlexPlans.ClientID %>");
       
                    PageMethods.RunActiveFlexPlansReport("", RunReportSuccess, RunReportFailure);
                    
                   }
                                             
                 function RunReportSuccess(retval) {
                    if (retval.split("|")[0] == "SUCCESS") {
                        document.getElementById("<%=hfparam.ClientID %>").value = retval.split("|")[1];
                        $find("<%= rbFile.ClientID %>").click();
                    }
                    else {
                        alert(retval.split("|")[0]);                         
                    }
                    $find("<%= ralpActiveFlexPlans.ClientID %>").hide("<%= tblActiveFlexPlans.ClientID %>");
                }

                function RunReportFailure(retval) {
                    $find("<%= ralpActiveFlexPlans.ClientID %>").hide("<%= tblActiveFlexPlans.CLientID %>");
                    alert(retval.get_messsage());
                }

                </script>
                </telerik:RadScriptBlock>
                <table id="tblActiveFlexPlans" runat="server">
                <tr>
                    <td style="height:50px">
                    <telerik:RadButton ID="rbPrint" runat="server" Text="Generate Report" ToolTip="Generate Report"
                    OnClientClicking="rbPrint_OnClientClicking" AutoPostBack="false">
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
