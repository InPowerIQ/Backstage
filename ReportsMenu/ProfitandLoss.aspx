<%@ Page Language="VB" AutoEventWireup="false" CodeFile="ProfitandLoss.aspx.vb" Inherits="ReportsMenu_ProfitandLoss" %>

<%@ Register Src="~/Tools/ucGroupForGrid.ascx" TagName="ucGroupForGrid" TagPrefix="UC" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmProfitandLoss" runat="server">
    <telerik:RadScriptManager ID="rsmProfitandLoss" runat="server" EnablePageMethods ="true">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
            </asp:ScriptReference>
        </Scripts>
    </telerik:RadScriptManager>
    <telerik:RadAjaxLoadingPanel ID="ralpProfitandLoss" runat="server">
    </telerik:RadAjaxLoadingPanel>
    <telerik:RadAjaxManager ID="ramProfitandLoss" runat="server">
    </telerik:RadAjaxManager>
    <telerik:RadScriptBlock ID="rsbProfitandLoss" runat="server">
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

            function RestrictEnterKey(sender, args) {
                if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13)) {
                    args.set_cancel(true);
                }
            }

            function PreventBackspaceTemp(sender, e) {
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

            function FromGroup_SelectedIndexChanged(sender, args) {
                if (sender.get_selectedItem() != null) {
                    $find("<%= rtbGroupname.ClientID %>").set_value(sender.get_selectedItem().get_attributes().getAttribute("name"));
                }
            }

            function FromGroup_DropDownClosed(sender, args) {
                if (sender.get_value() == "") {
                    $find("<%= rtbGroupname.ClientID %>").set_value("");
                }
            }

            function ToGroup_SelectedIndexChanged(sender, args) {
                if (sender.get_selectedItem() != null) {
                    $find("<%= rtbGroupNum.ClientID %>").set_value(sender.get_selectedItem().get_attributes().getAttribute("name"));
                }
            }

            function ToGroup_DropDownClosed(sender, args) {
                if (sender.get_value() == "") {
                    $find("<%= rtbGroupNum.ClientID %>").set_value("");
                }
            }

            function rbReport_OnClientClicking(sender, args) {
                var FromGrpNum = $find(sender.get_id().replace("rbReport", "FromGroups_rcbGroup")).get_text().trim();
                var ToGrpNum = $find(sender.get_id().replace("rbReport", "ToGroups_rcbGroup")).get_text().trim();

                if (FromGrpNum != "" && ToGrpNum != "" && FromGrpNum.localeCompare(ToGrpNum) == 1) {
                    alert("Please check the Group Number Range");
                    args.set_cancel(true);
                }
                else {
                    $find("<%= ralpProfitandLoss.ClientID%>").show("<%= tblProfitandLoss.ClientID%>");
                    var fromgroup = $find("<%= FromGroups.ClientID%>" + "_rcbGroup")._text;
                    var togroup = $find("<%= ToGroups.ClientID%>" + "_rcbGroup")._text;
                    var fromearndate, toearndate, fromreceivedate, toreceivedate;
                    if ($find("<%= rdpEarnedDate.ClientID%>").get_selectedDate() != null && $find("<%= rdpEarnedTo.ClientID%>").get_selectedDate() != null) {
                        fromearndate = $find("<%= rdpEarnedDate.ClientID%>").get_selectedDate().format("dd-MMM-yy");
                        toearndate = $find("<%= rdpEarnedTo.ClientID%>").get_selectedDate().format("dd-MMM-yy");
                    }
                    else {
                        fromearndate = "";
                        toearndate = "";
                    }
                    if ($find("<%= rdpReceivedDate.ClientID%>").get_selectedDate() != null && $find("<%= rdpReceivedTo.ClientID%>").get_selectedDate() != null) {
                        fromreceivedate = $find("<%= rdpReceivedDate.ClientID%>").get_selectedDate().format("dd-MMM-yy");
                        toreceivedate = $find("<%= rdpReceivedTo.ClientID%>").get_selectedDate().format("dd-MMM-yy");
                    }
                    else {
                        fromreceivedate = "";
                        toreceivedate = "";
                    }
                    //Report Conversion
                    // If Show_Report_Button="Y" and Default_to_trdx ="Y(or)N"
                    // If NewTechnolgy and rdf radio buttons are created
                    if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                        var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                        var i;
                        for (i = 0; i < radioLength; i++) {
                            if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                    var trdxparamlist = "+P_FROM_GROUP_NUM=" + fromgroup + "+P_TO_GROUP_NUM=" + togroup + "+P_FROM_EARNED_DATE=" + fromearndate + "+P_TO_EARNED_DATE=" + toearndate + "+P_FROM_RECV_DATE=" + fromreceivedate + "+P_TO_RECV_DATE=" + toreceivedate;
                                    PageMethods.RunUwPremiumLagClaimReport(trdxparamlist, RunReportSuccess, RunReportFailure);
                                    break;
                                }
                                else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                    var rdfparamlist = "+P_FOR_EXCEL=N" + "+P_TREATY_ID=+P_FROM_GROUP_NUM=" + fromgroup + "+P_TO_GROUP_NUM=" + togroup + "+P_FROM_EARNED_DATE=" + fromearndate + "+P_TO_EARNED_DATE=" + toearndate + "+P_FROM_RECV_DATE=" + fromreceivedate + "+P_TO_RECV_DATE=" + toreceivedate;
                                    wsBackStage.GetReportFileName("uw_premium_lag_claim", "PDF", rdfparamlist, RunReportSuccess, RunReportFailure);
                                    break;
                                }
                            }
                        }
                    }
                    //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"
                    else {
                        if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                            var rdfparamlist = "+P_FOR_EXCEL=N" + "+P_TREATY_ID=+P_FROM_GROUP_NUM=" + fromgroup + "+P_TO_GROUP_NUM=" + togroup + "+P_FROM_EARNED_DATE=" + fromearndate + "+P_TO_EARNED_DATE=" + toearndate + "+P_FROM_RECV_DATE=" + fromreceivedate + "+P_TO_RECV_DATE=" + toreceivedate;
                            wsBackStage.GetReportFileName("uw_premium_lag_claim", "PDF", rdfparamlist, RunReportSuccess, RunReportFailure);
                        }
                        else {
                            var trdxparamlist = "+P_FROM_GROUP_NUM=" + fromgroup + "+P_TO_GROUP_NUM=" + togroup + "+P_FROM_EARNED_DATE=" + fromearndate + "+P_TO_EARNED_DATE=" + toearndate + "+P_FROM_RECV_DATE=" + fromreceivedate + "+P_TO_RECV_DATE=" + toreceivedate;
                            PageMethods.RunUwPremiumLagClaimReport(trdxparamlist, RunReportSuccess, RunReportFailure);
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
                $find('<%= ralpProfitandLoss.ClientID %>').hide('<%= tblProfitandLoss.ClientID %>');
            }

            function RunReportFailure(retval) {
                $find('<%= ralpProfitandLoss.ClientID %>').hide('<%= tblProfitandLoss.ClientID %>');
                alert(retval.get_message());
                return false;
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
    <div>
        <table id="tblProfitandLoss" runat="server">
            <tr>
                <td>
                    <table>
                        <tr>
                            <td align="left" valign="top">
                                <asp:Label ID="lblFromGroup" runat="server" Text="From Group"></asp:Label>
                            </td>
                            <td align="left" width="100px" style="vertical-align: top">
                                <UC:ucGroupForGrid ID="FromGroups" runat="server" />
                            </td>
                            <td>
                            </td>
                            <td align="left" width="200px" style="vertical-align: top">
                                <telerik:RadTextBox ID="rtbGroupName" runat="server" ReadOnly="true" Width="275px"
                                    MaxLength="40" ClientEvents-OnKeyPress=" RestrictEnterKey" onkeydown="PreventBackspaceTemp(this,event);">
                                </telerik:RadTextBox>
                            </td>
                        </tr>
                        <tr>
                            <td align="left" valign="top">
                                <asp:Label ID="lblToGroup" runat="server" Text="To Group "></asp:Label>
                            </td>
                            <td width="40px" align="left" style="vertical-align: top">
                                <UC:ucGroupForGrid ID="ToGroups" runat="server" />
                            </td>
                            <td>
                            </td>
                            <td style="width: 100px; vertical-align: top" align="left">
                                <telerik:RadTextBox ID="rtbGroupNum" runat="server" ReadOnly="true" Width="275px"
                                    MaxLength="40" ClientEvents-OnKeyPress=" RestrictEnterKey" onkeydown="PreventBackspaceTemp(this,event);">
                                </telerik:RadTextBox>
                            </td>
                        </tr>
                        <tr>
                            <td valign="top" align="left">
                                <asp:Label ID="lblEarnedDate" runat="server" Text="Earned Date - From"></asp:Label>
                            </td>
                            <td valign="top">
                                <telerik:RadDatePicker ID="rdpEarnedDate" runat="server" Width="110px">
                                    <DateInput ID="diEarnedDate" runat="server" DateFormat="MM-dd-yyyy" ClientEvents-OnKeyPress="RestrictEnterKey"
                                        TabIndex="4">
                                    </DateInput>
                                </telerik:RadDatePicker>
                            </td>
                            <td valign="top">
                                <asp:Label ID="lblEarnedTo" runat="server" Text="To"></asp:Label>
                            </td>
                            <td valign="top">
                                <telerik:RadDatePicker ID="rdpEarnedTo" runat="server" Width="110px">
                                    <DateInput ID="diEarnedTo" runat="server" DateFormat="MM-dd-yyyy" ClientEvents-OnKeyPress="RestrictEnterKey"
                                        TabIndex="4">
                                    </DateInput>
                                </telerik:RadDatePicker>
                                <asp:CompareValidator ID="cvDate" runat="server" Type="Date" ControlToValidate="rdpEarnedTo"
                                    ValidationGroup="valProfitandLoss" ControlToCompare="rdpEarnedDate" Operator="GreaterThanEqual"
                                    ErrorMessage="<br/>Please check the Earned Date Range" Display="Dynamic" Font-Bold="false"
                                    ForeColor="Red">             
                                </asp:CompareValidator>
                            </td>
                        </tr>
                        <tr>
                            <td valign="top" align="left">
                                <asp:Label ID="lblReceivedDate" runat="server" Text="Received Date - From"></asp:Label>
                            </td>
                            <td valign="top">
                                <telerik:RadDatePicker ID="rdpReceivedDate" runat="server" Width="110px">
                                    <DateInput ID="diReceivedDate" runat="server" DateFormat="MM-dd-yyyy" ClientEvents-OnKeyPress="RestrictEnterKey"
                                        TabIndex="4">
                                    </DateInput>
                                </telerik:RadDatePicker>
                            </td>
                            <td valign="top">
                                <asp:Label ID="lblToDate" runat="server" Text="To"></asp:Label>
                            </td>
                            <td valign="top">
                                <telerik:RadDatePicker ID="rdpReceivedTo" runat="server" Width="110px">
                                    <DateInput ID="diReceivedTo" runat="server" DateFormat="MM-dd-yyyy" ClientEvents-OnKeyPress="RestrictEnterKey"
                                        TabIndex="4">
                                    </DateInput>
                                </telerik:RadDatePicker>
                                <asp:CompareValidator ID="cvReceivedDate" runat="server" Type="Date" ControlToValidate="rdpReceivedTo"
                                    ValidationGroup="valProfitandLoss" ControlToCompare="rdpReceivedDate" Operator="GreaterThanEqual"
                                    ErrorMessage="<br/>Please check the Received Date Range" Display="Dynamic" Font-Bold="false"
                                    ForeColor="Red">             
                                </asp:CompareValidator>
                            </td>
                        </tr>
                    </table>
                    <table>
                        <tr>
                            <td width="600px" align="right">
                                <telerik:RadButton ID="rbReport" runat="server" Text="Generate Report" ValidationGroup="valProfitandLoss"
                                    OnClientClicking="rbReport_OnClientClicking" TabIndex="6" AutoPostBack="false">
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
