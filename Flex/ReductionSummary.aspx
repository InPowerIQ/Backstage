<%@ Page Language="VB" AutoEventWireup="false" CodeFile="ReductionSummary.aspx.vb"
    Inherits="Flex_ReductionSummary" %>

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
    <form id="fmReductionSummary" runat="server">
        <telerik:RadScriptManager ID="rsmReductionSummary" runat="server" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js"></asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js"></asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js"></asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxManager ID="ramReductionSummary" runat="server" AsyncPostBackTimeout="9000">
        </telerik:RadAjaxManager>
        <telerik:RadAjaxLoadingPanel ID="ralpReductionSummary" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <div>
            <telerik:RadScriptBlock ID="rsbReductionSummary" runat="server">
                <script language="javascript" type="text/javascript">
                    var valcount = "Y";
                    var alertFlag = "YES";
                    var buttonClicked = "";

                    function pageLoad() {
                        $(document).ready(function () { $("input").attr("autocomplete", "off"); });
                    }

                    function rcbGroup_OnClientSelectedIndexChanged(sender, args) {
                        if (sender.get_selectedItem() != null) {
                            $find("<%= rtbName.ClientID %>").set_value(sender.get_selectedItem().get_attributes().getAttribute("name"));
                        }
                        document.getElementById("<%= ucReportingLocation.ClientID %>" + "_hfGroupID").value = sender.get_value();
                        document.getElementById("<%= ucCbPlanSearch.ClientID  %>" + "_hfGrpID").value = sender.get_value();
                        var ReportingLocation = $find("<%= ucReportingLocation.ClientID %>" + "_rcbReportingLocation");
                        var SSN = $find("<%= rcbSSN.ClientID %>");
                        var Plan = $find("<%= ucCbPlanSearch.ClientID %>" + "_rcbPlans");

                        ReportingLocation.clearSelection();
                        ReportingLocation.set_value("");
                        ReportingLocation.get_items().clear();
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

                    function rcbReportingLocation_OnClientDropDownOpening(sender, args) {
                        if ($find("<%= ucGroupForGrid.ClientID %>" + "_rcbGroup").get_selectedItem() == null) {
                            alert("Please select Group");
                            args.set_cancel(true);
                        }
                    }

                    function rcbReportingLocation_OnClientSelectedIndexChanged(sender, args) {
                        if (sender.get_selectedItem() != null) {
                            $find("<%= rtbLocationCode.ClientID %>").set_value(sender.get_selectedItem().get_attributes().getAttribute("description"));
                        }
                    }


                    function rcbReportingLocation_DropDownClosed(sender, args) {
                        if (sender.get_selectedItem() == null) {
                            $find("<%= rtbLocationCode.ClientID %>").set_value("");
                        }

                    }

                    function rcbBenefit_DropDownClosed(sender, args) {
                        if (sender.get_selectedItem() == null) {
                            $find("<%= rtbBenefit.ClientID %>").set_value("");
                        }
                    }

                    function rcbBenefit_OnClientSelectedIndexChanged(sender, args) {
                        if (sender.get_selectedItem() != null) {
                            var lblDesc = args.get_item().get_element().getElementsByTagName("span")[2].innerHTML;
                            $find(sender.get_id().replace("rcbBenefit", "rtbBenefit")).set_value(lblDesc.replace("<em>", "").replace("</em>", ""));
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

                    function rcbPlans_DropDownClosed(sender, args) {
                        if (sender.get_selectedItem() == null) {
                            $find("<%= rtbPlans.ClientID %>").set_value("");
                            $find("<%= rcbBenefit.ClientID %>").clearSelection();
                            $find("<%= rtbBenefit.ClientID %>").set_value("");

                            $find("<%= rcbSSN.ClientID %>").clearSelection();
                            $find("<%= rtbSSN.ClientID %>").set_value("")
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

                    function rcbSSN_OnClientItemsRequesting(sender, args) {
                        // Added by Muthukaalai G On 19-Mar-2020 - To bind empty Combobox(SSN)
                        if ($find("<%= ucCbPlanSearch.ClientID %>_rcbPlans").get_value() != "") {
                            args.get_context()["GRP_ID"] = $find("<%= ucGroupForGrid.ClientID %>" + "_rcbGroup").get_value();
                            args.get_context()["PLN_ID"] = $find("<%= ucCbPlanSearch.ClientID %>" + "_rcbPlans").get_value();
                            args.get_context()["matchStr"] = sender.get_text();
                        } else
                            args.set_cancel(true);
                    }

                    function rcbSSN_OnClientItemsRequested(sender, args) {
                        if (sender.get_items().get_count() != 0) {
                            if (sender.get_items().getItem(0).get_text() == "Session Expired") {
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

                    function rcbSSN_OnClientDropDownClosed(sender, args) {
                        if (sender.get_text() == "") {
                            $find("<%= rtbSSN.ClientID %>").set_value("");
                        }
                    }

                    function rcbSSN_OnClientSelectedIndexChanged(sender, args) {
                        if (sender.get_selectedItem() != null) {
                            $find("<%= rtbSSN.ClientID %>").set_value(sender.get_selectedItem().get_attributes().getAttribute("PTY_NAME"));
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
                        var rcbPlans = $find(sender.id.replace("cvPlanNum", "ucCbPlanSearch_rcbPlans"));
                        if (rcbPlans.get_value() == "") {
                            args.IsValid = false;
                        }
                        else {
                            args.IsValid = true;
                        }

                    }

                    function rbPrint_OnClientClicking(sender, args) {
                        if (!Page_ClientValidate("vgReductionSummary")) {
                            args.set_cancel(true);
                        }
                        else {
                            $find('<%= ralpReductionSummary.ClientID %>').show('<%=tblReductionSummary.ClientID %>');
                            var pln_id = $find("<%= ucCbPlanSearch.ClientID %>" + "_rcbPlans").get_value();
                            var flx_ben_id = $find("<%= rcbBenefit.ClientID %>").get_value();
                            if (flx_ben_id != "") {
                                buttonClicked = "PDF";
                                PageMethods.GetFlexBenCount(pln_id, flx_ben_id, GetFlexBenCountSuccess, GetFlexBenCountFailure);
                            }
                            else {
                                CallReport()
                            }
                        }
                    }

                    function rbExcel_OnClientClicking(sender, args) {
                        if (!Page_ClientValidate("vgReductionSummary")) {
                            args.set_cancel(true);
                        }
                        else {

                            $find('<%= ralpReductionSummary.ClientID %>').show('<%=tblReductionSummary.ClientID %>');
                            var pln_id = $find("<%= ucCbPlanSearch.ClientID %>" + "_rcbPlans").get_value();
                            var flx_ben_id = $find("<%= rcbBenefit.ClientID %>").get_value();
                            if (flx_ben_id != "") {
                                buttonClicked = "Excel";
                                PageMethods.GetFlexBenCount(pln_id, flx_ben_id, GetFlexBenCountSuccess, GetFlexBenCountFailure);
                            }
                            else {
                                CallExcel()
                            }
                        }
                    }

                    function CallExcel() {
                        var P_TYPE = $find("<%=rcbReportBy.ClientID %>").get_value() == "PLAN" ? "PLAN" : "SSN";
                        var MaskSSn = document.getElementById("<%=cbMaskSSN.ClientID %>").checked == true ? "Y" : "N";
                        var ParamList = "+P_GRP_ID=" + $find("<%=ucGroupForGrid.ClientID%>" + "_rcbGroup").get_value() + "+P_REP_LOC_ID=" + $find("<%=ucReportingLocation.ClientID%>" + "_rcbReportingLocation").get_value() + "+P_FLX_BEN_ID=" + $find("<%= rcbBenefit.ClientID %>").get_value() + "+P_PLN_ID=" + $find("<%= ucCbPlanSearch.ClientID %>" + "_rcbPlans").get_value() + "+P_PTY_ID=" + $find("<%=rcbSSN.ClientID %>").get_value() + "+P_MASK_SSN=" + MaskSSn + "+P_TYPE=" + P_TYPE;
                        PageMethods.Runflx_reduction_rpt_xlsReport(ParamList, RunReportSuccess, RunReportFailure);
                    }

                    function GetFlexBenCountSuccess(result) {
                        if (result == 0) {
                            alert("This Flex Benefit not associated with this plan. Please select the correct Flex benefit type.");
                            $find("<%= ralpReductionSummary.ClientID %>").hide("<%= tblReductionSummary.ClientID %>");
                        }
                        else {
                            if (buttonClicked == "PDF") {
                                CallReport()
                            }
                            else {
                                CallExcel()
                            }
                        }
                    }

                    function RunReportSuccess(retVal) {
                        if (retVal.split("|")[0] == "SUCCESS") {
                            document.getElementById("<%= hfParam.ClientID %>").value = retVal.split("|")[1];
                            $find("<%= rbFile.ClientID %>").click();
                        }
                        else {
                            alert(retVal.split("|")[1]);
                        }
                        $find("<%= ralpReductionSummary.ClientID %>").hide("<%= tblReductionSummary.ClientID %>");
                    }

                    function RunReportFailure(result) {
                        $find('<%= ralpReductionSummary.ClientID %>').hide('<%= tblReductionSummary.ClientID %>');
                        alert(result.get_message());
                    }

                    function GetFlexBenCountFailure(result) {
                        $find('<%= ralpReductionSummary.ClientID %>').hide('<%= tblReductionSummary.ClientID %>');
                        alert(result.get_message());
                    }

                    function CallReport() {
                        // Added by Muthukaalai G on 06-Mar-2019 - Calling TelerikReport (FlxReductionSSN) From ReportsWS.
                        // Added by Kowsalya L on 13-Feb-2020   - Calling telerikReport(FlexReductionRpt) From ReportWS.
                        var reportname;
                        var trdxName;

                        if ($find("<%=rcbReportBy.ClientID %>").get_value() == "PLAN") {
                            reportname = "flx_reduction_rpt";
                            trdxName = "FlxReductionRpt";
                        }
                        else {
                            reportname = "flx_reduction_ssn";
                            trdxName = "FlxReductionSSN"
                        }
                        var inActive = (document.getElementById("<%= cbMaskSSN.ClientID%>").checked == true) ? "Y" : "N";
                        var paramList = "+P_GRP_ID=" + $find("<%= ucGroupForGrid.ClientID %>_rcbGroup").get_value() + "+P_REP_LOC_ID=" + $find("<%= ucReportingLocation.ClientID %>_rcbReportingLocation").get_value() + "+P_PLN_ID=" + $find("<%= ucCbPlanSearch.ClientID %>_rcbPlans").get_value() + "+P_FLX_BEN_ID=" + $find("<%= rcbBenefit.ClientID%>").get_value() + "+P_PTY_ID=" + $find("<%= rcbSSN.ClientID %>").get_value() + "+P_MASK_SSN=" + inActive;
                        // If Show_Report_Button="Y" and Default_to_trdx ="Y(or)N"
                        // If NewTechnolgy and rdf radio buttons are created
                        if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                            var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                            var i;
                            for (i = 0; i < radioLength; i++) {
                                if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                    if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                        PageMethods.RunFlxReductionReport(trdxName, paramList, RunReportSuccess, RunReportFailure);
                                        break;
                                    }
                                    else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                        wsBackStage.GetReportFileName(reportname, "PDF", paramList, RunReportSuccess, RunReportFailure);
                                        break;
                                    }
                                }
                            }
                        }
                        //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"
                        else {
                            if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                                wsBackStage.GetReportFileName(reportname, "PDF", paramList, RunReportSuccess, RunReportFailure);
                            }
                            else {
                                PageMethods.RunFlxReductionReport(trdxName, paramList, RunReportSuccess, RunReportFailure);
                            }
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
            <table id="tblReductionSummary" runat="server">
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
                                        ValidationGroup="vgReductionSummary" ClientValidationFunction="cvGroup_ClientValidationFunction"></asp:CustomValidator>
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
                                        onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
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
                                        ValidationGroup="vgReductionSummary" ClientValidationFunction="cvPlanNum_ClientValidationFunction"></asp:CustomValidator>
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
                                        HighlightTemplatedItems="true" Filter="StartsWith" OnClientKeyPressing="OnClientKeyPressing"
                                        DropDownWidth="600px" Width="150px" AllowCustomText="true" AppendDataBoundItems="true" EnableLoadOnDemand="true"
                                        DataSourceID="sdsFlexBenType" OnClientDropDownClosed="rcbBenefit_DropDownClosed"
                                        DataTextField="flx_ben_type" DataValueField="flx_ben_id" OnClientSelectedIndexChanged="rcbBenefit_OnClientSelectedIndexChanged">
                                        <HeaderTemplate>
                                            <table width="100%" style="table-layout: fixed">
                                                <tr>
                                                    <td align="left" style="white-space: nowrap">
                                                        <asp:Label ID="lblHdrType" runat="server" Text="Flx Ben Type"></asp:Label>
                                                    </td>
                                                    <td align="left" style="white-space: nowrap">
                                                        <asp:Label ID="lblHdrDesc" runat="server" Text="Description"></asp:Label>
                                                    </td>
                                                    <td align="right" style="white-space: nowrap">
                                                        <asp:Label ID="lblHdrId" runat="server" Text="Flx Ben Id"></asp:Label>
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
                                                        <asp:Label ID="lblDesc" runat="server" SkinID="NoBold" Width="100%" Text='<%# Eval("description") %>'></asp:Label>
                                                    </td>
                                                    <td align="right" style="white-space: nowrap">
                                                        <asp:Label ID="lblId" runat="server" SkinID="NoBold" Width="100%" Text='<%# Eval("flx_ben_id") %>'></asp:Label>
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
                            <tr>
                                <td>
                                    <asp:Label ID="lblSSN" runat="server" Text="SSN"></asp:Label>
                                </td>
                                <td>
                                    <telerik:RadComboBox ID="rcbSSN" runat="server" Width="150px" DropDownWidth="680px"
                                        OnClientItemsRequesting="rcbSSN_OnClientItemsRequesting" MarkFirstMatch="true"
                                        TabIndex="4" OnClientDropDownClosed="rcbSSN_OnClientDropDownClosed" OnClientKeyPressing="OnClientKeyPressing"
                                        OnClientSelectedIndexChanged="rcbSSN_OnClientSelectedIndexChanged" Filter="StartsWith"
                                        ChangeTextOnKeyBoardNavigation="true" OnClientItemsRequested="rcbSSN_OnClientItemsRequested"
                                        HighlightTemplatedItems="true" EnableLoadOnDemand="true" AutoPostBack="false"
                                        AppendDataBoundItems="true">
                                        <WebServiceSettings Path="ReductionSummary.aspx" Method="GetFlexParties">
                                        </WebServiceSettings>
                                        <HeaderTemplate>
                                            <table width="100%" style="table-layout: fixed">
                                                <tr>
                                                    <td align="left" style="width: 110px;">
                                                        <asp:Label ID="lblSSN" runat="server" Text="SSN"></asp:Label>
                                                    </td>
                                                    <td align="left" style="width: 170px;">
                                                        <asp:Label ID="lblFirstName" runat="server" Text="First Name"></asp:Label>
                                                    </td>
                                                    <td align="left" style="width: 180px;">
                                                        <asp:Label ID="lblName" runat="server" Text="Name"></asp:Label>
                                                    </td>
                                                    <td align="left" style="width: 150px;">
                                                        <asp:Label ID="lblMI" runat="server" Text="MI"></asp:Label>
                                                    </td>
                                                </tr>
                                            </table>
                                        </HeaderTemplate>
                                        <ClientItemTemplate>
                            <table style="table-layout: fixed">
                                <tr>
                                    <td align="left" style="width: 120px" valign="top">
                                        #= Text #
                                    </td>
                                    <td align="left" style="width: 178px" valign="top">
                                        #= Attributes.first_name #
                                    </td>
                                    <td align="left" style="width: 195px" valign="top">
                                        #= Attributes.name #
                                    </td>
                                     <td align="left" style="width: 90px" valign= "top">
                                        #= Attributes.middle_initial #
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
                            <tr>
                                <td>
                                    <asp:Label ID="lblReportBy" runat="server" Text="Report By"></asp:Label>
                                </td>
                                <td>
                                    <telerik:RadComboBox ID="rcbReportBy" runat="server" Width="150px" OnClientKeyPressing="OnClientKeyPressing"
                                        Filter="StartsWith" MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true"
                                        TabIndex="5">
                                        <Items>
                                            <telerik:RadComboBoxItem runat="server" Text="PLAN" Value="PLAN" />
                                            <telerik:RadComboBoxItem runat="server" Text="SOCIAL (SSN)" Value="SOCIAL" />
                                        </Items>
                                    </telerik:RadComboBox>
                                </td>
                            </tr>
                        </table>
                        <table style="table-layout: fixed">
                            <tr valign="middle" height="45px">
                                <td style="width: 190px">
                                    <asp:CheckBox ID="cbMaskSSN" runat="server" Text="Mask SSN?" TabIndex="6" />
                                </td>
                                <td>
                                    <telerik:RadButton ID="rbPrint" runat="server" Text="Print ( PDF )" TabIndex="7" OnClientClicking="rbPrint_OnClientClicking"
                                        ToolTip="Enter value for Print" AutoPostBack="false" ValidationGroup="vgReductionSummary">
                                    </telerik:RadButton>
                                </td>
                                <td align="Left" valign="middle">
                                    <telerik:RadButton ID="rbExcel" runat="server" ToolTip="Enter value for Print" AutoPostBack="false"
                                        Text="Print ( Excel )" TabIndex="10" ValidationGroup="vgReductionSummary" OnClientClicking="rbExcel_OnClientClicking">
                                    </telerik:RadButton>
                                </td>
                            </tr>
                        </table>
                    </td>
                </tr>
            </table>
            <asp:HiddenField ID="hfparam" runat="server" />
            <asp:HiddenField ID="hfDefaultToTrdx" runat="server" Value="" />
            <telerik:RadButton ID="rbFile" runat="server" Style="display: none;">
            </telerik:RadButton>
            <asp:SqlDataSource ID="sdsFlexBenType" runat="server" ProviderName="System.Data.OracleClient"
                SelectCommand="SELECT
                                  fbt.flx_ben_id
                                , fbt.description
                                , fbt.flx_ben_type
                             FROM
                                   flex_benefit_types fbt
                             WHERE
                                   EXISTS
                                   (
                                    SELECT
                                        1
                                    FROM
                                        participant_contributions pc 
                                    WHERE
                                        pc.flx_ben_id =  fbt.flx_ben_id)                                        
                             ORDER BY
                                   fbt.flx_ben_type"></asp:SqlDataSource>
        </div>
    </form>
</body>
</html>
