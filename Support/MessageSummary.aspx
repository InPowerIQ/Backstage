<%@ Page Language="VB" AutoEventWireup="false" CodeFile="MessageSummary.aspx.vb" Inherits="ReportsMenu_MessageSummary" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmMessageSummary" runat="server">
        <telerik:RadAjaxLoadingPanel ID="ralpMessageSummary" runat="server" />
        <div>
            <telerik:RadScriptManager ID="rsmMessageSummary" runat="server" EnablePageMethods="true">
                <Scripts>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js" />
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js" />
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js" />
                </Scripts>
            </telerik:RadScriptManager>
            <telerik:RadScriptBlock ID="rsbMessageSummary" runat="server">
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
                    function RestrictEnterKey(sender, args) {
                        if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13)) {
                            args.set_cancel(true);
                        }
                    }

                    function CalculateMonthPeriod_Success(result) {
                        if (result[0] != "SUCCESS") {
                            alert(result[0]);
                            $find('<%= ralpMessageSummary.ClientID %>').hide('<%= tblMessageSummary.ClientID %>');
                        }
                        else {
                            if (result[1] > 12) {
                                alert("From and To Date should not exceed one year");
                                $find('<%= ralpMessageSummary.ClientID %>').hide('<%= tblMessageSummary.ClientID %>');
                                $find("<%= rdpSummaryToDate.ClientID %>").get_dateInput().focus();
                                return false;
                            }
                            var fromdate = $find("<%= rdpSummaryFromDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                            var todate = $find("<%= rdpSummaryToDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                            var param = "+P_FROM_DATE=" + fromdate + "+P_TO_DATE=" + todate;
                            PageMethods.RunMessageSummary(param, function GetReportSuccess(retVal) {
                                if (retVal.split("|")[0] == "SUCCESS") {
                                    document.getElementById("<%= hfReportName.ClientID %>").value = retVal.split("|")[1];
                                    $find("<%= rbFile.ClientID %>").click();
                                }
                                else {
                                    alert(retVal.split("|")[0]);
                                    return false;
                                }
                                $find('<%= ralpMessageSummary.ClientID %>').hide('<%= tblMessageSummary.ClientID %>');
                            }, function GetReportFailure(retVal) {
                                $find('<%= ralpMessageSummary.ClientID %>').hide('<%= tblMessageSummary.ClientID %>');
                                    alert(retVal.get_message());
                                });
                        }
                        return false;
                        $find('<%= ralpMessageSummary.ClientID %>').hide('<%= tblMessageSummary.ClientID %>');
                    }

                    function CalulateMonthPeriod_Failure(result) {
                        $find('<%= ralpMessageSummary.ClientID %>').hide('<%= tblMessageSummary.ClientID %>');
                        alert(result.get_message());
                    }

                    function rbMessageSummaryPrint_OnClientClicking(sender, args) {
                        var from_date = $find("<%= rdpSummaryFromDate.ClientID %>").get_selectedDate();
                        var to_date = $find("<%= rdpSummaryToDate.ClientID %>").get_selectedDate();
                        if (!Page_ClientValidate("vgSummary")) {
                            args.set_cancel(true);
                            return false;
                        }
                        else {
                            if ( from_date != null && to_date != null) {                               
                                    $find("<%= ralpMessageSummary.ClientID %>").show("<%=tblMessageSummary.ClientID %>");                                   
                                    PageMethods.CalculatePeriod(from_date.format("dd-MMM-yyyy"), to_date.format("dd-MMM-yyyy"), CalculateMonthPeriod_Success, CalulateMonthPeriod_Failure);
                            }
                            return false;
                        }
                    }
                </script>
            </telerik:RadScriptBlock>
            <table id="tblMessageSummary" runat="server">
                <tr>
                    <td valign="top">
                        <asp:Label ID="lblSummaryFromDate" runat="server" Text="From Date :"></asp:Label>
                    </td>
                    <td valign="top" width="180px">
                        <telerik:RadDatePicker ID="rdpSummaryFromDate" runat="server" Width="100px">
                            <DateInput ID="diSummaryFromDate" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                                ClientEvents-OnKeyPress="RestrictEnterKey" TabIndex="1">
                            </DateInput>
                        </telerik:RadDatePicker>
                        <asp:Label ID="lblFromDate" runat="server" ForeColor="Red" Text="*"></asp:Label>
                        <asp:RequiredFieldValidator ID="rfvFromDate" runat="server" ControlToValidate="rdpSummaryFromDate"
                            Display="Dynamic" ValidationGroup="vgSummary" ErrorMessage="<br /> Please enter From Date"
                            ForeColor="Red"></asp:RequiredFieldValidator>
                    </td>
                    <td valign="top">
                        <asp:Label ID="lblSummaryToDate" runat="server" Text="To Date :"></asp:Label>
                    </td>
                    <td valign="top">
                        <telerik:RadDatePicker ID="rdpSummaryToDate" runat="server" Width="100px">
                            <DateInput ID="diSummaryToDate" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                                ClientEvents-OnKeyPress="RestrictEnterKey" TabIndex="2">
                            </DateInput>
                        </telerik:RadDatePicker>
                        <asp:Label ID="lblTodate" runat="server" ForeColor="Red" Text="*"></asp:Label>
                        <asp:RequiredFieldValidator ID="rfvToDate" runat="server" ControlToValidate="rdpSummaryToDate"
                            Display="Dynamic" ValidationGroup="vgSummary" ErrorMessage="<br /> Please enter To Date"
                            ForeColor="Red"></asp:RequiredFieldValidator>
                        <asp:CompareValidator ID="cvToDate" runat="server" ControlToValidate="rdpSummaryToDate"
                            Display="Dynamic" ForeColor="Red" Operator="GreaterThanEqual" ControlToCompare="rdpSummaryFromDate"
                            ValidationGroup="vgSummary" ErrorMessage="<br/>Please check the Date Range"></asp:CompareValidator>
                    </td>
                </tr>
                <tr>
                    <td valign="top" align="center" colspan="4" style="padding-top: 10px;">
                        <telerik:RadButton ID="rbMessageSummaryPrint" runat="server" Text="Print" OnClientClicking="rbMessageSummaryPrint_OnClientClicking"
                            ValidationGroup="vgSummary" AutoPostBack="false" TabIndex="3">
                        </telerik:RadButton>
                        <telerik:RadButton ID="rbFile" runat="server" Style="display: none;">
                        </telerik:RadButton>
                        <asp:HiddenField ID="hfReportName" runat="server" />
                    </td>
                </tr>
            </table>
        </div>
    </form>
</body>
</html>
