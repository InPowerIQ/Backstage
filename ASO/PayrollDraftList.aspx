<%@ Page Language="VB" AutoEventWireup="false" CodeFile="PayrollDraftList.aspx.vb"
    Inherits="ASO_PayrollDraftList" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="fmPayrollDraftList" runat="server">
        <telerik:RadScriptManager ID="rsmPayrollDraftList" runat="server" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js"></asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js"></asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js"></asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpPayrollDraftList" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <div>
            <telerik:RadScriptBlock ID="rsbramPayrollDraftList" runat="server">
                <script type="text/javascript">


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

                    function RestrictEnterKey(sender, args) {
                        if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13) || (args.get_keyCode() == 8)) {
                            args.set_cancel(true);
                        }
                    }

                    function rbPrint_OnClientClicked(sender, args) {
                        if ($find("<%= rdpPayrollDraftDate.ClientID %>").get_selectedDate() != null) {
                            $find('<%= ralpPayrollDraftList.ClientID %>').show('<%= tblramPayrollDraftList.ClientID %>');
                            var PayrollDraftdate = $find("<%= rdpPayrollDraftDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                            var paramlist = "+P_DRAFT_DATE=" + PayrollDraftdate;
                            //Report Conversion
                            // If Show_Report_Button="Y" and Default_to_trdx ="Y(or)N"
                            // If NewTechnolgy and rdf radio buttons are created
                            if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                                var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                                var i;
                                for (i = 0; i < radioLength; i++) {
                                    if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                        if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                            PageMethods.RunPayrollDrftLtReport(paramlist, RunReportSuccess, RunReportFailure);
                                            break;
                                        }
                                        else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                            wsBackStage.GetReportFileName("aso_payroll_draft_list", "PDF", paramlist, RunReportSuccess, RunReportFailure);
                                            break;
                                        }
                                    }
                                }
                            }
                            //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"
                            else {
                                if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                                    wsBackStage.GetReportFileName("aso_payroll_draft_list", "PDF", paramlist, RunReportSuccess, RunReportFailure);
                                }
                                else {
                                    PageMethods.RunPayrollDrftLtReport(paramlist, RunReportSuccess, RunReportFailure);
                                }
                            }
                        }
                    }

                    function RunReportSuccess(retval) {

                        if (retval.split("|")[0] == "SUCCESS") {
                            document.getElementById("<%= hfReportName.ClientID %>").value = retval.split("|")[1];
                            $find("<%= rbFile.ClientID %>").click();
                        }
                        else {
                            alert(retval.split("|")[1]);
                            return false;
                        }
                        $find('<%= ralpPayrollDraftList.ClientID %>').hide('<%= tblramPayrollDraftList.ClientID %>');
                    }

                    function RunReportFailure(retval) {
                        $find('<%= ralpPayrollDraftList.ClientID %>').hide('<%= tblramPayrollDraftList.ClientID %>');
                        alert(retval.get_message());
                    }

                    function getRadWindow() {
                        var oWindow = null;
                        if (Window.radWindow)
                            oWindow = window.radWindow;
                        else if (window.frameElement.radWindow)
                            oWindow = window.frameElement.radWindow;
                        return oWindow;
                    }
                </script>
            </telerik:RadScriptBlock>
            <table id="tblramPayrollDraftList" runat="server" style="height: 50px">
                <tr>
                    <td style="width: 120px" valign="top">
                        <asp:Label ID="lblPayrollDraftDate" runat="server" Text="Payroll Draft Date"></asp:Label>
                    </td>
                    <td style="width: 120px" valign="top">
                        <telerik:RadDatePicker ID="rdpPayrollDraftDate" runat="server" Width="100px" MinDate="1800-01-01"
                            MaxDate="3000-01-01">
                            <DateInput ID="diPayrollDraftDate" runat="server" DateFormat="MM-dd-yyyy" TabIndex="1"
                                ClientEvents-OnKeyPress="RestrictEnterKey">
                            </DateInput>
                        </telerik:RadDatePicker>
                        <asp:Label ID="lblrfvPayrollDraftDate" runat="server" Text="*" ForeColor="Red"></asp:Label>
                        <br />
                        <asp:RequiredFieldValidator ID="rfvASODraftDate" runat="server" ErrorMessage="Please enter the ASO draft date"
                            Display="Dynamic" ControlToValidate="rdpPayrollDraftDate" ForeColor="Red" ValidationGroup="vgPayrollDraftDate"></asp:RequiredFieldValidator>
                    </td>
                    <td valign="top">
                        <telerik:RadButton ID="rbPrint" runat="server" Text="Print" ValidationGroup="vgPayrollDraftDate"
                            TabIndex="2" OnClientClicked="rbPrint_OnClientClicked" ToolTip="Enter value for Print">
                        </telerik:RadButton>
                        <telerik:RadButton ID="rbFile" runat="server" Style="display: none;">
                        </telerik:RadButton>
                        <asp:HiddenField ID="hfReportName" runat="server" Value="" />
                        <asp:HiddenField ID="hfDefaultToTrdx" runat="server" />
                    </td>
                </tr>
            </table>
        </div>
    </form>
</body>
</html>
