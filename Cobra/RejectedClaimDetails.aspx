<%@ Page Language="VB" AutoEventWireup="false" CodeFile="RejectedClaimDetails.aspx.vb"
    Inherits="Cobra_RejectedClaimDetails" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmRejClaimDetails" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmRejectedClaimDetails" runat="server" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js"> 
                </asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpRejClaimDetails" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadScriptBlock ID="rsbRejectedClaimDetails" runat="server">
            <script type="text/javascript" language="javascript">

                //-----------------------------Below functions are Common functions----------------//

                $(document).ready(function () { $("input").attr("autocomplete", "off"); });

                function RestrictEnterKey(sender, args) {
                    if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13) || (args.get_keyCode == 8) || (args.get_keyCode == 46)) {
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
                        if ((args.get_domEvent().keyCode == "9") || (args.get_domEvent().keyCode == "13")) {
                            sender.set_value(sender.get_highlightedItem().get_value());
                        }
                    }
                }

                //-----------------------------Below functions are SSN radcombobox----------------//

                function rcbCobraSSN_OnClientItemsRequesting(sender, args) {
                    sender.trackChanges();
                    args.get_context()["matchStr"] = sender.get_text();
                }

                function rcbCobraSSN_OnClientItemsRequested(sender, args) {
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
                                    alert("Problem in getting Cobra SSN. Please contact administrator");
                                    return false;
                                }
                            }
                        }
                    }
                }

                function rcbCobraSSN_OnClientSelectedIndexChanged(sender, args) {
                    if (sender.get_selectedItem() != null) {
                        $find("<%= rtbName.ClientID %>").set_value(args.get_item().get_attributes().getAttribute("name"));
                        $find("<%= rtbFirstName.ClientID %>").set_value(args.get_item().get_attributes().getAttribute("first_name"));
                        var rdpFromDate = $find("<%= rdpFromDate.ClientID %>");
                        var date = sender.get_selectedItem().get_attributes().getAttribute("hire_date");
                        rdpFromDate.set_selectedDate(new Date(date));
                    }
                }

                function rcbCobraSSN_OnClientDropDownClosed(sender, args) {
                    if (sender.get_value() == "") {
                        var combo = $find("<%=rcbCobraSSN.ClientID %>");
                        combo.clearSelection();
                        combo.get_items().clear();
                        combo.commitChanges();
                        $find("<%= rtbName.ClientID %>").set_value("");
                        $find("<%= rtbFirstName.ClientID %>").set_value("");
                        $find("<%= rdpFromDate.ClientID %>").set_selectedDate("");
                    }
                }

                //-----------------------------Below functions are Inel radcombobox----------------//

                function rcbInel_OnClientItemsRequesting(sender, args) {
                    sender.trackChanges();
                    args.get_context()["matchStr"] = sender.get_text();
                }

                function rcbInel_OnClientItemsRequested(sender, args) {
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
                                    alert("Problem in getting Ineligible Codes. Please contact administrator");
                                    return false;
                                }
                            }
                        }
                    }
                }

                function rcbInel_OnClientSelectedIndexChanged(sender, args) {
                    if (sender.get_selectedItem() != null) {
                        $find("<%= rtbComment.ClientID %>").set_value(args.get_item().get_attributes().getAttribute("ine_comment"));
                    }
                }

                function rcbInel_OnClientDropDownClosed(sender, args) {
                    if (sender.get_value() == "") {
                        $find("<%= rtbComment.ClientID %>").set_value("");
                    }
                }

                // Added for Loading Panel by Poorna.K (10-27-2016) --- Begin
                function rbPrint_OnClientClicking(sender, args) {                    
                    if (!Page_ClientValidate("valDate")) {
                        args.set_cancel(true);
                    }
                    else {
                        $find("<%= ralpRejClaimDetails.ClientID%>").show("<%= tblRejClaimDetails.ClientID%>");
                        var paramlist = "+P_PTY_ID=" + $find("<%= rcbCobraSSN.ClientID%>").get_value() + "+P_INE_ID=" + $find("<%= rcbInel.ClientID%>").get_value() +
                                    "+P_FROM_DATE=" + $find("<%= rdpFromDate.ClientID%>").get_selectedDate().format("MM-dd-yyyy") +
                                    "+P_TO_DATE=" + $find("<%= rdpUpTo.ClientID%>").get_selectedDate().format("MM-dd-yyyy");

                        //Added - Calling TelerikReport (CobraRejectedClaimsReport) from ReportWS 02-Aug-2019 Praveen Kumar S & Bilal J
                        // If Show_Report_Button="Y" and Default_to_trdx ="Y(or)N"
                        // If NewTechnolgy and rdf radio buttons are created
                        if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                            var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                            var i;
                            for (i = 0; i < radioLength; i++) {
                                if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                    if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                        PageMethods.RunCobraRejectedClaimsReport(paramlist, RunReportSuccess, RunReportFailure);
                                        break;
                                    }
                                    else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                        wsBackStage.GetReportFileName("cobra_rejected_claims_rep", "PDF", paramlist, RunReportSuccess, RunReportFailure);
                                        break;
                                    }
                                }
                            }
                        } 
                        //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"
                        else {
                            if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                                wsBackStage.GetReportFileName("cobra_rejected_claims_rep", "PDF", paramlist, RunReportSuccess, RunReportFailure);
                            }
                            else {
                                PageMethods.RunCobraRejectedClaimsReport(paramlist, RunReportSuccess, RunReportFailure);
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
                    $find("<%= ralpRejClaimDetails.ClientID%>").hide("<%= tblRejClaimDetails.ClientID%>");
                }

                function RunReportFailure(retval) {
                    $find("<%= ralpRejClaimDetails.ClientID%>").hide("<%= tblRejClaimDetails.ClientID%>");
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
        <table id="tblRejClaimDetails" runat="server" cellspacing="1">
            <tr>
                <td valign="middle">
                    <asp:Label ID="lblCobraSSN" runat="server" Text="Cobra SSN "></asp:Label>
                </td>
                <td width="195px" valign="middle">
                    <telerik:RadComboBox ID="rcbCobraSSN" runat="server" MarkFirstMatch="true" Filter="StartsWith"
                        ChangeTextOnKeyBoardNavigation="true" HighlightTemplatedItems="true" OnClientKeyPressing="OnClientKeyPressing"
                        AppendDataBoundItems="true" Width="170px" DropDownWidth="600px" EmptyMessage=""
                        EnableLoadOnDemand="true" AutoPostBack="false" OnClientItemsRequesting="rcbCobraSSN_OnClientItemsRequesting"
                        OnClientItemsRequested="rcbCobraSSN_OnClientItemsRequested" OnClientSelectedIndexChanged="rcbCobraSSN_OnClientSelectedIndexChanged"
                        OnClientDropDownClosed="rcbCobraSSN_OnClientDropDownClosed">
                        <HeaderTemplate>
                            <table>
                                <tr>
                                    <td align="left" style="width: 80px">
                                        <asp:Label ID="lblCobraSSN" runat="server" Text="SSN"></asp:Label>
                                    </td>
                                    <td align="left" style="width: 80px">
                                        <asp:Label ID="lblName" runat="server" Text="Name"></asp:Label>
                                    </td>
                                    <td align="left" style="width: 80px">
                                        <asp:Label ID="lblFirstName" runat="server" Text="First Name"></asp:Label>
                                    </td>
                                    <td align="left" style="width: 80px">
                                        <asp:Label ID="lblEffDate" runat="server" Text="Eff Date"></asp:Label>
                                    </td>
                                    <td align="left" style="width: 80px">
                                        <asp:Label ID="lblGroup" runat="server" Text="Group"></asp:Label>
                                    </td>
                                    <td align="left" style="width: 160px">
                                        <asp:Label ID="lblGrpName" runat="server" Text="Group Name"></asp:Label>
                                    </td>
                                </tr>
                            </table>
                        </HeaderTemplate>
                        <ClientItemTemplate>
                            <table>
                                <tr>
                                    <td align="left" style="width: 80px">
                                        #= Text #
                                    </td>
                                    <td align="left" style="width: 80px">
                                        #= Attributes.name #
                                    </td>
                                    <td align="left" style="width: 80px">
                                        #= Attributes.first_name #
                                    </td>
                                    <td align="left" style="width: 80px">
                                        #= Attributes.hire_date #
                                    </td>
                                    <td align="left" style="width: 80px">
                                        #= Attributes.grp_num #
                                    </td>
                                    <td align="left" style="width: 160px">
                                        #= Attributes.grpName #
                                    </td>
                                </tr>
                            </table>
                        </ClientItemTemplate>
                        <WebServiceSettings Path="~/wsCobra.asmx" Method="GetGroupSSN">
                        </WebServiceSettings>
                    </telerik:RadComboBox>
                    <asp:Label ID="lblSSNStar" runat="server" ForeColor="Red" Text="*"></asp:Label>
                </td>
                <td valign="middle" width="45px">
                    <asp:Label ID="lblName" runat="server" Text="Name "></asp:Label>
                </td>
                <td valign="middle" width="70px">
                    <telerik:RadTextBox ID="rtbName" runat="server" Width="220px" ReadOnly="true" onkeydown="PreventBackSpaceTemp(this, event);"
                        ClientEvents-OnKeyPress="RestrictEnterKey">
                    </telerik:RadTextBox>
                </td>
                <td valign="middle">
                    <telerik:RadTextBox ID="rtbFirstName" runat="server" Width="220px" ReadOnly="true"
                        onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                    </telerik:RadTextBox>
                </td>
            </tr>
            <tr>
                <td>
                </td>
                <td>
                    <asp:RequiredFieldValidator ID="rfvSSN" runat="server" ControlToValidate="rcbCobraSSN"
                        Display="Dynamic" ErrorMessage="Please select COBRA Employee SSN" ForeColor="Red"
                        ValidationGroup="valDate">
                    </asp:RequiredFieldValidator>
                </td>
            </tr>
            <tr>
                <td valign="middle">
                    <asp:Label ID="lblDateFrom" runat="server" Text="Incurred Date From "></asp:Label>
                </td>
                <td valign="middle">
                    <telerik:RadDatePicker ID="rdpFromDate" runat="server" CssClass="rsAdvDatePicker"
                        MinDate="1900-01-01" DateInput-DateFormat="MM-dd-yyyy" Calendar-ShowRowHeaders="false"
                        Width="100px">
                        <DateInput ID="diFromDate" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                            TabIndex="2">
                        </DateInput>
                    </telerik:RadDatePicker>
                    <asp:Label ID="lblFrmDateStar" runat="server" ForeColor="Red" Text="*"></asp:Label>
                </td>
                <td valign="middle">
                    <asp:Label ID="lblUpto" runat="server" Text="Upto "></asp:Label>
                </td>
                <td colspan="2" valign="middle">
                    <telerik:RadDatePicker ID="rdpUpTo" runat="server" CssClass="rsAdvDatePicker" MinDate="1900-01-01"
                        DateInput-DateFormat="MM-dd-yyyy" Calendar-ShowRowHeaders="false" Width="100px">
                        <DateInput ID="diUpTo" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                            TabIndex="3">
                        </DateInput>
                    </telerik:RadDatePicker>
                    <asp:Label ID="lblToDateStar" runat="server" ForeColor="Red" Text="*"></asp:Label>
                </td>
            </tr>
            <tr>
                <td>
                </td>
                <td>
                    <asp:RequiredFieldValidator ID="rfvFromDate" runat="server" ControlToValidate="rdpFromDate"
                        Display="Dynamic" ErrorMessage="Please select From Date" ForeColor="Red" ValidationGroup="valDate">
                    </asp:RequiredFieldValidator>
                </td>
                <td>
                </td>
                <td colspan="2">
                    <asp:RequiredFieldValidator ID="rfvToDate" runat="server" ControlToValidate="rdpUpTo"
                        Display="Dynamic" ErrorMessage="Please select Claims Incurred Date Range" ForeColor="Red"
                        ValidationGroup="valDate">
                    </asp:RequiredFieldValidator>
                    <asp:CompareValidator ID="cvToDate" runat="server" ControlToValidate="rdpUpTo" Display="Dynamic"
                        ForeColor="Red" Type="Date" Operator="GreaterThanEqual" ControlToCompare="rdpFromDate"
                        ErrorMessage="Please check the Claims Incurred Date Range" ValidationGroup="valDate">
                    </asp:CompareValidator>
                </td>
            </tr>
            <tr>
                <td colspan="2" valign="middle">
                    <table style="margin-left: -2.7px;">
                        <tr valign="middle">
                            <td valign="middle" style="width: 108.5px;">
                                <asp:Label ID="lblInel" runat="server" Text="Inel"></asp:Label>
                            </td>
                            <td valign="middle" style="margin-right: 20px;">
                                <telerik:RadComboBox ID="rcbInel" runat="server" MarkFirstMatch="true" Filter="StartsWith"
                                    ChangeTextOnKeyBoardNavigation="true" HighlightTemplatedItems="true" OnClientKeyPressing="OnClientKeyPressing"
                                    AppendDataBoundItems="true" Width="170px" DropDownWidth="550px" EmptyMessage=""
                                    EnableLoadOnDemand="true" AutoPostBack="false" OnClientItemsRequesting="rcbInel_OnClientItemsRequesting"
                                    OnClientItemsRequested="rcbInel_OnClientItemsRequested" OnClientSelectedIndexChanged="rcbInel_OnClientSelectedIndexChanged"
                                    OnClientDropDownClosed="rcbInel_OnClientDropDownClosed" TabIndex="4">
                                    <HeaderTemplate>
                                        <table>
                                            <tr>
                                                <td align="left" style="width: 80px">
                                                    <asp:Label ID="lblCode" runat="server" Text="Code"></asp:Label>
                                                </td>
                                                <td align="left" style="width: 400px">
                                                    <asp:Label ID="lblComment" runat="server" Text="Comment"></asp:Label>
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
                                        <td align="left" style="width:400px">
                                            #= Attributes.ine_comment #
                                        </td>
                                    </tr>
                                </table>
                                    </ClientItemTemplate>
                                    <WebServiceSettings Path="~/wsCobra.asmx" Method="GetInel">
                                    </WebServiceSettings>
                                </telerik:RadComboBox>
                                <asp:Label ID="lblIneligibleStar" runat="server" ForeColor="Red" Text="*"></asp:Label>
                            </td>
                        </tr>
                        <tr>
                            <td>
                            </td>
                            <td>
                                <asp:RequiredFieldValidator ID="rfvInel" runat="server" ControlToValidate="rcbInel"
                                    Display="Dynamic" ErrorMessage="Please select Ineligible Code" ForeColor="Red"
                                    ValidationGroup="valDate">
                                </asp:RequiredFieldValidator>
                            </td>
                        </tr>
                    </table>
                </td>
                <td colspan="3" valign="middle" style="width: 600px;">
                    <telerik:RadTextBox ID="rtbComment" runat="server" Width="600px" Height="50px" ReadOnly="true"
                        TextMode="MultiLine" onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                    </telerik:RadTextBox>
                </td>
            </tr>
            <tr>
                <td colspan="5" align="left">
                    <telerik:RadButton ID="rbPrint" runat="server" Text="Print" AutoPostBack="true" OnClientClicking="rbPrint_OnClientClicking"
                        ValidationGroup="valDate" TabIndex="5">
                    </telerik:RadButton>
                </td>
            </tr>
        </table>
        <asp:HiddenField ID="hfParam" runat="server" />
          <asp:HiddenField ID="hfDefaultToTrdx" runat="server" Value="" />
        <telerik:RadButton ID="rbfile" runat="server" Style="display: none">
        </telerik:RadButton>
    </div>
    </form>
</body>
</html>
