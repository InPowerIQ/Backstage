<%@ Page Language="VB" AutoEventWireup="false" CodeFile="CobraDisbursementDetails.aspx.vb"
    Inherits="Cobra_CobraDisbursementDetails" %>

<%@ Register Src="~/Tools/ucCobraGroup.ascx" TagName="ucCobraGroup" TagPrefix="uc" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmCobraDisbursementDetails" runat="server">
        <div>
            <telerik:RadScriptManager ID="rsmCobraDisbursementDetails" runat="server" EnablePageMethods="true">
                <Scripts>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js"></asp:ScriptReference>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js"></asp:ScriptReference>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js"></asp:ScriptReference>
                </Scripts>
            </telerik:RadScriptManager>
            <telerik:RadAjaxLoadingPanel ID="ralpCobraDisbursementDetails" runat="server">
            </telerik:RadAjaxLoadingPanel>
            <telerik:RadScriptBlock ID="rsbCobraDisbursementDetails" runat="server">
                <script type="text/javascript">

                    //-----------------------------Below functions are Common functions----------------//
                    var alertFlag = "YES";

                    $(document).ready(function () { $("input").attr("autocomplete", "off"); });

                    function RestrictEnterKey(sender, args) {
                        if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13)) {
                            args.set_cancel(true);
                        }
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

                    //-----------------------------Below functions are Group radcombobox----------------//

                    function rcbGroup_SelectedIndexChanged(sender, args) {

                        if (sender.get_selectedItem() != null) {
                            var comboLocation = $find("<%=rcbReportingLocation.ClientID %>");
                            comboLocation.clearSelection();
                            comboLocation.get_items().clear();
                            $find("<%= rtbDescription.ClientID %>").set_value("");
                            var comboSSN = $find("<%= rcbSSN.ClientID %>");
                            comboSSN.clearSelection();
                            comboSSN.get_items().clear();
                            $find("<%= rtbName.ClientID %>").set_value("");
                            $find("<%= rtbGroupName.ClientID %>").set_value(args.get_item().get_attributes().getAttribute("name"));
                        }
                    }

                    function Group_OnClientDropDownClosed(sender, args) {
                        if (sender.get_value() == "") {
                            $find("<%= rtbGroupName.ClientID %>").set_value("");
                            var comboLocation = $find("<%=rcbReportingLocation.ClientID %>");
                            comboLocation.clearSelection();
                            comboLocation.get_items().clear();
                            $find("rtbDescription").set_value("");
                            var comboSSN = $find("<%= rcbSSN.ClientID %>");
                            comboSSN.clearSelection();
                            comboSSN.get_items().clear();
                            $find("rtbName").set_value("");
                        }
                    }

                    //-----------------------------Below functions are ReportingLocation radcombobox----------------//

                    function rcbReportingLocation_OnClientItemsRequesting(sender, args) {
                        args.get_context()["matchStr"] = sender.get_text();
                        args.get_context()["grp_id"] = $find("<%= ucCobraGroup.ClientID %>" + "_rcbGroup").get_value();
                    }

                    function rcbCobraDisbursement_OnClientItemsRequested(sender, args) {
                        if (sender.get_items().get_count() != 0) {
                            if (sender.get_items().getItem(0).get_text() == "Session Expired") {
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
                    function rcbReportingLocation_OnClientSelectedIndexChanged(sender, args) {
                        if (sender.get_selectedItem() != null) {
                            var comboSSN = $find("<%= rcbSSN.ClientID %>");
                            comboSSN.clearSelection();
                            comboSSN.get_items().clear();
                            $find("<%= rtbName.ClientID %>").set_value("");
                            $find("<%= rtbDescription.ClientID %>").set_value(args.get_item().get_attributes().getAttribute("description"));
                        }
                    }

                    function rcbReportingLocation_OnClientDropDownClosed(sender, args) {
                        if (sender.get_value() == "") {
                            $find("<%= rtbDescription.ClientID %>").set_value("");
                            var comboSSN = $find("<%= rcbSSN.ClientID %>");
                            comboSSN.clearSelection();
                            comboSSN.get_items().clear();
                            $find("rtbName").set_value("");
                        }
                    }

                    //-----------------------------Below functions are SSN radcombobox----------------//

                    function rcbSSN_OnClientItemsRequesting(sender, args) {
                        args.get_context()["match"] = sender.get_text();
                        args.get_context()["grp_id"] = $find("<%= ucCobraGroup.ClientID %>" + "_rcbGroup").get_value();
                        args.get_context()["rep_loc_id"] = $find("<%= rcbReportingLocation.ClientID %>").get_value();
                    }
                    function rcbSSN_OnClientSelectedIndexChanged(sender, args) {
                        if (sender.get_selectedItem() != null) {
                            $find(sender.get_id().replace("rcbSSN", "rtbName")).set_value(sender.get_selectedItem().get_attributes().getAttribute("mergeName"));
                        }
                    }

                    function rcbSSN_OnClientDropDownClosed(sender, args) {
                        if (sender.get_value() == "") {
                            $find("<%= rtbName.ClientID %>").set_value("");

                        }
                    }

                    //Added by Freeda.S.N(26-10-16)
                    //Added - Calling TelerikReport (CobraDisbursementDetails) From ReportsWS on 27-Feb-2020 by Suresh Kannan.R
                    function rbReport_OnClientClicking(sender, args) {                        
                        if (!Page_ClientValidate("valDate")) {
                            return false;
                        }
                        else {
                            var rdpReceiptFrom = $find("<%= rdpReceiptFrom.ClientID %>").get_selectedDate();
                            var rdpTo = $find("<%= rdpTo.ClientID %>").get_selectedDate();
                            if (rdpReceiptFrom != null && rdpTo != null) {
                                $find("<%= ralpCobraDisbursementDetails.ClientID %>").show("<%= tblCobraDisbursementDetails.ClientID %>");
                                var Param = "+P_grp_id=" + $find("<%= ucCobraGroup.ClientID %>" + "_rcbGroup").get_value() +
                                    "+p_rep_loc_id=" + $find("<%= rcbReportingLocation.ClientID %>").get_value() +
                                    "+p_pty_id=" + $find("<%= rcbSSN.ClientID %>").get_value() +
                                    "+p_start_date=+p_end_date=+p_rcv_start_date=" + rdpReceiptFrom.format("MM-dd-yyyy") +
                                    "+p_rcv_end_date=" + rdpTo.format("MM-dd-yyyy");

                                var trdxParam = "+P_grp_id=" + $find("<%= ucCobraGroup.ClientID %>" + "_rcbGroup").get_value() +
                                    "+p_rep_loc_id=" + $find("<%= rcbReportingLocation.ClientID %>").get_value() +
                                    "+p_pty_id=" + $find("<%= rcbSSN.ClientID %>").get_value() +
                                    "+p_rcv_start_date=" + rdpReceiptFrom.format("MM-dd-yyyy") +
                                    "+p_rcv_end_date=" + rdpTo.format("MM-dd-yyyy");

                                if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                                    var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                                    var i;
                                    for (i = 0; i < radioLength; i++) {
                                        if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                            if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                                PageMethods.RunCobraDisbursementDetailsReport(trdxParam, RunReportSuccess, RunReportFailure);
                                                break;
                                            }
                                            else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                                wsBackStage.GetReportFileName("cobra_disbursement_detail", "PDF", Param, RunReportSuccess, RunReportFailure);
                                                break;
                                            }
                                        }
                                    }
                                }
                                //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"	
                                else {
                                    if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                                        wsBackStage.GetReportFileName("cobra_disbursement_detail", "PDF", Param, RunReportSuccess, RunReportFailure);
                                    }
                                    else {
                                        PageMethods.RunCobraDisbursementDetailsReport(trdxParam, RunReportSuccess, RunReportFailure);
                                    }
                                }
                            }
                        }
                    }

                    function RunReportSuccess(returnMsg) {
                        if (returnMsg.split("|")[0] == "SUCCESS") {
                            document.getElementById("<%= hfParam.ClientID %>").value = returnMsg.split("|")[1];
                            $find("<%= rbFile.ClientID %>").click();
                        }
                        else {
                            alert(returnMsg.split("|")[1]);
                        }
                        $find("<%= ralpCobraDisbursementDetails.ClientId %>").hide("<%= tblCobraDisbursementDetails.ClientID %>");
                    }

                    function RunReportFailure(returnMsg) {
                        $find("<%= ralpCobraDisbursementDetails.ClientID %>").hide("<%= tblCobraDisbursementDetails.ClientID %>");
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
                //

                </script>
            </telerik:RadScriptBlock>
            <table id="tblCobraDisbursementDetails" runat="server">
                <tr>
                    <td valign="top" style="white-space: nowrap; padding-bottom: 5px" colspan="3">
                        <asp:Label ID="lblMandatory" runat="server" Text="Mandatory Parameters"></asp:Label>
                    </td>
                </tr>
                <tr>
                    <td width="90px" valign="top">
                        <asp:Label ID="lblReceiptFrom" runat="server" Text="Receipt From  "></asp:Label>
                    </td>
                    <td valign="top">
                        <telerik:RadDatePicker ID="rdpReceiptFrom" runat="server" DateInput-DateFormat="MM-dd-yyyy"
                            Calendar-ShowRowHeaders="false" Width="100px">
                            <DateInput ID="diReceiptFrom" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                TabIndex="1" MinDate="01-01-1800" MaxDate="12-31-3000">
                            </DateInput>
                        </telerik:RadDatePicker>
                        <asp:Label ID="lblAsDate" runat="server" ForeColor="Red" Text="*"></asp:Label>
                        <asp:RequiredFieldValidator ID="rfvReceiptFrom" runat="server" ControlToValidate="rdpReceiptFrom"
                            Display="Dynamic" ErrorMessage="<br/> Please select From date" ForeColor="Red"
                            ValidationGroup="valDate">
                        </asp:RequiredFieldValidator>
                    </td>
                    <td valign="top" width="15px">
                        <asp:Label ID="lblTo" runat="server" Text="To " Width="30px">
                        </asp:Label>
                    </td>
                    <td valign="top" style="padding-bottom: 5px">
                        <telerik:RadDatePicker ID="rdpTo" runat="server" DateInput-DateFormat="MM-dd-yyyy"
                            Calendar-ShowRowHeaders="false" Width="100px">
                            <DateInput ID="diTo" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey" TabIndex="2"
                                MinDate="01-01-1800" MaxDate="12-31-3000">
                            </DateInput>
                        </telerik:RadDatePicker>
                        <asp:Label ID="lblmandTo" runat="server" ForeColor="Red" Text="*"></asp:Label>
                        <asp:RequiredFieldValidator ID="rfvTo" runat="server" ControlToValidate="rdpTo" Display="Dynamic"
                            ErrorMessage="<br/> Please select To date" ForeColor="Red" ValidationGroup="valDate">
                        </asp:RequiredFieldValidator>
                        <asp:CompareValidator ID="cvTo" runat="server" ControlToValidate="rdpTo" Display="Dynamic"
                            ControlToCompare="rdpReceiptFrom" Operator="GreaterThanEqual" ErrorMessage="<br/> Please check the date range"
                            ForeColor="Red" ValidationGroup="valDate"></asp:CompareValidator>
                    </td>
                </tr>
                <tr>
                    <td valign="top" style="white-space: nowrap; padding-bottom: 5px" colspan="3">
                        <asp:Label ID="lblOptional" runat="server" Text="Optional Parameters"></asp:Label>
                    </td>
                </tr>
                <tr>
                    <td valign="top">
                        <asp:Label ID="lblGroupNumber" runat="server" Text="Group ">
                        </asp:Label>
                    </td>
                    <td width="175px">
                        <uc:ucCobraGroup ID="ucCobraGroup" runat="server" />
                    </td>
                    <td colspan="3">
                        <telerik:RadTextBox ID="rtbGroupName" runat="server" ReadOnly="true" Width="300px"
                            onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                        </telerik:RadTextBox>
                    </td>
                </tr>
                <tr>
                    <td valign="top">
                        <asp:Label ID="lblReportingLocation" runat="server" Width="80px" Text="Bill Location "></asp:Label>
                    </td>
                    <td>
                        <telerik:RadComboBox ID="rcbReportingLocation" runat="server" EnableLoadOnDemand="true"
                            DropDownWidth="350px" EmptyMessage="" AutoPostBack="false" Width="150px" TabIndex="4"
                            MarkFirstMatch="true" Filter="StartsWith" ChangeTextOnKeyBoardNavigation="true"
                            HighlightTemplatedItems="true" OnClientKeyPressing="OnClientKeyPressing" OnClientSelectedIndexChanged="rcbReportingLocation_OnClientSelectedIndexChanged"
                            OnClientItemsRequesting="rcbReportingLocation_OnClientItemsRequesting" OnClientItemsRequested="rcbCobraDisbursement_OnClientItemsRequested"
                            OnClientDropDownClosed="rcbReportingLocation_OnClientDropDownClosed">
                            <HeaderTemplate>
                                <table>
                                    <tr>
                                        <td align="left" style="width: 80px">
                                            <asp:Label ID="lblLocation" runat="server" Text="Location"></asp:Label>
                                        </td>
                                        <td align="left" style="width: 200px">
                                            <asp:Label ID="lblDescription" runat="server" Text="Description"></asp:Label>
                                        </td>
                                    </tr>
                                </table>
                            </HeaderTemplate>
                            <ClientItemTemplate>
                            <table >
                                <tr>
                                   <td align="left" style="width:80px">
                                         #= Text #
                                   </td>
                                   <td align="left" style="width:200px">
                                        #= Attributes.description #
                                   </td>
                                </tr>
                            </table>
                            </ClientItemTemplate>
                            <WebServiceSettings Path="~/wsCobra.asmx" Method="GetReportingLocation">
                            </WebServiceSettings>
                        </telerik:RadComboBox>
                    </td>
                    <td colspan="2">
                        <telerik:RadTextBox ID="rtbDescription" runat="server" ReadOnly="true" Width="300px"
                            onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                        </telerik:RadTextBox>
                    </td>
                </tr>
                <tr>
                    <td valign="top">
                        <asp:Label ID="lblSSN" runat="server" Text="SSN  "></asp:Label>
                    </td>
                    <td>
                        <telerik:RadComboBox ID="rcbSSN" runat="server" EnableLoadOnDemand="true" DropDownWidth="650px"
                            AutoPostBack="false" Width="150px" TabIndex="5" MarkFirstMatch="true"
                            ChangeTextOnKeyBoardNavigation="true" HighlightTemplatedItems="true" OnClientKeyPressing="OnClientKeyPressing"
                            OnClientSelectedIndexChanged="rcbSSN_OnClientSelectedIndexChanged" OnClientItemsRequesting="rcbSSN_OnClientItemsRequesting"
                            OnClientItemsRequested="rcbCobraDisbursement_OnClientItemsRequested" OnClientDropDownClosed="rcbSSN_OnClientDropDownClosed">
                            <HeaderTemplate>
                                <table>
                                    <tr>
                                        <td style="width: 120px;">
                                            <asp:Label ID="lblHdrSSN" runat="server" Text="SSN"></asp:Label>
                                        </td>
                                        <td style="width: 120px;">
                                            <asp:Label ID="lblHdrMemberID" runat="server" Text="Member ID"></asp:Label>
                                        </td>
                                        <td style="width: 100px;">
                                            <asp:Label ID="lblHdrBirthDate" runat="server" Text="Birth Date"></asp:Label>
                                        </td>
                                        <td style="width: 150px;">
                                            <asp:Label ID="lblHdrFirstName" runat="server" Text="First Name"></asp:Label>
                                        </td>
                                        <td>
                                            <asp:Label ID="lblHdrName" runat="server" Text="Name"></asp:Label>
                                        </td>
                                    </tr>
                                </table>
                            </HeaderTemplate>
                            <ClientItemTemplate>
                                <table>
                                    <tr>
                                        <td style="width: 120px; ">
                                                #= Text #
                                        </td>
                                        <td style="width: 120px; ">
                                            #= Attributes.member_id #
                                        </td>
                                        <td  style="width: 100px; " >
                                                #= Attributes.birth_date #     
                                        </td>
                                        <td  style="width: 150px; " >
                                                #= Attributes.first_name #     
                                        </td>
                                        <td>
                                                #= Attributes.name #     
                                        </td>
                                    </tr>
                                </table>
                            </ClientItemTemplate>
                            <WebServiceSettings Path="../wsCobra.asmx" Method="GetSSN">
                            </WebServiceSettings>
                        </telerik:RadComboBox>
                    </td>
                    <td colspan="2">
                        <telerik:RadTextBox ID="rtbName" runat="server" ReadOnly="true" Width="300px" onkeydown="PreventBackSpaceTemp(this, event);"
                            ClientEvents-OnKeyPress="RestrictEnterKey">
                        </telerik:RadTextBox>
                    </td>
                </tr>
                <tr>
                    <td colspan="2" valign="top">
                        <telerik:RadButton ID="rbReport" runat="server" Text="Generate Report" ToolTip="Enter value for Generate Report"
                            ValidationGroup="valDate" TabIndex="6" AutoPostBack="false" OnClientClicking="rbReport_OnClientClicking">
                        </telerik:RadButton>
                    </td>
                </tr>
            </table>
            <table>
                <tr>
                    <td>
                        <asp:HiddenField ID="hfParam" runat="server" />
                        <telerik:RadButton ID="rbFile" runat="server" Style="display: none;">
                        </telerik:RadButton>
                    </td>
                </tr>
            </table>
            <asp:HiddenField ID="hfDefaultToTrdx" runat="server" />
        </div>
    </form>
</body>
</html>
