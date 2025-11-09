<%@ Page Language="VB" AutoEventWireup="false" CodeFile="CommissionRevenuebyCarrier.aspx.vb"
    Inherits="Commission_CommissionRevenuebyCarrier" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head id="Head1" runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="form1" runat="server">
    <telerik:RadScriptManager ID="rsmCommRevenueGroup" runat="server" EnablePageMethods="true">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
            </asp:ScriptReference>
        </Scripts>
    </telerik:RadScriptManager>
    <telerik:RadAjaxLoadingPanel ID="ralpCommRevenueGroup" runat="server">
    </telerik:RadAjaxLoadingPanel>
    <telerik:RadAjaxManager ID="ramCommRevenueGroup" runat="server">
        <ClientEvents OnRequestStart="ramCommRevenueGroup_OnRequestStart" />
        <AjaxSettings>
            <telerik:AjaxSetting AjaxControlID="tblCommRevenueGroup">
                <UpdatedControls>
                    <telerik:AjaxUpdatedControl ControlID="tblCommRevenueGroup" LoadingPanelID="ralpCommRevenueGroup" />
                </UpdatedControls>
            </telerik:AjaxSetting>
        </AjaxSettings>
    </telerik:RadAjaxManager>
    <telerik:RadScriptBlock ID="rsbCommRevenueGroup" runat="server">
        <script type="text/javascript">
            function pageLoad() {
                $(document).ready(function () { $("input").attr("autocomplete", "off"); });

            }

            function ramCommRevenueGroup_OnRequestStart(sender, args) {
                if (args.get_eventTarget().indexOf("rbExportToExcel") >= 0) {
                    args.set_enableAjax(false);
                }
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

            function RestrictEnterKey(sender, args) {
                if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13)) {
                    args.set_cancel(true);
                }
            }

            //Added Loading Panel by Poorna.K (10-20-2016)
            function rbExportToExcel_OnClientClicked(sender, args) {
                if ($find("<%= rdpPeriodFrom.ClientID %>").get_selectedDate() != null && $find("<%= rdpPeriodTo.ClientID %>").get_selectedDate() != null) {
                    $find("<%= ralpCommRevenueGroup.ClientID%>").show("<%= tblCommRevenueGroup.ClientID%>");
                    var PeriodFrom = $find("<%= rdpPeriodFrom.ClientID %>").get_selectedDate();
                    var PeriodTo = $find("<%= rdpPeriodTo.ClientID %>").get_selectedDate();
                    var param = "+P_FROM_DATE=" + PeriodFrom.format("MM-dd-yyyy") + "+P_TO_DATE=" + PeriodTo.format("MM-dd-yyyy");
                    var ExcelName = new Date();
                    ExcelName = ExcelName.format('MMddHmmss');
                    // wsBackStage.RunTelerikReportWithButtonOff("CommRevByCarrier", param, "CommRevByCarrier_" + ExcelName, "xls", RunReportSuccess, RunReportFailure);
                    PageMethods.RunCommissionRevenuebyCarrierReport(param , RunReportSuccess, RunReportFailure);    
            
                }
            }

            
            function RunReportSuccess(retval) {
                if (retval.split("|")[0] == "SUCCESS") {
                    document.getElementById("<%= hfParam.ClientID %>").value = retval.split("|")[1];
                    $find("<%=rbFile.ClientID %>").click();
                }
                else {
                    alert(retval.split("|")[0]);
                }
                $find("<%= ralpCommRevenueGroup.ClientID%>").hide("<%= tblCommRevenueGroup.ClientID%>");
            }

            function RunReportFailure(retval) {
                $find("<%= ralpCommRevenueGroup.ClientID%>").hide("<%= tblCommRevenueGroup.ClientID%>");
                alert(retval.get_message());
            }
            
        </script>
    </telerik:RadScriptBlock>
    <table id="tblCommRevenueGroup" runat="server">
        <tr>
            <td valign="top">
                <asp:Label ID="lblPeriodfrom" runat="server" Text="Period From"></asp:Label>
            </td>
            <td valign="top">
                <telerik:RadDatePicker ID="rdpPeriodFrom" runat="server" Width="100px">
                    <DateInput ID="diFromDate" runat="server" DateFormat="MM-dd-yyyy" ClientEvents-OnKeyPress="RestrictEnterKey"
                        TabIndex="1">
                    </DateInput>
                </telerik:RadDatePicker>
                <asp:Label ID="lblrfvPeriodFrom" runat="server" Text="*" ForeColor="Red"></asp:Label>
            </td>
            <td valign="top">
                <asp:Label ID="lblPeriodTo" runat="server" Text="Period To"></asp:Label>
                <telerik:RadDatePicker ID="rdpPeriodTo" runat="server" Width="100px">
                    <DateInput ID="diToDate" runat="server" DateFormat="MM-dd-yyyy" ClientEvents-OnKeyPress="RestrictEnterKey"
                        TabIndex="2">
                    </DateInput>
                </telerik:RadDatePicker>
                <asp:Label ID="lblrfvPeriodTo" runat="server" Text="*" ForeColor="Red"></asp:Label>
            </td>
        </tr>
        <tr style="height: 10px">
            <td colspan="2" align="right">
                <asp:RequiredFieldValidator ID="rfvPeriodFrom" runat="server" ErrorMessage="Please select Period From"
                    Display="Dynamic" ControlToValidate="rdpPeriodFrom" ForeColor="Red" ValidationGroup="vgCommGroup"></asp:RequiredFieldValidator>
            </td>
            <td colspan="2" align="right">
                <asp:RequiredFieldValidator ID="rfvPeriodTo" runat="server" ErrorMessage="Please select Period To"
                    Display="Dynamic" ControlToValidate="rdpPeriodTo" ForeColor="Red" ValidationGroup="vgCommGroup"></asp:RequiredFieldValidator>
                <asp:CompareValidator ID="cmpareTodate" runat="server" ControlToCompare="rdpPeriodFrom"
                    ValidationGroup="vgCommGroup" ErrorMessage="To Date on or after the From date."
                    ForeColor="Red" ControlToValidate="rdpPeriodTo" Operator="GreaterThanEqual" Display="Dynamic"></asp:CompareValidator>
            </td>
        </tr>
        <tr>
            <td align="center" colspan="3">
                <telerik:RadButton ID="rbExportToExcel" runat="server" Text="Generate Excel" TabIndex="3"
                    ToolTip="Enter value for Generate Excel" AutoPostBack="false" OnClientClicked="rbExportToExcel_OnClientClicked"
                    ValidationGroup="vgCommGroup">
                </telerik:RadButton>
                <asp:HiddenField ID="hfParam" runat="server" Value="" />
            </td>
        </tr>
    </table>
    <telerik:RadButton ID="rbFile" runat="server" Style="display: none;">
    </telerik:RadButton>
    </form>
</body>
</html>
