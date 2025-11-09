<%@ Page Language="VB" AutoEventWireup="false" CodeFile="ASOExceptionList.aspx.vb"
    Inherits="ASO_ASOExceptionList" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="fmASOExceptionList" runat="server">
        <telerik:RadScriptManager ID="rsmASOExceptionList" runat="server" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js"></asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js"></asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js"></asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpASOExceptionList" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <div id="divASOExceptionList" runat="server">
            <telerik:RadScriptBlock ID="rsbASOExceptionList" runat="server">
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
                        if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13)) {
                            args.set_cancel(true);
                        }
                    }

                    function rbGenerateReport_OnClientClicked(sender, args) {
                        if ($find("<%= rdpAsOfDate.ClientID %>").get_selectedDate() != null) {
                            $find('<%= ralpASOExceptionList.ClientID %>').show('<%= tblASOExceptionList.ClientID %>');
                            var AsOfDate = $find("<%= rdpAsOfDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                            var cbPayrollNotCreated = (document.getElementById("<%= cbPayrollNotCreated.ClientID%>").checked == true) ? "Y" : "N";
                            var cbASODraftNotDone = (document.getElementById("<%= cbASODraftNotDone.ClientID %>").checked == true) ? "Y" : "N";
                            var cbPayDraftCreated = (document.getElementById("<%= cbPayDraftCreated.ClientID %>").checked == true) ? "Y" : "N";


                            var paramList = "+P_AS_OF_DATE=" + AsOfDate + "+P_PAYROLL_NOT_DONE=" + cbPayrollNotCreated + "+P_ASODRAFT_NOT_DONE=" + cbASODraftNotDone + "+P_PAYDRAFT_NOT_DONE=" + cbPayDraftCreated;
                            // If Show_Report_Button="Y" and Default_to_trdx ="Y(or)N"
                            // If NewTechnolgy and rdf radio buttons are created
                            if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                                var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                                var i;
                                for (i = 0; i < radioLength; i++) {
                                    if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                        if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                            PageMethods.RunASOExceptionListReport(paramList, RunReportSuccess, RunReportFailure);
                                            break;
                                        }
                                        else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                            wsBackStage.GetReportFileName("aso_exception_list", "PDF", paramList, RunReportSuccess, RunReportFailure);
                                            break;
                                        }
                                    }
                                }
                            }
                            //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"
                            else {
                                if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                                    wsBackStage.GetReportFileName("aso_exception_list", "PDF", paramList, RunReportSuccess, RunReportFailure);
                                }
                                else {
                                    PageMethods.RunASOExceptionListReport(paramList, RunReportSuccess, RunReportFailure);
                                }
                            }

                        }
                    }

                    function RunReportSuccess(retVal) {

                        if (retVal.split("|")[0] == "SUCCESS") {
                            document.getElementById("<%= hfReportName.ClientID %>").value = retVal.split("|")[1];
                            $find("<%= rbFile.ClientID %>").click();
                        }
                        else {
                            alert(retVal.split("|")[1]);
                            return false;
                        }
                        $find('<%= ralpASOExceptionList.ClientID %>').hide('<%= tblASOExceptionList.ClientID %>');
                    }

                    function RunReportFailure(retVal) {
                        $find('<%= ralpASOExceptionList.ClientID %>').hide('<%= tblASOExceptionList.ClientID %>');
                        alert(retVal.get_message());
                    }
                    function getRadWindow() {
                        var oWindow = null;
                        if (window.radWindow)
                            oWindow = window.radWindow;
                        else if (window.frameElement.radWindow)
                            oWindow = window.frameElement.radWindow;
                        return oWindow;
                    }
                </script>
            </telerik:RadScriptBlock>
            <table id="tblASOExceptionList" runat="server">
                <tr>
                    <td>
                        <table>
                            <tr>
                                <td>
                                    <asp:Label ID="lbllgASOExceptionList" runat="server" Text="Draft Period"></asp:Label>
                                </td>
                            </tr>
                        </table>
                        <table id="tblramASOExceptionList" runat="server">
                            <tr>
                                <td align="center" style="width: 90px" valign="middle">
                                    <asp:Label ID="lblAsOfDate" runat="server" Text="As of Date"></asp:Label>
                                </td>
                                <td valign="middle">
                                    <telerik:RadDatePicker ID="rdpAsOfDate" runat="server" Width="100px" MinDate="1800-01-01"
                                        MaxDate="3000-01-01">
                                        <DateInput ID="diAsOfDate" runat="server" DateFormat="MM-dd-yyyy" TabIndex="1" ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </DateInput>
                                    </telerik:RadDatePicker>
                                    <asp:Label ID="lblrfvAsOfDate" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                    <br />                                    
                                </td>
                                <td valign="top">
                                    <telerik:RadButton ID="rbPrint" runat="server" Text="Print" ValidationGroup="vgAsOfDate"
                                        TabIndex="5" OnClientClicked="rbGenerateReport_OnClientClicked">
                                    </telerik:RadButton>
                                </td>
                            </tr>
                            <tr>
                                <td></td>
                                <td colspan="2">
                                    <asp:RequiredFieldValidator ID="rfvAsOfDate" runat="server" ErrorMessage="Please enter the ASO draft date"
                                        Display="Dynamic" ControlToValidate="rdpAsOfDate" ForeColor="Red" ValidationGroup="vgAsOfDate"></asp:RequiredFieldValidator>
                                </td>
                            </tr>
                        </table>
                    </td>
                </tr>
                <tr>
                    <td>
                        <table>
                            <tr>
                                <td style="padding-right: 15px">
                                    <asp:CheckBox ID="cbPayrollNotCreated" runat="server" Checked="true" TabIndex="2"
                                        Text="Payroll Is Not Created" />
                                </td>
                            </tr>
                            <tr>
                                <td style="padding-right: 15px">
                                    <asp:CheckBox ID="cbASODraftNotDone" runat="server" Checked="true" TabIndex="3" Text="ASO Draft Is Not Done" />
                                </td>
                            </tr>
                            <tr>
                                <td style="padding-right: 15px">
                                    <asp:CheckBox ID="cbPayDraftCreated" runat="server" Checked="true" TabIndex="4" Text="Payroll Is Not Created" />
                                </td>
                            </tr>
                            <tr>                                
                                <td colspan="2" align="right">
                                    <telerik:RadButton ID="rbFile" runat="server" Style="display: none;">
                                    </telerik:RadButton>
                                    <asp:HiddenField ID="hfReportName" runat="server" Value="" />
                                    <asp:HiddenField ID="hfDefaultToTrdx" runat="server" Value="" />
                                </td>
                            </tr>
                        </table>
                    </td>
                </tr>
            </table>
        </div>
    </form>
</body>
</html>
