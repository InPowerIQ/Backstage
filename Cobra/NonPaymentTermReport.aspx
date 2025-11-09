<%@ Page Language="VB" AutoEventWireup="false" CodeFile="NonPaymentTermReport.aspx.vb"
    Inherits="Cobra_NonPaymentTermReport" %>

<%@ Register Src="~/Tools/ucCobraGroup.ascx" TagName="ucCobraGroup" TagPrefix="UC" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="fmTermReport" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmNonPaymentTermReport" runat="server" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
                </asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpNonPaymentTermReport" runat="server" />
        <telerik:RadScriptBlock ID="rsNonPaymentTermReport" runat="server">
            <script type="text/javascript" language="javascript">

                var alertFlag = "YES";

                // Updated By Vignesh Babu.S.S on 10-26-2016 To Include below line into PageLoad() function   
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

                function rcbGroup_SelectedIndexChanged(sender, args) {
                    if (sender.get_selectedItem() != null) {
                        $find("<%= rtbGrpName.ClientID %>").set_value(args.get_item().get_attributes().getAttribute("name"));
                        document.getElementById("<%= hfGrpID.ClientID %>").value = sender.get_selectedItem().get_value();
                        var combo = $find("<%= rcbReportingLocation.ClientID %>");
                        combo.clearSelection();
                        combo.get_items().clear();
                        combo.commitChanges();
                        $find("<%= rtbBillLocationDesc.ClientID %>").set_value("");
                        var comboSSN = $find("<%= rcbSSN.ClientID %>");
                        comboSSN.clearSelection();
                        comboSSN.get_items().clear();
                        comboSSN.commitChanges();
                        $find("<%= rtbEmpName.ClientID %>").set_value("");
                    }
                }

                function rcbGroup_DropDownClosed(sender, args) {
                    if (sender.get_value() == "") {
                        $find("<%= rtbGrpName.ClientID %>").set_value("");
                        document.getElementById("<%= hfGrpID.ClientID %>").value = "";
                        var combo = $find("<%= rcbReportingLocation.ClientID %>");
                        combo.clearSelection();
                        combo.get_items().clear();
                        combo.commitChanges();
                        $find("<%= rtbBillLocationDesc.ClientID %>").set_value("");
                        var comboSSN = $find("<%= rcbSSN.ClientID %>");
                        comboSSN.clearSelection();
                        comboSSN.get_items().clear();
                        comboSSN.commitChanges();
                        $find("<%= rtbEmpName.ClientID %>").set_value("");
                    }
                }

                function rcbReportingLocation_OnClientItemsRequesting(sender, args) {
                    sender.trackChanges();
                    args.get_context()["matchStr"] = sender.get_text();
                    args.get_context()["grp_id"] = document.getElementById("<%= hfGrpID.ClientID %>").value;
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


                function rcbReportingLocation_OnClientSelectedIndexChanged(sender, args) {
                    if (sender.get_selectedItem() != null) {
                        $find("<%= rtbBillLocationDesc.ClientID %>").set_value(args.get_item().get_attributes().getAttribute("description"));
                        var comboSSN = $find("<%= rcbSSN.ClientID %>");
                        comboSSN.clearSelection();
                        comboSSN.get_items().clear();
                        comboSSN.commitChanges();
                        $find("<%= rtbEmpName.ClientID %>").set_value("");
                    }
                }

                function rcbReportingLocation_OnClientDropDownClosed(sender, args) {
                    if (sender.get_value() == "") {
                        $find("<%= rtbBillLocationDesc.ClientID %>").set_value("");
                        var comboSSN = $find("<%= rcbSSN.ClientID %>");
                        comboSSN.clearSelection();
                        comboSSN.get_items().clear();
                        comboSSN.commitChanges();
                        $find("<%= rtbEmpName.ClientID %>").set_value("");
                    }
                }

                function rcbSSN_OnClientItemsRequesting(sender, args) {
                    args.get_context()["match"] = sender.get_text();
                    args.get_context()["grp_id"] = document.getElementById("<%= hfGrpID.ClientID %>").value;
                    args.get_context()["rep_loc_id"] = $find("<%= rcbReportingLocation.ClientID %>").get_value();
                }

                

                function rcbSSN_OnClientSelectedIndexChanged(sender, args) {
                    if (sender.get_selectedItem() != null) {
                        $find("<%= rtbEmpName.ClientID %>").set_value(args.get_item().get_attributes().getAttribute("mergeName"));
                    }
                }

                function rcbSSN_OnClientDropDownClosed(sender, args) {
                    if (sender.get_value() == "") {
                        $find("<%= rtbEmpName.ClientID %>").set_value("");
                    }
                }

                function NonPaymentTermReport_OnClientKeyPressing(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        if ((args.get_domEvent().keyCode == "9") || (args.get_domEvent().keyCode == "13")) {
                            sender.set_value(sender.get_highlightedItem().get_value());
                        }
                    }
                }

                // Added by Vignesh Babu.S.S on 10-26-2016 To Generate the Report File and Client Validation Checking -- Start
                function rbGenerateReport_OnClientClicking(sender, args) {
                    if (!Page_ClientValidate("vgTermReport")) {
                        args.set_cancel(true);
                    }
                 else {
                        $find("<%= ralpNonPaymentTermReport.ClientID %>").show("<%= tblNonPaymentTermReport.ClientID %>");
                        var paramList = "+P_grp_id=" + $find("<%= ucCobraGroup.ClientID %>" + "_rcbGroup").get_value() +
                            "+p_rep_loc_id=" + $find("<%= rcbReportingLocation.ClientID%>").get_value() +
                            "+p_pty_id=" + $find("<%= rcbSSN.ClientID%>").get_value() +
                            "+p_from_date=" + $find("<%= rdpFromDate.ClientID%>").get_selectedDate().format("MM-dd-yyyy") +
                            "+p_to_date=" + $find("<%= rdpToDate.ClientID%>").get_selectedDate().format("MM-dd-yyyy");
                        //Added by Haris on  19-Mar-2020 Calling TelerikReport(CobraNonPayment) from ReportWS
                        // If NewTechnolgy and rdf radio buttons are created.
                        if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                            var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                            var i;
                            for (i = 0; i < radioLength; i++) {
                                if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                    if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                        PageMethods.RunNonPaymentTermReport(paramList, RunReportSuccess, RunReportFailure);
                                        break;
                                    }
                                    else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                        wsBackStage.GetReportFileName("cobra_non_payment", "PDF", paramList, RunReportSuccess, RunReportFailure);
                                        break;
                                    }
                                }
                            }
                        }
                        //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"
                        else {
                            if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                                wsBackStage.GetReportFileName("cobra_non_payment", "PDF", paramList, RunReportSuccess, RunReportFailure);
                            }
                            else {
                                PageMethods.RunNonPaymentTermReport(paramList, RunReportSuccess, RunReportFailure);
                            }
                        }
                    }
                }

                function RunReportSuccess(retval) {
                    if (retval.split("|")[0] == "SUCCESS") {
                        document.getElementById("<%= hfParam.ClientID %>").value = retval.split("|")[1];
                        $find("<%= rbFile.ClientID %>").click();
                    }
                    else {
                        alert(retval.split("|")[0]);
                    }
                    $find("<%= ralpNonPaymentTermReport.ClientID %>").hide("<%= tblNonPaymentTermReport.ClientID %>");
                }

                function RunReportFailure(retval) {
                    $find("<%= ralpNonPaymentTermReport.ClientID %>").hide("<%= tblNonPaymentTermReport.ClientID %>");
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
                // --End

            </script>
        </telerik:RadScriptBlock>
        <table id="tblNonPaymentTermReport" runat="server">
            <tr>
                <td>
                    <table>
                        <tr>
                            <td valign="top" style="white-space: nowrap">
                                <asp:Label ID="lblMandatory" runat="server" Text="Mandatory Parameters"></asp:Label>
                            </td>
                        </tr>
                    </table>
                    <table>
                        <tr>
                            <td width="100px" align="left" valign="top">
                                <asp:Label ID="lblFromDate" runat="server" Text="From Date">
                                </asp:Label>
                            </td>
                            <td width="170px" valign="top">
                                <telerik:RadDatePicker ID="rdpFromDate" runat="server" MinDate="01-01-1900" MaxDate="01-01-3000"
                                    Width="100px">
                                    <DateInput ID="diFromDate" TabIndex="1" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                        DateFormat="MM-dd-yyyy">
                                    </DateInput>
                                </telerik:RadDatePicker>
                                <asp:Label ID="lblFromDateStar" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                <asp:RequiredFieldValidator ID="rfvFromDate" runat="server" ErrorMessage="<br/>Please select From date"
                                    ForeColor="Red" ControlToValidate="rdpFromDate" Display="Dynamic" ValidationGroup="vgTermReport"
                                    Font-Bold="false" Font-Size="8pt" Font-Names="Verdana">
                                </asp:RequiredFieldValidator>
                            </td>
                            <td valign="top" width="30px">
                                <asp:Label ID="lblToDate" runat="server" Text="To">
                                </asp:Label>
                            </td>
                            <td valign="top">
                                <telerik:RadDatePicker ID="rdpToDate" runat="server" MinDate="01-01-1900" MaxDate="01-01-3000"
                                    Width="100px">
                                    <DateInput ID="diToDate" TabIndex="2" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                        DateFormat="MM-dd-yyyy">
                                    </DateInput>
                                </telerik:RadDatePicker>
                                <asp:Label ID="lblToDateStar" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                <asp:RequiredFieldValidator ID="rfvToDate" runat="server" ErrorMessage="<br/>Please select To date"
                                    ForeColor="Red" ControlToValidate="rdpToDate" Display="Dynamic" ValidationGroup="vgTermReport"
                                    Font-Bold="false" Font-Size="8pt" Font-Names="Verdana">
                                </asp:RequiredFieldValidator>
                                <asp:CompareValidator ID="cvToDate" runat="server" ControlToValidate="rdpToDate"
                                    ForeColor="Red" Display="Dynamic" Type="Date" Operator="GreaterThanEqual" ControlToCompare="rdpFromDate"
                                    ErrorMessage="<br/> To Date should be greater than From Date" ValidationGroup="vgTermReport">
                                </asp:CompareValidator>
                            </td>
                        </tr>
                        <tr>
                        </tr>
                    </table>
                    <table>
                        <tr>
                            <td valign="top">
                                <asp:Label ID="lblOptional" runat="server" Text="Optional Parameters"></asp:Label>
                            </td>
                        </tr>
                    </table>
                    <table>
                        <tr>
                            <td width="100px" align="left" valign="top">
                                <asp:Label ID="lblGrpNum" runat="server" Text="Group"></asp:Label>
                            </td>
                            <td valign="top" width="170px">
                                <UC:ucCobraGroup ID="ucCobraGroup" runat="server" />
                            </td>
                            <td valign="top">
                                <telerik:RadTextBox ID="rtbGrpName" runat="server" ReadOnly="true" Width="300px"
                                    onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                                </telerik:RadTextBox>
                            </td>
                        </tr>
                        <tr>
                            <td valign="top">
                                <asp:Label ID="lblLocation" runat="server" Text="Bill Location"></asp:Label>
                            </td>
                            <td valign="top">
                                <telerik:RadComboBox ID="rcbReportingLocation" runat="server" MarkFirstMatch="true"
                                    Filter="StartsWith" ChangeTextOnKeyBoardNavigation="true" AppendDataBoundItems="true"
                                    Width="150px" DropDownWidth="430px" EnableLoadOnDemand="true" OnClientSelectedIndexChanged="rcbReportingLocation_OnClientSelectedIndexChanged"
                                    AutoPostBack="false" TabIndex="4" OnClientKeyPressing="NonPaymentTermReport_OnClientKeyPressing"
                                    EmptyMessage="" OnClientItemsRequesting="rcbReportingLocation_OnClientItemsRequesting"
                                    HighlightTemplatedItems="true" OnClientDropDownClosed="rcbReportingLocation_OnClientDropDownClosed"
                                    OnClientItemsRequested="rcbComboBox_OnClientItemsRequested">
                                    <HeaderTemplate>
                                        <table>
                                            <tr>
                                                <td align="left" style="width: 130px">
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
                                                <td align="left" style="width:130px">
                                                    #= Text #
                                                </td>
                                                <td align="left">
                                                    #= Attributes.description #
                                                </td>
                                            </tr>
                                        </table>
                                    </ClientItemTemplate>
                                    <WebServiceSettings Path="~/wsCobra.asmx" Method="GetReportingLocation">
                                    </WebServiceSettings>
                                </telerik:RadComboBox>
                            </td>
                            <td valign="top">
                                <telerik:RadTextBox ID="rtbBillLocationDesc" runat="server" ReadOnly="true" Width="300px"
                                    onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                                </telerik:RadTextBox>
                            </td>
                        </tr>
                        <tr>
                            <td valign="top">
                                <asp:Label ID="lblSSN" runat="server" Text="SSN"></asp:Label>
                            </td>
                            <td valign="top">
                                <telerik:RadComboBox ID="rcbSSN" runat="server" EnableLoadOnDemand="true" EnableVirtualScrolling="true"
                                    OnClientDropDownClosed="rcbSSN_OnClientDropDownClosed" DropDownWidth="650px"
                                    EmptyMessage="" OnClientSelectedIndexChanged="rcbSSN_OnClientSelectedIndexChanged"
                                    AutoPostBack="false" Width="150px" TabIndex="5" OnClientItemsRequesting="rcbSSN_OnClientItemsRequesting"
                                    OnClientItemsRequested="rcbComboBox_OnClientItemsRequested" MarkFirstMatch="true"
                                    ChangeTextOnKeyBoardNavigation="true" OnClientKeyPressing="NonPaymentTermReport_OnClientKeyPressing">
                                    <HeaderTemplate>
                                        <table>
                                            <tr>
                                                <td style="width: 110px;">
                                                    <asp:Label ID="lblHdrSSN" runat="server" Text="SSN"></asp:Label>
                                                </td>
                                                <td style="width: 120px;">
                                                    <asp:Label ID="lblHdrMemberID" runat="server" Text="Member ID"></asp:Label>
                                                </td>
                                                <td align="left" style="width: 100px;">
                                                    <asp:Label ID="lblHdrBirthDate" runat="server" Text="Birth Date"></asp:Label>
                                                </td>
                                                <td align="left" style="width: 160px;">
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
                                                            <td align="left" style="width: 110px; ">
                                                                 #= Text #
                                                            </td>
                                                            <td align="left" style="width: 120px; ">
                                                                #= Attributes.member_id #
                                                            </td>
                                                            <td  align="left" style="width: 100px; " >
                                                                 #= Attributes.birth_date #     
                                                            </td>                                                            
                                                            <td align="left" style="width: 160px; " >
                                                                 #= Attributes.first_name #     
                                                            </td>
                                                            <td align="left" >
                                                                 #= Attributes.name #     
                                                            </td>                                                            
                                                        </tr>
                                                     </table>
                                    </ClientItemTemplate>
                                    <WebServiceSettings Path="../wsCobra.asmx" Method="GetSSN">
                                    </WebServiceSettings>
                                </telerik:RadComboBox>
                            </td>
                            <td valign="top">
                                <telerik:RadTextBox ID="rtbEmpName" runat="server" ReadOnly="true" Width="300px"
                                    onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                                </telerik:RadTextBox>
                            </td>
                        </tr>
                        <tr>
                        </tr>
                    </table>
                    <table>
                        <tr>
                            <td valign="top">
                                <telerik:RadButton ID="rbGenerateReport" runat="server" TabIndex="6" AutoPostBack="false"
                                    ValidationGroup="vgTermReport" Text="Generate Report" ToolTip="Enter value for Generate Report"
                                    OnClientClicking="rbGenerateReport_OnClientClicking">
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
                </td>
            </tr>
        </table>
        <asp:HiddenField runat="server" ID="hfParam" />
        <asp:HiddenField ID="hfDefaultToTrdx" runat="server" Value="" />
        <telerik:RadButton ID="rbFile" runat="server" Style="display: none;" />
    </div>
    </form>
</body>
</html>
