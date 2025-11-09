<%@ Page Language="VB" AutoEventWireup="false" CodeFile="ClaimDiagnosisReport.aspx.vb"
    Inherits="ReportsMenu_ClaimDiagnosisReport" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmClaimDiagnosisReport" runat="server">
        <telerik:RadAjaxLoadingPanel ID="ralpClaimDiagnosisReport" runat="server" BackgroundPosition="center"
            IsStricky="false" />
        <div>
            <telerik:RadScriptManager ID="rsmClaimDiagnosisReport" runat="server" AsyncPostBackTimeout="9000" EnablePageMethods="true">
                <Scripts>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js"></asp:ScriptReference>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js"></asp:ScriptReference>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js"></asp:ScriptReference>
                </Scripts>
            </telerik:RadScriptManager>
            <telerik:RadScriptBlock ID="rsbClaimDiagnosisReport" runat="server">
                <script type="text/javascript" language="javascript">

                    var alertFlag = "YES";

                    $(document).ready(function () { $("input").attr("autocomplete", "off"); });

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

                    function OnClientKeyPressing(sender, args) {
                        if (sender.get_highlightedItem() != null) {
                            if ((args.get_domEvent().keyCode == "9") || (args.get_domEvent().keyCode == "13")) {
                                sender.set_value(sender.get_highlightedItem().get_value());
                            }
                        }
                    }

                    function rcbFundingType_OnClientSelectedIndexChanged(sender, args) {
                        if (sender.get_selectedItem() != null) {
                            var rcbGroup = $find("<%= rcbGroup.ClientID %>");
                        rcbGroup.set_value("");
                        rcbGroup.clearSelection();
                        rcbGroup.get_items().clear();
                        $find("<%= rtbGroupName.ClientID %>").set_value("");
                        document.getElementById("<%= hfGroupNum.ClientID %>").value = "";
                        var rcbSSN = $find("<%= rcbSSN.ClientID %>");
                        rcbSSN.clearSelection();
                        rcbSSN.get_items().clear();
                        $find("<%= rtbFirstName.ClientID %>").set_value("");
                        $find("<%= rtbName.ClientID %>").set_value("");
                        document.getElementById("<%= hfSSN.ClientID %>").value = "";
                        }
                    }

                    function rcbFundingType_OnClientDropDownClosed(sender, args) {
                        if (sender.get_value() == "") {
                            sender.set_value("");
                            sender.set_text("");
                            var rcbGroup = $find("<%= rcbGroup.ClientID %>");
                        rcbGroup.set_value("");
                        rcbGroup.clearSelection();
                        rcbGroup.get_items().clear();
                        $find("<%= rtbGroupName.ClientID %>").set_value("");
                        document.getElementById("<%= hfGroupNum.ClientID %>").value = "";
                        var rcbSSN = $find("<%= rcbSSN.ClientID %>");
                        rcbSSN.clearSelection();
                        rcbSSN.get_items().clear();
                        $find("<%= rtbFirstName.ClientID %>").set_value("");
                        $find("<%= rtbName.ClientID %>").set_value("");
                        document.getElementById("<%= hfSSN.ClientID %>").value = "";
                        }
                    }

                    function rcbGroup_OnClientItemsRequesting(sender, args) {
                        sender.trackChanges();
                        args.get_context()["match"] = sender.get_text();
                        args.get_context()["pln_fnd_id"] = $find("<%= rcbFundingType.ClientID %>").get_value();
                    }

                    function rcbGroup_OnClientItemsRequested(sender, args) {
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

                    function rcbGroup_OnClientSelectedIndexChanged(sender, args) {
                        if (sender.get_selectedItem() != null) {
                            $find("<%= rtbGroupName.ClientID %>").set_value(sender.get_selectedItem().get_attributes().getAttribute("name"));
                        document.getElementById("<%= hfGroupNum.ClientID %>").value = sender.get_selectedItem().get_attributes().getAttribute("grp_num");
                        var rcbSSN = $find("<%= rcbSSN.ClientID %>");
                        rcbSSN.clearSelection();
                        rcbSSN.get_items().clear();
                        $find("<%= rtbFirstName.ClientID %>").set_value("");
                        $find("<%= rtbName.ClientID %>").set_value("");
                        document.getElementById("<%= hfSSN.ClientID %>").value = "";
                        }
                    }

                    function rcbGroup_OnClientDropDownClosed(sender, args) {
                        if (sender.get_value() == "") {
                            $find("<%= rtbGroupName.ClientID %>").set_value("");
                        document.getElementById("<%= hfGroupNum.ClientID %>").value = "";
                        var rcbSSN = $find("<%= rcbSSN.ClientID %>");
                        rcbSSN.clearSelection();
                        rcbSSN.get_items().clear();
                        $find("<%= rtbFirstName.ClientID %>").set_value("");
                        $find("<%= rtbName.ClientID %>").set_value("");
                        document.getElementById("<%= hfSSN.ClientID %>").value = "";
                        }
                    }

                    function rcbSSN_OnClientItemsRequesting(sender, args) {
                        sender.trackChanges();
                        args.get_context()["match"] = sender.get_text();
                        args.get_context()["grp_id"] = $find("<%= rcbGroup.ClientID %>").get_value();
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

                    function rcbSSN_OnClientSelectedIndexChanged(sender, args) {
                        if (sender.get_selectedItem() != null) {
                            $find("<%= rtbFirstName.ClientID %>").set_value(sender.get_selectedItem().get_attributes().getAttribute("first_name"));
                        $find("<%= rtbName.ClientID %>").set_value(sender.get_selectedItem().get_attributes().getAttribute("name"));
                        document.getElementById("<%= hfSSN.ClientID %>").value = sender.get_selectedItem().get_attributes().getAttribute("fid_ssn");
                        }
                    }

                    function rcbSSN_OnClientDropDownClosed(sender, args) {
                        if (sender.get_value() == "") {
                            $find("<%= rtbFirstName.ClientID %>").set_value("");
                        $find("<%= rtbName.ClientID %>").set_value("");
                        document.getElementById("<%= hfSSN.ClientID %>").value = "";
                        }
                    }

                    function rbPrint_OnClientClicking(sender, args) {
                        if (!Page_ClientValidate("valClaimDiagnosis")) {
                            args.set_cancel(true);
                        }

                        else if (document.getElementById("<%= cbShowUnpaidClaims.ClientID %>").checked == false) {
                        if ($find("<%= rdpPaidFromDate.ClientID %>").get_selectedDate() == null || $find("<%= rdpPaidToDate.ClientID %>").get_selectedDate() == null || ($find("<%= rdpPaidFromDate.ClientID %>").get_selectedDate() > $find("<%= rdpPaidToDate.ClientID %>").get_selectedDate())) {
                                alert("Please check Paid Date!");
                                args.set_cancel(true);
                            }
                        }
                    }

                    function rbPrint_OnClientClicked(sender, args) {
                        var planFundID = $find("<%=rcbFundingType.ClientID %>").get_text();
                    if (planFundID != "") {
                        $find("<%= ralpClaimDiagnosisReport.ClientID%>").show("<%= tblClaimDiagnosisReport.ClientID%>");
                        var groupID = $find("<%= rcbGroup.ClientID%>").get_value();
                        var groupNum = document.getElementById("<%= hfGroupNum.ClientID %>").value;
                        var rcbSSN = $find("<%= rcbSSN.ClientID %>").get_value();
                        var hfSSN = document.getElementById("<%= hfSSN.ClientID %>").value;
                        var thresHoldMin = $find("<%= rntbThresholdMin.ClientID %>").get_value();
                        var thresHoldMax = $find("<%= rntbThresholdMax.ClientID %>").get_value();
                        var planFundID = $find("<%=rcbFundingType.ClientID %>").get_value();
                        var hapPlansOnlyFlag = (document.getElementById("<%= cbHAPPlansOnly.ClientID%>").checked ? 'Y' : 'N');
                        var showUnpaidClaims = (document.getElementById("<%=cbShowUnpaidClaims.ClientID %>").checked ? 'Y' : 'N');
                        var onDiagnosis = (document.getElementById("<%= cbOnDiagnosis.ClientID %>").checked ? 'Y' : 'N');
                        var paidStartDate = ($find("<%= rdpPaidFromDate.ClientID %>").get_selectedDate() != null) ? $find("<%= rdpPaidFromDate.ClientID %>").get_selectedDate().format("dd-MMM-yyyy") : "";
                        var paidToDate = ($find("<%= rdpPaidToDate.ClientID %>").get_selectedDate() != null) ? $find("<%= rdpPaidToDate.ClientID %>").get_selectedDate().format("dd-MMM-yyyy") : "";
                        var dosStartDate = ($find("<%= rdpDOSFromDate.ClientID %>").get_selectedDate() != null) ? $find("<%= rdpDOSFromDate.ClientID %>").get_selectedDate().format("dd-MMM-yyyy") : "";
                        var dosToDate = ($find("<%= rdpDOSToDate.ClientID %>").get_selectedDate() != null) ? $find("<%= rdpDOSToDate.ClientID %>").get_selectedDate().format("dd-MMM-yyyy") : "";
                        var paramList = "+P_GRP_ID=" + groupID + "+P_GRP_NUM=" + groupNum + "+P_SSN=" + hfSSN + "+P_DOS_START_DATE=" + dosStartDate + "+P_DOS_END_DATE="
                            + dosToDate + "+P_PLN_FND_ID=" + planFundID + "+P_HAP_PLANS_ONLY_FLAG=" + hapPlansOnlyFlag;
                        var rdfparamList = paramList + "+P_PTY_ID=" + rcbSSN + "+P_PAID_START_DATE=" + paidStartDate + "+P_PAID_END_DATE=" + paidToDate + "+P_MIN_THRESHOLD_AMT="
                            + thresHoldMin + "+P_MAX_THRESHOLD_AMT=" + thresHoldMax;
                        var UwClmPaidDiagtrdxparamList = paramList + "+P_PAID_START_DATE=" + paidStartDate + "+P_PAID_END_DATE=" + paidToDate + "+P_MIN_THRESHOLD_AMT=" + thresHoldMin + "+P_MAX_THRESHOLD_AMT=" + thresHoldMax;
                        if (showUnpaidClaims == 'Y') {          // UwClmIncRpt.trdx
                            var UwClmInctrdxparamList = paramList + "+P_PTY_ID=" + rcbSSN;
                            // If Show_Report_Button="Y" and Default_to_trdx ="Y(or)N"
                            // If NewTechnolgy and rdf radio buttons are created
                            if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                                var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                                var i;
                                for (i = 0; i < radioLength; i++) {
                                    if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                        if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                            PageMethods.RunClaimDiagnosisReport("UwClmIncRpt", UwClmInctrdxparamList, RunReportSuccess, RunReportFailure);
                                            break;
                                        }
                                        else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                            wsBackStage.GetReportFileName("uw_clm_inc_rpt", "PDF", rdfparamList, RunReportSuccess, RunReportFailure);
                                            break;
                                        }
                                    }
                                }
                            }
                            //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"
                            else {
                                if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                                    wsBackStage.GetReportFileName("uw_clm_inc_rpt", "PDF", rdfparamList, RunReportSuccess, RunReportFailure);
                                }
                                else {
                                    PageMethods.RunClaimDiagnosisReport("UwClmIncRpt", UwClmInctrdxparamList, RunReportSuccess, RunReportFailure);
                                }
                            }
                        }

                        else if (onDiagnosis == 'Y') {          // UwClmPaidOnDiagnosis.trdx   
                            // If Show_Report_Button="Y" and Default_to_trdx ="Y(or)N"
                            // If NewTechnolgy and rdf radio buttons are created
                            if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                                var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                                var i;
                                for (i = 0; i < radioLength; i++) {
                                    if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                        if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                            PageMethods.RunClaimDiagnosisReport("UwClmPaidOnDiagnosis", UwClmPaidDiagtrdxparamList, RunReportSuccess, RunReportFailure);
                                            break;
                                        }
                                        else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                            wsBackStage.GetReportFileName("uw_clm_paid_on_diagnosis", "PDF", rdfparamList, RunReportSuccess, RunReportFailure);
                                            break;
                                        }
                                    }
                                }
                            }
                            //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"
                            else {
                                if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                                    wsBackStage.GetReportFileName("uw_clm_paid_on_diagnosis", "PDF", rdfparamList, RunReportSuccess, RunReportFailure);
                                }
                                else {
                                    PageMethods.RunClaimDiagnosisReport("UwClmPaidOnDiagnosis", UwClmPaidDiagtrdxparamList, RunReportSuccess, RunReportFailure);
                                }
                            }
                        }
                        else {      // UwClmPaidRpt.trdx 
                            // If Show_Report_Button="Y" and Default_to_trdx ="Y(or)N"
                            // If NewTechnolgy and rdf radio buttons are created
                            if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                                var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                                var i;
                                for (i = 0; i < radioLength; i++) {
                                    if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                        if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                            PageMethods.RunClaimDiagnosisReport("UwClmPaidRpt", UwClmPaidDiagtrdxparamList, RunReportSuccess, RunReportFailure);
                                            break;
                                        }
                                        else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                            wsBackStage.GetReportFileName("uw_clm_paid_rpt", "PDF", rdfparamList, RunReportSuccess, RunReportFailure);
                                            break;
                                        }
                                    }
                                }
                            }
                            //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"
                            else {
                                if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                                        wsBackStage.GetReportFileName("uw_clm_paid_rpt", "PDF", rdfparamList, RunReportSuccess, RunReportFailure);
                                    }
                                    else {
                                        PageMethods.RunClaimDiagnosisReport("UwClmPaidRpt", UwClmPaidDiagtrdxparamList, RunReportSuccess, RunReportFailure);
                                    }
                                }
                            }
                        }
                    }

                    function RunReportSuccess(retval) {

                        if (retval.split("|")[0] == "SUCCESS") {
                            document.getElementById("<%= hfParam.ClientID %>").value = retval.split("|")[1];
                        $find("<%=rbFile.ClientID %>").click();
                    }

                    else {
                        alert(retval.split("|")[1]);
                        return false;
                    }

                    $find('<%= ralpClaimDiagnosisReport.ClientID %>').hide('<%= tblClaimDiagnosisReport.ClientID %>');
                    }

                    function RunReportFailure(retval) {

                        $find('<%= ralpClaimDiagnosisReport.ClientID %>').hide('<%= tblClaimDiagnosisReport.ClientID %>');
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
            <table id="tblClaimDiagnosisReport" runat="server" style="table-layout: fixed">
                <tr>
                    <td>
                        <table>
                            <tr>
                                <td valign="top">
                                    <asp:Label ID="lblMandatoryParameters" runat="server" Text="Mandatory Parameters"></asp:Label>
                                </td>
                            </tr>
                            <tr>
                                <td valign="top" style="width: 130px; padding-left: 10px">
                                    <asp:Label ID="lblFundType" runat="server" Text="Funding Type"></asp:Label>
                                </td>
                                <td valign="top" style="width: 162px">
                                    <telerik:RadComboBox ID="rcbFundingType" runat="server" TabIndex="1" Width="150px"
                                        OnClientKeyPressing="OnClientKeyPressing" Filter="StartsWith" MarkFirstMatch="true"
                                        HighlightTemplatedItems="true" ChangeTextOnKeyBoardNavigation="true" EnableLoadOnDemand="true"
                                        AppendDataBoundItems="true" DataSourceID="sdsFundingType" DataTextField="pln_fnd_typ_code"
                                        DataValueField="pln_fnd_id" EmptyMessage="Select" OnClientDropDownClosed="rcbFundingType_OnClientDropDownClosed"
                                        OnClientSelectedIndexChanged="rcbFundingType_OnClientSelectedIndexChanged">
                                        <Items>
                                            <telerik:RadComboBoxItem runat="server" Text="Select" Value="" />
                                        </Items>
                                    </telerik:RadComboBox>
                                    <asp:Label ID="lblrfvFundType" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                    <asp:RequiredFieldValidator ID="rfvFundingType" runat="server" ControlToValidate="rcbFundingType"
                                        ForeColor="Red" Display="Dynamic" ErrorMessage="<br/>Please select Funding Type!"
                                        ValidationGroup="valClaimDiagnosis">
                                    </asp:RequiredFieldValidator>
                                    <asp:SqlDataSource ID="sdsFundingType" runat="server" ProviderName="System.Data.OracleClient"
                                        SelectCommand="SELECT
	                                                    pln_fnd_id
	                                                  , pln_fnd_typ_code
                                                   FROM
	                                                    plan_funding_types
                                                   ORDER BY
	                                                    pln_fnd_typ_code"></asp:SqlDataSource>
                                </td>
                                <td valign="top">
                                    <asp:CheckBox ID="cbHAPPlansOnly" runat="server" Text="HAP Plans Only?" TabIndex="2" />
                                </td>
                            </tr>
                        </table>
                    </td>
                </tr>
                <tr>
                    <td>
                        <table>
                            <tr>
                                <td valign="top">
                                    <asp:Label ID="lblOptional" runat="server" Text="Optional Parameters"></asp:Label>
                                </td>
                            </tr>
                            <tr>
                                <td style="width: 130px; vertical-align: top; padding-left: 10px">
                                    <asp:Label ID="lblPaidFromDate" runat="server" Text="Paid From Date"></asp:Label>
                                </td>
                                <td valign="top" style="width: 162px">
                                    <telerik:RadDatePicker ID="rdpPaidFromDate" runat="server" MinDate="01-01-1900" MaxDate="01-01-3000"
                                        Width="110px">
                                        <DateInput ID="diPaidFromDate" runat="server" TabIndex="3" DateFormat="MM-dd-yyyy"
                                            ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </DateInput>
                                    </telerik:RadDatePicker>
                                </td>
                                <td valign="top" style="width: 30px">
                                    <asp:Label ID="lblPaidToDate" runat="server" Text="To"></asp:Label>
                                </td>
                                <td valign="top">
                                    <telerik:RadDatePicker ID="rdpPaidToDate" runat="server" MinDate="01-01-1900" MaxDate="01-01-3000"
                                        Width="110px">
                                        <DateInput ID="diPaidToDate" runat="server" TabIndex="4" DateFormat="MM-dd-yyyy"
                                            ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </DateInput>
                                    </telerik:RadDatePicker>
                                    <asp:CompareValidator ID="cpPaidToDate" runat="server" ControlToCompare="rdpPaidFromDate"
                                        Operator="GreaterThanEqual" ControlToValidate="rdpPaidToDate" ForeColor="Red"
                                        ValidationGroup="valClaimDiagnosis" Display="Dynamic" ErrorMessage="<br/>Please check the Date Range"></asp:CompareValidator>
                                </td>
                            </tr>
                            <tr>
                                <td style="vertical-align: top; padding-left: 10px">
                                    <asp:Label ID="lblDOSFromDate" runat="server" Text="DOS From Date"></asp:Label>
                                </td>
                                <td valign="top">
                                    <telerik:RadDatePicker ID="rdpDOSFromDate" runat="server" MinDate="01-01-1900" MaxDate="01-01-3000"
                                        Width="110px">
                                        <DateInput ID="diDOSFromDate" runat="server" TabIndex="5" DateFormat="MM-dd-yyyy"
                                            ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </DateInput>
                                    </telerik:RadDatePicker>
                                </td>
                                <td valign="top">
                                    <asp:Label ID="lblDOSToDate" runat="server" Text="To"></asp:Label>
                                </td>
                                <td valign="top">
                                    <telerik:RadDatePicker ID="rdpDOSToDate" runat="server" MinDate="01-01-1900" MaxDate="01-01-3000"
                                        Width="110px">
                                        <DateInput ID="diDOSToDate" runat="server" TabIndex="6" DateFormat="MM-dd-yyyy" ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </DateInput>
                                    </telerik:RadDatePicker>
                                    <asp:CompareValidator ID="cvDOSDate" runat="server" ControlToCompare="rdpDOSFromDate"
                                        Operator="GreaterThanEqual" ControlToValidate="rdpDOSToDate" ForeColor="Red"
                                        ValidationGroup="valClaimDiagnosis" Display="Dynamic" ErrorMessage="<br/>Please check the Date Range"></asp:CompareValidator>
                                </td>
                            </tr>
                            <tr>
                                <td style="vertical-align: top; padding-left: 10px">
                                    <asp:Label ID="lblThresholdMin" runat="server" Text="Threshold Min"></asp:Label>
                                </td>
                                <td valign="top">
                                    <telerik:RadNumericTextBox ID="rntbThresholdMin" runat="server" TabIndex="7" ClientEvents-OnKeyPress="RestrictEnterKey"
                                        Width="130px" MaxLength="10" NumberFormat-DecimalDigits="2" Style="text-align: right;">
                                    </telerik:RadNumericTextBox>
                                </td>
                                <td valign="top">
                                    <asp:Label ID="lblThresholdMax" runat="server" Text="Max"></asp:Label>
                                </td>
                                <td valign="top">
                                    <telerik:RadNumericTextBox ID="rntbThresholdMax" runat="server" TabIndex="8" ClientEvents-OnKeyPress="RestrictEnterKey"
                                        Width="130px" MaxLength="10" NumberFormat-DecimalDigits="2" Style="text-align: right;">
                                    </telerik:RadNumericTextBox>
                                </td>
                            </tr>
                            <tr>
                                <td style="width: 130px"></td>
                                <td>
                                    <asp:CheckBox ID="cbOnDiagnosis" runat="server" Text="On Diagnosis ?" TabIndex="9" />
                                </td>
                            </tr>
                        </table>
                    </td>
                </tr>
                <tr>
                    <td>
                        <table>
                            <tr>
                                <td style="width: 130px; padding-left: 10px" valign="top">
                                    <asp:Label ID="lblGroup" runat="server" Text="Group"></asp:Label>
                                </td>
                                <td style="width: 162px; vertical-align: top">
                                    <telerik:RadComboBox ID="rcbGroup" runat="server" AppendDataBoundItems="true" DropDownWidth="450px"
                                        MarkFirstMatch="true" Filter="StartsWith" EmptyMessage="" EnableLoadOnDemand="true"
                                        Width="150px" HighlightTemplatedItems="true" TabIndex="10" OnClientKeyPressing="OnClientKeyPressing"
                                        OnClientItemsRequesting="rcbGroup_OnClientItemsRequesting" OnClientItemsRequested="rcbGroup_OnClientItemsRequested"
                                        OnClientDropDownClosed="rcbGroup_OnClientDropDownClosed" OnClientSelectedIndexChanged="rcbGroup_OnClientSelectedIndexChanged">
                                        <HeaderTemplate>
                                            <table>
                                                <tr>
                                                    <td align="left" valign="top" style="width: 120px">
                                                        <asp:Label ID="lblHdrGroupNum" runat="server" Text="Group Num"></asp:Label>
                                                    </td>
                                                    <td align="left" valign="top">
                                                        <asp:Label ID="lblHdrName" runat="server" Text="Name"></asp:Label>
                                                    </td>
                                                </tr>
                                            </table>
                                        </HeaderTemplate>
                                        <ClientItemTemplate>
                                        <table>
                                            <tr>
                                                <td align="left" valign="top" style="width: 120px">
                                                    #= Text #
                                                </td>                                                
                                                <td align="left" valign="top">
                                                    #= Attributes.name #
                                                </td>
                                            </tr>
                                        </table>
                                        </ClientItemTemplate>
                                        <WebServiceSettings Path="ClaimDiagnosisReport.aspx" Method="GetGroups">
                                        </WebServiceSettings>
                                    </telerik:RadComboBox>
                                </td>
                                <td valign="top">
                                    <telerik:RadTextBox ID="rtbGroupName" runat="server" Width="314px" ReadOnly="true"
                                        ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                    </telerik:RadTextBox>
                                </td>
                            </tr>
                        </table>
                    </td>
                </tr>
                <tr>
                    <td>
                        <table>
                            <tr>
                                <td style="width: 130px; vertical-align: top; padding-left: 10px">
                                    <asp:Label ID="lblSSN" runat="server" Text="SSN"></asp:Label>
                                </td>
                                <td style="width: 162px; vertical-align: top">
                                    <telerik:RadComboBox ID="rcbSSN" runat="server" AppendDataBoundItems="true" DropDownWidth="600px"
                                        Width="150px" MarkFirstMatch="true" Filter="StartsWith" EmptyMessage="" EnableLoadOnDemand="true"
                                        HighlightTemplatedItems="true" TabIndex="11" OnClientKeyPressing="OnClientKeyPressing"
                                        OnClientItemsRequesting="rcbSSN_OnClientItemsRequesting" OnClientItemsRequested="rcbSSN_OnClientItemsRequested"
                                        OnClientSelectedIndexChanged="rcbSSN_OnClientSelectedIndexChanged" OnClientDropDownClosed="rcbSSN_OnClientDropDownClosed">
                                        <HeaderTemplate>
                                            <table>
                                                <tr>
                                                    <td align="left" valign="top" style="width: 150px">
                                                        <asp:Label ID="lblHdrSSN" runat="server" Text="SSN"></asp:Label>
                                                    </td>
                                                    <td align="left" valign="top" style="width: 250px">
                                                        <asp:Label ID="lblHdrFirstName" runat="server" Text="First Name"></asp:Label>
                                                    </td>
                                                    <td align="left" valign="top">
                                                        <asp:Label ID="lblHdrName" runat="server" Text="Name"></asp:Label>
                                                    </td>
                                                </tr>
                                            </table>
                                        </HeaderTemplate>
                                        <ClientItemTemplate>
                                        <table>
                                            <tr>
                                                <td align="left" valign="top" style="width: 150px">
                                                    #= Text #
                                                </td>
                                                <td align="left" valign="top" style="width: 250px">
                                                    #= Attributes.first_name #
                                                </td>                                                
                                                <td align="left" valign="top">
                                                    #= Attributes.name #
                                                </td>
                                            </tr>
                                        </table>
                                        </ClientItemTemplate>
                                        <WebServiceSettings Path="ClaimDiagnosisReport.aspx" Method="GetSSN">
                                        </WebServiceSettings>
                                    </telerik:RadComboBox>
                                </td>
                                <td valign="top" style="width: 160px">
                                    <telerik:RadTextBox ID="rtbFirstName" runat="server" Width="150px" ReadOnly="true"
                                        ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                    </telerik:RadTextBox>
                                </td>
                                <td valign="top">
                                    <telerik:RadTextBox ID="rtbName" runat="server" Width="150px" ReadOnly="true" ClientEvents-OnKeyPress="RestrictEnterKey"
                                        onkeydown="PreventBackSpaceTemp(this, event);">
                                    </telerik:RadTextBox>
                                </td>
                            </tr>
                        </table>
                    </td>
                </tr>
                <tr>
                    <td>
                        <table>
                            <tr>
                                <td style="vertical-align: top; width: 268px; padding-left: 8px">
                                    <asp:CheckBox ID="cbShowUnpaidClaims" runat="server" Text="Show Unpaid Claims?" TabIndex="12" />
                                </td>
                                <td>
                                    <telerik:RadButton ID="rbPrint" runat="server" Text="Print" TabIndex="13" Font-Bold="true"
                                        OnClientClicking="rbPrint_OnClientClicking" ValidationGroup="valClaimDiagnosis"
                                        OnClientClicked="rbPrint_OnClientClicked" ToolTip="Enter value for Print">
                                    </telerik:RadButton>
                                </td>
                                <td>
                                    <asp:HiddenField ID="hfGroupNum" runat="server" />
                                    <asp:HiddenField ID="hfSSN" runat="server" />
                                </td>
                            </tr>
                        </table>
                    </td>
                </tr>
            </table>
            <asp:HiddenField ID="hfParam" runat="server" />
            <asp:HiddenField ID="hfDefaultToTrdx" runat="server" />
            <telerik:RadButton ID="rbFile" runat="server" Style="display: none;" />
        </div>
    </form>
</body>
</html>
