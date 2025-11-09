<%@ Page Language="VB" AutoEventWireup="false" CodeFile="AddressChange.aspx.vb" Inherits="ReportsMenu_AddressChange" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmAddressChange" runat="server">
    <telerik:RadAjaxLoadingPanel ID="ralpAddressChangeReport" runat="server" BackgroundPosition="Center"
        IsSticky="false" />
    <telerik:RadScriptManager ID="rsmAddressChange" runat="server" EnablePageMethods="true">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
            </asp:ScriptReference>
        </Scripts>
    </telerik:RadScriptManager>
    <telerik:RadScriptBlock ID="rsAddressChange" runat="server">
        <script type="text/javascript" language="javascript">
            var alertFlag = "YES";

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

            $(document).ready(function () { $("input").attr("autocomplete", "off"); });


            function RestrictEnterKey(sender, args) {
                if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13)) {
                    args.set_cancel(true);
                }
            }

            function PreventBackSpaceTemp(sender, e) {
                if (sender.readOnly) {
                    var evt = e || window.event;
                    if (evt) {
                        var keyCode = evt.charCode || evt.keyCode;
                        if (keyCode === 8) {
                            if (evt.preventDefault) {
                                evt.preventDefault();
                            } else {
                                evt.returnValue = false;
                            }
                        }
                    }
                }
            }

            function rbPDFFormat_OnClientClicking(sender, args) {
                if (!Page_ClientValidate("valAddressChange")) {
                    args.set_cancel(true);
                }
                else {
                    $find("<%= ralpAddressChangeReport.ClientID %>").show("<%=tblAddressChangeReport.ClientID %>");
                    var fromdate = $find("<%=rdpFromDate.ClientID%>").get_selectedDate().format("MM-dd-yyyy");
                    var todate = $find("<%=rdpToDate.ClientId %>").get_selectedDate().format("MM-dd-yyyy");
                    var paramlist = "+P_FROM_DATE=" + fromdate + "+P_TO_DATE=" + todate;
                    PageMethods.RunAddressChangeReport(paramlist, "AddressChangeReport", "PDF", RunReportSuccess, RunReportFailure);
                }
            }

            function rbXLSFormat_OnClientClicking(sender, args) {
                if (!Page_ClientValidate("valAddressChange")) {
                    args.set_cancel(true);
                }
                else {
                    $find("<%= ralpAddressChangeReport.ClientID %>").show("<%=tblAddressChangeReport.ClientID %>");
                    var fromdate = $find("<%=rdpFromDate.ClientID%>").get_selectedDate().format("MM-dd-yyyy");
                    var todate = $find("<%=rdpToDate.ClientId %>").get_selectedDate().format("MM-dd-yyyy");
                    var paramlist = "+P_FROM_DATE=" + fromdate + "+P_TO_DATE=" + todate;
                    PageMethods.RunAddressChangeReport(paramlist, "AddressChangeReportXLS", "xlsx", RunReportSuccess, RunReportFailure);
                }
            }

            function RunReportSuccess(retVal) {
                if (retVal.split("|")[0] == "SUCCESS") {
                    document.getElementById("<%= hfParam.ClientID %>").value = retVal.split("|")[1];
                    $find("<%=rbFile.ClientID %>").click();
                }
                else {
                    alert(retVal.split("|")[1]);
                    return false;
                }
                $find('<%= ralpAddressChangeReport.ClientID %>').hide('<%= tblAddressChangeReport.ClientID %>');
            }

            function RunReportFailure(retVal) {
                $find('<%= ralpAddressChangeReport.ClientID %>').hide('<%= tblAddressChangeReport.ClientID %>');
                alert(retVal.get_message());
            }
        </script>
    </telerik:RadScriptBlock>
    <div>
        <table id="tblAddressChangeReport" runat="server">
            <tr>
                <td align="left" width="80px" valign="top">
                    <asp:Label ID="lblFromDate" runat="server" Text="From date"></asp:Label>
                </td>
                <td align="left" width="140px" valign="top">
                    <telerik:RadDatePicker ID="rdpFromdate" runat="server" Width="110px" MinDate="01-01-1800"
                        MaxDate="01-01-3000">
                        <DateInput ID="diFromdate" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                            ClientEvents-OnKeyPress="RestrictEnterKey" TabIndex="1">
                        </DateInput>
                    </telerik:RadDatePicker>
                    <asp:Label ID="lblManFromDate" runat="server" SkinID="NoBold" ForeColor="Red" Text="*"></asp:Label>
                    <asp:RequiredFieldValidator ID="rfvFromdate" runat="server" ErrorMessage="<br/>Please enter from date"
                        ForeColor="Red" ControlToValidate="rdpFromdate" Display="Dynamic" ValidationGroup="valAddressChange"
                        Font-Bold="false" Font-Size="8pt" Font-Names="Verdana">
                    </asp:RequiredFieldValidator>
                </td>
                <td align="left" width="60px" valign="top">
                    <asp:Label ID="lblToDate" runat="server" Text="To date"></asp:Label>
                </td>
                <td align="left" valign="top">
                    <telerik:RadDatePicker ID="rdpToDate" runat="server" Width="110px" MinDate="01-01-1800"
                        MaxDate="01-01-3000">
                        <DateInput ID="diTodate" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                            ClientEvents-OnKeyPress="RestrictEnterKey" TabIndex="2">
                        </DateInput>
                    </telerik:RadDatePicker>
                    <asp:Label ID="lblreqToDate" runat="server" SkinID="NoBold" ForeColor="Red" Text="*"></asp:Label>
                    <asp:RequiredFieldValidator ID="rfvToDate" runat="server" ErrorMessage="<br/>Please enter to date"
                        ForeColor="Red" ControlToValidate="rdpToDate" Display="Dynamic" ValidationGroup="valAddressChange"
                        Font-Bold="false" Font-Size="8pt" Font-Names="Verdana">
                    </asp:RequiredFieldValidator>
                    <asp:CompareValidator ID="CVDate" runat="server" Type="Date" ControlToValidate="rdpToDate"
                        ValidationGroup="valAddressChange" ControlToCompare="rdpFromdate" Operator="GreaterThanEqual"
                        ErrorMessage="<br/>Please Check the Date Range" Display="Dynamic" Font-Bold="false"
                        ForeColor="Red">             
                    </asp:CompareValidator>
                </td>
                <td>
                </td>
                <td height="30px" valign="top">
                    <telerik:RadButton ID="rbXLSFormat" runat="server" TabIndex="4" Text="XLS Format"
                        OnClientClicking="rbXLSFormat_OnClientClicking" ValidationGroup="valAddressChange"
                        AutoPostBack="false">
                    </telerik:RadButton>
                </td>
                <td height="30px" valign="top">
                    <telerik:RadButton ID="rbPDFFormat" runat="server" TabIndex="5" Text="PDF Format"
                        AutoPostBack="false" OnClientClicking="rbPDFFormat_OnClientClicking" ValidationGroup="valAddressChange">
                    </telerik:RadButton>
                    <asp:HiddenField ID="hfParam" runat="server" />
                    <telerik:RadButton ID="rbFile" runat="server" Style="display: none;">
                    </telerik:RadButton>
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
