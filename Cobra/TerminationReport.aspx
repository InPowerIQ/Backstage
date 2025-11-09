<%@ Page Language="VB" AutoEventWireup="false" CodeFile="TerminationReport.aspx.vb"
    Inherits="Cobra_TerminationReport" %>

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
    <form id="fmTerminationReport" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmTerminationReport" runat="server" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
                </asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpTerminationReport" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadScriptBlock ID="rsbTerminationReport" runat="server">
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

                function rcbGroup_SelectedIndexChanged(sender, args) {
                    if (sender.get_selectedItem() != null) {
                        $find("<%= rtbGroupName.ClientID %>").set_value(args.get_item().get_attributes().getAttribute("name"));
                        var grp_id = sender.get_selectedItem().get_value();
                        document.getElementById("<%= hfGrpID.ClientID %>").value = grp_id;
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
                        document.getElementById("<%= hfGrpID.ClientID %>").value = "";
                        document.getElementById("<%=ucReportingLocation.ClientID %>" + "_hfGroupID").value = "";
                        var combo = $find("<%=ucReportingLocation.ClientID %>" + "_rcbReportingLocation");
                        combo.clearSelection();
                        combo.get_items().clear();
                        combo.commitChanges();
                        $find("<%= rtbDescription.ClientID %>").set_value("");
                    }
                }

                function rcbReportingLocation_SelectedIndexChanged(sender, args) {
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
                //Added by Nandhinidevi(25-oct-16)
                //Added - Calling TelerikReport (Calling CobraTerminationReport) from ReportWS 26-Feb-2020 Bilal J
                // If Show_Report_Button="Y" and Default_to_trdx ="Y(or)N"
                // If NewTechnolgy and rdf radio buttons are created 
                function rbViewPDF_OnClientClicking(sender, args) {                       
                    if (!Page_ClientValidate("valDate")) {
                        return false;
                    }
                    else {
                        $find('<%= ralpTerminationReport.ClientID %>').show('<%= tblTerminationRep.ClientID %>');
                        var reportname = "cobra_term_rep";
                        if (document.getElementById("<%= cbConsGrpOnly.ClientID%>").checked == true) {
                            cbConsGrpOnly = "Y";
                        }
                        else {
                            cbConsGrpOnly = "N";
                        }
                        var paramlist = "+P_REP_LOC_ID=" + $find("<%= ucReportingLocation.ClientID%>_rcbReportingLocation").get_value() +
                            "+P_GRP_ID=" + $find("<%= ucGroupForGrid.ClientID%>_rcbGroup").get_value() +
                            "+P_FROM_DATE=" + $find("<%= rdpFromDate.ClientID%>").get_selectedDate().format("dd-MMM-yyyy") +
                            "+P_TO_DATE=" + $find("<%= rdpToDate.ClientID%>").get_selectedDate().format("dd-MMM-yyyy") +
                            "+P_CONS_GROUP_FLAG=" + cbConsGrpOnly;
                        var trdxParamList = paramlist + "+P_FOR_EXCEL=N";
                        var reportformat = "PDF";
                        if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                            var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                            var i;
                            for (i = 0; i < radioLength; i++) {
                                if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                    if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                        PageMethods.RunCobraTerminationReport(trdxParamList, reportformat, GetReportFileNameSuccess, GetReportFileNameFailure);
                                        break;
                                    }
                                    else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                        wsBackStage.GetReportFileName(reportname, "PDF", paramlist, GetReportFileNameSuccess, GetReportFileNameFailure);
                                        break;
                                    }
                                }
                            }
                        }
                        //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"
                        else {
                            if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                                wsBackStage.GetReportFileName(reportname, "PDF", paramlist, GetReportFileNameSuccess, GetReportFileNameFailure);
                            }
                            else {
                                PageMethods.RunCobraTerminationReport(trdxParamList, reportformat, GetReportFileNameSuccess, GetReportFileNameFailure);
                            }
                        }
                    }
                }

                function rbViewXLS_OnClientClicking(sender, args) {                    
                    if (!Page_ClientValidate("valDate")) { 
                        return false;
                    }
                    else {
                        $find('<%= ralpTerminationReport.ClientID %>').show('<%= tblTerminationRep.ClientID %>');
                        var reportname = "cobra_term_rep_xls";
                        if (document.getElementById("<%= cbConsGrpOnly.ClientID%>").checked == true) {
                            cbConsGrpOnly = "Y";
                        }
                        else {
                            cbConsGrpOnly = "N"; 
                        }
                        var paramlist = "+P_REP_LOC_ID=" + $find("<%= ucReportingLocation.ClientID%>_rcbReportingLocation").get_value() +
                            "+P_GRP_ID=" + $find("<%= ucGroupForGrid.ClientID%>_rcbGroup").get_value() +
                            "+P_FROM_DATE=" + $find("<%= rdpFromDate.ClientID%>").get_selectedDate().format("dd-MMM-yyyy") +
                            "+P_TO_DATE=" + $find("<%= rdpToDate.ClientID%>").get_selectedDate().format("dd-MMM-yyyy") +
                            "+P_CONS_GROUP_FLAG=" + cbConsGrpOnly;
                        var trdxParamList = paramlist + "+P_FOR_EXCEL=Y";
                        var reportformat = "XLS";
                        //Added - Calling TelerikReport (Calling CobraTerminationReport) from ReportWS 23-Sep-2019 Praveen Kumar S and Bilal J on 26-Feb-2020
                        // If Show_Report_Button="Y" and Default_to_trdx ="Y(or)N"
                        // If NewTechnolgy and rdf radio buttons are created                        
                        if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                            var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                            var i;
                            for (i = 0; i < radioLength; i++) {
                                if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                    if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                        PageMethods.RunCobraTerminationReport(trdxParamList, reportformat, GetReportFileNameSuccess, GetReportFileNameFailure);
                                        break;
                                    }
                                    else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                        wsBackStage.GetReportFileName(reportname, "DELIMITEDDATA", paramlist, GetReportFileNameSuccess, GetReportFileNameFailure);
                                        break;
                                    }
                                }
                            }
                        }
                        //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"
                        else {
                            if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                                wsBackStage.GetReportFileName(reportname, "DELIMITEDDATA", paramlist, GetReportFileNameSuccess, GetReportFileNameFailure);
                            }
                            else {
                                PageMethods.RunCobraTerminationReport(trdxParamList, reportformat, GetReportFileNameSuccess, GetReportFileNameFailure);
                            }
                        }
                    }
                }

                function GetReportFileNameSuccess(retVal) {
                    retVal = retVal.split("|");
                    if (retVal[0] == "SUCCESS") {
                        document.getElementById("<%= hfReportName.ClientID %>").value = retVal[1];
                        $find("<%= rbFile.ClientID %>").click();
                    }
                    else {
                        alert(retVal[1]);
                    }
                    $find('<%= ralpTerminationReport.ClientID %>').hide('<%= tblTerminationRep.ClientID %>');
                }

                function GetReportFileNameFailure(result) {
                    $find('<%= ralpTerminationReport.ClientID %>').hide('<%= tblTerminationRep.ClientID %>');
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
        <table id="tblTerminationRep" runat="server">
            <tr>
                <td>
                    <table id="tblTerminationReport" runat="server">
                        <tr>
                            <td valign="middle">
                                <asp:Label ID="lblFromDate" runat="server" Text="From Date">
                                </asp:Label>
                            </td>
                            <td width="180px" align="left" valign="middle">
                                <telerik:RadDatePicker ID="rdpFromDate" runat="server" CssClass="rsAdvDatePicker"
                                    MinDate="1900-01-01" DateInput-DateFormat="MM-dd-yyyy" Calendar-ShowRowHeaders="false"
                                    Width="100px">
                                    <DateInput ID="diFromDate" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                        TabIndex="1">
                                    </DateInput>
                                </telerik:RadDatePicker>
                                <asp:Label ID="lblFrmDate" runat="server" ForeColor="Red" Text="*"></asp:Label>
                            </td>
                            <td valign="middle">
                                <asp:Label ID="lblToDate" runat="server" Text="To Date"></asp:Label>
                            </td>
                            <td valign="middle">
                                <telerik:RadDatePicker ID="rdpToDate" runat="server" CssClass="rsAdvDatePicker" MinDate="1900-01-01"
                                    DateInput-DateFormat="MM-dd-yyyy" Calendar-ShowRowHeaders="false" Width="100px">
                                    <DateInput ID="diToDate" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                        TabIndex="2">
                                    </DateInput>
                                </telerik:RadDatePicker>
                                <asp:Label ID="lblTDate" runat="server" ForeColor="Red" Text="*"></asp:Label>
                            </td>
                        </tr>
                        <tr>
                            <td>
                            </td>
                            <td>
                                <asp:RequiredFieldValidator ID="rfvFromDate" runat="server" ControlToValidate="rdpFromDate"
                                    Display="Dynamic" ErrorMessage=" Please select From Date" ForeColor="Red" ValidationGroup="valDate">
                                </asp:RequiredFieldValidator>
                            </td>
                            <td>
                            </td>
                            <td>
                                <asp:RequiredFieldValidator ID="rfvToDate" runat="server" ControlToValidate="rdpToDate"
                                    Display="Dynamic" ErrorMessage=" Please select To Date" ForeColor="Red" ValidationGroup="valDate">
                                </asp:RequiredFieldValidator>
                                <asp:CompareValidator ID="cvToDate" runat="server" ControlToValidate="rdpToDate"
                                    ForeColor="Red" Display="Dynamic" Type="Date" Operator="GreaterThanEqual" ControlToCompare="rdpFromDate"
                                    ErrorMessage="To Date should be greater than From Date" ValidationGroup="valDate">
                                </asp:CompareValidator>
                            </td>
                        </tr>
                        <tr>
                            <td valign="top">
                                <asp:Label ID="lblGroupNumber" runat="server" Text="Group Number">
                                </asp:Label>
                            </td>
                            <td valign="top">
                                <UC:ucGroupForGrid ID="ucGroupForGrid" runat="server" />
                            </td>
                            <td valign="top">
                                <asp:Label ID="lblName" runat="server" Text="Name"></asp:Label>
                            </td>
                            <td valign="top">
                                <telerik:RadTextBox ID="rtbGroupName" runat="server" ReadOnly="true" Width="300px"
                                    onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                                </telerik:RadTextBox>
                            </td>
                        </tr>
                        <tr>
                            <td valign="top">
                                <asp:Label ID="lblReportingLocation" runat="server" Text="Location"></asp:Label>
                            </td>
                            <td valign="top">
                                <UC:ucReportingLocation ID="ucReportingLocation" runat="server" />
                            </td>
                            <td valign="top">
                                <asp:Label ID="lblDescription" runat="server" Text="Name"></asp:Label>
                            </td>
                            <td valign="top">
                                <telerik:RadTextBox ID="rtbDescription" runat="server" ReadOnly="true" Width="300px"
                                    onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                                </telerik:RadTextBox>
                            </td>
                        </tr>
                    </table>
                    <table width="499px">
                        <tr>
                            <td valign="top" style="white-space: nowrap">
                                <asp:CheckBox ID="cbConsGrpOnly" runat="server" Text="Consolidated Group Only ?"
                                    TabIndex="5" onkeydown="return (event.keyCode != 13);" />
                            </td>
                        </tr>
                        <tr>
                            <td valign="top" style="padding-left: 235px">
                                <telerik:RadButton ID="rbViewPDF" runat="server" Text="View in PDF" AutoPostBack="false"
                                    ValidationGroup="valDate" TabIndex="6" OnClientClicking="rbViewPDF_OnClientClicking">
                                </telerik:RadButton>
                                <telerik:RadButton ID="rbViewXLS" runat="server" Text="View in XLS" AutoPostBack="false"
                                    ValidationGroup="valDate" TabIndex="7" OnClientClicking="rbViewXLS_OnClientClicking">
                                </telerik:RadButton>
                            </td>
                        </tr>
                    </table>
                    <table>
                        <tr>
                            <td>
                                <asp:HiddenField ID="hfGrpID" runat="server" />
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
        </table>
        <telerik:RadButton ID="rbFile" runat="server" Style="display: none;">
        </telerik:RadButton>
        <asp:HiddenField ID="hfReportName" runat="server" />
         <asp:HiddenField ID="hfDefaultToTrdx" runat="server" Value="" />
    </div>
    </form>
</body>
</html>
