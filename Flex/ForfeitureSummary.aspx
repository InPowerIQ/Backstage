<%@ Page Language="VB" AutoEventWireup="false" CodeFile="ForfeitureSummary.aspx.vb"
    Inherits="Flex_ForfeitureSummary" %>

<%@ Register Src="~/Tools/ucGroupForGrid.ascx" TagName="ucGroupForGrid" TagPrefix="UC" %>
<%@ Register Src="~/Tools/ucCbPlanSearch.ascx" TagName="ucCbPlanSearch" TagPrefix="UC" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="fmForfeiture" runat="server">
        <telerik:RadScriptManager ID="rsmForfeitureSummary" runat="server" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js"></asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js"></asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js"></asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpForfeitureSummary" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="ramForfeitureSummary" runat="server">
        </telerik:RadAjaxManager>
        <div>
            <telerik:RadScriptBlock ID="rsbForfeitureSummary" runat="server">
                <script language="javascript" type="text/javascript">
                    // var valcount = "Y";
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
                        }
                        else {
                            rtbName.set_value("");
                        }

                        document.getElementById("<%= ucCbPlanSearch.ClientID  %>" + "_hfGrpID").value = sender.get_value();

                        $find("<%= ucCbPlanSearch.ClientID %>" + "_rcbPlans").clearSelection();
                        $find("<%= ucCbPlanSearch.ClientID %>" + "_rcbPlans").get_items().clear();
                        $find("<%= rtbPlans.ClientID %>").set_value("");

                        $find("<%= rcbBenefit.ClientID %>").clearSelection();
                        $find("<%= rtbBenefit.ClientID %>").set_value("");

                        $find("<%= rcbSSN.ClientID %>").clearSelection();
                        $find("<%= rcbSSN.ClientID %>").get_items().clear();
                        $find("<%= rtbSSN.ClientID %>").set_value("");
                    }

                    function rcbGroup_OnClientTextChange(sender, args) {
                        var rcbGroup = $find("<%= ucGroupForGrid.ClientID %>" + "_rcbGroup");

                        if (rcbGroup.get_text() == "") {
                            $find("<%= rtbName.ClientID %>").set_value("");
                            document.getElementById("<%= ucCbPlanSearch.ClientID  %>" + "_hfGrpID").value = "";
                            $find("<%= ucCbPlanSearch.ClientID %>" + "_rcbPlans").clearSelection();
                            $find("<%= ucCbPlanSearch.ClientID %>" + "_rcbPlans").get_items().clear();
                            $find("<%= rtbPlans.ClientID %>").set_value("");

                            $find("<%= rcbBenefit.ClientID %>").clearSelection();
                            $find("<%= rtbBenefit.ClientID %>").set_value("");

                            $find("<%= rcbSSN.ClientID %>").clearSelection();
                            $find("<%= rcbSSN.ClientID %>").get_items().clear();
                            $find("<%= rtbSSN.ClientID %>").set_value("");
                        }
                    }


                    function rcbBenefit_OnClientSelectedIndexChanged(sender, args) {
                        if (args.get_item() != null) {
                            var lblDesc = args.get_item().get_element().getElementsByTagName("span")[2].innerHTML;
                            $find(sender.get_id().replace("rcbBenefit", "rtbBenefit")).set_value(lblDesc.replace("<em>", "").replace("</em>", ""));
                        }
                    }

                    function rcbBenefit_OnClientTextChange(sender, args) {
                        var rtbBenefit = $find("<%= rtbBenefit.ClientID %>");

                        if (sender.get_text() == "") {
                            sender.clearSelection();
                            sender.set_value("");
                            rtbBenefit.set_value("");
                        }
                    }

                    function rcbBenefit_DropDownClosed(sender, args) {
                        if (sender.get_text() == "") {
                            $find("<%= rtbBenefit.ClientID %>").set_value("");
                            sender.set_value("");
                            sender.clearSelection();
                        }
                    }

                    function rcbPlans_OnClientTextChange(sender, args) {
                        var rcbPlans = $find("<%= ucCbPlanSearch.ClientID %>" + "_rcbPlans");

                        if (rcbPlans.get_text() == "") {
                            $find("<%= rtbPlans.ClientID %>").set_value("");
                            $find("<%= rcbBenefit.ClientID %>").clearSelection();
                            $find("<%= rtbBenefit.ClientID %>").set_value("");

                            $find("<%= rdpFromDate.ClientID %>").set_selectedDate("");
                            $find("<%= rdpToDate.ClientID %>").set_selectedDate("");

                            $find("<%= rcbSSN.ClientID %>").clearSelection();
                            $find("<%= rtbSSN.ClientID %>").set_value("");
                        }
                    }

                    function rcbPlans_OnClientSelectedIndexChanged(sender, args) {
                        var rcbPlans = sender.get_id();
                        var rtbPlans = $find("<%= rtbPlans.ClientID %>");
                        if (sender.get_selectedItem() != null) {
                            rtbPlans.set_value(sender.get_selectedItem().get_attributes().getAttribute("Descrip"));
                            $find("<%= rdpFromDate.ClientID %>").get_dateInput().set_value(args.get_item().get_attributes().getAttribute("EffDate"));
                            $find("<%= rdpToDate.ClientID %>").get_dateInput().set_value(args.get_item().get_attributes().getAttribute("TermDate"));
                        }
                        else {
                            rtbPlans.set_value("");
                            $find("<%= rdpFromDate.ClientID %>").set_selectedDate("");
                            $find("<%= rdpToDate.ClientID %>").set_selectedDate("");
                        }

                        $find("<%= rcbBenefit.ClientID %>").clearSelection();
                        $find("<%= rtbBenefit.ClientID %>").set_value("");

                        var rcbSSN = $find("<%= rcbSSN.ClientID %>");
                        rcbSSN.trackChanges();
                        rcbSSN.get_items().clear();
                        rcbSSN.commitChanges();
                        rcbSSN.clearSelection();
                        $find("<%= rtbSSN.ClientID %>").set_value("");
                    }

                    function OnClientKeyPressing(sender, args) {
                        if (sender.get_highlightedItem() != null) {
                            if ((args.get_domEvent().keyCode == "9") || (args.get_domEvent().keyCode == "13")) {
                                sender.set_value(sender.get_highlightedItem().get_value());
                            }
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

                    function rcbSSN_OnClientItemsRequesting(sender, args) {
                        var rcbPlans = $find("<%= ucCbPlanSearch.ClientID %>" + "_rcbPlans");
                        args.get_context()["PLN_ID"] = rcbPlans.get_value();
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
                                        alert(sender.get_items().getItem(0).get_attributes().getAttribute("ErrMsg"));
                                        sender.get_items().clear();
                                        return false;
                                    }
                                }
                            }
                        }
                    }

                    function rcbSSN_OnClientDropDownClosed(sender, args) {
                        if (sender.get_text() == "") {
                            $find("<%= rtbSSN.ClientID %>").set_value("");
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

                    function rcbSSN_OnClientTextChange(sender, args) {
                        var rcbSSN = $find("<%= rcbSSN.ClientID %>");
                        var rtbSSN = $find("<%= rtbSSN.ClientID %>");

                        if (rcbSSN.get_text() == "") {
                            rtbSSN.set_value("");
                        }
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

                    function rbPrint_OnClientClicking(sender, args) {
                        if (!Page_ClientValidate("vgForfeitureSummary")) {
                            args.set_cancel(true);
                        }
                        else {
                            var pln_id = $find("<%= ucCbPlanSearch.ClientID %>" + "_rcbPlans").get_value();
                            var flx_ben_id = $find("<%= rcbBenefit.ClientID %>").get_value();
                            if (flx_ben_id != "") {
                                args.set_cancel(true);
                                PageMethods.GetFlexBenCount(pln_id, flx_ben_id, GetFlexBenCountSuccess, GetFlexBenCountFailure);
                            }
                            else {
                                CallReport()
                            }
                        }
                    }

                    function GetFlexBenCountSuccess(result) {
                        if (result.split("|")[0] == "SUCCESS") {
                            if (result.split("|")[1] == 0) {
                                alert("This Flex Benefit not associated with this plan. Please select the correct Flex benefit type.");
                            }
                            else {
                                CallReport()
                            }
                        }
                        else {
                            alert(result.split("|")[1]);
                            return false;
                        }
                    }

                    function GetFlexBenCountFailure(result) {
                        alert(result.get_message());
                    }

                    //Added by R.Surendar on (11-10-2016) To generate the Report.

                    function CallReport() {
                        var Groups = $find("<%= ucGroupForGrid.ClientID %>" + "_rcbGroup").get_value();
                        var pln_id = $find("<%= ucCbPlanSearch.ClientID %>" + "_rcbPlans").get_value();
                        var flx_ben_id = $find("<%= rcbBenefit.ClientID %>").get_value();
                        var rdpFromDate = $find("<%= rdpFromDate.ClientID %>").get_selectedDate();
                        var rdpToDate = $find("<%= rdpToDate.ClientID %>").get_selectedDate();
                        var SSN = $find("<%= rcbSSN.ClientID%>").get_value();
                        var MaskSSN = document.getElementById("<%= cbMaskSSN.ClientId %>").checked == true ? "Y" : "N";
                        $find("<%= ralpForfeitureSummary.ClientID %>").show("<%= tblForfeitureSummary.ClientID %>");
                        var Param = "+P_FLX_BEN_ID=" + flx_ben_id + "+P_GRP_ID=" + Groups + "+P_MASK_SSN=" + MaskSSN + "+P_PLN_END_DATE=" + rdpToDate.format("dd-MMM-yyyy") + "+P_PLN_ID=" + pln_id + "+P_PLN_START_DATE=" + rdpFromDate.format("dd-MMM-yyyy") + "+P_PTY_ID=" + SSN;
                        // If Show_Report_Button="Y" and Default_to_trdx ="Y(or)N"
                        // If NewTechnology and rdf radio buttons are created
                        if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                            var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                            var i;
                            for (i = 0; i < radioLength; i++) {
                                if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                    if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                        PageMethods.RunFlxForfeitureRpt01Report(Param, RunReportSuccess, RunReportFailure);
                                        break;
                                    }
                                    else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                        wsBackStage.GetReportFileName("flx_forfeiture_rpt_01", "PDF", Param, RunReportSuccess, RunReportFailure);
                                        break;
                                    }
                                }
                            }
                        }
                        //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"
                        else {
                            if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                                wsBackStage.GetReportFileName("flx_forfeiture_rpt_01", "PDF", Param, RunReportSuccess, RunReportFailure);
                            }
                            else {
                                PageMethods.RunFlxForfeitureRpt01Report(Param, RunReportSuccess, RunReportFailure);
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
                        $find("<%= ralpForfeitureSummary.ClientID %>").hide("<%= tblForfeitureSummary.ClientID %>");
                    }

                    function RunReportFailure(returnMsg) {
                        $find("<%= ralpForfeitureSummary.ClientID %>").hide("<%= tblForfeitureSummary.ClientID %>");
                        alert(returnMsg.get_message());
                    }

                    function RestrictEnterKey(sender, args) {
                        if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13)) {
                            args.set_cancel(true);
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
            <table id="tblForfeitureSummary" runat="server">
                <tr>
                    <td>
                        <table cellspacing="2" runat="server" >
                            <tr >
                                <td style="width: 80px" valign="middle">
                                    <asp:Label ID="lblGroup" runat="server" Text="Group"></asp:Label>
                                </td>
                                <td style="width: 160px" valign="middle">
                                    <UC:ucGroupForGrid ID="ucGroupForGrid" runat="server" />
                                </td>
                                <td valign="middle">
                                    <asp:Label ID="rfvlblGroup" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                </td>
                                <td valign="middle">
                                    <telerik:RadTextBox ID="rtbName" runat="server" Width="320px" ReadOnly="True" onkeydown="PreventBackSpaceTemp(this, event);"
                                        ClientEvents-OnKeyPress="RestrictEnterKey">
                                    </telerik:RadTextBox>
                                </td>
                            </tr>
                            <tr>
                                <td></td>
                                <td style="width: 160px" valign="middle">
                                    <asp:CustomValidator ID="cvGroup" runat="server" ControlToValidate="rtbName" Font-Size="12px"
                                        Display="Dynamic" ForeColor="Red" ValidateEmptyText="true" ErrorMessage="Please select the Group"
                                        ValidationGroup="vgForfeitureSummary" ClientValidationFunction="cvGroup_ClientValidationFunction"></asp:CustomValidator>
                                </td>
                            </tr>
                            <tr >
                                <td valign="middle">
                                    <asp:Label ID="lblPln" runat="server" Text="Plan"></asp:Label>
                                </td>
                                <td valign="middle">
                                    <UC:ucCbPlanSearch ID="ucCbPlanSearch" runat="server" />                                    
                                </td>
                                <td valign="middle">
                                    <asp:Label ID="rfvlblPln" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                </td>
                                <td valign="middle">
                                    <telerik:RadTextBox ID="rtbPlans" runat="server" Width="320px" ReadOnly="True" onkeydown="PreventBackSpaceTemp(this, event);"
                                        ClientEvents-OnKeyPress="RestrictEnterKey">
                                    </telerik:RadTextBox>
                                </td>
                            </tr>
                            <tr>
                                <td></td>
                                <td valign="middle">
                                    <asp:CustomValidator ID="cvPlanNum" runat="server" ControlToValidate="rtbPlans" Font-Size="12px"
                                        Display="Dynamic" ForeColor="Red" ValidateEmptyText="true" ErrorMessage="Please select the Plan"
                                        ValidationGroup="vgForfeitureSummary" ClientValidationFunction="cvPlanNum_ClientValidationFunction"></asp:CustomValidator>
                                </td>
                            </tr>
                            <tr>
                                <td valign="middle">
                                    <asp:Label ID="lblBen" runat="server" Text="Benefit"></asp:Label>
                                </td>
                                <td valign="middle">
                                    <telerik:RadComboBox ID="rcbBenefit" runat="server" TabIndex="4" MarkFirstMatch="true"
                                        HighlightTemplatedItems="true" OnClientKeyPressing="OnClientKeyPressing" OnClientDropDownClosed="rcbBenefit_DropDownClosed"
                                        Filter="StartsWith" OnClientTextChange="rcbBenefit_OnClientTextChange" DropDownWidth="600px"
                                        Width="150px" AllowCustomText="true" AppendDataBoundItems="true" DataSourceID="sdsFlexBenType"
                                        DataTextField="flx_ben_type" DataValueField="flx_ben_id" OnClientSelectedIndexChanged="rcbBenefit_OnClientSelectedIndexChanged">
                                        <HeaderTemplate>
                                            <table width="100%" style="table-layout: fixed">
                                                <tr>
                                                    <td align="left" style="white-space: nowrap">
                                                        <asp:Label ID="lblHdrType" runat="server" Text="Flex Ben Type"></asp:Label>
                                                    </td>
                                                    <td align="left" style="white-space: nowrap">
                                                        <asp:Label ID="lblHdrId" runat="server" Text="Flex Ben ID"></asp:Label>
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
                                <td></td>
                                <td valign="middle">
                                    <telerik:RadTextBox ID="rtbBenefit" runat="server" Width="320px" ReadOnly="True"
                                        onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                                    </telerik:RadTextBox>
                                </td>
                            </tr>
                            <tr style="height:30px" >
                                <td valign="middle">
                                    <asp:Label ID="lblSSN" runat="server" Text="SSN"></asp:Label>
                                </td>
                                <td valign="middle">
                                    <telerik:RadComboBox ID="rcbSSN" runat="server" Width="150px" DropDownWidth="700px"
                                        OnClientItemsRequesting="rcbSSN_OnClientItemsRequesting" MarkFirstMatch="true"
                                        TabIndex="4" OnClientDropDownClosed="rcbSSN_OnClientDropDownClosed" OnClientKeyPressing="OnClientKeyPressing"
                                        OnClientSelectedIndexChanged="rcbSSN_OnClientSelectedIndexChanged" Filter="StartsWith"
                                        ChangeTextOnKeyBoardNavigation="true" OnClientItemsRequested="rcbSSN_OnClientItemsRequested"
                                        HighlightTemplatedItems="true" EnableLoadOnDemand="true" AutoPostBack="false"
                                        AppendDataBoundItems="true">
                                        <WebServiceSettings Path="ForfeitureSummary.aspx" Method="GetFlexParties">
                                        </WebServiceSettings>
                                        <HeaderTemplate>
                                            <table style="table-layout: fixed">
                                                <tr>
                                                    <td align="left" style="width: 100px; min-width: 100px; max-width: 100px;">
                                                        <asp:Label ID="lblSSN" runat="server" Text="SSN"></asp:Label>
                                                    </td>
                                                    <td align="left" style="width: 100px; min-width: 100px; max-width: 100px;">
                                                        <asp:Label ID="lblPtyId" runat="server" Text="Pty ID"></asp:Label>
                                                    </td>
                                                    <td align="left" style="width: 150px; min-width: 150px; max-width: 150px;">
                                                        <asp:Label ID="lblFirstName" runat="server" Text="First Name"></asp:Label>
                                                    </td>
                                                    <td align="left" style="width: 150px; min-width: 150px; max-width: 150px;">
                                                        <asp:Label ID="lblName" runat="server" Text="Name"></asp:Label>
                                                    </td>
                                                </tr>
                                            </table>
                                        </HeaderTemplate>
                                        <ClientItemTemplate>
                            <table style="table-layout: fixed">
                                <tr>
                                    <td align="left" style="width: 100px; min-width: 100px; max-width: 100px;">
                                         #= Text #
                                    </td>
                                    <td align="left" style="width: 100px; min-width: 100px; max-width: 100px;">
                                         #= Value #
                                    </td>
                                    <td align="left" style="width: 150px; min-width: 150px; max-width: 150px;">
                                        #= Attributes.first_name #
                                    </td>
                                    <td align="left" style="width: 150px; min-width: 150px; max-width: 150px;">
                                        #= Attributes.name #
                                    </td>
                                 </tr>
                          </table>
                                        </ClientItemTemplate>
                                    </telerik:RadComboBox>
                                </td>
                                <td align="center" style="white-space: nowrap" valign="middle">
                                    <asp:Label ID="lblName" runat="server" Text="Name"></asp:Label>
                                </td>
                                <td valign="middle">
                                    <telerik:RadTextBox ID="rtbSSN" runat="server" Width="320px" ReadOnly="True" onkeydown="PreventBackSpaceTemp(this, event);"
                                        ClientEvents-OnKeyPress="RestrictEnterKey">
                                    </telerik:RadTextBox>
                                </td>
                            </tr>
                        </table>
                        <table style="table-layout: fixed">
                            <tr valign="middle">
                                <td style="width: 240px">
                                    <asp:CheckBox ID="cbMaskSSN" runat="server" Text="Mask SSN?" TabIndex="8" />
                                </td>
                                <td>
                                    <telerik:RadButton ID="rbPrint" runat="server" Text="Print" TabIndex="9" OnClientClicking="rbPrint_OnClientClicking"
                                        ValidationGroup="vgForfeitureSummary" ToolTip="Enter value for Print">
                                    </telerik:RadButton>
                                </td>
                            </tr>
                        </table>
                        <table style="table-layout: fixed">
                            <tr valign="top">
                                <td style="width: 18%; display: none">
                                    <telerik:RadDatePicker ID="rdpFromDate" runat="server" MaxDate="01-01-3000" MinDate="01-01-1800"
                                        Culture="en-US" Width="100px">
                                        <DateInput ID="diFromDate" runat="server" TabIndex="6" ClientEvents-OnKeyPress="RestrictEnterKey"
                                            onkeydown="PreventBackSpaceTemp(this, event);">
                                        </DateInput>
                                    </telerik:RadDatePicker>
                                </td>
                                <td style="width: 18%; display: none">
                                    <telerik:RadDatePicker ID="rdpToDate" runat="server" MaxDate="01-01-3000" MinDate="01-01-1800"
                                        Culture="en-US" Width="100px">
                                        <DateInput ID="diToDate" runat="server" TabIndex="7" ClientEvents-OnKeyPress="RestrictEnterKey"
                                            onkeydown="PreventBackSpaceTemp(this, event);">
                                        </DateInput>
                                    </telerik:RadDatePicker>
                                </td>
                            </tr>
                        </table>
                        <table>
                            <tr>
                                <td>
                                    <asp:HiddenField ID="hfParam" runat="server" />
                                    <asp:HiddenField ID="hfDefaultToTrdx" runat="server" Value="" />
                                    <telerik:RadButton ID="rbFile" runat="server" Style="display: none;">
                                    </telerik:RadButton>
                                </td>
                            </tr>
                        </table>
                    </td>
                </tr>
            </table>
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
