<%@ Page Language="VB" AutoEventWireup="false" CodeFile="CobraUpcomingTermReport.aspx.vb"
    Inherits="Cobra_CobraUpcomingTermReport" %>

<%@ Register Src="~/Tools/ucGroupForGrid.ascx" TagName="ucGroupForGrid" TagPrefix="UC" %>
<%@ Register Src="~/Tools/ucReportingLocation.ascx" TagName="ucReportingLocation"
    TagPrefix="UC" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmCobraUpcomingTermReport" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmCobraUpcomingTermReport" runat="server" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
                </asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpCobraUpcomingTermReport" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadScriptBlock ID="rsCobraUpcomingTermReport" runat="server">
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

                function rcbGroup_SelectedIndexChanged(sender, args) {
                    if (sender.get_selectedItem() != null) {
                        $find("<%= rtbGrpName.ClientID %>").set_value(sender.get_selectedItem().get_attributes().getAttribute("name"));
                        var grp_id = sender.get_selectedItem().get_value();
                        document.getElementById("<%=ucReportingLocation.ClientID %>" + "_hfGroupID").value = grp_id;
                        document.getElementById("<%= hfGrpID.ClientID %>").value = grp_id;
                        var combo = $find("<%=ucReportingLocation.ClientID %>" + "_rcbReportingLocation");
                        combo.clearSelection();
                        combo.get_items().clear();
                        combo.commitChanges();
                        $find("<%= rtbLocationDesc.ClientID %>").set_value("");
                    }
                }

                function rcbGroup_DropDownClosed(sender, args) {
                    if (sender.get_value() == "") {
                        $find("<%= rtbGrpName.ClientID %>").set_value("");
                        document.getElementById("<%=ucReportingLocation.ClientID %>" + "_hfGroupID").value = "";
                        var combo = $find("<%=ucReportingLocation.ClientID %>" + "_rcbReportingLocation");
                        document.getElementById("<%= hfGrpID.ClientID %>").value = "";
                        combo.clearSelection();
                        combo.get_items().clear();
                        combo.commitChanges();
                        $find("<%= rtbLocationDesc.ClientID %>").set_value("");
                    }
                }

                function rcbReportingLocation_SelectedIndexChanged(sender, args) {
                    if (sender.get_selectedItem() != null) {
                        $find("<%= rtbLocationDesc.ClientID %>").set_value(args.get_item().get_attributes().getAttribute("description"));
                    }
                }

                function rcbReportingLocation_OnClientDropDownClosed(sender, args) {
                    if (sender.get_value() == "") {
                        $find("<%= rtbLocationDesc.ClientID %>").set_value("");
                    }
                }

                // Added By Reshma.R On Oct-24-2016   --------------Start

                function rbViewPdf_OnClientClicking(sender, args) {
                    if (!Page_ClientValidate("ValCobraUpcomingTermReport")) {
                        args.set_cancel(true);
                    }
                    else {
                        $find("<%= ralpCobraUpcomingTermReport.ClientID%>").show("<%= tblCobraUpcomingTermReport.ClientID%>");
                        var Group = $find("<%= ucGroupForGrid.ClientID %>" + "_rcbGroup").get_value();
                        var reportingLocation = $find("<%= ucReportingLocation.ClientID%>" + "_rcbReportingLocation").get_value();
                        var FromDate = $find("<%=rdpAsOfDate.ClientID %>").get_selectedDate().format("dd-MMM-yyyy");
                        var UpcomingDays = $find("<%=rntbUpcomingDays.ClientID %>").get_value();
                        var inActive = "";
                        if (document.getElementById("<%= cbGrpOnlyFlag.ClientID %>").checked == true) {
                            inActive = "Y";
                        }
                        else {
                            inActive = "N";
                        }
                        var rdfParam = "+P_GRP_ID=" + Group + "+P_REP_LOC_ID=" + reportingLocation + "+P_FROM_DATE=" + FromDate + "+P_DAYS=" + UpcomingDays + "+P_CONS_GROUP_FLAG=" + inActive;
                        var trdxParam = "+P_GRP_ID=" + Group + "+P_REP_LOC_ID=" + reportingLocation + "+P_FROM_DATE=" + FromDate + "+P_DAYS=" + UpcomingDays;
                        //Added by Haris on  20-Jan-2020 Calling TelerikReport(CobraUpcomingTerm) from ReportWS
                        // If Show_Report_Button="Y" and Default_to_trdx ="Y(or)N"
                        // If NewTechnolgy and rdf radio buttons are created
                        if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                            var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                            var i;
                            for (i = 0; i < radioLength; i++) {
                                if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                    if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                        PageMethods.RunCobraUpcomingTermReport(trdxParam, RunReportSuccess, RunReportFailure);
                                        break;
                                    }
                                    else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                        wsBackStage.GetReportFileName("cobra_upcoming_term", "PDF", rdfParam, RunReportSuccess, RunReportFailure);
                                        break;
                                    }
                                }
                            }
                        }
                        //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"
                        else {
                            if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                                wsBackStage.GetReportFileName("cobra_upcoming_term", "PDF", rdfParam, RunReportSuccess, RunReportFailure);
                            }
                            else {
                                PageMethods.RunCobraUpcomingTermReport(trdxParam, RunReportSuccess, RunReportFailure);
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
                    }

                    $find("<%= ralpCobraUpcomingTermReport.ClientID %>").hide("<%= tblCobraUpcomingTermReport.ClientID %>");
                }

                function RunReportFailure(retval) {
                    $find("<%= ralpCobraUpcomingTermReport.ClientID %>").hide("<%= tblCobraUpcomingTermReport.ClientID %>");
                    alert(retval.get_message());
                }
                // End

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
        <table id="tblCobraUpcomingTermReport" runat="server" >
            <tr>
                <td>
                    <table cellspacing="1" >
                        <tr>
                            <td width="100px" valign="middle">
                                <asp:Label ID="lblAsOfDate" runat="server" Text="As Of Date">
                                </asp:Label>
                            </td>
                            <td width="175px" valign="middle">
                                <telerik:RadDatePicker ID="rdpAsOfDate" runat="server" MinDate="01-01-1800" MaxDate="01-01-3000"
                                    DateInput-DateFormat="MM-dd-yyyy" Width="100px">
                                    <DateInput ID="DateInput1" TabIndex="1" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey">
                                    </DateInput>
                                </telerik:RadDatePicker>
                                <asp:Label ID="lblAsOfDateStar" runat="server" ForeColor="Red" Text="*"></asp:Label>
                            </td>
                            <td width="100px" valign="middle">
                                <asp:Label ID="lblUpcomingDays" runat="server" Text="Upcoming Days">
                                </asp:Label>
                            </td>
                            <td valign="middle">
                                <telerik:RadNumericTextBox ID="rntbUpcomingDays" runat="server" TabIndex="2" Width="50px"
                                    MaxLength="3" NumberFormat-DecimalDigits="0" MinValue="0" MaxValue="999" onkeydown="PreventBackSpaceTemp(this, event);"
                                    ClientEvents-OnKeyPress="RestrictEnterKey">
                                </telerik:RadNumericTextBox>
                                <asp:Label ID="lblUpDaysStar" runat="server" ForeColor="Red" Text="*"></asp:Label>
                            </td>
                        </tr>
                        <tr>
                            <td>
                            </td>
                            <td>
                                <asp:RequiredFieldValidator ID="rfvAsOfDate" runat="server" ErrorMessage="Please enter As Of Date"
                                    ForeColor="Red" ControlToValidate="rdpAsOfDate" Display="Dynamic" ValidationGroup="ValCobraUpcomingTermReport"
                                    Font-Bold="false" Font-Size="8pt" Font-Names="Verdana">
                                </asp:RequiredFieldValidator>
                            </td>
                            <td>
                            </td>
                            <td>
                                <asp:RequiredFieldValidator ID="rfvUpcomingDays" runat="server" ErrorMessage="Please enter Upcoming Days"
                                    ForeColor="Red" ControlToValidate="rntbUpcomingDays" Display="Dynamic" ValidationGroup="ValCobraUpcomingTermReport"
                                    Font-Bold="false" Font-Size="8pt" Font-Names="Verdana">
                                </asp:RequiredFieldValidator>
                            </td>
                        </tr>
                        <tr>
                            <td>
                                <asp:Label ID="lblGrpNum" runat="server" Text="Group Number"></asp:Label>
                            </td>
                            <td>
                                <UC:ucGroupForGrid ID="ucGroupForGrid" runat="server" />
                            </td>
                            <td>
                                <asp:Label ID="lblName" runat="server" Text="Name ">
                                </asp:Label>
                            </td>
                            <td>
                                <telerik:RadTextBox ID="rtbGrpName" runat="server" ReadOnly="true" Width="300px"
                                    onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                                </telerik:RadTextBox>
                            </td>
                        </tr>                     
                        <tr>
                            <td>
                                <asp:Label ID="lblLocation" runat="server" Text="Location"></asp:Label>
                            </td>
                            <td>
                                <UC:ucReportingLocation ID="ucReportingLocation" runat="server" />
                            </td>
                            <td>
                                <asp:Label ID="lblLocName" runat="server" Text="Name ">
                                </asp:Label>
                            </td>
                            <td>
                                <telerik:RadTextBox ID="rtbLocationDesc" runat="server" ReadOnly="true" Width="300px"
                                    onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                                </telerik:RadTextBox>
                            </td>
                        </tr>
                    </table>
                    <table>
                        <tr>
                            <td height="30px" valign="top">
                                <asp:CheckBox ID="cbGrpOnlyFlag" TabIndex="5" runat="server" Text="Consolidated Group Only ?" />
                            </td>
                        </tr>
                    </table>
                    <table>
                        <tr>
                            <td valign="top" width="682px"  align="right" >
                                <telerik:RadButton ID="rbViewPdf" runat="server" TabIndex="6" AutoPostBack="false"
                                    Text="View in PDF" ValidationGroup="ValCobraUpcomingTermReport" OnClientClicking="rbViewPdf_OnClientClicking">
                                </telerik:RadButton>
                            </td>
                        </tr>
                    </table>
                    <telerik:RadButton ID="rbFile" runat="server" Style="display: none;">
                    </telerik:RadButton>
                    <asp:HiddenField ID="hfParam" runat="server" />
                    <table>
                        <tr>
                            <td>
                                <asp:HiddenField ID="hfGrpID" runat="server" />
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
