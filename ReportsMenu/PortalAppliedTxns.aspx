<%@ Page Language="VB" AutoEventWireup="false" CodeFile="PortalAppliedTxns.aspx.vb"
    Inherits="ReportsMenu_PortalAppliedTxns" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmPortalAppliedTxns" runat="server">
    <telerik:RadAjaxLoadingPanel ID="ralpPortalAppTxn" runat="server" />
    <div>
        <telerik:RadScriptManager ID="rsmPortalAppliedTxns" runat="server" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js" />
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js" />
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js" />
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxManager ID="ramPortalAppliedTxns" runat="server">
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbPortalAppliedTxns" runat="server">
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

                function getRadWindow() {
                     //  Added by Anisha A on  08-Aug-19 for Rdf to Trdx conversion
                    var oWindow = null;
                    if (window.radWindow)
                        oWindow = window.radWindow;
                    else if (window.frameElement.radWindow)
                        oWindow = window.frameElement.radWindow;
                    return oWindow;
                 }

                function rbPortalAppliedPrint_OnClientClicked(sender, args) {
                     // Added by Anisha A on  08-Aug-19 for Rdf to Trdx conversion
                    if ($find("<%= rdpTxnAppliedDateFrom.ClientID %>").get_selectedDate() != null) {
                        if ($find("<%= rdpTxnAppliedDateTo.ClientID %>").get_selectedDate() != null) {
                            $find("<%= ralpPortalAppTxn.ClientID %>").show("<%=tblPortalAppliedTxns.ClientID %>");
                            var reportname = "";
                            var paralist = "";
                            var fromdate = $find("<%= rdpTxnAppliedDateFrom.ClientID %>").get_selectedDate().format("dd-MMM-yyyy HH:mm:ss");
                            var todate = $find("<%= rdpTxnAppliedDateTo.ClientID %>").get_selectedDate().format("dd-MMM-yyyy HH:mm:ss");
                            reportname = "ecs_portal_txns";
                            paralist = "+P_FROM_DATE=" + fromdate + "+P_TO_Date=" + todate;
                            if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                                var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                                var i;
                                for (i = 0; i < radioLength; i++) {
                                    if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                        if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                            PageMethods.PortalAppliedTxns(paralist, RunReportSuccess, RunReportFailure);
                                            break;
                                        }
                                        else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                            wsBackStage.GetReportFileName(reportname, "PDF", paralist, RunReportSuccess, RunReportFailure);
                                            break;
                                        }
                                    }
                                }

                            }
                            else {
                                if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                                    wsBackStage.GetReportFileName(reportname, "PDF", paralist, RunReportSuccess, RunReportFailure);
                                }
                                else {
                                    PageMethods.PortalAppliedTxns(paralist, RunReportSuccess, RunReportFailure);
                                }
                            }

                        }
                    }
                }

                function RunReportSuccess(retval) {
                    if (retval.split("|")[0] == "SUCCESS") {
                        document.getElementById("<%= hfParam.ClientID %>").value = retval.split("|")[1];
                        $find("<%=rbFile.ClientID %>").click();
                    }
                    else {
                        alert(retval.split("|")[1]);
                        return false;
                    }
                    $find('<%= ralpPortalAppTxn.ClientID %>').hide('<%= tblPortalAppliedTxns.ClientID %>');
                }

                function RunReportFailure(retval) {
                    $find('<%= ralpPortalAppTxn.ClientID %>').hide('<%= tblPortalAppliedTxns.ClientID %>');
                    alert(retval.get_message());
                }

                function rbPortalAppliedPrint_OnClientClicking(sender, args) {
                    if (!Page_ClientValidate("vgPortal")) {
                        args.set_cancel(true);
                        return false;
                    }
                }

            </script>
        </telerik:RadScriptBlock>
        <table id="tblPortalAppliedTxns" runat="server">
            <tr>
                <td valign="top">
                    <asp:Label ID="lblTxnAppliedDateFrom" runat="server" Text="Txn Applied Date : From"></asp:Label>
                </td>
                <td valign="top" width="180px">
                    <telerik:RadDatePicker ID="rdpTxnAppliedDateFrom" runat="server" Width="150px">
                        <DateInput ID="diTxnAppliedDateFrom" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy HH:mm:ss"
                            ClientEvents-OnKeyPress="RestrictEnterKey" TabIndex="1">
                        </DateInput>
                    </telerik:RadDatePicker>
                    <asp:Label ID="lblManFromDate" runat="server" ForeColor="Red" Text="*"></asp:Label>
                    <asp:RequiredFieldValidator ID="rfvFromDate" runat="server" ControlToValidate="rdpTxnAppliedDateFrom"
                        Display="Dynamic" ValidationGroup="vgPortal" ErrorMessage="<br /> Please enter From Date"
                        ForeColor="Red"></asp:RequiredFieldValidator>
                </td>
                <td valign="top">
                    <asp:Label ID="lblTxnAppliedDateTo" runat="server" Text="Txn Applied Date : To"></asp:Label>
                </td>
                <td valign="top">
                    <telerik:RadDatePicker ID="rdpTxnAppliedDateTo" runat="server" Width="150px">
                        <DateInput ID="diTxnAppliedDateTo" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy 23:59:59"
                            ClientEvents-OnKeyPress="RestrictEnterKey" TabIndex="2">
                        </DateInput>
                    </telerik:RadDatePicker>
                    <asp:Label ID="lblMandTodate" runat="server" ForeColor="Red" Text="*"></asp:Label>
                    <asp:RequiredFieldValidator ID="rfvDateTo" runat="server" ControlToValidate="rdpTxnAppliedDateTo"
                        Display="Dynamic" ValidationGroup="vgPortal" ErrorMessage="<br /> Please enter To Date"
                        ForeColor="Red"></asp:RequiredFieldValidator>
                    <asp:CompareValidator ID="cvTxnAppliedDateTo" runat="server" ControlToValidate="rdpTxnAppliedDateTo"
                        Display="Dynamic" ForeColor="Red" Operator="GreaterThanEqual" ControlToCompare="rdpTxnAppliedDateFrom"
                        ValidationGroup="vgPortal" ErrorMessage="<br/>Please check the Date Range"></asp:CompareValidator>
                </td>
            </tr>
            <tr>
                <td>
                </td>
            </tr>
            <tr>
                <td valign="top" align="center" colspan="4">
                    <telerik:RadButton ID="rbPortalAppliedPrint" runat="server" Text="Print" OnClientClicked="rbPortalAppliedPrint_OnClientClicked"
                        OnClientClicking="rbPortalAppliedPrint_OnClientClicking" ValidationGroup="vgPortal">
                    </telerik:RadButton>
                    <asp:HiddenField ID="hfParam" runat="server" Value="" />
                    <telerik:RadButton ID="rbFile" runat="server" Style="display: none;">
                    </telerik:RadButton>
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
