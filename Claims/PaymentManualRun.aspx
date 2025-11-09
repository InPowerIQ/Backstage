<%@ Page Language="VB" AutoEventWireup="false" CodeFile="PaymentManualRun.aspx.vb"
    Inherits="Claims_PaymentManualRun" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="fmPaymentManualRun" runat="server">
    <telerik:RadScriptManager ID="rsmPaymentManualRun" runat="server" EnablePageMethods="true">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
            </asp:ScriptReference>
        </Scripts>
    </telerik:RadScriptManager>
    <telerik:RadAjaxLoadingPanel ID="ralpPaymentManualRun" runat="server">
    </telerik:RadAjaxLoadingPanel>
    <telerik:RadAjaxManager ID="ramPaymentManualRun" runat="server">
        <AjaxSettings>
            <telerik:AjaxSetting AjaxControlID="tblPaymentManualRun">
                <UpdatedControls>
                    <telerik:AjaxUpdatedControl ControlID="tblPaymentManualRun" LoadingPanelID="ralpPaymentManualRun" />
                </UpdatedControls>
            </telerik:AjaxSetting>
        </AjaxSettings>
    </telerik:RadAjaxManager>
    <telerik:RadScriptBlock ID="rsbPaymentManualRun" runat="server">
        <script type="text/javascript">
            function pageLoad() {
                $(document).ready(function () { $("input").attr("autocomplete", "off"); });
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

            function rbtnRunPayment_OnClientClicking(sender, args) {
                alert("This process will take a few minutes. Please wait for the 'Completed' message.Click 'Ok' to continue.");
                var cbCreatePaymentDetails = (document.getElementById("<%=cbCreatePaymentDetails.ClientID %>").checked == true) ? "Y" : "N";
                var cbCreateClaimDetails = (document.getElementById("<%=cbCreateClaimDetails.ClientID %>").checked == true) ? "Y" : "N";
                PageMethods.RunPayment(cbCreatePaymentDetails, cbCreateClaimDetails, RunPaymentSuccess, RunPaymentFailure)
                function RunPaymentSuccess(result) {
                    if (result != "SUCCESS") {
                        alert(result);
                        return false;
                    }
                }
                function RunPaymentFailure(result) {
                    alert(result.get_message());
                }
            }
           
        </script>
    </telerik:RadScriptBlock>
    <table id="tblPaymentManualRun" runat="server">
        <tr>
            <td>
                <table>
                    <tr>
                        <td style="width: 250px">
                            <asp:CheckBox ID="cbCreatePaymentDetails" runat="server" Text="Create Payment Details"
                                Checked="true" />
                        </td>
                    </tr>
                    <tr>
                        <td style="width: 250px">
                            <asp:CheckBox ID="cbCreateClaimDetails" runat="server" Text="Create Claim Details" />
                        </td>
                    </tr>
                    <tr align="left">
                        <td style="width: 250px" align="left">
                            <telerik:RadButton ID="rbtnRunPayment" runat="server" Text="Run Payment" OnClientClicking="rbtnRunPayment_OnClientClicking"
                                ToolTip="Enter value for Run Payments">
                            </telerik:RadButton>
                        </td>
                    </tr>
                </table>
            </td>
        </tr>
    </table>
    </form>
</body>
</html>
