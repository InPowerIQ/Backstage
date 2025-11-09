<%@ Page Language="VB" AutoEventWireup="false" CodeFile="IRSPrintsTINMerge.aspx.vb"
    Inherits="_1099_IRSPrintsTINMerge" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="fmIRSPrintsTINMerge" runat="server">
    <telerik:RadScriptManager ID="rsmIRSPrintsTINMerge" runat="server" EnablePageMethods="true">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
            </asp:ScriptReference>
        </Scripts>
    </telerik:RadScriptManager>
    <telerik:RadAjaxLoadingPanel ID="ralpTINMerge" runat="server">
    </telerik:RadAjaxLoadingPanel>
    <telerik:RadAjaxManager ID="ramIRSPrintsTINMerge" runat="server">
        <AjaxSettings>
            <telerik:AjaxSetting AjaxControlID="tblTINMerge">
                <UpdatedControls>
                    <telerik:AjaxUpdatedControl ControlID="tblTINMerge" LoadingPanelID="ralpTINMerge" />
                </UpdatedControls>
            </telerik:AjaxSetting>
        </AjaxSettings>
    </telerik:RadAjaxManager>
    <telerik:RadScriptBlock ID="rsbIRSPrintsTINMerge" runat="server">
        <script type="text/javascript" language="javascript">
            var valProgFlagWrongTIN = "N", valProgFlagCorrTIN = "N";
            $(document).ready(function () { $("input").attr("autocomplete", "off"); });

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

            function rntbYear_OnBlur(sender, args) {                
                var length = sender.get_value().toString().length;
                if (length != 4 && length != 0) {
                    alert("The year should be in the format 'YYYY'");
                    sender.focus();
                }
            }

            function rntbYear_OnValueCOnValueChanged(sender, args) {
                var year = sender.get_value();
                var length = sender.get_value().toString().length;
                if (length != 4 && length != 0) {
                    return false;
                }
                var old_payee_tin = $find("<%= rtbWrongTIN.ClientID %>").get_value();
                var new_payee_tin = $find("<%= rtbCorrectTIN.ClientID %>").get_value();
                if (year != "") {
                    if (old_payee_tin != "") {
                        valProgFlagWrongTIN = "Y"
                        PageMethods.ValidatePayeeTIN(old_payee_tin, year, ValidatePayeeTINOldSuccess, ValidatePayeeTINOldFailure);
                    }
                    if (new_payee_tin != "") {
                        valProgFlagCorrTIN = "Y";
                        PageMethods.ValidatePayeeTIN(new_payee_tin, year, ValidatePayeeTINNewSuccess, ValidatePayeeTINNewFailure);
                    }
                }
            }

            function rtbWrongTIN_OnValueChanged(sender, args) {
                valProgFlagWrongTIN = "Y";
                var old_payee_tin = sender.get_value();
                var irs_year = $find("<%= rntbYear.ClientID %>").get_value();
                if (old_payee_tin != "" && irs_year != "") {
                    PageMethods.ValidatePayeeTIN(old_payee_tin, irs_year, ValidatePayeeTINOldSuccess, ValidatePayeeTINOldFailure);
                }
            }

            function ValidatePayeeTINOldSuccess(result) {
                var old_payee_tin = $find("<%= rtbWrongTIN.ClientID %>");
                if (result != "SUCCESS") {
                    alert(result);
                    old_payee_tin.set_value("");
                    old_payee_tin.focus();
                }
                valProgFlagWrongTIN = "N";
            }

            function ValidatePayeeTINOldFailure(result) {
                var old_payee_tin = $find("<%= rtbWrongTIN.ClientID %>");
                alert(result.get_message());
                old_payee_tin.set_value("");
                old_payee_tin.focus();
                valProgFlagWrongTIN = "N";
            }

            function rtbCorrectTIN_OnValueChanged(sender, args) {
                var old_payee_tin = $find("<%= rtbWrongTIN.ClientID %>").get_value();
                var new_payee_tin = sender.get_value();
                if (old_payee_tin == new_payee_tin) {
                    alert("Payee TIN Numbers Old and New should be different.");
                    sender.set_value("");
                    sender.focus();
                    return false;
                }
                valProgFlagCorrTIN = "Y";                
                var irs_year = $find("<%= rntbYear.ClientID %>").get_value();
                if (new_payee_tin != "" && irs_year != "") {
                    PageMethods.ValidatePayeeTIN(new_payee_tin, irs_year, ValidatePayeeTINNewSuccess, ValidatePayeeTINNewFailure);
                }
            }

            function ValidatePayeeTINNewSuccess(result) {
                var new_payee_tin = $find("<%= rtbCorrectTIN.ClientID %>");
                if (result != "SUCCESS") {
                    alert(result);
                    new_payee_tin.set_value("");
                    new_payee_tin.focus();
                }
                 valProgFlagCorrTIN = "N";
            }

            function ValidatePayeeTINNewFailure(result) {
                var new_payee_tin = $find("<%= rtbCorrectTIN.ClientID %>");
                alert(result.get_message());
                new_payee_tin.set_value("");
                new_payee_tin.focus();
                valProgFlagCorrTIN = "N";
            }

            function rbMerge1099_OnClientClicking(sender, args) {
                if (valProgFlagWrongTIN == "Y" || valProgFlagCorrTIN == "Y") {
                    args.set_cancel(true);
                }
            }
        </script>
    </telerik:RadScriptBlock>
    <div>
        <table id="tblTINMerge" runat="server" style="table-layout: fixed; white-space: nowrap;">
            <tr>
                <td style="width: 50px;">
                    <asp:Label ID="lblYear" runat="server" Text="For Year"></asp:Label>
                </td>
                <td style="width: 85px;">
                    <telerik:RadNumericTextBox ID="rntbYear" runat="server" MaxLength="4" TabIndex="1"
                        Width="70px">
                        <ClientEvents OnValueChanged="rntbYear_OnValueCOnValueChanged" OnBlur="rntbYear_OnBlur" />
                        <NumberFormat DecimalDigits="0" GroupSeparator="" />
                    </telerik:RadNumericTextBox>
                    <asp:Label ID="lblYearMand" runat="server" Text="*" ForeColor="Red"></asp:Label>                    
                </td>
                <td style="width: 135px;">
                    <asp:Label ID="lblWrongTIN" runat="server" Text="Enter Wrong Payee TIN"></asp:Label>
                </td>
                <td style="width: 115px;">
                    <telerik:RadTextBox ID="rtbWrongTIN" runat="server" TabIndex="2" Width="100px" MaxLength="9">
                        <ClientEvents OnValueChanged="rtbWrongTIN_OnValueChanged"/>
                    </telerik:RadTextBox>
                    <asp:Label ID="lblWrongTINMand" runat="server" Text="*" ForeColor="Red"></asp:Label>                    
                </td>
                <td style="width: 138px;">
                    <asp:Label ID="lblCorrectTIN" runat="server" Text="Enter Correct Payee TIN"></asp:Label>
                </td>
                <td style="width: 85px;">
                    <telerik:RadTextBox ID="rtbCorrectTIN" runat="server" TabIndex="3" Width="100px" MaxLength="9">
                        <ClientEvents OnValueChanged="rtbCorrectTIN_OnValueChanged" />
                    </telerik:RadTextBox>
                    <asp:Label ID="lblCorrectTINMand" runat="server" Text="*" ForeColor="Red"></asp:Label>                    
                </td>
            </tr>
            <tr valign="top">                
                <td colspan="2"> 
                    <asp:RequiredFieldValidator ID="rfvYear" runat="server" ControlToValidate="rntbYear"
                        Display="Dynamic" ForeColor="Red" ValidationGroup="vgTINMerge">Please enter Year</asp:RequiredFieldValidator>
                </td>
                <td></td>
                <td>
                    <asp:RequiredFieldValidator ID="rfvWrongTIN" runat="server" ControlToValidate="rtbWrongTIN"
                        Display="Dynamic" ForeColor="Red" ValidationGroup="vgTINMerge">Please enter Wrong<br />Payee TIN</asp:RequiredFieldValidator>
                </td>
                <td></td>
                <td>
                    <asp:RequiredFieldValidator ID="rfvCorrectTIN" runat="server" ControlToValidate="rtbCorrectTIN"
                        Display="Dynamic" ForeColor="Red" ValidationGroup="vgTINMerge">Please enter Correct<br />Payee TIN</asp:RequiredFieldValidator>
                </td>
            </tr>
            <tr align="center">
                <td colspan="6">
                    <telerik:RadButton ID="rbMerge1099" runat="server" Text="Merge 1099s" TabIndex="4" OnClientClicking="rbMerge1099_OnClientClicking"
                        ValidationGroup="vgTINMerge">
                    </telerik:RadButton>
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
