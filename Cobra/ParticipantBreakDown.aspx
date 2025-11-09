<%@ Page Language="VB" AutoEventWireup="false" CodeFile="ParticipantBreakDown.aspx.vb"
    Inherits="Cobra_ParticipantBreakDown" %>

<%@ Register Src="~/Tools/ucCobraGroup.ascx" TagName="ucGroupForGrid" TagPrefix="UC" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmParticipantBreakDown" runat="server">
        <div>
            <telerik:RadScriptManager ID="rsmParticipantBreakDown" runat="server" EnablePageMethods="true">
                <Scripts>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js"></asp:ScriptReference>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js"></asp:ScriptReference>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js"></asp:ScriptReference>
                </Scripts>
            </telerik:RadScriptManager>
            <telerik:RadAjaxLoadingPanel ID="ralpParticipantBreakDown" runat="server">
            </telerik:RadAjaxLoadingPanel>
            <telerik:RadScriptBlock ID="rsNonPaymentTermReport" runat="server">
                <script type="text/javascript" language="javascript">
                    var alertFlag = "YES";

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

                    function Group_SelectedIndexChanged(sender, args) {
                        if (sender.get_selectedItem() != null) {
                            $find("<%= rtbGrpName.ClientID %>").set_value(sender.get_selectedItem().get_attributes().getAttribute("name"));
                            var grp_id = sender.get_selectedItem().get_value();
                            document.getElementById("<%= hfGrpID.ClientID %>").value = grp_id;
                            var combo = $find("<%=rcbReportingLocation.ClientID %>");
                            combo.clearSelection();
                            combo.get_items().clear();
                            $find("<%= rtbBillLocationDesc.ClientID %>").set_value("");
                            var combobox = $find("<%= rcbSSN.ClientID %>");
                            combobox.clearSelection();
                            combobox.get_items().clear();
                            $find("<%= rtbEmpName.ClientID %>").set_value("");
                        }
                    }

                    function Group_OnClientDropDownClosed(sender, args) {
                        if (sender.get_value() == "") {
                            $find("<%= rtbGrpName.ClientID %>").set_value("");
                            document.getElementById("<%= hfGrpID.ClientID %>").value = "";
                            var combo = $find("<%=rcbReportingLocation.ClientID %>");
                            combo.clearSelection();
                            combo.get_items().clear();
                            $find("<%= rtbBillLocationDesc.ClientID %>").set_value("");
                            var combobox = $find("<%= rcbSSN.ClientID %>");
                            combobox.clearSelection();
                            combobox.get_items().clear();
                            $find("<%= rtbEmpName.ClientID %>").set_value("");
                        }
                    }

                    function rcbReportingLocation_OnClientItemsRequesting(sender, args) {
                        args.get_context()["matchStr"] = sender.get_text();
                        args.get_context()["grp_id"] = document.getElementById("<%= hfGrpID.ClientID %>").value;
                    }

                    function rcbReportingLocation_OnClientSelectedIndexChanged(sender, args) {
                        if (sender.get_selectedItem() != null) {
                            $find("<%= rtbBillLocationDesc.ClientID %>").set_value(sender.get_selectedItem().get_attributes().getAttribute("description"));
                            var combobox = $find("<%= rcbSSN.ClientID %>");
                            combobox.clearSelection();
                            combobox.get_items().clear();
                            $find("<%= rtbEmpName.ClientID %>").set_value("");
                        }
                    }

                    function rcbReportingLocation_OnClientDropDownClosed(sender, args) {
                        if (sender.get_value() == "") {
                            $find("<%= rtbBillLocationDesc.ClientID %>").set_value("");
                            var combobox = $find("<%= rcbSSN.ClientID %>");
                            combobox.clearSelection();
                            combobox.get_items().clear();
                            $find("<%= rtbEmpName.ClientID %>").set_value("");
                        }
                    }

                    // Updated By Vigesh Babu.S.S on 10-26-2016 To Update the Validation 
                    function rbGenerateReport_OnClientClicking(sender, args) {
                        var rdpFromDate = $find("<%= rdpFromDate.ClientID %>").get_selectedDate();
                        var rdpToDate = $find("<%= rdpToDate.ClientID %>").get_selectedDate();
                        var rdpCheckFromDate = $find("<%= rdpCheckFromDate.ClientID %>").get_selectedDate();
                        var rdpCheckToDate = $find("<%= rdpCheckToDate.ClientID %>").get_selectedDate();

                        if (!Page_ClientValidate("valParticipant")) {
                            args.set_cancel(true);
                            return false;
                        }

                        if (document.getElementById("<%= hfGrpID.ClientID %>").value == "") {
                            alert("Please enter the group number");
                            args.set_cancel(true);
                        }
                        else {
                            if (rdpFromDate == null && rdpCheckFromDate == null) {
                                alert("Please select either Applied date or check received date");
                                args.set_cancel(true);
                            }
                            else {
                                if ((rdpFromDate != null & rdpToDate == null) || (rdpFromDate == null && rdpToDate != null)) {
                                    alert("Please check the Applied date range");
                                    args.set_cancel(true);
                                }
                                else if ((rdpCheckFromDate != null && rdpCheckToDate == null) || (rdpCheckFromDate == null && rdpCheckToDate != null)) {
                                    alert("Please check the Applied date range");
                                    args.set_cancel(true);
                                }
                            }
                        }
                    }

                    // Added by Vignesh Babu.S.S on 10-26-2016 To Generate the Report File -- Start
                    function rbGenerateReport_OnClientClicked(sender, args) {
                        $find('<%= ralpParticipantBreakDown.ClientID %>').show('<%= tblNonPaymentTermReport.ClientID %>');
                        var paramList = "+P_grp_id=" + $find("<%= ucGroupForGrid.ClientID%>" + "_rcbGroup").get_value() +
                            "+p_rep_loc_id=" + $find("<%= rcbReportingLocation.ClientID %>").get_value() +
                            "+p_pty_id=" + $find("<%= rcbSSN.ClientID %>").get_value() +
                            "+p_from_date=" + (($find("<%= rdpFromDate.ClientID %>").get_selectedDate() != null) ? $find("<%= rdpFromDate.ClientID %>").get_selectedDate().format("MM/dd/yyyy") : "") +
                            "+p_End_date=" + (($find("<%= rdpToDate.ClientID%>").get_selectedDate() != null) ? $find("<%= rdpToDate.ClientID%>").get_selectedDate().format("MM/dd/yyyy") : "") +
                            "+p_rec_from_date=" + (($find("<%= rdpCheckFromDate.ClientID%>").get_selectedDate() != null) ? $find("<%= rdpCheckFromDate.ClientID%>").get_selectedDate().format("MM/dd/yyyy") : "") +
                            "+p_rec_End_date=" + (($find("<%= rdpCheckToDate.ClientID%>").get_selectedDate() != null) ? $find("<%= rdpCheckToDate.ClientID%>").get_selectedDate().format("MM/dd/yyyy") : "");
                        // Added by Muthukaalai G on 02-Mar-2020 - Calling TelerikReport (CobraPcpPayBrk) From ReportsWS
                        // If Show_Report_Button="Y" and Default_to_trdx ="Y(or)N"
                        // If NewTechnolgy and rdf radio buttons are created
                        if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                            var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                            var i;
                            for (i = 0; i < radioLength; i++) {
                                if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                    if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                        PageMethods.RunCobraPcpPayBrkReport(paramList, RunReportSuccess, RunReportFailure);
                                        break;
                                    }
                                    else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                        wsBackStage.GetReportFileName("cobra_pcp_pay_brk", "PDF", paramList, RunReportSuccess, RunReportFailure);
                                        break;
                                    }
                                }
                            }
                        }
                        //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"
                        else {
                            if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                                wsBackStage.GetReportFileName("cobra_pcp_pay_brk", "PDF", paramList, RunReportSuccess, RunReportFailure);
                            }
                            else {
                                PageMethods.RunCobraPcpPayBrkReport(paramList, RunReportSuccess, RunReportFailure);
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
                        $find('<%= ralpParticipantBreakDown.ClientID %>').hide('<%= tblNonPaymentTermReport.ClientID %>');
                    }

                    function RunReportFailure(retval) {
                        $find('<%= ralpParticipantBreakDown.ClientID %>').hide('<%= tblNonPaymentTermReport.ClientID %>');
                        alert(retval.get_message())
                    }
                    // -- End

                    function rcbSSN_OnClientItemsRequesting(sender, args) {
                        args.get_context()["match"] = sender.get_text();
                        args.get_context()["grp_id"] = document.getElementById("<%= hfGrpID.ClientID %>").value;
                        args.get_context()["rep_loc_id"] = $find("<%= rcbReportingLocation.ClientID %>").get_value();
                    }

                    function rcbComboBox_OnClientItemsRequested(sender, args) {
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


                    function OnClientKeyPressing(sender, args) {
                        if (sender.get_highlightedItem() != null) {
                            if ((args.get_domEvent().keyCode == "9") || (args.get_domEvent().keyCode == "13")) {
                                sender.set_value(sender.get_highlightedItem().get_value());
                            }
                        }
                    }

                    function rcbSSN_OnClientSelectedIndexChanged(sender, args) {
                        if (sender.get_selectedItem() != null) {
                            $find("<%= rtbEmpName.ClientID %>").set_value(sender.get_selectedItem().get_attributes().getAttribute("mergeName"));
                        }
                    }

                    function rcbSSN_OnClientDropDownClosed(sender, args) {
                        if (sender.get_value() == "") {
                            $find("<%= rtbEmpName.ClientID %>").set_value("");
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
            <table id="tblNonPaymentTermReport" runat="server">
                <tr>
                    <td>
                        <table>
                            <tr>
                                <td>
                                    <asp:Label ID="lblManParams" runat="server" Text="Mandatory Parameters"></asp:Label>
                                </td>
                            </tr>
                            <tr>
                                <td>
                                    <table>
                                        <tr>
                                            <td width="120px">
                                                <asp:Label ID="lblGrpNum" runat="server" Text="Group"></asp:Label>
                                            </td>
                                            <td width="165px">
                                                <UC:ucGroupForGrid ID="ucGroupForGrid" runat="server" />
                                            </td>
                                            <td>
                                                <telerik:RadTextBox ID="rtbGrpName" runat="server" ReadOnly="true" Width="300px"
                                                    onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                </telerik:RadTextBox>
                                            </td>
                                        </tr>
                                        <tr>
                                            <td>
                                                <asp:Label ID="lblLocation" runat="server" Text="Bill Location"></asp:Label>
                                            </td>
                                            <td>
                                                <telerik:RadComboBox ID="rcbReportingLocation" runat="server" MarkFirstMatch="true"
                                                    Filter="StartsWith" ChangeTextOnKeyBoardNavigation="true" HighlightTemplatedItems="true"
                                                    Width="150px" DropDownWidth="560px" EnableLoadOnDemand="true" AutoPostBack="false"
                                                    TabIndex="2" AppendDataBoundItems="true" OnClientSelectedIndexChanged="rcbReportingLocation_OnClientSelectedIndexChanged"
                                                    OnClientKeyPressing="OnClientKeyPressing" OnClientItemsRequesting="rcbReportingLocation_OnClientItemsRequesting"
                                                    OnClientItemsRequested="rcbComboBox_OnClientItemsRequested" OnClientDropDownClosed="rcbReportingLocation_OnClientDropDownClosed">
                                                    <HeaderTemplate>
                                                        <table>
                                                            <tr>
                                                                <td align="left" style="width: 150px">
                                                                    <asp:Label ID="lblLocation" runat="server" Text="Location"></asp:Label>
                                                                </td>
                                                                <td align="left">
                                                                    <asp:Label ID="lblDescription" runat="server" Text="Description"></asp:Label>
                                                                </td>
                                                            </tr>
                                                        </table>
                                                    </HeaderTemplate>
                                                    <ClientItemTemplate>
                                                  <table>
                                                   <tr>
                                                      <td align="left" style="width:150px">
                                                            #= Text #
                                                      </td>
                                                      <td align="left" >
                                                           #= Attributes.description #
                                                      </td>
                                                   </tr>
                                                 </table>
                                                    </ClientItemTemplate>
                                                    <WebServiceSettings Path="~/wsCobra.asmx" Method="GetReportingLocation">
                                                    </WebServiceSettings>
                                                </telerik:RadComboBox>
                                            </td>
                                            <td>
                                                <telerik:RadTextBox ID="rtbBillLocationDesc" runat="server" ReadOnly="true" Width="300px"
                                                    onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                </telerik:RadTextBox>
                                            </td>
                                        </tr>
                                        <tr>
                                            <td>
                                                <asp:Label ID="lblSSN" runat="server" Text="SSN"></asp:Label>
                                            </td>
                                            <td>
                                                <telerik:RadComboBox ID="rcbSSN" runat="server" EnableLoadOnDemand="true" EnableVirtualScrolling="true"
                                                    DropDownWidth="620px" AutoPostBack="false" Width="150px" TabIndex="4" MarkFirstMatch="true"
                                                    ChangeTextOnKeyBoardNavigation="true" OnClientKeyPressing="OnClientKeyPressing"
                                                    OnClientSelectedIndexChanged="rcbSSN_OnClientSelectedIndexChanged" OnClientItemsRequesting="rcbSSN_OnClientItemsRequesting"
                                                    OnClientItemsRequested="rcbComboBox_OnClientItemsRequested" OnClientDropDownClosed="rcbSSN_OnClientDropDownClosed">
                                                    <HeaderTemplate>
                                                        <table>
                                                            <tr>
                                                                <td style="width: 100px;" align="left">
                                                                    <asp:Label ID="lblHdrSSN" runat="server" Text="SSN"></asp:Label>
                                                                </td>
                                                                <td style="width: 120px;" align="left">
                                                                    <asp:Label ID="lblHdrMemberID" runat="server" Text="Member ID"></asp:Label>
                                                                </td>
                                                                <td style="width: 100px;" align="left">
                                                                    <asp:Label ID="lblHdrDOB" runat="server" Text="DOB"></asp:Label>
                                                                </td>
                                                                <td style="width: 150px;" align="left">
                                                                    <asp:Label ID="lblHdrFirstName" runat="server" Text="First Name"></asp:Label>
                                                                </td>
                                                                <td align="left">
                                                                    <asp:Label ID="lblHdrName" runat="server" Text="Name"></asp:Label>
                                                                </td>
                                                            </tr>
                                                        </table>
                                                    </HeaderTemplate>
                                                    <ClientItemTemplate>
                                                    <table>
                                                        <tr>
                                                            <td align="left" style="width: 100px; ">
                                                                 #= Text #
                                                            </td> 
                                                            <td align="left" style="width: 120px;">
                                                                #= Attributes.member_id #
                                                            </td>
                                                            <td  align="left" style="width: 100px; " >
                                                                 #= Attributes.birth_date #     
                                                            </td>                                                           
                                                             <td align="left" style="width: 150px; " >
                                                                 #= Attributes.first_name #     
                                                            </td>
                                                             <td align="left">
                                                                 #= Attributes.name #     
                                                            </td>                                                           
                                                        </tr>
                                                     </table>
                                                    </ClientItemTemplate>
                                                    <WebServiceSettings Path="../wsCobra.asmx" Method="GetSSN">
                                                    </WebServiceSettings>
                                                </telerik:RadComboBox>
                                            </td>
                                            <td>
                                                <telerik:RadTextBox ID="rtbEmpName" runat="server" ReadOnly="true" Width="300px"
                                                    onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                </telerik:RadTextBox>
                                            </td>
                                        </tr>
                                    </table>
                                </td>
                            </tr>
                        </table>
                        <table>
                            <tr>
                                <td>
                                    <asp:Label ID="lblOptParams" runat="server" Text="Optional Parameters"></asp:Label>
                                </td>
                            </tr>
                            <tr>
                                <td>
                                    <table>
                                        <tr>
                                            <td width="120px" valign="top">
                                                <asp:Label ID="lblFromDate" runat="server" Text="Applied Date - From">
                                                </asp:Label>
                                            </td>
                                            <td width="135px" valign="top">
                                                <telerik:RadDatePicker ID="rdpFromDate" runat="server" CssClass="rsAdvDatePicker"
                                                    MinDate="1900-01-01" MaxDate="01-01-3000" DateInput-DateFormat="MM-dd-yyyy" Width="100px">
                                                    <DateInput ID="diFromDate" TabIndex="4" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                    </DateInput>
                                                </telerik:RadDatePicker>
                                            </td>
                                            <td width="25px" valign="top">
                                                <asp:Label ID="lblToDate" runat="server" Text="To">
                                                </asp:Label>
                                            </td>
                                            <td valign="top">
                                                <telerik:RadDatePicker ID="rdpToDate" runat="server" CssClass="rsAdvDatePicker" MinDate="1900-01-01"
                                                    MaxDate="01-01-3000" DateInput-DateFormat="MM-dd-yyyy" Width="100px">
                                                    <DateInput ID="diToDAte" TabIndex="5" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                    </DateInput>
                                                </telerik:RadDatePicker>
                                                <asp:CompareValidator ID="cvToDate" runat="server" ControlToValidate="rdpToDate"
                                                    ForeColor="Red" Display="Dynamic" Type="Date" Operator="GreaterThanEqual" ControlToCompare="rdpFromDate"
                                                    ErrorMessage="<br/> To Date should be greater than or equal to From Date" ValidationGroup="valParticipant">
                                                </asp:CompareValidator>
                                            </td>
                                        </tr>
                                        <tr>
                                            <td valign="top">
                                                <asp:Label ID="lblCheckDate" runat="server" Text="Check Date - From">
                                                </asp:Label>
                                            </td>
                                            <td valign="top">
                                                <telerik:RadDatePicker ID="rdpCheckFromDate" runat="server" CssClass="rsAdvDatePicker"
                                                    MinDate="1900-01-01" DateInput-DateFormat="MM-dd-yyyy" MaxDate="01-01-3000" Width="100px">
                                                    <DateInput ID="diCheckFromDate" TabIndex="6" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                    </DateInput>
                                                </telerik:RadDatePicker>
                                            </td>
                                            <td valign="top">
                                                <asp:Label ID="lblTo" runat="server" Text="To">
                                                </asp:Label>
                                            </td>
                                            <td valign="top">
                                                <telerik:RadDatePicker ID="rdpCheckToDate" runat="server" CssClass="rsAdvDatePicker"
                                                    MinDate="1900-01-01" DateInput-DateFormat="MM-dd-yyyy" MaxDate="01-01-3000" Width="100px">
                                                    <DateInput ID="diCheckToDate" TabIndex="7" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                    </DateInput>
                                                </telerik:RadDatePicker>
                                                <asp:CompareValidator ID="cvCheckToDate" runat="server" ControlToValidate="rdpCheckToDate"
                                                    ForeColor="Red" Display="Dynamic" Type="Date" Operator="GreaterThanEqual" ControlToCompare="rdpCheckFromDate"
                                                    ErrorMessage="<br/> To Date should be greater than or equal to From Date" ValidationGroup="valParticipant">
                                                </asp:CompareValidator>
                                            </td>
                                        </tr>
                                    </table>
                                </td>
                            </tr>
                        </table>
                        <table>
                            <tr>
                                <td>
                                    <telerik:RadButton ID="rbGenerateReport" runat="server" TabIndex="8" AutoPostBack="false"
                                        ValidationGroup="valParticipant" ToolTip="Enter value for Generate Report" Text="Generate Report"
                                        OnClientClicking="rbGenerateReport_OnClientClicking" OnClientClicked="rbGenerateReport_OnClientClicked">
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
                        <asp:HiddenField ID="hfGrpID" runat="server" />
                        <asp:HiddenField ID="hfDefaultToTrdx" runat="server" Value="" />
                    </td>
                </tr>
            </table>
            <telerik:RadButton ID="rbFile" runat="server" Style="display: none;" />
            <asp:HiddenField ID="hfParam" runat="server" />
        </div>
    </form>
</body>
</html>
