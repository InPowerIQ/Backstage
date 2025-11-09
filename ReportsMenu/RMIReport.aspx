<%@ Page Language="VB" AutoEventWireup="false" CodeFile="RMIReport.aspx.vb" Inherits="ReportsMenu_RMI_Report" %>

<%@ Register Src="~/Tools/ucGroupForGrid.ascx" TagName="ucGroupForGrid" TagPrefix="UC" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmRMIReport" runat="server">
    <telerik:RadAjaxLoadingPanel ID="ralpRMIReport" runat="server" />
    <div>
        <telerik:RadScriptManager ID="rsmRMIReport" runat="server" EnablePageMethods="true"
            AsyncPostBackTimeout="9000">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
                </asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadScriptBlock ID="rsRMIReport" runat="server">
            <script type="text/javascript" language="javascript">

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

                function rcbrmicode_OnClientKeyPressing(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        if (args.get_domEvent().keyCode == "9" || (args.get_domEvent().keyCode == "13")) {
                            sender.set_value(sender.get_highlightedItem().get_value());
                        }
                    }
                }

                function rcbrmicode_OnClientItemsRequesting(sender, args) {
                    args.get_context()["matchStr"] = sender.get_text();
                }

                function rcbrmicode_OnClientDropDownClosed(sender, args) {
                    if (sender.get_value() == "") {
                        sender.clearSelection();
                    }
                }

                function rmi_OnClientKeyPressing(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        if ((args.get_domEvent().keyCode == "9") || (args.get_domEvent().keyCode == "13")) {
                            sender.set_value(sender.get_highlightedItem().get_value());
                        }
                    }
                }

                function rbReport_OnClientClicked(sender, args) {
                    $find("<%= ralpRMIReport.ClientID %>").show("<%=tblrmireport.ClientID %>");
                    var paramValue = "";
                    var mandatoryList = "";
                    var user = $find("<%= rcbUser.ClientID %>").get_value();
                    var status = $find("<%= rcbrmiStatus.ClientID %>").get_value();
                    var claimStatus = $find("<%= rcbClaimStatus.ClientID%>").get_value();
                    var groupID = document.getElementById("<%= hfGroupID.ClientID %>").value;
                    var recipient = $find("<%=rcbrecipient.ClientID %>").get_value();
                    var rmiCode = $find("<%= rcbrmicode.ClientID %>").get_value();
                    var rcbParties = $find("<%=rcbParties.ClientID %>").get_value();
                    var claimReceFrom = "";
                    var claimReceTo = "";
                    var rmiStatusFrom = "";
                    var rmiStatusTo = "";
                    var rmiSendFrom = "";
                    var rmiSendTo = "";

                    mandatoryList = "+P_RMI_OWNER=" + user + "+P_RMI_STATUS_TYPE=" + status + "+P_CLAIM_STATUS_TYPE=" + claimStatus + "+P_GROUP_ID=" + groupID + "+P_RECIPIENT_TYPE=" + recipient + "+P_RMI_ID=" + rmiCode + "+P_PATIENT_PTY_ID=" + rcbParties;

                    if ($find("<%= rdpClaimsReceievedFrom.ClientID %>").get_selectedDate() != null) {
                        claimReceFrom = $find("<%= rdpClaimsReceievedFrom.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                    }

                    if ($find("<%= rdpClaimsReceievedUPTO.ClientID%>").get_selectedDate() != null) {
                        claimReceTo = $find("<%= rdpClaimsReceievedUPTO.ClientID%>").get_selectedDate().format("MM-dd-yyyy");
                    }

                    if ($find("<%= rdpRMIStatusFromDate.ClientID%>").get_selectedDate() != null) {
                        rmiStatusFrom = $find("<%= rdpRMIStatusFromDate.ClientID%>").get_selectedDate().format("MM-dd-yyyy");
                    }

                    if ($find("<%= rdpRMIStatusUPTODate.ClientID%>").get_selectedDate() != null) {
                        rmiStatusTo = $find("<%= rdpRMIStatusUPTODate.ClientID%>").get_selectedDate().format("MM-dd-yyyy");
                    }

                    if ($find("<%= rdpRMISentFrom.ClientID%>").get_selectedDate() != null) {
                        rmiSendFrom = $find("<%= rdpRMISentFrom.ClientID%>").get_selectedDate().format("MM-dd-yyyy");
                    }

                    if ($find("<%= rdpRMISentUpto.ClientID %>").get_selectedDate() != null) {
                        rmiSendTo = $find("<%= rdpRMISentUpto.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                    }

                    if (claimReceFrom != null && claimReceTo != null) {
                        if (paramValue == "") {
                            paramValue = mandatoryList + "+P_CLAIM_RECD_DATE_FROM=" + claimReceFrom + "+P_CLAIM_RECD_DATE_UPTO=" + claimReceTo;
                        }
                        else {
                            paramValue = paramValue + "+P_CLAIM_RECD_DATE_FROM=" + claimReceFrom + "+P_CLAIM_RECD_DATE_UPTO=" + claimReceTo;
                        }
                    }

                    if (rmiStatusFrom != null && rmiStatusTo != null) {
                        if (paramValue == "") {
                            paramValue = mandatoryList + "+P_RMI_SENT_DATE_FROM=" + rmiStatusFrom + "+P_RMI_SENT_DATE_UPTO=" + rmiStatusTo;
                        }
                        else {
                            paramValue = paramValue + "+P_RMI_SENT_DATE_FROM=" + rmiStatusFrom + "+P_RMI_SENT_DATE_UPTO=" + rmiStatusTo;
                        }

                    }

                    if (rmiSendFrom != null && rmiSendTo != null) {
                        if (paramValue == "") {
                            paramValue = mandatoryList + "+P_RMI_SENT_DATE_FROM=" + rmiSendFrom + "+P_RMI_SENT_DATE_UPTO=" + rmiSendTo;
                        }
                        else {
                            paramValue = paramValue + "+P_RMI_SENT_DATE_FROM=" + rmiSendFrom + "+P_RMI_SENT_DATE_UPTO=" + rmiSendTo;
                        }
                    }
                    if (paramValue == "") {
                        paramValue = mandatoryList;
                    }

                    // Added by Azhagu Subramaniyan K R On (16-Aug-2019) - Calling TelerikReport (RMIReport) From ReportsWS

                    if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                        var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                        var i;
                        for (i = 0; i < radioLength; i++) {
                            if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                    PageMethods.RunRMIReport(paramValue, RunReportSuccess, RunReportFailure);
                                    // To call new trdx report via webservice call
                                    break;
                                }
                                else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                    // To Call  rdf report
                                    wsBackStage.GetReportFileName("rmi_report", "PDF", paramValue, RunReportSuccess, RunReportFailure);
                                    break;
                                }
                            }
                        }
                    }
                    //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"
                    else {
                        if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                            // To Call  rdf report
                            wsBackStage.GetReportFileName("rmi_report", "PDF", paramValue, RunReportSuccess, RunReportFailure);
                        }
                        else {
                            PageMethods.RunRMIReport(paramValue, RunReportSuccess, RunReportFailure);
                            // To call new trdx report via webservice call
                        }
                    }

                }

                function RunReportSuccess(retval) {
                    if (retval.split("|")[0] == "SUCCESS") {
                        document.getElementById("<%= hfParam.ClientID %>").value = retval.split("|")[1];
                        $find("<%=rbFile.ClientID %>").click();
                    }
                    else {
                        alert(retval.split("|")[0]);
                        return false;
                    }
                    $find('<%= ralpRMIReport.ClientID %>').hide('<%= tblrmireport.ClientID %>');
                }

                function RunReportFailure(retval) {
                    $find('<%= ralpRMIReport.ClientID %>').hide('<%= tblrmireport.ClientID %>');
                    alert(retval.get_message());
                }



                function rcbUser_OnClientItemsRequesting(sender, args) {
                    args.get_context()["matchStr"] = sender.get_text();
                }


                function rcbGroup_SelectedIndexChanged(sender, args) {
                    if (sender.get_selectedItem() != null) {
                        var grpname = sender.get_selectedItem().get_attributes().getAttribute("name");
                        $find("<%= rtbName.ClientID %>").set_value(grpname);
                        document.getElementById("<%= hfGroupID.ClientID %>").value = sender.get_selectedItem().get_value();
                    }
                }

                function rcbGroup_DropDownClosed(sender, args) {
                    if (sender.get_value() == "") {
                        document.getElementById("<%= hfGroupID.ClientID %>").value = "";
                        $find("<%= rtbName.ClientID %>").set_value("");
                    }
                }

                function RMI_OnClientItemsRequested(sender, args) {
                    if (sender.get_items().get_count() != 0) {
                        if (sender.get_items().getItem(0).get_text() != "Error" && sender.get_items().getItem(0).get_text() != "Session Expired") {
                            var item = sender.findItemByValue(sender.get_value());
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

                function rcbParties_OnClientSelectedIndexChanged(sender, args) {
                    if (sender.get_selectedItem() != null) {
                        $find("<%= rtbEmpName.ClientID %>").set_value(sender.get_selectedItem().get_attributes().getAttribute("PartyName"));
                    }
                }

                function rcbParties_OnClientItemsRequesting(sender, args) {
                    args.get_context()["matchStr"] = sender.get_text();
                }

                function rcbParties_OnClientTextChange(sender, args) {
                    if (sender.get_value() == "") {
                        $find("<%= rtbEmpName.ClientID %>").set_value("");
                    }
                }

                function rcbUser_OnClientDropDownClosed(sender, args) {
                    if (sender.get_value() == "") {
                        sender.clearSelection();
                    }
                }

                function rbReport_OnClientClicking(sender, args) {
                    if (!Page_ClientValidate("ValFilersProd")) {
                        args.set_cancel(true);
                        return false;
                    }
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
            <table id="tblrmireport" runat="server" width="100%">
                <tr>
                    <td>
                        <table>
                            <tr>
                                <td valign="top" align="left" style="width: 180px">
                                    <asp:Label ID="lblrmiStatus" runat="server" Text="RMI Status"></asp:Label>
                                </td>
                                <td>
                                    <telerik:RadComboBox ID="rcbrmiStatus" runat="server" MarkFirstMatch="true" Filter="StartsWith"
                                        Width="320px" TabIndex="1" OnClientKeyPressing="rmi_OnClientKeyPressing">
                                        <Items>
                                            <telerik:RadComboBoxItem Text="ALL RMI" Value="A" Selected="true" />
                                            <telerik:RadComboBoxItem Text="Closed RMI Only (Status = RECEIVED/DENIED/VOID)" Value="C" />
                                            <telerik:RadComboBoxItem Text="Open RMI Only (Status = NEW/PRINTED)" Value="O" />
                                        </Items>
                                    </telerik:RadComboBox>
                                </td>
                            </tr>
                        </table>
                    </td>
                </tr>
                <tr>
                    <td>
                        <table>
                            <tr>
                                <td valign="top" align="left" style="width: 180px">
                                    <asp:Label ID="lblClaimStatus" runat="server" Text="Claim Status"></asp:Label>
                                </td>
                                <td valign="top" align="right" style="width: 150px;">
                                    <telerik:RadComboBox ID="rcbClaimStatus" runat="server" MarkFirstMatch="true" Filter="StartsWith"
                                        Width="320px" TabIndex="2" OnClientKeyPressing="rmi_OnClientKeyPressing">
                                        <Items>
                                            <telerik:RadComboBoxItem Text="ALL Claims" Value="A" Selected="true" />
                                            <telerik:RadComboBoxItem Text="Paid Claims Only" Value="P" />
                                            <telerik:RadComboBoxItem Text="UnPaid Claims Only" Value="O" />
                                        </Items>
                                    </telerik:RadComboBox>
                                </td>
                            </tr>
                        </table>
                    </td>
                </tr>
                <tr>
                    <td>
                        <table>
                            <tr>
                                <td valign="top" align="left" style="width: 180px">
                                    <asp:Label ID="lblRMIRequester" runat="server" Text="RMI Requester">
                                    </asp:Label>
                                </td>
                                <td valign="top" align="left" style="width: 150px">
                                    <telerik:RadComboBox ID="rcbUser" runat="server" MarkFirstMatch="true" Width="140px"
                                        OnClientDropDownClosed="rcbUser_OnClientDropDownClosed" DropDownWidth="450px"
                                        OnClientItemsRequested="RMI_OnClientItemsRequested" AutoPostBack="false" OnClientItemsRequesting="rcbUser_OnClientItemsRequesting"
                                        OnClientKeyPressing="rmi_OnClientKeyPressing" Filter="StartsWith" EnableLoadOnDemand="true"
                                        TabIndex="3">
                                        <WebServiceSettings Path="RMIReport.aspx" Method="GetClaimProduc">
                                        </WebServiceSettings>
                                        <HeaderTemplate>
                                            <table>
                                                <tr>
                                                    <td align="left" style="width: 100px;">
                                                        <asp:Label ID="lblUserName" runat="server" Text="User Name"></asp:Label>
                                                    </td>
                                                    <td align="left" style="width: 150px;">
                                                        <asp:Label ID="lblFirstName" runat="server" Text="First Name"></asp:Label>
                                                    </td>
                                                    <td align="left" style="width: 150px;">
                                                        <asp:Label ID="lblLastName" runat="server" Text="Last Name"></asp:Label>
                                                    </td>
                                                </tr>
                                            </table>
                                        </HeaderTemplate>
                                        <ClientItemTemplate>
                                            <table>
                                                <tr>
                                                    <td alifn="left" style="width: 110px;">
                                                        #= Text #
                                                        </td>
                                                        <td align="left" style="width: 110px;">
                                                            #= Attributes.Last_Name #
                                                            </td>
                                                        <td align="left" style="width: 110px">
                                                            #= Attributes.First_Name #
                                                         </td>
                                                    </tr>
                                            </table>
                                        </ClientItemTemplate>
                                    </telerik:RadComboBox>
                                </td>
                            </tr>
                        </table>
                    </td>
                </tr>
                <tr>
                    <td>
                        <table>
                            <tr>
                                <td valign="top" align="left" style="width: 180px">
                                    <asp:Label ID="lblClaimsReceievedFROM" runat="server" Text="Claims Received FROM:">
                                    </asp:Label>
                                </td>
                                <td valign="top" align="left" style="width: 150px">
                                    <telerik:RadDatePicker ID="rdpClaimsReceievedFrom" runat="server" Width="100px">
                                        <DateInput ID="diFromDate" runat="server" DateFormat="MM-dd-yyyy" TabIndex="4" ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </DateInput>
                                    </telerik:RadDatePicker>
                                </td>
                                <td valign="top" align="left" style="width: 150px">
                                    <asp:Label ID="lblClaimsReceievedUPTO" runat="server" Text="Claims Received UPTO:">
                                    </asp:Label>
                                </td>
                                <td valign="top" align="left">
                                    <telerik:RadDatePicker ID="rdpClaimsReceievedUPTO" runat="server" Width="100px">
                                        <DateInput ID="diUPTODate" runat="server" DateFormat="MM-dd-yyyy" TabIndex="5" ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </DateInput>
                                    </telerik:RadDatePicker>
                                    <br />
                                    <asp:CompareValidator ID="cvclaim" runat="server" Type="Date" ControlToValidate="rdpClaimsReceievedUPTO"
                                        ControlToCompare="rdpClaimsReceievedFrom" Operator="GreaterThanEqual" ErrorMessage="Please check the Claims Received Date Range"
                                        Display="Dynamic" Font-Bold="false" ForeColor="Red" ValidationGroup="ValFilersProd">             
                                    </asp:CompareValidator>
                                </td>
                            </tr>
                        </table>
                    </td>
                </tr>
                <tr>
                    <td>
                        <table>
                            <tr>
                                <td valign="top" align="left" style="width: 180px">
                                    <asp:Label ID="lblRMISentFrom" runat="server" Text="RMI Sent FROM:">
                                    </asp:Label>
                                </td>
                                <td align="left" style="width: 150px">
                                    <telerik:RadDatePicker ID="rdpRMISentFrom" runat="server" Width="100px">
                                        <DateInput ID="diRMIFromDate" runat="server" DateFormat="MM-dd-yyyy" TabIndex="6"
                                            ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </DateInput>
                                    </telerik:RadDatePicker>
                                </td>
                                <td valign="top" align="left" width="150px">
                                    <asp:Label ID="lblRMISentUPTO" runat="server" Text="RMI Sent UPTO:">
                                    </asp:Label>
                                </td>
                                <td valign="top" align="left">
                                    <telerik:RadDatePicker ID="rdpRMISentUpto" runat="server" Width="100px">
                                        <DateInput ID="diRMIUPTODate" runat="server" DateFormat="MM-dd-yyyy" TabIndex="7"
                                            ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </DateInput>
                                    </telerik:RadDatePicker>
                                    <br />
                                    <asp:CompareValidator ID="cvrmisent" runat="server" Type="Date" ControlToValidate="rdpRMISentUpto"
                                        ControlToCompare="rdpRMISentFrom" Operator="GreaterThanEqual" ErrorMessage="Please check the RMI Sent Date Range"
                                        Display="Dynamic" Font-Bold="false" ForeColor="Red" ValidationGroup="ValFilersProd">             
                                    </asp:CompareValidator>
                                </td>
                            </tr>
                        </table>
                    </td>
                </tr>
                <tr>
                    <td>
                        <table>
                            <tr>
                                <td align="left" style="width: 180px">
                                    <asp:Label ID="lblRMIStatusDateFrom" runat="server" Text="RMI Status Date FROM:">
                                    </asp:Label>
                                </td>
                                <td align="left" style="width: 150px">
                                    <telerik:RadDatePicker ID="rdpRMIStatusFromDate" runat="server" Width="100px">
                                        <DateInput ID="diRMIStatusFromDate" runat="server" DateFormat="MM-dd-yyyy" TabIndex="8"
                                            MaxDate="01-01-3000" MinDate="01-01-1800" ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </DateInput>
                                    </telerik:RadDatePicker>
                                    <br />
                                    <asp:RequiredFieldValidator ID="rfvRMIStatusFromDate" runat="server" ControlToValidate="rdpRMIStatusFromDate"
                                        ErrorMessage="Please enter RMI Status Date From" Display="Dynamic" ForeColor="Red"
                                        ValidationGroup="vgRMIStatusDate"></asp:RequiredFieldValidator>
                                </td>
                                <td align="left" valign="top" width="150px">
                                    <asp:Label ID="lblRMIStatusDateUPTO" runat="server" Text="RMI Status Date UPTO:">
                                    </asp:Label>
                                </td>
                                <td valign="top" align="left">
                                    <telerik:RadDatePicker ID="rdpRMIStatusUPTODate" runat="server" Width="100px">
                                        <DateInput ID="diRMIStatusUPTODate" runat="server" DateFormat="MM-dd-yyyy" TabIndex="9"
                                            MaxDate="01-01-3000" MinDate="01-01-1800" ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </DateInput>
                                    </telerik:RadDatePicker>
                                    <br />
                                    <asp:RequiredFieldValidator ID="rfvRMIStatusUPTODate" runat="server" ControlToValidate="rdpRMIStatusUPTODate"
                                        ErrorMessage="Please enter RMI Status UPTO Date To" Display="Dynamic" ForeColor="Red"
                                        ValidationGroup="vgRMIStatusDate"></asp:RequiredFieldValidator>
                                    <asp:CompareValidator ID="cvrmistatus" runat="server" ControlToCompare="rdpRMIStatusFromDate"
                                        ForeColor="Red" Type="Date" Display="Dynamic" ValidationGroup="vgRMIStatusDate"
                                        ControlToValidate="rdpRMIStatusUPTODate" Operator="GreaterThanEqual" ErrorMessage="Please check the RMI Status Date Range"></asp:CompareValidator>
                                </td>
                            </tr>
                        </table>
                    </td>
                </tr>
                <tr>
                    <td>
                        <table>
                            <tr>
                                <td valign="top" align="left" style="width: 180px">
                                    <asp:Label ID="lblGroup" runat="server" Text="Group:">
                                    </asp:Label>
                                </td>
                                <td width="90px" valign="top" align="left">
                                    <UC:ucGroupForGrid ID="ucGroupForGrid" runat="server" />
                                </td>
                                <td align="left" width="150px">
                                    <telerik:RadTextBox ID="rtbName" runat="server" Text="" Width="250px" ClientEvents-OnKeyPress="RestrictEnterKey">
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
                                <td align="left" style="width: 180px">
                                    <asp:Label ID="lblRMICode" runat="server" Text="RMI Code:">
                                    </asp:Label>
                                </td>
                                <td>
                                    <telerik:RadComboBox ID="rcbrmicode" runat="server" EnableLoadOnDemand="true" AutoPostBack="false"
                                        OnClientDropDownClosed="rcbrmicode_OnClientDropDownClosed" TabIndex="10" Width="150px"
                                        OnClientItemsRequested="RMI_OnClientItemsRequested" DropDownWidth="150px" Filter="StartsWith"
                                        OnClientItemsRequesting="rcbrmicode_OnClientItemsRequesting" OnClientKeyPressing="rmi_OnClientKeyPressing">
                                        <WebServiceSettings Path="RmiReport.aspx" Method="GetRMICODE">
                                        </WebServiceSettings>
                                        <HeaderTemplate>
                                            <table>
                                                <tr>
                                                    <td align="left">
                                                        <asp:Label ID="lblRMICODE" runat="server" Text="RmiCode"></asp:Label>
                                                    </td>
                                                </tr>
                                            </table>
                                        </HeaderTemplate>
                                        <ClientItemTemplate>
                                <table>
                                    <tr>
                                        <td align="left" style="width: 110px;">
                                            #= Text #
                                          </td>               
                                       </tr>
                                    </table>
                                        </ClientItemTemplate>
                                    </telerik:RadComboBox>
                                </td>
                            </tr>
                        </table>
                    </td>
                </tr>
                <tr>
                    <td>
                        <table>
                            <tr>
                                <td valign="top" align="left" style="width: 180px">
                                    <asp:Label ID="lblPatientSSN" runat="server" Text="Patient SSN:">
                                    </asp:Label>
                                </td>
                                <td>
                                    <telerik:RadComboBox ID="rcbParties" runat="server" Width="150px" OnClientKeyPressing="rmi_OnClientKeyPressing"
                                        AutoPostBack="false" OnClientItemsRequesting="rcbParties_OnClientItemsRequesting"
                                        ClientEvents-OnKeyPress="RestrictEnterKey" TabIndex="11" OnClientTextChange="rcbParties_OnClientTextChange"
                                        OnClientSelectedIndexChanged="rcbParties_OnClientSelectedIndexChanged" OnClientItemsRequested="RMI_OnClientItemsRequested"
                                        DropDownWidth="500px" EnableLoadOnDemand="true">
                                        <WebServiceSettings Path="RMIReport.aspx" Method="GetParties">
                                        </WebServiceSettings>
                                        <HeaderTemplate>
                                            <table width="470px">
                                                <tr>
                                                    <td align="left" style="width: 110px;">
                                                        <asp:Label ID="lblPartyNum" runat="server" Text="SSN">
                                                        </asp:Label>
                                                    </td>
                                                    <td align="left" style="width: 170px;">
                                                        <asp:Label ID="lblName" runat="server" Text="Name">
                                                        </asp:Label>
                                                    </td>
                                                    <td align="left" style="width: 100px;">
                                                        <asp:Label ID="lblDOB" runat="server" Text="DOB">
                                                        </asp:Label>
                                                    </td>
                                                    <td align="left" style="width: 90px;">
                                                        <asp:Label ID="lblGender" runat="server" Text="Gender">
                                                        </asp:Label>
                                                    </td>
                                                </tr>
                                            </table>
                                        </HeaderTemplate>
                                        <ClientItemTemplate>
                                                        <table width="470px">
                                                            <tr>
                                                                <td align="left" valign="top" style="width: 110px;">
                                                                    #= Text #
                                                                </td>
                                       
                                                                <td align="left" valign="top" style="width: 170px; white-space: normal;">
                                                                    #= Attributes.PartyName #
                                                                </td>
                                                                <td align="left" valign="top" style="width: 100px">
                                                                    #= Attributes.birth_date #
                                                                </td>
                                                                <td align="left" valign="top" style="width: 90px">
                                                                    #= Attributes.gender #
                                                                </td>
                                                            </tr>
                                                        </table>
                                        </ClientItemTemplate>
                                    </telerik:RadComboBox>
                                </td>
                                <td valign="top" align="left">
                                    <telerik:RadTextBox ID="rtbEmpName" runat="server" Width="250px" ReadOnly="true"
                                        onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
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
                                <td valign="top" align="left" style="width: 180px">
                                    <asp:Label ID="lblRecipient" runat="server" Text="Recipient:"></asp:Label>
                                </td>
                                <td valign="top">
                                    <telerik:RadComboBox ID="rcbrecipient" runat="server" MarkFirstMatch="true" Filter="StartsWith"
                                        EmptyMessage="ALL" Width="400px" TabIndex="12" OnClientKeyPressing="rmi_OnClientKeyPressing">
                                        <Items>
                                            <telerik:RadComboBoxItem Text="ALL" Value="A" Selected="true" />
                                            <telerik:RadComboBoxItem Text=" Insured & Providers" Value="I" />
                                            <telerik:RadComboBoxItem Text=" Other Providers" Value="O" />
                                        </Items>
                                    </telerik:RadComboBox>
                                </td>
                            </tr>
                        </table>
                    </td>
                </tr>
                <tr>
                    <td valign="top" align="center">
                        <telerik:RadButton ID="rbReport" runat="server" Text="Report" TabIndex="13" ToolTip="Enter value of Generate Report" OnClientClicking="rbReport_OnClientClicking"
                            OnClientClicked="rbReport_OnClientClicked">
                        </telerik:RadButton>
                    </td>
                </tr>
            </table>
            <asp:HiddenField ID="hfParam" runat="server" />
            <telerik:RadButton ID="rbFile" runat="server" Style="display: none;" />
            <table>
                <tr>
                    <td>
                        <asp:HiddenField ID="hfGROUPID" runat="server" />
                        <asp:HiddenField ID="hfDefaultToTrdx" runat="server" />
                    </td>
                </tr>
            </table>
        </div>
    </div>
    </form>
</body>
</html>
