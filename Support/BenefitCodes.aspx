<%@ Page Language="VB" AutoEventWireup="false" CodeFile="BenefitCodes.aspx.vb" Inherits="Support_BenefitCodes" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="FrmBenefitCodes" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmBenefitCodes" runat="server" EnablePageMethods="true">
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpBenefitCodes" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadScriptBlock ID="rsbBenefitCodes" runat="server">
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
                    $find("<%= ralpBenefitCodes.ClientID %>").show('<%= tblBenefitCodes.ClientID %>');
                        PageMethods.RunBenefitCodesReport("", RunReportSuccess, RunReportFailure);
                }

                function RunReportSuccess(returnMsg) {
                    if (returnMsg.split("|")[0] == "SUCCESS") {
                        $find('<%= ralpBenefitCodes.ClientID %>').hide('<%= tblBenefitCodes.ClientID %>');
                        document.getElementById("<%= hfParam.ClientID %>").value = returnMsg.split("|")[1];
                        $find("<%= rbFile.ClientID %>").click();
                    }
                    else {
                        alert(returnMsg.split("|")[0]);
                        $find('<%= ralpBenefitCodes.ClientID %>').hide('<%= tblBenefitCodes.ClientID %>');
                    }
                }


                function RunReportFailure(returnMsg) {
                    $find('<%= ralpBenefitCodes.ClientID %>').hide('<%= tblBenefitCodes.ClientID %>');
                    alert(returnMsg.get_message());
                }
            </script>
        </telerik:RadScriptBlock>
        <table id="tblBenefitCodes" runat="server" style="height: 50px">
            <tr>
                <td style="padding-left: 13px">
                    <telerik:RadButton ID="rbPrint" runat="server" ToolTip="Enter value for Print Benefit Codes"
                        AutoPostBack="false" Text="Print Benefit Codes" OnClientClicked="rbPrint_OnClientClicked">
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
