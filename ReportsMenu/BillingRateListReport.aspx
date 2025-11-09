<%@ Page Language="VB" AutoEventWireup="false" CodeFile="BillingRateListReport.aspx.vb"
    Inherits="ReportsMenu_BillingRateListReport" %>

<%@ Register Src="~/Tools/ucGroupForGrid.ascx" TagName="ucGroupForGrid" TagPrefix="UC" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmBillingRateList" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmBillingRateList" runat="server" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
                </asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpBillingRateList" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadScriptBlock ID="rsbBillingRateList" runat="server">
            <script type="text/javascript" language="javascript">

                var alertFlag = "YES";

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

                function rcbGroup_OnClientSelectedIndexChanged(sender, args) {
                    if (sender.get_selectedItem() != null) {
                        $find("<%= rtbGroupName.ClientID %>").set_value(sender.get_selectedItem().get_attributes().getAttribute("name"));
                        document.getElementById("<%= hfGrpID.ClientID %>").value = sender.get_selectedItem().get_value();
                        document.getElementById("<%= hfGrpNum.ClientID %>").value = sender.get_selectedItem().get_attributes().getAttribute("grpnum");
                        var rcbPlan = $find("<%= rcbPlan.ClientID %>");
                        rcbPlan.clearSelection();
                        rcbPlan.get_items().clear();
                        $find("<%= rtbPlanDesc.ClientID %>").set_value("");
                    }
                }

                function rcbGroup_DropDownClosed(sender, args) {
                    if (sender.get_value() == "") {
                        $find("<%= rtbGroupName.ClientID %>").set_value("");
                        document.getElementById("<%= hfGrpID.ClientID %>").value = "";
                        document.getElementById("<%= hfGrpNum.ClientID %>").value = "";
                        var rcbPlan = $find("<%= rcbPlan.ClientID %>");
                        rcbPlan.clearSelection();
                        rcbPlan.get_items().clear();
                        $find("<%= rtbPlanDesc.ClientID %>").set_value("");
                    }
                }

                function rcbPlan_OnClientItemsRequesting(sender, args) {
                    sender.trackChanges();
                    args.get_context()["match"] = sender.get_text();
                    args.get_context()["grp_id"] = document.getElementById("<%= hfGrpID.ClientID %>").value;
                    args.get_context()["grp_num"] = document.getElementById("<%= hfGrpNum.ClientID %>").value;
                }

                function rcbPlan_OnClientItemsRequested(sender, args) {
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
                                    alert(sender.get_items().getItem(0).get_attributes().getAttribute("ErrMsg"));
                                    sender.get_items().clear();
                                    return false;
                                }
                            }
                        }
                    }
                }

                function rcbPlan_OnClientSelectedIndexChanged(sender, args) {
                    if (sender.get_selectedItem() != null) {
                        $find("<%= rtbPlanDesc.ClientID %>").set_value(sender.get_selectedItem().get_attributes().getAttribute("description"));
                    }
                }

                function rcbPlan_OnClientDropDownClosed(sender, args) {
                    if (sender.get_value() == "") {
                        $find("<%= rtbPlanDesc.ClientID %>").set_value("");
                    }
                }

                function rbPrint_OnClientClicked(sender, args) {                
                    $find('<%= ralpBillingRateList.ClientID %>').show('<%= tblBillingRateList.ClientID %>');
                    var grpid = document.getElementById("<%= hfGrpID.ClientID %>").value;
                    var planid = $find("<%= rcbPlan.ClientID %>").get_value();
                    var asofdate = $find("<%= rdpAsofDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                    var param = "+P_GRP_ID=" + grpid + "+P_PLN_ID=" + planid + "+P_AS_OF_DATE=" + asofdate;

                    // If Show_Report_Button="Y" and Default_to_trdx ="Y(or)N"
                    // If NewTechnolgy and rdf radio buttons are created
                    if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                        var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                        var i;
                        for (i = 0; i < radioLength; i++) {
                            if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                    PageMethods.RunBillingRateListReport(param, RunReportSuccess, RunReportFailure);
                                    break;
                                }
                                else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                    wsBackStage.GetReportFileName("fee_types_report", "PDF", param, RunReportSuccess, RunReportFailure);
                                    break;
                                }
                            }
                        }
                    }
                    else {
                        if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                            wsBackStage.GetReportFileName("fee_types_report", "PDF", param, RunReportSuccess, RunReportFailure);
                        }

                        else {
                            PageMethods.RunBillingRateListReport(param, RunReportSuccess, RunReportFailure);
                        }
                    }
                }
                function RunReportSuccess(returnMsg) {                    
                    if (returnMsg.split("|")[0] == "SUCCESS") {
                        document.getElementById("<%= hfParam.ClientID %>").value = returnMsg.split("|")[1];
                        $find("<%= rbFile.ClientID  %>").click();
                    }
                    else {
                        alert(returnMsg.split("|")[1]);
                        return false;
                    }
                    $find('<%= ralpBillingRateList.ClientID %>').hide('<%= tblBillingRateList.ClientID %>');
                }

                function RunReportFailure(returnMsg) {
                    $find('<%=ralpBillingRateList.ClientID %>').hide('<%= tblBillingRateList.ClientID %>');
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
        <table id="tblBillingRateList" runat="server" style="table-layout: fixed">
            <tr>
                <td style="width: 70px; vertical-align: top">
                    <asp:Label ID="lblGroup" runat="server" Text="Group"></asp:Label>
                </td>
                <td style="width: 160px; vertical-align: top">
                    <UC:ucGroupForGrid ID="ucGroupForGrid" runat="server" />
                </td>
                <td valign="top">
                    <telerik:RadTextBox ID="rtbGroupName" runat="server" Width="300px" ReadOnly="true"
                        ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                    </telerik:RadTextBox>
                </td>
            </tr>
            <tr>
                <td style="width: 70px; vertical-align: top">
                    <asp:Label ID="lblPlan" runat="server" Text="Plan"></asp:Label>
                </td>
                <td style="width: 160px; vertical-align: top">
                    <telerik:RadComboBox ID="rcbPlan" runat="server" Width="150px" TabIndex="2" Filter="StartsWith"
                        MarkFirstMatch="true" HighlightTemplatedItems="true" ChangeTextOnKeyBoardNavigation="true"
                        AppendDataBoundItems="true" EnableLoadOnDemand="true" DropDownWidth="400px" OnClientKeyPressing="OnClientKeyPressing"
                        EmptyMessage="" OnClientItemsRequesting="rcbPlan_OnClientItemsRequesting" OnClientItemsRequested="rcbPlan_OnClientItemsRequested"
                        OnClientSelectedIndexChanged="rcbPlan_OnClientSelectedIndexChanged" OnClientDropDownClosed="rcbPlan_OnClientDropDownClosed">
                        <HeaderTemplate>
                            <table>
                                <tr>
                                    <td align="left" valign="top" style="width: 120px">
                                        <asp:Label ID="lblHdrPlanNum" runat="server" Text="Plan Num"></asp:Label>
                                    </td>
                                    <td align="left" valign="top">
                                        <asp:Label ID="lblHdrDescription" runat="server" Text="Description"></asp:Label>
                                    </td>
                                </tr>
                            </table>
                        </HeaderTemplate>
                        <ClientItemTemplate>
                            <table>
                                <tr>
                                    <td align="left" valign="top" style="width: 120px">
                                        #= Text #
                                    </td>                                                
                                    <td align="left" valign="top">
                                        #= Attributes.description #
                                    </td>
                                </tr>
                            </table>
                        </ClientItemTemplate>
                        <WebServiceSettings Path="BillingRateListReport.aspx" Method="GetPlans">
                        </WebServiceSettings>
                    </telerik:RadComboBox>
                </td>
                <td valign="top">
                    <telerik:RadTextBox ID="rtbPlanDesc" runat="server" Width="300px" ReadOnly="true"
                        ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                    </telerik:RadTextBox>
                </td>
            </tr>
            <tr>
                <td style="width: 70px; vertical-align: top">
                    <asp:Label ID="lblAsofDate" runat="server" Text="As of Date"></asp:Label>
                </td>
                <td valign="top">
                    <telerik:RadDatePicker ID="rdpAsofDate" runat="server" Width="110px" MinDate="01-01-1900"
                        MaxDate="01-01-3000">
                        <DateInput ID="diAsofDate" runat="server" TabIndex="3" ClientEvents-OnKeyPress="RestrictEnterKey"
                            DateFormat="MM-dd-yyyy">
                        </DateInput>
                    </telerik:RadDatePicker>
                </td>
            </tr>
            <tr>
                <td style="width: 70px; vertical-align: top">
                    <telerik:RadButton ID="rbPrint" runat="server" TabIndex="4" Font-Bold="true" Text="Print"
                        ToolTip="Enter value for Print" OnClientClicked="rbPrint_OnClientClicked">
                    </telerik:RadButton>
                </td>
                <td valign="top">
                    <asp:HiddenField ID="hfGrpID" runat="server" />
                    <asp:HiddenField ID="hfGrpNum" runat="server" />
                    <asp:HiddenField ID="hfParam" runat="server" />
                    <asp:HiddenField ID="hfDefaultToTrdx" runat="server" />
                    <telerik:RadButton ID="rbFile" runat="server" Style="display: none;">
                    </telerik:RadButton>
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
