<%@ Page Language="VB" AutoEventWireup="false" CodeFile="FundAllocateReceipts.aspx.vb"
    Inherits="Commission_FundAllocateReceipts" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="formAllocationRec" runat="server">
    <telerik:RadScriptManager ID="rsmFundAllocReceipts" runat="server">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
            </asp:ScriptReference>
        </Scripts>
    </telerik:RadScriptManager>
    <telerik:RadAjaxLoadingPanel ID="ralpFundAllocation" runat="server">
    </telerik:RadAjaxLoadingPanel>
    <telerik:RadAjaxManager ID="ramFundAllocation" runat="server">
        <AjaxSettings>
            <telerik:AjaxSetting AjaxControlID="tblFundAllocation">
                <UpdatedControls>
                    <telerik:AjaxUpdatedControl ControlID="tblFundAllocation" LoadingPanelID="ralpFundAllocation" />
                </UpdatedControls>
            </telerik:AjaxSetting>
        </AjaxSettings>
    </telerik:RadAjaxManager>
    <div>
        <telerik:RadScriptBlock ID="rsbInvoiceReceipts" runat="server">
            <script type="text/javascript">

                var year;
                var month;
                var date = 01;
                var today = month + "/" + date + "/" + year;

                var YearCount = true;
                function rntbYear_OnBlur(sender, args) {
                    var valA = sender._value;
                    var count = sender._text.length;
                    if (count == 0)
                        return false;
                    if (count < 4) {
                        alert("Please enter valid Year.");
                        YearCount = false;
                        sender.focus();
                        return false;
                    }
                }

                function rntbYear_OnValueChanged(sender, args) {
                    var valA = sender._value;
                    var count = sender._text.length;
                    if (count == 0)
                        return false;
                    if (count < 4) {
                        YearCount = false;
                        sender.focus();
                        return false;
                    }

                }

                function rbAllocate_OnClientClicking(sender, args) {
                    document.getElementById("<%= hfAllocate.ClientID %>").value = "Yes";
                }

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

            </script>
        </telerik:RadScriptBlock>
        <table id="tblFundAllocation" runat="server">
            <tr>
                <td valign="top">
                    <asp:Label ID="lblmonth" runat="server" Text="Month"></asp:Label>
                </td>
                <td valign="top">
                    <telerik:RadComboBox ID="rcbMonth" MaxLength="10" TabIndex="1" runat="server" Width="80px" >
                        <Items>
                            <telerik:RadComboBoxItem runat="server" Text="JAN" Value="JAN" />
                            <telerik:RadComboBoxItem runat="server" Text="FEB" Value="FEB" />
                            <telerik:RadComboBoxItem runat="server" Text="MAR" Value="MAR" />
                            <telerik:RadComboBoxItem runat="server" Text="APR" Value="APR" />
                            <telerik:RadComboBoxItem runat="server" Text="MAY" Value="MAY" />
                            <telerik:RadComboBoxItem runat="server" Text="JUN" Value="JUN" />
                            <telerik:RadComboBoxItem runat="server" Text="JUL" Value="JUL" />
                            <telerik:RadComboBoxItem runat="server" Text="AUG" Value="AUG" />
                            <telerik:RadComboBoxItem runat="server" Text="SEP" Value="SEP" />
                            <telerik:RadComboBoxItem runat="server" Text="OCT" Value="OCT" />
                            <telerik:RadComboBoxItem runat="server" Text="NOV" Value="NOV" />
                            <telerik:RadComboBoxItem runat="server" Text="DEC" Value="DEC" />
                        </Items>
                    </telerik:RadComboBox>
                </td>
                <td width="30px">
                </td>
                <td valign="top">
                    <asp:Label ID="lblYear" runat="server" Text="Year(YYYY)"></asp:Label>
                </td>
                <td valign="top">
                    <telerik:RadNumericTextBox ID="rntbYear" runat="server" Width="100px" Wrap="false" TabIndex="2"
                        ClientEvents-OnBlur="rntbYear_OnBlur" ClientEvents-OnValueChanged="rntbYear_OnValueChanged"
                        NumberFormat-GroupSeparator="" NumberFormat-DecimalDigits="0" MaxLength="4">
                    </telerik:RadNumericTextBox>
                    <asp:Label ID="lblDescStar" runat="server" Text="*" ForeColor="Red"></asp:Label>
                    <br />
                    <asp:RequiredFieldValidator ID="rfvYear" runat="server" ControlToValidate="rntbYear"
                        Display="Dynamic" ErrorMessage="Please enter Year" ForeColor="Red"></asp:RequiredFieldValidator>
                </td>
                <td width="30px">
                </td>
                <td colspan="4" align="center" valign="top">
                    <telerik:RadButton ID="rbAllocate" runat="server" Text="Allocate" Wrap="false"  OnClientClicking="rbAllocate_OnClientClicking" TabIndex="3">
                    </telerik:RadButton>
                </td>
                <td>
                 <asp:HiddenField ID="hfAllocate" runat="server" />
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
