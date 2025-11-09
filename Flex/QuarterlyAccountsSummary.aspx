<%@ Page Language="VB" AutoEventWireup="false" CodeFile="QuarterlyAccountsSummary.aspx.vb"
    Inherits="Flex_QuarterlyAccountsSummary" %>

<%@ Register Src="~/Tools/ucCbPlanSearch.ascx" TagName="ucCbPlanSearch" TagPrefix="UC" %>
<%@ Register Src="~/Tools/ucGroupForGrid.ascx" TagName="ucGroupForGrid" TagPrefix="UC" %>
<%@ Register Src="~/Tools/ucReportingLocation.ascx" TagName="ucReportingLocation"
    TagPrefix="UC" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="fmQuarterlyAccntsSummary" runat="server">
        <telerik:RadScriptManager ID="rsmQuarterlyAccntsSummary" runat="server" AsyncPostBackTimeout="9000" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js"></asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js"></asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js"></asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpQuarterlyAccntsSummary" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <div>
            <telerik:RadScriptBlock ID="rsbQuarterlyAccntsSummary" runat="server">
                <script language="javascript" type="text/javascript">
                    var alertFlag = "YES";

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

                    function rcbGroup_OnClientSelectedIndexChanged(sender, args) {
                        var rtbName = $find("<%= rtbName.ClientID %>");
                        if (sender.get_selectedItem() != null) {
                            rtbName.set_value(sender.get_selectedItem().get_attributes().getAttribute("name"));
                            document.getElementById("<%= ucReportingLocation.ClientID %>" + "_hfGroupID").value = sender.get_value();
                            document.getElementById("<%= ucCbPlanSearch.ClientID  %>" + "_hfGrpID").value = sender.get_value();

                            var ReportingLocation = $find("<%= ucReportingLocation.ClientID %>" + "_rcbReportingLocation");
                            ReportingLocation.clearSelection();
                            ReportingLocation.get_items().clear();
                            ReportingLocation.set_value("");
                            $find("<%= rtbLocationCode.ClientID %>").set_value("");

                            var Plans = $find("<%= ucCbPlanSearch.ClientID %>" + "_rcbPlans")
                            Plans.clearSelection();
                            Plans.get_items().clear();
                            $find("<%= rtbPlans.ClientID %>").set_value("");

                            var SSN = $find("<%= rcbSSN.ClientID %>");
                            SSN.clearSelection();
                            SSN.get_items().clear();
                            $find("<%= rtbSSN.ClientID %>").set_value("");
                        }
                    }

                    function rcbGroup_DropDownClosed(sender, args) {
                        if (sender.get_selectedItem() == null) {
                            $find("<%= rtbName.ClientID %>").set_value("");

                            document.getElementById("<%=ucReportingLocation.ClientID %>" + "_hfGroupID").value = "";
                            document.getElementById("<%= ucCbPlanSearch.ClientID  %>" + "_hfGrpID").value = "";

                            var ReportingLocation = $find("<%= ucReportingLocation.ClientID %>" + "_rcbReportingLocation");
                            ReportingLocation.clearSelection();
                            ReportingLocation.get_items().clear();
                            $find("<%= rtbLocationCode.ClientID %>").set_value("");

                            var plans = $find("<%= ucCbPlanSearch.ClientID %>" + "_rcbPlans");
                            plans.clearSelection();
                            plans.get_items().clear();
                            $find("<%= rtbPlans.ClientID %>").set_value("");

                            var SSN = $find("<%= rcbSSN.ClientID %>");
                            SSN.clearSelection();
                            $find("<%= rtbSSN.ClientID %>").set_value("");
                            SSN.get_items().clear();
                        }
                    }

                    function rcbReportingLocation_OnClientSelectedIndexChanged(sender, args) {
                        var rtbLocationCode = $find("<%= rtbLocationCode.ClientID %>");
                        if (sender.get_selectedItem() != null) {
                            rtbLocationCode.set_value(sender.get_selectedItem().get_attributes().getAttribute("description"));
                        }
                        else {
                            rtbLocationCode.set_value("");
                        }
                    }

                    function rcbReportingLocation_OnClientDropDownOpening(sender, args) {
                        if ($find("<%= ucGroupForGrid.ClientID %>" + "_rcbGroup").get_selectedItem() == null) {
                            alert("Please select Group");
                            args.set_cancel(true);
                        }
                    }

                    function rcbReportingLocation_OnClientDropDownClosed(sender, args) {
                        if (sender.get_selectedItem() == null) {
                            $find("<%= ucReportingLocation.ClientID %>" + "_rcbReportingLocation").set_value("");
                            $find("<%= rtbLocationCode.ClientID %>").set_value("");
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

                    function RestrictEnterKey(sender, args) {
                        if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13)) {
                            args.set_cancel(true);
                        }
                    }

                    function rcbPlans_OnClientDropDownClosed(sender, args) {
                        if (sender.get_selectedItem() == null) {
                            $find("<%= rtbPlans.ClientID %>").set_value("");

                            $find("<%= rcbSSN.ClientID %>").clearSelection();
                            $find("<%= rtbSSN.ClientID %>").set_value("");
                        }
                    }

                    function rcbPlans_OnClientSelectedIndexChanged(sender, args) {
                        var rtbPlans = $find("<%= rtbPlans.ClientID %>");
                        if (sender.get_selectedItem() != null) {
                            rtbPlans.set_value(sender.get_selectedItem().get_attributes().getAttribute("Descrip"));
                        }
                        else {
                            rtbPlans.set_value("");
                        }

                        var rcbSSN = $find("<%= rcbSSN.ClientID %>");
                        rcbSSN.get_items().clear();
                        rcbSSN.clearSelection();
                        $find("<%= rtbSSN.ClientID %>").set_value("");
                    }

                    function rcbSSN_OnClientItemsRequesting(sender, args) {
                        args.get_context()["PLN_ID"] = $find("<%= ucCbPlanSearch.ClientID %>" + "_rcbPlans").get_value();
                        args.get_context()["matchStr"] = sender.get_text();
                    }


                    function rcbSSN_OnClientItemsRequested(sender, args) {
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
                                        alert(sender.get_items().getItem(0).get_attributes().getAttributes("ErrMsg"));
                                        sender.get_items().clear();
                                        return false;
                                    }
                                }
                            }
                        }
                    }


                    function OnClientKeyPressing(sender, args) {
                        if (sender.get_highlightedItem() != null) {
                            if (args.get_domEvent().keyCode == "9" || args.get_domEvent().keyCode == "13") {
                                sender.set_value(sender.get_highlightedItem().get_value());
                            }
                        }
                    }


                    function rcbSSN_OnClientSelectedIndexChanged(sender, args) {
                        var rtbSSN = $find("<%= rtbSSN.ClientID %>");
                        if (sender.get_selectedItem() != null) {
                            var lblEmpName = sender.get_selectedItem().get_attributes().getAttribute("PTY_NAME");
                            rtbSSN.set_value(lblEmpName);
                        }
                        else {
                            rtbSSN.set_value("");
                        }
                    }

                    function rcbSSN_OnClientDropDownClosed(sender, args) {
                        if (sender.get_selectedItem() == null) {
                            $find("<%= rtbSSN.ClientID %>").set_value("");
                        }
                    }

                    function cvGroup_ClientValidationFunction(sender, args) {
                        if ($find(sender.id.replace("cvGroup", "ucGroupForGrid_rcbGroup")).get_value() == "") {
                            args.IsValid = false;
                        }
                        else {
                            args.IsValid = true;
                        }
                    }

                    function cvPlanNum_ClientValidationFunction(sender, args) {
                        if ($find(sender.id.replace("cvPlanNum", "ucCbPlanSearch_rcbPlans")).get_value() == "") {
                            args.IsValid = false;
                        }
                        else {
                            args.IsValid = true;
                        }
                    }

                    function rbPrint_OnClientClicking(sender, args) {
                        if (!Page_ClientValidate("vgQuatAccountsSummary")) {
                            args.set_cancel(true);
                        }
                    }

                    function rbPrint_OnClientClicked(sender, args) {
                        $find("<%= ralpQuarterlyAccntsSummary.ClientID%>").show("<%= tblQuarterlyAccSummary.ClientID%>");
                        var list = $find("<%= rlbBenefit.ClientID%>");
                        var items = list.get_items();
                        var item, MED, DEPCARE, PREMIUM, PREMIUM2, HSA;
                        for (var i = 0; i < items.get_count(); i++) {
                            item = items.getItem(i).get_value("RadListBoxItem");
                            if (item == "MEDICAL") {
                                if (items.getItem(i).get_checked()) {
                                    MED = "Y";
                                }
                                else {
                                    MED = "N";
                                }
                            }
                            else if (item == "DEP-CARE") {
                                if (items.getItem(i).get_checked()) {
                                    DEPCARE = "Y";
                                }
                                else {
                                    DEPCARE = "N";
                                }
                            }
                            else if (item == "PREMIUM") {
                                if (items.getItem(i).get_checked()) {
                                    PREMIUM = "Y";
                                }
                                else {
                                    PREMIUM = "N";
                                }
                            }
                            else if (item == "PREMIUM2") {
                                if (items.getItem(i).get_checked()) {
                                    PREMIUM2 = "Y";
                                }
                                else {
                                    PREMIUM2 = "N";
                                }
                            }
                            else {
                                if (items.getItem(i).get_checked()) {
                                    HSA = "Y";
                                }
                                else {
                                    HSA = "N";
                                }
                            }
                        }

                        var paramlist = "+P_GRP_ID=" + $find("<%= ucGroupForGrid.ClientID%>" + "_rcbGroup").get_value() +
                            "+P_REP_LOC_ID=" + $find("<%= ucReportingLocation.ClientID %>" + "_rcbReportingLocation").get_value() +
                            "+P_PLN_ID=" + $find("<%= ucCbPlanSearch.ClientID %>" + "_rcbPlans").get_value() +
                            "+P_PTY_ID=" + $find("<%= rcbSSN.ClientID%>").get_value() +
                            "+P_START_DATE=" + $find("<%= rdpFromDate.ClientID%>").get_selectedDate().format("dd-MMM-yyyy") +
                            "+P_END_DATE=" + $find("<%= rdpToDate.ClientID%>").get_selectedDate().format("dd-MMM-yyyy") +
                            "+P_MED_CHK_BOX=" + MED + "+P_DEP_CARE_CHK_BOX=" + DEPCARE + "+P_PREM_CHK_BOX=" + PREMIUM +
                            "+P_PREM2_CHK_BOX=" + PREMIUM2 + "+P_HSA_CHK_BOX=" + HSA +
                            "+P_MASK_SSN=" + (document.getElementById("<%= cbMaskSSN.ClientID%>").checked == true ? "Y" : "N");
                        // If Show_Report_Button="Y" and Default_to_trdx ="Y(or)N"
                        // If NewTechnology and rdf radio buttons are created
                        if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                            var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                            var i;
                            for (i = 0; i < radioLength; i++) {
                                if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                    if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                        PageMethods.RunFlxQtlyAccSumRptReport(paramlist, RunReportSuccess, RunReportFailure);
                                        break;
                                    }
                                    else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {                                        
                                        wsBackStage.GetReportFileName("flx_qtly_acc_sum_rpt", "PDF", paramlist, RunReportSuccess, RunReportFailure);
                                        break;
                                    }
                                }
                            }
                        }
                        //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"
                        else {
                            if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {                                
                                wsBackStage.GetReportFileName("flx_qtly_acc_sum_rpt", "PDF", paramlist, RunReportSuccess, RunReportFailure);
                            }
                            else {
                                PageMethods.RunFlxQtlyAccSumRptReport(paramlist, RunReportSuccess, RunReportFailure);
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
                        $find("<%= ralpQuarterlyAccntsSummary.ClientID%>").hide("<%= tblQuarterlyAccSummary.ClientID%>");
                    }

                    function RunReportFailure(retval) {
                        $find("<%= ralpQuarterlyAccntsSummary.ClientID%>").hide("<%= tblQuarterlyAccSummary.ClientID%>");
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

                </script>
            </telerik:RadScriptBlock>
            <table id="tblQuarterlyAccSummary" runat="server">
                <tr>
                    <td>
                        <table style="table-layout: fixed">
                            <tr>
                                <td style="width: 140px" valign="top">
                                    <asp:Label ID="lblGroup" runat="server" Text="Group"></asp:Label>
                                </td>
                                <td style="width: 200px" valign="top">
                                    <UC:ucGroupForGrid ID="ucGroupForGrid" runat="server" />
                                    <asp:CustomValidator ID="cvGroup" runat="server" ControlToValidate="rtbName" Font-Size="12px"
                                        Display="Dynamic" ForeColor="Red" ValidateEmptyText="true" ErrorMessage="Please select the Group"
                                        ValidationGroup="vgQuatAccountsSummary" ClientValidationFunction="cvGroup_ClientValidationFunction"></asp:CustomValidator>
                                </td>
                                <td valign="top">
                                    <telerik:RadTextBox ID="rtbName" runat="server" Width="320px" ReadOnly="True" onkeydown="PreventBackSpaceTemp(this, event);"
                                        ClientEvents-OnKeyPress="RestrictEnterKey">
                                    </telerik:RadTextBox>
                                </td>
                            </tr>
                            <tr>
                                <td valign="top">
                                    <asp:Label ID="lblLoc" runat="server" Text="Reporting Location"></asp:Label>
                                </td>
                                <td valign="top">
                                    <UC:ucReportingLocation ID="ucReportingLocation" runat="server" />
                                </td>
                                <td valign="top">
                                    <telerik:RadTextBox ID="rtbLocationCode" runat="server" Width="320px" ReadOnly="True"
                                        onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                                    </telerik:RadTextBox>
                                </td>
                            </tr>
                            <tr>
                                <td valign="top">
                                    <asp:Label ID="lblPln" runat="server" Text="Plan"></asp:Label>
                                </td>
                                <td valign="top">
                                    <UC:ucCbPlanSearch ID="ucCbPlanSearch" runat="server" />
                                    <br />
                                    <asp:CustomValidator ID="cvPlanNum" runat="server" ControlToValidate="rtbPlans" Font-Size="12px"
                                        Display="Dynamic" ForeColor="Red" ValidateEmptyText="true" ErrorMessage="Please select the Plan"
                                        ValidationGroup="vgQuatAccountsSummary" ClientValidationFunction="cvPlanNum_ClientValidationFunction"></asp:CustomValidator>
                                </td>
                                <td valign="top">
                                    <telerik:RadTextBox ID="rtbPlans" runat="server" Width="320px" ReadOnly="True" onkeydown="PreventBackSpaceTemp(this, event);"
                                        ClientEvents-OnKeyPress="RestrictEnterKey">
                                    </telerik:RadTextBox>
                                </td>
                            </tr>
                            <tr>
                                <td valign="top">
                                    <asp:Label ID="lblSSN" runat="server" Text="SSN"></asp:Label>
                                </td>
                                <td valign="top">
                                    <telerik:RadComboBox ID="rcbSSN" runat="server" Width="150px" DropDownWidth="490px"
                                        OnClientItemsRequesting="rcbSSN_OnClientItemsRequesting" MarkFirstMatch="true"
                                        TabIndex="4" OnClientDropDownClosed="rcbSSN_OnClientDropDownClosed" OnClientKeyPressing="OnClientKeyPressing"
                                        OnClientSelectedIndexChanged="rcbSSN_OnClientSelectedIndexChanged" Filter="StartsWith"
                                        ChangeTextOnKeyBoardNavigation="true" OnClientItemsRequested="rcbSSN_OnClientItemsRequested"
                                        HighlightTemplatedItems="true" EnableLoadOnDemand="true" AutoPostBack="false"
                                        AppendDataBoundItems="true">
                                        <WebServiceSettings Path="../wsFlex.asmx" Method="GetFlexParties">
                                        </WebServiceSettings>
                                        <HeaderTemplate>
                                            <table>
                                                <tr>
                                                    <td align="left" style="width: 100px" valign="top">
                                                        <asp:Label ID="lblSSN" runat="server" Text="SSN"></asp:Label>
                                                    </td>
                                                    <td align="left" style="width: 90px" valign="top">
                                                        <asp:Label ID="lblPtyId" runat="server" Text="Pty Id"></asp:Label>
                                                    </td>
                                                    <td align="left" style="width: 130px" valign="top">
                                                        <asp:Label ID="lblFirstName" runat="server" Text="First Name"></asp:Label>
                                                    </td>
                                                    <td align="left" style="width: 165px" valign="top">
                                                        <asp:Label ID="lblName" runat="server" Text="Name"></asp:Label>
                                                    </td>
                                                </tr>
                                            </table>
                                        </HeaderTemplate>
                                        <ClientItemTemplate>
                            <table>
                                <tr>
                                    <td align="left" style="width: 100px">
                                        #= Text #
                                    </td>
                                    <td align="left" style="width: 90px">
                                        #= Value #
                                    </td>
                                    <td align="left" style="width: 130px">
                                        #= Attributes.first_name #
                                    </td>
                                    <td align="left" style="width: 150px">
                                        #= Attributes.name #
                                    </td>
                                </tr>
                            </table>
                                        </ClientItemTemplate>
                                    </telerik:RadComboBox>
                                </td>
                                <td valign="top">
                                    <telerik:RadTextBox ID="rtbSSN" runat="server" Width="320px" ReadOnly="True" onkeydown="PreventBackSpaceTemp(this, event);"
                                        ClientEvents-OnKeyPress="RestrictEnterKey">
                                    </telerik:RadTextBox>
                                </td>
                            </tr>
                        </table>
                        <table style="table-layout: fixed">
                            <tr>
                                <td>
                                    <fieldset>
                                        <legend>
                                            <asp:Label ID="lblRange" runat="server" Text="Date Range"></asp:Label>
                                        </legend>
                                        <table>
                                            <tr>
                                                <td style="width: 160px" valign="top">
                                                    <asp:Label ID="lblFromDate" runat="server" Text="Transaction From Date"></asp:Label>
                                                </td>
                                                <td style="width: 170px" valign="top">
                                                    <telerik:RadDatePicker ID="rdpFromDate" runat="server" MaxDate="01-01-3000" MinDate="01-01-1800"
                                                        Width="100px">
                                                        <DateInput ID="diFromDate" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                                                            TabIndex="5" ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                                        </DateInput>
                                                    </telerik:RadDatePicker>
                                                    <asp:RequiredFieldValidator ID="rfvFromDate" runat="server" ControlToValidate="rdpFromDate"
                                                        Display="Dynamic" ValidationGroup="vgQuatAccountsSummary" ForeColor="Red" ErrorMessage=" <br />Please enter the From Date"></asp:RequiredFieldValidator>
                                                </td>
                                                <td style="width: 65px" valign="top">
                                                    <asp:Label ID="lblToDate" runat="server" Text="To Date"></asp:Label>
                                                </td>
                                                <td style="width: 250px" valign="top">
                                                    <telerik:RadDatePicker ID="rdpToDate" runat="server" MaxDate="01-01-3000" MinDate="01-01-1800"
                                                        Width="100px">
                                                        <DateInput ID="diToDate" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                                                            TabIndex="6" ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                                        </DateInput>
                                                    </telerik:RadDatePicker>
                                                    <asp:RequiredFieldValidator ID="rfvToDate" runat="server" ErrorMessage="<br />Please enter the To Date"
                                                        ValidationGroup="vgQuatAccountsSummary" ControlToValidate="rdpToDate" Display="Dynamic"
                                                        ForeColor="Red"></asp:RequiredFieldValidator>
                                                    <asp:CompareValidator ID="cvToDate" runat="server" ControlToCompare="rdpFromDate"
                                                        ForeColor="Red" ControlToValidate="rdpToDate" Display="Dynamic" ErrorMessage="<br />From Date should be less than or equal to To Date "
                                                        Operator="GreaterThanEqual" Type="Date" ValidationGroup="vgQuatAccountsSummary">
                                                    </asp:CompareValidator>
                                                </td>
                                            </tr>
                                        </table>
                                    </fieldset>
                                </td>
                            </tr>
                        </table>
                        <table style="table-layout: fixed">
                            <tr>
                                <td width="180px">
                                    <fieldset>
                                        <legend>
                                            <asp:Label ID="lblbenefits" runat="server" Text="Benefits"></asp:Label>
                                        </legend>
                                        <table>
                                            <tr>
                                                <td>
                                                    <telerik:RadListBox ID="rlbBenefit" runat="server" CheckBoxes="true" Width="150px">
                                                        <Items>
                                                            <telerik:RadListBoxItem Text="Medical" Checked="true" Value="MEDICAL" TabIndex="7" />
                                                            <telerik:RadListBoxItem Text="Dependent care" Checked="true" Value="DEP-CARE" TabIndex="8" />
                                                            <telerik:RadListBoxItem Text="Premium" Value="PREMIUM" TabIndex="9" />
                                                            <telerik:RadListBoxItem Text="Individual" Checked="true" Value="PREMIUM2" TabIndex="10" />
                                                            <telerik:RadListBoxItem Text="HSA" Checked="true" Value="" TabIndex="11" />
                                                        </Items>
                                                    </telerik:RadListBox>
                                                </td>
                                            </tr>
                                        </table>
                                    </fieldset>
                                </td>
                                <td width="170px">
                                    <asp:CheckBox ID="cbMaskSSN" runat="server" Text="Mask SSN?" TabIndex="12" />
                                </td>
                                <td>
                                    <telerik:RadButton ID="rbPrint" runat="server" Text="Print" TabIndex="13" AutoPostBack="false" ToolTip="Enter value for Print"
                                        ValidationGroup="vgQuatAccountsSummary" OnClientClicking="rbPrint_OnClientClicking" OnClientClicked="rbPrint_OnClientClicked">
                                    </telerik:RadButton>
                                </td>
                            </tr>
                        </table>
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
