<%@ Page Language="VB" AutoEventWireup="false" CodeFile="CBBillingAltKeys.aspx.vb"
    Inherits="Support_CBBillingAltKeys" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmCBBillingAltKeys" runat="server">
    <div>
        <telerik:RadScriptManager ID="rcmCBBillingAltKeys" runat="server" AsyncPostBackTimeout="9000" EnablePageMethods="True">
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpCBBillingAltKeys" runat="server">
         </telerik:RadAjaxLoadingPanel>
         <telerik:RadScriptBlock ID="rsbCBBillingAltKeys" runat="server">
        <script type="text/javascript">

            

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


            function rbtnPrint_OnClientClicked(sender, args) {
                $find('<%= ralpCBBillingAltKeys.ClientID %>').show('<%= tblCBBillingAltKeys.ClientID %>');
                PageMethods.RunCBBillingAltKeysReport("", RunReportSuccess, RunReportFailure);
             }

            function RunReportSuccess(retval) {
                if (retval.split("|")[0] == "SUCCESS") {
                    document.getElementById("<%= hfParam.ClientID %>").value = retval.split("|")[1];
                    $find("<%=rbFile.ClientID %>").click();
                }
                else {
                     alert(retval.split("|")[0]);
                }
                $find('<%= ralpCBBillingAltKeys.ClientID %>').hide('<%= tblCBBillingAltKeys.ClientID %>');
            }

            function RunReportFailure(retval) {
                $find('<%= ralpCBBillingAltKeys.ClientID %>').hide('<%= tblCBBillingAltKeys.ClientID %>');
                alert(retval.get_message());
            }          
           
        </script>
    </telerik:RadScriptBlock>
        <table id="tblCBBillingAltKeys" runat="server" valign="top" >
            <tr>
                <td style="padding-left: 13px; vertical-align: top; width: 50px; height: 35px;" >
                    <telerik:RadButton ID="rbtnPrint" runat="server" Text="Print" ToolTip="Print" AutoPostBack="false" OnClientClicked="rbtnPrint_OnClientClicked" >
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

