<%@ Page Language="VB" AutoEventWireup="false" CodeFile="QualifyingEventReport.aspx.vb"
    Inherits="Cobra_QualifyingEventReport" %>

<%@ Register Src="~/Tools/ucGroupForGrid.ascx" TagName="ucGroupForGrid" TagPrefix="uc" %>
<%@ Register Src="~/Tools/ucReportingLocation.ascx" TagName="ucReportingLocation"
    TagPrefix="uc" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmQualifyingEventReport" runat="server">
        <div>
            <telerik:RadScriptManager ID="rsmQualifyingEventReport" runat="server" EnablePageMethods="true" AsyncPostBackTimeout="9000">
                <Scripts>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js"></asp:ScriptReference>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js"></asp:ScriptReference>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js"></asp:ScriptReference>
                </Scripts>
            </telerik:RadScriptManager>
            <telerik:RadAjaxLoadingPanel ID="ralpQualifyingEventReport" runat="server">
            </telerik:RadAjaxLoadingPanel>
            <telerik:RadScriptBlock ID="rsbQualifyingEventReport" runat="server">
                <script type="text/javascript" language="javascript">

                    $(document).ready(function () { $("input").attr("autocomplete", "off"); });

                    function RedirectToWelcomeScreen() {
                        var url = location.href;
                        var urlparts = url.split("/");
                        var refloc = '';
                        if (urlparts[2].substr(9, 1) == ":") {
                            refloc = "/" + urlparts[3];
                        }
                        window.top.location.href = urlparts[0] + "//" + urlparts[2] + refloc + "/WelcomeScreen.aspx";
                    }

                    function Group_SelectedIndexChanged(sender, args) {
                        if (sender.get_selectedItem() != null) {
                            $find("<%= rtbGroupName.ClientID %>").set_value(args.get_item().get_attributes().getAttribute("name"));
                            document.getElementById("<%=ucReportingLocation.ClientID %>" + "_hfGroupID").value = sender.get_value();
                            var combo = $find("<%=ucReportingLocation.ClientID %>" + "_rcbReportingLocation");
                            combo.clearSelection();
                            combo.get_items().clear();
                            combo.commitChanges();
                            $find("<%= rtbDescription.ClientID %>").set_value("");
                        }
                    }

                    function Group_OnClientDropDownClosed(sender, args) {
                        if (sender.get_value() == "") {
                            $find("<%= rtbGroupName.ClientID %>").set_value("");
                            document.getElementById("<%=ucReportingLocation.ClientID %>" + "_hfGroupID").value = "";
                            var combo = $find("<%=ucReportingLocation.ClientID %>" + "_rcbReportingLocation");
                            combo.clearSelection();
                            combo.get_items().clear();
                            combo.commitChanges();
                            $find("<%= rtbDescription.ClientID %>").set_value("");
                        }
                    }

                    function ReportingLocation_SelectedIndexChanged(sender, args) {
                        if (sender.get_selectedItem() != null) {
                            $find("<%= rtbDescription.ClientID %>").set_value(sender.get_selectedItem().get_attributes().getAttribute("description"));
                        }
                    }

                    function ReportingLocation_DropDownClosed(sender, args) {
                        if (sender.get_value() == "") {
                            $find("<%= rtbDescription.ClientID %>").set_value("");
                        }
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

                    //Added Loading Panel by Poorna.K (10-25-2016) --- Begin
                    function rbPrint_OnClientClicking(sender, args) {
                        if ($find("<%= rdpFromDate.ClientID%>").get_selectedDate() != null && $find("<%= rdpToDate.ClientID%>").get_selectedDate() != null) {
                            $find("<%= ralpQualifyingEventReport.ClientID%>").show("<%= tblQualifyingEventReport.ClientID%>");

                             // Added by Muthukaalai on 22-Mar-2021 - To change the report calling method
                            var p_rep_loc_id = $find("<%= ucReportingLocation.ClientID%>" + "_rcbReportingLocation").get_value();
                            var p_grp_id = $find("<%= ucGroupForGrid.ClientID%>" + "_rcbGroup").get_value()
                            var p_from_date = $find("<%= rdpFromDate.ClientID%>").get_selectedDate().format("dd-MMM-yyyy");
                            var p_to_date = $find("<%= rdpToDate.ClientID%>").get_selectedDate().format("dd-MMM-yyyy");

                            var paramlist = "+P_REP_LOC_ID=" + $find("<%= ucReportingLocation.ClientID%>" + "_rcbReportingLocation").get_value() +
                                "+P_GRP_ID=" + $find("<%= ucGroupForGrid.ClientID%>" + "_rcbGroup").get_value() +
                            "+P_FROM_DATE=" + $find("<%= rdpFromDate.ClientID%>").get_selectedDate().format("dd-MMM-yyyy") +
                            "+P_TO_DATE=" + $find("<%= rdpToDate.ClientID%>").get_selectedDate().format("dd-MMM-yyyy");

                            if (sender.get_text() == "Print (PDF)") {
                                // Added - Calling TelerikReport (CobraQualifyingReport) From ReportsWS  02-Oct-2019   Rama G,Abinaya B
                                // If Show_Report_Button="Y" and Default_to_trdx ="Y(or)N"
                                // If NewTechnolgy and rdf radio buttons are created
                                if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                                    var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                                    var i;
                                    for (i = 0; i < radioLength; i++) {
                                        if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                            if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                                PageMethods.RunCobraQualifyingEventReport(paramlist, RunReportSuccess, RunReportFailure);
                                                break;
                                            }
                                            else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                                wsBackStage.GetReportFileName("cobra_qualifying_rep", "PDF", paramlist, RunReportSuccess, RunReportFailure);
                                                break;
                                            }
                                        }
                                    }
                                }
                                //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"
                                else {
                                    if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                                        wsBackStage.GetReportFileName("cobra_qualifying_rep", "PDF", paramlist, RunReportSuccess, RunReportFailure);
                                    }
                                    else {
                                        PageMethods.RunCobraQualifyingEventReport(paramlist, RunReportSuccess, RunReportFailure);
                                    }
                                }
                            } else if (sender.get_text() == "Print (EXCEL)") {
                                // Added by Muthukaalai on 22-Mar-2021 - To change the report calling method
                                PageMethods.CallTRDXStoredProcedure(p_rep_loc_id, p_grp_id, p_from_date, p_to_date, RunReportSuccess, RunReportFailure);
                            }
                        }
                    }

                    function RunReportSuccess(retval) {
                        if (retval.split("|")[0] == "SUCCESS") {
                            document.getElementById("<%= hfParam.ClientID%>").value = retval.split("|")[1];
                            $find("<%= rbfile.ClientID%>").click();
                        }
                        else {
                            alert(retval.split("|")[1]);
                        }
                        $find("<%= ralpQualifyingEventReport.ClientID%>").hide("<%= tblQualifyingEventReport.ClientID%>");
                    }

                    function RunReportFailure(retval) {
                        $find("<%= ralpQualifyingEventReport.ClientID%>").hide("<%= tblQualifyingEventReport.ClientID%>");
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
                // --- End

                </script>
            </telerik:RadScriptBlock>
            <table id="tblQualifyingEventReport" runat="server">
                <tr>
                    <td>
                        <table id="tblQualifyingReport" runat="server">
                            <tr>
                                <td valign="top">
                                    <asp:Label ID="lblGroupNumber" runat="server" Text="Group Number" wrap="false">
                                    </asp:Label>
                                </td>
                                <td valign="top" width="170px">
                                    <uc:ucGroupForGrid ID="ucGroupForGrid" runat="server" />
                                </td>
                                <td valign="top">
                                    <asp:Label ID="lblName" runat="server" Text="Name"></asp:Label>
                                </td>
                                <td valign="top">
                                    <telerik:RadTextBox ID="rtbGroupName" runat="server" ReadOnly="true" Width="350px"
                                        onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                                    </telerik:RadTextBox>
                                </td>
                            </tr>
                            <tr>
                                <td valign="top">
                                    <asp:Label ID="lblReportingLocation" runat="server" Text="Location"></asp:Label>
                                </td>
                                <td valign="top">
                                    <uc:ucReportingLocation ID="ucReportingLocation" runat="server" />
                                </td>
                                <td valign="top">
                                    <asp:Label ID="lblName1" runat="server" Text="Name"></asp:Label>
                                </td>
                                <td valign="top">
                                    <telerik:RadTextBox ID="rtbDescription" runat="server" ReadOnly="true" Width="350px"
                                        onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                                    </telerik:RadTextBox>
                                </td>
                            </tr>
                            <tr>
                                <td valign="top">
                                    <asp:Label ID="lblFromDate" runat="server" Text="From date" wrap="false">
                                    </asp:Label>
                                </td>
                                <td valign="top">
                                    <telerik:RadDatePicker ID="rdpFromDate" runat="server" CssClass="rsAdvDatePicker"
                                        MinDate="1900-01-01" DateInput-DateFormat="MM-dd-yyyy" Calendar-ShowRowHeaders="false"
                                        Width="100px">
                                        <DateInput ID="diFromDate" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                            TabIndex="3">
                                        </DateInput>
                                    </telerik:RadDatePicker>
                                    <asp:Label ID="lblFrmDate" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                    <br />
                                    <asp:RequiredFieldValidator ID="rfvFromDate" runat="server" ErrorMessage="Please select From date"
                                        Display="Dynamic" ControlToValidate="rdpFromDate" ForeColor="Red" ValidationGroup="vgQualifyingEvent"></asp:RequiredFieldValidator>
                                </td>
                                <td valign="top">
                                    <asp:Label ID="lblToDate" runat="server" Text="To date" wrap="false">
                                    </asp:Label>
                                </td>
                                <td valign="top">
                                    <telerik:RadDatePicker ID="rdpToDate" runat="server" CssClass="rsAdvDatePicker" MinDate="1900-01-01"
                                        DateInput-DateFormat="MM-dd-yyyy" Calendar-ShowRowHeaders="false" Width="100px">
                                        <DateInput ID="diTodate" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                            TabIndex="4">
                                        </DateInput>
                                    </telerik:RadDatePicker>
                                    <asp:Label ID="lblToEndDate" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                    <br />
                                    <asp:RequiredFieldValidator ID="rfvToDate" runat="server" ErrorMessage="Please select To date"
                                        Display="Dynamic" ControlToValidate="rdpToDate" ForeColor="Red" ValidationGroup="vgQualifyingEvent"></asp:RequiredFieldValidator>
                                    <asp:CompareValidator ID="cmpareTodate" runat="server" ControlToCompare="rdpFromDate"
                                        ValidationGroup="vgQualifyingEvent" ErrorMessage="To date should be greater than From date"
                                        ForeColor="Red" ControlToValidate="rdpToDate" Operator="GreaterThanEqual" Display="Dynamic"></asp:CompareValidator>
                                </td>
                            </tr>
                        </table>
                        <table>
                            <tr>
                                <td valign="top" width="490px" align="center">
                                    <telerik:RadButton ID="rbPrint" runat="server" Text="Print (PDF)" TabIndex="5" ValidationGroup="vgQualifyingEvent"
                                        OnClientClicking="rbPrint_OnClientClicking" Width="90px">
                                    </telerik:RadButton>
                                    <telerik:RadButton ID="rbPrintExcel" runat="server" Text="Print (EXCEL)" TabIndex="6" ValidationGroup="vgQualifyingEvent"
                                        OnClientClicking="rbPrint_OnClientClicking" Width="90px">
                                    </telerik:RadButton>
                                </td>
                            </tr>
                        </table>
                    </td>
                </tr>
            </table>
            <asp:HiddenField ID="hfParam" runat="server" />
            <asp:HiddenField ID="hfDefaultToTrdx" runat="server" Value="" />
            <telerik:RadButton ID="rbfile" runat="server" Style="display: none">
            </telerik:RadButton>
        </div>
    </form>
</body>
</html>
