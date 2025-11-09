<%@ Page Language="VB" AutoEventWireup="false" CodeFile="IHCPPOFeeReport.aspx.vb"
    Inherits="ReportsMenu_IHCPPOFeeReport" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmIHCPPOFeeReport" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmIHCPPOFeeReport" runat="server" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js" />
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js" />
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js" />
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxManager ID="ramIHCPPOFeeReport" runat="server">
        </telerik:RadAjaxManager>
        <telerik:RadAjaxLoadingPanel ID="ralpIHCPPOFeeReport" runat="server" BackgroundPosition="Center"
            IsSticky="false">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadScriptBlock ID="rsbIHCPPOFeeReport" runat="server">
            <script type="text/javascript">
                function pageLoad() {
                    $(document).ready(function () { $("input").attr("autocomplete", "off"); });
                }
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

                function RestrictEnterKey(sender, args) {
                    if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13)) {
                        args.set_cancel(true);
                    }
                }

                function rbIHCPPOPrint_OnClientClicked(sender, args) {
                    if ($find("<%= rdpIHCPPOFeeReport.ClientID %>").get_selectedDate() != null) {
                        $find("<%= ralpIHCPPOFeeReport.ClientID%>").show("<%= tblIHCPPOFeeReport.ClientID%>");
                        PageMethods.GetCount($find("<%= rdpIHCPPOFeeReport.ClientID %>").get_selectedDate().format("dd-MMM-yy"), GetAttSuccess, GetAlertFailure);
                    }
                }

                function GetAttSuccess(retval) {
                    if (retval[0] == "SUCCESS") {
                        if (retval[1] > "0") {
                            alert("There are some unapproved Bill/Memos for this Billing Date. Please contact Billing Department for more info");
                            return false;
                        }
                        else {
                            CallReport()
                        }
                    }

                }

                function GetAlertFailure(result) {
                    alert(result.get_message());
                    args.set_cancel(true);
                }

                function getRadWindow() {
                    var oWindow = null;
                    if (window.radWindow)
                        oWindow = window.radWindow;
                    else if (window.frameElement.radWindow)
                        oWindow = window.frameElement.radWindow;
                    return oWindow;
                }

                function CallReport() {
                    if ($find("<%= rdpIHCPPOFeeReport.ClientID %>").get_selectedDate() != null) {
                        parmValue = "+P_BILL_DATE=" + $find("<%= rdpIHCPPOFeeReport.ClientID %>").get_selectedDate().format("dd-MMM-yy");
                        var paramlist = "+P_BILL_DATE=" + $find("<%= rdpIHCPPOFeeReport.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                        if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                            var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                            var i;
                            for (i = 0; i < radioLength; i++) {
                                if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                    if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                        PageMethods.RunIhcPpoFeeReport(paramlist, RunReportSuccess, RunReportFailure);
                                        break;
                                    }
                                    else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                        wsBackStage.GetReportFileName("ihc_ppo_fee_report", "PDF", parmValue, RunReportSuccess, RunReportFailure);
                                        break;
                                    }
                                }
                            }
                        }
                        else {
                            if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                                wsBackStage.GetReportFileName("ihc_ppo_fee_report", "PDF", parmValue, RunReportSuccess, RunReportFailure);
                            }
                            else {
                                PageMethods.RunIhcPpoFeeReport(paramlist, RunReportSuccess, RunReportFailure);
                            }
                        }
                    }
                }

                function RunReportSuccess(retval) {
                    if (retval.split("|")[0] == "SUCCESS") {
                        document.getElementById("<%= hfParam.ClientID %>").value = retval.split("|")[1];
                        $find('<%=rbfile.ClientID %>').click();
                    }
                    else {
                        alert(retval.split("|")[0]);
                        return false;
                    }
                    $find("<%= ralpIHCPPOFeeReport.ClientID%>").hide("<%= tblIHCPPOFeeReport.ClientID%>");
                }

                function RunReportFailure(retval) {
                    $find("<%= ralpIHCPPOFeeReport.ClientID%>").hide("<%= tblIHCPPOFeeReport.ClientID%>");
                    alert(retval.get_message());
                }          


            </script>
        </telerik:RadScriptBlock>
        <table id="tblIHCPPOFeeReport" runat="server">
            <tr>
                <td valign="top" height="50px">
                    <asp:Label ID="lblIHCBillDate" runat="server" Text="Bill Date"></asp:Label>
                </td>
                <td valign="top">
                    <telerik:RadDatePicker ID="rdpIHCPPOFeeReport" runat="server" Width="100px">
                        <DateInput ID="diIHCPPOFeeReport" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                            ClientEvents-OnKeyPress="RestrictEnterKey" TabIndex="1">
                        </DateInput>
                    </telerik:RadDatePicker>
                    <asp:Label ID="lblManIHCPPOFeeReport" runat="server" Text="*" ForeColor="Red"></asp:Label>
                    <br />
                    <asp:RequiredFieldValidator ID="rfvIHCPPOFeeReport" runat="server" ControlToValidate="rdpIHCPPOFeeReport"
                        ErrorMessage="Please enter the Billing Date" ValidationGroup="vgrdpIHCPPOFeeReport"
                        ForeColor="Red"></asp:RequiredFieldValidator>
                </td>
                <td valign="top">
                    <telerik:RadButton ID="rbIHCPPOPrint" runat="server" Text="Print" ValidationGroup="vgrdpIHCPPOFeeReport"
                        ToolTip="Enter Value for Print" TabIndex="2" OnClientClicked="rbIHCPPOPrint_OnClientClicked" AutoPostBack="false">
                    </telerik:RadButton>
                    <asp:HiddenField ID="hfParam" runat="server" />
                    <telerik:RadButton ID="rbFile" runat="server" Style="display: none;">
                    </telerik:RadButton>
                    <asp:HiddenField ID="hfReportName" runat="server" Value="" />
                </td>
                <td>
                    <asp:HiddenField ID="hfDefaultToTrdx" runat="server" />
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
