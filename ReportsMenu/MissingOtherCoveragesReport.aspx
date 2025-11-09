  <%@ Page Language="VB" AutoEventWireup="false" CodeFile="MissingOtherCoveragesReport.aspx.vb"
    Inherits="ReportsMenu_MissingOtherCoveragesReport" %>

<%@ Register Src="~/Tools/ucGroupForGrid.ascx" TagName="ucGroupForGrid" TagPrefix="uc" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmMissingOtherCoveragesReport" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmMissingOtherCoveragesReport" runat="server" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
                </asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpMissingOtherCoveragesReport" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadScriptBlock ID="rsbMissingOtherCoveragesReport" runat="server">
            <script type="text/javascript" language="javascript">
                var alertFlag = "YES"

                function pageLoad() {
                    $(document).ready(function () { $("input").attr("autocomplete", "off"); });
                }

                function RestrictEnterKey(sender, args) {
                    if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13)) {
                        args.set_cancel(true);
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

                function OnClientKeyPressing(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        if (args.get_domEvent().keyCode == "9") {
                            sender.set_value(sender.get_highlightedItem().get_value());
                        }
                    }
                }

                function Group_SelectedIndexChanged(sender, args) {
                    if (sender.get_selectedItem() != null) {
                        $find("<%= rtbGrpName.ClientID %>").set_value(sender.get_selectedItem().get_attributes().getAttribute("name"));
                        var combo = $find("<%=rcbReportingLocation.ClientID %>");
                        combo.clearSelection();
                        combo.get_items().clear();
                        $find("<%= rtbLocationDesc.ClientID %>").set_value("");
                    }
                }

                function Group_OnClientDropDownClosed(sender, args) {
                    if (sender.get_value() == "") {
                        $find("<%= rtbGrpName.ClientID %>").set_value("");
                        var combo = $find("<%=rcbReportingLocation.ClientID %>");
                        combo.clearSelection();
                        combo.get_items().clear();
                        $find("<%= rtbLocationDesc.ClientID %>").set_value("");
                    }
                }

                function rcbReportingLocation_OnClientItemsRequesting(sender, args) {
                    sender.trackChanges();
                    args.get_context()["matchStr"] = sender.get_text();
                    args.get_context()["grp_id"] = $find("<%= ucGroupForGrid.ClientID %>" + "_rcbGroup").get_value();
                }

                function rcbReportingLocation_OnClientItemsRequested(sender, args) {
                    if (sender.get_items().get_count() != 0) {
                        if (sender.get_items().getItem(0).get_text() != "Error" && sender.get_items().getItem(0).get_text() != "Session Expired") {
                            sender.commitChanges();
                        }
                        else if (sender.get_items().getItem(0).get_text() == "Session Expired") {
                            sender.get_items().clear();
                            sender.hideDropDown();
                            if (alertFlag == "YES") {
                                alertFlag = "NO";
                                alert("Session Expired");
                                return false;
                            }
                        }
                        else {
                            if (sender.get_items().getItem(0).get_text() == "Error") {
                                sender.hideDropDown();
                                if (alertFlag == "YES") {
                                    alertFlag = "NO";
                                    alert(sender.get_items().getItem(0).get_attributes().getAttribute("ErrorMsg"));
                                    sender.get_items().clear();
                                    return false;
                                }
                            }
                        }
                    }
                }

                function rcbReportingLocation_OnClientSelectedIndexChanged(sender, args) {
                    if (sender.get_selectedItem() != null) {
                        $find("<%= rtbLocationDesc.ClientID %>").set_value(sender.get_selectedItem().get_attributes().getAttribute("description"));
                    }
                }

                function rcbReportingLocation_OnClientDropDownClosed(sender, args) {
                    if (sender.get_value() == "") {
                        $find("<%= rtbLocationDesc.ClientID %>").set_value("");
                    }
                }

                function rbPrint_OnClientClicked(sender, args) {       
                    $find('<%= ralpMissingOtherCoveragesReport.ClientID %>').show('<%= tblMissingOtherCoveragesReport.ClientID %>');
                    var Asofdate = "";
                    if ($find("<%=rdpAsOfDate.ClientID %>").get_selectedDate() != null) {
                        Asofdate = $find("<%=rdpAsOfDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                    }
                    var param = "+P_GRP_ID=" + $find("<%= ucGroupForGrid.ClientID %>" + "_rcbGroup").get_value() + "+P_REP_LOC_ID=" + $find("<%= rcbReportingLocation.ClientID %>").get_value() + "+P_AS_OF_DATE=" + Asofdate;                   
                     // If Show_Report_Button="Y" and Default_to_trdx ="Y(or)N"
                    // If NewTechnolgy and rdf radio buttons are created
                    if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                        var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                        var i;
                        for (i = 0; i < radioLength; i++) {
                            if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                    PageMethods.RunOthCvgMissingRptReport(param, RunReportSuccess, RunReportFailure);
                                    break;
                                }
                                else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                    wsBackStage.GetReportFileName("oth_cvg_missing_rpt", "PDF", param, RunReportSuccess, RunReportFailure);
                                    break;
                                }
                            }
                        }
                    }
                    //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"
                    else {
                        if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                            wsBackStage.GetReportFileName("oth_cvg_missing_rpt", "PDF", param, RunReportSuccess, RunReportFailure);
                        }
                        else {
                            PageMethods.RunOthCvgMissingRptReport(param, RunReportSuccess, RunReportFailure);
                        }
                    }
                }

                function RunReportSuccess(returnMsg) {
                    if (returnMsg.split("|")[0] == "SUCCESS") {
                        document.getElementById("<%= hfparam.ClientID %>").value = returnMsg.split("|")[1];
                        $find("<%= rbfile.ClientID  %>").click();
                    }
                    else {
                        alert(returnMsg.split("|")[0]);
                    }
                    $find('<%= ralpMissingOtherCoveragesReport.ClientID %>').hide('<%= tblMissingOtherCoveragesReport.ClientID %>');
                }

                function RunReportFailure(returnMsg) {
                    $find('<%= ralpMissingOtherCoveragesReport.ClientID %>').hide('<%= tblMissingOtherCoveragesReport.ClientID  %>');
                    alert(returnMsg.get_message());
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
        <table id="tblMissingOtherCoveragesReport" runat="server" widh="70%">
            <tr>
                <td>
                    <table id="tblMissingReport" runat="server">
                        <tr>
                            <td valign="top">
                                <asp:Label ID="lblGroup" runat="server" Text="Group" wrap="false">
                                </asp:Label>
                            </td>
                            <td valign="top" width="170px">
                                <uc:ucGroupForGrid ID="ucGroupForGrid" runat="server" />
                            </td>
                            <td valign="top">
                                <telerik:RadTextBox ID="rtbGrpName" runat="server" ReadOnly="true" Width="350px"
                                    onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                                </telerik:RadTextBox>
                            </td>
                        </tr>
                        <tr>
                            <td valign="top">
                                <asp:Label ID="lblRepLocation" runat="server" Text="Location"></asp:Label>
                            </td>
                            <td valign="top">
                                <telerik:RadComboBox ID="rcbReportingLocation" runat="server" MarkFirstMatch="true"
                                    Filter="StartsWith" ChangeTextOnKeyBoardNavigation="true" HighlightTemplatedItems="true"
                                    Width="150px" DropDownWidth="560px" EnableLoadOnDemand="true" AutoPostBack="false"
                                    TabIndex="2" AppendDataBoundItems="true" OnClientSelectedIndexChanged="rcbReportingLocation_OnClientSelectedIndexChanged"
                                    OnClientKeyPressing="OnClientKeyPressing" OnClientItemsRequesting="rcbReportingLocation_OnClientItemsRequesting"
                                    OnClientItemsRequested="rcbReportingLocation_OnClientItemsRequested" OnClientDropDownClosed="rcbReportingLocation_OnClientDropDownClosed">
                                    <HeaderTemplate>
                                        <table>
                                            <tr>
                                                <td align="left" style="width: 150px; vertical-align: top">
                                                    <asp:Label ID="lblLocation" runat="server" Text="Location"></asp:Label>
                                                </td>
                                                <td align="left" style="vertical-align: top">
                                                    <asp:Label ID="lblDescription" runat="server" Text="Description"></asp:Label>
                                                </td>
                                            </tr>
                                        </table>
                                    </HeaderTemplate>
                                    <ClientItemTemplate>
                                        <table>
                                            <tr>
                                                <td align="left" style="width:150px; vertical-align: top">
                                                    #= Text #
                                                </td>
                                                <td align="left" >
                                                    #= Attributes.description #
                                                </td>
                                            </tr>
                                        </table>
                                    </ClientItemTemplate>
                                    <WebServiceSettings Path="MissingOtherCoveragesReport.aspx" Method="GetReportingLocation">
                                    </WebServiceSettings>
                                </telerik:RadComboBox>
                            </td>
                            <td valign="top">
                                <telerik:RadTextBox ID="rtbLocationDesc" runat="server" ReadOnly="true" Width="350px"
                                    onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                                </telerik:RadTextBox>
                            </td>
                        </tr>
                        <tr>
                            <td valign="top">
                                <asp:Label ID="lblAsOfDate" runat="server" Text="Active As Of: ">
                                </asp:Label>
                            </td>
                            <td valign="top">
                                <telerik:RadDatePicker ID="rdpAsOfDate" runat="server" CssClass="rsAdvDatePicker"
                                    MinDate="01-01-1990" Calendar-ShowRowHeaders="false" Width="105px" MaxDate="12-31-3000">
                                    <DateInput ID="diAsof" runat="server" TabIndex="3" DateFormat="MM-dd-yyyy" ClientEvents-OnKeyPress="RestrictEnterKey">
                                    </DateInput>
                                </telerik:RadDatePicker>
                            </td>
                            <td>
                            </td>
                        </tr>
                        <tr>
                            <td>
                            </td>
                            <td>
                            </td>
                            <td height="30px" align="right">
                                <telerik:RadButton ID="rbPrint" runat="server" TabIndex="4" Text="Print" OnClientClicked="rbPrint_OnClientClicked">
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
                    <asp:HiddenField ID="hfparam" runat="server" />
                    <telerik:RadButton ID="rbfile" runat="server" Style="display: none;">
                    </telerik:RadButton>
                    <asp:HiddenField ID="hfReportName" runat="server" Value="" />
                    <asp:HiddenField ID="hfDefaultToTrdx" runat="server" Value="" />
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
