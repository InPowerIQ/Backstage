<%@ Page Language="VB" AutoEventWireup="false" CodeFile="Claimpaiddetails.aspx.vb"
    Inherits="Flex_Claimpaiddetails" %>

<%@ Register Src="~/Tools/ucGroupForGrid.ascx" TagName="ucGroupForGrid" TagPrefix="uc" %>
<%@ Register Src="~/Tools/ucCbPlanSearch.ascx" TagName="ucPlanSearch" TagPrefix="uc" %>
<%@ Register Src="~/Tools/ucReportingLocation.ascx" TagName="ucReportingLocation"
    TagPrefix="uc" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="fmClamPaidDetails" runat="server">
        <telerik:RadScriptManager ID="rsmClaimPaiddetails" runat="server" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js"></asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js"></asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js"></asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpClaimPaiddetails" runat="server">
            <telerik:RadAjaxManager ID="ramClaimdetails" runat="server" ClientEvents-OnRequestStart="OnRequestStart">
                <AjaxSettings>
                    <telerik:AjaxSetting AjaxControlID="tblClaimpaidDetails">
                        <UpdatedControls>
                            <telerik:AjaxUpdatedControl ControlID="tblClaimpaidDetails" LoadingPanelID="ralpClaimPaiddetails" />
                        </UpdatedControls>
                    </telerik:AjaxSetting>
                </AjaxSettings>
            </telerik:RadAjaxManager>
        </telerik:RadAjaxLoadingPanel>
        <div>
            <telerik:RadScriptBlock ID="rsbRejectionReport" runat="server">
                <script type="text/javascript" language="javascript">

                    function pageLoad() {
                        $(document).ready(function () { $("input").attr("autocomplete", "off"); });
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

                    function Group_SelectedIndexChanged(sender, args) {
                        var rtbGroupName = $find("<%= rtbGroupName.ClientID %>");
                        if (sender.get_selectedItem() != null) {
                            rtbGroupName.set_value(sender.get_selectedItem().get_attributes().getAttribute("name"));
                        }
                        else {
                            rtbGroupName.set_value("");
                        }
                        document.getElementById("<%= ucPlanNum.ClientID  %>" + "_hfGrpID").value = sender.get_value();
                        document.getElementById("<%= ucReportingLocation.ClientID  %>" + "_hfGroupID").value = sender.get_value();
                        $find("<%= ucPlanNum.ClientID %>" + "_rcbPlans").clearSelection();
                        $find("<%= rtbDescription.ClientID %>").set_value("");
                        $find("<%= rcbEmployeeSSN.ClientID %>").clearSelection();
                        $find("<%= rtbEmployeeName.ClientID %>").set_value("");
                        $find("<%= rcbEmployeeSSN.ClientID %>").get_items().clear();
                        $find("<%= ucReportingLocation.ClientID %>" + "_rcbReportingLocation").clearSelection();
                        $find("<%= ucReportingLocation.ClientID %>" + "_rcbReportingLocation").set_value("");
                        $find("<%= ucReportingLocation.ClientID %>" + "_rcbReportingLocation").get_items().clear();
                        $find("<%= rtbFlxRepLoc.ClientID  %>").set_value("");
                    }

                    function Group_OnClientTextChange(sender, args) {
                        if (sender.get_value() == "") {
                            document.getElementById("<%= ucReportingLocation.ClientID  %>" + "_hfGroupID").value = sender.get_value();
                            $find("<%= ucPlanNum.ClientID %>" + "_rcbPlans").clearSelection();
                            $find("<%= rtbDescription.ClientID %>").set_value("");
                            $find("<%= rcbEmployeeSSN.ClientID %>").clearSelection();
                            $find("<%= rtbEmployeeName.ClientID %>").set_value("");
                            $find("<%= rcbEmployeeSSN.ClientID %>").get_items().clear();
                            $find("<%= ucReportingLocation.ClientID %>" + "_rcbReportingLocation").clearSelection();
                            $find("<%= ucReportingLocation.ClientID %>" + "_rcbReportingLocation").set_value("");
                            $find("<%= ucReportingLocation.ClientID %>" + "_rcbReportingLocation").get_items().clear();
                            $find("<%= rtbFlxRepLoc.ClientID  %>").set_value("");

                        }
                    }

                    function rcbPlans_OnClientTextChange(sender, args) {
                        var rcbPlans = $find("<%= ucPlanNum.ClientID %>" + "_rcbPlans");
                        var rtbPlans = $find("<%= rtbDescription.ClientID %>");
                        if (rcbPlans.get_value() == "") {
                            rtbPlans.set_value("");
                        }
                    }

                    function rcbPlans_OnClientDropDownClosed(sender, args) {
                        if (sender.get_value() == "") {
                            $find("<%= rtbDescription.ClientID %>").set_value("");
                            $find("<%= rcbEmployeeSSN.ClientID %>").clearSelection();
                            $find("<%= rtbEmployeeName.ClientID %>").set_value("");
                        }
                    }

                    function rcbPlans_OnClientSelectedIndexChanged(sender, args) {
                        var rtbPlans = $find("<%= rtbDescription.ClientID %>");
                        if (sender.get_selectedItem() != null) {
                            rtbPlans.set_value(sender.get_selectedItem().get_attributes().getAttribute("Descrip"));
                        }
                        else {
                            rtbPlans.set_value("");
                        }
                        var rcbEmployeeSSN = $find("<%= rcbEmployeeSSN.ClientID %>");
                        rcbEmployeeSSN.trackChanges();
                        rcbEmployeeSSN.get_items().clear();
                        rcbEmployeeSSN.commitChanges();
                        rcbEmployeeSSN.clearSelection();
                        $find("<%= rtbEmployeeName.ClientID %>").set_value("");

                    }

                    function rcbEmployeeSSN_OnClientDropDownClosed(sender, args) {
                        if (sender.get_value() == "") {
                            $find("<%= rtbEmployeeName.ClientID %>").set_value("");

                        }
                    }

                    function rcbEmployeeSSN_OnClientTextChange(sender, args) {
                        var rcbEmployeeSSN = $find("<%= rcbEmployeeSSN.ClientID %>");
                        var rtbEmployeeName = $find("<%= rtbEmployeeName.ClientID %>");
                        if (rcbEmployeeSSN.get_value() == "") {
                            rtbEmployeeName.set_value("");
                        }
                    }

                    function rcbEmployeeSSN_OnClientSelectedIndexChanged(sender, args) {
                        var rtbEmployeeName = $find("<%= rtbEmployeeName.ClientID %>");
                        if (sender.get_selectedItem() != null) {
                            var lblEmpName = sender.get_selectedItem().get_attributes().getAttribute("PTY_NAME");
                            rtbEmployeeName.set_value(lblEmpName);
                        }
                        else {
                            rtbEmployeeName.set_value("");
                        }
                    }

                    function rcbEmployeeSSN_OnClientItemsRequesting(sender, args) {
                        var rcbPlans = $find("<%= ucPlanNum.ClientID  %>" + "_rcbPlans");
                        sender.trackChanges();
                        args.get_context()["PLN_ID"] = rcbPlans.get_value();
                    }

                    function rcbEmployeeSSN_OnClientKeyPressing(sender, args) {
                        if (sender.get_highlightedItem() != null) {
                            if ((args.get_domEvent().keyCode == "9") || (args.get_domEvent().keyCode == "13")) {
                                sender.set_value(sender.get_highlightedItem().get_value());
                            }
                        }
                    }

                    function rcbEmployeeSSN_OnClientItemsRequested(sender, args) {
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
                        var rcbPlans = $find(sender.id.replace("cvPlanNum", "ucPlanNum_rcbPlans"));
                        if (rcbPlans.get_value() == "") {
                            args.IsValid = false;
                        }
                        else {
                            args.IsValid = true;
                        }

                    }

                    function Group_OnClientDropDownClosed(sender, args) {
                        if (sender.get_value() == "") {
                            $find("<%= rtbGroupName.ClientID %>").set_value("");
                            document.getElementById("<%=ucPlanNum.ClientID %>" + "_hfGrpID").value = "";
                            $find("<%= ucPlanNum.ClientID %>" + "_rcbPlans").clearSelection();
                            $find("<%= ucReportingLocation.ClientID %>" + "_rcbReportingLocation").clearSelection();
                            $find("<%= rtbFlxRepLoc.ClientID %>").set_value("");
                            $find("<%= rtbDescription.ClientID %>").set_value("");
                            $find("<%= rcbEmployeeSSN.ClientID %>").clearSelection();
                            $find("<%= rtbEmployeeName.ClientID %>").set_value("");
                            $find("<%= rdpClmDetClaimBetween.ClientID %>").set_selectedDate("");
                            $find("<%= rdpClmDetAnd.ClientID %>").set_selectedDate("");

                        }
                    }

                    function rcbReportingLocation_OnClientTextChange(sender, args) {
                        var rcbReportingLocation = $find("<%= ucReportingLocation.ClientID %>" + "_rcbReportingLocation");
                        var rtbFlxRepLoc = $find("<%= rtbFlxRepLoc.ClientID  %>");
                        if (rcbReportingLocation.get_text() == "")
                            rtbFlxRepLoc.set_value("");
                    }

                    function rcbReportingLocation_OnClientDropDownClosed(sender, args) {
                        if (sender.get_value() == "") {
                            $find("<%= rtbFlxRepLoc.ClientID %>").set_value("");

                        }
                    }

                    function rcbReportingLocation_OnClientSelectedIndexChanged(sender, args) {
                        var rtbFlxRepLoc = $find("<%= rtbFlxRepLoc.ClientID %>");
                        if (sender.get_selectedItem() != null) {
                            rtbFlxRepLoc.set_value(sender.get_selectedItem().get_attributes().getAttribute("description"));
                        }
                        else {
                            rtbFlxRepLoc.set_value("");
                        }
                    }

                    function OnRequestStart(sender, args) {
                        if ((args.get_eventTarget().indexOf("rbFile") >= 0))
                            args.set_enableAjax(false);
                        isAjax = true;

                    }

                    // Added by M.Ushanandhini on (11-14-2016)  To generate the Report -- Begin
                    function rbPrint_OnClientClicking(sender, args) {
                        if (!Page_ClientValidate("valClmPaidDet")) {
                            args.set_cancel(true);
                        }
                        else {
                            $find("<%=ralpClaimPaiddetails.ClientID%>").show("<%=tblClaimpaidDetails.ClientID%>");
                            var reportName = "FlexClaimPaidRpt";
                            var MaskSSn = document.getElementById("<%=cbMaSKSSN.ClientID %>").checked == true ? "Y" : "N";
                            var ParamList = "+P_GRP_ID=" + $find("<%=ucGroupForGrid.ClientID%>" + "_rcbGroup").get_value() + "+P_REP_LOC_ID=" + $find("<%=ucReportingLocation.ClientID%>" + "_rcbReportingLocation").get_value() + "+P_FROM_DATE=" + $find("<%=rdpClmDetClaimBetween.ClientID %>").get_selectedDate().format("MM-dd-yyyy") + "+P_TO_DATE=" + $find("<%=rdpClmDetAnd.ClientID %>").get_selectedDate().format("MM-dd-yyyy") + "+P_PLN_ID=" + $find("<%=ucPlanNum.ClientID%>" + "_rcbPlans").get_value() + "+P_PTY_ID=" + $find("<%=rcbEmployeeSSN.ClientID %>").get_value() + "+P_MASK_SSN=" + MaskSSn;
                            //Report Conversion
                            // If Show_Report_Button="Y" and Default_to_trdx ="Y(or)N"
                            // If NewTechnolgy and rdf radio buttons are created
                            if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                                var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                                var i;
                                for (i = 0; i < radioLength; i++) {
                                    if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                        if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                            PageMethods.RunClaimPaidDetailsReport(reportName, "pdf", ParamList, RunReportSuccess, RunReportFailure);
                                            break;
                                        }
                                        else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                            wsBackStage.GetReportFileName("flex_claim_paid_rpt", "PDF", ParamList, RunReportSuccess, RunReportFailure);
                                            break;
                                        }
                                    }
                                }
                            }
                            //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"
                            else {
                                if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                                    wsBackStage.GetReportFileName("flex_claim_paid_rpt", "PDF", ParamList, RunReportSuccess, RunReportFailure);
                                }
                                else {
                                    PageMethods.RunClaimPaidDetailsReport(reportName, "pdf", ParamList, RunReportSuccess, RunReportFailure);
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
                            alert(retval.split("|")[1]);
                        }
                        $find("<%= ralpClaimPaiddetails.ClientID %>").hide("<%= tblClaimpaidDetails.ClientID %>");
                    }

                    function RunReportFailure(retval) {
                        $find("<%= ralpClaimPaiddetails.ClientID %>").hide("<%= tblClaimpaidDetails.ClientID %>");
                        alert(retval.get_message());
                    }
                    // End 

                    // Added by P.Rajaganapathy on (25-jan-2018)  To generate the Report-EXCEL-- Begin
                    function rbExcel_OnClientClicking(sender, args) {
                        if (!Page_ClientValidate("valClmPaidDet")) {
                            args.set_cancel(true);
                        }
                        else {
                            $find("<%=ralpClaimPaiddetails.ClientID%>").show("<%=tblClaimpaidDetails.ClientID%>");
                            var MaskSSn = document.getElementById("<%=cbMaSKSSN.ClientID %>").checked == true ? "Y" : "N";
                            var ParamList = "+P_GRP_ID=" + $find("<%=ucGroupForGrid.ClientID%>" + "_rcbGroup").get_value() + "+P_REP_LOC_ID=" + $find("<%=ucReportingLocation.ClientID%>" + "_rcbReportingLocation").get_value() + "+P_FROM_DATE=" + $find("<%=rdpClmDetClaimBetween.ClientID %>").get_selectedDate().format("MM-dd-yyyy") + "+P_TO_DATE=" + $find("<%=rdpClmDetAnd.ClientID %>").get_selectedDate().format("MM-dd-yyyy") + "+P_PLN_ID=" + $find("<%=ucPlanNum.ClientID%>" + "_rcbPlans").get_value() + "+P_PTY_ID=" + $find("<%=rcbEmployeeSSN.ClientID %>").get_value() + "+P_MASK_SSN=" + MaskSSn;
                            var reportName = "FlexClaimPaidDetails_xls";
                            PageMethods.RunClaimPaidDetailsReport(reportName, "xlsx", ParamList, RunReportSuccess, RunReportFailure);
                        }
                    }
                    function getRadWindow() {
                        var oWindow = null;
                        if (Window.radWindow)
                            oWindow = window.radWindow;
                        else if (window.frameElement.radWindow)
                            oWindow = window.frameElement.radWindow;
                        return oWindow;
                    }
                // End 
                </script>
            </telerik:RadScriptBlock>
            <table id="tblClaimpaidDetails" runat="server">
                <tr>
                    <td>
                        <table>
                            <tr>
                                <td width="130px" align="left" valign="middle">
                                    <asp:Label ID="lblGrpNum" runat="server" Text="Group Number"></asp:Label>
                                </td>
                                <td width="180px" align="left" valign="middle">
                                    <uc:ucGroupForGrid ID="ucGroupForGrid" runat="server" />
                                </td>
                                <td valign="middle">
                                    <telerik:RadTextBox ID="rtbGroupName" runat="server" MaxLength="40" Width="300px"
                                        onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey"
                                        ReadOnly="true">
                                    </telerik:RadTextBox>
                                </td>
                            </tr>
                            <tr>
                                <td></td>
                                <td valign="middle">
                                    <asp:CustomValidator ID="cvGroup" runat="server" ControlToValidate="rtbGroupName"
                                        Font-Size="12px" Display="Dynamic" ForeColor="Red" ValidateEmptyText="true" ErrorMessage="Please select the Group"
                                        ValidationGroup="valClmPaidDet" ClientValidationFunction="cvGroup_ClientValidationFunction"></asp:CustomValidator>
                                </td>
                            </tr>
                            <tr>
                                <td width="130px" align="left" valign="middle">
                                    <asp:Label ID="lblLocation" runat="server" Text="Location"></asp:Label>
                                </td>
                                <td width="180px" align="left" valign="middle">
                                    <uc:ucReportingLocation ID="ucReportingLocation" runat="server" />
                                </td>
                                <td valign="middle">
                                    <telerik:RadTextBox ID="rtbFlxRepLoc" runat="server" Width="300px" MaxLength="60"
                                        onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey"
                                        ReadOnly="true">
                                    </telerik:RadTextBox>
                                </td>
                            </tr>
                            <tr>
                                <td width="130px" align="left" valign="middle">
                                    <asp:Label ID="lblPlnNum" runat="server" Text="Plan Number"></asp:Label>
                                </td>
                                <td width="180px" align="left" valign="middle">
                                    <uc:ucPlanSearch ID="ucPlanNum" runat="server" />
                                </td>
                                <td valign="middle">
                                    <telerik:RadTextBox ID="rtbDescription" runat="server" MaxLength="60" Width="300px"
                                        onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey"
                                        ReadOnly="true">
                                    </telerik:RadTextBox>
                                </td>
                            </tr>
                            <tr>
                                <td></td>
                                <td valign="middle">
                                    <asp:CustomValidator ID="cvPlanNum" runat="server" ControlToValidate="rtbDescription"
                                        Font-Size="12px" Display="Dynamic" ForeColor="Red" ValidateEmptyText="true" ErrorMessage="Please select the Plan"
                                        ValidationGroup="valClmPaidDet" ClientValidationFunction="cvPlanNum_ClientValidationFunction"></asp:CustomValidator>
                                </td>
                            </tr>
                            <tr>
                                <td width="130px" align="left" valign="middle">
                                    <asp:Label ID="lblEmpSSN" runat="server" Text="Employee SSN/Name"></asp:Label>
                                </td>
                                <td valign="middle">
                                    <telerik:RadComboBox ID="rcbEmployeeSSN" runat="server" AppendDataBoundItems="true"
                                        HighlightTemplatedItems="true" ChangeTextOnKeyBoardNavigation="true" AutoPostBack="false"
                                        MarkFirstMatch="true" OnClientTextChange="rcbEmployeeSSN_OnClientTextChange"
                                        OnClientKeyPressing="rcbEmployeeSSN_OnClientKeyPressing" Filter="StartsWith"
                                        OnClientDropDownClosed="rcbEmployeeSSN_OnClientDropDownClosed" DropDownWidth="550px"
                                        OnClientSelectedIndexChanged="rcbEmployeeSSN_OnClientSelectedIndexChanged" EnableLoadOnDemand="true"
                                        Width="150px" OnClientItemsRequesting="rcbEmployeeSSN_OnClientItemsRequesting"
                                        OnClientItemsRequested="rcbEmployeeSSN_OnClientItemsRequested" TabIndex="4">
                                        <HeaderTemplate>
                                            <table width="100%">
                                                <tr>
                                                    <td style="width: 100px;">
                                                        <asp:Label ID="lblFid_ssn" runat="server" Text="SSN"></asp:Label>
                                                    </td>
                                                    <td style="width: 100px;">
                                                        <asp:Label ID="lblName" runat="server" Text="Name"></asp:Label>
                                                    </td>
                                                    <td style="width: 100px;">
                                                        <asp:Label ID="lblFirstName" runat="server" Text="First Name"></asp:Label>
                                                    </td>
                                                </tr>
                                            </table>
                                        </HeaderTemplate>
                                        <ClientItemTemplate>                                    
                                    <table width="100%" >                                     
                                        <tr>
                                            <td style="width: 100px">
                                                #= Text #
                                            </td>
                                            <td style="width: 100px">
                                                #= Attributes.name #
                                            </td>
                                            <td style="width: 100px">
                                                #= Attributes.first_name #
                                            </td>                                           
                                        </tr>
                                    </table>
                                        </ClientItemTemplate>
                                        <WebServiceSettings Path="Claimpaiddetails.aspx" Method="getClaimpaidSSN">
                                        </WebServiceSettings>
                                    </telerik:RadComboBox>
                                </td>
                                <td valign="middle">
                                    <telerik:RadTextBox ID="rtbEmployeeName" MaxLength="40" runat="server" Width="300px"
                                        onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey"
                                        ReadOnly="true">
                                    </telerik:RadTextBox>
                                </td>
                            </tr>
                        </table>
                        <table>
                            <tr>
                                <td width="131px" align="left" valign="middle">
                                    <asp:Label ID="lblClmBet" runat="server" Text="Claims paid From date"></asp:Label>
                                </td>
                                <td width="180px" align="left" valign="middle">
                                    <telerik:RadDatePicker ID="rdpClmDetClaimBetween" runat="server" CssClass="rsAdvDatePicker"
                                        MinDate="1900-01-01" DateInput-DateFormat="MM-dd-yyyy" Calendar-ShowRowHeaders="false"
                                        Width="100px">
                                        <DateInput ID="diClmClaimBetween" runat="server" TabIndex="5" ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </DateInput>
                                    </telerik:RadDatePicker>
                                </td>
                                <td valign="middle" align="left">
                                    <asp:Label ID="lblClmDetAnd" runat="server" Text="To"></asp:Label>
                                </td>
                                <td width="180px" align="left" valign="middle">
                                    <telerik:RadDatePicker ID="rdpClmDetAnd" runat="server" CssClass="rsAdvDatePicker"
                                        MinDate="1900-01-01" DateInput-DateFormat="MM-dd-yyyy" Calendar-ShowRowHeaders="false"
                                        Width="100px">
                                        <DateInput ID="dirdpClmDetAnd" runat="server" TabIndex="6" ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </DateInput>
                                    </telerik:RadDatePicker>
                                </td>
                                <td valign="middle">
                                    <asp:CheckBox ID="cbMaSKSSN" runat="server" TabIndex="7" Text="Mask SSN?" />
                                </td>
                            </tr>
                            <tr>
                                <td></td>
                                <td valign="middle">
                                    <asp:RequiredFieldValidator ID="rfvClmDetClaimsBetween" runat="server" ControlToValidate="rdpClmDetClaimBetween"
                                        ValidationGroup="valClmPaidDet" InitialValue="" ErrorMessage="Please enter the From Date"
                                        ForeColor="Red" Display="Dynamic">
                                    </asp:RequiredFieldValidator>
                                </td>
                                <td></td>
                                <td valign="middle">
                                    <asp:RequiredFieldValidator ID="rfvToDate" runat="server" ControlToValidate="rdpClmDetAnd"
                                        ValidationGroup="valClmPaidDet" ErrorMessage="Please enter the To Date" ForeColor="Red"
                                        Display="Dynamic">
                                    </asp:RequiredFieldValidator>
                                    <asp:CompareValidator ID="cvClmDetAnd" runat="server" ControlToValidate="rdpClmDetAnd"
                                        ControlToCompare="rdpClmDetClaimBetween" Operator="GreaterThanEqual" ValidationGroup="valClmPaidDet"
                                        Type="Date" ForeColor="Red" ErrorMessage="Invalid date range" Display="Dynamic"></asp:CompareValidator>
                                </td>
                            </tr>
                        </table>
                        <table style="width: 620px">
                            <tr align="Center">
                                <td align="Right" height="30px">
                                    <telerik:RadButton ID="rbPrint" Width="90px" runat="server" ToolTip="Enter value for Print" AutoPostBack="false"
                                        Text="Print ( PDF )" TabIndex="8" ValidationGroup="valClmPaidDet" OnClientClicking="rbPrint_OnClientClicking">
                                    </telerik:RadButton>
                                </td>
                                <td align="Left" height="30px" valign="middle">
                                    <telerik:RadButton ID="rbExcel" runat="server" ToolTip="Enter value for Print" AutoPostBack="false"
                                        Text="Print ( Excel )" TabIndex="9" ValidationGroup="valClmPaidDet" OnClientClicking="rbExcel_OnClientClicking">
                                    </telerik:RadButton>
                                </td>
                            </tr>
                        </table>
                        <table>
                            <tr>
                                <td>
                                    <asp:HiddenField ID="hfGrpID" runat="server" />
                                    <asp:HiddenField ID="hfParam" runat="server" />
                                    <asp:HiddenField ID="hfDefaultToTrdx" runat="server" />
                                    <telerik:RadButton ID="rbFile" Style="display: none;" runat="server" />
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
