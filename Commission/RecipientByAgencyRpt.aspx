<%@ Page Language="VB" AutoEventWireup="false" CodeFile="RecipientByAgencyRpt.aspx.vb"
    Inherits="Commission_RecipientByAgencyRpt" %>

<%@ Register Src="~/Tools/ucParties.ascx" TagName="ucParties" TagPrefix="UC" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmRecipient" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmRecipientByAgencyRpt" runat="server" AsyncPostBackTimeout="9000" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
                </asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpRecipientByAgencyRpt" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadScriptBlock runat="server">
            <script type="text/javascript">
                var alertFlag = "YES";
                function rcbPartySearch_OnClientItemsRequesting(sender, args) {
                    args.get_context()["matchStr"] = sender.get_text();
                    args.get_context()["partyTypes"] = "'AGY'";

                }
                function pageLoad() {
                    $(document).ready(function () { $("input").attr("autocomplete", "off"); });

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

                function rcbPartySearch_OnClientItemsRequested(sender, args) {

                    if (sender.get_items().get_count() != 0) {
                        if (sender.get_items().getItem(0).get_text() != "Error" && sender.get_items().getItem(0).get_text() != "Session Expired") {

                            var item = sender.findItemByValue(sender.findItemByValue(sender.get_value()));
                            if (item != null) {
                                item.select();
                            }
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


                function rcbRecipient_OnClientItemsRequesting(sender, args) {
                    args.get_context()["matchStr"] = sender.get_text();
                    args.get_context()["partyTypes"] = "'AGN','BRO'";

                }

                function rcbRecipient_OnClientItemsRequested(sender, args) {

                    if (sender.get_items().get_count() != 0) {
                        if (sender.get_items().getItem(0).get_text() != "Error" && sender.get_items().getItem(0).get_text() != "Session Expired") {

                            var item = sender.findItemByValue(sender.findItemByValue(sender.get_value()));
                            if (item != null) {
                                item.select();
                            }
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



                function rcbParties_OnClientSelectedIndexChanged(sender, args) {
                    if (sender.get_selectedItem() != null) {
                        $find("<%= rtbAgencyName.ClientID %>").set_value(args.get_item().get_attributes().getAttribute("name"));
                    }
                    if (sender.get_text() == "Select") {
                        $find("<%= rtbAgencyName.ClientID %>").set_value("");
                    }
                }
                function rcbParties_OnClientDropDownClosed(sender, args) {
                    if (sender.get_value() == "") {
                        $find("<%= rtbAgencyName.ClientID %>").set_value("");

                        sender.clearSelection();
                    }
                }
                function rcbRecipient_OnClientDropDownClosed(sender, args) {
                    if (sender.get_value() == "") {
                        $find("<%= rtbRecipient.ClientID %>").set_value("");
                        sender.clearSelection();

                    }
                }
                function rcbRecipient_OnClientSelectedIndexChanged(sender, args) {
                    if (sender.get_selectedItem() != null) {
                        $find("<%= rtbRecipient.ClientID %>").set_value(args.get_item().get_attributes().getAttribute("name"));
                    }

                    if (sender.get_text() == "Select") {
                        $find("<%= rtbRecipient.ClientID %>").set_value("");
                    }
                }

                function OnClientKeyPressing(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        if (args.get_domEvent().keyCode == "9") {
                            sender.set_text(sender.get_highlightedItem().get_text());
                            sender.set_value(sender.get_highlightedItem().get_value());

                        }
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

                //Added by Poorna.K (10-19-2016) --- Begin
                function rbRunReport_OnClientClicking(sender, args) { 
                    if (!Page_ClientValidate("vgRecipient")) {
                        args.set_cancel("true");
                    }
                    else {
                        if ($find("<%= rdpDateFrom.ClientID%>").get_selectedDate() != null && $find("<%= rdpTo.ClientID%>").get_selectedDate() != null) {
                            $find("<%= ralpRecipientByAgencyRpt.ClientID%>").show("<%= tblRecipient.ClientID%>");
                            var paramlist = "+P_START_DATE=" + $find("<%= rdpDateFrom.ClientID%>").get_selectedDate().format("MM-dd-yyyy") +
                                "+P_END_DATE=" + $find("<%= rdpTo.ClientID%>").get_selectedDate().format("MM-dd-yyyy") +
                                "+P_RECIPIENT_PTY_ID=" + $find("<%= rcbRecipient.ClientID%>").get_value() +
                                "+P_AGENCY_PTY_ID=" + $find("<%= rcbParties.ClientID%>").get_value();                            

                            //If Show_Report_Button="Y" and Default_to_trdx ="Y(or)N"
                            //If NewTechnology and rdf radio buttons are created
                            if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                                var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                                var i;
                                for (i = 0; i < radioLength; i++) {
                                    if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                        if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                            PageMethods.RunRecAgencyRptReport(paramlist, RunReportSuccess, RunReportFailure);
                                            break;
                                        }
                                        else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                            wsBackStage.GetReportFileName("recipient_by_agency_rep", "DELIMITEDDATA+DELIMITED_HDR=NO", paramlist, RunReportSuccess, RunReportFailure);
                                            break;
                                        }
                                    }
                                }
                            }

                            // If Show_Report_Button="N" and Default_to_trdx ="Y (or)N"
                            else {
                                if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                                    wsBackStage.GetReportFileName("recipient_by_agency_rep", "DELIMITEDDATA+DELIMITED_HDR=NO", paramlist, RunReportSuccess, RunReportFailure);
                                }
                                else {
                                    PageMethods.RunRecAgencyRptReport(paramlist, RunReportSuccess, RunReportFailure);
                                }
                            }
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
                    $find("<%= ralpRecipientByAgencyRpt.ClientID%>").hide("<%= tblRecipient.CLientID%>");
                }

                function RunReportFailure(retval) {
                    $find("<%= ralpRecipientByAgencyRpt.ClientID%>").hide("<%= tblRecipient.CLientID%>");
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
        <table id="tblRecipient" runat="server" cellpadding="3">
            <tr>
                <td valign="top">
                    <asp:Label ID="lblAgency" runat="server" Text="Agency"></asp:Label>
                </td>
                <td width="250px" valign="top">
                    <telerik:RadComboBox ID="rcbParties" runat="server" EmptyMessage="Select" Height="300px"
                        TabIndex="1" Filter="Contains" OnClientSelectedIndexChanged="rcbParties_OnClientSelectedIndexChanged"
                        MarkFirstMatch="true" OnClientKeyPressing="OnClientKeyPressing" HighlightTemplatedItems="true"
                        Width="200px" AppendDataBoundItems="true" OnClientDropDownClosed="rcbParties_OnClientDropDownClosed"
                        EnableLoadOnDemand="true" OnClientItemsRequesting="rcbPartySearch_OnClientItemsRequesting"
                        OnClientItemsRequested="rcbPartySearch_OnClientItemsRequested" DropDownWidth="500px">
                        <WebServiceSettings Path="../wsCommission.asmx" Method="GetCommParties">
                        </WebServiceSettings>
                        <HeaderTemplate>
                            <table>
                                <tr>
                                    <td align="left" style="width: 150px;">
                                        <asp:Label ID="lblPartyNum" runat="server" Text="Party Num">
                                        </asp:Label>
                                    </td>
                                    <td align="left" style="width: 150px">
                                        <asp:Label ID="lblSSN" runat="server" Text="SSN">
                                        </asp:Label>
                                    </td>
                                    <td align="left" style="width: 150px;">
                                        <asp:Label ID="lblName" runat="server" Text="Name">
                                        </asp:Label>
                                    </td>
                                </tr>
                            </table>
                        </HeaderTemplate>
                        <ClientItemTemplate>
                                <table>
                                    <tr>
                                        <td align="left" valign="top" style="width: 150px;">
                                            #= Text #
                                        </td>
                                        <td align="left" valign="top" style="width: 150px; white-space: normal;">
                                            #= Attributes.fid_ssn #
                                        </td>
                                        <td align="left" valign="top" style="width: 150px; white-space: normal;">
                                            #= Attributes.name #
                                        </td>
                                    </tr>
                                </table>
                        </ClientItemTemplate>
                    </telerik:RadComboBox>
                    <asp:Label ID="lblreqAgency" runat="server" Text="*" ForeColor="Red"></asp:Label>
                    </br>
                    <asp:RequiredFieldValidator ID="rfvAgency" runat="server" ControlToValidate="rcbParties"
                        ForeColor="Red" ValidationGroup="vgRecipient" Display="Dynamic" ErrorMessage="Please select Agency"></asp:RequiredFieldValidator>
                </td>
                <td style="padding-left: 23px" valign="top">
                    <telerik:RadTextBox ID="rtbAgencyName" runat="server" Width="300px" ClientEvents-OnKeyPress="RestrictEnterKey"
                        TabIndex="21" onkeydown="PreventBackSpaceTemp(this, event);" ReadOnly="True">
                    </telerik:RadTextBox>
                </td>
            </tr>
            <tr>
                <td valign="top">
                    <asp:Label ID="lblDateFrom" runat="server" Text="Date From"></asp:Label>
                </td>
                <td valign="top">
                    <telerik:RadDatePicker ID="rdpDateFrom" runat="server" Width="100px" MinDate="1800-01-01"
                        MaxDate="3000-01-01">
                        <DateInput ID="diFromDate" runat="server" DateFormat="MM-dd-yyyy" TabIndex="2">
                        </DateInput>
                    </telerik:RadDatePicker>
                    <asp:Label ID="lblReqDateFrom" runat="server" Text="*" ForeColor="Red"></asp:Label>
                    </br>
                    <asp:RequiredFieldValidator ID="rfvFromDate" runat="server" ControlToValidate="rdpDateFrom"
                        Display="Dynamic" ForeColor="Red" ValidationGroup="vgRecipient" ErrorMessage="Please select From Date"></asp:RequiredFieldValidator>
                </td>
                <td style="padding-left: 20px" valign="top">
                    <asp:Label ID="lblTo" runat="server" Text="To"></asp:Label>
                    <telerik:RadDatePicker ID="rdpTo" runat="server" Width="100px" MinDate="1800-01-01"
                        MaxDate="3000-01-01">
                        <DateInput ID="diToDate" runat="server" DateFormat="MM-dd-yyyy" TabIndex="3">
                        </DateInput>
                    </telerik:RadDatePicker>
                    <asp:Label ID="lblReqrdpTo" runat="server" Text="*" ForeColor="Red"></asp:Label>
                    </br>
                    <asp:RequiredFieldValidator ID="rfvDateTo" runat="server" ControlToValidate="rdpTo"
                        Display="Dynamic" ForeColor="Red" ValidationGroup="vgRecipient" ErrorMessage="Please select To Date"></asp:RequiredFieldValidator>
                    <asp:CompareValidator ID="cmpareTodate" runat="server" ControlToCompare="rdpDateFrom"
                        ValidationGroup="vgRecipient" ErrorMessage="To date should be greater than From date."
                        ForeColor="Red" ControlToValidate="rdpTo" Operator="GreaterThanEqual" Display="Dynamic"></asp:CompareValidator>
                </td>
            </tr>
            <tr>
                <td valign="top">
                    <asp:Label ID="lblRecipient" runat="server" Text="Recipient"></asp:Label>
                </td>
                <td width="250px" valign="top">
                    <telerik:RadComboBox ID="rcbRecipient" runat="server" EmptyMessage="Select" Height="300px"
                        TabIndex="4" OnClientDropDownClosed="rcbRecipient_OnClientDropDownClosed" OnClientKeyPressing="OnClientKeyPressing"
                        OnClientSelectedIndexChanged="rcbRecipient_OnClientSelectedIndexChanged" MarkFirstMatch="true"
                        Filter="Contains" HighlightTemplatedItems="true" Width="200px" AppendDataBoundItems="true"
                        EnableLoadOnDemand="true" OnClientItemsRequesting="rcbRecipient_OnClientItemsRequesting"
                        OnClientItemsRequested="rcbRecipient_OnClientItemsRequested" DropDownWidth="500px">
                        <WebServiceSettings Path="../wsCommission.asmx" Method="GetCommParties">
                        </WebServiceSettings>
                        <HeaderTemplate>
                            <table>
                                <tr>
                                    <td align="left" style="width: 150px;">
                                        <asp:Label ID="lblRecNum" runat="server" Text="Party Num">
                                        </asp:Label>
                                    </td>
                                    <td align="left" style="width: 150px">
                                        <asp:Label ID="lblRecSSN" runat="server" Text="SSN">
                                        </asp:Label>
                                    </td>
                                    <td align="left" style="width: 150px;">
                                        <asp:Label ID="lblRecName" runat="server" Text="Name">
                                        </asp:Label>
                                    </td>
                                </tr>
                            </table>
                        </HeaderTemplate>
                        <ClientItemTemplate>
                                <table>
                                    <tr>
                                        <td align="left" valign="top" style="width: 150px;">
                                            #= Text #
                                        </td>
                                        <td align="left" valign="top" style="width: 150px; white-space: normal;">
                                            #= Attributes.fid_ssn #
                                        </td>
                                        <td align="left" valign="top" style="width: 150px; white-space: normal;">
                                            #= Attributes.name #
                                        </td>
                                    </tr>
                                </table>
                        </ClientItemTemplate>
                    </telerik:RadComboBox>
                </td>
                <td style="padding-left: 23px" valign="top">
                    <telerik:RadTextBox ID="rtbRecipient" runat="server" Width="300px" ClientEvents-OnKeyPress="RestrictEnterKey"
                        TabIndex="31" onkeydown="PreventBackSpaceTemp(this, event);" ReadOnly="True">
                    </telerik:RadTextBox>
                </td>
            </tr>
            <tr>
                <td>
                </td>
            </tr>
            <tr>
                <td colspan="3" align="left" style="padding-left: 53%">
                    <telerik:RadButton ID="rbRunReport" runat="server" Text="Print Report" ValidationGroup="vgRecipient" OnClientClicking="rbRunReport_OnClientClicking"
                        TabIndex="5">
                    </telerik:RadButton>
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
