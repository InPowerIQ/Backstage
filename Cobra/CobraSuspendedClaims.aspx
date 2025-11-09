<%@ Page Language="VB" AutoEventWireup="false" CodeFile="CobraSuspendedClaims.aspx.vb" Inherits="Cobra_CobraSuspendedClaims" %>

<%@ Register Src="~/Tools/ucCobraGroup.ascx" TagName="ucCobraGroup" TagPrefix="UC" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
    <title></title>
</head>
<body>
    <form id="frmCobraSuspendedClaims" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmCobraSuspendedClaims" runat="server" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
                </asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpCobraSuspendedClaims" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadScriptBlock ID="rsbCobraSuspendedClaims" runat="server">
            <script type="text/javascript" language="javascript">
                var alertFlag = "YES";

                // Redirect to WelcomeScreen.aspx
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
                        $find("<%= rtbGroupName.ClientID %>").set_value(sender.get_selectedItem().get_attributes().getAttribute("name"));
                        document.getElementById("<%= hfGrpID.ClientID %>").value = sender.get_selectedItem().get_value();
                        var combo = $find("<%=rcbReportingLocation.ClientID %>");
                        combo.clearSelection();
                        combo.get_items().clear();
                        combo.commitChanges();
                        $find("<%= rtbDescription.ClientID %>").set_value("");
                        var combobox = $find("<%= rcbSSN.ClientID %>");
                        combobox.clearSelection();
                        combobox.get_items().clear();
                        combobox.commitChanges();
                        $find("<%= rtbName.ClientID %>").set_value("");
                    }
                }

                function Group_OnClientDropDownClosed(sender, args) {
                    if (sender.get_value() == "") {
                        $find("<%= rtbGroupName.ClientID %>").set_value("");
                        document.getElementById("<%= hfGrpID.ClientID %>").value = "";
                        var combo = $find("<%=rcbReportingLocation.ClientID %>");
                        combo.clearSelection();
                        combo.get_items().clear();
                        combo.commitChanges();
                        $find("<%= rtbDescription.ClientID %>").set_value("");
                        var combobox = $find("<%= rcbSSN.ClientID %>");
                        combobox.clearSelection();
                        combobox.get_items().clear();
                        combobox.commitChanges();
                        $find("<%= rtbName.ClientID %>").set_value("");
                    }
                }

                function OnClientKeyPressing(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        if (args.get_domEvent().keyCode == "9" || args.get_domEvent().keyCode == "13") {
                            sender.set_value(sender.get_highlightedItem().get_value());
                        }
                    }
                }

                function rcbReportingLocation_OnClientItemsRequesting(sender, args) {
                    sender.trackChanges();
                    args.get_context()["matchStr"] = sender.get_text();
                    args.get_context()["grp_id"] = document.getElementById("<%= hfGrpID.ClientID %>").value;
                }

                function rcbReportingLocation_OnClientItemsRequested(sender, args) {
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
                                sender.get_items().clear();
                                sender.hideDropDown();
                                if (alertFlag == "YES") {
                                    alertFlag = "NO";
                                    alert("Problem in getting Bill Location. Please contact administrator");
                                    return false;
                                }
                            }
                        }
                    }
                }

                function rcbReportingLocation_OnClientSelectedIndexChanged(sender, args) {
                    if (sender.get_selectedItem() != null) {
                        $find("<%= rtbDescription.ClientID %>").set_value(sender.get_selectedItem().get_attributes().getAttribute("description"));
                        var combobox = $find("<%= rcbSSN.ClientID %>");
                        combobox.clearSelection();
                        combobox.get_items().clear();
                        combobox.commitChanges();
                        $find("<%= rtbName.ClientID %>").set_value("");
                    }
                }

                function rcbReportingLocation_OnClientDropDownClosed(sender, args) {
                    if (sender.get_value() == "") {
                        $find("<%= rtbDescription.ClientID %>").set_value("");
                        var combobox = $find("<%= rcbSSN.ClientID %>");
                        combobox.clearSelection();
                        combobox.get_items().clear();
                        combobox.commitChanges();
                        $find("<%= rtbName.ClientID %>").set_value("");
                    }
                }

                function rcbSSN_OnClientSelectedIndexChanged(sender, args) {
                    if (sender.get_selectedItem() != null) {
                        $find("<%= rtbName.ClientID %>").set_value(sender.get_selectedItem().get_attributes().getAttribute("mergeName"));
                    }
                }

                function rcbSSN_OnClientDropDownClosed(sender, args) {
                    if (sender.get_value() == "") {
                        $find("<%= rtbName.ClientID %>").set_value("");
                    }
                }

                function rcbSSN_OnClientItemsRequesting(sender, args) {
                    args.get_context()["match"] = sender.get_text();
                    args.get_context()["grp_id"] = document.getElementById("<%= hfGrpID.ClientID %>").value;
                    args.get_context()["rep_loc_id"] = $find("<%= rcbReportingLocation.ClientID %>").get_value();
                }

                function rcbSSN_OnClientItemsRequested(sender, args) {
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
                                sender.get_items().clear();
                                sender.hideDropDown();
                                if (alertFlag == "YES") {
                                    alertFlag = "NO";
                                    alert("Problem in getting SSN. Please contact administrator");
                                    return false;
                                }
                            }
                        }
                    }
                }
                // Added By Reshma.R On 26-Oct-2016 ----------Start

             function rbReport_OnClientClicking(sender, args) {
                    if (!Page_ClientValidate("valDate")) {
                        args.set_cancel(true);
                    }
                    else {
                        if ($find("<%=rdpAsOfDate.ClientID %>").get_selectedDate() != null) {
                            $find("<%= ralpCobraSuspendedClaims.ClientID%>").show("<%=tblCobraSuspendedClaims.ClientID%>");
                            var AsOfDate = $find("<%=rdpAsOfDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                            var paramlist = "+P_grp_id=" + $find("<%= ucCobraGroup.ClientID%>" + "_rcbGroup").get_value() +
                                        "+p_rep_loc_id=" + $find("<%= rcbReportingLocation.ClientID %>").get_value() +
                                        "+p_pty_id=" + $find("<%=rcbSSN.ClientID %>").get_value() +
                                        "+p_asofdate=" + AsOfDate;
                            //Added by Haris on 20-Feb-2020   TelerikReport(CobraSuspendedClm) from ReportWS
                            // If Show_Report_Button="Y" and Default_to_trdx ="Y(or)N"
                            // If NewTechnolgy and rdf radio buttons are created
                            if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                                var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                                var i;
                                for (i = 0; i < radioLength; i++) {
                                    if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                        if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                            PageMethods.RunCobraSuspendedClaimReport(paramlist, RunReportSuccess, RunReportFailure);
                                            break;
                                        }
                                        else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                            wsBackStage.GetReportFileName("cobra_suspended_clm", "PDF", paramlist, RunReportSuccess, RunReportFailure);
                                            break;
                                        }
                                    }
                                }
                            }
                                //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"
                            else {
                                if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                                    wsBackStage.GetReportFileName("cobra_suspended_clm", "PDF", paramlist, RunReportSuccess, RunReportFailure);
                                }
                                else {
                                    PageMethods.RunCobraSuspendedClaimReport(paramlist, RunReportSuccess, RunReportFailure);
                                }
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
                    }
                    $find("<%= ralpCobraSuspendedClaims.ClientID%>").hide("<%= tblCobraSuspendedClaims.ClientID%>");
                }

                function RunReportFailure(retval) {
                    $find("<%= ralpCobraSuspendedClaims.ClientID%>").hide("<%= tblCobraSuspendedClaims.ClientID%>");
                    alert(retval.get_message());
                }
                // End
              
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
        <table id="tblCobraSuspendedClaims" runat="server" style="table-layout: fixed">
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
                                        <td width="80px" valign="middle">
                                            <asp:Label ID="lblAsOfDate" runat="server" Text="As of Date"></asp:Label>
                                        </td>
                                        <td>
                                            <telerik:RadDatePicker ID="rdpAsOfDate" runat="server" CssClass="rsAdvDatePicker" 
                                                MinDate="1900-01-01" DateInput-DateFormat="MM-dd-yyyy" Calendar-ShowRowHeaders="false" 
                                                Width="100px">
                                                <DateInput ID="diAsOfDate" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey" 
                                                    TabIndex="1">
                                                </DateInput>
                                            </telerik:RadDatePicker>
                                            <asp:Label ID="lblAsDate" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td>
                                        </td>
                                        <td>
                                            <asp:RequiredFieldValidator ID="rfvAsOfDate" runat="server" ControlToValidate="rdpAsOfDate" 
                                                Display="Dynamic" ErrorMessage="Please select As of Date" ForeColor="Red"
                                                ValidationGroup="valDate">
                                            </asp:RequiredFieldValidator>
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
                                        <td>
                                            <asp:Label ID="lblGroupNumber" runat="server" Text="Group">
                                            </asp:Label>
                                        </td>
                                        <td width="175px">
                                            <UC:ucCobraGroup ID="ucCobraGroup" runat="server" />
                                        </td>
                                        <td style="width: 300px">
                                            <telerik:RadTextBox ID="rtbGroupName" runat="server" ReadOnly="true" Width="300px"
                                                onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                                            </telerik:RadTextBox>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td>
                                            <asp:Label ID="lblReportingLocation" runat="server" Width="80px" Text="Bill Location"></asp:Label>
                                        </td>
                                        <td>
                                            <telerik:RadComboBox ID="rcbReportingLocation" runat="server" MarkFirstMatch="true" 
                                                Filter="StartsWith" ChangeTextOnKeyBoardNavigation="true" HighlightTemplatedItems="true" 
                                                Width="150px" DropDownWidth="560px" EnableLoadOnDemand="true" AutoPostBack="false" 
                                                OnClientKeyPressing="OnClientKeyPressing" OnClientItemsRequesting="rcbReportingLocation_OnClientItemsRequesting" 
                                                OnClientItemsRequested="rcbReportingLocation_OnClientItemsRequested" TabIndex="3" 
                                                OnClientSelectedIndexChanged="rcbReportingLocation_OnClientSelectedIndexChanged" 
                                                OnClientDropDownClosed="rcbReportingLocation_OnClientDropDownClosed">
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
                                        <td colspan="2" style="width: 300px">
                                            <telerik:RadTextBox ID="rtbDescription" runat="server" ReadOnly="true" Width="300px" 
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
                                                OnClientItemsRequested="rcbSSN_OnClientItemsRequested" OnClientDropDownClosed="rcbSSN_OnClientDropDownClosed">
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
                                                            <td align="left" style="width:120px;">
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
                                            <telerik:RadTextBox ID="rtbName" runat="server" ReadOnly="true" Width="300px" onkeydown="PreventBackSpaceTemp(this, event);" 
                                                ClientEvents-OnKeyPress="RestrictEnterKey">
                                            </telerik:RadTextBox>
                                        </td>
                                    </tr>
                                </table>
                            </td>
                        </tr>
                    </table>
                    <table>
                        <tr>
                            <td height="40px" valign="middle">
                                <telerik:RadButton ID="rbReport" runat="server" Text="Generate Report" ValidationGroup="valDate" 
                                    TabIndex="5" ToolTip="Enter value for Generate Report" AutoPostBack="false" OnClientClicking="rbReport_OnClientClicking">
                                </telerik:RadButton>
                            </td>
                        </tr>
                    </table>
                    <telerik:RadButton ID="rbFile" runat="server" Style="display: none;">
                    </telerik:RadButton>
                    <asp:HiddenField ID="hfParam" runat="server" />
                    <table>
                        <tr>
                            <td>
                                <asp:HiddenField ID="hfGrpID" runat="server" />
                                <asp:HiddenField ID="hfDefaultToTrdx" runat="server" Value="" />
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
