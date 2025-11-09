<%@ Page Language="VB" AutoEventWireup="false" CodeFile="CommissionDetailsbyPeriod.aspx.vb" Inherits="Commission_CommDetailsbyPeriod" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmCommDetailsbyPeriod" runat="server">
        <div id="dvCommDetailsbyPeriod">
            <telerik:RadScriptManager ID="rsmCommDetailsbyPeriod" runat="server" EnablePageMethods="true" AsyncPostBackTimeout="9000">
                <Scripts>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js"></asp:ScriptReference>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js"></asp:ScriptReference>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js"></asp:ScriptReference>
                </Scripts>
            </telerik:RadScriptManager>
            <telerik:RadAjaxLoadingPanel ID="ralpCommDetailsbyPeriod" runat="server">
            </telerik:RadAjaxLoadingPanel>
            <telerik:RadAjaxManager ID="ramCommDetailsbyPeriod" runat="server">
                <AjaxSettings>
                    <telerik:AjaxSetting AjaxControlID="tblCommDetailsbyPeriod">
                        <UpdatedControls>
                            <telerik:AjaxUpdatedControl ControlID="tblCommDetailsbyPeriod" LoadingPanelID="ralpCommDetailsbyPeriod" />
                        </UpdatedControls>
                    </telerik:AjaxSetting>
                </AjaxSettings>
            </telerik:RadAjaxManager>
            <telerik:RadScriptBlock ID="rsbCommDetailsbyPeriod" runat="server">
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

                    function rbExportToExcel_OnClientClicking(sender, args) {
                        if (!Page_ClientValidate("ValCommByPeriod")) {
                            args.set_cancel(true);
                            return false;
                        }
                        $find('<%= ralpCommDetailsbyPeriod.ClientID %>').show('<%= tblCommDetailsbyPeriod.ClientID %>');
                        PageMethods.CommDetailsbyPeriodProcedure($find("<%= rdpPeriodFrom.ClientID %>").get_selectedDate().format("dd-MMM-yyyy"), $find("<%= rdpPeriodTo.ClientID %>").get_selectedDate().format("dd-MMM-yyyy"), CommDetailsbyPeriodSuccess, CommDetailsbyPeriodFailure);
                    }

                    function CommDetailsbyPeriodSuccess(returnMsg) {
                        if (returnMsg.split("|")[0] == "SUCCESS") {
                            document.getElementById("<%= hfReportName.ClientID %>").value = returnMsg.split("|")[1];
                            $find("<%= rbFileName.ClientID %>").click();
                        }
                        $find('<%= ralpCommDetailsbyPeriod.ClientID %>').hide('<%= tblCommDetailsbyPeriod.ClientID %>');
                    }

                    function CommDetailsbyPeriodFailure(returnMsg) {
                        $find('<%= ralpCommDetailsbyPeriod.ClientID %>').hide('<%= tblCommDetailsbyPeriod.ClientID %>');
                        alert(returnMsg.get_message());
                    }

                    function RestrictEnterKey(sender, args) {
                        if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13) || (args.get_keyCode == 8) || (args.get_keyCode == 46)) {
                            args.set_cancel(true);
                        }
                    }
                </script>
            </telerik:RadScriptBlock>
            <table id="tblCommDetailsbyPeriod" runat="server" cellspacing="0" cellpadding="3">
                <tr>
                    <td valign="middle">
                        <asp:Label ID="lblPeriodfrom" runat="server" Text="Period From"></asp:Label>
                    </td>
                    <td valign="middle">
                        <telerik:RadDatePicker ID="rdpPeriodFrom" runat="server" Width="110px" MinDate="01-01-1800" MaxDate="01-01-3000">
                            <DateInput ID="diFromDate" runat="server" DateFormat="MM-dd-yyyy" TabIndex="1" ClientEvents-OnKeyPress="RestrictEnterKey"></DateInput>
                        </telerik:RadDatePicker>
                        <asp:Label ID="lblrfvPeriodFrom" runat="server" Text="*" ForeColor="Red"></asp:Label>
                    </td>
                    <td valign="middle" style="padding-left: 20px">
                        <asp:Label ID="lblPeriodTo" runat="server" Text="Period To"></asp:Label>
                    </td>
                    <td valign="middle">
                        <telerik:RadDatePicker ID="rdpPeriodTo" runat="server" Width="110px" MinDate="01-01-1800" MaxDate="01-01-3000">
                            <DateInput ID="diToDate" runat="server" DateFormat="MM-dd-yyyy" TabIndex="2" ClientEvents-OnKeyPress="RestrictEnterKey"></DateInput>
                        </telerik:RadDatePicker>
                        <asp:Label ID="lblrfvPeriodTo" runat="server" Text="*" ForeColor="Red"></asp:Label>
                    </td>
                </tr>
                <tr>
                    <td></td>
                    <td valign="top">
                        <asp:RequiredFieldValidator ID="rfvPeriodFrom" runat="server" ControlToValidate="rdpPeriodFrom"
                            Display="Dynamic" ForeColor="Red" ValidationGroup="ValCommByPeriod" ErrorMessage="Please Enter Period From"></asp:RequiredFieldValidator>
                    </td>
                    <td></td>
                    <td valign="top">
                        <asp:RequiredFieldValidator ID="rfvPeriodTo" runat="server" ControlToValidate="rdpPeriodTo"
                            Display="Dynamic" ForeColor="Red" ValidationGroup="ValCommByPeriod" ErrorMessage="Please Enter Period To"></asp:RequiredFieldValidator>
                        <asp:CompareValidator ID="compareTodate" runat="server" ControlToCompare="rdpPeriodFrom"
                            ErrorMessage="Period To should be greater than or equal to Period From."
                            ForeColor="Red" ControlToValidate="rdpPeriodTo" Operator="GreaterThanEqual" Display="Dynamic" ValidationGroup="ValCommByPeriod"></asp:CompareValidator>
                    </td>
                </tr>
                <tr>
                    <td align="right" colspan="3" style="padding-top: 13px;">
                        <telerik:RadButton ID="rbExportToExcel" runat="server" Text="Export to Excel" AutoPostBack="false" TabIndex="3" OnClientClicking="rbExportToExcel_OnClientClicking"
                            ValidationGroup="ValCommByPeriod">
                        </telerik:RadButton>
                    </td>
                </tr>
            </table>
            <telerik:RadButton ID="rbFileName" runat="server" Style="display: none;">
            </telerik:RadButton>
            <asp:HiddenField ID="hfReportName" runat="server" />
        </div>
    </form>
</body>
</html>

