<%@ Page Language="VB" AutoEventWireup="false" CodeFile="PayrollProcessScheduleReport.aspx.vb"
    Inherits="PayrollProcessScheduleReport" %>

<%@ Register Src="~/Tools/Payroll/ucGroupsPayroll.ascx" TagName="ucGroupsPayroll"
    TagPrefix="UC" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmPayrollProcessScheduleReport" runat="server">
    <div>
        <telerik:RadScriptBlock ID="rsbPayrollProcessScheduleReport" runat="server">
            <script language="javascript" type="text/javascript">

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

                function PreventBackSpaceTemp(sender, e) {
                    if (sender.readOnly) {
                        var evt = e || window.event;
                        if (evt) {
                            var keyCode = evt.charcode || evt.keyCode;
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

                function rcbPayrollGroups_SelectedIndexChanged(sender, args) {
                    if (sender.get_selectedItem() != null) {
                        $find("<%= rtbGroupname.ClientID %>").set_value(sender.get_selectedItem().get_attributes().getAttribute("name"));
                        document.getElementById("<%= hfGroupID.ClientID %>").value = sender.get_selectedItem().get_value();
                    }
                }

                function rcbPayrollGroups_DropDownClosed(sender, args) {
                    if (sender.get_value() == "") {
                        $find("<%= rtbGroupname.ClientID %>").set_value("");
                        document.getElementById("<%= hfGroupID.ClientID %>").value = "";
                    }
                }

                function rbReport_OnClientClicking(sender, args) {
                    if (!Page_ClientValidate("valDate")) {
                        args.set_cancel(true);
                    }
                }

                function rbReport_OnClientClicked(sender, args) {
                    $find('<%= ralpProcessScheduleReport.ClientID %>').show('<%= tblProcessScheduleReport.ClientID %>');
                    var P_START_DATE = "";
                    var P_END_DATE = "";

                    if ($find("<%= rdpFromDate.ClientID %>").get_selectedDate() != null) {
                        P_START_DATE = $find("<%= rdpFromDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                    }

                    if ($find("<%= rdptodate.ClientID %>").get_selectedDate() != null) {
                        P_END_DATE = $find("<%= rdptodate.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                    }

                    var paramlist = "+P_GRP_ID=" + document.getElementById("<%= hfGroupID.ClientID %>").value + "+P_START_DATE=" + P_START_DATE + "+P_END_DATE=" + P_END_DATE;                    
                    // If Show_Report_Button="Y" and Default_to_trdx ="Y(or)N"
                    // If NewTechnolgy and rdf radio buttons are created
                    if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                        var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                        var i;
                        for (i = 0; i < radioLength; i++) {
                            if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                    PageMethods.RunPayrollProcessScheduleReport(paramlist, RunReportSuccess, RunReportFailure);
                                    break;
                                }
                                else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                    wsBackStage.GetReportFileName("payroll_process_sch_rep", "DELIMITEDDATA_ONLY", paramlist, RunReportSuccess, RunReportFailure);
                                    break;
                                }
                            }
                        }
                    }
                    //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"
                    else {
                        if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                            wsBackStage.GetReportFileName("payroll_process_sch_rep", "DELIMITEDDATA_ONLY", paramlist, RunReportSuccess, RunReportFailure);
                        }
                        else {
                            PageMethods.RunPayrollProcessScheduleReport(paramlist, RunReportSuccess, RunReportFailure);
                        }
                    }
                }

                function RunReportSuccess(retval) {
                    if (retval.split("|")[0] == "SUCCESS") {
                        document.getElementById("<%= hfReportName.ClientID %>").value = retval.split("|")[1];
                        $find('<%= ralpProcessScheduleReport.ClientID %>').hide('<%= tblProcessScheduleReport.ClientID %>');
                        $find("<%= rbFile.ClientID %>").click();
                    }
                    else {
                        $find('<%= ralpProcessScheduleReport.ClientID %>').hide('<%= tblProcessScheduleReport.ClientID %>');
                        alert(retval.split("|")[1]);
                    }
                }

                function RunReportFailure(result) {
                    $find('<%= ralpProcessScheduleReport.ClientID %>').hide('<%= tblProcessScheduleReport.ClientID %>');
                    alert(result.get_message());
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
        <telerik:RadAjaxLoadingPanel ID="ralpProcessScheduleReport" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadScriptManager ID="rsmPayrollProcessScheduleReport" runat="server" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
                </asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <table id="tblProcessScheduleReport" runat="server">
            <tr>
                <td>
                    <table id="tblPayrollProcessScheduleReport" runat="server">
                        <tr>
                            <td>
                                <asp:Label ID="lblPeriod" runat="server" Text="Period"></asp:Label>
                            </td>
                        </tr>
                        <tr>
                            <td align="left" width="80px" valign="top" style="padding-left: 20px">
                                <asp:Label ID="lblFromDate" runat="server" Text="Start Date"> </asp:Label>
                            </td>
                            <td width="160px" valign="top">
                                <telerik:RadDatePicker ID="rdpFromDate" runat="server" Width="100px" MinDate="01-01-1800"
                                    MaxDate="01-01-3000">
                                    <DateInput ID="diFromdate" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                                        TabIndex="1" ClientEvents-OnKeyPress="RestrictEnterKey">
                                    </DateInput>
                                </telerik:RadDatePicker>
                            </td>
                            <td align="left" width="60px" valign="top">
                                <asp:Label ID="lblToDate" runat="server" Text="End Date"> </asp:Label>
                            </td>
                            <td valign="top">
                                <telerik:RadDatePicker ID="rdptodate" runat="server" Width="100px" MinDate="01-01-1800"
                                    MaxDate="01-01-3000">
                                    <DateInput ID="diTodate" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                                        TabIndex="2" ClientEvents-OnKeyPress="RestrictEnterKey">
                                    </DateInput>
                                </telerik:RadDatePicker>
                                <asp:CompareValidator ID="CVDate" runat="server" Type="Date" ControlToValidate="rdptodate"
                                    ValidationGroup="valDate" ControlToCompare="rdpFromdate" Operator="GreaterThanEqual"
                                    ErrorMessage="<br/>Please Check the Date Range" Display="Dynamic" ForeColor="Red">
                                </asp:CompareValidator>
                            </td>
                        </tr>
                    </table>
                    <table>
                        <tr>
                            <td align="left" width="80px" valign="top" style="padding-left: 20px">
                                <asp:Label ID="lblGroup" runat="server" Text="Group"> </asp:Label>
                            </td>
                            <td align="left" width="160px" valign="top">
                                <UC:ucGroupsPayroll ID="ucGroupsPayroll" runat="server" />
                            </td>
                            <td>
                                <telerik:RadTextBox ID="rtbGroupname" runat="server" ReadOnly="true" Width="240px"
                                    ClientEvents-OnKeyPress=" RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                </telerik:RadTextBox>
                            </td>
                        </tr>
                    </table>
                    <table>
                        <tr>
                            <td align="right" valign="top" width="508px">
                                <telerik:RadButton ID="rbReport" runat="server" Text="Generate Report" TabIndex="4"
                                    ValidationGroup="valDate" Font-Bold="true" AutoPostBack="false" OnClientClicked="rbReport_OnClientClicked"
                                    OnClientClicking="rbReport_OnClientClicking">
                                </telerik:RadButton>
                                <telerik:RadButton ID="rbFile" runat="server" Style="display: none;">
                                </telerik:RadButton>
                            </td>
                        </tr>
                        <tr>
                            <td>
                                <asp:HiddenField ID="hfGroupID" runat="server" />
                                <asp:HiddenField ID="hfReportName" runat="server" />
                                <asp:HiddenField ID="hfDefaultToTrdx" runat="server" />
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
