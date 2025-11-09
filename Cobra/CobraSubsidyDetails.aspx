<%@ Page Language="VB" AutoEventWireup="false" CodeFile="CobraSubsidyDetails.aspx.vb"
    Inherits="Cobra_CobraSubsidyDetails" %>

<%@ Register Src="~/Tools/ucCobraGroup.ascx" TagName="ucCobraGroup" TagPrefix="UC" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmCobraSubsidyDetails" runat="server">
        <div>
            <telerik:RadScriptManager ID="rsmCobraSubsidyDetails" runat="server" EnablePageMethods="true">
                <Scripts>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js"></asp:ScriptReference>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js"></asp:ScriptReference>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js"></asp:ScriptReference>
                </Scripts>
            </telerik:RadScriptManager>
            <telerik:RadAjaxLoadingPanel ID="ralpCobraSubsidyDetails" runat="server">
            </telerik:RadAjaxLoadingPanel>
            <telerik:RadScriptBlock ID="rsbCobraSubsidyDetails" runat="server">
                <script type="text/javascript" language="javascript">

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

                    function Group_SelectedIndexChanged(sender, args) {
                        if (sender.get_selectedItem() != null) {
                            var comboLocation = $find("<%=rcbReportingLocation.ClientID %>");
                            comboLocation.clearSelection();
                            comboLocation.get_items().clear();
                            comboLocation.commitChanges();
                            $find("<%= rtbDescription.ClientID %>").set_value("");
                            var comboSSN = $find("<%= rcbSSN.ClientID %>");
                            comboSSN.clearSelection();
                            comboSSN.get_items().clear();
                            comboSSN.commitChanges();
                            $find("<%= rtbName.ClientID %>").set_value("");

                            $find("<%= rtbGroupName.ClientID %>").set_value(args.get_item().get_attributes().getAttribute("name"));
                            //                        var grp_id = sender.get_selectedItem().get_value();
                            document.getElementById("<%= hfGrpID.ClientID %>").value = sender.get_selectedItem().get_value();
                        }
                    }

                    function Group_OnClientDropDownClosed(sender, args) {
                        if (sender.get_value() == "") {
                            $find("<%= rtbGroupName.ClientID %>").set_value("");
                            document.getElementById("<%= hfGrpID.ClientID %>").value = "";
                            var comboLocation = $find("<%=rcbReportingLocation.ClientID %>");
                            comboLocation.clearSelection();
                            comboLocation.get_items().clear();
                            comboLocation.commitChanges();
                            $find("<%= rtbDescription.ClientID %>").set_value("");
                            var comboSSN = $find("<%= rcbSSN.ClientID %>");
                            comboSSN.clearSelection();
                            comboSSN.get_items().clear();
                            comboSSN.commitChanges();
                            $find("<%= rtbName.ClientID %>").set_value("");
                        }
                    }

                    //-----------------------------Below functions are ReportingLocation radcombobox----------------//

                    function rcbReportingLocation_OnClientItemsRequesting(sender, args) {
                        sender.trackChanges();
                        args.get_context()["matchStr"] = sender.get_text();
                        args.get_context()["grp_id"] = document.getElementById("<%= hfGrpID.ClientID %>").value;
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
                                    sender.get_items().clear();
                                    sender.hideDropDown();
                                    if (alertFlag == "YES") {
                                        alertFlag = "NO";
                                        alert("Problem in getting Location. Please contact administrator");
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
                            comboSSN.commitChanges();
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
                            comboSSN.commitChanges();
                            $find("<%= rtbName.ClientID %>").set_value("");
                        }
                    }

                    //-----------------------------Below functions are SSN radcombobox----------------//

                    function rcbSSN_OnClientItemsRequesting(sender, args) {
                        args.get_context()["match"] = sender.get_text();
                        args.get_context()["grp_id"] = document.getElementById("<%= hfGrpID.ClientID %>").value;
                        args.get_context()["rep_loc_id"] = $find("<%= rcbReportingLocation.ClientID %>").get_value();
                    }

                    function rcbSSN_OnClientItemsRequested(sender, args) {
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

                    function rcbSSN_OnClientSelectedIndexChanged(sender, args) {
                        if (sender.get_selectedItem() != null) {
                            var mergeName = sender.get_selectedItem().get_attributes().getAttribute("mergeName");
                            $find(sender.get_id().replace("rcbSSN", "rtbName")).set_value(mergeName);
                        }
                    }

                    function rcbSSN_OnClientDropDownClosed(sender, args) {
                        if (sender.get_value() == "") {
                            $find("<%= rtbName.ClientID %>").set_value("");
                        }
                    }
                    //Added by Nandhinidevi on (08-Nov-2016)

                    function rbView_OnClientClicking(sender, args) {
                        if (!Page_ClientValidate("valDate")) {
                            return false;
                        }
                        else {
                            $find('<%= ralpCobraSubsidyDetails.ClientID %>').show('<%= tblCobraSubsidyDtls.ClientID %>');
                            var paramlist = "+P_grp_id=" + $find("<%= ucCobraGroup.ClientID%>_rcbGroup").get_value() +
                                "+p_rep_loc_id=" + $find("<%= rcbReportingLocation.ClientID%>").get_value() +
                                "+p_pty_id=" + $find("<%= rcbSSN.ClientID%>").get_value() +
                                "+p_from_date=" + $find("<%= rdpReceiptPeriod.ClientID%>").get_selectedDate().format("MM-dd-yyyy") +
                                "+p_to_date=" + $find("<%= rdpToDate.ClientID%>").get_selectedDate().format("MM-dd-yyyy");
                            // Report Conversion
                            // If Show_Report_Button="Y" and Default_to_Trdx="Y(OR)N"
                            // If NewTechnology and rdf radio buttons are created
                            if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                                var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                                var i;
                                for (i = 0; i < radioLength; i++) {
                                    if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                        if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                            PageMethods.RunCobraSubsidyDetail(paramlist, GetReportFileNameSuccess, GetReportFileNameFailure);
                                            // To call new trdx report via webservice call  
                                            break;
                                        }
                                        else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                            wsBackStage.GetReportFileName("cobra_subsidy_detail", "PDF", paramlist, GetReportFileNameSuccess, GetReportFileNameFailure);
                                            break;
                                        }
                                    }
                                }
                            }
                            //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"
                            else {
                                if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                                    wsBackStage.GetReportFileName("cobra_subsidy_detail", "PDF", paramlist, GetReportFileNameSuccess, GetReportFileNameFailure);
                                    // To Call  rdf report
                                }
                                else {
                                    PageMethods.RunCobraSubsidyDetail(paramlist, GetReportFileNameSuccess, GetReportFileNameFailure);
                                    // To call new trdx report via webservice call
                                }
                            }
                        }
                    }

                    function GetReportFileNameSuccess(retVal) {
                        retVal = retVal.split("|");
                        if (retVal[0] == "SUCCESS") {
                            document.getElementById("<%= hfReportName.ClientID %>").value = retVal[1];
                            $find("<%= rbFile.ClientID %>").click();
                        }
                        else {
                            alert(retVal[0]);
                        }
                        $find('<%= ralpCobraSubsidyDetails.ClientID %>').hide('<%= tblCobraSubsidyDtls.ClientID %>');
                    }

                    function GetReportFileNameFailure(result) {
                        $find('<%= ralpCobraSubsidyDetails.ClientID %>').hide('<%= tblCobraSubsidyDtls.ClientID %>');
                        alert(result.get_message());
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
            <table id="tblCobraSubsidyDtls" runat="server" style="table-layout: fixed">
                <tr>
                    <td style="white-space: nowrap; padding-bottom: 5px">
                        <asp:Label ID="lblMandatory" runat="server" Text="Mandatory Parameters"></asp:Label>
                    </td>
                </tr>
                <tr>
                    <td valign="top">
                        <asp:Label ID="lblReceiptPeriod" runat="server" Text="Receipt Period ">
                        </asp:Label>
                    </td>
                    <td valign="top">
                        <telerik:RadDatePicker ID="rdpReceiptPeriod" runat="server" CssClass="rsAdvDatePicker"
                            MinDate="1900-01-01" DateInput-DateFormat="MM-dd-yyyy" Calendar-ShowRowHeaders="false"
                            Width="100px">
                            <DateInput ID="diReceiptPeriod" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                TabIndex="1">
                            </DateInput>
                        </telerik:RadDatePicker>
                        <asp:Label ID="lblReceiptPeriodStar" runat="server" ForeColor="Red" Text="*"></asp:Label>
                        <asp:RequiredFieldValidator ID="rfvReceiptPeriod" runat="server" ControlToValidate="rdpReceiptPeriod"
                            Display="Dynamic" ErrorMessage="<br/> Please select From date" ForeColor="Red"
                            ValidationGroup="valDate">
                        </asp:RequiredFieldValidator>
                    </td>
                    <td valign="top" width="25px">
                        <asp:Label ID="lblToDate" runat="server" Text="To ">
                        </asp:Label>
                    </td>
                    <td valign="top" style="padding-bottom: 5px">
                        <telerik:RadDatePicker ID="rdpToDate" runat="server" CssClass="rsAdvDatePicker" MinDate="1900-01-01"
                            DateInput-DateFormat="MM-dd-yyyy" Calendar-ShowRowHeaders="false" Width="100px">
                            <DateInput ID="diTo" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey" TabIndex="2">
                            </DateInput>
                        </telerik:RadDatePicker>
                        <asp:Label ID="lblToDateStar" runat="server" ForeColor="Red" Text="*"></asp:Label>
                        <asp:RequiredFieldValidator ID="rfvToDate" runat="server" ControlToValidate="rdpToDate"
                            Display="Dynamic" ErrorMessage="<br/> Please select To date" ForeColor="Red"
                            ValidationGroup="valDate">
                        </asp:RequiredFieldValidator>
                        <asp:CompareValidator ID="cvToDate" runat="server" ControlToValidate="rdpToDate"
                            ForeColor="Red" Display="Dynamic" Type="Date" Operator="GreaterThanEqual" ControlToCompare="rdpReceiptPeriod"
                            ErrorMessage="<br/> Please Check the Date Range" ValidationGroup="valDate">
                        </asp:CompareValidator>
                    </td>
                </tr>
                <tr>
                    <td style="white-space: nowrap; padding-bottom: 5px">
                        <asp:Label ID="lblOptinalParameter" runat="server" Text="Optional Parameters"></asp:Label>
                    </td>
                </tr>
                <tr>
                    <td valign="top">
                        <asp:Label ID="lblGroupNumber" runat="server" Text="Group ">
                        </asp:Label>
                    </td>
                    <td width="175px">
                        <UC:ucCobraGroup ID="ucCobraGroup" runat="server" />
                    </td>
                    <td colspan="2">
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
                        <telerik:RadComboBox ID="rcbReportingLocation" runat="server" MarkFirstMatch="true"
                            Filter="StartsWith" ChangeTextOnKeyBoardNavigation="true" AppendDataBoundItems="true"
                            Width="150px" DropDownWidth="350px" EnableLoadOnDemand="true" AutoPostBack="false"
                            OnClientKeyPressing="OnClientKeyPressing" EmptyMessage="" OnClientItemsRequesting="rcbReportingLocation_OnClientItemsRequesting"
                            OnClientItemsRequested="rcbReportingLocation_OnClientItemsRequested" TabIndex="4"
                            OnClientSelectedIndexChanged="rcbReportingLocation_OnClientSelectedIndexChanged"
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
                            <table>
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
                        <asp:Label ID="lblSSN" runat="server" Text="SSN "></asp:Label>
                    </td>
                    <td>
                        <telerik:RadComboBox ID="rcbSSN" runat="server" EnableLoadOnDemand="true" EnableVirtualScrolling="true"
                            DropDownWidth="650px" AutoPostBack="false" Width="150px" TabIndex="5" MarkFirstMatch="true"
                            ChangeTextOnKeyBoardNavigation="true" OnClientKeyPressing="OnClientKeyPressing"
                            OnClientSelectedIndexChanged="rcbSSN_OnClientSelectedIndexChanged" OnClientItemsRequesting="rcbSSN_OnClientItemsRequesting"
                            OnClientItemsRequested="rcbSSN_OnClientItemsRequested" OnClientDropDownClosed="rcbSSN_OnClientDropDownClosed">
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
                                    <td style="width: 100px; " >
                                            #= Attributes.birth_date #     
                                    </td>
                                    <td style="width: 150px; " >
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
                    <td valign="top" colspan="3">
                        <telerik:RadButton ID="rbView" runat="server" Text="View in (PDF)" ToolTip="Enter value for View in (PDF)"
                            AutoPostBack="false" ValidationGroup="valDate" TabIndex="6" OnClientClicking="rbView_OnClientClicking">
                        </telerik:RadButton>
                    </td>
                </tr>
            </table>
            <table>
                <tr>
                    <td>
                        <asp:HiddenField ID="hfGrpID" runat="server" />
                    </td>
                </tr>
            </table>
            <telerik:RadButton ID="rbFile" runat="server" Style="display: none;">
            </telerik:RadButton>
            <asp:HiddenField ID="hfReportName" runat="server" />
            <asp:HiddenField ID="hfDefaultToTrdx" runat="server" />
        </div>
    </form>
</body>
</html>
