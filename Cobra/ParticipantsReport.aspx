<%@ Page Language="VB" AutoEventWireup="false" CodeFile="ParticipantsReport.aspx.vb"
    Inherits="Cobra_ParticipantsReport" %>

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
    <form id="fmParticipantReport" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmParticipantsReport" runat="server"  EnablePageMethods="true" >
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
                </asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel runat="server" ID="ralpParticipantsReport" />
        <telerik:RadScriptBlock ID="rsbCobraEvtDateType" runat="server">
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

                function rcbGroup_OnClientSelectedIndexChanged(sender, args) {
                    if (sender.get_selectedItem() != null) {
                        $find("<%= rtbGrpName.ClientID %>").set_value(args.get_item().get_attributes().getAttribute("name"));
                        var grp_id = sender.get_selectedItem().get_value();
                        document.getElementById("<%= ucReportingLocation.ClientID %>" + "_hfGroupID").value = grp_id;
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
                        document.getElementById("<%= ucReportingLocation.ClientID %>" + "_hfGroupID").value = "";
                        var combo = $find("<%=ucReportingLocation.ClientID %>" + "_rcbReportingLocation");
                        combo.clearSelection();
                        combo.get_items().clear();
                        combo.commitChanges();
                        $find("<%= rtbLocationDesc.ClientID %>").set_value("");
                    }
                }

                function rcbReportingLocation_OnClientSelectedIndexChanged(sender, args) {
                    if (sender.get_selectedItem() != null) {
                        $find("<%= rtbLocationDesc.ClientID %>").set_value(args.get_item().get_attributes().getAttribute("description"));
                    }
                }

                function rcbReportingLocation_OnClientDropDownClosed(sender, args) {
                    if (sender.get_value() == "") {
                        $find("<%= rtbLocationDesc.ClientID %>").set_value("");
                    }
                }

                // Added By Vignesh Babu.S.S on 10-24-2016 To Add Ajax Loading Panel while Generating Report File -- Start
                function rbPrint_OnClientClicking(sender, args) {
                    if (!Page_ClientValidate("vgParticipantReport")) {
                        args.set_cancel(true);
                    }
                    else {
                        $find('<%= ralpParticipantsReport.ClientID %>').show('<%= tblParticipantsReport.ClientID %>');
                        var paramList = "+P_GRP_ID=" + $find("<%= ucGroupForGrid.ClientID %>" + "_rcbGroup").get_value() +
                                        "+P_REP_LOC_ID=" + $find("<%= ucReportingLocation.ClientID %>" + "_rcbReportingLocation").get_value() + 
                                        "+P_FROM_DATE=" + $find("<%= rdpFromDate.ClientID %>").get_selectedDate().format("dd-MMM-yyyy") +
                            "+P_TO_DATE=" + $find("<%= rdpToDate.ClientID %>").get_selectedDate().format("dd-MMM-yyyy");
                        var trdxParam = "+P_GRP_ID=" + $find("<%= ucGroupForGrid.ClientID %>" + "_rcbGroup").get_value() +
                                        "+P_REP_LOC_ID=" + $find("<%= ucReportingLocation.ClientID %>" + "_rcbReportingLocation").get_value() + 
                                        "+P_FROM_DATE=" + $find("<%= rdpFromDate.ClientID %>").get_selectedDate().format("dd-MMM-yyyy") +
                            "+P_TO_DATE=" + $find("<%= rdpToDate.ClientID %>").get_selectedDate().format("dd-MMM-yyyy");

                         //Added by Haris on  26-Aug-2020 Calling TelerikReport(CobraParticipantRep) from ReportWS
                        // If Show_Report_Button="Y" and Default_to_trdx ="Y(or)N"
                        // If NewTechnolgy and rdf radio buttons are created
                         if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                            var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                            var i;
                            for (i = 0; i < radioLength; i++) {
                                if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                    if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                        PageMethods.RunCobraParticipantReport(trdxParam, RunReportSuccess, RunReportFailure);
                                        break;
                                    }
                                    else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                        wsBackStage.GetReportFileName("cobra_participant_rep", "PDF", paramList, RunReportSuccess, RunReportFailure);
                                        break;
                                    }
                                }
                            }
                        }
                        //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"
                        else {
                            if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                                wsBackStage.GetReportFileName("cobra_participant_rep", "PDF", paramList, RunReportSuccess, RunReportFailure);
                            }
                            else {
                                PageMethods.RunCobraParticipantReport(trdxParam, RunReportSuccess, RunReportFailure);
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
                    $find('<%= ralpParticipantsReport.ClientID %>').hide('<%= tblParticipantsReport.ClientID %>');
                }

                function RunReportFailure(retval) {
                    $find('<%= ralpParticipantsReport.ClientID %>').hide('<%= tblParticipantsReport.ClientID %>');
                    alert(retval.get_message())
                }

                function getRadWindow() {
                    var oWindow = null;
                    if (window.radWindow)
                        oWindow = window.radWindow;
                    else if (window.frameElement.radWindow)
                        oWindow = window.frameElement.radWindow;
                    return oWindow;
                }             
                
                // -- End                

            </script>
        </telerik:RadScriptBlock>
        <table id="tblParticipantsReport" runat="server">
            <tr>
                <td>
                    <table>
                        <tr>
                            <td valign="top" width="100px">
                                <asp:Label ID="lblGrpNum" runat="server" Text="Group Number"></asp:Label>
                            </td>
                            <td valign="top" width="170px">
                                <UC:ucGroupForGrid ID="ucGroupForGrid" runat="server" />
                            </td>
                            <td valign="top" width="300px">
                                <telerik:RadTextBox ID="rtbGrpName" runat="server" ReadOnly="true" width="300px"
                                    onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey" >
                                </telerik:RadTextBox>
                            </td>
                        </tr>
                        <tr>
                            <td valign="top" width="100px">
                                <asp:Label ID="lblLocation" runat="server" Text="Location"></asp:Label>
                            </td>
                            <td valign="top" width="170px">
                                <UC:ucReportingLocation ID="ucReportingLocation" runat="server" />
                            </td>
                            <td valign="top" width="300px">
                                <telerik:RadTextBox ID="rtbLocationDesc" runat="server" ReadOnly="true" width="300px"
                                    onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey" >
                                </telerik:RadTextBox>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>  
            <tr>
                <td>
                <table>
                <tr>
                <td valign="top" width="100px">
                    <asp:Label ID="lblFromDate" runat="server" Text="From Date">
                    </asp:Label>
                </td>
                <td valign="top" width="170px">
                    <telerik:RadDatePicker ID="rdpFromDate" runat="server" Width="100px" MinDate="1800-01-01"
                        MaxDate="3000-01-01">
                        <DateInput ID="diFromDate" runat="server" DateFormat="MM-dd-yyyy" TabIndex="3" ClientEvents-OnKeyPress="RestrictEnterKey">
                        </DateInput>
                    </telerik:RadDatePicker>
                    <asp:Label ID="lblFromDateStar" runat="server" ForeColor="Red" Text="*"></asp:Label>
                    <br />
                    <asp:RequiredFieldValidator ID="rfvFromDate" runat="server" ErrorMessage="Please select From Date"
                        ForeColor="Red" ControlToValidate="rdpFromDate" Display="Dynamic" ValidationGroup="vgParticipantReport">
                    </asp:RequiredFieldValidator>
                </td>
                <td valign="top" width="25px">
                    <asp:Label ID="lblToDate" runat="server" Text="To" width="25px">
                    </asp:Label>
                </td>
                <td valign="top" width="300px">
                    <telerik:RadDatePicker ID="rdpToDate" runat="server" Width="100px" MinDate="1800-01-01"
                        MaxDate="3000-01-01">
                        <DateInput ID="diToDate" runat="server" DateFormat="MM-dd-yyyy" TabIndex="4" ClientEvents-OnKeyPress="RestrictEnterKey">
                        </DateInput>
                    </telerik:RadDatePicker>
                    <asp:Label ID="lblToDateStar" runat="server" ForeColor="Red" Text="*"></asp:Label>
                    <br />
                    <asp:RequiredFieldValidator ID="rfvToDate" runat="server" ErrorMessage="Please select To Date"
                        ForeColor="Red" ControlToValidate="rdpToDate" Display="Dynamic" ValidationGroup="vgParticipantReport">
                    </asp:RequiredFieldValidator>
                    <asp:CompareValidator ID="cmpareTodate" runat="server" ControlToCompare="rdpFromDate"
                            ValidationGroup="vgParticipantReport" ErrorMessage="To date should be greater than From date."
                            ForeColor="Red" ControlToValidate="rdpToDate" Operator="GreaterThanEqual" Display="Dynamic">
                    </asp:CompareValidator>
                </td>
            </tr>
                </table>
                </td></tr>
                <tr>
                    <td></td>
                </tr>
            <tr>
               <td valign="top" align="center">
                    <telerik:RadButton ID="rbGenerateReport" runat="server" TabIndex="5" AutoPostBack="false"
                        ValidationGroup="vgParticipantReport" Text="Generate Report" ToolTip="Enter value for Generate Report" OnClientClicking="rbPrint_OnClientClicking">
                    </telerik:RadButton>
                </td>
            </tr>
        </table>
        <asp:HiddenField ID="hfParam" runat="server" />
         <asp:HiddenField ID="hfDefaultToTrdx" runat="server" Value="" />
        <telerik:RadButton ID="rbFile" runat="server" Style="display: none;" />
    </div>
    </form>
</body>
</html>
