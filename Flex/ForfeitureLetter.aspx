<%@ Page Language="VB" AutoEventWireup="false" CodeFile="ForfeitureLetter.aspx.vb"
    Inherits="Flex_ForfeitureLetter" %>

<%@ Register Src="~/Tools/ucGroupForGrid.ascx" TagName="ucGroupForGrid" TagPrefix="UC" %>
<%@ Register Src="~/Tools/ucCbPlanSearch.ascx" TagName="ucCbPlanSearch" TagPrefix="UC" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="fmForfeitureLtr" runat="server">
        <telerik:RadScriptManager ID="rsmForfeitureLetter" runat="server" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js"></asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js"></asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js"></asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpForfeitureLetter" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <div>
            <telerik:RadScriptBlock ID="rsbForfeitureLetter" runat="server">
                <script language="javascript" type="text/javascript">
                    function pageLoad() {
                        $(document).ready(function () { $("input").attr("autocomplete", "off"); });
                    }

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

                    function rcbGroup_OnClientTextChange(sender, args) {
                        var rcbGroup = $find("<%= ucGroupForGrid.ClientID %>" + "_rcbGroup");
                        var rcbPlans = $find("<%= ucCbPlanSearch.ClientID  %>" + "_rcbPlans");
                        if (rcbGroup.get_value() == "") {
                            $find("<%= rtbName.ClientID %>").set_value("");
                            document.getElementById("<%= hfGroupID.ClientID %>").value = "";
                            rcbPlans.set_text("");
                            rcbPlans.set_value("");
                            rcbPlans.get_items().clear();
                            $find("<%= rtbPlans.ClientID %>").set_value("");
                        }
                    }

                    function rcbGroup_OnClientSelectedIndexChanged(sender, args) {
                        if (sender.get_selectedItem() != null) {
                            $find("<%= rtbName.ClientID %>").set_value(sender.get_selectedItem().get_attributes().getAttribute("name"));
                        }
                        else {
                            $find("<%= rtbName.ClientID %>").set_value("");
                        }
                        document.getElementById("<%= hfGroupID.ClientID %>").value = sender.get_value();
                        document.getElementById("<%= ucCbPlanSearch.ClientID  %>" + "_hfGrpID").value = sender.get_value();
                        document.getElementById("<%= hfGroupID.ClientID %>").value = sender.get_value();
                        $find("<%= ucCbPlanSearch.ClientID %>" + "_rcbPlans").clearSelection();
                        $find("<%= ucCbPlanSearch.ClientID %>" + "_rcbPlans").get_items().clear();
                        $find("<%= rtbPlans.ClientID %>").set_value("");
                    }


                    function rcbPlans_OnClientSelectedIndexChanged(sender, args) {
                        if (sender.get_selectedItem() != null) {
                            $find("<%= rtbPlans.ClientID %>").set_value(sender.get_selectedItem().get_attributes().getAttribute("Descrip"));
                        }
                        else {
                            $find("<%= rtbPlans.ClientID %>").set_value("");
                        }
                    }

                    function rcbPlans_OnClientTextChange(sender, args) {
                        var rcbPlans = $find("<%= ucCbPlanSearch.ClientID %>" + "_rcbPlans");
                        if (rcbPlans.get_value() == "") {
                            $find("<%= rtbPlans.ClientID %>").set_value("");
                            document.getElementById("<%= hfPlanId.ClientID %>").value = "";
                        }
                    }

                    function OnClientKeyPressing(sender, args) {
                        if (sender.get_highlightedItem() != null) {
                            if ((args.get_domEvent().keyCode == "9") || (args.get_domEvent().keyCode == "13")) {
                                sender.set_value(sender.get_highlightedItem().get_value());

                            }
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

                    // Added by M.Ushanandhini on (11-11-2016)  To generate the Report -- Begin
                    function rbPrint_OnClientClicking(sender, args) {
                        $find("<%=ralpForfeitureLetter.ClientID%>").show("<%=tblForfeitureLetter.ClientID%>");
                        var IgnorePlan = document.getElementById("<%=cbIgnorePlan.ClientID %>").checked == true ? "Y" : "N";
                        var ParamList = "+P_GRP_ID=" + $find("<%=ucGroupForGrid.ClientID%>" + "_rcbGroup").get_value() + "+P_PLN_ID=" + $find("<%=ucCbPlanSearch.ClientID %>" + "_rcbPlans").get_value() + "+P_IGNORE_PLAN_TERM=" + IgnorePlan;
                        //Report Conversion
                        // If Show_Report_Button="Y" and Default_to_trdx ="Y(or)N"
                        // If NewTechnolgy and rdf radio buttons are created
                        if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                            var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                            var i;
                            for (i = 0; i < radioLength; i++) {
                                if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                    if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                        PageMethods.RunFlexRecapRepReport(ParamList, RunReportSuccess, RunReportFailure);
                                        break;
                                    }
                                    else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                        wsBackStage.GetReportFileName("flex_recap_rep", "PDF", ParamList, RunReportSuccess, RunReportFailure);
                                        break;
                                    }
                                }
                            }
                        }
                        //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"
                        else {
                            if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                                wsBackStage.GetReportFileName("flex_recap_rep", "PDF", ParamList, RunReportSuccess, RunReportFailure);
                            }
                            else {
                                PageMethods.RunFlexRecapRepReport(ParamList, RunReportSuccess, RunReportFailure);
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
                        $find("<%= ralpForfeitureLetter.ClientID %>").hide("<%= tblForfeitureLetter.ClientID %>");
                    }

                    function RunReportFailure(retval) {
                        $find("<%= ralpForfeitureLetter.ClientID %>").hide("<%= tblForfeitureLetter.ClientID %>");
                        alert(retval.get_message());
                    }
                    // End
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
            <table id="tblForfeitureLetter" runat="server" width="630px">
                <tr>
                    <td>
                        <table id="tblForfeitureltr" runat="server" width="90%" style="table-layout: fixed">
                            <tr valign="top">
                                <td style="width: 40px">
                                    <asp:Label ID="lblGroup" runat="server" Text="Group"></asp:Label>
                                </td>
                                <td style="width: 150px;">
                                    <UC:ucGroupForGrid ID="ucGroupForGrid" runat="server" />
                                </td>
                                <td style="width: 80px">
                                    <asp:Label ID="lblName" runat="server" Text="Name"></asp:Label>
                                </td>
                                <td>
                                    <telerik:RadTextBox ID="rtbName" ValidationGroup="vgForfeitureltr" runat="server"
                                        Width="320px" ReadOnly="True" MaxLength="40" onkeydown="PreventBackSpaceTemp(this, event);">
                                    </telerik:RadTextBox>
                                </td>
                            </tr>
                            <tr valign="top">
                                <td style="width: 11%">
                                    <asp:Label ID="lblPln" runat="server" Text="Plan"></asp:Label>
                                </td>
                                <td style="width: 20%">
                                    <UC:ucCbPlanSearch ID="ucCbPlanSearch" runat="server" />
                                </td>
                                <td>
                                    <asp:Label ID="lblDescription" runat="server" Text="Description"></asp:Label>
                                </td>
                                <td>
                                    <telerik:RadTextBox ID="rtbPlans" runat="server" Width="320px" MaxLength="60" ReadOnly="True"
                                        onkeydown="PreventBackSpaceTemp(this, event);">
                                    </telerik:RadTextBox>
                                </td>
                            </tr>
                            <tr valign="top" style="white-space: nowrap;">
                                <td>
                                    <asp:CheckBox ID="cbIgnorePlan" runat="server" TabIndex="3" Text="Ignore Plan Term/RunOut Days?" />
                                </td>
                            </tr>
                            <tr valign="top">
                                <td align="right" colspan="2">
                                    <telerik:RadButton ID="rbPrint" runat="server" ToolTip="Print" TabIndex="4" Text="Print" AutoPostBack="false"
                                        OnClientClicking="rbPrint_OnClientClicking" ValidationGroup="vgForfeitureltr">
                                    </telerik:RadButton>
                                </td>
                            </tr>
                        </table>
                    </td>
                </tr>
            </table>
            <asp:HiddenField ID="hfGroupID" runat="server" />
            <asp:HiddenField ID="hfPlanId" runat="server" />
            <asp:HiddenField ID="hfParam" runat="server" />
            <asp:HiddenField ID="hfDefaultToTrdx" runat="server" />
            <telerik:RadButton ID="rbFile" runat="server" Style="display: none" />
        </div>
    </form>
</body>
</html>
