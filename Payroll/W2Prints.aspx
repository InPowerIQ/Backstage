<%@ Page Language="VB" AutoEventWireup="false" CodeFile="W2Prints.aspx.vb" Inherits="Payroll_W2Prints" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="formW2Prints" runat="server">
    <telerik:RadScriptManager ID="rsmW2Prints" runat="server" EnablePageMethods="true">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
            </asp:ScriptReference>
        </Scripts>
    </telerik:RadScriptManager>
    <telerik:RadAjaxLoadingPanel ID="ralpW2Prints" runat="server">
    </telerik:RadAjaxLoadingPanel>
    <telerik:RadAjaxManager ID="ramW2Prints" runat="server">
    </telerik:RadAjaxManager>
    <telerik:RadScriptBlock ID="rsbW2Prints" runat="server">
        <script type="text/javascript">
            var Mode;
            var NextPrevmethodCalled = "Y";
            var w2PrintsMethodCalled = "N";
            var selFirstBox12 = "Y";
            var w2_tax_year = "";
            var record_tyoe = "";
            var grp_num = "";
            var ssn = "";
            var ein = "";
            var w2_print_status = "";
            var w2_print_id = "";
            var WagesTips = "";
            var federal = "";
            var socialWages = "";
            var socialTax = "";
            var MedWages = "";
            var MedTax = "";
            var LegalName = "";
            var ErLocationAddress = "";
            var ErDeliveryAddress = "";
            var ErCity = "";
            var ErState = "";
            var ErZip = "";
            var ErControlNumber = "";
            var LastName = "";
            var EeSuffix = "";
            var ee_first_name = "";
            var ee_middle_initial = "";
            var ee_location_address = "";
            var ee_delivery_address = "";
            var ee_city = "";
            var ee_state = "";
            var ee_zip_extn = "";
            var box_08_alloc_tips = "";
            var box_09_eic_tax = "";
            var box_10_dep_care = "";
            var box_11_nonqual_plan = "";
            var box_07_ss_tips = "";
            var box_13_stat_emp_flag = "";
            var box_13_retire_flag = "";
            var box_13_3rd_pty_sick = "";
            var ee_zip = "";



            function pageLoad() {
                var divW2Print = document.getElementById("divW2Print");

                if (typeof (window.innerWidth) == 'number') {
                    //Non-IE                                     
                    divW2Print.style.height = document.documentElement.clientHeight - 60 + "px";
                    divW2Print.style.width = document.documentElement.clientWidth - 40 + "px";
                } else if (document.documentElement && (document.documentElement.clientWidth || document.documentElement.clientHeight)) {
                    //IE 6+ in 'standards compliant mode'                                     
                    divW2Print.style.height = document.documentElement.clientHeight - 60 + "px";
                    divW2Print.style.width = document.documentElement.clientWidth - 40 + "px";
                } else if (document.body && (document.body.clientWidth || document.body.clientHeight)) {
                    //IE 4 compatible                                     
                    divW2Print.style.height = document.body.clientHeight - 60 + "px";
                    divW2Print.style.width = document.body.clientWidth - 40 + "px";
                }

                if (document.getElementById("<%=hfW2printsID.ClientID %>").value == "") {
                    var rgBox12 = $find("<%= rgBox12.ClientID %>");
                    var rgBox14 = $find("<%= rgBox14.ClientID %>");
                    var rgStateTaxDetails = $find("<%= rgStateTaxDetails.ClientID %>");
                    var rgLocalTaxDetails = $find("<%= rgLocalTaxDetails.ClientID %>");

                    rgBox12.get_masterTableView().hideFilterItem();
                    $telerik.findElement(rgBox12.get_element(), "lnkBox12ClearFilter").style.display = "none";
                    $telerik.findElement(rgBox12.get_element(), "lnkBox12ShowHideFilter").style.display = "Show Filter";

                    rgBox14.get_masterTableView().hideFilterItem();
                    $telerik.findElement(rgBox14.get_element(), "lnkBox14ClearFilter").style.display = "none";
                    $telerik.findElement(rgBox14.get_element(), "lnkBox14ShowHideFilter").style.display = "Show Filter";

                    rgStateTaxDetails.get_masterTableView().hideFilterItem();
                    $telerik.findElement(rgStateTaxDetails.get_element(), "lnkStateClearFilter").style.display = "none";
                    $telerik.findElement(rgStateTaxDetails.get_element(), "lnkStateShowHideFilter").style.display = "Show Filter";

                    rgLocalTaxDetails.get_masterTableView().hideFilterItem();
                    $telerik.findElement(rgLocalTaxDetails.get_element(), "lnkLocalClearFilter").style.display = "none";
                    $telerik.findElement(rgLocalTaxDetails.get_element(), "lnkLocalShowHideFilter").style.display = "Show Filter";


                    $telerik.findElement(document, "rbUpdate").style.display = 'none';
                    $telerik.findElement(document, "rbUpdateCancel").style.display = 'none';
                    $telerik.findElement(document, "rbDelete").style.display = 'none';
                    $telerik.findElement(document, "imgPrevRec").style.display = 'none';
                    $telerik.findElement(document, "imgNextRec").style.display = 'none';

                    BindEmptyW2PrintBox12();
                    BindEmptyW2PrintBox14();
                    BindEmptyW2PrintStateTaxDetails();
                    BindEmptyW2PrintLocalTaxDetails();

                }
                else {
                    $telerik.findElement(document, "rbUpdate").style.display = '';
                    $telerik.findElement(document, "rbUpdateCancel").style.display = '';
                    $telerik.findElement(document, "rbDelete").style.display = '';
                    $telerik.findElement(document, "imgPrevRec").style.display = '';
                    $telerik.findElement(document, "imgNextRec").style.display = '';
                    document.getElementById("<%=rtbW2PrintId.ClientID %>").readOnly = true;
                }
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

            //To Enter Key To Bind W2 Prints

            function W2PrintsEnterKey(sender, e) {
                if (e.keyCode == 13 || e.keyCode == 10) {
                    document.activeElement.blur();
                    setTimeout(function () { $find("<%=rbGetW2Prints.ClientID %>").click(); }, 50);
                }
            }

            //Key Pressing

            function OnClientKeyPressing(sender, args) {
                if (sender.get_highlightedItem() != null) {
                    if (args.get_domEvent().keyCode == "9" || args.get_domEvent().keyCode == "13") {
                        sender.set_value(sender.get_highlightedItem().get_value());
                        sender.set_text(sender.get_highlightedItem().get_value());
                        document.activeElement.blur();
                        setTimeout(function () { $find("<%=rbGetW2Prints.ClientID %>").click(); }, 50);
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
                else {
                    if (e.keyCode == 13 || e.keyCode == 10) {
                        document.activeElement.blur();
                        setTimeout(function () { $find("<%=rbGetW2Prints.ClientID %>").click(); }, 50);
                    }
                }
            }


            // ---------------w2 prints starts -------------------//

            function rbGetW2Prints_OnClientClicked(sender, args) {
                if (($find("<%=rtbGroupNumber.ClientID %>").get_value() == "") && ($find("<%=rtbW2TaxYear.ClientID %>").get_value() == "") && ($find("<%=rcbRecordType.ClientID %>").get_value() == "") && ($find("<%=rtbW2PrintId.ClientID %>").get_value() == "") && ($find("<%=rtbEmpSocSecNo.ClientID %>").get_value() == "") && ($find("<%=rcbW2PrintStatus.ClientID %>").get_value() == "") && ($find("<%=rtbEIN.ClientID %>").get_value() == "")) {
                    alert("Please select W2TaxYear or RecordType or GroupNumber or W2 Print Id or SSN or W2 Print Status");
                }
                else {
                    NextPrevmethodCalled = "Y";
                    BindW2Prints();
                }
                return false;
            }





            // Clear W2Prints

            function rbClearW2Prints_OnClientClicked(sender, args) {
                BindEmptyW2Prints();
                BindEmptyW2PrintBox12();
                BindEmptyW2PrintBox14();
                BindEmptyW2PrintStateTaxDetails();
                BindEmptyW2PrintLocalTaxDetails();
                $telerik.findElement(document, "rbUpdate").style.display = 'none';
                $telerik.findElement(document, "rbUpdateCancel").style.display = 'none';
                $telerik.findElement(document, "rbDelete").style.display = 'none';
                $telerik.findElement(document, "imgPrevRec").style.display = "none";
                $telerik.findElement(document, "imgNextRec").style.display = "none";
                document.getElementById("<%= hfW2printsID.ClientID %>").value = "";
                return false;
            }




            function GetNextPrevW2PrintsSuccess(result) {
                $find("<%=ralpW2Prints.ClientID %>").show("<%=tblW2PrintCorrection.ClientID %>");
                if (result.split("|")[0] == "SUCCESS") {
                    document.getElementById("<%=hfW2printsID.ClientID%>").value = result.split("|")[1];
                    document.getElementById("<%=hfSortOrder.ClientID%>").value = result.split("|")[2];
                    $telerik.findElement(document, "imgPrevRec").style.display = "";
                    $telerik.findElement(document, "imgNextRec").style.display = "";
                }
                else if (result.split("|")[0] == "LASTRECORD") {
                    document.getElementById("<%=hfW2printsID.ClientID%>").value = result.split("|")[1];
                    document.getElementById("<%=hfSortOrder.ClientID%>").value = result.split("|")[2];
                    $telerik.findElement(document, "imgPrevRec").style.display = "";
                    $telerik.findElement(document, "imgNextRec").style.display = "none";

                }
                else if (result.split("|")[0] == "FIRST_RECORD") {
                    document.getElementById("<%=hfW2printsID.ClientID%>").value = result.split("|")[1];
                    document.getElementById("<%=hfSortOrder.ClientID%>").value = result.split("|")[2];
                    $telerik.findElement(document, "imgPrevRec").style.display = "none";
                    $telerik.findElement(document, "imgNextRec").style.display = "";

                }
                else if (result.split("|")[0] == "SINGLE_RECORD") {
                    document.getElementById("<%=hfW2printsID.ClientID%>").value = result.split("|")[1];
                    $telerik.findElement(document, "imgPrevRec").style.display = "none";
                    $telerik.findElement(document, "imgNextRec").style.display = "none";
                }
                else if (result.split("|")[0] == "ERROR") {
                    alert(result.split("|")[1]);

                }

                if (w2PrintsMethodCalled == "Y") {
                    $find("<%= rtbW2PrintId.ClientID %>").set_value(document.getElementById("<%=hfW2printsID.ClientID%>").value);
                    $find("<%=rtbEmpSocSecNo.ClientID %>").set_value("");
                    $find("<%=rcbW2PrintStatus.ClientID %>").set_text("");

                    $find("<%= rcbRecordType.ClientID %>").set_text("");
                    $find("<%= rtbGroupNumber.ClientID %>").set_value("");
                    $find("<%= rtbEIN.ClientID %>").set_value("");

                    BindW2Prints();

                    w2PrintsMethodCalled = "N";
                }

                $find("<%=ralpW2Prints.ClientID %>").hide("<%=tblW2PrintCorrection.ClientID %>");
                return false;
            }

            function GetNextPrevW2PrintsFailure(result) {
                alert(result.get_message());
            }

            function imgPrevRec_OnClientClick(sender) {
                if (document.getElementById("<%= hfW2printsID.ClientID %>").value == "") {
                    alert("Please select a W2 Print");
                    return false;
                }

                if (($find("<%= rtbW2TaxYear.ClientID %>").get_value() != w2_tax_year) || ($find("<%= rcbRecordType.ClientID %>").get_text() != record_tyoe) || ($find("<%= rcbW2PrintStatus.ClientID %>").get_text() != w2_print_status)
                               || ($find("<%= rtbGroupNumber.ClientID %>").get_value() != grp_num) || ($find("<%= rtbEmpSocSecNo.ClientID %>").get_value() != ssn)
                                || ($find("<%= rtbEIN.ClientID %>").get_value() != ein) || ($find("<%= rtbW2PrintId.ClientID %>").get_value() != w2_print_id)
                                 || ($find("<%= rtbWTO.ClientID %>").get_value() != WagesTips) || ($find("<%= rtbFIT.ClientID %>").get_value() != federal) || ($find("<%= rtbSSW.ClientID %>").get_value() != socialWages)
                                 || ($find("<%= rtbSSTW.ClientID %>").get_value() != socialTax) || ($find("<%= rtbMedWageTip.ClientID %>").get_value() != MedWages) || ($find("<%= rtbMedTaxWH.ClientID %>").get_value() != MedTax)
                                  || ($find("<%= rtbErLegalName.ClientID %>").get_value() != LegalName) || ($find("<%= rtbCntrlNo.ClientID %>").get_value() != ErControlNumber) || ($find("<%= rtbLocAddress.ClientID %>").get_value() != ErLocationAddress)
                                   || ($find("<%= rtbDelAddress.ClientID %>").get_value() != ErDeliveryAddress) || ($find("<%= rtbCity.ClientID %>").get_value() != ErCity) || ($find("<%= rtbState.ClientID %>").get_value() != ErState)
                                    || ($find("<%= rtbZip.ClientID %>").get_value() != ErZip) || ($find("<%= rtbLastName.ClientID %>").get_value() != LastName) || ($find("<%= rtbSuffix.ClientID %>").get_value() != EeSuffix)
                                     || ($find("<%= rtbFirstName.ClientID %>").get_value() != ee_first_name) || ($find("<%= rtbInitial.ClientID %>").get_value() != ee_middle_initial)
                                      || ($find("<%= rtbEmpLocAdd.ClientID %>").get_value() != ee_location_address) || ($find("<%= rtbEmpDelAdd.ClientID %>").get_value() != ee_delivery_address)
                                       || ($find("<%= rtbEmpCity.ClientID %>").get_value() != ee_city) || ($find("<%= rtbEmpState.ClientID %>").get_value() != ee_state) || ($find("<%= rtbEmpZip.ClientID %>").get_value() != ee_zip)
                                        || ($find("<%= rtbEmpExtn.ClientID %>").get_value() != ee_zip_extn) || ($find("<%= rtbAllocTips.ClientID %>").get_value() != box_08_alloc_tips)
                                         || ($find("<%= rtbAEP.ClientID %>").get_value() != box_09_eic_tax) || ($find("<%= rtbDepCB.ClientID %>").get_value() != box_10_dep_care) || ($find("<%= rtbNqPlans.ClientID %>").get_value() != box_11_nonqual_plan)
                                          || ($find("<%= rtbSST.ClientID %>").get_value() != box_07_ss_tips) || (document.getElementById("<%=cbStatEmpFlag.ClientID %>").checked != box_13_stat_emp_flag) || (document.getElementById("<%=cbRetFlag.ClientID %>").checked != box_13_retire_flag)
                                            || (document.getElementById("<%=cb3rdPtySick.ClientID %>").checked != box_13_3rd_pty_sick)) {

                    alert("Please Update or Cancel changes")
                }
                else {
                    NextPrevmethodCalled = "N";
                    w2PrintsMethodCalled = "Y";
                    PageMethods.GetNextPrevW2Prints("PREV", $find("<%= rtbW2TaxYear.ClientID %>").get_value(), document.getElementById("<%=hfW2printsID.ClientID%>").value, document.getElementById("<%=hfSortOrder.ClientID%>").value, GetNextPrevW2PrintsSuccess, GetNextPrevW2PrintsFailure);
                }
                return false;
            }


            function imgNextRec_OnClientClick(sender) {
                if (document.getElementById("<%= hfW2printsID.ClientID %>").value == "") {
                    alert("Please select a W2 Print");
                    return false;
                }
                if (($find("<%= rtbW2TaxYear.ClientID %>").get_value() != w2_tax_year) || ($find("<%= rcbRecordType.ClientID %>").get_text() != record_tyoe) || ($find("<%= rcbW2PrintStatus.ClientID %>").get_text() != w2_print_status)
                               || ($find("<%= rtbGroupNumber.ClientID %>").get_value() != grp_num) || ($find("<%= rtbEmpSocSecNo.ClientID %>").get_value() != ssn)
                                || ($find("<%= rtbEIN.ClientID %>").get_value() != ein) || ($find("<%= rtbW2PrintId.ClientID %>").get_value() != w2_print_id)
                                 || ($find("<%= rtbWTO.ClientID %>").get_value() != WagesTips) || ($find("<%= rtbFIT.ClientID %>").get_value() != federal) || ($find("<%= rtbSSW.ClientID %>").get_value() != socialWages)
                                 || ($find("<%= rtbSSTW.ClientID %>").get_value() != socialTax) || ($find("<%= rtbMedWageTip.ClientID %>").get_value() != MedWages) || ($find("<%= rtbMedTaxWH.ClientID %>").get_value() != MedTax)
                                  || ($find("<%= rtbErLegalName.ClientID %>").get_value() != LegalName) || ($find("<%= rtbCntrlNo.ClientID %>").get_value() != ErControlNumber) || ($find("<%= rtbLocAddress.ClientID %>").get_value() != ErLocationAddress)
                                   || ($find("<%= rtbDelAddress.ClientID %>").get_value() != ErDeliveryAddress) || ($find("<%= rtbCity.ClientID %>").get_value() != ErCity) || ($find("<%= rtbState.ClientID %>").get_value() != ErState)
                                    || ($find("<%= rtbZip.ClientID %>").get_value() != ErZip) || ($find("<%= rtbLastName.ClientID %>").get_value() != LastName) || ($find("<%= rtbSuffix.ClientID %>").get_value() != EeSuffix)
                                     || ($find("<%= rtbFirstName.ClientID %>").get_value() != ee_first_name) || ($find("<%= rtbInitial.ClientID %>").get_value() != ee_middle_initial)
                                      || ($find("<%= rtbEmpLocAdd.ClientID %>").get_value() != ee_location_address) || ($find("<%= rtbEmpDelAdd.ClientID %>").get_value() != ee_delivery_address)
                                       || ($find("<%= rtbEmpCity.ClientID %>").get_value() != ee_city) || ($find("<%= rtbEmpState.ClientID %>").get_value() != ee_state) || ($find("<%= rtbEmpZip.ClientID %>").get_value() != ee_zip)
                                        || ($find("<%= rtbEmpExtn.ClientID %>").get_value() != ee_zip_extn) || ($find("<%= rtbAllocTips.ClientID %>").get_value() != box_08_alloc_tips)
                                         || ($find("<%= rtbAEP.ClientID %>").get_value() != box_09_eic_tax) || ($find("<%= rtbDepCB.ClientID %>").get_value() != box_10_dep_care) || ($find("<%= rtbNqPlans.ClientID %>").get_value() != box_11_nonqual_plan)
                                          || ($find("<%= rtbSST.ClientID %>").get_value() != box_07_ss_tips) || (document.getElementById("<%=cbStatEmpFlag.ClientID %>").checked != box_13_stat_emp_flag) || (document.getElementById("<%=cbRetFlag.ClientID %>").checked != box_13_retire_flag)
                                            || (document.getElementById("<%=cb3rdPtySick.ClientID %>").checked != box_13_3rd_pty_sick)) {

                    alert("Please Update or Cancel changes")
                }
                else {
                    NextPrevmethodCalled = "N";
                    w2PrintsMethodCalled = "Y";
                    PageMethods.GetNextPrevW2Prints("NEXT", $find("<%= rtbW2TaxYear.ClientID %>").get_value(), document.getElementById("<%=hfW2printsID.ClientID%>").value, document.getElementById("<%=hfSortOrder.ClientID%>").value, GetNextPrevW2PrintsSuccess, GetNextPrevW2PrintsFailure);
                }
                return false;
            }


            function BindW2Prints(sender, args) {
                $find("<%=ralpW2Prints.ClientID %>").show("<%=tblW2PrintCorrection.ClientID %>");
                PageMethods.GetW2Prints($find("rtbW2PrintId").get_value(), $find("<%= rtbW2TaxYear.ClientID %>").get_value(), $find("rcbRecordType").get_value(), $find("<%= rtbGroupNumber.ClientID %>").get_value(), $find("<%=rtbEmpSocSecNo.ClientID %>").get_value(), $find("<%=rcbW2PrintStatus.ClientID %>").get_value(), $find("<%=rtbEIN.ClientID %>").get_value(), GetW2PrintsSuccess, GetW2PrintsFailure)
                return false;
            }




            function GetW2PrintsSuccess(result) {
                if (result["ErrMsg"] == "SUCCESS") {
                    if (result["w2_print_id"] == "") {
                        $find("<%=ralpW2Prints.ClientID %>").hide("<%=tblW2PrintCorrection.ClientID %>");
                        alert("No Records Found");
                        BindEmptyW2Prints();
                        BindEmptyW2PrintBox12();
                        BindEmptyW2PrintBox14();
                        BindEmptyW2PrintStateTaxDetails();
                        BindEmptyW2PrintLocalTaxDetails();
                        $telerik.findElement(document, "rbUpdate").style.display = 'none';
                        $telerik.findElement(document, "rbUpdateCancel").style.display = 'none';
                        $telerik.findElement(document, "rbDelete").style.display = 'none';
                        $telerik.findElement(document, "imgPrevRec").style.display = "none";
                        $telerik.findElement(document, "imgNextRec").style.display = "none";
                        document.getElementById("<%= hfW2printsID.ClientID %>").value = "";
                        return false;
                    }
                    else {
                        document.getElementById("<%= hfW2printsID.ClientID %>").value = result["w2_print_id"];
                        $find("<%= rtbW2PrintId.ClientID %>").set_value(result["w2_print_id"]);
                        w2_print_id = result["w2_print_id"]

                        $find("<%= rtbW2TaxYear.ClientID %>").set_value(result["w2_tax_year"]);
                        w2_tax_year = result["w2_tax_year"];
                        $find("<%= rcbRecordType.ClientID %>").set_text(result["record_type"]);
                        record_tyoe = result["record_type"];
                        $find("<%= rtbGroupNumber.ClientID %>").set_value(result["group_number"]);
                        grp_num = result["group_number"];
                        $find("<%= rtbEmpSocSecNo.ClientID %>").set_value(result["emp_ssn"]);
                        ssn = result["emp_ssn"];
                        $find("<%= rtbWTO.ClientID %>").set_value(result["box_01_fit_wages"]);
                        WagesTips = result["box_01_fit_wages"].replace(/,/g, "");
                        $find("<%= rtbFIT.ClientID %>").set_value(result["box_02_fit_tax"]);
                        federal = result["box_02_fit_tax"].replace(/,/g, "");
                        $find("<%= rcbW2PrintStatus.ClientID %>").set_text(result["w2_print_status"]);
                        w2_print_status = result["w2_print_status"];
                        $find("<%= rtbEIN.ClientID %>").set_value(result["er_ein"]);
                        ein = result["er_ein"];
                        $find("<%= rtbSSW.ClientID %>").set_value(result["box_03_fica_wages"]);
                        socialWages = result["box_03_fica_wages"].replace(/,/g, "");
                        $find("<%= rtbSSTW.ClientID %>").set_value(result["box_04_fica_tax"]);
                        socialTax = result["box_04_fica_tax"].replace(/,/g, "");
                        $find("<%= rtbMedWageTip.ClientID %>").set_value(result["box_05_medi_wages"]);
                        MedWages = result["box_05_medi_wages"].replace(/,/g, "");
                        $find("<%= rtbMedTaxWH.ClientID %>").set_value(result["box_06_medi_tax"]);
                        MedTax = result["box_06_medi_tax"].replace(/,/g, "");
                        $find("<%= rtbErLegalName.ClientID %>").set_value(result["er_legal_name"]);
                        LegalName = result["er_legal_name"];
                        $find("<%= rtbCntrlNo.ClientID %>").set_value(result["control_number"]);
                        ErControlNumber = result["control_number"]
                        if (result["er_location_address"] != "")
                            $find("<%= rtbLocAddress.ClientID %>").set_value(result["er_location_address"]);
                        else
                            $find("<%= rtbLocAddress.ClientID %>").set_value("");

                        ErLocationAddress = result["er_location_address"];
                        $find("<%= rtbDelAddress.ClientID %>").set_value(result["er_delivery_address"]);
                        ErDeliveryAddress = result["er_delivery_address"];
                        $find("<%= rtbCity.ClientID %>").set_value(result["er_city"]);
                        ErCity = result["er_city"];
                        $find("<%= rtbState.ClientID %>").set_value(result["er_state"]);
                        ErState = result["er_state"];
                        $find("<%= rtbZip.ClientID %>").set_value(result["er_zip"]);
                        ErZip = result["er_zip"];
                        $find("<%= rtbLastName.ClientID %>").set_value(result["ee_last_name"]);
                        LastName = result["ee_last_name"];
                        if (result["ee_suffix"] != "")
                            $find("<%= rtbSuffix.ClientID %>").set_value(result["ee_suffix"]);
                        else
                            $find("<%= rtbSuffix.ClientID %>").set_value("");
                        EeSuffix = result["ee_suffix"];
                        $find("<%= rtbFirstName.ClientID %>").set_value(result["ee_first_name"]);
                        ee_first_name = result["ee_first_name"];
                        if (result["ee_middle_initial"] != "")
                            $find("<%= rtbInitial.ClientID %>").set_value(result["ee_middle_initial"]);
                        else
                            $find("<%= rtbInitial.ClientID %>").set_value("");
                        ee_middle_initial = result["ee_middle_initial"];
                        if (result["ee_location_address"] != "")
                            $find("<%= rtbEmpLocAdd.ClientID %>").set_value(result["ee_location_address"]);
                        else
                            $find("<%= rtbEmpLocAdd.ClientID %>").set_value("");
                        ee_location_address = result["ee_location_address"];
                        $find("<%= rtbEmpDelAdd.ClientID %>").set_value(result["ee_delivery_address"]);
                        ee_delivery_address = result["ee_delivery_address"];
                        $find("<%= rtbEmpCity.ClientID %>").set_value(result["ee_city"]);
                        ee_city = result["ee_city"];
                        $find("<%= rtbEmpState.ClientID %>").set_value(result["ee_state"]);
                        ee_state = result["ee_state"];
                        $find("<%= rtbEmpZip.ClientID %>").set_value(result["ee_zip"]);
                        ee_zip = result["ee_zip"];
                        if (result["ee_zip_extn"] != "")
                            $find("<%= rtbEmpExtn.ClientID %>").set_value(result["ee_zip_extn"]);
                        else
                            $find("<%= rtbEmpExtn.ClientID %>").set_value("");
                        ee_zip_extn = result["ee_zip_extn"];
                        $find("<%= rtbAllocTips.ClientID %>").set_value(result["box_08_alloc_tips"]);
                        box_08_alloc_tips = result["box_08_alloc_tips"].replace(/,/g, "");
                        $find("<%= rtbAEP.ClientID %>").set_value(result["box_09_eic_tax"]);
                        box_09_eic_tax = result["box_09_eic_tax"].replace(/,/g, "");
                        $find("<%= rtbDepCB.ClientID %>").set_value(result["box_10_dep_care"]);
                        box_10_dep_care = result["box_10_dep_care"].replace(/,/g, "");
                        $find("<%= rtbNqPlans.ClientID %>").set_value(result["box_11_nonqual_plan"]);
                        box_11_nonqual_plan = result["box_11_nonqual_plan"].replace(/,/g, "");
                        $find("<%= rtbSST.ClientID %>").set_value(result["box_07_ss_tips"]);
                        box_07_ss_tips = result["box_07_ss_tips"].replace(/,/g, "");

                        if (result["box_13_stat_emp_flag"] == "Y") {
                            document.getElementById("<%=cbStatEmpFlag.ClientID %>").checked = true;
                            box_13_stat_emp_flag = true;
                        }

                        else {
                            document.getElementById("<%=cbStatEmpFlag.ClientID %>").checked = false;
                            box_13_stat_emp_flag = false;
                        }



                        if (result["box_13_retire_flag"] == "Y") {
                            document.getElementById("<%=cbRetFlag.ClientID %>").checked = true;
                            box_13_retire_flag = true;
                        }
                        else {
                            document.getElementById("<%=cbRetFlag.ClientID %>").checked = false;
                            box_13_retire_flag = false;
                        }


                        if (result["box_13_3rd_pty_sick"] == "Y") {
                            document.getElementById("<%=cb3rdPtySick.ClientID %>").checked = true;
                            box_13_3rd_pty_sick = true;
                        }
                        else {
                            document.getElementById("<%=cb3rdPtySick.ClientID %>").checked = false;
                            box_13_3rd_pty_sick = false;
                        }



                        if (document.getElementById("<%= hfW2printsID.ClientID %>").value != "") {
                            PageMethods.BindW2PrintBox12(document.getElementById("<%= hfW2printsID.ClientID %>").value,
                                                  $find("<%= rgBox12.ClientID%>").get_masterTableView().get_sortExpressions().toString(),
                                                  $find("<%= rgBox12.ClientID%>").get_masterTableView().get_filterExpressions().toList()
                                                  , BindW2PrintBox12Success, BindW2PrintsFailure)
                            $telerik.findElement(document, "rbUpdate").style.display = '';
                            $telerik.findElement(document, "rbUpdateCancel").style.display = '';
                            $telerik.findElement(document, "rbDelete").style.display = '';
                            document.getElementById("<%=rtbW2PrintId.ClientID %>").readOnly = true
                        }
                        else {
                            BindEmptyW2PrintBox12();
                        }
                    }
                }
                else {
                    alert(result);
                    $find("<%=ralpW2Prints.ClientID %>").hide("<%=tblW2PrintCorrection.ClientID %>");
                    return false;
                }
                return false;
            }

            function GetW2PrintsFailure(result) {
                alert(result.get_message());
                $find("<%=ralpW2Prints.ClientID %>").hide("<%=tblW2PrintCorrection.ClientID %>");
            }


            function BindEmptyW2Prints() {
                $find("<%= rtbW2PrintId.ClientID %>").set_value("");
                $find("<%= rtbW2TaxYear.ClientID %>").set_value("");
                $find("<%= rcbRecordType.ClientID %>").set_text("");
                $find("<%= rtbGroupNumber.ClientID %>").set_value("");
                $find("<%= rtbEmpSocSecNo.ClientID %>").set_value("");
                $find("<%= rtbWTO.ClientID %>").set_value("");
                $find("<%= rtbFIT.ClientID %>").set_value("");
                $find("<%= rcbW2PrintStatus.ClientID %>").set_text("");
                $find("<%= rtbEIN.ClientID %>").set_value("");
                $find("<%= rtbSSW.ClientID %>").set_value("");
                $find("<%= rtbSSTW.ClientID %>").set_value("");
                $find("<%= rtbMedWageTip.ClientID %>").set_value("");
                $find("<%= rtbMedTaxWH.ClientID %>").set_value("");
                $find("<%= rtbErLegalName.ClientID %>").set_value("");
                $find("<%= rtbCntrlNo.ClientID %>").set_value("");
                $find("<%= rtbLocAddress.ClientID %>").set_value("");
                $find("<%= rtbDelAddress.ClientID %>").set_value("");
                $find("<%= rtbCity.ClientID %>").set_value("");
                $find("<%= rtbState.ClientID %>").set_value("");
                $find("<%= rtbZip.ClientID %>").set_value("");
                $find("<%= rtbLastName.ClientID %>").set_value("");
                $find("<%= rtbSuffix.ClientID %>").set_value("");
                $find("<%= rtbFirstName.ClientID %>").set_value("");
                $find("<%= rtbInitial.ClientID %>").set_value("");
                $find("<%= rtbEmpLocAdd.ClientID %>").set_value("");
                $find("<%= rtbEmpDelAdd.ClientID %>").set_value("");
                $find("<%= rtbEmpCity.ClientID %>").set_value("");
                $find("<%= rtbEmpState.ClientID %>").set_value("");
                $find("<%= rtbEmpZip.ClientID %>").set_value("");
                $find("<%= rtbEmpExtn.ClientID %>").set_value("");
                $find("<%= rtbAllocTips.ClientID %>").set_value("");
                $find("<%= rtbAEP.ClientID %>").set_value("");
                $find("<%= rtbDepCB.ClientID %>").set_value("");
                $find("<%= rtbNqPlans.ClientID %>").set_value("");
                $find("<%= rtbSST.ClientID %>").set_value("");
                document.getElementById("<%=cbStatEmpFlag.ClientID %>").checked = false;
                document.getElementById("<%=cbRetFlag.ClientID %>").checked = false;
                document.getElementById("<%=cb3rdPtySick.ClientID %>").checked = false;
                document.getElementById("<%=rtbW2PrintId.ClientID %>").readOnly = false;
            }


            function rbUpdate_OnClientClicking(sender, args) {
                if (!Page_ClientValidate("valW2Prints")) {
                    return false;
                }
                $find("<%=ralpW2Prints.ClientID %>").show("<%=tblW2PrintCorrection.ClientID %>");
                var UpdMode;
                if (document.getElementById("<%=hfW2printsID.ClientID %>").value != "") {
                    UpdMode = "UPDATE";
                }
                ReturnValues(document.getElementById("<%=hfW2printsID.ClientID %>").value, UpdMode);
                return false;
            }


            function ReturnValues(Ret_w2_print_id, Ret_Mode) {
                var Ret_w2_tax_year = $find("<%= rtbW2TaxYear.ClientID %>").get_value();
                var Ret_record_type = $find("<%= rcbRecordType.ClientID %>").get_text();
                var Ret_group_number = $find("<%= rtbGroupNumber.ClientID %>").get_value();
                var Ret_emp_ssn = $find("<%= rtbEmpSocSecNo.ClientID %>").get_value();
                var Ret_er_ein = $find("<%= rtbEIN.ClientID %>").get_value();
                var Ret_box_01_fit_wages = $find("<%= rtbWTO.ClientID %>").get_value();
                var Ret_box_02_fit_tax = $find("<%= rtbFIT.ClientID %>").get_value();
                var Ret_w2_print_status = $find("<%= rcbW2PrintStatus.ClientID %>").get_text();
                var Ret_box_03_fica_wages = $find("<%= rtbSSW.ClientID %>").get_value();
                var Ret_box_04_fica_tax = $find("<%= rtbSSTW.ClientID %>").get_value();
                var Ret_box_05_medi_wages = $find("<%= rtbMedWageTip.ClientID %>").get_value();
                var Ret_box_06_medi_tax = $find("<%= rtbMedTaxWH.ClientID %>").get_value();
                var Ret_er_legal_name = $find("<%= rtbErLegalName.ClientID %>").get_value();
                var Ret_control_number = $find("<%= rtbCntrlNo.ClientID %>").get_value();
                var Ret_er_location_address = $find("<%= rtbLocAddress.ClientID %>").get_value();
                var Ret_er_delivery_address = $find("<%= rtbDelAddress.ClientID %>").get_value();
                var Ret_er_city = $find("<%= rtbCity.ClientID %>").get_value();
                var Ret_er_state = $find("<%= rtbState.ClientID %>").get_value();
                var Ret_er_zip = $find("<%= rtbZip.ClientID %>").get_value();
                var Ret_ee_last_name = $find("<%= rtbLastName.ClientID %>").get_value();
                var Ret_ee_suffix = $find("<%= rtbSuffix.ClientID %>").get_value();
                var Ret_ee_first_name = $find("<%= rtbFirstName.ClientID %>").get_value();
                var Ret_ee_middle_initial = $find("<%= rtbInitial.ClientID %>").get_value();
                var Ret_ee_location_address = $find("<%= rtbEmpLocAdd.ClientID %>").get_value();
                var Ret_ee_delivery_address = $find("<%= rtbEmpDelAdd.ClientID %>").get_value();
                var Ret_ee_city = $find("<%= rtbEmpCity.ClientID %>").get_value();
                var Ret_ee_state = $find("<%= rtbEmpState.ClientID %>").get_value();
                var Ret_ee_zip = $find("<%= rtbEmpZip.ClientID %>").get_value();
                var Ret_ee_zip_extn = $find("<%= rtbEmpExtn.ClientID %>").get_value();
                var Ret_box_07_ss_tips = $find("<%= rtbSST.ClientID %>").get_value();
                var Ret_box_08_alloc_tips = $find("<%= rtbAllocTips.ClientID %>").get_value();
                var Ret_box_09_eic_tax = $find("<%= rtbAEP.ClientID %>").get_value();
                var Ret_box_10_dep_care = $find("<%= rtbDepCB.ClientID %>").get_value();
                var Ret_box_11_nonqual_plan = $find("<%= rtbNqPlans.ClientID %>").get_value();
                var Ret_box_13_stat_emp_flag = ((document.getElementById("<%= cbStatEmpFlag.ClientID %>").checked == true) ? "Y" : "N");
                var Ret_box_13_retire_flag = ((document.getElementById("<%= cbRetFlag.ClientID %>").checked == true) ? "Y" : "N");
                var Ret_box_13_3rd_pty_sick = ((document.getElementById("<%= cb3rdPtySick.ClientID %>").checked == true) ? "Y" : "N");
                PageMethods.ManageW2Prints(Ret_w2_print_id, Ret_Mode, Ret_w2_tax_year, Ret_record_type, Ret_group_number, Ret_emp_ssn,
                                           Ret_er_ein, Ret_box_01_fit_wages, Ret_box_02_fit_tax, Ret_w2_print_status,
                                             Ret_box_03_fica_wages, Ret_box_04_fica_tax, Ret_box_05_medi_wages, Ret_box_06_medi_tax,
                                             Ret_er_legal_name, Ret_control_number, Ret_er_location_address, Ret_er_delivery_address,
                                              Ret_er_city, Ret_er_state, Ret_er_zip, Ret_ee_last_name, Ret_ee_suffix, Ret_ee_first_name, Ret_ee_middle_initial, Ret_ee_location_address,
                                              Ret_ee_delivery_address, Ret_ee_city, Ret_ee_state, Ret_ee_zip, Ret_ee_zip_extn,
                                                Ret_box_07_ss_tips, Ret_box_08_alloc_tips, Ret_box_09_eic_tax, Ret_box_10_dep_care,
                                                 Ret_box_11_nonqual_plan, Ret_box_13_stat_emp_flag, Ret_box_13_retire_flag, Ret_box_13_3rd_pty_sick, ManageW2PrintsSuccess, ManageW2PrintsFailure);

            }

            function ManageW2PrintsSuccess(result) {
                if (result.split("|")[0] == "SUCCESS") {
                    document.getElementById("<%= hfW2printsID.ClientID %>").value = result.split("|")[1];
                    BindW2Prints();
                    $find("<%=ralpW2Prints.ClientID %>").hide("<%=tblW2PrintCorrection.ClientID %>");
                }
                else if (result.split("|")[0] == "ERROR") {
                    $find("<%=ralpW2Prints.ClientID %>").hide("<%=tblW2PrintCorrection.ClientID %>");
                    alert(result.split("|")[1]);
                }
                $find("<%=ralpW2Prints.ClientID %>").hide("<%=tblW2PrintCorrection.ClientID %>");
            }

            function ManageW2PrintsFailure(result) {
                $find("<%=ralpW2Prints.ClientID %>").hide("<%=tblW2PrintCorrection.ClientID %>");
                alert(result.get_message());
            }

            function rbUpdateCancel_OnClientClicking(sender, args) {
                $find("<%=ralpW2Prints.ClientID %>").show("<%=tblW2PrintCorrection.ClientID %>")
                PageMethods.GetW2Prints($find("rtbW2PrintId").get_value(), "", "", "", "", "", "", GetW2PrintsSuccess, GetW2PrintsFailure)
                return false;
            }
            function rbDelete_OnClientClicking(sender, args) {
                if (confirm("Are you sure you want to delete this W2_prints?") == true) {
                    $find("<%=ralpW2Prints.ClientID %>").show("<%=tblW2PrintCorrection.ClientID %>");
                    PageMethods.ManageW2Prints(document.getElementById("<%=hfW2printsID.ClientID %>").value, "DELETE", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "",
                     "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", ManageW2PrintsSuccess, ManageW2PrintsFailure);
                }
                args.set_cancel(true);
            }
            //--------------------------- W2 Prints Ends-----------------------------------//

            //-------------------------- Grid Controls Starts ------------------------------ //
            function rgBox12_OnGridCreated(sender, args) {
                var BrowserWinHeight;

                if (typeof (window.innerWidth) == 'number') {
                    //Non-IE                  
                    BrowserWinHeight = window.innerHeight;
                } else if (document.documentElement && (document.documentElement.clientWidth || document.documentElement.clientHeight)) {
                    //IE 6+ in 'standards compliant mode'                   
                    BrowserWinHeight = document.documentElement.clientHeight;
                } else if (document.body && (document.body.clientWidth || document.body.clientHeight)) {
                    //IE 4 compatible                  
                    BrowserWinHeight = document.body.clientHeight;
                }


                BrowserWinHeight = BrowserWinHeight - 1000;
                var decidedHt = BrowserWinHeight * 0.5;
                var scrollArea = sender.GridDataDiv;
                var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                if (decidedHt < 50)
                    decidedHt = 50;

                if (scrollArea != null) {
                    if (decidedHt > dataHeight) {
                        scrollArea.style.height = dataHeight + 17 + "px";
                        sender.GridHeaderDiv.style.marginRight = "0px";
                        sender.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                    }
                    else {
                        scrollArea.style.height = decidedHt + "px";
                        sender.GridHeaderDiv.style.marginRight = "17px";
                        sender.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                    }
                }
            }

            function BindEmptyW2PrintBox12() {
                var rgBox12 = $find("<%= rgBox12.ClientID %>").get_masterTableView();
                rgBox12.clearSelectedItems();
                rgBox12.set_dataSource(new Array());
                rgBox12.dataBind();
                rgBox12_OnGridCreated($find("<%= rgBox12.ClientID %>"), '');
            }

            function BindW2PrintBox12Success(W2Printbox12List) {
                var rgBox12 = $find("<%= rgBox12.ClientID%>").get_masterTableView();
                if (W2Printbox12List.length > 0) {
                    if (W2Printbox12List[0].ErrMsg == "SUCCESS") {
                        rgBox12.set_virtualItemCount(W2Printbox12List[0].rows_count);
                        rgBox12.set_dataSource(W2Printbox12List);
                        rgBox12.dataBind();
                        rgBox12_OnGridCreated($find("<%= rgBox12.ClientID %>"), '');
                        if (rgBox12.get_selectedItems().length == 0 || Mode == "DELETE")
                            rgBox12.selectItem(rgBox12.get_dataItems()[0].get_element());
                    }
                    else {
                        alert(W2Printbox12List[0].ErrMsg);

                    }
                }
                else {
                    BindEmptyW2PrintBox12();
                }
                selFirstBox12 = "Y";
                if (document.getElementById("<%= hfW2printsID.ClientID %>").value != "") {
                    PageMethods.BindW2PrintBox14(document.getElementById("<%= hfW2printsID.ClientID %>").value,
                                                  $find("<%= rgBox14.ClientID%>").get_masterTableView().get_sortExpressions().toString(),
                                                  $find("<%= rgBox14.ClientID%>").get_masterTableView().get_filterExpressions().toList()
                                                  , BindW2PrintBox14Success, BindW2PrintsFailure);
                }
                else {
                    BindEmptyW2PrintBox14();
                }
            }

            function BindW2PrintsFailure(result) {
                $find("<%=ralpW2Prints.ClientID %>").hide("<%=tblW2PrintCorrection.ClientID %>");
                alert(result.get_message());
            }

            function BindW2PrintBox14Success(W2Printbox14List) {
                var rgBox14 = $find("<%= rgBox14.ClientID%>").get_masterTableView();
                if (W2Printbox14List.length > 0) {
                    if (W2Printbox14List[0].ErrMsg == "SUCCESS") {
                        rgBox14.set_virtualItemCount(W2Printbox14List[0].rows_count);
                        rgBox14.set_dataSource(W2Printbox14List);
                        rgBox14.dataBind();
                        rgBox12_OnGridCreated($find("<%= rgBox14.ClientID %>"), '');
                        if (rgBox14.get_selectedItems().length == 0 || Mode == "DELETE")
                            rgBox14.selectItem(rgBox14.get_dataItems()[0].get_element());

                    }
                    else {
                        alert(W2Printbox14List[0].ErrMsg);
                    }
                }
                else {
                    BindEmptyW2PrintBox14();
                }
                if (document.getElementById("<%= hfW2printsID.ClientID %>").value != "") {
                    PageMethods.BindW2PrintStateTaxDetails(document.getElementById("<%= hfW2printsID.ClientID %>").value,
                                                  $find("<%= rgStateTaxDetails.ClientID%>").get_masterTableView().get_sortExpressions().toString(),
                                                  $find("<%= rgStateTaxDetails.ClientID%>").get_masterTableView().get_filterExpressions().toList()
                                                  , BindW2PrintStateSuccess, BindW2PrintsFailure);
                }
                else {
                    BindEmptyW2PrintStateTaxDetails();
                }
            }

            function BindEmptyW2PrintBox14() {
                var rgBox14 = $find("<%= rgBox14.ClientID %>").get_masterTableView();
                rgBox14.clearSelectedItems();
                rgBox14.set_dataSource(new Array());
                rgBox14.dataBind();
                rgBox12_OnGridCreated($find("<%= rgBox14.ClientID %>"), '');
            }

            function BindW2PrintStateSuccess(W2PrintStateTaxDetailsList) {
                var rgStateTaxDetails = $find("<%= rgStateTaxDetails.ClientID%>").get_masterTableView();
                if (W2PrintStateTaxDetailsList.length > 0) {
                    if (W2PrintStateTaxDetailsList[0].ErrMsg == "SUCCESS") {
                        rgStateTaxDetails.set_virtualItemCount(W2PrintStateTaxDetailsList[0].rows_count);
                        rgStateTaxDetails.set_dataSource(W2PrintStateTaxDetailsList);
                        rgStateTaxDetails.dataBind();
                        rgBox12_OnGridCreated($find("<%= rgStateTaxDetails.ClientID %>"), '');
                        if (rgStateTaxDetails.get_selectedItems().length == 0 || Mode == "DELETE")
                            rgStateTaxDetails.selectItem(rgStateTaxDetails.get_dataItems()[0].get_element());

                    }
                    else {
                        alert(W2PrintStateTaxDetailsList[0].ErrMsg);
                    }
                }
                else {
                    BindEmptyW2PrintStateTaxDetails();
                }
                if (document.getElementById("<%= hfW2printsID.ClientID %>").value != "") {
                    PageMethods.BindW2PrintLocalTaxDetails(document.getElementById("<%= hfW2printsID.ClientID %>").value,
                                                  $find("<%= rgLocalTaxDetails.ClientID%>").get_masterTableView().get_sortExpressions().toString(),
                                                  $find("<%= rgLocalTaxDetails.ClientID%>").get_masterTableView().get_filterExpressions().toList()
                                                  , BindW2PrintLocalSuccess, BindW2PrintsFailure);
                }
                else {
                    BindEmptyW2PrintLocalTaxDetails();
                }
            }



            function BindEmptyW2PrintStateTaxDetails() {
                var rgStateTaxDetails = $find("<%= rgStateTaxDetails.ClientID %>").get_masterTableView();
                rgStateTaxDetails.clearSelectedItems();
                rgStateTaxDetails.set_dataSource(new Array());
                rgStateTaxDetails.dataBind();
                rgBox12_OnGridCreated($find("<%= rgStateTaxDetails.ClientID %>"), '');
            }

            function BindW2PrintLocalSuccess(W2PrintLocalTaxDetailsList) {
                var rgLocalTaxDetails = $find("<%= rgLocalTaxDetails.ClientID%>").get_masterTableView();
                if (W2PrintLocalTaxDetailsList.length > 0) {
                    if (W2PrintLocalTaxDetailsList[0].ErrMsg == "SUCCESS") {
                        rgLocalTaxDetails.set_virtualItemCount(W2PrintLocalTaxDetailsList[0].rows_count);
                        rgLocalTaxDetails.set_dataSource(W2PrintLocalTaxDetailsList);
                        rgLocalTaxDetails.dataBind();
                        rgBox12_OnGridCreated($find("<%= rgLocalTaxDetails.ClientID %>"), '');
                        if (rgLocalTaxDetails.get_selectedItems().length == 0 || Mode == "DELETE")
                            rgLocalTaxDetails.selectItem(rgLocalTaxDetails.get_dataItems()[0].get_element());

                        if (NextPrevmethodCalled == "Y")
                            PageMethods.GetNextPrevW2Prints("SELECT", $find("<%= rtbW2TaxYear.ClientID %>").get_value(), document.getElementById("<%=hfW2printsID.ClientID%>").value, document.getElementById("<%=hfSortOrder.ClientID%>").value, GetNextPrevW2PrintsSuccess, GetNextPrevW2PrintsFailure);
                    }
                    else {
                        alert(W2PrintLocalTaxDetailsList[0].ErrMsg);
                    }
                }
                else {
                    BindEmptyW2PrintLocalTaxDetails();
                    if (NextPrevmethodCalled == "Y") {
                        PageMethods.GetNextPrevW2Prints("SELECT", $find("<%= rtbW2TaxYear.ClientID %>").get_value(), document.getElementById("<%=hfW2printsID.ClientID%>").value, document.getElementById("<%=hfSortOrder.ClientID%>").value, GetNextPrevW2PrintsSuccess, GetNextPrevW2PrintsFailure);
                    }
                }
                $find("<%=ralpW2Prints.ClientID %>").hide("<%=tblW2PrintCorrection.ClientID %>");
            }


            function BindEmptyW2PrintLocalTaxDetails() {
                var rgLocalTaxDetails = $find("<%= rgLocalTaxDetails.ClientID %>").get_masterTableView();
                rgLocalTaxDetails.clearSelectedItems();
                rgLocalTaxDetails.set_dataSource(new Array());
                rgLocalTaxDetails.dataBind();
                rgBox12_OnGridCreated($find("<%= rgLocalTaxDetails.ClientID %>"), '');
            }

            function rgBox12_OnCommand(sender, args) {
                args.set_cancel(true);
                if (document.getElementById("<%= hfW2printsID.ClientID %>").value == "") {
                    alert("Please select a W2 Print");
                }

                else {
                    if (args.get_commandName() == "Filter" || args.get_commandName() == "Sort") {
                        BindW2Prints();
                    }
                    if (args.get_commandName() == "Edit") {
                        document.getElementById("<%=hfBox12Id.ClientID %>").value = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("w2_print_box12_id");
                        sender.get_masterTableView().selectItem(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].get_element());
                        $find("<%= rtbBox12Code.ClientID %>").set_value(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("box_code"));
                        $find("<%= rtbBox12Amount.ClientID %>").set_value(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("box_amount"));
                        $find("<%= rwBox12.ClientID%>").set_title("Edit Box 12 - Code : " + sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("box_code"));
                        $find("<%=rwBox12.ClientID%>").show();
                        $find("<%= rtbBox12Code.ClientID%>").focus();
                        return false;
                    }
                    if (args.get_commandName() == "Delete") {
                        Mode = "DELETE";
                        sender.get_masterTableView().selectItem(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].get_element());
                        if (confirm("Are you sure you want to delete this Box12 Detail - " + sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("box_code") + "?")) {
                            document.getElementById("<%= hfBox12Id.ClientID%>").value = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("w2_print_box12_id");
                            PageMethods.ManageBox12(Mode, document.getElementById("<%= hfW2printsID.ClientID%>").value, document.getElementById("<%= hfBox12Id.ClientID%>").value, "", "", ManageBox12Success, ManageBox12Failure)
                        }
                    }
                }
                return false;
            }

            function rgBox14_OnCommand(sender, args) {
                args.set_cancel(true);
                if (document.getElementById("<%= hfW2printsID.ClientID %>").value == "") {
                    alert("Please select a W2 Print");
                }

                else {
                    if (args.get_commandName() == "Filter" || args.get_commandName() == "Sort") {
                        BindW2Prints();
                    }
                    if (args.get_commandName() == "Edit") {
                        document.getElementById("<%=hfBox14Id.ClientID %>").value = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("w2_print_box14_id");
                        sender.get_masterTableView().selectItem(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].get_element());
                        $find("<%= rtbBox14PrintValue.ClientID %>").set_value(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("box_print_value"));
                        $find("<%= rtbBox14Code.ClientID %>").set_value(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("box_code"));
                        $find("<%= rtbBox14Amount.ClientID %>").set_value(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("box_amount"));
                        $find("<%= rwbox14.ClientID%>").set_title("Edit Box 14 - Print Value : " + sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("box_print_value"));
                        $find("<%= rwbox14.ClientID%>").show();
                        $find("<%= rtbBox14PrintValue.ClientID%>").focus();
                        return false;
                    }
                    if (args.get_commandName() == "Delete") {
                        Mode = "DELETE";
                        sender.get_masterTableView().selectItem(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].get_element());
                        if (confirm("Are you sure you want to delete this Box14 Detail - " + sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("box_code") + "?")) {
                            document.getElementById("<%= hfBox14Id.ClientID%>").value = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("w2_print_box14_id");
                            PageMethods.ManageBox14(Mode, document.getElementById("<%= hfW2printsID.ClientID%>").value, document.getElementById("<%= hfBox14Id.ClientID%>").value, "", "", "", ManageLocalTaxDetailsSuccess, ManageLocalTaxDetailsFailure)
                        }
                    }
                }
                return false;
            }

            function rgBox14_OnRowDataBound(sender, args) {
                if (document.getElementById("<%= hfBox14Id.ClientID%>").value == args.get_dataItem()["w2_print_box14_id"]) {
                    sender.get_masterTableView().selectItem(args.get_item().get_element());
                }
            }


            function rbBox14Save_OnClientClicking(sender, args) {
                if (!Page_ClientValidate("vgW2Prints14")) {
                    return false;
                }
                else {
                    $find("<%= ralpW2Prints.ClientID %>").show("<%= rwBox14.ClientID %>_C");
                    if (document.getElementById("<%=hfBox14Id.ClientID %>").value == "") {
                        Mode = "INSERT";
                        PageMethods.ManageBox14(Mode, document.getElementById("<%=hfW2printsID.ClientID %>").value, document.getElementById("<%=hfBox14Id.ClientID %>").value, $find("<%= rtbBox14PrintValue.ClientID %>").get_value(), $find("<%= rtbBox14Code.ClientID %>").get_value(), $find("<%= rtbBox14Amount.ClientID %>").get_value(), ManageBox14Success, ManageBox14Failure);
                    }

                    else {
                        Mode = "UPDATE";
                        PageMethods.ManageBox14(Mode, document.getElementById("<%=hfW2printsID.ClientID %>").value, document.getElementById("<%=hfBox14Id.ClientID %>").value, $find("<%= rtbBox14PrintValue.ClientID %>").get_value(), $find("<%= rtbBox14Code.ClientID %>").get_value(), $find("<%= rtbBox14Amount.ClientID %>").get_value(), ManageBox14Success, ManageBox14Failure);
                    }
                    return false;
                }
            }


            function ManageBox14Success(result) {
                if (result.split("|")[0] == "SUCCESS") {
                    document.getElementById("<%= hfBox14Id.ClientID%>").value = result.split("|")[1];
                    $find("<%= rwBox14.ClientID %>").close();
                    BindW2Prints();
                }
                else if (result.split("|")[0] == "ERROR") {
                    $find("<%= ralpW2Prints.ClientID %>").hide("<%= rwBox14.ClientID %>_C");
                    alert(result.split("|")[1]);
                }
                $find("<%= ralpW2Prints.ClientID %>").hide("<%= rwBox14.ClientID %>_C");
                return false;
            }

            function ManageBox14Failure(result) {
                $find("<%= ralpW2Prints.ClientID %>").hide("<%= rwBox14.ClientID %>_C");
                alert(result.get_message());
                return false;
            }


            function rgStateTaxDetails_OnCommand(sender, args) {
                args.set_cancel(true);
                if (document.getElementById("<%= hfW2printsID.ClientID %>").value == "") {
                    alert("Please select a W2 Print");
                }

                else {
                    if (args.get_commandName() == "Filter" || args.get_commandName() == "Sort") {
                        BindW2Prints();
                    }
                    if (args.get_commandName() == "Edit") {
                        document.getElementById("<%=hfStateTaxDetails.ClientID %>").value = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("w2_print_state_id");
                        sender.get_masterTableView().selectItem(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].get_element());
                        $find("<%= rtbStateTaxDetails.ClientID %>").set_value(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("state_code"));
                        $find("<%= rtbEmployeeStateIDNum.ClientID %>").set_value(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("state_id_number"));
                        $find("<%= rntbStateWagesTips.ClientID %>").set_value(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("state_wage"));
                        $find("<%= rntbStateIncomeTax.ClientID %>").set_value(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("state_tax"));
                        $find("<%= rwStateTaxDetails.ClientID%>").set_title("Edit State Tax Details - State : " + sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("state_code"));
                        $find("<%= rwStateTaxDetails.ClientID %>").show();
                        $find("<%= rtbStateTaxDetails.ClientID%>").focus();
                        return false;
                    }

                    if (args.get_commandName() == "Delete") {
                        Mode = "DELETE";
                        sender.get_masterTableView().selectItem(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].get_element());
                        if (confirm("Are you sure you want to delete this State Tax Detail - " + sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("state_code") + "?")) {
                            document.getElementById("<%= hfStateTaxDetails.ClientID%>").value = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("w2_print_state_id");
                            PageMethods.ManageStateTaxDetails(Mode, document.getElementById("<%= hfW2printsID.ClientID%>").value, document.getElementById("<%= hfStateTaxDetails.ClientID%>").value, "", "", "", "", ManageStateTaxDetailsSuccess, ManageStateTaxDetailsFailure)
                        }
                    }
                }
                return false;
            }

            function rgLocalTaxDetails_OnCommand(sender, args) {
                args.set_cancel(true);
                if (document.getElementById("<%= hfW2printsID.ClientID %>").value == "") {
                    alert("Please select a W2 Print");
                }

                else {
                    if (args.get_commandName() == "Filter" || args.get_commandName() == "Sort") {
                        BindW2Prints();
                    }
                    if (args.get_commandName() == "Edit") {
                        document.getElementById("<%=hfLocalTaxDetails.ClientID %>").value = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("w2_print_local_id");
                        sender.get_masterTableView().selectItem(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].get_element());
                        $find("<%= rntbLocalWage.ClientID %>").set_value(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("local_wage"));
                        $find("<%= rntbLocalIncomeTax.ClientID %>").set_value(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("local_tax"));
                        $find("<%= rtbLocalityName.ClientID %>").set_value(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("locality_name"));
                        $find("<%= rwLocalTaxDetails.ClientID%>").set_title("Edit Local Tax Details - Locality Name : " + sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("locality_name"));
                        $find("<%= rwLocalTaxDetails.ClientID %>").show();
                        $find("<%= rntbLocalWage.ClientID%>").focus();
                        return false;
                    }

                    if (args.get_commandName() == "Delete") {
                        Mode = "DELETE";
                        sender.get_masterTableView().selectItem(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].get_element());
                        if (confirm("Are you sure you want to delete this Local Tax Detail - " + sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("locality_name") + "?")) {
                            document.getElementById("<%= hfLocalTaxDetails.ClientID%>").value = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("w2_print_local_id");
                            PageMethods.ManageLocalTaxDetails(Mode, document.getElementById("<%= hfW2printsID.ClientID %>").value, document.getElementById("<%= hfLocalTaxDetails.ClientID %>").value, "", "", "", ManageStateTaxDetailsSuccess, ManageStateTaxDetailsFailure)

                        }
                    }
                }
                return false;
            }


            function rbLocalTaxDetailSave_OnclientClicking(sender, args) {
                if (!Page_ClientValidate("vgW2PrintsLocal")) {
                    return false;
                }
                else {
                    $find("<%= ralpW2Prints.ClientID %>").show("<%= rwLocalTaxDetails.ClientID %>_C");
                    if (document.getElementById("<%=hfLocalTaxDetails.ClientID %>").value == "") {
                        Mode = "INSERT";
                        PageMethods.ManageLocalTaxDetails(Mode, document.getElementById("<%=hfW2printsID.ClientID %>").value, document.getElementById("<%=hfLocalTaxDetails.ClientID %>").value, $find("<%= rntbLocalWage.ClientID %>").get_value(), $find("<%= rntbLocalIncomeTax.ClientID %>").get_value(), $find("<%= rtbLocalityName.ClientID %>").get_value(), ManageLocalTaxDetailsSuccess, ManageLocalTaxDetailsFailure)
                    }
                    else {
                        Mode = "UPDATE";
                        PageMethods.ManageLocalTaxDetails(Mode, document.getElementById("<%=hfW2printsID.ClientID %>").value, document.getElementById("<%=hfLocalTaxDetails.ClientID %>").value, $find("<%= rntbLocalWage.ClientID %>").get_value(), $find("<%= rntbLocalIncomeTax.ClientID %>").get_value(), $find("<%= rtbLocalityName.ClientID %>").get_value(), ManageLocalTaxDetailsSuccess, ManageLocalTaxDetailsFailure)
                    }
                    return false;
                }
            }

            function rgLocalTaxDetails_OnRowDataBound(sender, args) {
                if (document.getElementById("<%=hfLocalTaxDetails.ClientID %>").value == args.get_dataItem()["w2_print_box12_id"]) {
                    sender.get_masterTableView().selectItem(args.get_item().get_element());
                }
            }


            function ManageLocalTaxDetailsSuccess(retVal) {
                if (retVal.split("|")[0] == "SUCCESS") {
                    document.getElementById("<%=hfLocalTaxDetails.ClientID %>").value = retVal.split("|")[1]
                    $find("<%= rwLocalTaxDetails.ClientID %>").close();
                    BindW2Prints();
                }
                else {
                    if (retVal.split("|")[0] == "ERROR") {
                        alert(retVal.split("|")[1]);
                    }
                }
                $find("<%= ralpW2Prints.ClientID %>").hide("<%= rwLocalTaxDetails.ClientID %>_C");
                return false;
            }

            function ManageLocalTaxDetailsFailure(result) {
                $find("<%= ralpW2Prints.ClientID %>").hide("<%= rwLocalTaxDetails.ClientID %>_C");
                alert(result.get_message());
                return false;
            }


            function lnkBox12ShowHideFilter_OnClientClick(sender) {
                var rgBox12 = $find("<%= rgBox12.ClientID %>");
                if (sender.innerHTML == "Show Filter") {
                    if (document.getElementById("<%= hfW2printsID.ClientID%>").value == "") {
                        alert("Please select a W2 Print");
                        return false;
                    }
                    sender.innerHTML = "Hide Filter";
                    rgBox12.get_masterTableView().showFilterItem();
                    $telerik.findElement(rgBox12.get_element(), "lnkBox12ClearFilter").style.display = '';
                }
                else {
                    sender.innerHTML = "Show Filter";
                    rgBox12.get_masterTableView().hideFilterItem();
                    $telerik.findElement(rgBox12.get_element(), "lnkBox12ClearFilter").style.display = "none";
                    ClearFilterBox12();
                }
                return false;
            }

            function ClearFilterBox12() {
                var rgBox12 = $find("<%= rgBox12.ClientID %>");
                var filterRow = $telerik.$(rgBox12.get_element()).find(".rgFilterRow");
                rgBox12.get_masterTableView().get_filterExpressions().clear();
                $telerik.findElement(filterRow[0], "box_code").value = "";
                $telerik.findElement(filterRow[0], "box_amount").value = "";
                BindW2Prints();
            }

            function lnkBox12ClearFilter_OnClientClick(sender) {
                ClearFilterBox12();
                return false;
            }


            function lnkBox14ShowHideFilter_OnClientClick(sender) {
                var rgBox14 = $find("<%= rgBox14.ClientID %>");
                if (sender.innerHTML == "Show Filter") {
                    if (document.getElementById("<%= hfW2printsID.ClientID%>").value == "") {
                        alert("Please select a W2 Print");
                        return false;
                    }
                    sender.innerHTML = "Hide Filter";
                    rgBox14.get_masterTableView().showFilterItem();
                    $telerik.findElement(rgBox14.get_element(), "lnkBox14ClearFilter").style.display = '';
                }
                else {
                    sender.innerHTML = "Show Filter";
                    rgBox14.get_masterTableView().hideFilterItem();
                    $telerik.findElement(rgBox14.get_element(), "lnkBox14ClearFilter").style.display = "none";
                    ClearFilterBox14();
                }
                return false;
            }



            function ClearFilterBox14() {
                var rgBox14 = $find("<%= rgBox14.ClientID %>");
                var filterRow = $telerik.$(rgBox14.get_element()).find(".rgFilterRow");
                rgBox14.get_masterTableView().get_filterExpressions().clear();
                $telerik.findElement(filterRow[0], "box_print_value").value = "";
                $telerik.findElement(filterRow[0], "box_code").value = "";
                $telerik.findElement(filterRow[0], "box_amount").value = "";
                BindW2Prints();
            }

            function lnkBox14ClearFilter_OnClientClick(sender) {
                ClearFilterBox14();
                return false;
            }


            function lnkStateShowHideFilter_OnClientClick(sender) {
                var rgStateTaxDetails = $find("<%= rgStateTaxDetails.ClientID %>");
                if (sender.innerHTML == "Show Filter") {
                    if (document.getElementById("<%= hfW2printsID.ClientID%>").value == "") {
                        alert("Please select a W2 Print");
                        return false;
                    }
                    sender.innerHTML = "Hide Filter";
                    rgStateTaxDetails.get_masterTableView().showFilterItem();
                    $telerik.findElement(rgStateTaxDetails.get_element(), "lnkStateClearFilter").style.display = '';
                }
                else {
                    sender.innerHTML = "Show Filter";
                    rgStateTaxDetails.get_masterTableView().hideFilterItem();
                    $telerik.findElement(rgStateTaxDetails.get_element(), "lnkStateClearFilter").style.display = "none";
                    ClearFilterState();
                }
                return false;
            }



            function ClearFilterState() {
                var rgStateTaxDetails = $find("<%= rgStateTaxDetails.ClientID %>");
                var filterRow = $telerik.$(rgStateTaxDetails.get_element()).find(".rgFilterRow");
                rgStateTaxDetails.get_masterTableView().get_filterExpressions().clear();
                $telerik.findElement(filterRow[0], "state_code").value = "";
                $telerik.findElement(filterRow[0], "state_id_number").value = "";
                $telerik.findElement(filterRow[0], "state_wage").value = "";
                $telerik.findElement(filterRow[0], "state_tax").value = "";
                BindW2Prints();
            }

            function lnkStateClearFilter_OnClientClick(sender) {
                ClearFilterState();
                return false;
            }

            function lnkLocalShowHideFilter_OnClientClick(sender) {
                var rgLocalTaxDetails = $find("<%= rgLocalTaxDetails.ClientID %>");
                if (sender.innerHTML == "Show Filter") {
                    if (document.getElementById("<%= hfW2printsID.ClientID%>").value == "") {
                        alert("Please select a W2 Print");
                        return false;
                    }
                    sender.innerHTML = "Hide Filter";
                    rgLocalTaxDetails.get_masterTableView().showFilterItem();
                    $telerik.findElement(rgLocalTaxDetails.get_element(), "lnkLocalClearFilter").style.display = '';
                }
                else {
                    sender.innerHTML = "Show Filter";
                    rgLocalTaxDetails.get_masterTableView().hideFilterItem();
                    $telerik.findElement(rgLocalTaxDetails.get_element(), "lnkLocalClearFilter").style.display = "none";
                    ClearFilterLocal();
                }
                return false;
            }



            function ClearFilterLocal() {
                var rgLocalTaxDetails = $find("<%= rgLocalTaxDetails.ClientID %>");
                var filterRow = $telerik.$(rgLocalTaxDetails.get_element()).find(".rgFilterRow");
                rgLocalTaxDetails.get_masterTableView().get_filterExpressions().clear();
                $telerik.findElement(filterRow[0], "local_wage").value = "";
                $telerik.findElement(filterRow[0], "local_tax").value = "";
                $telerik.findElement(filterRow[0], "locality_name").value = "";
                BindW2Prints();
            }

            function lnkStateClearFilter_OnClientClick(sender) {
                ClearFilterLocal();
                return false;
            }

            function addNewBox12_OnClientClick(sender) {
                if (document.getElementById("<%= hfW2printsID.ClientID %>").value == "") {
                    alert("Please select a W2 Print");
                }
                else {
                    document.getElementById("<%= hfBox12Id.ClientID %>").value = "";
                    $find("<%= rtbBox12Code.ClientID %>").set_value("");
                    $find("<%= rtbBox12Amount.ClientID %>").set_value("0.00");
                    $find("<%= rwBox12.ClientID %>").set_title("Add Box 12");
                    $find("<%= rwBox12.ClientID %>").show();
                    $find("<%= rtbBox12Code.ClientID %>").focus();
                }
                return false;
            }

            function addNewBox14_OnClientClick(sender) {
                if (document.getElementById("<%= hfW2printsID.ClientID %>").value == "") {
                    alert("Please select a W2 Print");
                }
                else {
                    document.getElementById("<%= hfBox14Id.ClientID %>").value = "";
                    $find("<%= rtbBox14PrintValue.ClientID %>").set_value("");
                    $find("<%= rtbBox14Code.ClientID %>").set_value("");
                    $find("<%= rtbBox14Amount.ClientID %>").set_value("0.00");
                    $find("<%= rwBox14.ClientID %>").set_title("Add Box 14");
                    $find("<%= rwBox14.ClientID %>").show();
                    $find("<%= rtbBox14PrintValue.ClientID %>").focus();
                }
                return false;
            }

            function addNewStateTaxDetails_OnClientClick(sender) {
                if (document.getElementById("<%= hfW2printsID.ClientID %>").value == "") {
                    alert("Please select a W2 Print");
                }
                else {
                    document.getElementById("<%= hfStateTaxDetails.ClientID %>").value = "";
                    $find("<%= rtbStateTaxDetails.ClientID %>").set_value("");
                    $find("<%= rtbEmployeeStateIDNum.ClientID %>").set_value("");
                    $find("<%= rntbStateWagesTips.ClientID %>").set_value("0.00");
                    $find("<%= rntbStateIncomeTax.ClientID %>").set_value("0.00");
                    $find("<%= rwStateTaxDetails.ClientID %>").set_title("Add State Tax Details");
                    $find("<%= rwStateTaxDetails.ClientID %>").show();
                    $find("<%= rtbStateTaxDetails.ClientID %>").focus();
                }
                return false;
            }


            function addNewLocalTaxDetails_OnClientClick(sender) {
                if (document.getElementById("<%= hfW2printsID.ClientID %>").value == "") {
                    alert("Please select a W2 Print");
                }
                else {
                    document.getElementById("<%= hfLocalTaxDetails.ClientID %>").value = "";
                    $find("<%= rntbLocalWage.ClientID %>").set_value("0.00");
                    $find("<%= rntbLocalIncomeTax.ClientID %>").set_value("0.00");
                    $find("<%= rtbLocalityName.ClientID %>").set_value("");

                    $find("<%= rwLocalTaxDetails.ClientID %>").set_title("Add Local Tax Details");
                    $find("<%= rwLocalTaxDetails.ClientID %>").show();
                    $find("<%= rntbLocalWage.ClientID %>").focus();
                }
                return false;
            }



            function rbBox12Save_OnClientClicking(sender, args) {
                if (!Page_ClientValidate("vgW2Prints12")) {
                    return false;
                }
                else {
                    $find("<%= ralpW2Prints.ClientID %>").show("<%= rwBox12.ClientID %>_C");
                    if (document.getElementById("<%=hfBox12Id.ClientID %>").value == "") {
                        Mode = "INSERT";
                        selFirstBox12 = "Y";
                        PageMethods.ManageBox12(Mode, document.getElementById("<%=hfW2printsID.ClientID %>").value, document.getElementById("<%=hfBox12Id.ClientID %>").value, $find("<%= rtbBox12Code.ClientID %>").get_value(), $find("<%= rtbBox12Amount.ClientID %>").get_value(), ManageBox12Success, ManageBox12Failure);

                    }
                    else {
                        Mode = "UPDATE";
                        selFirstBox12 = "Y";
                        PageMethods.ManageBox12(Mode, document.getElementById("<%=hfW2printsID.ClientID %>").value, document.getElementById("<%=hfBox12Id.ClientID %>").value, $find("<%= rtbBox12Code.ClientID %>").get_value(), $find("<%= rtbBox12Amount.ClientID %>").get_value(), ManageBox12Success, ManageBox12Failure);
                    }
                }
            }

            function ManageBox12Success(retVal) {
                if (retVal.split("|")[0] == "SUCCESS") {
                    document.getElementById("<%= hfBox12Id.ClientID%>").value = retVal.split("|")[1];
                    $find("<%= rwBox12.ClientID %>").close();
                    BindW2Prints();
                }
                else {
                    if (retVal.split("|")[0] == "ERROR") {
                        $find("<%= ralpW2Prints.ClientID %>").hide("<%= rwBox12.ClientID %>_C");
                        alert(retVal.split("|")[1]);
                    }
                }
                $find("<%= ralpW2Prints.ClientID %>").hide("<%= rwBox12.ClientID %>_C");
                return false;
            }

            function ManageBox12Failure(result) {
                $find("<%= ralpW2Prints.ClientID %>").hide("<%= rwBox12.ClientID %>_C");
                alert(result.get_message());
                return false;
            }

            function rbBox12Cancel_OnClientClicking(sender, args) {
                $find("<%=rwBox12.ClientID%>").close();
            }

            function rbBox14Cancel_OnClientClicking(sender, args) {
                $find("<%=rwBox14.ClientID%>").close();
            }

            function rbBox12imgRefresh_OnclientClicked(sender) {
                if (document.getElementById("<%= hfW2printsID.ClientID %>").value == "") {
                    alert("Please select a W2 Print")
                }
                else {
                    BindW2Prints();
                }
                return false;
            }



            function rbStateTaxDetailsSave_OnclientClicking(sender, args) {
                if (!Page_ClientValidate("vgW2PrintsState")) {
                    return false;
                }
                else {
                    $find("<%= ralpW2Prints.ClientID %>").show("<%= rwStateTaxDetails.ClientID %>_C");
                    if (document.getElementById("<%= hfStateTaxDetails.ClientID %>").value == "") {
                        Mode = "INSERT";
                        PageMethods.ManageStateTaxDetails(Mode, document.getElementById("<%= hfW2printsID.ClientID %>").value, document.getElementById("<%= hfStateTaxDetails.ClientID %>").value, $find("<%= rtbStateTaxDetails.ClientID %>").get_value(), $find("<%= rtbEmployeeStateIDNum.ClientID %>").get_value(), $find("<%= rntbStateWagesTips.ClientID %>").get_value(), $find("<%= rntbStateIncomeTax.ClientID %>").get_value(), ManageStateTaxDetailsSuccess, ManageStateTaxDetailsFailure)
                    }
                    else {
                        Mode = "UPDATE";
                        PageMethods.ManageStateTaxDetails(Mode, document.getElementById("<%= hfW2printsID.ClientID %>").value, document.getElementById("<%= hfStateTaxDetails.ClientID %>").value, $find("<%= rtbStateTaxDetails.ClientID %>").get_value(), $find("<%= rtbEmployeeStateIDNum.ClientID %>").get_value(), $find("<%= rntbStateWagesTips.ClientID %>").get_value(), $find("<%= rntbStateIncomeTax.ClientID %>").get_value(), ManageStateTaxDetailsSuccess, ManageStateTaxDetailsFailure);
                    }
                }
            }

            function rgStateTaxDetails_OnRowDataBound(sender, args) {
                if (document.getElementById("<%= hfStateTaxDetails.ClientID %>") == args.get_dataItem["w2_print_state_id"]) {
                    sender.get_masterTableView().selectItem(args.get_item().get_element());
                }
            }




            function ManageStateTaxDetailsSuccess(retVal) {
                if (retVal.split("|")[0] == "SUCCESS") {
                    document.getElementById("<%=hfStateTaxDetails.ClientID %>").value = retVal.split("|")[1];
                    $find("<%= rwStateTaxDetails.ClientID %>").close();
                    BindW2Prints();
                }
                else {
                    if (retVal.split("|")[0] == "ERROR") {
                        alert(retVal.split("|")[1]);
                    }
                }
                $find("<%= ralpW2Prints.ClientID %>").hide("<%= rwStateTaxDetails.ClientID %>_C");
                return false;
            }

            function ManageStateTaxDetailsFailure(result) {
                $find("<%= ralpW2Prints.ClientID %>").hide("<%= rwBox12.ClientID %>_C");
                alert(result.get_message());
                return false;
            }

            function rgBox12_OnRowDataBound(sender, args) {
                if (document.getElementById("<%= hfBox12Id.ClientID%>").value == args.get_dataItem()["w2_print_box12_id"]) {
                    sender.get_masterTableView().selectItem(args.get_item().get_element());
                }
            }



            function rbStateTaxDetailsCancel_OnClientClicking(sender, args) {
                $find("<%=rwStateTaxDetails.ClientID%>").close();
            }


            function rbLocalTaxDetailsCancel_OnClientClicking(sender, args) {
                $find("<%=rwLocalTaxDetails.ClientID%>").close();
            }




            //-----------------------------------Grid Windows functions Ends------------------------------------------//
        </script>
    </telerik:RadScriptBlock>
    <div id="divW2Print" style="border: solid 2px orange; overflow: scroll; overflow-x: hidden;
        overflow-y: scroll;">
        <table id="tblW2PrintCorrection" runat="server" width="100%">
            <tr>
                <td>
                    <asp:HiddenField ID="hfW2printsID" runat="server" />
                    <asp:HiddenField ID="hfBox12Id" runat="server" />
                    <asp:HiddenField ID="hfBox14Id" runat="server" />
                    <asp:HiddenField ID="hfStateTaxDetails" runat="server" />
                    <asp:HiddenField ID="hfLocalTaxDetails" runat="server" />
                    <asp:HiddenField ID="hfSortOrder" runat="server" />
                </td>
            </tr>
            <tr>
                <td>
                    <table>
                        <tr>
                            <td valign="top">
                                <fieldset>
                                    <legend>
                                        <asp:ImageButton ID="imgPrevRec" runat="server" ImageUrl="~/Picture/PreviousRecord.png"
                                            Style="vertical-align: middle;" Width="15px" Height="15px" ToolTip="Previous Record"
                                            OnClientClick="return imgPrevRec_OnClientClick(this);" />
                                        <asp:ImageButton ID="imgNextRec" runat="server" ImageUrl="~/Picture/NextRecord.png"
                                            Style="vertical-align: middle;" Width="15px" Height="15px" ToolTip="Next Record"
                                            OnClientClick="return imgNextRec_OnClientClick(this);" />
                                    </legend>
                                    <table>
                                        <tr>
                                            <td valign="top">
                                                <table width="100%">
                                                    <tr>
                                                        <td valign="top">
                                                            <asp:Label ID="lblW2TaxYear" Width="80px" runat="server" Text="W2 Tax Year" Font-Bold="true">
                                                            </asp:Label>
                                                        </td>
                                                        <td valign="top" width="130px">
                                                            <telerik:RadTextBox ID="rtbW2TaxYear" onkeydown="W2PrintsEnterKey(this, event);"
                                                                MaxLength="38" runat="server" Width="80px">
                                                            </telerik:RadTextBox>
                                                            <asp:Label ID="lblrfvW2TaxYear" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                            <br />
                                                            <asp:RequiredFieldValidator ID="rfvW2TaxYear" runat="server" ControlToValidate="rtbW2TaxYear"
                                                                Font-Size="Smaller" ErrorMessage="Please enter Year" ForeColor="Red" ValidationGroup="valW2Prints"
                                                                Font-Bold="false" Display="Dynamic"></asp:RequiredFieldValidator>
                                                        </td>
                                                        <td valign="top" width="100px">
                                                            <asp:Label ID="lblRecordType" runat="server" Text="Record Type" Width="80px" Font-Bold="true">
                                                            </asp:Label>
                                                        </td>
                                                        <td valign="top" width="150px">
                                                            <telerik:RadComboBox ID="rcbRecordType" MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true"
                                                                runat="server" Width="120px" EmptyMessage="select" OnClientKeyPressing="OnClientKeyPressing">
                                                                <Items>
                                                                    <telerik:RadComboBoxItem runat="server" Text="SYSTEM" Value="SYSTEM" />
                                                                    <telerik:RadComboBoxItem runat="server" Text="MANUAL" Value="MANUAL" />
                                                                </Items>
                                                            </telerik:RadComboBox>
                                                            <asp:Label ID="lblrfvRecordType" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                            <br />
                                                            <asp:RequiredFieldValidator ID="rfvRecordType" runat="server" ControlToValidate="rcbRecordType"
                                                                Font-Size="Smaller" ErrorMessage="Please select Record Type" ForeColor="Red"
                                                                ValidationGroup="valW2Prints" Font-Bold="false" Display="Dynamic"></asp:RequiredFieldValidator>
                                                        </td>
                                                        <td valign="top">
                                                            <asp:Label ID="lblGrpnum" runat="server" Width="90px" Text="Group Number" Font-Bold="true">
                                                            </asp:Label>
                                                        </td>
                                                        <td valign="top" width="170px">
                                                            <telerik:RadTextBox ID="rtbGroupNumber" runat="server" MaxLength="10" onkeydown="W2PrintsEnterKey(this, event);"
                                                                Width="150px">
                                                            </telerik:RadTextBox>
                                                            <asp:Label ID="lblrfvGrpNumber" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                            <br />
                                                            <asp:RequiredFieldValidator ID="rfvGrpNumber" runat="server" ControlToValidate="rtbGroupNumber"
                                                                Font-Size="Smaller" ErrorMessage="Please enter Group Number" ForeColor="Red"
                                                                ValidationGroup="valW2Prints" Font-Bold="false" Display="Dynamic"></asp:RequiredFieldValidator>
                                                        </td>
                                                        <td valign="top">
                                                            <asp:Label ID="lblEmpSocSecNo" Text="SSN" runat="server">
                                                            </asp:Label>
                                                        </td>
                                                        <td valign="top" width="120px">
                                                            <telerik:RadTextBox ID="rtbEmpSocSecNo" onkeydown="W2PrintsEnterKey(this, event);"
                                                                Width="100px" MaxLength="9" runat="server">
                                                            </telerik:RadTextBox>
                                                            <asp:Label ID="lblrfvEmpSSN" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                            <br />
                                                            <asp:RequiredFieldValidator ID="rfvEmpSSN" runat="server" ControlToValidate="rtbEmpSocSecNo"
                                                                Font-Size="Smaller" ErrorMessage="Please enter SSN" ForeColor="Red" ValidationGroup="valW2Prints"
                                                                Font-Bold="false" Display="Dynamic"></asp:RequiredFieldValidator>
                                                        </td>
                                                    </tr>
                                                </table>
                                            </td>
                                        </tr>
                                        <tr>
                                            <td>
                                                <table>
                                                    <tr>
                                                        <td valign="top" width="80px">
                                                            <asp:Label ID="lblEIN" Width="20px" Text="EIN" runat="server">
                                                            </asp:Label>
                                                        </td>
                                                        <td valign="top" width="130px">
                                                            <telerik:RadTextBox ID="rtbEIN" MaxLength="9" Width="100px" onkeydown="W2PrintsEnterKey(this, event);"
                                                                runat="server">
                                                            </telerik:RadTextBox>
                                                            <asp:Label ID="lblrfvEIN" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                            <br />
                                                            <asp:RequiredFieldValidator ID="rfvEIN" runat="server" ControlToValidate="rtbEIN"
                                                                Font-Size="Smaller" ErrorMessage="Please enter EIN" ForeColor="Red" ValidationGroup="valW2Prints"
                                                                Font-Bold="false" Display="Dynamic"></asp:RequiredFieldValidator>
                                                        </td>
                                                        <td valign="top" width="100px">
                                                            <asp:Label ID="lblW2PrintStatus" runat="server" Width="90px" Text="W2 Print Status"
                                                                Font-Bold="true">
                                                            </asp:Label>
                                                        </td>
                                                        <td valign="top" width="152px">
                                                            <telerik:RadComboBox ID="rcbW2PrintStatus" MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true"
                                                                runat="server" Width="120px" EmptyMessage="select" EnableLoadOnDemand="true"
                                                                OnClientKeyPressing="OnClientKeyPressing">
                                                                <Items>
                                                                    <telerik:RadComboBoxItem runat="server" Text="NEW" Value="NEW" />
                                                                    <telerik:RadComboBoxItem runat="server" Text="PRINTED" Value="PRINTED" />
                                                                    <telerik:RadComboBoxItem runat="server" Text="VOIDED" Value="VOIDED" />
                                                                    <telerik:RadComboBoxItem runat="server" Text="SENT_SSA" Value="SENT_SSA" />
                                                                </Items>
                                                            </telerik:RadComboBox>
                                                            <asp:Label ID="lblrfvW2PrintStatus" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                            <br />
                                                            <asp:RequiredFieldValidator ID="rfvW2PrintStatus" runat="server" ControlToValidate="rcbW2PrintStatus"
                                                                Font-Size="Smaller" ErrorMessage="Please select Print Status" ForeColor="Red"
                                                                ValidationGroup="valW2Prints" Font-Bold="false" Display="Dynamic"></asp:RequiredFieldValidator>
                                                        </td>
                                                        <td valign="top" width="88px">
                                                            <asp:Label ID="lblW2PrintId" runat="server" Text="W2 Print Id" Width="70px" Font-Bold="true">
                                                            </asp:Label>
                                                        </td>
                                                        <td valign="top" width="170px">
                                                            <telerik:RadTextBox ID="rtbW2PrintId" runat="server" Width="150px" onkeydown="PreventBackSpaceTemp(this, event);">
                                                            </telerik:RadTextBox>
                                                            <asp:Label ID="lblrfvW2PrintId" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                            <br />
                                                            <asp:RequiredFieldValidator ID="rfvW2PrintId" runat="server" ControlToValidate="rtbW2PrintId"
                                                                Font-Size="Smaller" ErrorMessage="Please enter W2 Print Id" ForeColor="Red" ValidationGroup="valW2Prints"
                                                                Font-Bold="false" Display="Dynamic"></asp:RequiredFieldValidator>
                                                        </td>
                                                        <td valign="top">
                                                            <telerik:RadButton ID="rbGetW2Prints" runat="server" Width="100px" Text="Get W2 Prints"
                                                                AutoPostBack="false" ToolTip="Get W2Prints" OnClientClicked="rbGetW2Prints_OnClientClicked">
                                                            </telerik:RadButton>
                                                            <telerik:RadButton ID="rbClearW2Prints" runat="server" Text="Clear" AutoPostBack="false"
                                                                ToolTip="Clear W2 Prints" OnClientClicked="rbClearW2Prints_OnClientClicked">
                                                            </telerik:RadButton>
                                                        </td>
                                                    </tr>
                                                </table>
                                            </td>
                                        </tr>
                                    </table>
                                </fieldset>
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
                                <fieldset>
                                    <legend></legend>
                                    <table>
                                        <tr>
                                            <td valign="top" width="200px">
                                                <asp:Label ID="lblWTO" runat="server" Width="155px" Text="1 Wages, tips, other comp.">
                                                </asp:Label>
                                            </td>
                                            <td valign="top" style="width: 230px">
                                                <telerik:RadNumericTextBox ID="rtbWTO" Width="200px" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                    EnabledStyle-HorizontalAlign="Right" NumberFormat-DecimalDigits="2" MaxLength="13">
                                                </telerik:RadNumericTextBox>
                                                <asp:Label ID="lblrfvWTO" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                <br />
                                                <asp:RequiredFieldValidator ID="rfvWTO" runat="server" ControlToValidate="rtbWTO"
                                                    Font-Size="Smaller" ErrorMessage="Please enter Wages,Tips" ForeColor="Red" ValidationGroup="valW2Prints"
                                                    Font-Bold="false" Display="Dynamic"></asp:RequiredFieldValidator>
                                                <asp:RangeValidator ID="rvWTOAmount" runat="server" MinimumValue="-9999999.99" MaximumValue="9999999.99"
                                                    ControlToValidate="rtbWTO" ValidationGroup="valW2Prints" ForeColor="Red" Font-Size="Smaller"
                                                    Font-Bold="false" Display="Dynamic" Type="Currency" Text="Field must be of form 9999999.99"></asp:RangeValidator>
                                            </td>
                                            <td valign="top" width="200px">
                                                <asp:Label ID="lblFIT" runat="server" Text="2 Federal Income tax withheld">
                                                </asp:Label>
                                            </td>
                                            <td valign="top">
                                                <telerik:RadNumericTextBox ID="rtbFIT" Width="200px" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                    runat="server" EnabledStyle-HorizontalAlign="Right" NumberFormat-DecimalDigits="2"
                                                    MaxLength="13">
                                                </telerik:RadNumericTextBox>
                                                <asp:Label ID="lblrfvFIT" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                <br />
                                                <asp:RequiredFieldValidator ID="rfvFIT" runat="server" ControlToValidate="rtbFIT"
                                                    Font-Size="Smaller" ErrorMessage="Please enter Federal Income tax" ForeColor="Red"
                                                    ValidationGroup="valW2Prints" Font-Bold="false" Display="Dynamic"></asp:RequiredFieldValidator>
                                                <asp:RangeValidator ID="rvFIT" runat="server" MinimumValue="-9999999.99" MaximumValue="9999999.99"
                                                    ControlToValidate="rtbFIT" ValidationGroup="valW2Prints" ForeColor="Red" Font-Size="Smaller"
                                                    Font-Bold="false" Display="Dynamic" Type="Currency" Text="Field must be of form 9999999.99"></asp:RangeValidator>
                                            </td>
                                        </tr>
                                        <tr>
                                            <td valign="top">
                                                <asp:Label ID="lblSSW" runat="server" Text="3 Social security wages">
                                                </asp:Label>
                                            </td>
                                            <td valign="top" style="width: 230px">
                                                <telerik:RadNumericTextBox ID="rtbSSW" Width="200px" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                    runat="server" EnabledStyle-HorizontalAlign="Right" NumberFormat-DecimalDigits="2"
                                                    MaxLength="13">
                                                </telerik:RadNumericTextBox>
                                                <asp:Label ID="lblrfvSSW" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                <br />
                                                <asp:RequiredFieldValidator ID="rfvSSW" runat="server" ControlToValidate="rtbSSW"
                                                    Font-Size="Smaller" ErrorMessage="Please Enter Social security wages" ForeColor="Red"
                                                    ValidationGroup="valW2Prints" Font-Bold="false" Display="Dynamic"></asp:RequiredFieldValidator>
                                                <asp:RangeValidator ID="rvSSW" runat="server" MinimumValue="-9999999.99" MaximumValue="9999999.99"
                                                    ControlToValidate="rtbSSW" ValidationGroup="valW2Prints" ForeColor="Red" Font-Size="Smaller"
                                                    Font-Bold="false" Display="Dynamic" Type="Currency" Text="Field must be of form 9999999.99"></asp:RangeValidator>
                                            </td>
                                            <td valign="top">
                                                <asp:Label ID="lblSSTW" runat="server" Text="4 Social security tax withheld">
                                                </asp:Label>
                                            </td>
                                            <td valign="top">
                                                <telerik:RadNumericTextBox ID="rtbSSTW" Width="200px" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                    runat="server" EnabledStyle-HorizontalAlign="Right" NumberFormat-DecimalDigits="2"
                                                    MaxLength="13">
                                                </telerik:RadNumericTextBox>
                                                <asp:Label ID="lblrfvSSTW" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                <br />
                                                <asp:RequiredFieldValidator ID="rfvSSTW" runat="server" ControlToValidate="rtbSSTW"
                                                    Font-Size="Smaller" ErrorMessage="Please enter social security tax" ForeColor="Red"
                                                    ValidationGroup="valW2Prints" Font-Bold="false" Display="Dynamic"></asp:RequiredFieldValidator>
                                                <asp:RangeValidator ID="rvSSTW" runat="server" MinimumValue="-9999999.99" MaximumValue="9999999.99"
                                                    ControlToValidate="rtbSSTW" ValidationGroup="valW2Prints" ForeColor="Red" Font-Size="Smaller"
                                                    Font-Bold="false" Display="Dynamic" Type="Currency" Text="Field must be of form 9999999.99"></asp:RangeValidator>
                                            </td>
                                        </tr>
                                        <tr>
                                            <td valign="top">
                                                <asp:Label ID="lblMedWageTip" runat="server" Text="5 Medicare wages and tips">
                                                </asp:Label>
                                            </td>
                                            <td valign="top" style="width: 230px">
                                                <telerik:RadNumericTextBox ID="rtbMedWageTip" Width="200px" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                    runat="server" EnabledStyle-HorizontalAlign="Right" NumberFormat-DecimalDigits="2"
                                                    MaxLength="13">
                                                </telerik:RadNumericTextBox>
                                                <asp:Label ID="lblrfvMedWageTip" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                <br />
                                                <asp:RequiredFieldValidator ID="rfvMedWageTip" runat="server" ControlToValidate="rtbMedWageTip"
                                                    Font-Size="Smaller" ErrorMessage="Please enter Medicare wages and tips" ForeColor="Red"
                                                    ValidationGroup="valW2Prints" Font-Bold="false" Display="Dynamic"></asp:RequiredFieldValidator>
                                                <asp:RangeValidator ID="rvMedWageTip" runat="server" MinimumValue="-9999999.99" MaximumValue="9999999.99"
                                                    ControlToValidate="rtbMedWageTip" ValidationGroup="valW2Prints" ForeColor="Red"
                                                    Font-Size="Smaller" Font-Bold="false" Display="Dynamic" Type="Currency" Text="Field must be of form 9999999.99"></asp:RangeValidator>
                                            </td>
                                            <td valign="top">
                                                <asp:Label ID="lblMedTaxWh" runat="server" Text="6 Medicare tax withheld">
                                                </asp:Label>
                                            </td>
                                            <td valign="top">
                                                <telerik:RadNumericTextBox ID="rtbMedTaxWH" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                    Width="200px" runat="server" EnabledStyle-HorizontalAlign="Right" NumberFormat-DecimalDigits="2"
                                                    MaxLength="13">
                                                </telerik:RadNumericTextBox>
                                                <asp:Label ID="lblrfvMedTaxWH" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                <br />
                                                <asp:RequiredFieldValidator ID="rfvMedTaxWH" runat="server" ControlToValidate="rtbMedTaxWH"
                                                    Font-Size="Smaller" ErrorMessage="Please enter Medicare tax" ForeColor="Red"
                                                    ValidationGroup="valW2Prints" Font-Bold="false" Display="Dynamic"></asp:RequiredFieldValidator>
                                                <asp:RangeValidator ID="rvMedTaxWH" runat="server" MinimumValue="-9999999.99" MaximumValue="9999999.99"
                                                    ControlToValidate="rtbMedTaxWH" ValidationGroup="valW2Prints" ForeColor="Red"
                                                    Font-Size="Smaller" Font-Bold="false" Display="Dynamic" Type="Currency" Text="Field must be of form 9999999.99"></asp:RangeValidator>
                                            </td>
                                        </tr>
                                    </table>
                                </fieldset>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
            <tr>
                <td>
                    <table>
                        <tr>
                            <td>
                                <fieldset>
                                    <legend>
                                        <asp:Label ID="lblErLegalnameAddheader" runat="server" Text="Employer's name, address and ZIP Code">
                                        </asp:Label>
                                    </legend>
                                    <table>
                                        <tr>
                                            <td valign="top" width="100px" style="white-space: nowrap;">
                                                <asp:Label ID="lblEmpName" runat="server" Text="Employer's Name">
                                                </asp:Label>
                                            </td>
                                            <td valign="top">
                                                <telerik:RadTextBox ID="rtbErLegalName" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                    runat="server" Width="700px" MaxLength="57">
                                                </telerik:RadTextBox>
                                                <asp:Label ID="lblrfvLegalName" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                <br />
                                                <asp:RequiredFieldValidator ID="rfvLegalName" runat="server" ControlToValidate="rtbErLegalName"
                                                    Font-Size="Smaller" ErrorMessage="Please enter Employer's Name" ForeColor="Red"
                                                    ValidationGroup="valW2Prints" Font-Bold="false" Display="Dynamic"></asp:RequiredFieldValidator>
                                            </td>
                                        </tr>
                                        <tr>
                                            <td valign="top">
                                                <asp:Label ID="lblLocAddress" runat="server" Text="Location Address">
                                                </asp:Label>
                                            </td>
                                            <td valign="top">
                                                <telerik:RadTextBox ID="rtbLocAddress" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                    Width="500px" runat="server">
                                                </telerik:RadTextBox>
                                            </td>
                                        </tr>
                                        <tr>
                                            <td valign="top">
                                                <asp:Label ID="lblDelAddress" runat="server" Text="Delivery Address">
                                                </asp:Label>
                                            </td>
                                            <td valign="top">
                                                <telerik:RadTextBox ID="rtbDelAddress" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                    Width="500px" runat="server">
                                                </telerik:RadTextBox>
                                                <asp:Label ID="lblrfvDelAddress" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                <br />
                                                <asp:RequiredFieldValidator ID="rfvDelAddress" runat="server" ControlToValidate="rtbDelAddress"
                                                    Font-Size="Smaller" ErrorMessage="Please enter Delivery Address" ForeColor="Red"
                                                    ValidationGroup="valW2Prints" Font-Bold="false" Display="Dynamic"></asp:RequiredFieldValidator>
                                            </td>
                                        </tr>
                                    </table>
                                    <table>
                                        <tr>
                                            <td valign="top" width="100px">
                                                <asp:Label ID="lblCity" runat="server" Text="City">
                                                </asp:Label>
                                            </td>
                                            <td valign="top" width="360px">
                                                <telerik:RadTextBox ID="rtbCity" Width="350px" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                    runat="server">
                                                </telerik:RadTextBox>
                                                <asp:Label ID="lblrfvCity" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                <br />
                                                <asp:RequiredFieldValidator ID="rfvCity" runat="server" ControlToValidate="rtbCity"
                                                    Font-Size="Smaller" ErrorMessage="Please enter City" ForeColor="Red" ValidationGroup="valW2Prints"
                                                    Font-Bold="false" Display="Dynamic"></asp:RequiredFieldValidator>
                                            </td>
                                            <td valign="top" align="right">
                                                <asp:Label ID="lblState" runat="server" Text="State">
                                                </asp:Label>
                                            </td>
                                            <td valign="top" width="40px">
                                                <telerik:RadTextBox ID="rtbState" Width="30px" MaxLength="2" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                    runat="server">
                                                </telerik:RadTextBox>
                                                <asp:Label ID="lblrfvState" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                <br />
                                                <asp:RequiredFieldValidator ID="rfvState" runat="server" ControlToValidate="rtbState"
                                                    Font-Size="Smaller" ErrorMessage="Please enter State" ForeColor="Red" ValidationGroup="valW2Prints"
                                                    Font-Bold="false" Display="Dynamic"></asp:RequiredFieldValidator>
                                            </td>
                                            <td valign="top">
                                                <asp:Label ID="lblZip" runat="server" Text="Zip">
                                                </asp:Label>
                                            </td>
                                            <td valign="top" width="110px">
                                                <telerik:RadTextBox ID="rtbZip" ClientEvents-OnKeyPress="RestrictEnterKey" MaxLength="10"
                                                    Width="100px" runat="server">
                                                </telerik:RadTextBox>
                                                <asp:Label ID="lblrfvZip" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                <br />
                                                <asp:RequiredFieldValidator ID="rfvZip" runat="server" ControlToValidate="rtbZip"
                                                    Font-Size="Smaller" ErrorMessage="Please enter Zip" ForeColor="Red" ValidationGroup="valW2Prints"
                                                    Font-Bold="false" Display="Dynamic"></asp:RequiredFieldValidator>
                                            </td>
                                        </tr>
                                    </table>
                                    <table>
                                        <tr>
                                            <td valign="top" style="white-space: nowrap; width: 100px;">
                                                <asp:Label ID="lblCntrlNo" runat="server" Text="Control Number">
                                                </asp:Label>
                                            </td>
                                            <td valign="top">
                                                <telerik:RadTextBox ID="rtbCntrlNo" MaxLength="20" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                    runat="server">
                                                </telerik:RadTextBox>
                                            </td>
                                        </tr>
                                    </table>
                                </fieldset>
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
                                <fieldset>
                                    <legend>
                                        <asp:Label ID="lblEmployeeNAZ" runat="server" Text="Employee's name, address and ZIP Code">
                                        </asp:Label>
                                    </legend>
                                    <table>
                                        <tr>
                                            <td valign="top" style="white-space: nowrap; width: 100px;">
                                                <asp:Label ID="lblLastName" runat="server" Text="Last Name">
                                                </asp:Label>
                                            </td>
                                            <td valign="top" width="520px">
                                                <telerik:RadTextBox ID="rtbLastName" Width="500px" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                    runat="server">
                                                </telerik:RadTextBox>
                                                <asp:Label ID="lblrfvLastName" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                <br />
                                                <asp:RequiredFieldValidator ID="rfvLastName" runat="server" ControlToValidate="rtbLastName"
                                                    Font-Size="Smaller" ErrorMessage="Please enter Last Name" ForeColor="Red" ValidationGroup="valW2Prints"
                                                    Font-Bold="false" Display="Dynamic"></asp:RequiredFieldValidator>
                                            </td>
                                            <td valign="top" align="right" style="width: 50px">
                                                <asp:Label ID="lblSuffix" runat="server" Text="Suffix">
                                                </asp:Label>
                                            </td>
                                            <td valign="top">
                                                <telerik:RadTextBox ID="rtbSuffix" ClientEvents-OnKeyPress="RestrictEnterKey" Width="80px"
                                                    MaxLength="10" runat="server">
                                                </telerik:RadTextBox>
                                            </td>
                                        </tr>
                                        <tr>
                                            <td valign="top">
                                                <asp:Label ID="lblFirstName" runat="server" Text="First Name">
                                                </asp:Label>
                                            </td>
                                            <td valign="top">
                                                <telerik:RadTextBox ID="rtbFirstName" Width="500px" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                    runat="server">
                                                </telerik:RadTextBox>
                                                <asp:Label ID="lblrfvFirstName" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                <br />
                                                <asp:RequiredFieldValidator ID="rfvFirstName" runat="server" ControlToValidate="rtbFirstName"
                                                    Font-Size="Smaller" ErrorMessage="Please enter First Name" ForeColor="Red" ValidationGroup="valW2Prints"
                                                    Font-Bold="false" Display="Dynamic"></asp:RequiredFieldValidator>
                                            </td>
                                            <td valign="top" align="right" style="width: 50px">
                                                <asp:Label ID="lblInitial" runat="server" Text="Initial">
                                                </asp:Label>
                                            </td>
                                            <td style="width: 100px" valign="top">
                                                <telerik:RadTextBox ID="rtbInitial" Width="80px" runat="server" MaxLength="10" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                </telerik:RadTextBox>
                                            </td>
                                        </tr>
                                        <tr>
                                            <td valign="top">
                                                <asp:Label ID="lblEmpLocAdd" runat="server" Text="Location Address">
                                                </asp:Label>
                                            </td>
                                            <td valign="top">
                                                <telerik:RadTextBox ID="rtbEmpLocAdd" Width="500px" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                    runat="server">
                                                </telerik:RadTextBox>
                                            </td>
                                        </tr>
                                        <tr>
                                            <td valign="top">
                                                <asp:Label ID="lblEmpDelAdd" runat="server" Text="Delivery Address">
                                                </asp:Label>
                                            </td>
                                            <td style="width: 100px" valign="top">
                                                <telerik:RadTextBox ID="rtbEmpDelAdd" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                    Width="500px" runat="server">
                                                </telerik:RadTextBox>
                                                <asp:Label ID="lblrfvEmpDelAddress" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                <br />
                                                <asp:RequiredFieldValidator ID="rfvEmpDelAddress" runat="server" ControlToValidate="rtbEmpDelAdd"
                                                    Font-Size="Smaller" ErrorMessage="Please enter Delivery Address" ForeColor="Red"
                                                    ValidationGroup="valW2Prints" Font-Bold="false" Display="Dynamic"></asp:RequiredFieldValidator>
                                            </td>
                                        </tr>
                                    </table>
                                    <table>
                                        <tr>
                                            <td valign="top" width="100px">
                                                <asp:Label ID="lblEmpCity" runat="server" Text="City">
                                                </asp:Label>
                                            </td>
                                            <td valign="top" width="360px">
                                                <telerik:RadTextBox ID="rtbEmpCity" ClientEvents-OnKeyPress="RestrictEnterKey" Width="350px"
                                                    runat="server">
                                                </telerik:RadTextBox>
                                                <asp:Label ID="lblrfvEmpCity" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                <br />
                                                <asp:RequiredFieldValidator ID="rfvEmpCity" runat="server" ControlToValidate="rtbEmpCity"
                                                    Font-Size="Smaller" ErrorMessage="Please enter City" ForeColor="Red" ValidationGroup="valW2Prints"
                                                    Font-Bold="false" Display="Dynamic"></asp:RequiredFieldValidator>
                                            </td>
                                            <td valign="top" align="right">
                                                <asp:Label ID="lblEmpState" runat="server" Text="State">
                                                </asp:Label>
                                            </td>
                                            <td valign="top" width="40px">
                                                <telerik:RadTextBox ID="rtbEmpState" MaxLength="2" Width="30px" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                    runat="server">
                                                </telerik:RadTextBox>
                                                <asp:Label ID="lblrfvEmpState" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                <br />
                                                <asp:RequiredFieldValidator ID="rfvEmpState" runat="server" ControlToValidate="rtbEmpState"
                                                    Font-Size="Smaller" ErrorMessage="Please enter State" ForeColor="Red" ValidationGroup="valW2Prints"
                                                    Font-Bold="false" Display="Dynamic"></asp:RequiredFieldValidator>
                                            </td>
                                            <td valign="top">
                                                <asp:Label ID="lblEmpZip" runat="server" Text="Zip">
                                                </asp:Label>
                                            </td>
                                            <td valign="top" width="110px">
                                                <telerik:RadTextBox ID="rtbEmpZip" MaxLength="5" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                    Width="100px" runat="server">
                                                </telerik:RadTextBox>
                                                <asp:Label ID="lblrfvEmpZip" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                <br />
                                                <asp:RequiredFieldValidator ID="rfvEmpZip" runat="server" ControlToValidate="rtbEmpZip"
                                                    Font-Size="Smaller" ErrorMessage="Please enter Zip" ForeColor="Red" ValidationGroup="valW2Prints"
                                                    Font-Bold="false" Display="Dynamic"></asp:RequiredFieldValidator>
                                            </td>
                                            <td valign="top" align="right" style="width: 30px">
                                                <asp:Label ID="lblEmpExtn" runat="server" Text="Extn">
                                                </asp:Label>
                                            </td>
                                            <td valign="top">
                                                <telerik:RadTextBox ID="rtbEmpExtn" ClientEvents-OnKeyPress="RestrictEnterKey" Width="100px"
                                                    MaxLength="5" runat="server">
                                                </telerik:RadTextBox>
                                            </td>
                                        </tr>
                                    </table>
                                </fieldset>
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
                                <fieldset>
                                    <legend></legend>
                                    <table>
                                        <tr>
                                            <td valign="top" style="white-space: nowrap;">
                                                <asp:Label ID="lblSST" runat="server" Text="7 Social security tips" Font-Bold="true">
                                                </asp:Label>
                                            </td>
                                            <td valign="top">
                                                <telerik:RadNumericTextBox ID="rtbSST" Width="120px" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                    EnabledStyle-HorizontalAlign="Right" NumberFormat-DecimalDigits="2" MaxLength="13">
                                                </telerik:RadNumericTextBox>
                                                <asp:Label ID="lblrfvSST" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                <br />
                                                <asp:RequiredFieldValidator ID="rfvSST" runat="server" ControlToValidate="rtbSST"
                                                    Font-Size="Smaller" ErrorMessage="Please enter Social security tips" ForeColor="Red"
                                                    ValidationGroup="valW2Prints" Font-Bold="false" Display="Dynamic"></asp:RequiredFieldValidator>
                                                <asp:RangeValidator ID="rvSST" runat="server" MinimumValue="-9999999.99" MaximumValue="9999999.99"
                                                    ControlToValidate="rtbSST" ValidationGroup="valW2Prints" ForeColor="Red" Font-Size="Smaller"
                                                    Font-Bold="false" Display="Dynamic" Type="Currency" Text="Field must be of form 9999999.99"></asp:RangeValidator>
                                            </td>
                                            <td valign="top" style="white-space: nowrap">
                                                <asp:Label ID="lblAllocTips" runat="server" Width="80px" Text="8 Allocated Tips"
                                                    Font-Bold="true">
                                                </asp:Label>
                                            </td>
                                            <td valign="top">
                                                <telerik:RadNumericTextBox ID="rtbAllocTips" Width="120px" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                    EnabledStyle-HorizontalAlign="Right" NumberFormat-DecimalDigits="2" MaxLength="13">
                                                </telerik:RadNumericTextBox>
                                                <asp:Label ID="lblrfvAllocTips" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                <br />
                                                <asp:RequiredFieldValidator ID="rfvAllocTips" runat="server" ControlToValidate="rtbAllocTips"
                                                    Font-Size="Smaller" ErrorMessage="Please enter Allocated tips" ForeColor="Red"
                                                    ValidationGroup="valW2Prints" Font-Bold="false" Display="Dynamic"></asp:RequiredFieldValidator>
                                                <asp:RangeValidator ID="rvAllocTips" runat="server" MinimumValue="-9999999.99" MaximumValue="9999999.99"
                                                    ControlToValidate="rtbAllocTips" ValidationGroup="valW2Prints" ForeColor="Red"
                                                    Font-Size="Smaller" Font-Bold="false" Display="Dynamic" Type="Currency" Text="Field must be of form 9999999.99"></asp:RangeValidator>
                                            </td>
                                            <td valign="top" style="white-space: nowrap">
                                                <asp:Label ID="lblAEP" runat="server" Width="130px" Text="9 Advance EIC Payment"
                                                    Font-Bold="true">
                                                </asp:Label>
                                            </td>
                                            <td valign="top">
                                                <telerik:RadNumericTextBox ID="rtbAEP" Width="120px" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                    EnabledStyle-HorizontalAlign="Right" NumberFormat-DecimalDigits="2" MaxLength="13">
                                                </telerik:RadNumericTextBox>
                                                <asp:Label ID="lblrfvAEP" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                <br />
                                                <asp:RequiredFieldValidator ID="rfvAEP" runat="server" ControlToValidate="rtbAEP"
                                                    Font-Size="Smaller" ErrorMessage="Please enter Advance EIC payment" ForeColor="Red"
                                                    ValidationGroup="valW2Prints" Font-Bold="false" Display="Dynamic"></asp:RequiredFieldValidator>
                                                <asp:RangeValidator ID="rvAEP" runat="server" MinimumValue="-9999999.99" MaximumValue="9999999.99"
                                                    ControlToValidate="rtbAEP" ValidationGroup="valW2Prints" ForeColor="Red" Font-Size="Smaller"
                                                    Font-Bold="false" Display="Dynamic" Type="Currency" Text="Field must be of form 9999999.99"></asp:RangeValidator>
                                            </td>
                                        </tr>
                                        <tr>
                                            <td valign="top" style="white-space: nowrap">
                                                <asp:Label ID="lblDepCB" runat="server" Text="10 Dependent care benefits" Font-Bold="true">
                                                </asp:Label>
                                            </td>
                                            <td valign="top">
                                                <telerik:RadNumericTextBox ID="rtbDepCB" Width="120px" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                    EnabledStyle-HorizontalAlign="Right" NumberFormat-DecimalDigits="2" MaxLength="13">
                                                </telerik:RadNumericTextBox>
                                                <asp:Label ID="lblrfvDepCB" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                <br />
                                                <asp:RequiredFieldValidator ID="rfvDepCB" runat="server" ControlToValidate="rtbDepCB"
                                                    Font-Size="Smaller" ErrorMessage="Please enter Depcare benefits" ForeColor="Red"
                                                    ValidationGroup="valW2Prints" Font-Bold="false" Display="Dynamic"></asp:RequiredFieldValidator>
                                                <asp:RangeValidator ID="rvDepCB" runat="server" MinimumValue="-9999999.99" MaximumValue="9999999.99"
                                                    ControlToValidate="rtbDepCB" ValidationGroup="valW2Prints" ForeColor="Red" Font-Size="Smaller"
                                                    Font-Bold="false" Display="Dynamic" Type="Currency" Text="Field must be of form 9999999.99"></asp:RangeValidator>
                                            </td>
                                            <td valign="top" style="white-space: nowrap">
                                                <asp:Label ID="lblNqPalns" runat="server" Width="150px" Text="11 Nonqualified Plans"
                                                    Font-Bold="true">
                                                </asp:Label>
                                            </td>
                                            <td valign="top">
                                                <telerik:RadNumericTextBox ID="rtbNqPlans" Width="120px" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                    runat="server" EnabledStyle-HorizontalAlign="Right" NumberFormat-DecimalDigits="2"
                                                    MaxLength="13">
                                                </telerik:RadNumericTextBox>
                                                <asp:Label ID="lblrfvNqPlans" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                <br />
                                                <asp:RequiredFieldValidator ID="rfvNqPlans" runat="server" ControlToValidate="rtbNqPlans"
                                                    Font-Size="Smaller" ErrorMessage="Please enter Nonqualified Plans" ForeColor="Red"
                                                    ValidationGroup="valW2Prints" Font-Bold="false" Display="Dynamic"></asp:RequiredFieldValidator>
                                                <asp:RangeValidator ID="rvNqPlans" runat="server" MinimumValue="-9999999.99" MaximumValue="9999999.99"
                                                    ControlToValidate="rtbNqPlans" ValidationGroup="valW2Prints" ForeColor="Red"
                                                    Font-Size="Smaller" Font-Bold="false" Display="Dynamic" Type="Currency" Text="Field must be of form 9999999.99"></asp:RangeValidator>
                                            </td>
                                        </tr>
                                    </table>
                                </fieldset>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
            <tr>
                <td valign="top">
                    <table>
                        <tr>
                            <td valign="top">
                                <fieldset>
                                    <legend></legend>
                                    <table>
                                        <tr>
                                            <td valign="top">
                                                <asp:CheckBox ID="cbStatEmpFlag" runat="server" />
                                            </td>
                                            <td>
                                                <asp:Label ID="lblStatEmpFlag" runat="server" Text="Box 13 State Emp Flag" Font-Bold="true">
                                                </asp:Label>
                                            </td>
                                            <td valign="top" align="right">
                                                <asp:CheckBox ID="cbRetFlag" Width="50px" runat="server" />
                                            </td>
                                            <td>
                                                <asp:Label ID="lblRetFlag" runat="server" Text="Box 13 Retire Flag" Font-Bold="true">
                                                </asp:Label>
                                            </td>
                                            <td valign="top" align="right">
                                                <asp:CheckBox ID="cb3rdPtySick" runat="server" Width="50px" />
                                            </td>
                                            <td>
                                                <asp:Label ID="lbl3rdPtySick" runat="server" Text="Box 13 3rd Pty Sick" Font-Bold="true">
                                                </asp:Label>
                                            </td>
                                        </tr>
                                    </table>
                                </fieldset>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
            <tr>
                <td valign="top" align="center">
                    <table>
                        <tr align="center">
                            <td width="100%" align="center" colspan="2">
                                <telerik:RadButton ID="rbUpdate" runat="server" Text="Update" AutoPostBack="false"
                                    OnClientClicking="rbUpdate_OnClientClicking" ToolTip="Update" ValidationGroup="valW2Prints">
                                </telerik:RadButton>
                                <telerik:RadButton ID="rbUpdateCancel" runat="server" Text="Cancel" OnClientClicking="rbUpdateCancel_OnClientClicking"
                                    AutoPostBack="false" ToolTip="Cancel">
                                </telerik:RadButton>
                                <telerik:RadButton ID="rbDelete" runat="server" Text="Delete" ToolTip="Delete" OnClientClicking="rbDelete_OnClientClicking">
                                </telerik:RadButton>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
            <tr>
                <td valign="top">
                    <table>
                        <tr>
                            <td valign="top">
                                <fieldset>
                                    <legend>
                                        <asp:Label ID="lblBox12" runat="server" Text="Box 12" Font-Bold="true">
                                        </asp:Label>
                                    </legend>
                                    <table>
                                        <tr>
                                            <td valign="top">
                                                <telerik:RadGrid ID="rgBox12" runat="server" GridLines="None" GroupPanelPosition="Top"
                                                    AllowFilteringByColumn="true" AllowMultiColumnSorting="true" AllowSorting="true">
                                                    <ValidationSettings ValidationGroup="vgW2Prints12" />
                                                    <ClientSettings Selecting-AllowRowSelect="true" AllowKeyboardNavigation="false">
                                                        <ClientEvents OnGridCreated="rgBox12_OnGridCreated" OnCommand="rgBox12_OnCommand"
                                                            OnRowDataBound="rgBox12_OnRowDataBound" />
                                                    </ClientSettings>
                                                    <MasterTableView AutoGenerateColumns="false" CommandItemDisplay="top" AllowMultiColumnSorting="true"
                                                        ClientDataKeyNames="w2_print_box12_id, box_code, box_amount">
                                                        <NoRecordsTemplate>
                                                            <left>
                                                                    No Records to display.
                                                                </left>
                                                        </NoRecordsTemplate>
                                                        <CommandItemTemplate>
                                                            <table id="tblCommItemTmplte" runat="server" width="100%">
                                                                <tr>
                                                                    <td style="width: 20px">
                                                                        <asp:ImageButton ID="AddnewBox12" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                                            ToolTip="Add Box12" CommandName="InitInsert" OnClientClick="return addNewBox12_OnClientClick(this);" />
                                                                    </td>
                                                                    <td style="white-space: nowrap;">
                                                                        <asp:LinkButton ID="lnkAddBtn" runat="server" CommandName="InitInsert" Text="Add Box12"
                                                                            OnClientClick="return addNewBox12_OnClientClick(this);"></asp:LinkButton>
                                                                    </td>
                                                                    <td align="right" style="white-space: nowrap; width: 70px;">
                                                                        <asp:LinkButton ID="lnkBox12ClearFilter" runat="server" Text="Clear Filter" OnClientClick="return lnkBox12ClearFilter_OnClientClick(this);"></asp:LinkButton>
                                                                    </td>
                                                                    <td align="right" style="white-space: nowrap; width: 63px;">
                                                                        <asp:LinkButton ID="lnkBox12ShowHideFilter" runat="server" Text="Show Filter" OnClientClick="return lnkBox12ShowHideFilter_OnClientClick(this);">
                                                                        </asp:LinkButton>
                                                                    </td>
                                                                    <td align="right" width="20px" style="white-space: nowrap;">
                                                                        <asp:ImageButton ID="rbBox12imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                            OnClientClick="return rbBox12imgRefresh_OnclientClicked(this);" Width="18px"
                                                                            Height="18px" ToolTip="Refresh" />
                                                                    </td>
                                                                </tr>
                                                            </table>
                                                        </CommandItemTemplate>
                                                        <Columns>
                                                            <telerik:GridEditCommandColumn ButtonType="ImageButton" InsertText="Save" UpdateText="Save"
                                                                UniqueName="Box12Edit">
                                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Width="10px" />
                                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Width="10px" />
                                                            </telerik:GridEditCommandColumn>
                                                            <telerik:GridBoundColumn DataField="box_code" FilterControlAltText="Filter box_code  column"
                                                                AllowSorting="true" HeaderText="Code" SortExpression="box_code" UniqueName="box_code"
                                                                FilterControlWidth="130px" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="180px" Font-Bold="true" />
                                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="180px" />
                                                            </telerik:GridBoundColumn>
                                                            <telerik:GridBoundColumn DataField="box_amount" FilterControlAltText="Filter box_amount  column"
                                                                AllowSorting="true" HeaderText="Amount" SortExpression="box_amount" UniqueName="box_amount"
                                                                FilterControlWidth="130px" AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo">
                                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="180px" Font-Bold="true" />
                                                                <ItemStyle HorizontalAlign="right" VerticalAlign="Top" Width="180px" />
                                                            </telerik:GridBoundColumn>
                                                            <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" FilterControlAltText="Filter DeleteCommandColumn column"
                                                                UniqueName="Box12DeleteColumn">
                                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="10px" Wrap="False" />
                                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="10px" Wrap="False" />
                                                            </telerik:GridButtonColumn>
                                                        </Columns>
                                                    </MasterTableView>
                                                </telerik:RadGrid>
                                            </td>
                                        </tr>
                                    </table>
                                </fieldset>
                            </td>
                            <td valign="top">
                                <fieldset>
                                    <legend>
                                        <asp:Label ID="lblBox14" runat="server" Text="Box 14" Font-Bold="true">
                                        </asp:Label>
                                    </legend>
                                    <table>
                                        <tr>
                                            <td valign="top">
                                                <telerik:RadGrid ID="rgBox14" runat="server" GridLines="None" GroupPanelPosition="Top"
                                                    AllowFilteringByColumn="true" AllowMultiColumnSorting="true" AllowSorting="true">
                                                    <ValidationSettings ValidationGroup="vgW2Prints14" />
                                                    <ClientSettings Selecting-AllowRowSelect="true" AllowKeyboardNavigation="false">
                                                        <ClientEvents OnGridCreated="rgBox12_OnGridCreated" OnCommand="rgBox14_OnCommand"
                                                            OnRowDataBound="rgBox14_OnRowDataBound" />
                                                    </ClientSettings>
                                                    <MasterTableView AutoGenerateColumns="false" CommandItemDisplay="top" AllowMultiColumnSorting="true"
                                                        ClientDataKeyNames="w2_print_box14_id, box_print_value, box_code, box_amount">
                                                        <NoRecordsTemplate>
                                                            <left>
                                                                    No Records to display.
                                                                </left>
                                                        </NoRecordsTemplate>
                                                        <CommandItemTemplate>
                                                            <table id="tblCommItemTmplteBox14" runat="server" width="100%">
                                                                <tr>
                                                                    <td style="width: 20px">
                                                                        <asp:ImageButton ID="AddnewBox14" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                                            ToolTip="Add Box14" CommandName="InitInsert" OnClientClick="return addNewBox14_OnClientClick(this);" />
                                                                    </td>
                                                                    <td style="white-space: nowrap;">
                                                                        <asp:LinkButton ID="lnkAddBtn14" runat="server" CommandName="InitInsert" Text="Add Box14"
                                                                            OnClientClick="return addNewBox14_OnClientClick(this);"></asp:LinkButton>
                                                                    </td>
                                                                    <td align="right" style="white-space: nowrap; width: 70px;">
                                                                        <asp:LinkButton ID="lnkBox14ClearFilter" runat="server" Text="Clear Filter" OnClientClick="return lnkBox14ClearFilter_OnClientClick(this);"
                                                                            Visible="true">
                                                                        </asp:LinkButton>
                                                                    </td>
                                                                    <td align="right" style="white-space: nowrap; width: 63px;">
                                                                        <asp:LinkButton ID="lnkBox14ShowHideFilter" runat="server" Text="Show Filter" OnClientClick="return lnkBox14ShowHideFilter_OnClientClick(this);">
                                                                        </asp:LinkButton>
                                                                    </td>
                                                                    <td align="right" width="20px" style="white-space: nowrap;">
                                                                        <asp:ImageButton ID="imgRefresh14" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                            OnClientClick="return rbBox12imgRefresh_OnclientClicked(this);" Width="18px"
                                                                            Height="18px" ToolTip="Refresh" />
                                                                    </td>
                                                                </tr>
                                                            </table>
                                                        </CommandItemTemplate>
                                                        <Columns>
                                                            <telerik:GridEditCommandColumn ButtonType="ImageButton" InsertText="Save" UpdateText="Save"
                                                                UniqueName="Box14Edit">
                                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Width="10px" />
                                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Width="10px" />
                                                            </telerik:GridEditCommandColumn>
                                                            <telerik:GridBoundColumn DataField="box_print_value" FilterControlAltText="Filter box_print_value  column"
                                                                AllowSorting="true" HeaderText="Print Value" SortExpression="box_print_value"
                                                                CurrentFilterFunction="StartsWith" UniqueName="box_print_value" FilterControlWidth="130px"
                                                                AutoPostBackOnFilter="true">
                                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="180px" Font-Bold="true" />
                                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="180px" />
                                                            </telerik:GridBoundColumn>
                                                            <telerik:GridBoundColumn DataField="box_code" FilterControlAltText="Filter box_code  column"
                                                                AllowSorting="true" HeaderText="Code" SortExpression="box_code" UniqueName="box_code"
                                                                FilterControlWidth="130px" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="180px" Font-Bold="true" />
                                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="180px" />
                                                            </telerik:GridBoundColumn>
                                                            <telerik:GridBoundColumn DataField="box_amount" FilterControlAltText="Filter box_amount  column"
                                                                AllowSorting="true" HeaderText="Amount" SortExpression="box_amount" UniqueName="box_amount"
                                                                FilterControlWidth="130px" AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo">
                                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="180px" Font-Bold="true" />
                                                                <ItemStyle HorizontalAlign="right" VerticalAlign="Top" Width="180px" />
                                                            </telerik:GridBoundColumn>
                                                            <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" FilterControlAltText="Filter DeleteCommandColumn column"
                                                                UniqueName="Box14DeleteColumn">
                                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="10px" Wrap="False" />
                                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="10px" Wrap="False" />
                                                            </telerik:GridButtonColumn>
                                                        </Columns>
                                                    </MasterTableView>
                                                </telerik:RadGrid>
                                            </td>
                                        </tr>
                                    </table>
                                </fieldset>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
            <tr>
                <td valign="top">
                    <table>
                        <tr>
                            <td valign="top">
                                <fieldset>
                                    <legend>
                                        <asp:Label ID="lblStateTaxDetails" runat="server" Text="State Tax Details" Font-Bold="true">
                                        </asp:Label>
                                    </legend>
                                    <table>
                                        <tr>
                                            <td valign="top">
                                                <telerik:RadGrid ID="rgStateTaxDetails" runat="server" GridLines="None" GroupPanelPosition="Top"
                                                    AllowFilteringByColumn="true" AllowMultiColumnSorting="true" AllowSorting="true">
                                                    <ValidationSettings ValidationGroup="vgW2PrintsState" />
                                                    <ClientSettings Selecting-AllowRowSelect="true" AllowKeyboardNavigation="false">
                                                        <ClientEvents OnGridCreated="rgBox12_OnGridCreated" OnCommand="rgStateTaxDetails_OnCommand"
                                                            OnRowDataBound="rgStateTaxDetails_OnRowDataBound" />
                                                    </ClientSettings>
                                                    <MasterTableView AutoGenerateColumns="false" CommandItemDisplay="top" AllowMultiColumnSorting="true"
                                                        ClientDataKeyNames="w2_print_state_id, state_code, state_id_number, state_wage, state_tax">
                                                        <NoRecordsTemplate>
                                                            <left>
                                                                    No Records to display.
                                                                </left>
                                                        </NoRecordsTemplate>
                                                        <CommandItemTemplate>
                                                            <table id="tblCommItemTmplteState" runat="server" width="100%">
                                                                <tr>
                                                                    <td style="width: 20px">
                                                                        <asp:ImageButton ID="AddnewStatetaxDet" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                                            ToolTip="Add State Tax Details" CommandName="InitInsert" OnClientClick="return addNewStateTaxDetails_OnClientClick(this);" />
                                                                    </td>
                                                                    <td style="white-space: nowrap;">
                                                                        <asp:LinkButton ID="lnkAddBtnStatetaxDet" runat="server" CommandName="InitInsert"
                                                                            Text="Add State Tax Details" OnClientClick="return addNewStateTaxDetails_OnClientClick(this);"></asp:LinkButton>
                                                                    </td>
                                                                    <td align="right" style="white-space: nowrap; width: 70px;">
                                                                        <asp:LinkButton ID="lnkStateClearFilter" runat="server" Text="Clear Filter" OnClientClick="return lnkStateClearFilter_OnClientClick(this);">
                                                                        </asp:LinkButton>
                                                                    </td>
                                                                    <td align="right" style="white-space: nowrap; width: 63px;">
                                                                        <asp:LinkButton ID="lnkStateShowHideFilter" runat="server" Text="Show Filter" OnClientClick="return lnkStateShowHideFilter_OnClientClick(this);">
                                                                        </asp:LinkButton>
                                                                    </td>
                                                                    <td align="right" width="20px" style="white-space: nowrap;">
                                                                        <asp:ImageButton ID="imgRefreshState" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                            OnClientClick="return rbBox12imgRefresh_OnclientClicked(this);" Width="18px"
                                                                            Height="18px" ToolTip="Refresh" />
                                                                    </td>
                                                                </tr>
                                                            </table>
                                                        </CommandItemTemplate>
                                                        <Columns>
                                                            <telerik:GridEditCommandColumn ButtonType="ImageButton" InsertText="Save" UpdateText="Save"
                                                                UniqueName="StateTaxDetailsEdit">
                                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Width="10px" />
                                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Width="10px" />
                                                            </telerik:GridEditCommandColumn>
                                                            <telerik:GridBoundColumn DataField="state_code" FilterControlAltText="Filter state_code  column"
                                                                AllowSorting="true" HeaderText="State" SortExpression="state_code" UniqueName="state_code"
                                                                FilterControlWidth="80px" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" Font-Bold="true" />
                                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="100px" />
                                                            </telerik:GridBoundColumn>
                                                            <telerik:GridBoundColumn DataField="state_id_number" FilterControlAltText="Filter state_id_number  column"
                                                                AllowSorting="true" HeaderText="Employer's State ID Number" SortExpression="state_id_number"
                                                                UniqueName="state_id_number" FilterControlWidth="150px" AutoPostBackOnFilter="true"
                                                                CurrentFilterFunction="StartsWith">
                                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="170px" Font-Bold="true" />
                                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="170px" />
                                                            </telerik:GridBoundColumn>
                                                            <telerik:GridBoundColumn DataField="state_wage" FilterControlAltText="Filter state_wage  column"
                                                                AllowSorting="true" HeaderText="State wages, tips etc" SortExpression="state_wage"
                                                                UniqueName="state_wage" FilterControlWidth="100px" AutoPostBackOnFilter="true"
                                                                CurrentFilterFunction="EqualTo">
                                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="130px" Font-Bold="true" />
                                                                <ItemStyle HorizontalAlign="right" VerticalAlign="Top" Width="130px" />
                                                            </telerik:GridBoundColumn>
                                                            <telerik:GridBoundColumn DataField="state_tax" FilterControlAltText="Filter state_tax  column"
                                                                AllowSorting="true" HeaderText="State Income Tax" SortExpression="state_tax"
                                                                UniqueName="state_tax" FilterControlWidth="100px" AutoPostBackOnFilter="true"
                                                                CurrentFilterFunction="EqualTo">
                                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="130px" Font-Bold="true" />
                                                                <ItemStyle HorizontalAlign="right" VerticalAlign="Top" Width="130px" />
                                                            </telerik:GridBoundColumn>
                                                            <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" FilterControlAltText="Filter DeleteCommandColumn column"
                                                                UniqueName="StateTaxDeleteColumn">
                                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="10px" Wrap="False" />
                                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="10px" Wrap="False" />
                                                            </telerik:GridButtonColumn>
                                                        </Columns>
                                                    </MasterTableView>
                                                </telerik:RadGrid>
                                            </td>
                                        </tr>
                                    </table>
                                </fieldset>
                            </td>
                            <td valign="top">
                                <fieldset>
                                    <legend>
                                        <asp:Label ID="lblLocalTaxDetails" runat="server" Text="Local Tax Details" Font-Bold="true">
                                        </asp:Label>
                                    </legend>
                                    <table>
                                        <tr>
                                            <td valign="top">
                                                <telerik:RadGrid ID="rgLocalTaxDetails" runat="server" GridLines="None" GroupPanelPosition="Top"
                                                    AllowFilteringByColumn="true" AllowMultiColumnSorting="true" AllowSorting="true">
                                                    <ValidationSettings ValidationGroup="vgW2PrintsLocal" />
                                                    <ClientSettings Selecting-AllowRowSelect="true" AllowKeyboardNavigation="false">
                                                        <ClientEvents OnGridCreated="rgBox12_OnGridCreated" OnCommand="rgLocalTaxDetails_OnCommand"
                                                            OnRowDataBound="rgLocalTaxDetails_OnRowDataBound" />
                                                    </ClientSettings>
                                                    <MasterTableView AutoGenerateColumns="false" CommandItemDisplay="top" AllowMultiColumnSorting="true"
                                                        ClientDataKeyNames="w2_print_local_id, local_wage, local_tax, locality_name">
                                                        <NoRecordsTemplate>
                                                            <left>
                                                                    No Records to display.
                                                                </left>
                                                        </NoRecordsTemplate>
                                                        <CommandItemTemplate>
                                                            <table id="tblCommItemTmplteLocal" runat="server" width="100%">
                                                                <tr>
                                                                    <td style="width: 20px">
                                                                        <asp:ImageButton ID="AddnewLocaltaxDet" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                                            ToolTip="Add Local Tax Details" CommandName="InitInsert" OnClientClick="return addNewLocalTaxDetails_OnClientClick(this);" />
                                                                    </td>
                                                                    <td style="white-space: nowrap;">
                                                                        <asp:LinkButton ID="lnkAddBtnLocaltaxDet" runat="server" CommandName="InitInsert"
                                                                            Text="Add Local Tax Details" OnClientClick="return addNewLocalTaxDetails_OnClientClick(this);"></asp:LinkButton>
                                                                    </td>
                                                                    <td align="right" style="white-space: nowrap; width: 70px;">
                                                                        <asp:LinkButton ID="lnkLocalClearFilter" runat="server" Text="Clear Filter" OnClientClick="return lnkStateClearFilter_OnClientClick(this);"
                                                                            Visible="true">
                                                                        </asp:LinkButton>
                                                                    </td>
                                                                    <td align="right" style="white-space: nowrap; width: 63px;">
                                                                        <asp:LinkButton ID="lnkLocalShowHideFilter" runat="server" Text="Show Filter" OnClientClick="return lnkLocalShowHideFilter_OnClientClick(this);"
                                                                            Visible="true">
                                                                        </asp:LinkButton>
                                                                    </td>
                                                                    <td align="right" width="20px" style="white-space: nowrap;">
                                                                        <asp:ImageButton ID="imgRefreshLocal" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                            OnClientClick="return rbBox12imgRefresh_OnclientClicked(this);" Width="18px"
                                                                            Height="18px" ToolTip="Refresh" />
                                                                    </td>
                                                                </tr>
                                                            </table>
                                                        </CommandItemTemplate>
                                                        <Columns>
                                                            <telerik:GridEditCommandColumn ButtonType="ImageButton" InsertText="Save" UpdateText="Save"
                                                                UniqueName="LocalTaxEdit">
                                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Width="10px" />
                                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Width="10px" />
                                                            </telerik:GridEditCommandColumn>
                                                            <telerik:GridBoundColumn DataField="local_wage" FilterControlAltText="Filter local_wage  column"
                                                                AllowSorting="true" HeaderText="Local wages, tips, etc" SortExpression="local_wage"
                                                                UniqueName="local_wage" FilterControlWidth="120px" AutoPostBackOnFilter="true"
                                                                CurrentFilterFunction="EqualTo">
                                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="150px" Font-Bold="true" />
                                                                <ItemStyle HorizontalAlign="right" VerticalAlign="Top" Width="150px" />
                                                            </telerik:GridBoundColumn>
                                                            <telerik:GridBoundColumn DataField="local_tax" FilterControlAltText="Filter local_tax  column"
                                                                AllowSorting="true" HeaderText="Local Income Tax" SortExpression="local_tax"
                                                                UniqueName="local_tax" FilterControlWidth="120px" AutoPostBackOnFilter="true"
                                                                CurrentFilterFunction="EqualTo">
                                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="150px" Font-Bold="true" />
                                                                <ItemStyle HorizontalAlign="right" VerticalAlign="Top" Width="150px" />
                                                            </telerik:GridBoundColumn>
                                                            <telerik:GridBoundColumn DataField="locality_name" FilterControlAltText="Filter locality_name  column"
                                                                AllowSorting="true" HeaderText="Locality Name" SortExpression="locality_name"
                                                                UniqueName="locality_name" FilterControlWidth="150px" AutoPostBackOnFilter="true"
                                                                CurrentFilterFunction="StartsWith">
                                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="200px" Font-Bold="true" />
                                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="200px" />
                                                            </telerik:GridBoundColumn>
                                                            <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" FilterControlAltText="Filter DeleteCommandColumn column"
                                                                UniqueName="LocalTaxDeleteColumn">
                                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="10px" Wrap="False" />
                                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="10px" Wrap="False" />
                                                            </telerik:GridButtonColumn>
                                                        </Columns>
                                                    </MasterTableView>
                                                </telerik:RadGrid>
                                            </td>
                                        </tr>
                                    </table>
                                </fieldset>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
        </table>
        <table id="Windowscntrl" runat="server" style="display: none;">
            <tr>
                <td>
                    <telerik:RadWindow ID="rwBox12" runat="server" Modal="true" VisibleStatusbar="false"
                        Behaviors="Move, Close" Width="450px" Height="130px">
                        <ContentTemplate>
                            <table width="100%">
                                <tr>
                                    <td valign="top">
                                        <asp:Label ID="lblBox12Code" runat="server" Text="Code:"></asp:Label>
                                    </td>
                                    <td valign="top" width="150px">
                                        <telerik:RadTextBox ID="rtbBox12Code" ClientEvents-OnKeyPress="RestrictEnterKey"
                                            TabIndex="1" Width="100px" MaxLength="2" runat="server">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblrfvBox12Code" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvBox12Code" runat="server" ControlToValidate="rtbBox12Code"
                                            Font-Size="Smaller" ErrorMessage="Please enter Box12 Code" ForeColor="Red" ValidationGroup="vgW2Prints12"
                                            Font-Bold="false" Display="Dynamic"></asp:RequiredFieldValidator>
                                    </td>
                                    <td valign="top">
                                        <asp:Label ID="lblBox12Amount" runat="server" Text="Amount: "></asp:Label>
                                    </td>
                                    <td valign="top">
                                        <telerik:RadNumericTextBox ID="rtbBox12Amount" ClientEvents-OnKeyPress="RestrictEnterKey"
                                            TabIndex="2" Width="120px" runat="server" EnabledStyle-HorizontalAlign="Right"
                                            NumberFormat-DecimalDigits="2" MaxLength="13">
                                        </telerik:RadNumericTextBox>
                                        <asp:Label ID="lblrfvBox12Amount" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvBox12Amount" runat="server" ControlToValidate="rtbBox12Amount"
                                            Font-Size="Smaller" ErrorMessage="Please enter Box Amount" ForeColor="Red" ValidationGroup="vgW2Prints12"
                                            Font-Bold="false" Display="Dynamic"></asp:RequiredFieldValidator>
                                        <asp:RangeValidator ID="rvBox12Amount" runat="server" MinimumValue="-9999999.99"
                                            MaximumValue="9999999.99" ControlToValidate="rtbBox12Amount" ValidationGroup="vgW2Prints12"
                                            ForeColor="Red" Font-Size="Smaller" Font-Bold="false" Display="Dynamic" Type="Currency"
                                            Text="Field must be of form 9999999.99"></asp:RangeValidator>
                                    </td>
                                </tr>
                                <tr>
                                </tr>
                                <tr align="center">
                                    <td colspan="4" align="center" valign="top">
                                        <telerik:RadButton ID="rbBox12Save" runat="server" Text="Save" TabIndex="3" Width="90px"
                                            CausesValidation="true" ValidationGroup="vgW2Prints12" ToolTip="Save" AutoPostBack="false"
                                            OnClientClicking="rbBox12Save_OnClientClicking">
                                        </telerik:RadButton>
                                        <telerik:RadButton ID="rbBox12Cancel" runat="server" TabIndex="4" Text="Cancel" ToolTip="Cancel"
                                            Width="90px" AutoPostBack="false" OnClientClicked="rbBox12Cancel_OnClientClicking">
                                        </telerik:RadButton>
                                    </td>
                                </tr>
                            </table>
                        </ContentTemplate>
                    </telerik:RadWindow>
                </td>
                <td>
                    <telerik:RadWindow ID="rwBox14" runat="server" Modal="true" VisibleStatusbar="false"
                        Behaviors="Move, Close" Width="500px" Height="170px">
                        <ContentTemplate>
                            <table width="100%">
                                <tr>
                                    <td valign="top">
                                        <asp:Label ID="lblBox14PrintValue" runat="server" Text="Print Value:"></asp:Label>
                                    </td>
                                    <td valign="top" width="170px">
                                        <telerik:RadTextBox ID="rtbBox14PrintValue" Width="100px" runat="server" TabIndex="1">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblrfvBox14PrintValue" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvBox14PrintValue" runat="server" ControlToValidate="rtbBox14PrintValue"
                                            Font-Size="Smaller" ErrorMessage="Please enter Box14 Print Value" ForeColor="Red"
                                            ValidationGroup="vgW2Prints14" Font-Bold="false" Display="Dynamic"></asp:RequiredFieldValidator>
                                    </td>
                                    <td valign="top">
                                        <asp:Label ID="lblBox14Code" runat="server" Text="Code:"></asp:Label>
                                    </td>
                                    <td valign="top" width="150px">
                                        <telerik:RadTextBox ID="rtbBox14Code" ClientEvents-OnKeyPress="RestrictEnterKey"
                                            TabIndex="2" Width="100px" MaxLength="10" runat="server">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblrfvBox14Code" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvBox14Code" runat="server" ControlToValidate="rtbBox14Code"
                                            Font-Size="Smaller" ErrorMessage="Please enter Box14 Code" ForeColor="Red" ValidationGroup="vgW2Prints14"
                                            Font-Bold="false" Display="Dynamic"></asp:RequiredFieldValidator>
                                    </td>
                                </tr>
                                <tr>
                                </tr>
                                <tr>
                                    <td valign="top">
                                        <asp:Label ID="lblBox14Amount" runat="server" Text="Amount: "></asp:Label>
                                    </td>
                                    <td valign="top">
                                        <telerik:RadNumericTextBox ID="rtbBox14Amount" Width="120px" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                            EnabledStyle-HorizontalAlign="Right" NumberFormat-DecimalDigits="2" MaxLength="13"
                                            TabIndex="3">
                                        </telerik:RadNumericTextBox>
                                        <asp:Label ID="lblrfvBox14Amount" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvBox14Amount" runat="server" ControlToValidate="rtbBox14Amount"
                                            Font-Size="Smaller" ErrorMessage="Please enter Box Amount" ForeColor="Red" ValidationGroup="vgW2Prints14"
                                            Font-Bold="false" Display="Dynamic"></asp:RequiredFieldValidator>
                                        <asp:RangeValidator ID="rvBox14Amount" runat="server" MinimumValue="-9999999.99"
                                            MaximumValue="9999999.99" ControlToValidate="rtbBox14Amount" ValidationGroup="vgW2Prints14"
                                            ForeColor="Red" Font-Size="Smaller" Font-Bold="false" Display="Dynamic" Type="Currency"
                                            Text="Field must be of form 9999999.99"></asp:RangeValidator>
                                    </td>
                                </tr>
                                <tr>
                                </tr>
                                <tr>
                                </tr>
                                <tr align="center">
                                    <td colspan="4" align="center" valign="top">
                                        <telerik:RadButton ID="rbBox14Save" runat="server" Text="Save" TabIndex="4" Width="90px"
                                            CausesValidation="true" ValidationGroup="vgW2Prints14" ToolTip="Save" AutoPostBack="false"
                                            OnClientClicking="rbBox14Save_OnClientClicking">
                                        </telerik:RadButton>
                                        <telerik:RadButton ID="rbBox14Cancel" runat="server" TabIndex="5" Text="Cancel" ToolTip="Cancel"
                                            Width="90px" AutoPostBack="false" OnClientClicked="rbBox14Cancel_OnClientClicking">
                                        </telerik:RadButton>
                                    </td>
                                </tr>
                            </table>
                        </ContentTemplate>
                    </telerik:RadWindow>
                </td>
                <td>
                    <telerik:RadWindow ID="rwStateTaxDetails" runat="server" Modal="true" VisibleStatusbar="false"
                        Behaviors="Move, Close" Width="680px" Height="190px">
                        <ContentTemplate>
                            <table width="100%">
                                <tr>
                                    <td valign="top">
                                        <asp:Label ID="lblStateTaxDetailsGd" runat="server" Text="State Code">
                                        </asp:Label>
                                    </td>
                                    <td valign="top" width="60px">
                                        <telerik:RadTextBox ID="rtbStateTaxDetails" ClientEvents-OnKeyPress="RestrictEnterKey"
                                            MaxLength="2" runat="server" Width="50px" TabIndex="1">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblrfvStateTaxDetails" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvStateTaxDetails" runat="server" ControlToValidate="rtbStateTaxDetails"
                                            Font-Size="Smaller" ErrorMessage="Please enter State" ForeColor="Red" ValidationGroup="vgW2PrintsState"
                                            Font-Bold="false" Display="Dynamic"></asp:RequiredFieldValidator>
                                    </td>
                                    <td valign="top" width="200px">
                                        <asp:Label ID="lblEmployeeStateIDNum" runat="server" Width="180px" Text="Employee's State ID Number">
                                        </asp:Label>
                                    </td>
                                    <td valign="top" width="120px">
                                        <telerik:RadTextBox ID="rtbEmployeeStateIDNum" ClientEvents-OnKeyPress="RestrictEnterKey"
                                            TabIndex="2" runat="server" MaxLength="20" Width="100px">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblrfvEmployeeStateIDNum" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvEmployeeStateIDNum" runat="server" ControlToValidate="rtbEmployeeStateIDNum"
                                            Font-Size="Smaller" ErrorMessage="Please enter Emp State ID No" ForeColor="Red"
                                            ValidationGroup="vgW2PrintsState" Font-Bold="false" Display="Dynamic"></asp:RequiredFieldValidator>
                                    </td>
                                </tr>
                                <tr>
                                </tr>
                                <tr>
                                    <td valign="top" width="130px">
                                        <asp:Label ID="lblStateWagesandTips" runat="server" Width="120px" Text="State, wages, tips etc">
                                        </asp:Label>
                                    </td>
                                    <td valign="top" width="120px">
                                        <telerik:RadNumericTextBox ID="rntbStateWagesTips" ClientEvents-OnKeyPress="RestrictEnterKey"
                                            TabIndex="3" runat="server" Width="100px" NumberFormat-DecimalDigits="2" EnabledStyle-HorizontalAlign="Right"
                                            MaxLength="13">
                                        </telerik:RadNumericTextBox>
                                        <asp:Label ID="lblrfvStateLocalWageTips" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvStateLocalWageTips" runat="server" ControlToValidate="rntbStateWagesTips"
                                            Font-Size="Smaller" ErrorMessage="Please enter State, wages, tips." ForeColor="Red"
                                            ValidationGroup="vgW2PrintsState" Font-Bold="false" Display="Dynamic"></asp:RequiredFieldValidator>
                                        <asp:RangeValidator ID="rvStateLWTips" runat="server" MinimumValue="-9999999.99"
                                            MaximumValue="9999999.99" ControlToValidate="rntbStateWagesTips" ValidationGroup="vgW2PrintsState"
                                            ForeColor="Red" Font-Size="Smaller" Font-Bold="false" Display="Dynamic" Type="Currency"
                                            Text="Field must be of form 9999999.99"></asp:RangeValidator>
                                    </td>
                                    <td valign="top">
                                        <asp:Label ID="lblStateIncomeTax" runat="server" Text="State Income Tax">
                                        </asp:Label>
                                    </td>
                                    <td valign="top" width="150px">
                                        <telerik:RadNumericTextBox ID="rntbStateIncomeTax" ClientEvents-OnKeyPress="RestrictEnterKey"
                                            TabIndex="4" runat="server" Width="100px" EnabledStyle-HorizontalAlign="Right"
                                            NumberFormat-DecimalDigits="2" MaxLength="13">
                                        </telerik:RadNumericTextBox>
                                        <asp:Label ID="lblrfvStateIncomeTax" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvStateIncomeTax" runat="server" ControlToValidate="rntbStateIncomeTax"
                                            Font-Size="Smaller" ErrorMessage="Please enter State Income Tax" ForeColor="Red"
                                            ValidationGroup="vgW2PrintsState" Font-Bold="false" Display="Dynamic"></asp:RequiredFieldValidator>
                                        <asp:RangeValidator ID="rvStateIT" runat="server" MinimumValue="-9999999.99" MaximumValue="9999999.99"
                                            ControlToValidate="rntbStateIncomeTax" ValidationGroup="vgW2PrintsState" ForeColor="Red"
                                            Font-Size="Smaller" Font-Bold="false" Display="Dynamic" Type="Currency" Text="Field must be of form 9999999.99"></asp:RangeValidator>
                                    </td>
                                </tr>
                                <tr>
                                </tr>
                                <tr>
                                </tr>
                                <tr align="center">
                                    <td colspan="4" align="center" valign="top">
                                        <telerik:RadButton ID="rbStateTaxDetailsSave" runat="server" Text="Save" TabIndex="5"
                                            Width="90px" CausesValidation="true" ValidationGroup="vgW2PrintsState" ToolTip="Save"
                                            AutoPostBack="false" OnClientClicking="rbStateTaxDetailsSave_OnclientClicking">
                                        </telerik:RadButton>
                                        <telerik:RadButton ID="rbStateTaxDetailsCancel" runat="server" TabIndex="6" Text="Cancel"
                                            ToolTip="Cancel" Width="90px" AutoPostBack="false" OnClientClicked="rbStateTaxDetailsCancel_OnClientClicking">
                                        </telerik:RadButton>
                                    </td>
                                </tr>
                            </table>
                        </ContentTemplate>
                    </telerik:RadWindow>
                </td>
                <td>
                    <telerik:RadWindow ID="rwLocalTaxDetails" runat="server" Modal="true" VisibleStatusbar="false"
                        Behaviors="Move, Close" Width="650px" Height="170px">
                        <ContentTemplate>
                            <table width="100%">
                                <tr>
                                    <td valign="top" style="width: 130px">
                                        <asp:Label ID="lblLocalWage" runat="server" Width="120px" Text="Local wages, tips,etc">
                                        </asp:Label>
                                    </td>
                                    <td valign="top" align="left">
                                        <telerik:RadNumericTextBox ID="rntbLocalWage" ClientEvents-OnKeyPress="RestrictEnterKey"
                                            TabIndex="1" runat="server" Width="110px" NumberFormat-DecimalDigits="2" EnabledStyle-HorizontalAlign="Right"
                                            MaxLength="13">
                                        </telerik:RadNumericTextBox>
                                        <asp:Label ID="lblrfvLocalWage" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvLocalWage" runat="server" ControlToValidate="rntbLocalWage"
                                            Font-Size="Smaller" ErrorMessage="Please enter Local wages, tips." ForeColor="Red"
                                            ValidationGroup="vgW2PrintsLocal" Font-Bold="false" Display="Dynamic"></asp:RequiredFieldValidator>
                                        <asp:RangeValidator ID="rvLocalWage" runat="server" MinimumValue="-9999999.99" MaximumValue="9999999.99"
                                            ControlToValidate="rntbLocalWage" ValidationGroup="vgW2PrintsLocal" ForeColor="Red"
                                            Font-Size="Smaller" Font-Bold="false" Display="Dynamic" Type="Currency" Text="Field must be of form 9999999.99"></asp:RangeValidator>
                                    </td>
                                    <td valign="top">
                                        <asp:Label ID="lblLocalIncomeTax" runat="server" Text="Local Income Tax">
                                        </asp:Label>
                                    </td>
                                    <td valign="top">
                                        <telerik:RadNumericTextBox ID="rntbLocalIncomeTax" ClientEvents-OnKeyPress="RestrictEnterKey"
                                            TabIndex="2" runat="server" Width="110px" NumberFormat-DecimalDigits="2" EnabledStyle-HorizontalAlign="Right"
                                            MaxLength="13">
                                        </telerik:RadNumericTextBox>
                                        <asp:Label ID="lblrfvLocalIncomeTax" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvLocalIncomeTax" runat="server" ControlToValidate="rntbLocalIncomeTax"
                                            Font-Size="Smaller" ErrorMessage="Please enter Local Income Tax" ForeColor="Red"
                                            ValidationGroup="vgW2PrintsLocal" Font-Bold="false" Display="Dynamic"></asp:RequiredFieldValidator>
                                        <asp:RangeValidator ID="rvLocalIT" runat="server" MinimumValue="-9999999.99" MaximumValue="9999999.99"
                                            ControlToValidate="rntbLocalIncomeTax" ValidationGroup="vgW2PrintsLocal" ForeColor="Red"
                                            Font-Size="Smaller" Font-Bold="false" Display="Dynamic" Type="Currency" Text="Field must be of form 9999999.99"></asp:RangeValidator>
                                    </td>
                                </tr>
                                <tr>
                                    <td valign="top" style="width: 130px">
                                        <asp:Label ID="lblLocalityName" runat="server" Width="130px" Text="Locality Name">
                                        </asp:Label>
                                    </td>
                                    <td>
                                        <telerik:RadTextBox ID="rtbLocalityName" ClientEvents-OnKeyPress="RestrictEnterKey"
                                            MaxLength="60" TabIndex="3" runat="server" Width="110px">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblrfvLocalityName" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvLocalityName" runat="server" ControlToValidate="rtbLocalityName"
                                            Font-Size="Smaller" ErrorMessage="Please enter Locality Name" ForeColor="Red"
                                            ValidationGroup="vgW2PrintsLocal" Font-Bold="false" Display="Dynamic"></asp:RequiredFieldValidator>
                                    </td>
                                </tr>
                                <tr>
                                </tr>
                                <tr>
                                </tr>
                                <tr align="center">
                                    <td colspan="4" align="center" valign="top">
                                        <telerik:RadButton ID="rbLocalTaxDetailsSave" runat="server" Text="Save" TabIndex="4"
                                            Width="90px" CausesValidation="true" ValidationGroup="vgW2PrintsLocal" ToolTip="Save"
                                            AutoPostBack="false" OnClientClicking="rbLocalTaxDetailSave_OnclientClicking">
                                        </telerik:RadButton>
                                        <telerik:RadButton ID="rbLocalTaxDetailsCancel" runat="server" TabIndex="5" Text="Cancel"
                                            ToolTip="Cancel" Width="90px" AutoPostBack="false" OnClientClicked="rbLocalTaxDetailsCancel_OnClientClicking">
                                        </telerik:RadButton>
                                    </td>
                                </tr>
                            </table>
                        </ContentTemplate>
                    </telerik:RadWindow>
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
