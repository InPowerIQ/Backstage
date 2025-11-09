<%@ Page Language="VB" AutoEventWireup="false" CodeFile="LaboneReport.aspx.vb" Inherits="ReportsMenu_LaboneReport" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="fmLaboneReport" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmLaboneReport" runat="server" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
                </asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpLaboneReport" runat="server" BackgroundPosition="Center"
            IsSticky="false">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadScriptBlock ID="rsbLaboneReport" runat="server">
            <script type="text/javascript">
                function pageLoad() {
                    $(document).ready(function () { $("input").attr("autocomplete", "off"); });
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

                function RedirectToWelcomeScreen() {
                    var url = location.href;
                    var urlparts = url.split("/");
                    var refloc = '';
                    if (urlparts[2].substr(9, 1) == ":") {
                        refloc = "/" + urlparts[3];
                    }
                    window.top.location.href = urlparts[0] + "//" + urlparts[2] + refloc + "/WelcomeScreen.aspx";
                }

                function rbGenerateReport_OnClientClicked(sender, args) {
                    if ($find("<%= rdpAsOfDate.ClientID %>").get_selectedDate() != null) {
                        $find('<%= ralpLaboneReport.ClientID %>').show('<%= tbllaboneReportmain.ClientID %>');
                        var AsOfDate = $find("<%= rdpAsOfDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                        var param = "+P_AS_OF_DATE=" + AsOfDate;

                        if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                            var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                            var i;
                            for (i = 0; i < radioLength; i++) {
                                if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                    if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                        PageMethods.RunLaboneReport(param, RunReportSuccess, RunReportFailure);
                                        // To call new trdx report via webservice call
                                        break;
                                    }
                                    else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                        // To Call  rdf report
                                        wsBackStage.GetReportFileName("labone", "DELIMITEDDATA+DELIMITED_HDR=NO", param, RunReportSuccess, RunReportFailure);
                                        break;
                                    }
                                }
                            }
                        }
                        //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"
                        else {
                            if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                                // To Call  rdf report
                                wsBackStage.GetReportFileName("labone", "DELIMITEDDATA+DELIMITED_HDR=NO", param, RunReportSuccess, RunReportFailure);
                            }
                            else {
                                PageMethods.RunLaboneReport(param, RunReportSuccess, RunReportFailure);
                                // To call new trdx report via webservice call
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
                        alert(retval.split("|")[1]);
                        return false;
                    }
                    $find('<%= ralpLaboneReport.ClientID %>').hide('<%= tbllaboneReportmain.ClientID %>');
                }

                function RunReportFailure(retval) {
                    $find('<%= ralpLaboneReport.ClientID %>').hide('<%= tbllaboneReportmain.ClientID %>');
                    alert(retval.get_message());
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
        <table id="tbllaboneReportmain" runat="server">
            <tr>
                <td>
                    <table id="tblLaboneReport" runat="server">
                        <tr>
                            <td valign="top" style="white-space: nowrap; padding-bottom: 5px" colspan="3">
                                <asp:Label ID="lblMandatory" runat="server" Text="Mandatory Parameters"></asp:Label>
                            </td>
                        </tr>
                        <tr>
                            <td width="75px" valign="top">
                                <asp:Label ID="lblAsOfDate" runat="server" Text="As of Date ">
                                </asp:Label>
                            </td>
                            <td width="140px" valign="top">
                                <telerik:RadDatePicker ID="rdpAsOfDate" runat="server" DateInput-DateFormat="MM-dd-yyyy"
                                    Width="100px">
                                    <DateInput ID="diAsOfDate" runat="server" onkeydown="PreventBackSpaceTemp(this, event);"
                                        TabIndex="1">
                                    </DateInput>
                                </telerik:RadDatePicker>
                                <asp:Label ID="lblAsDate" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                <asp:RequiredFieldValidator ID="rfvAsOfDate" runat="server" ControlToValidate="rdpAsOfDate"
                                    Display="Dynamic" ErrorMessage="<br/>Please select as of date " ForeColor="Red"
                                    ValidationGroup="valDate">
                                </asp:RequiredFieldValidator>
                            </td>
                        </tr>
                    </table>
                    <table>
                        <tr>
                            <td valign="top" align="right" width="100px">
                                <telerik:RadButton ID="rbGenerateReport" runat="server" Text="Generate Report" Width="100px"
                                    ToolTip="Enter value for Generate Report" ValidationGroup="valDate" TabIndex="2"
                                    AutoPostBack="true" OnClientClicked="rbGenerateReport_OnClientClicked">
                                </telerik:RadButton>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
        </table>
        <asp:HiddenField ID="hfParam" runat="server" />
        <asp:HiddenField ID="hfDefaultToTrdx" runat="server" />
        <telerik:RadButton ID="rbFile" runat="server" Style="display: none;">
        </telerik:RadButton>
    </div>
    </form>
</body>
</html>
