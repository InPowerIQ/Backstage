<%@ Page Language="VB" AutoEventWireup="false" CodeFile="AccountsSummary.aspx.vb"
    Inherits="Flex_AccountsSummary" %>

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
    <form id="fmAccountSummary" runat="server">
        <telerik:RadScriptManager ID="rsmAccountSummary" runat="server" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js"></asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js"></asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js"></asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpAccountSummary" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="ramAccountSummary" runat="server">
        </telerik:RadAjaxManager>
        <div>
            <telerik:RadScriptBlock ID="rsbAccountSummary" runat="server">
                <script language="javascript" type="text/javascript">
                    var valcount = "Y";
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
                        var ReportingLocation = $find("<%= ucReportingLocation.ClientID %>" + "_rcbReportingLocation");
                        var Plan = $find("<%= ucCbPlanSearch.ClientID %>" + "_rcbPlans");
                        var SSN = $find("<%= rcbSSN.ClientID %>");
                        if (sender.get_selectedItem() != null) {
                            $find("<%= rtbName.ClientID %>").set_value(sender.get_selectedItem().get_attributes().getAttribute("name"));
                        }
                        document.getElementById("<%= ucReportingLocation.ClientID %>" + "_hfGroupID").value = sender.get_value();
                        document.getElementById("<%= ucCbPlanSearch.ClientID  %>" + "_hfGrpID").value = sender.get_value();

                        ReportingLocation.clearSelection();
                        ReportingLocation.get_items().clear();
                        ReportingLocation.set_value("");
                        $find("<%= rtbLocationCode.ClientID %>").set_value("");

                        Plan.clearSelection();
                        Plan.get_items().clear();
                        Plan.set_value("");
                        $find("<%= rtbPlans.ClientID %>").set_value("");

                        $find("<%= rcbBenefit.ClientID %>").clearSelection();
                        $find("<%= rtbBenefit.ClientID %>").set_value("");

                        SSN.clearSelection();
                        SSN.get_items().clear();
                        $find("<%= rtbSSN.ClientID %>").set_value("");
                    }

                    function rcbGroup_DropDownClosed(sender, args) {
                        var ReportingLocation = $find("<%= ucReportingLocation.ClientID %>" + "_rcbReportingLocation");
                        var SSN = $find("<%= rcbSSN.ClientID %>");
                        var Plan = $find("<%= ucCbPlanSearch.ClientID %>" + "_rcbPlans");


                        if (sender.get_selectedItem() == null) {
                            $find("<%= rtbName.ClientID %>").set_value("");

                            document.getElementById("<%=ucReportingLocation.ClientID %>" + "_hfGroupID").value = "";
                            document.getElementById("<%= ucCbPlanSearch.ClientID  %>" + "_hfGrpID").value = "";

                            ReportingLocation.clearSelection();
                            ReportingLocation.get_items().clear();
                            $find("<%= rtbLocationCode.ClientID %>").set_value("");

                            Plan.clearSelection();
                            Plan.get_items().clear();
                            $find("<%= rtbPlans.ClientID %>").set_value("");

                            $find("<%= rcbBenefit.ClientID %>").clearSelection();
                            $find("<%= rtbBenefit.ClientID %>").set_value("");

                            SSN.clearSelection();
                            SSN.get_items().clear();
                            $find("<%= rtbSSN.ClientID %>").set_value("");
                        }
                    }

                    function rcbReportingLocation_OnClientSelectedIndexChanged(sender, args) {
                        if (sender.get_selectedItem() != null) {
                            $find("<%= rtbLocationCode.ClientID %>").set_value(sender.get_selectedItem().get_attributes().getAttribute("description"));
                        }
                    }

                    function rcbReportingLocation_OnClientDropDownOpening(sender, args) {
                        if ($find("<%= ucGroupForGrid.ClientID %>" + "_rcbGroup").get_selectedItem() == null) {
                            alert("Please select Group");
                            args.set_cancel(true);
                        }
                    }

                    function rcbReportingLocation_DropDownClosed(sender, args) {
                        if (sender.get_selectedItem() == null) {
                            $find("<%= rtbLocationCode.ClientID %>").set_value("");
                        }
                    }

                    function rcbBenefit_OnClientSelectedIndexChanged(sender, args) {
                        if (sender.get_selectedItem() != null) {
                            var lblDesc = args.get_item().get_element().getElementsByTagName("span")[2].innerHTML;
                            $find(sender.get_id().replace("rcbBenefit", "rtbBenefit")).set_value(lblDesc.replace("<em>", "").replace("</em>", ""));
                        }
                    }

                    function rcbBenefit_DropDownClosed(sender, args) {
                        if (sender.get_selectedItem() == null) {
                            $find("<%= rtbBenefit.ClientID %>").set_value("");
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


                    function rcbPlans_DropDownClosed(sender, args) {

                        if (sender.get_selectedItem() == null) {
                            $find("<%= rtbPlans.ClientID %>").set_value("");
                            $find("<%= rcbBenefit.ClientID %>").clearSelection();
                            $find("<%= rtbBenefit.ClientID %>").set_value("");

                            $find("<%= rcbSSN.ClientID %>").clearSelection();
                            $find("<%= rtbSSN.ClientID %>").set_value("");
                        }
                    }

                    function rcbPlans_OnClientSelectedIndexChanged(sender, args) {
                        if (sender.get_selectedItem() != null) {
                            $find("<%= rtbPlans.ClientID %>").set_value(sender.get_selectedItem().get_attributes().getAttribute("Descrip"));
                        }
                        $find("<%= rcbBenefit.ClientID %>").clearSelection();
                        $find("<%= rtbBenefit.ClientID %>").set_value("");

                        var rcbSSN = $find("<%= rcbSSN.ClientID %>");
                        rcbSSN.get_items().clear();
                        rcbSSN.clearSelection();
                        $find("<%= rtbSSN.ClientID %>").set_value("");
                    }

                    function cvGroup_ClientValidationFunction(sender, args) {
                        var rcbGroup = $find(sender.id.replace("cvGroup", "ucGroupForGrid_rcbGroup"));
                        if (rcbGroup.get_value() == "") {
                            args.IsValid = false;
                        }
                        else {
                            args.IsValid = true;
                        }
                    }

                    function cvPlanNum_ClientValidationFunction(sender, args) {
                        var rcbPlans = $find(sender.id.replace("cvPlanNum", "ucCbPlanSearch_rcbPlans"));
                        if (rcbPlans.get_value() == "") {
                            args.IsValid = false;
                        }
                        else {
                            args.IsValid = true;
                        }

                    }

                    function RestrictEnterKey(sender, args) {
                        if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13)) {
                            args.set_cancel(true);
                        }
                    }

                    function rcbSSN_OnClientItemsRequesting(sender, args) {
                        var rcbPlans = $find("<%= ucCbPlanSearch.ClientID %>" + "_rcbPlans");
                        if (rcbPlans.get_value() != "") {
                            args.get_context()["PLN_ID"] = rcbPlans.get_value();
                            args.get_context()["matchStr"] = sender.get_text();
                        } else
                            args.set_cancel(true);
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
                                        alert(sener.get_items().gettItem(0).get_attributes().getAttribute("ErrMsg"));
                                        sender.get_items().clear();
                                        return false;
                                    }
                                }
                            }
                        }
                    }

                    function OnClientKeyPressing(sender, args) {
                        if (sender.get_highlightedItem() != null) {
                            if ((args.get_domEvent().keyCode == "9") || (args.get_domEvent().keycode == "13")) {
                                sender.set_value(sender.get_highlightedItem().get_value());
                            }
                        }
                    }

                    function rcbSSN_DropDownClosed(sender, args) {
                        if (sender.get_selectedItem() == null) {
                            $find("<%= rtbSSN.ClientID %>").set_value("");
                        }
                    }

                    function rcbSSN_OnClientSelectedIndexChanged(sender, args) {
                        if (sender.get_selectedItem() != null) {
                            var lblname = sender.get_selectedItem().get_attributes().getAttribute("PTY_NAME");
                            $find("<%= rtbSSN.ClientID %>").set_value(lblname);
                        }
                    }

                    function rbPrint_OnClientClicking(sender, args) {
                        if (!Page_ClientValidate("vgAccountsSummary")) {
                            args.set_cancel(true);
                        }
                        else {
                            if (valcount == "Y") {
                                $find('<%= ralpAccountSummary.ClientID %>').show('<%=tblAccountSummary.ClientID %>');
                                var pln_id = $find("<%= ucCbPlanSearch.ClientID %>" + "_rcbPlans").get_value();
                                var flx_ben_id = $find("<%= rcbBenefit.ClientID %>").get_value();
                                if (flx_ben_id != "") {
                                    PageMethods.GetFlexBenCount(pln_id, flx_ben_id, GetFlexBenCountSuccess, GetFlexBenCountFailure);
                                }
                                else {
                                    CallReport()
                                    valcount = "Y";
                                }
                            }
                        }
                    }


                    function GetFlexBenCountSuccess(result) {
                        if (result == 0) {
                            valcount = "N";
                            alert("This Flex Benefit not associated with this plan. Please select the correct Flex benefit type.");
                            $find("<%= ralpAccountSummary.ClientID %>").hide("<%= tblAccountSummary.ClientID %>");
                            valcount = "Y";
                        }
                        else {
                            valcount = "N";
                            CallReport()
                            valcount = "Y";
                        }
                    }

                    function GetFlexBenCountFailure(result) {
                        $find('<%= ralpAccountSummary.ClientID %>').hide('<%= tblAccountSummary.ClientID %>');
                        alert(result.get_message());
                    }

                    // Added by Krishnamoorthy S on (Feb-21-2018)  To generate the Report-EXCEL-- Begin
                    function rbExcel_OnClientClicking(sender, args) {
                        if (!Page_ClientValidate("vgAccountsSummary")) {
                            args.set_cancel(true);
                        }
                        else {
                            if (valcount == "Y") {
                                $find('<%= ralpAccountSummary.ClientID %>').show('<%=tblAccountSummary.ClientID %>');
                                var MaskSSn = document.getElementById("<%=cbMaSKSSN.ClientID %>").checked == true ? "Y" : "N";
                                var ParamList = "+P_GRP_ID=" + $find("<%=ucGroupForGrid.ClientID%>" + "_rcbGroup").get_value() +
                                    "+P_REP_LOC_ID=" + $find("<%=ucReportingLocation.ClientID%>" + "_rcbReportingLocation").get_value() +
                                    "+P_START_DATE=" + $find("<%=rdpFromDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy") +
                                    "+P_END_DATE=" + $find("<%=rdpToDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy") +
                                    "+P_FLX_BEN_ID=" + $find("<%= rcbBenefit.ClientID %>").get_value() +
                                    "+P_PLN_ID=" + $find("<%= ucCbPlanSearch.ClientID %>" + "_rcbPlans").get_value() +
                                    "+P_PTY_ID=" + $find("<%=rcbSSN.ClientID %>").get_value() +
                                    "+P_MASK_SSN=" + MaskSSn;
                                PageMethods.RunAccountsSummaryXlsReport(ParamList, RunReportSuccess, RunReportFailure);
                            }
                        }
                    }

                    function RunReportSuccess(retVal) {
                        retVal = retVal.split("|");
                        if (retVal[0] == "SUCCESS") {
                            document.getElementById("<%= hfParam.ClientID %>").value = retVal[1];
                            $find("<%= rbFile.ClientID %>").click();
                        }
                        else {
                            alert(retVal[1]);
                        }
                        $find("<%= ralpAccountSummary.ClientID %>").hide("<%= tblAccountSummary.ClientID %>");
                    }

                    function RunReportFailure(result) {
                        $find('<%= ralpAccountSummary.ClientID %>').hide('<%= tblAccountSummary.ClientID %>');
                        alert(result.get_message());
                    }

                    function CallReport() {
                        var inActive = (document.getElementById("<%=cbMaskSSN.ClientID%>").checked == true) ? "Y" : "N";
                        var paramList = "+P_GRP_ID=" + $find("<%= ucGroupForGrid.ClientID %>" + "_rcbGroup").get_value()
                            + "+P_PLN_ID=" + $find("<%= ucCbPlanSearch.ClientID %>" + "_rcbPlans").get_value()
                            + "+P_FLX_BEN_ID=" + $find("<%= rcbBenefit.ClientID%>").get_value()
                            + "+P_PTY_ID=" + $find("<%= rcbSSN.ClientID %>").get_value()
                            + "+P_START_DATE=" + $find("<%= rdpFromDate.ClientID %>").get_selectedDate().format("dd-MMM-yyyy")
                            + "+P_END_DATE=" + $find("<%= rdpToDate.ClientID %>").get_selectedDate().format("dd-MMM-yyyy")
                            + "+P_REP_LOC_ID=" + $find("<%= ucReportingLocation.ClientID %>" + "_rcbReportingLocation").get_value()
                            + "+P_MASK_SSN=" + inActive;

                        // Added by Muthukaalai G on 12-Jul-2019 - Calling TelerikReport (FlxAccSumRpt) From ReportsWS
                        // If Show_Report_Button="Y" and Default_to_trdx ="Y(or)N"
                        // If NewTechnolgy and rdf radio buttons are created
                        if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                            var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                            var i;
                            for (i = 0; i < radioLength; i++) {
                                if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                    if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                        PageMethods.RunFlxAccSumRptReport(paramList, RunReportSuccess, RunReportFailure);
                                        break;
                                    }
                                    else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                        wsBackStage.GetReportFileName("flx_acc_sum_rpt", "PDF", paramList, RunReportSuccess, RunReportFailure);
                                        break;
                                    }
                                }
                            }
                        }
                        //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"
                        else {
                            if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                                wsBackStage.GetReportFileName("flx_acc_sum_rpt", "PDF", paramList, RunReportSuccess, RunReportFailure);
                            }
                            else {
                                PageMethods.RunFlxAccSumRptReport(paramList, RunReportSuccess, RunReportFailure);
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
                    }
                </script>
            </telerik:RadScriptBlock>
            <table id="tblAccountSummary" runat="server" width="40%">
                <tr>
                    <td>
                        <table style="table-layout: fixed">
                            <tr valign="top">
                                <td style="width: 100px">
                                    <asp:Label ID="lblGroup" runat="server" Text="Group"></asp:Label>
                                </td>
                                <td style="width: 200px">
                                    <UC:ucGroupForGrid ID="ucGroupForGrid" runat="server" />
                                    <asp:CustomValidator ID="cvGroup" runat="server" ControlToValidate="rtbName" Font-Size="12px"
                                        Display="Dynamic" ForeColor="Red" ValidateEmptyText="true" ErrorMessage="Please select the Group"
                                        ValidationGroup="vgAccountsSummary" ClientValidationFunction="cvGroup_ClientValidationFunction"></asp:CustomValidator>
                                </td>
                                <td>
                                    <telerik:RadTextBox ID="rtbName" runat="server" Width="320px" ReadOnly="True" onkeydown="PreventBackSpaceTemp(this, event);"
                                        ClientEvents-OnKeyPress="RestrictEnterKey">
                                    </telerik:RadTextBox>
                                </td>
                            </tr>
                            <tr valign="top">
                                <td>
                                    <asp:Label ID="lblLoc" runat="server" Text="Location"></asp:Label>
                                </td>
                                <td>
                                    <UC:ucReportingLocation ID="ucReportingLocation" runat="server" />
                                </td>
                                <td>
                                    <telerik:RadTextBox ID="rtbLocationCode" runat="server" Width="320px" ReadOnly="True"
                                        ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                    </telerik:RadTextBox>
                                </td>
                            </tr>
                            <tr valign="top">
                                <td>
                                    <asp:Label ID="lblPln" runat="server" Text="Plan"></asp:Label>
                                </td>
                                <td>
                                    <UC:ucCbPlanSearch ID="ucCbPlanSearch" runat="server" />
                                    <br />
                                    <asp:CustomValidator ID="cvPlanNum" runat="server" ControlToValidate="rtbPlans" Font-Size="12px"
                                        Display="Dynamic" ForeColor="Red" ValidateEmptyText="true" ErrorMessage="Please select the Plan"
                                        ValidationGroup="vgAccountsSummary" ClientValidationFunction="cvPlanNum_ClientValidationFunction"></asp:CustomValidator>
                                </td>
                                <td>
                                    <telerik:RadTextBox ID="rtbPlans" runat="server" Width="320px" ReadOnly="True" onkeydown="PreventBackSpaceTemp(this, event);"
                                        ClientEvents-OnKeyPress="RestrictEnterKey">
                                    </telerik:RadTextBox>
                                </td>
                            </tr>
                            <tr valign="top">
                                <td>
                                    <asp:Label ID="lblBen" runat="server" Text="Benefit"></asp:Label>
                                </td>
                                <td>
                                    <telerik:RadComboBox ID="rcbBenefit" runat="server" TabIndex="4" MarkFirstMatch="true"
                                        AllowCustomText="true" OnClientDropDownClosed="rcbBenefit_DropDownClosed" Filter="StartsWith"
                                        OnClientKeyPressing="OnClientKeyPressing" DropDownWidth="600px" Width="150px"
                                        AppendDataBoundItems="true" ChangeTextOnKeyBoardNavigation="true" HighlightTemplatedItems="true"
                                        DataSourceID="sdsFlexBenType" DataTextField="flx_ben_type" DataValueField="flx_ben_id"
                                        OnClientSelectedIndexChanged="rcbBenefit_OnClientSelectedIndexChanged">
                                        <HeaderTemplate>
                                            <table width="100%" style="table-layout: fixed">
                                                <tr>
                                                    <td align="left" style="white-space: nowrap">
                                                        <asp:Label ID="lblHdrType" runat="server" Text="Flx Ben Type"></asp:Label>
                                                    </td>
                                                    <td align="left" style="white-space: nowrap">
                                                        <asp:Label ID="lblHdrId" runat="server" Text="Flx Ben Id"></asp:Label>
                                                    </td>
                                                    <td align="left" style="white-space: nowrap">
                                                        <asp:Label ID="lblHdrDesc" runat="server" Text="Description"></asp:Label>
                                                    </td>
                                                </tr>
                                            </table>
                                        </HeaderTemplate>
                                        <ItemTemplate>
                                            <table width="100%" style="table-layout: fixed">
                                                <tr>
                                                    <td align="left" style="white-space: nowrap">
                                                        <asp:Label ID="lblCode" runat="server" SkinID="NoBold" Width="100%" Text='<%# Eval("flx_ben_type") %>'></asp:Label>
                                                    </td>
                                                    <td align="left" style="white-space: nowrap">
                                                        <asp:Label ID="lblId" runat="server" SkinID="NoBold" Width="100%" Text='<%# Eval("flx_ben_id") %>'></asp:Label>
                                                    </td>
                                                    <td align="left" style="white-space: nowrap">
                                                        <asp:Label ID="lblDesc" runat="server" SkinID="NoBold" Width="100%" Text='<%# Eval("description") %>'></asp:Label>
                                                    </td>
                                                </tr>
                                            </table>
                                        </ItemTemplate>
                                    </telerik:RadComboBox>
                                </td>
                                <td>
                                    <telerik:RadTextBox ID="rtbBenefit" runat="server" Width="320px" ReadOnly="True"
                                        onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                                    </telerik:RadTextBox>
                                </td>
                            </tr>
                            <tr valign="top">
                                <td>
                                    <asp:Label ID="lblSSN" runat="server" Text="SSN"></asp:Label>
                                </td>
                                <td>
                                    <telerik:RadComboBox ID="rcbSSN" runat="server" Width="150px" DropDownWidth="700px"
                                        OnClientItemsRequesting="rcbSSN_OnClientItemsRequesting" MarkFirstMatch="true"
                                        TabIndex="4" OnClientDropDownClosed="rcbSSN_DropDownClosed" OnClientKeyPressing="OnClientKeyPressing"
                                        OnClientSelectedIndexChanged="rcbSSN_OnClientSelectedIndexChanged" Filter="StartsWith"
                                        ChangeTextOnKeyBoardNavigation="true" OnClientItemsRequested="rcbSSN_OnClientItemsRequested"
                                        HighlightTemplatedItems="true" EnableLoadOnDemand="true" AutoPostBack="false"
                                        AppendDataBoundItems="true">
                                        <WebServiceSettings Path="../wsFlex.asmx" Method="GetFlexParties">
                                        </WebServiceSettings>
                                        <HeaderTemplate>
                                            <table width="100%" style="table-layout: fixed">
                                                <tr>
                                                    <td align="left" style="width: 100px;">
                                                        <asp:Label ID="lblSSN" runat="server" Text="SSN"></asp:Label>
                                                    </td>
                                                    <td align="left" style="width: 100px;">
                                                        <asp:Label ID="lblPtyId" runat="server" Text="Pty Id"></asp:Label>
                                                    </td>
                                                    <td align="left" style="width: 150px;">
                                                        <asp:Label ID="lblFirstName" runat="server" Text="First Name"></asp:Label>
                                                    </td>
                                                    <td align="left" style="width: 150px;">
                                                        <asp:Label ID="lblName" runat="server" Text="Name"></asp:Label>
                                                    </td>
                                                </tr>
                                            </table>
                                        </HeaderTemplate>
                                        <ClientItemTemplate>
                            <table width="100%" style="table-layout: fixed">
                                <tr>
                                    <td align="left" style="width: 100px;">
                                        #= Text #
                                    </td>
                                    <td align="left" style="width: 100px;">
                                        #= Value #
                                    </td>
                                    <td align="left" style="width: 150px;">
                                        #= Attributes.first_name #
                                    </td>
                                    <td align="left" style="width: 150px;">
                                        #= Attributes.name #
                                    </td>
                                </tr>
                            </table>
                                        </ClientItemTemplate>
                                    </telerik:RadComboBox>
                                </td>
                                <td>
                                    <telerik:RadTextBox ID="rtbSSN" runat="server" Width="320px" ReadOnly="True" onkeydown="PreventBackSpaceTemp(this, event);"
                                        ClientEvents-OnKeyPress="RestrictEnterKey">
                                    </telerik:RadTextBox>
                                </td>
                            </tr>
                        </table>
                        <table width="100%" style="table-layout: fixed">
                            <tr>
                                <td>
                                    <asp:Label ID="lblRange" runat="server" Text="Date Range"></asp:Label>
                                    <table>
                                        <tr valign="top">
                                            <td style="width: 170px">
                                                <asp:Label ID="lblFromDate" runat="server" Text="Transaction From Date"></asp:Label>
                                            </td>
                                            <td style="width: 140px">
                                                <telerik:RadDatePicker ID="rdpFromDate" runat="server" MaxDate="01-01-3000" MinDate="01-01-1800"
                                                    Culture="en-US" Width="100px">
                                                    <DateInput ID="diFromDate" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                                                        ClientEvents-OnKeyPress="RestrictEnterKey" TabIndex="6" onkeydown="PreventBackSpaceTemp(this, event);">
                                                    </DateInput>
                                                </telerik:RadDatePicker>
                                                <asp:RequiredFieldValidator ID="rfvFromDate" runat="server" ControlToValidate="rdpFromDate"
                                                    Display="Dynamic" ValidationGroup="vgAccountsSummary" ForeColor="Red" ErrorMessage=" <br/>Please enter the From Date"></asp:RequiredFieldValidator>
                                            </td>
                                            <td style="width: 65px">
                                                <asp:Label ID="lblToDate" runat="server" Text="To Date"></asp:Label>
                                            </td>
                                            <td style="width: 250px">
                                                <telerik:RadDatePicker ID="rdpToDate" runat="server" MaxDate="01-01-3000" MinDate="01-01-1800"
                                                    Width="100px">
                                                    <DateInput ID="diToDate" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                                                        ClientEvents-OnKeyPress="RestrictEnterKey" TabIndex="7" onkeydown="PreventBackSpaceTemp(this, event);">
                                                    </DateInput>
                                                </telerik:RadDatePicker>
                                                <asp:RequiredFieldValidator ID="rfvToDate" runat="server" ErrorMessage="<br/>Please enter the To Date"
                                                    ValidationGroup="vgAccountsSummary" ControlToValidate="rdpToDate" Display="Dynamic"
                                                    ForeColor="Red"></asp:RequiredFieldValidator>
                                                <asp:CompareValidator ID="cvToDate" runat="server" ControlToCompare="rdpFromDate"
                                                    ForeColor="Red" ControlToValidate="rdpToDate" Display="Dynamic" ErrorMessage="<br />To Date should be greater than From Date "
                                                    Operator="GreaterThanEqual" Type="Date" ValidationGroup="vgAccountsSummary">
                                                </asp:CompareValidator>
                                            </td>
                                        </tr>
                                    </table>
                                </td>
                            </tr>
                        </table>
                        <table style="width: 620px" style="table-layout: fixed">
                            <tr valign="middle">
                                <td style="width: 178px">
                                    <asp:CheckBox ID="cbMaskSSN" runat="server" Text="Mask SSN?" TabIndex="8" />
                                </td>
                                <td style="width: 50px">
                                    <telerik:RadButton ID="rbPrint" runat="server" Text="Print ( PDF )" TabIndex="9" ValidationGroup="vgAccountsSummary"
                                        OnClientClicking="rbPrint_OnClientClicking" ToolTip="Enter value for Print" AutoPostBack="false">
                                    </telerik:RadButton>
                                </td>
                                <td align="Left" valign="middle">
                                    <telerik:RadButton ID="rbExcel" runat="server" ToolTip="Enter value for Print" AutoPostBack="false"
                                        Text="Print ( Excel )" TabIndex="10" ValidationGroup="valClmPaidDet" OnClientClicking="rbExcel_OnClientClicking">
                                    </telerik:RadButton>
                                </td>
                            </tr>
                        </table>
                        <telerik:RadButton ID="rbFile" runat="server" Style="display: none;">
                        </telerik:RadButton>
                        <asp:HiddenField ID="hfParam" runat="server" />
                        <asp:HiddenField ID="hfDefaultToTrdx" runat="server" Value="" />
                        <asp:SqlDataSource ID="sdsFlexBenType" runat="server" ProviderName="System.Data.OracleClient"
                            SelectCommand="SELECT
                             flx_ben_id
                            , description   
                            , flx_ben_type 
                             FROM 
                                    flex_benefit_types 
                             ORDER BY 
                                    flx_ben_type"></asp:SqlDataSource>
                    </td>
                </tr>
            </table>
        </div>
    </form>
</body>
</html>
