<%@ Page Language="VB" AutoEventWireup="false" CodeFile="NotificationReport.aspx.vb"
    Inherits="Cobra_NotificationReport" %>

<%@ Register Src="~/Tools/ucGroupForGrid.ascx" TagName="ucGroupForGrid" TagPrefix="UC" %>
<%@ Register Src="~/Tools/ucReportingLocation.ascx" TagName="ucReportingLocation"
    TagPrefix="UC" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
    <title></title>
</head>
<body>
    <form id="fmNotificationReport" runat="server">
        <div>
            <telerik:RadScriptManager ID="rsmNotificationReport" runat="server" EnablePageMethods="true">
                <Scripts>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js"></asp:ScriptReference>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js"></asp:ScriptReference>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js"></asp:ScriptReference>
                </Scripts>
            </telerik:RadScriptManager>
            <telerik:RadAjaxLoadingPanel ID="ralpNotificationReport" runat="server" />
            <telerik:RadScriptBlock ID="rsbNotificationReport" runat="server">
                <script type="text/javascript" language="javascript">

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

                    function rcbGroup_OnClientSelectedIndexChanged(sender, args) {
                        if (sender.get_selectedItem() != null) {
                            $find("<%= rtbGroupName.ClientID %>").set_value(sender.get_selectedItem().get_attributes().getAttribute("name"));
                            var grp_id = sender.get_selectedItem().get_value();
                            document.getElementById("<%=ucReportingLocation.ClientID %>" + "_hfGroupID").value = grp_id;
                        var combo = $find("<%=ucReportingLocation.ClientID %>" + "_rcbReportingLocation");
                            combo.clearSelection();
                            combo.get_items().clear();
                            combo.commitChanges();
                            $find("<%= rtbDescription.ClientID %>").set_value("");
                    }
                }

                function rcbGroup_DropDownClosed(sender, args) {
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

                function rcbReportingLocation_OnClientSelectedIndexChanged(sender, args) {
                    if (sender.get_selectedItem() != null) {
                        $find("<%= rtbDescription.ClientID %>").set_value(args.get_item().get_attributes().getAttribute("description"));
                    }
                }

                function rcbReportingLocation_OnClientDropDownClosed(sender, args) {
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

                // Added By Vignesh Babu.S.S on 10-24-2016 To Add Ajax Loading Panel while Generating Report File -- Start
                function rbPrint_OnClientClicking(sender, args) {
                    if (!Page_ClientValidate("valDate")) {
                        args.set_cancel(true);
                    }
                    else {
                        $find('<%= ralpNotificationReport.ClientID %>').show('<%= tblNotificationReport.ClientID %>');
                        var paramList = "+P_GRP_ID=" + $find("<%= ucGroupForGrid.ClientID %>" + "_rcbGroup").get_value() + "+P_REP_LOC_ID=" + $find("<%= ucReportingLocation.ClientID %>" + "_rcbReportingLocation").get_value() + "+P_FROM_DT=" + $find("<%= rdpFromDate.ClientID %>").get_selectedDate().format("MM/dd/yyyy") + "+P_TO_DT=" + $find("<%= rdpToDate.ClientID %>").get_selectedDate().format("MM/dd/yyyy");
                        // Added by Kowsalya L on 08-02-2019 Calling TelerikReport (CobraNotificationReport) From ReportsWS 

                        // If Show_Report_Button="Y" and Default_to_trdx ="Y(or)N"
                        // If NewTechnolgy and rdf radio buttons are created
                        if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                            var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                            var i;
                            for (i = 0; i < radioLength; i++) {
                                if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                    if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                        PageMethods.RunCobraNotificationReport(paramList, RunReportSuccess, RunReportFailure);
                                        break;
                                    }
                                    else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                        wsBackStage.GetReportFileName("cobra_notifi_let_rep", "PDF", paramList, RunReportSuccess, RunReportFailure);
                                        break;
                                    }
                                }
                            }
                        }
                        //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"
                        else {
                            if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                                wsBackStage.GetReportFileName("cobra_notifi_let_rep", "PDF", paramList, RunReportSuccess, RunReportFailure);
                            }
                            else {
                                PageMethods.RunCobraNotificationReport(paramList, RunReportSuccess, RunReportFailure);
                            }
                        }
                    }
                }

                function RunReportSuccess(retval) {
                    if (retval.split("|")[0] == "SUCCESS") {
                        document.getElementById("<%= hfParam.ClientID %>").value = retval.split("|")[1];
                        $find("<%= rbFile.ClientID %>").click();
                    }
                    else {
                        alert(retval.split("|")[1]);
                    }
                    $find('<%= ralpNotificationReport.ClientID %>').hide('<%= tblNotificationReport.ClientID %>');
                }

                function RunReportFailure(retval) {
                    $find('<%= ralpNotificationReport.ClientID %>').hide('<%= tblNotificationReport.ClientID %>');
                    alert(retval.get_message())
                }
                // -- End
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
            <table id="tblNotificationReport" runat="server">
                <tr>
                    <td valign="middle" width="100px">
                        <asp:Label ID="lblGroupNumber" runat="server" Text="Group Number">
                        </asp:Label>
                    </td>
                    <td valign="middle" >
                        <UC:ucGroupForGrid ID="ucGroupForGrid" runat="server" />                       
                    </td>
                    <td style="width:20px;" valign="middle">
                        <asp:Label ID="lblManGroupNumber" runat="server" Text="*" ForeColor="Red" ></asp:Label>
                    </td>
                    <td valign="middle" colspan="2" style="width: 300px">
                        <telerik:RadTextBox ID="rtbGroupName" runat="server" ReadOnly="true" Width="300px"
                            onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                        </telerik:RadTextBox>
                    </td>
                </tr>
                <tr>
                    <td></td>
                    <td>
                         <asp:RequiredFieldValidator ID="rfvGroupNumber" runat="server" Display="Dynamic" ControlToValidate="rtbGroupName"
                             ValidationGroup="valDate" ErrorMessage="Please select the Group" ForeColor="Red"></asp:RequiredFieldValidator>
                    </td>
                </tr>
                <tr>
                    <td valign="middle">
                        <asp:Label ID="lblReportingLocation" runat="server" Width="120px" Text="Reporting Location"></asp:Label>
                    </td>
                    <td valign="middle">
                        <UC:ucReportingLocation ID="ucReportingLocation" runat="server" />
                    </td>
                    <td></td>
                    <td valign="middle" colspan="2" style="width: 300px">
                        <telerik:RadTextBox ID="rtbDescription" runat="server" ReadOnly="true" Width="300px"
                            onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                        </telerik:RadTextBox>
                    </td>
                </tr>
                <tr></tr>
                <tr>
                    <td valign="middle">
                        <asp:Label ID="lblFromDate" runat="server" Text="From date">
                        </asp:Label>
                    </td>
                    <td valign="middle">
                        <telerik:RadDatePicker ID="rdpFromDate" runat="server" CssClass="rsAdvDatePicker"
                            MinDate="01-01-1900" MaxDate="01-01-3000" Width="100px">
                            <DateInput ID="diFromDate" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                DateFormat="MM-dd-yyyy" TabIndex="3">
                            </DateInput>
                        </telerik:RadDatePicker>
                        <asp:Label ID="lblFrmDate" runat="server" ForeColor="Red" Text="*"></asp:Label>
                    </td>
                    <td></td>
                    <td valign="middle">
                        <asp:Label ID="lblToDate" runat="server" Text="To">
                        </asp:Label>
                    </td>
                    <td valign="middle">
                        <telerik:RadDatePicker ID="rdpToDate" runat="server" CssClass="rsAdvDatePicker" MinDate="01-01-1800"
                            MaxDate="01-01-3000" Width="100px">
                            <DateInput ID="diToDate" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                DateFormat="MM-dd-yyyy" TabIndex="4">
                            </DateInput>
                        </telerik:RadDatePicker>
                        <asp:Label ID="lblTDate" runat="server" ForeColor="Red" Text="*"></asp:Label>                        
                    </td>
                </tr>
                <tr>
                    <td></td>
                    <td>
                         <asp:RequiredFieldValidator ID="rfvFromDate" runat="server" ControlToValidate="rdpFromDate"
                            Display="Dynamic" ErrorMessage="Please select From Date" ForeColor="Red"
                            ValidationGroup="valDate">
                        </asp:RequiredFieldValidator>
                    </td>
                    <td></td>
                    <td></td>
                    <td>
                        <asp:RequiredFieldValidator ID="rfvToDate" runat="server" ControlToValidate="rdpToDate"
                            Display="Dynamic" ErrorMessage="Please select To Date" ForeColor="Red"
                            ValidationGroup="valDate">
                        </asp:RequiredFieldValidator>
                        <asp:CompareValidator ID="cvToDate" runat="server" ControlToValidate="rdpToDate"
                            ForeColor="Red" Display="Dynamic" Type="Date" Operator="GreaterThanEqual" ControlToCompare="rdpFromDate"
                            ErrorMessage="Please check the Date Range" ValidationGroup="valDate">
                        </asp:CompareValidator>
                    </td>
                </tr>
                <tr>
                    <td align="right" valign="top" colspan="5">
                        <telerik:RadButton ID="rbPrint" runat="server" Text="Print" TabIndex="5" ValidationGroup="valDate"
                            OnClientClicking="rbPrint_OnClientClicking">
                        </telerik:RadButton>
                    </td>
                </tr>
            </table>
            <asp:HiddenField runat="server" ID="hfParam" />
            <asp:HiddenField ID="hfDefaultToTrdx" runat="server" Value="" />
            <telerik:RadButton runat="server" ID="rbFile" Style="display: none;" />
        </div>
    </form>
</body>
</html>
