<%@ Page Language="VB" AutoEventWireup="false" CodeFile="PlanRates.aspx.vb" Inherits="Cobra_PlanRates" %>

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
    <form id="frmplanRates" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmPlanRates" runat="server" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js" />
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js" />
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js" />
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxManager ID="ramPlanRates" runat="server">
        </telerik:RadAjaxManager>
        <telerik:RadAjaxLoadingPanel ID="ralpPlanRates" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadScriptBlock ID="rsbPlanRates" runat="server">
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

                function rcbGroup_SelectedIndexChanged(sender, args) {
                    if (sender.get_selectedItem() != null) {
                        $find("<%= rtbGroupName.ClientID %>").set_value(sender.get_selectedItem().get_attributes().getAttribute("name"));
                        var grp_id = sender.get_selectedItem().get_value();
                        document.getElementById("<%= hfGrpID.ClientID %>").value = grp_id;
                        document.getElementById("<%=ucReportingLocation.ClientID %>" + "_hfGroupID").value = grp_id;
                        document.getElementById("<%= hfGrpNum.ClientID %>").value = sender.get_text();
                        var combo = $find("<%=ucReportingLocation.ClientID %>" + "_rcbReportingLocation");
                        combo.clearSelection();
                        combo.clearItems();
                        combo.commitChanges();
                        $find("<%= rtbDescription.ClientID %>").set_value("");
                    }
                }

                function rcbGroup_DropDownClosed(sender, args) {
                    if (sender.get_value() == "") {
                        $find("<%= rtbGroupName.ClientID %>").set_value("");
                        document.getElementById("<%= hfGrpID.ClientID %>").value = "";
                        document.getElementById("<%=ucReportingLocation.ClientID %>" + "_hfGroupID").value = "";
                        document.getElementById("<%= hfGrpNum.ClientID %>").value = "";
                        var combo = $find("<%=ucReportingLocation.ClientID %>" + "_rcbReportingLocation");
                        combo.clearSelection();
                        combo.clearItems();
                        combo.commitChanges();
                        $find("<%= rtbDescription.ClientID %>").set_value("");
                    }
                }

                function rcbReportingLocation_SelectedIndexChanged(sender, args) {
                    if (sender.get_selectedItem() != null) {
                        document.getElementById("<%= hfLocationId.ClientID %>").value = sender.get_value();
                        $find("<%= rtbDescription.ClientID %>").set_value(sender.get_selectedItem().get_attributes().getAttribute("description"));
                    }
                }

                function rcbReportingLocation_DropDownClosed(sender, args) {
                    if (sender.get_value() == "") {
                        $find("<%= rtbDescription.ClientID %>").set_value("");
                        document.getElementById("<%= hfLocationId.ClientID %>").value = "";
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

                function rbReport_OnClientClicking(sender, args) {
                    if (document.getElementById("<%= hfGrpID.ClientID %>").value == "") {
                        alert("is not a TPA Administered COBRA Group");
                        args.set_cancel(true);
                    }
                    else {
                        PageMethods.GetTPAGroup(document.getElementById("<%= hfGrpID.ClientID %>").value, GetGrpSuccess, GrtGroupFailure);
                    }
                }

                function GetGrpSuccess(retMsg) {
                    if (retMsg.split("|")[0] == "SUCCESS") {
                        if (retMsg.split("|")[1] == "0") {
                            var alertMsg = document.getElementById("<%= hfGrpNum.ClientID %>").value + " is not a TPA Administered COBRA Group ";
                            alert(alertMsg);
                            return false;
                        }
                        else {
                            $find('<%= ralpPlanRates.ClientID %>').show('<%= tblPlanRates.ClientID %>');
                            var p_rep_loc_id = document.getElementById("<%= hfLocationId.ClientID %>").value;
                            var p_grp_id = document.getElementById("<%= hfGrpId.ClientID %>").value;
                            var Asofdate = "";
                            if ($find("<%= rdpAsofdate.ClientID %>").get_selectedDate() != null) {
                                Asofdate = $find("<%= rdpAsofdate.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                            }
                            var paramlist = "+P_REP_LOC_ID=" + p_rep_loc_id + "+P_GRP_ID=" + p_grp_id + "+P_ASOFDATE=" + Asofdate;
                            // Added by Kowsalya L on 09-12-2019 Calling TelerikReport (CobraPlanRateListReport) From ReportsWS 
                            // If Show_Report_Button="Y" and Default_to_trdx ="Y(or)N"
                            // If NewTechnolgy and rdf radio buttons are created
                            if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                                var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                                var i;
                                for (i = 0; i < radioLength; i++) {
                                    if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                        if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                            PageMethods.RunCobraPlanRateListReport(paramlist, GetReportFileNameSuccess, GetReportFileNameFailure);
                                            break;
                                        }
                                        else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                            wsBackStage.GetReportFileName("plan_rate_list", "PDF", paramlist, GetReportFileNameSuccess, GetReportFileNameFailure);
                                            break;
                                        }
                                    }
                                }
                            }
                            //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"
                            else {
                                if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                                    wsBackStage.GetReportFileName("plan_rate_list", "PDF", paramlist, GetReportFileNameSuccess, GetReportFileNameFailure);
                                }
                                else {
                                    PageMethods.RunCobraPlanRateListReport(paramlist, GetReportFileNameSuccess, GetReportFileNameFailure);
                                }
                            }

                        }
                    }
                    else {
                        alert(retMsg.split("|")[1]);
                        return false;
                    }
                }

                function GrtGroupFailure(result) {
                    alert(result.get_message());
                    return false
                }

                function GetReportFileNameSuccess(retval) {
                    if (retval.split("|")[0] == "SUCCESS") {
                        document.getElementById("<%= hfReportName.ClientID %>").value = retval.split("|")[1];
                        $find("<%= rbFile.ClientID %>").click();
                    }
                    else {
                        alert(retval.split("|")[1]);
                        return false;
                    }
                    $find('<%= ralpPlanRates.ClientID %>').hide('<%= tblPlanRates.ClientID %>');
                }

                function GetReportFileNameFailure(retVal) {
                    $find('<%= ralpPlanRates.ClientID %>').hide('<%= tblPlanRates.ClientID %>');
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
        <table id="tblPlanRates" runat="server">
            <tr>
                <td>
                    <table>
                        <tr>
                            <td valign="middle">
                                <asp:Label ID="lblGroupNumber" runat="server" Text="Group Number">
                                </asp:Label>
                            </td>
                            <td valign="top" width="170px">
                                <uc:ucGroupForGrid ID="ucGroupForGrid" runat="server" />
                            </td>
                            <td valign="top">
                                <telerik:RadTextBox ID="rtbGroupName" runat="server" ReadOnly="true" Width="300px"
                                    onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                                </telerik:RadTextBox>
                            </td>
                        </tr>
                        <tr>
                            <td valign="middle">
                                <asp:Label ID="lblLocation" runat="server" Text="Location">
                                </asp:Label>
                            </td>
                            <td valign="top">
                                <uc:ucReportingLocation ID="ucReportingLocation" runat="server" />
                            </td>
                            <td valign="top">
                                <telerik:RadTextBox ID="rtbDescription" runat="server" ReadOnly="true" Width="300px"
                                    onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                                </telerik:RadTextBox>
                            </td>
                        </tr>
                        <tr>
                            <td valign="middle">
                                <asp:Label ID="lblASoFDate" runat="server" Text="As on Date"></asp:Label>
                            </td>
                            <td valign="top">
                                <telerik:RadDatePicker ID="rdpAsofdate" runat="server" CssClass="rsAdvDatePicker"
                                    MinDate="1900-01-01" DateInput-DateFormat="MM-dd-yyyy" Calendar-ShowRowHeaders="false"
                                    Width="100px">
                                    <DateInput ID="diFromdate" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                        TabIndex="3">
                                    </DateInput>
                                </telerik:RadDatePicker>
                            </td>
                        </tr>
                    </table>
                    <table>
                        <tr>
                            <td width="565px" align="right" valign="top">
                                <telerik:RadButton ID="rbReport" runat="server" Text="Generate Report" TabIndex="4"
                                    OnClientClicking="rbReport_OnClientClicking" AutoPostBack="false">
                                </telerik:RadButton>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
        </table>
        <table>
            <tr>
                <td>
                    <asp:HiddenField ID="hfReportName" runat="server" />
                    <asp:HiddenField ID="hfLocationId" runat="server" />
                    <asp:HiddenField ID="hfGrpNum" runat="server" />
                    <asp:HiddenField ID="hfGrpID" runat="server" />
                    <asp:HiddenField ID="hfDefaultToTrdx" runat="server" Value="" />
                </td>
                <telerik:RadButton ID="rbFile" runat="server" Style="display: none;">
                </telerik:RadButton>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
