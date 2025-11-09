<%@ Page Language="VB" AutoEventWireup="false" CodeFile="PayrollAuditReportsCorp.aspx.vb"
    Inherits="Payroll_PayrollAuditReportsCorp" %>

<%@ Register Src="~/Tools/Payroll/ucCbPayrollLegalGroups.ascx" TagName="ucCbPayrollLegalGroups"
    TagPrefix="UC" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="fmAuditReports" runat="server">
        <telerik:RadAjaxLoadingPanel ID="ralpPayrAuditReports" runat="server" />
        <telerik:RadScriptManager ID="rsmPayrAuditReports" runat="server" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js"></asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js"></asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js"></asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadScriptBlock ID="rsbPayrAudiReport" runat="server">
            <script language="javascript" type="text/javascript">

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

                $(document).ready(function () { $("input").attr("autocomplete", "off"); });

                function rcbPayrollGroups_SelectedIndexChanged(sender, args) {
                    if (sender.get_selectedItem() != null) {
                        $find("<%= rtbName.ClientID %>").set_value(sender.get_selectedItem().get_attributes().getAttribute("legalName"));
                        var Grpid = sender.get_selectedItem().get_attributes().getAttribute("grp_id");
                        var Client_info_id = sender.get_value();
                        document.getElementById("<%= hfClientPayInfoID.ClientID %>").value = Client_info_id;
                    }
                }

                function rcbPayrollGroups_DropDownClosed(sender, args) {
                    if (sender.get_value() == "") {
                        $find("<%= rtbName.ClientID %>").set_value("");
                        document.getElementById("<%= hfClientPayInfoID.ClientID %>").value = "";
                    }
                }

                function PreventBackSpaceTemp(sender, e) {
                    if (sender.readOnly) {
                        var evt = e || window.event;
                        if (evt) {
                            var keyCode = evt.charcode || evt.keyCode;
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

                function rtbYear_OnValueChanged(sender, args) {
                    var rtbName = $find("<%= rtbName.ClientID %>");
                    var rcbGroup = $find("<%= ucCbPayrollLegalGroups.ClientID %>" + "_rcbPayrollGroups");
                    if (args.get_oldValue() != args.get_newValue()) {
                        rcbGroup.clearSelection();
                        rtbName.set_value("");
                    }
                }

                function RestrictEnterKey(sender, args) {
                    if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13) || (args.get_keyCode == 8) || (args.get_keyCode == 46)) {
                        args.set_cancel(true);
                    }
                }

                // Added by Vignesh Babu.S.S on 10-10-2016 For Report Calling  -- Start
                function payrollAuditReports_OnClientClicked(sender, args) {
                    var taxYear = $find("<%=rtbYear.ClientID %>").get_value();
                    var buttonID = sender._uniqueID;
                    var paramList = "+P_TAX_YEAR=" + taxYear + "+P_CLIENT_PAY_INFO_ID=" + document.getElementById("<%= hfClientPayInfoID.ClientID %>").value;

                    if (taxYear != "") {
                        $find("<%= ralpPayrAuditReports.ClientID%>").show("<%= tblAuditReports.ClientId %>");

                    if (buttonID == "rbState") {
                        // Added by Meena B on (01-07-2020)
                        if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                            var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                            var i;
                            for (i = 0; i < radioLength; i++) {
                                if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                    if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                        PageMethods.RunPayrollAuditReport("PayAuditStComp", paramList, "xlsx", RunReportSuccess, RunReportFailure);
                                        break;
                                    }
                                    else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                        wsBackStage.GetReportFileName("pay_audit_st_comp", "DELIMITEDDATA_ONLY", paramList, RunReportSuccess, RunReportFailure);
                                        break;
                                    }
                                }
                            }
                        }
                        //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"
                        else {
                            if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                                wsBackStage.GetReportFileName("pay_audit_st_comp", "DELIMITEDDATA_ONLY", paramList, RunReportSuccess, RunReportFailure);
                            }
                            else {
                                PageMethods.RunPayrollAuditReport("PayAuditStComp", paramList, "xlsx", RunReportSuccess, RunReportFailure);
                            }
                        }
                    }

                    else if (buttonID == "rbInvol") {
                        // Added by Eileen S on 27-May-2020
                        if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                            var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                            var i;
                            for (i = 0; i < radioLength; i++) {
                                if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                    if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                        PageMethods.RunPayrollAuditReport("PayAuditInvolDed", paramList, "xlsx", RunReportSuccess, RunReportFailure);
                                        break;
                                    }
                                    else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                        wsBackStage.GetReportFileName("pay_audit_invol_ded", "DELIMITEDDATA_ONLY", paramList, RunReportSuccess, RunReportFailure);
                                        break;
                                    }
                                }
                            }
                        }
                        //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"
                        else {
                            if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                                wsBackStage.GetReportFileName("pay_audit_invol_ded", "DELIMITEDDATA_ONLY", paramList, RunReportSuccess, RunReportFailure);
                            }
                            else {
                                PageMethods.RunPayrollAuditReport("PayAuditInvolDed", paramList, "xlsx", RunReportSuccess, RunReportFailure);
                            }
                        }
                    }

                    // Added by Ramya V on 16-Jun-2020
                    else if (buttonID == "rbClientWorksite") {
                        if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                            var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                            var i;
                            for (i = 0; i < radioLength; i++) {
                                if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                    if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                        PageMethods.RunPayrollAuditReport("PayAuditCliWsWoTaxId", paramList, "xlsx", RunReportSuccess, RunReportFailure);
                                        break;
                                    }
                                    else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                        wsBackStage.GetReportFileName("pay_audit_cli_ws_wo_tax_id", "DELIMITEDDATA_ONLY", paramList, RunReportSuccess, RunReportFailure);
                                        break;
                                    }
                                }
                            }
                        }
                        //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"
                        else {
                            if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                                wsBackStage.GetReportFileName("pay_audit_cli_ws_wo_tax_id", "DELIMITEDDATA_ONLY", paramList, RunReportSuccess, RunReportFailure);
                            }
                            else {
                                PageMethods.RunPayrollAuditReport("PayAuditCliWsWoTaxId", paramList, "xlsx", RunReportSuccess, RunReportFailure);
                            }
                        }
                    }

                    // added by  Haris on 13-May-2020
                    else if (buttonID == "rbClientTax") {
                        if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                            var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                            var i;
                            for (i = 0; i < radioLength; i++) {
                                if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                    if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                        PageMethods.RunPayrollAuditReport("PayAuditCliTaxInfo", paramList, "xlsx", RunReportSuccess, RunReportFailure);
                                        break;
                                    }
                                    else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                        wsBackStage.GetReportFileName("pay_audit_cli_tax_info", "DELIMITEDDATA_ONLY", paramList, RunReportSuccess, RunReportFailure);
                                        break;
                                    }
                                }
                            }
                        }
                        else {
                            if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                                wsBackStage.GetReportFileName("pay_audit_cli_tax_info", "DELIMITEDDATA_ONLY", paramList, RunReportSuccess, RunReportFailure);
                            }
                            else {
                                PageMethods.RunPayrollAuditReport("PayAuditCliTaxInfo", paramList, "xlsx", RunReportSuccess, RunReportFailure);
                            }
                        }
                    }

                    // added by  Yogeshkumar KG on 13-May-2020
                    else if (buttonID == "rbCode") {
                        if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                            var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                            var i;
                            for (i = 0; i < radioLength; i++) {
                                if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                    if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                        PageMethods.RunPayrollAuditReport("PayAuditCliCodesWoGl", paramList, "xlsx", RunReportSuccess, RunReportFailure);
                                        break;
                                    }
                                    else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                        wsBackStage.GetReportFileName("pay_audit_cli_codes_wo_gl", "DELIMITEDDATA_ONLY", paramList, RunReportSuccess, RunReportFailure);
                                        break;
                                    }
                                }
                            }
                        }
                        else {
                            if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                                wsBackStage.GetReportFileName("pay_audit_cli_codes_wo_gl", "DELIMITEDDATA_ONLY", paramList, RunReportSuccess, RunReportFailure);
                            }
                            else {
                                PageMethods.RunPayrollAuditReport("PayAuditCliCodesWoGl", paramList, "xlsx", RunReportSuccess, RunReportFailure);
                            }
                        }
                    }
                    //Added By Nivetha P on 07-01-2020
                    else if (buttonID == "rbEmployee") {
                        if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                            var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                            var i;
                            for (i = 0; i < radioLength; i++) {
                                if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                    if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                        PageMethods.RunPayrollAuditReport("PayAuditEmpWithMulGrp", paramList, "xlsx", RunReportSuccess, RunReportFailure);
                                        break;
                                    }
                                    else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                        wsBackStage.GetReportFileName("pay_audit_emp_with_multiple_groups", "DELIMITEDDATA_ONLY", paramList, RunReportSuccess, RunReportFailure);
                                    }
                                }
                            }
                        }
                        else {
                            if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                                wsBackStage.GetReportFileName("pay_audit_emp_with_multiple_groups", "DELIMITEDDATA_ONLY", paramList, RunReportSuccess, RunReportFailure);
                            }
                            else {
                                PageMethods.RunPayrollAuditReport("PayAuditEmpWithMulGrp", paramList, "xlsx", RunReportSuccess, RunReportFailure);
                            }
                        }
                    }
                    //Added by Siva Parvathy S on 06-18-2020
                    else if (buttonID == "rbFuta") {
                        if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                            var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                            var i;
                            for (i = 0; i < radioLength; i++) {
                                if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                    if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                        PageMethods.RunPayrollAuditReport("PayAuditFutaExemptForMastertax", paramList, "xlsx", RunReportSuccess, RunReportFailure);
                                        break;
                                    }
                                    else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                        wsBackStage.GetReportFileName("pay_audit_futa_exempt_for_mastertax", "DELIMITEDDATA_ONLY", paramList, RunReportSuccess, RunReportFailure);
                                        break;
                                    }
                                }
                            }
                        }
                        else {
                            if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                                wsBackStage.GetReportFileName("pay_audit_futa_exempt_for_mastertax", "DELIMITEDDATA_ONLY", paramList, RunReportSuccess, RunReportFailure);
                            }
                            else {
                                PageMethods.RunPayrollAuditReport("PayAuditFutaExemptForMastertax", paramList, "xlsx", RunReportSuccess, RunReportFailure);
                            }
                        }
                    }
                    //Added by Abishek S on 06-18-2020
                    else if (buttonID == "rbEFT") {
                        if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                            var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                            var i;
                            for (i = 0; i < radioLength; i++) {
                                if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                    if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                        PageMethods.RunPayrollAuditReport("PayAuditEftChildSupport", paramList, "xlsx", RunReportSuccess, RunReportFailure);
                                        break;
                                    }
                                    else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                        wsBackStage.GetReportFileName("pay_audit_eft_child_support", "DELIMITEDDATA_ONLY", paramList, RunReportSuccess, RunReportFailure);
                                        break;
                                    }
                                }
                            }
                        }
                        else {
                            if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                                wsBackStage.GetReportFileName("pay_audit_eft_child_support", "DELIMITEDDATA_ONLY", paramList, RunReportSuccess, RunReportFailure);
                            }
                            else {
                                PageMethods.RunPayrollAuditReport("PayAuditEftChildSupport", paramList, "xlsx", RunReportSuccess, RunReportFailure);
                            }
                        }
                    }
                    //Added by Naveen Kumar S  instead of Siva paravthy S  on 05-26-2020
                    else if (buttonID == "rbEmpStatus") {
                        if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                            var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                            var i;
                            for (i = 0; i < radioLength; i++) {
                                if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                    if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                        PageMethods.RunPayrollAuditReport("PayAuditEmpStatusWithTermDate", paramList, "xlsx", RunReportSuccess, RunReportFailure);
                                        break;
                                    }
                                    else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                        wsBackStage.GetReportFileName("pay_audit_emp_status_with_term_date", "DELIMITEDDATA_ONLY", paramList, RunReportSuccess, RunReportFailure);
                                        break;
                                    }
                                }
                            }
                        }
                        else {
                            if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                                wsBackStage.GetReportFileName("pay_audit_emp_status_with_term_date", "DELIMITEDDATA_ONLY", paramList, RunReportSuccess, RunReportFailure);
                            }
                            else {
                                PageMethods.RunPayrollAuditReport("PayAuditEmpStatusWithTermDate", paramList, "xlsx", RunReportSuccess, RunReportFailure);
                            }
                        }
                    }
                    //Added by Naveen Kumaar S on 06-18-2020
                    else if (buttonID == "rbClientPaytime") {
                        if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                            var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                            var i;
                            for (i = 0; i < radioLength; i++) {
                                if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                    if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                        PageMethods.RunPayrollAuditReport("PayAuditClientPaytimeCodes", paramList, "xlsx", RunReportSuccess, RunReportFailure);
                                        break;
                                    }
                                    else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                        wsBackStage.GetReportFileName("pay_audit_client_paytime_codes", "DELIMITEDDATA_ONLY", paramList, RunReportSuccess, RunReportFailure);
                                        break;
                                    }
                                }
                            }
                        }
                        else {
                            if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                                wsBackStage.GetReportFileName("pay_audit_client_paytime_codes", "DELIMITEDDATA_ONLY", paramList, RunReportSuccess, RunReportFailure);
                            }
                            else {
                                PageMethods.RunPayrollAuditReport("PayAuditClientPaytimeCodes", paramList, "xlsx", RunReportSuccess, RunReportFailure);
                            }
                        }
                    }
                    //Added by Sruthi G instead of Abisheik S on 05-26-2020
                    else if (buttonID == "rbEarning") {
                        if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                            var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                            var i;
                            for (i = 0; i < radioLength; i++) {
                                if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                    if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                        PageMethods.RunPayrollAuditReport("PayAuditClientEarningCodes", paramList, "xlsx", RunReportSuccess, RunReportFailure);
                                        break;
                                    }
                                    else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                        wsBackStage.GetReportFileName("pay_audit_client_earning_codes", "DELIMITEDDATA_ONLY", paramList, RunReportSuccess, RunReportFailure);
                                        break;
                                    }
                                }
                            }
                        }
                        else {
                            if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                                wsBackStage.GetReportFileName("pay_audit_client_earning_codes", "DELIMITEDDATA_ONLY", paramList, RunReportSuccess, RunReportFailure);
                            }
                            else {
                                PageMethods.RunPayrollAuditReport("PayAuditClientEarningCodes", paramList, "xlsx", RunReportSuccess, RunReportFailure);
                            }
                        }
                    }

                    else if (buttonID == "rbDeduction") {
                        // Added by Saranya A on 05-14-2020
                        if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                            var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                            var i;
                            for (i = 0; i < radioLength; i++) {
                                if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                    if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                        PageMethods.RunPayrollAuditReport("PayAuditClientDeductionCodes", paramList, "xlsx", RunReportSuccess, RunReportFailure);
                                        break;
                                    }
                                    else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                        wsBackStage.GetReportFileName("pay_audit_client_deduction_codes", "DELIMITEDDATA_ONLY", paramList, RunReportSuccess, RunReportFailure);
                                        break;
                                    }
                                }
                            }
                        }
                        else {
                            if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                                wsBackStage.GetReportFileName("pay_audit_client_deduction_codes", "DELIMITEDDATA_ONLY", paramList, RunReportSuccess, RunReportFailure);
                            }
                            else {
                                PageMethods.RunPayrollAuditReport("PayAuditClientDeductionCodes", paramList, "xlsx", RunReportSuccess, RunReportFailure);
                            }
                        }
                    }

                    else if (buttonID == "rbMatch") {
                        if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                            var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                            var i;
                            for (i = 0; i < radioLength; i++) {
                                if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                    if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                        PageMethods.RunPayrollAuditReport("PayAuditClientMatchYtd", paramList, "xlsx", RunReportSuccess, RunReportFailure);
                                        break;
                                    }
                                    else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                        wsBackStage.GetReportFileName("pay_audit_client_match_ytd", "DELIMITEDDATA_ONLY", paramList, RunReportSuccess, RunReportFailure);
                                        break;
                                    }
                                }
                            }
                        }
                        else {
                            if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                                wsBackStage.GetReportFileName("pay_audit_client_match_ytd", "DELIMITEDDATA_ONLY", paramList, RunReportSuccess, RunReportFailure);
                            }
                            else {
                                PageMethods.RunPayrollAuditReport("PayAuditClientMatchYtd", paramList, "xlsx", RunReportSuccess, RunReportFailure);
                            }
                        }
                    }

                    else if (buttonID == "rbPayroll") {
                        // Added by GnanaJothi S on 05-12-2020
                        if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                            var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                            var i;
                            for (i = 0; i < radioLength; i++) {
                                if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                    if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                        PageMethods.RunPayrollAuditReport("PayAuditClientLastSchPay", "", "xlsx", RunReportSuccess, RunReportFailure);
                                        break;
                                    }
                                    else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                        wsBackStage.GetReportFileName("pay_audit_client_last_sch_pay", "DELIMITEDDATA_ONLY", paramList, RunReportSuccess, RunReportFailure);
                                        break;
                                    }
                                }
                            }
                        }
                        //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"
                        else {
                            if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                                wsBackStage.GetReportFileName("pay_audit_client_last_sch_pay", "DELIMITEDDATA_ONLY", paramList, RunReportSuccess, RunReportFailure);
                            }
                            else {
                                PageMethods.RunPayrollAuditReport("PayAuditClientLastSchPay", "", "xlsx", RunReportSuccess, RunReportFailure);
                            }
                        }
                    }
                    //Added By Naveen Kumar S on 07-01-2020
                    else if (buttonID == "rbCredit") {
                        if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                            var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                            var i;
                            for (i = 0; i < radioLength; i++) {
                                if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                    if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                        PageMethods.RunPayrollAuditReport("PayAuditFutaReductionWages", paramList, "xlsx", RunReportSuccess, RunReportFailure);
                                        break;
                                    }
                                    else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                        wsBackStage.GetReportFileName("pay_audit_futa_reduction_wages", "DELIMITEDDATA_ONLY", paramList, RunReportSuccess, RunReportFailure);
                                        break;
                                    }
                                }
                            }
                        }
                        else {
                            if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                                wsBackStage.GetReportFileName("pay_audit_futa_reduction_wages", "DELIMITEDDATA_ONLY", paramList, RunReportSuccess, RunReportFailure);
                            }
                            else {
                                PageMethods.RunPayrollAuditReport("PayAuditFutaReductionWages", paramList, "xlsx", RunReportSuccess, RunReportFailure);
                            }
                        }
                    }

                    else if (buttonID == "rbPending") {
                        // Added by Rekha M, Kavitha S on 05-11-2020
                        if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                            var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                            var i;
                            for (i = 0; i < radioLength; i++) {
                                if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                    if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                        PageMethods.RunPayrollAuditReport("PayAuditPendingVoidChecks", "", "xlsx", RunReportSuccess, RunReportFailure);
                                        break;
                                    }
                                    else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                        wsBackStage.GetReportFileName("pay_audit_pending_void_checks", "DELIMITEDDATA_ONLY", "", RunReportSuccess, RunReportFailure);
                                        break;
                                    }
                                }
                            }
                        }
                        //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"
                        else {
                            if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                                wsBackStage.GetReportFileName("pay_audit_pending_void_checks", "DELIMITEDDATA_ONLY", "", RunReportSuccess, RunReportFailure);
                            }
                            else {
                                PageMethods.RunPayrollAuditReport("PayAuditPendingVoidChecks", "", "xlsx", RunReportSuccess, RunReportFailure);
                            }
                        }
                    }

                    else if (buttonID == "rbW2CheckListAllGroups") {
                        // Added by Bala N on 05-26-2020
                        if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                            var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                            var i;
                            for (i = 0; i < radioLength; i++) {
                                if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                    if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                        PageMethods.RunPayrollAuditReport("PayW2EmpChkLstAllGrp", "", "xlsx", RunReportSuccess, RunReportFailure);
                                        break;
                                    }
                                    else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                        wsBackStage.GetReportFileName("payroll_w2_emp_check_list_all_groups", "DELIMITEDDATA_ONLY", paramList, RunReportSuccess, RunReportFailure);
                                        break;
                                    }
                                }
                            }
                        }
                        //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"
                        else {
                            if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                                wsBackStage.GetReportFileName("payroll_w2_emp_check_list_all_groups", "DELIMITEDDATA_ONLY", paramList, RunReportSuccess, RunReportFailure);
                            }
                            else {
                                PageMethods.RunPayrollAuditReport("PayW2EmpChkLstAllGrp", "", "xlsx", RunReportSuccess, RunReportFailure);
                            }
                        }
                    }
                    else if (buttonID == "rbW2CheckListOneGroup") {
                        // Added by Bala N on 06-08-2020
                        if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                            var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                            var i;
                            for (i = 0; i < radioLength; i++) {
                                if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                    if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                        PageMethods.RunPayrollAuditReport("PayW2EmpChkLstPrep", paramList, "xlsx", RunReportSuccess, RunReportFailure);
                                        break;
                                    }
                                    else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                        wsBackStage.GetReportFileName("payroll_w2_emp_check_list_prep", "DELIMITEDDATA_ONLY", paramList, RunReportSuccess, RunReportFailure);
                                        break;
                                    }
                                }
                            }
                        }
                        //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"
                        else {
                            if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                                wsBackStage.GetReportFileName("payroll_w2_emp_check_list_prep", "DELIMITEDDATA_ONLY", paramList, RunReportSuccess, RunReportFailure);
                            }
                            else {
                                PageMethods.RunPayrollAuditReport("PayW2EmpChkLstPrep", paramList, "xlsx", RunReportSuccess, RunReportFailure);
                            }
                        }
                    }
                    else {
                        //Added by GnanaJothi S on 05-12-2020
                        if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                            var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                            var i;
                            for (i = 0; i < radioLength; i++) {
                                if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                    if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                        PageMethods.RunPayrollAuditReport("PayAuditIncompleteManualChecks", "", "xlsx", RunReportSuccess, RunReportFailure);
                                        break;
                                    }
                                    else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                        wsBackStage.GetReportFileName("pay_audit_incomplete_manual_checks", "DELIMITEDDATA_ONLY", paramList, RunReportSuccess, RunReportFailure);
                                        break;
                                    }
                                }
                            }
                        }
                        //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"
                        else {
                            if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                                    wsBackStage.GetReportFileName("pay_audit_incomplete_manual_checks", "DELIMITEDDATA_ONLY", paramList, RunReportSuccess, RunReportFailure);
                                }
                                else {
                                    PageMethods.RunPayrollAuditReport("PayAuditIncompleteManualChecks", "", "xlsx", RunReportSuccess, RunReportFailure);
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
                    }
                    $find('<%= ralpPayrAuditReports.ClientID %>').hide('<%= tblAuditReports.ClientID %>');
                }

                function RunReportFailure(retval) {
                    $find('<%= ralpPayrAuditReports.ClientID %>').hide('<%= tblAuditReports.ClientID %>');
                    alert(retval.get_message());
                }
                // added by  Naveen kumar  S on 05-05-2020
                function getRadWindow() {
                    var oWindow = null;
                    if (window.radWindow)
                        oWindow = window.radWindow;
                    else if (window.frameElement.radWindow)
                        oWindow = window.frameElement.radWindow;
                    return oWindow;
                }
            // -- End

            </script>
        </telerik:RadScriptBlock>
        <div>
            <table id="tblAuditReports" runat="server">
                <tr>
                    <td>
                        <table runat="server" id="tblReportsYear">
                            <tr>
                                <td valign="top" height="30px">
                                    <asp:Label ID="lblTax" runat="server" Text="Tax Year:"></asp:Label>
                                </td>
                                <td valign="top" align="left" width="120px">
                                    <telerik:RadNumericTextBox ID="rtbYear" runat="server" Width="80px" MaxLength="4"
                                        TabIndex="1" ClientEvents-OnValueChanged="rtbYear_OnValueChanged" ClientEvents-OnKeyPress="RestrictEnterKey">
                                        <NumberFormat DecimalDigits="0" GroupSeparator="" />
                                        <NegativeStyle Resize="None" />
                                    </telerik:RadNumericTextBox>
                                    <asp:Label ID="lblErrYear" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                    <br />
                                    <asp:RequiredFieldValidator ID="rfvYear" runat="server" ControlToValidate="rtbYear"
                                        ForeColor="Red" ValidationGroup="valYear" ErrorMessage="Please enter Tax Year"
                                        Display="Dynamic"></asp:RequiredFieldValidator>
                                </td>
                                <td valign="top">
                                    <asp:Label ID="lblGrp" runat="server" Text="Group:"></asp:Label>
                                </td>
                                <td valign="top">
                                    <UC:ucCbPayrollLegalGroups ID="ucCbPayrollLegalGroups" runat="server" />
                                </td>
                                <td valign="top">
                                    <telerik:RadTextBox ID="rtbName" runat="server" Width="320px" ClientEvents-OnKeyPress="RestrictEnterKey"
                                        ReadOnly="true" onkeydown="PreventBackSpaceTemp(this,event);">
                                    </telerik:RadTextBox>
                                </td>
                            </tr>
                        </table>
                        <table id="tblReportsAudit" runat="server">
                            <tr>
                                <td>
                                    <asp:Label ID="lblAudit" runat="server" Text="Audit Reports"></asp:Label>
                                </td>
                            </tr>
                            <tr>
                                <td>
                                    <table>
                                        <tr>
                                            <td align="center" width="250px">
                                                <telerik:RadButton ID="rbState" runat="server" Text="State Comparison" Width="200px"
                                                    ValidationGroup="valYear" TabIndex="3" AutoPostBack="true" Style="text-align: center"
                                                    OnClientClicked="payrollAuditReports_OnClientClicked" ToolTip="Enter value for State Comparison">
                                                </telerik:RadButton>
                                            </td>
                                            <td align="left" width="225px">
                                                <telerik:RadButton ID="rbInvol" runat="server" Text="Involuntary Deductions" Width="200px"
                                                    ValidationGroup="valYear" TabIndex="4" AutoPostBack="true" Style="text-align: center"
                                                    OnClientClicked="payrollAuditReports_OnClientClicked" ToolTip="Enter value for Involuntary Deductions ">
                                                </telerik:RadButton>
                                            </td>
                                            <td align="left" width="230px">
                                                <telerik:RadButton ID="rbClientWorksite" runat="server" Text="Client Worksites Without Tax ID"
                                                    ValidationGroup="valYear" TabIndex="5" AutoPostBack="true" Width="200px" Style="text-align: center"
                                                    OnClientClicked="payrollAuditReports_OnClientClicked" ToolTip="Enter value for Client Worksites Without Tax ID ">
                                                </telerik:RadButton>
                                            </td>
                                        </tr>
                                        <tr>
                                            <td align="center" width="250px">
                                                <telerik:RadButton ID="rbClientTax" runat="server" Text="Client Tax Info" Width="200px"
                                                    ValidationGroup="valYear" TabIndex="6" AutoPostBack="true" Style="text-align: center"
                                                    OnClientClicked="payrollAuditReports_OnClientClicked" ToolTip="Enter value for Client Tax Info">
                                                </telerik:RadButton>
                                            </td>
                                            <td>
                                                <telerik:RadButton ID="rbCode" runat="server" Text="Codes Missing GLs" Width="200px"
                                                    ValidationGroup="valYear" TabIndex="7" AutoPostBack="true" Style="text-align: center"
                                                    OnClientClicked="payrollAuditReports_OnClientClicked" ToolTip="Enter value for Codes Missing GLs">
                                                </telerik:RadButton>
                                            </td>
                                            <td>
                                                <telerik:RadButton ID="rbEmployee" runat="server" Text="Employee with Multiple Groups"
                                                    ValidationGroup="valYear" TabIndex="8" AutoPostBack="true" Width="200px" Style="text-align: center"
                                                    OnClientClicked="payrollAuditReports_OnClientClicked" ToolTip="Enter value for Employee with Multiple Groups">
                                                </telerik:RadButton>
                                            </td>
                                        </tr>
                                        <tr>
                                            <td align="center" width="250px">
                                                <telerik:RadButton ID="rbFuta" runat="server" Text="FUTA Exempt Info" Width="200px"
                                                    ValidationGroup="valYear" TabIndex="9" AutoPostBack="true" Style="text-align: center"
                                                    OnClientClicked="payrollAuditReports_OnClientClicked" ToolTip="Enter value for FUTA Exempt Info">
                                                </telerik:RadButton>
                                            </td>
                                            <td>
                                                <telerik:RadButton ID="rbEFT" runat="server" Text="EFT Child Support" Width="200px"
                                                    ValidationGroup="valYear" TabIndex="10" AutoPostBack="true" Style="text-align: center"
                                                    OnClientClicked="payrollAuditReports_OnClientClicked" ToolTip="Enter value for EFT Child Support">
                                                </telerik:RadButton>
                                            </td>
                                            <td>
                                                <telerik:RadButton ID="rbEmpStatus" runat="server" Text="Emp Status with Term Date"
                                                    ValidationGroup="valYear" TabIndex="11" AutoPostBack="true" Width="200px" Style="text-align: center"
                                                    OnClientClicked="payrollAuditReports_OnClientClicked" ToolTip="Enter value for Emp Status with Term Date">
                                                </telerik:RadButton>
                                            </td>
                                        </tr>
                                        <tr>
                                            <td align="center" width="250px">
                                                <telerik:RadButton ID="rbClientPaytime" runat="server" Text="Client PayTime Codes"
                                                    ValidationGroup="valYear" TabIndex="12" AutoPostBack="true" Width="200px" Style="text-align: center"
                                                    OnClientClicked="payrollAuditReports_OnClientClicked" ToolTip="Enter value for Client PayTime Codes">
                                                </telerik:RadButton>
                                            </td>
                                            <td>
                                                <telerik:RadButton ID="rbEarning" runat="server" Text="Client Earning Codes" Width="200px"
                                                    ValidationGroup="valYear" TabIndex="13" AutoPostBack="true" Style="text-align: center"
                                                    OnClientClicked="payrollAuditReports_OnClientClicked" ToolTip="Enter value for Client Earning Codes">
                                                </telerik:RadButton>
                                            </td>
                                            <td>
                                                <telerik:RadButton ID="rbDeduction" runat="server" Text="Client Deduction Codes"
                                                    ValidationGroup="valYear" TabIndex="14" AutoPostBack="true" Width="200px" Style="text-align: center"
                                                    OnClientClicked="payrollAuditReports_OnClientClicked" ToolTip="Enter value for Client Deduction Codes">
                                                </telerik:RadButton>
                                            </td>
                                        </tr>
                                        <tr>
                                            <td align="center" width="250px">
                                                <telerik:RadButton ID="rbMatch" runat="server" Text="Client Match YTD" Width="200px"
                                                    ValidationGroup="valYear" TabIndex="15" AutoPostBack="true" Style="text-align: center"
                                                    OnClientClicked="payrollAuditReports_OnClientClicked" ToolTip="Enter value for Client Match YTD">
                                                </telerik:RadButton>
                                            </td>
                                            <td>
                                                <telerik:RadButton ID="rbPayroll" runat="server" Text="Client Last Schedule Payrolls"
                                                    ValidationGroup="valYear" TabIndex="16" AutoPostBack="true" Width="200px" Style="text-align: center"
                                                    OnClientClicked="payrollAuditReports_OnClientClicked" ToolTip="Enter value for Client Last Schedule Payrolls">
                                                </telerik:RadButton>
                                            </td>
                                            <td>
                                                <telerik:RadButton ID="rbCredit" runat="server" Text="FUTA Credit Reduction" Width="200px"
                                                    ValidationGroup="valYear" TabIndex="17" AutoPostBack="true" Style="text-align: center"
                                                    OnClientClicked="payrollAuditReports_OnClientClicked" ToolTip="Enter value for FUTA Credit Reduction">
                                                </telerik:RadButton>
                                            </td>
                                        </tr>
                                        <tr>
                                            <td align="center" width="250px">
                                                <telerik:RadButton ID="rbPending" runat="server" Text="Pending Void Checks" Width="200px"
                                                    ValidationGroup="valYear" TabIndex="18" AutoPostBack="true" Style="text-align: center"
                                                    OnClientClicked="payrollAuditReports_OnClientClicked" ToolTip="Enter value for Pending Void Checks">
                                                </telerik:RadButton>
                                            </td>
                                            <td>
                                                <telerik:RadButton ID="rbManualChecks" runat="server" Text="Incomplete Manual Checks"
                                                    ValidationGroup="valYear" TabIndex="19" AutoPostBack="true" Width="200px" Style="text-align: center"
                                                    OnClientClicked="payrollAuditReports_OnClientClicked" ToolTip="Enter value for Incomplete Manual Checks">
                                                </telerik:RadButton>
                                            </td>
                                            <td>
                                                <telerik:RadButton ID="rbW2CheckListAllGroups" runat="server" Text="W2 Check List - ALL Groups"
                                                    ValidationGroup="valYear" TabIndex="20" AutoPostBack="true" Width="200px" Style="text-align: center"
                                                    OnClientClicked="payrollAuditReports_OnClientClicked" ToolTip="Generate Report for W2 Check List for ALL Groups">
                                                </telerik:RadButton>
                                            </td>
                                        </tr>
                                        <tr>
                                            <td align="center" width="250px">
                                                <telerik:RadButton ID="rbW2CheckListOneGroup" runat="server" Text="W2 Check List for One Group"
                                                    ValidationGroup="valYear" TabIndex="21" AutoPostBack="true" Width="200px" Style="text-align: center"
                                                    OnClientClicked="payrollAuditReports_OnClientClicked" ToolTip="Generate Report for W2 Check List for a given Group">
                                                </telerik:RadButton>
                                            </td>
                                            <td></td>
                                            <td></td>

                                        </tr>
                                    </table>
                                </td>
                            </tr>
                        </table>
                    </td>
                    <td>
                        <asp:HiddenField ID="hfClientPayInfoID" runat="server" />
                    </td>
                </tr>
            </table>
            <asp:HiddenField ID="hfParam" runat="server" />
            <telerik:RadButton ID="rbFile" runat="server" Style="display: none;" />
            <asp:HiddenField ID="hfDefaultToTrdx" runat="server" />
        </div>
    </form>
</body>
</html>
