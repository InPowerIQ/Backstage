<%@ Page Language="VB" AutoEventWireup="false" CodeFile="PostingProductionReport.aspx.vb"
    Inherits="PM_PostingProductionReport" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="fmPostingProductionReport" runat="server">
    <telerik:RadAjaxLoadingPanel ID="ralpPostingProductionReport" runat="server">
    </telerik:RadAjaxLoadingPanel>
    <telerik:RadScriptManager ID="rsbARPostingProductionReport" runat="server" EnablePageMethods="true">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
            </asp:ScriptReference>
        </Scripts>
    </telerik:RadScriptManager>
    <telerik:RadScriptBlock ID="rsbPostingProductionReport" runat="server">
        <script type="text/javascript" language="javascript">
            var rdtpResolvedFrom;
            var rdtpResolvedUpto;
            var rblTimeZoneSelect;
            var paramList;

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

            function RestrictEnterKey(sender, args) {
                if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13)) {
                    args.set_cancel(true);
                }
            }

            function validate(sender, args) {
                if ($find("<%= rdtpResolvedUpto.ClientID%>").get_selectedDate() != null) {
                    rdtpResolvedFrom = new Date($find("<%= rdtpResolvedFrom.ClientID%>").get_selectedDate());
                    rdtpResolvedUpto = new Date($find("<%= rdtpResolvedUpto.ClientID%>").get_selectedDate());
                    if (rdtpResolvedFrom > rdtpResolvedUpto)
                        args.IsValid = false;
                    else
                        args.isvalid = true;
                }
            }

            function rbPrint_OnClientClicking(sender, args) {
                if (!Page_ClientValidate("VgDashBoard")) {
                    args.set_cancel(true);
                    return false;
                }
                else {
                    $find("<%= ralpPostingProductionReport.ClientID%>").show("<%= tblPostingProductionReport.ClientID%>");
                    rdtpResolvedFrom = $find("<%= rdtpResolvedFrom.ClientID%>").get_selectedDate().format("MM-dd-yyyy hh:mm tt ");
                    rdtpResolvedUpto = $find("<%= rdtpResolvedUpto.ClientID%>").get_selectedDate().format("MM-dd-yyyy hh:mm tt ");

                    if (document.getElementById("<%= rblTimeZoneSelect.ClientID %>").getElementsByTagName("input")[0].checked == true)
                        rblTimeZoneSelect = "ASIA/CALCUTTA";
                    else
                        rblTimeZoneSelect = "US/CENTRAL";

                    paramList = "+P_FROM_DATE=" + rdtpResolvedFrom + "+P_TO_DATE=" + rdtpResolvedUpto + "+P_TIME_ZONE=" + rblTimeZoneSelect;
                    PageMethods.RunPostingProductionReport(paramList, RunTelerikReportWithButtonOffSuccess, RunTelerikReportWithButtonOffFailure);
                    args.set_cancel(true);
                }
            }

            function RunTelerikReportWithButtonOffSuccess(retVal) {
                if (retVal.split("|")[0] == "SUCCESS") {
                    document.getElementById("<%= hfFileName.ClientID %>").value = retVal.split("|")[1];
                    $find("<%= rbFile.ClientID %>").click();
                }
                else {
                    alert(retVal.split("|")[0]);
                }
                $find("<%= ralpPostingProductionReport.ClientID%>").hide("<%= tblPostingProductionReport.ClientID%>");
            }

            function RunTelerikReportWithButtonOffFailure(retVal) {
                $find("<%= ralpPostingProductionReport.ClientID%>").hide("<%= tblPostingProductionReport.ClientID%>");
                alert(retVal.get_message());
            }
        </script>
    </telerik:RadScriptBlock>
    <div>
        <table id="tblPostingProductionReport" runat="server">
            <tr>
                <td valign="top">
                    <asp:Label ID="lblHdrARDate" runat="server" Text="Posted On From : "></asp:Label>
                </td>
                <td valign="top" align="left">
                    <telerik:RadDateTimePicker ID="rdtpResolvedFrom" runat="server" Width="205px" MinDate="1800-01-01"
                        MaxDate="3000-01-01">
                        <DateInput ID="diResolvedFrom" runat="server" DisplayDateFormat="MM-dd-yyyy hh:mm:ss tt"
                            DataFormat="MM-dd-yyyy hh:mm:ss tt" ClientEvents-OnKeyPress="RestrictEnterKey"
                            ValidationGroup="VgDashBoard">
                        </DateInput>
                    </telerik:RadDateTimePicker>
                    <asp:Label ID="lblManResolvedFrom" runat="server" Text="*" ForeColor="Red"></asp:Label>
                    <asp:RequiredFieldValidator ID="rfvResolvedFrom" runat="server" ErrorMessage="<br/>Please select Posted From Date"
                        ForeColor="Red" ControlToValidate="rdtpResolvedFrom" ValidationGroup="VgDashBoard"
                        Display="Dynamic"></asp:RequiredFieldValidator>
                </td>
                <td valign="top">
                    <asp:Label ID="lblResolvedOnUpto" runat="server" Text="Posted On Upto: "></asp:Label>
                </td>
                <td valign="top">
                    <telerik:RadDateTimePicker ID="rdtpResolvedUpto" runat="server" Width="205px" MinDate="1800-01-01"
                        MaxDate="3000-01-01">
                        <DateInput ID="diResolvedUpto" runat="server" DisplayDateFormat="MM-dd-yyyy hh:mm:ss tt"
                            DataFormat="MM-dd-yyyy hh:mm:ss tt" ClientEvents-OnKeyPress="RestrictEnterKey"
                            TabIndex="2" ValidationGroup="VgDashBoard">
                        </DateInput>
                    </telerik:RadDateTimePicker>
                    <asp:Label ID="lblResolvedUpto" runat="server" Text="*" ForeColor="Red"></asp:Label>
                    <asp:RequiredFieldValidator ID="rfvResolvedUpto" runat="server" ErrorMessage="<br/>Please select Posted Upto Date"
                        ForeColor="Red" ControlToValidate="rdtpResolvedUpto" ValidationGroup="VgDashBoard"
                        Display="Dynamic"></asp:RequiredFieldValidator>
                    <asp:CustomValidator ID="cvFromUptoDate" runat="server" ControlToValidate="rdtpResolvedUpto"
                        Display="Dynamic" ValidateEmptyText="true" ErrorMessage="<br/>Posted On Upto should be later than Posted On From"
                        ValidationGroup="VgDashBoard" Font-Size="8pt" Font-Names="Verdana" ForeColor="Red"
                        ClientValidationFunction="validate"></asp:CustomValidator>
                </td>
            </tr>
            <tr align="left">
                <td>
                    <asp:Label ID="lblReport" runat="server" Text="Report Time Zone"></asp:Label>
                </td>
                <td style="font-size: 13px; font-family: Segoe UI; font-style: normal;">
                    <asp:RadioButtonList ID="rblTimeZoneSelect" runat="server" AutoPostBack="false" RepeatDirection="Horizontal">
                        <asp:ListItem Value="ASIA/CALCUTTA" Selected="True">India</asp:ListItem>
                        <asp:ListItem Value="US/CENTRAL">Dallas</asp:ListItem>
                    </asp:RadioButtonList>
                </td>
                <td valign="top" align="left">
                    <telerik:RadButton ID="rbPrint" runat="server" Text="Print" ValidationGroup="VgDashBoard"
                        OnClientClicking="rbPrint_OnClientClicking" AutoPostBack="false">
                    </telerik:RadButton>
                    <asp:HiddenField ID="hfFileName" runat="server" />
                    <telerik:RadButton ID="rbFile" runat="server" Style="display: none;">
                    </telerik:RadButton>
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
