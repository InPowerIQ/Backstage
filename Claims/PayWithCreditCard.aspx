<%@ Page Language="VB" AutoEventWireup="false" CodeFile="PayWithCreditCard.aspx.vb"
    Inherits="Claims_PayWithCreditCard" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmPayWithCC" runat="server">
    <telerik:RadScriptManager ID="rsmPayWithCC" runat="server" EnablePageMethods="true"
        AsyncPostBackTimeout="9000">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
            </asp:ScriptReference>
        </Scripts>
    </telerik:RadScriptManager>
    <telerik:RadAjaxLoadingPanel ID="ralpPayWithCC" runat="server">
    </telerik:RadAjaxLoadingPanel>
    <telerik:RadAjaxManager ID="ramPayWithCC" runat="server" ClientEvents-OnRequestStart="OnRequestStart">
        <AjaxSettings>
            <telerik:AjaxSetting AjaxControlID="tblPayWithCC">
                <UpdatedControls>
                    <telerik:AjaxUpdatedControl ControlID="tblPayWithCC" LoadingPanelID="ralpPayWithCC" />
                </UpdatedControls>
            </telerik:AjaxSetting>
        </AjaxSettings>
        <AjaxSettings>
            <telerik:AjaxSetting AjaxControlID="tblButtons">
                <UpdatedControls>
                    <telerik:AjaxUpdatedControl ControlID="tblButtons" LoadingPanelID="ralpPayWithCC" />
                </UpdatedControls>
            </telerik:AjaxSetting>
        </AjaxSettings>
    </telerik:RadAjaxManager>
    <telerik:RadScriptBlock ID="rsbPayWithCC" runat="server">
        <script language="javascript" type="text/javascript">
            var PayWithCreditCardRecords, currentUpdatedControl = "";

            function pageLoad() {
                $(document).ready(function () { $("input").attr("autocomplete", "off"); });
                $telerik.findElement($find("<%= rgPayWithCC.ClientID %>").get_element(), "lnkShowFilter").click();
                BindPaywithCC();
            }

            function OnRequestStart(sender, args) {
                if ((args.get_eventTarget().indexOf("btnImage") >= 0)) {
                    args.set_enableAjax(false);
                }
                if ((args.get_eventTarget().indexOf("rbtnEOB") >= 0)) {
                    args.set_enableAjax(false);
                }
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

            function rgPayWithCC_OnGridCreated(sender, args) {
                var scrollArea = sender.GridDataDiv;
                var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                if (80 > dataHeight) {
                    scrollArea.style.height = dataHeight + 17 + "px";
                }
                else {
                    scrollArea.style.height = 80 + "px";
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

            function rbtnDeny_OnClientClicking(sender, args) {
                if ($find("rgPayWithCC").get_masterTableView().get_selectedItems().length > 0) {
                    var status = $find("rgPayWithCC").get_masterTableView().get_selectedItems()[0].getDataKeyValue("status")
                    var contact_phone = $find("rgPayWithCC").get_masterTableView().get_selectedItems()[0].getDataKeyValue("contact_phone");
                    var contact_person = $find("rgPayWithCC").get_masterTableView().get_selectedItems()[0].getDataKeyValue("contact_person");
                    document.getElementById("<%=hfProviderPtyID.ClientID %>").value = $find("rgPayWithCC").get_masterTableView().get_selectedItems()[0].getDataKeyValue("provider_pty_id");
                    document.getElementById("<%=hfCcClmPayId.ClientID %>").value = $find("rgPayWithCC").get_masterTableView().get_selectedItems()[0].getDataKeyValue("cc_clm_pay_id");
                    //Validate the button
                    if (status != 'NEW') {
                        alert("Can not DENY the Payment as the Current Status is " + status);
                        return false;
                    }
                    // Validate the mandatory informations for Credit Card Payments
                    if (contact_phone == null) {
                        alert("Please enter the Contact Phone Details for this Provider");
                        return false;
                    }
                    if (contact_person == null) {
                        alert("Please enter the Person name ( from Provider Office) who denied the Credit Card");
                        return false;
                    }
                    // confirm with the user for Denial
                    if (confirm("This provider does not accept the Credit Card Payment. Are you sure want to confirm?")) {
                        document.getElementById("<%=btnDenyPayment.ClientID %>").click();
                        return false;
                    }
                }
            }

            function rbtnPay_OnClientClicking(sender, args) {

                if ($find("rgPayWithCC").get_masterTableView().get_selectedItems().length > 0) {
                    var status = $find("rgPayWithCC").get_masterTableView().get_selectedItems()[0].getDataKeyValue("status");
                    var contact_person = $find("rgPayWithCC").get_masterTableView().get_selectedItems()[0].getDataKeyValue("contact_person");
                    var authorization_code = $find("rgPayWithCC").get_masterTableView().get_selectedItems()[0].getDataKeyValue("authorization_code");
                    var ConfirmPayment = String.format("{0:n}", $find("rgPayWithCC").get_masterTableView().get_selectedItems()[0].getDataKeyValue("ConfirmPayment"));
                    document.getElementById("<%=hfCcClmPayId.ClientID %>").value = $find("rgPayWithCC").get_masterTableView().get_selectedItems()[0].getDataKeyValue("cc_clm_pay_id");
                    document.getElementById("<%=hfProviderPtyID.ClientID %>").value = $find("rgPayWithCC").get_masterTableView().get_selectedItems()[0].getDataKeyValue("provider_pty_id");
                    document.getElementById("<%=hfContactPhone.ClientID %>").value = ($find("rgPayWithCC").get_masterTableView().get_selectedItems()[0].getDataKeyValue("contact_phone") == null ? "" : $find("rgPayWithCC").get_masterTableView().get_selectedItems()[0].getDataKeyValue("contact_phone"));

                    // Validate the button
                    if (status != 'NEW') {
                        alert('Can not MAKE the Payment as the Current Payment Status is ' + status);
                        args.set_cancel(true);
                        return false;
                    }
                    // Validate the mandatory informations for Credit Card Payments
                    if (document.getElementById("<%=hfContactPhone.ClientID %>").value == "") {
                        alert('Please enter the Contact Phone Details for Payment');
                        args.set_cancel(true);
                        return false;
                    }

                    if (contact_person == null) {
                        alert('Please enter the Person name ( from Provider Office) who charged the Credit Card');
                        args.set_cancel(true);
                        return false;
                    }
                    if (authorization_code == null) {
                        alert('Please enter the Authorization/Confirmation Code for the Credit Card Payment');
                        args.set_cancel(true);
                        return false;
                    }
                    // confirm with the user for Payments
                    if (confirm('Are you sure want to confirm for this provider to charge the Credit Card for $' + ConfirmPayment + '?')) {
                        document.getElementById("<%=btnMakePayment.ClientID %>").click();
                    }
                }
            }
            function rbtnRelease_OnClientClicking(sender, args) {
                if ($find("rgPayWithCC").get_masterTableView().get_selectedItems().length > 0) {
                    var providerFirstName = "";
                    var status = $find("rgPayWithCC").get_masterTableView().get_selectedItems()[0].getDataKeyValue("status");
                    var contact_phone = $find("rgPayWithCC").get_masterTableView().get_selectedItems()[0].getDataKeyValue("contact_phone");
                    var contact_person = $find("rgPayWithCC").get_masterTableView().get_selectedItems()[0].getDataKeyValue("contact_person");
                    var provider_pty_id = $find("rgPayWithCC").get_masterTableView().get_selectedItems()[0].getDataKeyValue("provider_pty_id");
                    var authorization_code = $find("rgPayWithCC").get_masterTableView().get_selectedItems()[0].getDataKeyValue("authorization_code");
                    var ConfirmPayment = String.format("{0:n}", $find("rgPayWithCC").get_masterTableView().get_selectedItems()[0].getDataKeyValue("ConfirmPayment"));
                    var providerName = $find("rgPayWithCC").get_masterTableView().get_selectedItems()[0].getDataKeyValue("providerName");
                    if ($find("rgPayWithCC").get_masterTableView().get_selectedItems()[0].getDataKeyValue("providerFirstName") != null) {
                        providerFirstName = $find("rgPayWithCC").get_masterTableView().get_selectedItems()[0].getDataKeyValue("providerFirstName");
                    }
                    else {
                        providerFirstName = "";
                    }
                    document.getElementById("<%=hfCcClmPayId.ClientID %>").value = $find("rgPayWithCC").get_masterTableView().get_selectedItems()[0].getDataKeyValue("cc_clm_pay_id");

                    if (status != 'NEW') {
                        alert('Can not Release the Payment as the Current Payment Status is ' + status);
                        return false;
                    }
                    if (confirm('Are you sure DO NOT want to pay this claim by Credit Card (Prov: ' + providerName + ', ' + providerFirstName + ' for Amount $' + ConfirmPayment + '?')) {
                        document.getElementById("<%=btnRelease.ClientID %>").click();
                    }
                }
            }


            function rbtnView_OnClientClicking(sender, args) {
                if ($find("rgPayWithCC").get_masterTableView().get_selectedItems().length > 0) {
                    document.getElementById("<%=hfClmHdrID.ClientID %>").value = $find("rgPayWithCC").get_masterTableView().get_selectedItems()[0].getDataKeyValue("clm_hdr_id");
                    var clm_hdr_id = document.getElementById("<%=hfClmHdrID.ClientID %>").value;
                    if (clm_hdr_id != "") {
                        wsClaims.GetClaimHdrDetails(clm_hdr_id, GetClaimHdrDtSuccess, GetClaimHdrDtFailure);
                    }
                }
                else {
                    alert("Please select a Provider");
                    args.set_cancel(true);
                }

            }

            //Added By Poorna.K (10-Oct-16) --- Begin
            function rbtnImage_OnClientClicking(sender, args) {
                if ($find("rgPayWithCC").get_masterTableView().get_selectedItems().length > 0) {
                    document.getElementById("<%=hfClmHdrID.ClientID %>").value = $find("rgPayWithCC").get_masterTableView().get_selectedItems()[0].getDataKeyValue("clm_hdr_id");
                    $find("<%= ralpPayWithCC.ClientID%>").show("<%= tblPayWithCC.ClientID%>");
                       if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                                var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                                var i;
                                for (i = 0; i < radioLength; i++) {
                                    if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                        if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                             PageMethods.ViewImage(document.getElementById("<%=hfClmHdrID.ClientID %>").value,"trdx",GetViewImageSuccess, GetViewImageFailure);
                                            break;
                                        }
                                        else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                            PageMethods.ViewImage(document.getElementById("<%=hfClmHdrID.ClientID %>").value,"rdf",GetViewImageSuccess, GetViewImageFailure);
                                            break;
                                        }
                                }
                            }
                        }
                            //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"
                        else {
                            if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                               PageMethods.ViewImage(document.getElementById("<%=hfClmHdrID.ClientID %>").value,"rdf",GetViewImageSuccess, GetViewImageFailure);
                            }
                            else {
                                PageMethods.ViewImage(document.getElementById("<%=hfClmHdrID.ClientID %>").value,"trdx",GetViewImageSuccess, GetViewImageFailure);
                            }
                        }
                   
                }
                else {
                    $find("<%= ralpPayWithCC.ClientID%>").hide("<%= tblPayWithCC.ClientID%>");
                    alert("There is no Image to Show");
                    return false;
                }
            }


            function GetViewImageSuccess(result) {
                if (result.split("|")[0] == "SUCCESS") {
                    if (result.split("|")[1] != "") {
                        document.getElementById("<%= hfFileName.ClientID %>").value = result.split("|")[1];
                        document.getElementById("<%= btnViewAttach.ClientID %>").click();
                    }
                    else if (result.split("|")[2] != "") {
                        wsClaims.GetAttachmentImage(result.split("|")[2],
                            function RunAttachmentSuccess(retval) {
                                if (retval.split("|")[0] == "SUCCESS") {
                                    document.getElementById("<%= hfFileName.ClientID %>").value = retval.split("|")[1];
                                    document.getElementById("<%=btnViewAttach.ClientID %>").click();
                                }
                                else {
                                    alert(retval.split("|")[0]);
                                }
                                $find("<%= ralpPayWithCC.ClientID%>").hide("<%= tblPayWithCC.ClientID%>");
                            },
                            function RunAttachmentFailure(retval) {
                                $find("<%= ralpPayWithCC.ClientID%>").hide("<%= tblPayWithCC.ClientID%>");
                                alert(retval.get_message());
                            });
                    }
                }
                else {
                    $find("<%= ralpPayWithCC.ClientID%>").hide("<%= tblPayWithCC.ClientID%>");
                    alert(result);
                }
                $find("<%= ralpPayWithCC.ClientID%>").hide("<%= tblPayWithCC.ClientID%>");
            }

            function GetViewImageFailure(result) {
                $find("<%= ralpPayWithCC.ClientID%>").hide("<%= tblPayWithCC.ClientID%>");
                alert(result.get_message());
            }

            function rbtnEOB_OnClientClicking(sender, args) {
                if ($find("rgPayWithCC").get_masterTableView().get_selectedItems().length > 0) {
                    document.getElementById("<%=hfClmHdrID.ClientID %>").value = $find("rgPayWithCC").get_masterTableView().get_selectedItems()[0].getDataKeyValue("clm_hdr_id");
                    $find("<%= ralpPayWithCC.ClientID%>").show("<%= tblPayWithCC.ClientID%>");
                    var paramList = "+P_CLM_HDR_ID=" + document.getElementById("<%= hfClmHdrID.ClientID%>").value;
                    //Report Conversion
                    // If Show_Report_Button="Y" and Default_to_trdx ="Y(or)N"
                    // If NewTechnolgy and rdf radio buttons are created
                    if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                        var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                        var i;
                        for (i = 0; i < radioLength; i++) {
                            if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                    PageMethods.RunPayWithCreditCardReport(paramList, RunReportSuccess, RunReportFailure);
                                    break;
                                }
                                else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                    wsBackStage.GetReportFileName("eob_trial", "PDF", paramList, RunReportSuccess, RunReportFailure);
                                    break;
                                }
                            }

                        }
                    }
                    //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"
                    else {
                        if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                            wsBackStage.GetReportFileName("eob_trial", "PDF", paramList, RunReportSuccess, RunReportFailure);
                        }
                        else {
                            PageMethods.RunPayWithCreditCardReport(paramList, RunReportSuccess, RunReportFailure);
                        }
                    }
                }
                else {
                    args.set_cancel(true);
                }
            }

            function RunReportSuccess(retval) {
                if (retval.split("|")[0] == "SUCCESS") {
                    document.getElementById("<%= hfFileName.ClientID %>").value = retval.split("|")[1];
                    document.getElementById("<%= btnViewAttach.ClientID %>").click();
                }
                else {
                    alert(retval.split("|")[0]);
                }
                $find("<%= ralpPayWithCC.ClientID%>").hide("<%= tblPayWithCC.ClientID%>");
            }

            function RunReportFailure(retval) {
                $find("<%= ralpPayWithCC.ClientID%>").hide("<%= tblPayWithCC.ClientID%>");
                alert(retval.get_message());
            }
            // --- End

            function GetClaimHdrDtSuccess(returnvalue) {
                if (returnvalue.length > 0) {
                    if (returnvalue[0].ErrMsg == "SUCCESS") {
                        frm_typ_id = returnvalue[0].frm_typ_id;
                        org_usr_id = returnvalue[0].org_usr_id;
                        frm_typ_code = returnvalue[0].frm_typ_code;
                        frmDesc = returnvalue[0].frmDesc;
                        clm_hdr_id = document.getElementById("<%= hfClmHdrID.ClientID %>").value;

                        GetRadWindowPayWithCC().BrowserWindow.pageLoad();
                        var page = GetRadWindowPayWithCC().BrowserWindow.CheckWindowOpen("Claims/ClaimsEntry.aspx?Formvalue=" + frm_typ_code);
                        if (page != "already_exist") {
                            GetRadWindowPayWithCC().BrowserWindow.openNewWindow("Claims/ClaimsEntry.aspx?Formvalue=" + clm_hdr_id + "," + frm_typ_code + "," + frm_typ_id + "," + org_usr_id + ",EDIT,ClaimQuery,|", frmDesc, null);
                        }
                    }
                }
            }

            function GetRadWindowPayWithCC() {
                var oWindow = null;
                if (window.radWindow) oWindow = window.radWindow; //Will work in Moz in all cases, including clasic dialog
                else if (window.frameElement.radWindow) oWindow = window.frameElement.radWindow; //IE (and Moz az well) 
                return oWindow;
            }

            function GetClaimHdrDtFailure(result) {
                alert(result.get_message());
            }

            function rgPayWithCC_OnRowClick(sender, args) {
                if (sender.get_masterTableView().get_selectedItems().length > 0) {
                    document.getElementById("<%= hfClmHdrID.ClientID%>").value = sender.get_masterTableView().get_selectedItems()[0].getDataKeyValue("clm_hdr_id");
                    document.getElementById("<%=hfProviderPtyID.ClientID %>").value = sender.get_masterTableView().get_selectedItems()[0].getDataKeyValue("provider_pty_id");
                }
            }

            function rgPayWithCC_OnCommand(sender, args) {
                args.set_cancel(true);
                if (args.get_commandName() == "Sort" || args.get_commandName() == "Filter") {
                    BindPaywithCC();
                }
                else {
                    BindPaywithCCEmptyGrid();
                }
            }

            function BindPaywithCC() {
                currentUpdatedControl = "<%= tblPayWithCC.ClientID %>";
                $find("<%= ralpPayWithCC.ClientID %>").show(currentUpdatedControl);
                PageMethods.GetPaywithCredit($find("<%= rgPayWithCC.ClientID %>").get_masterTableView().get_sortExpressions().toString(), $find("<%= rgPayWithCC.ClientID %>").get_masterTableView().get_filterExpressions().toList(), GetPaywithCreditSuccess, GetPaywithCreditFailure);
            }

            function BindPaywithCCEmptyGrid() {
                var rgPayWithCC = $find("<%= rgPayWithCC.ClientID%>").get_masterTableView();
                rgPayWithCC.set_virtualItemCount(0);
                rgPayWithCC.set_dataSource(new Array());
                rgPayWithCC.dataBind();
                rgPayWithCC_OnGridCreated($find("<%= rgPayWithCC.ClientID %>"), '');
            }

            function GetPaywithCreditSuccess(PaywithCreditCardList) {
                PayWithCreditCardRecords = PaywithCreditCardList;
                var rgPayWithCC = $find("<%= rgPayWithCC.ClientID %>").get_masterTableView();
                if (PaywithCreditCardList.length > 0) {
                    if (PaywithCreditCardList[0].ErrMsg == "SUCCESS") {
                        rgPayWithCC.set_virtualItemCount(PaywithCreditCardList[0].RowCount);
                        rgPayWithCC.set_dataSource(PaywithCreditCardList);
                        rgPayWithCC.dataBind();
                        rgPayWithCC_OnGridCreated($find("<%= rgPayWithCC.ClientID %>"), '');
                        if (rgPayWithCC.get_selectedItems().length == 0)
                            rgPayWithCC.selectItem(rgPayWithCC.get_dataItems()[0].get_element());
                    }
                    else {
                        alert(PaywithCreditCardList[0].ErrMsg);
                    }
                }
                else {
                    //Default value for amt to Pay
                    $find("<%=rntbAmtToPay.ClientID %>").set_value("0.00");
                    document.getElementById("<%=hfProviderPtyID.ClientID %>").value = "";
                    document.getElementById("<%=hfContactPhone.ClientID %>").value = "";
                    document.getElementById("<%=hfCcClmPayId.ClientID %>").value = "";
                    $find("<%=rntbTotal.ClientID %>").set_value("");
                    //assign value to fields=Claim Info
                    $find("<%=rtbClaimRef.ClientID %>").set_value("");
                    $find("<%=rtbPatientACNum.ClientID %>").set_value("");
                    $find("<%=rtbDOSFrom.ClientID %>").set_value("");
                    $find("<%=rtbDOSTo.ClientID %>").set_value("");
                    $find("<%=rtbPatientSSN1.ClientID %>").set_value("");
                    $find("<%=rtbPatientSSN2.ClientID %>").set_value("");
                    $find("<%=rtbPatientSSN3.ClientID %>").set_value("");
                    $find("<%=rtbDOB.ClientID %>").set_value("");
                    $find("<%=rtbInsuredSSN1.ClientID %>").set_value("");
                    $find("<%=rtbInsuredSSN2.ClientID %>").set_value("");
                    $find("<%=rtbInsuredSSN3.ClientID %>").set_value("");
                    $find("<%=rtbInsuredDOB.ClientID %>").set_value("");
                    $find("<%=rtbInsuredMemberID.ClientID %>").set_value("");                   
                    $find("<%=rtbEmployer.ClientID %>").set_value("");
                    $find("<%=rtbEmployer2.ClientID %>").set_value("");
                    //Credit card info
                    $find("<%=rtbType.ClientID %>").set_value("");
                    $find("<%=rtbZip.ClientID %>").set_value("");
                    $find("<%=rtbNumber.ClientID %>").set_value("");
                    $find("<%=rdpExpDate.ClientID %>").get_dateInput().set_value("");
                    $find("<%=rtbSec.ClientID %>").set_value("");
                    $find("<%=rtbName.ClientID %>").set_value("");
                    //payment info
                    $find("<%=rtbPhone.ClientID %>").set_value("");
                    $find("<%=rtbContact.ClientID %>").set_value("");
                    $find("<%=rtbAuth.ClientID %>").set_value("");
                    $find("<%=rtbEmail.ClientID %>").set_value("");
                    $find("<%=rtbFax.ClientID %>").set_value("");
                    $find("<%=rtbMemo.ClientID %>").set_value("");
                    BindPaywithCCEmptyGrid();
                    $find("<%= ralpPayWithCC.ClientID %>").hide(currentUpdatedControl);
                    currentUpdatedControl = "";
                }
                $find("<%= ralpPayWithCC.ClientID %>").hide(currentUpdatedControl);
            }

            function GetPaywithCreditFailure(result) {
                alert(result.get_message());
            }

            function rgPayWithCC_OnRowSelected(sender, args) {
                var rgPayWithCCRowIndex = args.get_itemIndexHierarchical();
                document.getElementById("<%=hfCcClmPayId.ClientID %>").value = $find("rgPayWithCC").get_masterTableView().get_selectedItems()[0].getDataKeyValue("cc_clm_pay_id");
                $find("<%=rntbTotal.ClientID %>").set_value(PayWithCreditCardRecords[rgPayWithCCRowIndex].sum_amount_paid);
                //assign value to fields=Claim Info
                $find("<%=rtbClaimRef.ClientID %>").set_value(PayWithCreditCardRecords[rgPayWithCCRowIndex].claim_ref);
                $find("<%=rtbPatientACNum.ClientID %>").set_value(PayWithCreditCardRecords[rgPayWithCCRowIndex].patient_ac_num);
                $find("<%=rtbDOSFrom.ClientID %>").set_value(PayWithCreditCardRecords[rgPayWithCCRowIndex].dos_from);
                $find("<%=rtbDOSTo.ClientID %>").set_value(PayWithCreditCardRecords[rgPayWithCCRowIndex].dos_from);
                $find("<%=rtbPatientSSN1.ClientID %>").set_value(PayWithCreditCardRecords[rgPayWithCCRowIndex].fid_ssn);
                $find("<%=rtbPatientSSN2.ClientID %>").set_value(PayWithCreditCardRecords[rgPayWithCCRowIndex].firstName);
                $find("<%=rtbPatientSSN3.ClientID %>").set_value(PayWithCreditCardRecords[rgPayWithCCRowIndex].ptyName);
                $find("<%=rtbDOB.ClientID %>").set_value(PayWithCreditCardRecords[rgPayWithCCRowIndex].birth_date);
                $find("<%=rtbInsuredSSN1.ClientID %>").set_value(PayWithCreditCardRecords[rgPayWithCCRowIndex].insuredFidSSN);
                $find("<%=rtbInsuredSSN2.ClientID %>").set_value(PayWithCreditCardRecords[rgPayWithCCRowIndex].insuredFirstName);
                $find("<%=rtbInsuredSSN3.ClientID %>").set_value(PayWithCreditCardRecords[rgPayWithCCRowIndex].insuredName);
                $find("<%=rtbInsuredMemberID.ClientID %>").set_value(PayWithCreditCardRecords[rgPayWithCCRowIndex].insuredMemberId);
                $find("<%=rtbInsuredDOB.ClientID %>").set_value(PayWithCreditCardRecords[rgPayWithCCRowIndex].insuredBirthDate);
                $find("<%=rtbEmployer.ClientID %>").set_value(PayWithCreditCardRecords[rgPayWithCCRowIndex].grp_num);
                $find("<%=rtbEmployer2.ClientID %>").set_value(PayWithCreditCardRecords[rgPayWithCCRowIndex].grpName);
                //Credit card info
                $find("<%=rtbType.ClientID %>").set_value(PayWithCreditCardRecords[rgPayWithCCRowIndex].cc_type);
                $find("<%=rtbZip.ClientID %>").set_value(PayWithCreditCardRecords[rgPayWithCCRowIndex].cc_zip);
                $find("<%=rtbNumber.ClientID %>").set_value(PayWithCreditCardRecords[rgPayWithCCRowIndex].cc_number);
                $find("<%=rdpExpDate.ClientID %>").get_dateInput().set_value(PayWithCreditCardRecords[rgPayWithCCRowIndex].cc_expiry_date);
                $find("<%=rtbSec.ClientID %>").set_value(PayWithCreditCardRecords[rgPayWithCCRowIndex].cc_security_code);
                $find("<%=rtbName.ClientID %>").set_value(PayWithCreditCardRecords[rgPayWithCCRowIndex].cc_name_on_card);
                //payment info
                $find("<%=rntbAmtToPay.ClientID %>").set_value(PayWithCreditCardRecords[rgPayWithCCRowIndex].amountPaid);
                $find("<%=rtbPhone.ClientID %>").set_value(PayWithCreditCardRecords[rgPayWithCCRowIndex].contact_phone);
                $find("<%=rtbContact.ClientID %>").set_value(PayWithCreditCardRecords[rgPayWithCCRowIndex].contact_person);
                $find("<%=rtbAuth.ClientID %>").set_value(PayWithCreditCardRecords[rgPayWithCCRowIndex].authorization_code);
                $find("<%=rtbEmail.ClientID %>").set_value(PayWithCreditCardRecords[rgPayWithCCRowIndex].contact_email);
                $find("<%=rtbFax.ClientID %>").set_value(PayWithCreditCardRecords[rgPayWithCCRowIndex].contact_fax);
                $find("<%=rtbMemo.ClientID %>").set_value(PayWithCreditCardRecords[rgPayWithCCRowIndex].memo);
            }

            function rbPaymentInfoSave_OnClientClicked(sender, args) {
                if (document.getElementById("<%=hfCcClmPayId.ClientID %>").value != "") {
                    PageMethods.PayWithCCSave(document.getElementById("<%=hfCcClmPayId.ClientID %>").value, $find("<%=rtbPhone.clientID %>").get_value(), $find("<%=rtbContact.clientID %>").get_value(), $find("<%=rtbAuth.ClientID %>").get_value(), $find("<%=rtbEmail.ClientID %>").get_value(), $find("<%=rtbFax.ClientID %>").get_value(), $find("<%=rtbMemo.ClientID %>").get_value(), PayWithCCSaveSuccess, PayWithCCSaveFailure);
                }
            }

            function PayWithCCSaveSuccess(result) {
                if (result.split("|")[0] == "SUCCESS") {
                    BindPaywithCC();
                }
                else {
                    alert(result.split("|")[0]);
                }
            }

            function PayWithCCSaveFailure(result) {
                alert(result.get_message());
            }
            function rbPaymentInfoCancel_OnClientClicked(sender, args) {
                BindPaywithCC();
            }
            function rbtnRefresh_OnClientClicking(sender, args) {
                BindPaywithCC();
            }

            function imgPaywithCCRefresh_OnClientClick(sender) {
                BindPaywithCC();
                return false;
            }

            function lnkShowFilter_OnClientClick(sender) {
                if (sender.innerHTML == "Show Filter") {
                    $find("<%= rgPayWithCC.ClientID %>").get_masterTableView().showFilterItem();
                    sender.innerHTML = "Hide Filter";
                    lnkDestFilter = "N"
                    $telerik.findElement($find("<%= rgPayWithCC.ClientID %>").get_element(), "lnkClearFilter").style.display = "";
                }
                else {
                    $find("<%= rgPayWithCC.ClientID %>").get_masterTableView().hideFilterItem();
                    sender.innerHTML = "Show Filter";
                    lnkDestFilter = "N"
                    $telerik.findElement($find("<%= rgPayWithCC.ClientID %>").get_element(), "lnkClearFilter").style.display = "none";
                    ClearPaywithCCFilter();
                }
                return false;
            }

            function lnkClearFilter_OnClientClick(sender, args) {
                ClearPaywithCCFilter();
                return false;
            }
            function ClearPaywithCCFilter() {
                var rgPayWithCC = $find("<%= rgPayWithCC.ClientID %>");
                var filterRow = $telerik.$(rgPayWithCC.get_element()).find(".rgFilterRow");
                var providerName = $telerik.findElement(filterRow[0], "providerName");
                var providerFirstName = $telerik.findElement(filterRow[0], "providerFirstName");
                var amountPaid = $telerik.findElement(filterRow[0], "amountPaid");
                var AgingDays = $telerik.findElement(filterRow[0], "AgingDays");
                var address_1 = $telerik.findElement(filterRow[0], "address_1");
                var address_2 = $telerik.findElement(filterRow[0], "address_2");
                var city = $telerik.findElement(filterRow[0], "city");
                var zip = $telerik.findElement(filterRow[0], "zip");
                var state = $telerik.findElement(filterRow[0], "state");
                var username = $telerik.findElement(filterRow[0], "username");
                var status = $telerik.findElement(filterRow[0], "status");

                rgPayWithCC.get_masterTableView().get_filterExpressions().clear();

                if (providerName.value != "" || providerFirstName.value != "" || amountPaid.value != "" || AgingDays.value != "" || address_1.value != "" || address_2.value != "" || city.value != "" || zip.value != "" || state.value != "" || username.value != "" || status.value != "") {
                    BindPaywithCC();
                }

                providerName.value = "";
                providerFirstName.value = "";
                amountPaid.value = "";
                AgingDays.value = "";
                address_1.value = "";
                address_2.value = "";
                city.value = "";
                zip.value = "";
                state.value = "";
                username.value = "";
                status.value = "";
                return false;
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
    <table width="100%" runat="server" id="tblPayWithCC" style="table-layout: fixed">
        <tr>
            <td colspan="9">
                <telerik:RadGrid ID="rgPayWithCC" runat="server" Width="100%" AllowSorting="True"
                    EnableViewState="false" AllowFilteringByColumn="true" AutoGenerateColumns="False"
                    GroupPanelPosition="Top" ResolvedRenderMode="Classic">
                    <ValidationSettings ValidationGroup="vgPaywithCreditCard" />
                    <GroupingSettings CaseSensitive="false" />
                    <ClientSettings EnablePostBackOnRowClick="false" Scrolling-AllowScroll="true" Scrolling-UseStaticHeaders="true">
                        <ClientEvents OnGridCreated="rgPayWithCC_OnGridCreated" OnCommand="rgPayWithCC_OnCommand"
                            OnRowSelected="rgPayWithCC_OnRowSelected" OnRowClick="rgPayWithCC_OnRowClick" />
                        <Selecting AllowRowSelect="True" />
                        <Scrolling FrozenColumnsCount="2" />
                    </ClientSettings>
                    <MasterTableView AutoGenerateColumns="false" EditMode="InPlace" AllowMultiColumnSorting="true"
                        DataKeyNames="provider_pty_id,cc_clm_pay_id" ClientDataKeyNames="status,contact_phone,contact_person,authorization_code,ConfirmPayment,name,first_name,cc_clm_pay_id, clm_hdr_id,provider_pty_id,providerName,providerFirstName,amountPaid,AgingDays,address_1,address_2,city,zip,state,username"
                        CommandItemDisplay="Top">
                        <CommandItemTemplate>
                            <table id="tblAdrCmItmTmplte" runat="server" width="100%">
                                <tr>
                                    <td style="white-space: nowrap; width: 60%;">
                                        <asp:Label ID="lblPaywithCreditCard" runat="server" Text="Pay with Credit Card" SkinID="NoBold"></asp:Label>
                                    </td>
                                    <td align="right" style="width: 4.5%; white-space: nowrap;">
                                        <asp:LinkButton ID="lnkClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                            OnClientClick="return lnkClearFilter_OnClientClick(this);">
                                        </asp:LinkButton>
                                    </td>
                                    <td align="right" style="width: 3.8%; white-space: nowrap;">
                                        <asp:LinkButton ID="lnkShowFilter" runat="server" Text="Hide Filter" CommandName="ShowFilter"
                                            OnClientClick="return lnkShowFilter_OnClientClick(this);">
                                        </asp:LinkButton>
                                    </td>
                                    <td align="right" style="white-space: nowrap; width: 1%;">
                                        <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                            OnClientClick="return imgPaywithCCRefresh_OnClientClick (this);" Width="18px"
                                            Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                    </td>
                                </tr>
                            </table>
                        </CommandItemTemplate>
                        <Columns>
                            <telerik:GridBoundColumn DataField="providerName" FilterControlAltText="Filter providerName  column"
                                HeaderText="Provider" SortExpression="providerName" UniqueName="providerName"
                                FilterControlWidth="75%" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith"
                                Display="true">
                                <HeaderStyle Width="250px" Font-Bold="true" HorizontalAlign="Center" Wrap="False" />
                                <ItemStyle Width="250px" HorizontalAlign="Left" VerticalAlign="top" Wrap="False" />
                            </telerik:GridBoundColumn>
                            <telerik:GridBoundColumn DataField="providerFirstName" FilterControlAltText="Filter providerFirstName  column"
                                HeaderText="First Name" SortExpression="providerFirstName" UniqueName="providerFirstName"
                                FilterControlWidth="75%" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                <HeaderStyle Width="200px" Font-Bold="true" HorizontalAlign="Center" Wrap="False" />
                                <ItemStyle Width="200px" HorizontalAlign="Left" VerticalAlign="top" Wrap="False" />
                                <FooterStyle HorizontalAlign="Right" Font-Bold="true" />
                            </telerik:GridBoundColumn>
                            <telerik:GridBoundColumn DataField="amountPaid" FilterControlAltText="Filter amountPaid column"
                                AllowFiltering="true" CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true"
                                FilterControlWidth="75%" HeaderText="Pay Amount" SortExpression="amountPaid"
                                UniqueName="amountPaid" DataFormatString="{0:n2}">
                                <HeaderStyle Width="150px" Font-Bold="true" HorizontalAlign="Center" />
                                <ItemStyle Width="150px" HorizontalAlign="Right" VerticalAlign="top" />
                            </telerik:GridBoundColumn>
                            <telerik:GridBoundColumn DataField="AgingDays" FilterControlAltText="Filter AgingDays  column"
                                HeaderText="Aging" SortExpression="AgingDays" UniqueName="AgingDays" AutoPostBackOnFilter="true"
                                CurrentFilterFunction="EqualTo" FilterControlWidth="75%">
                                <HeaderStyle Width="100px" Font-Bold="true" HorizontalAlign="Center" Wrap="False" />
                                <ItemStyle Width="100px" HorizontalAlign="Left" VerticalAlign="top" Wrap="False" />
                            </telerik:GridBoundColumn>
                            <telerik:GridBoundColumn DataField="address_1" FilterControlAltText="Filter address_1  column"
                                HeaderText="Address" SortExpression="address_1" UniqueName="address_1" AutoPostBackOnFilter="true"
                                CurrentFilterFunction="StartsWith" FilterControlWidth="75%">
                                <HeaderStyle Width="210px" Font-Bold="true" HorizontalAlign="Center" Wrap="False" />
                                <ItemStyle Width="210px" HorizontalAlign="Left" VerticalAlign="top" Wrap="False" />
                            </telerik:GridBoundColumn>
                            <telerik:GridBoundColumn DataField="address_2" FilterControlAltText="Filter address_2  column"
                                HeaderText="Address2" SortExpression="address_2" UniqueName="address_2" AutoPostBackOnFilter="true"
                                CurrentFilterFunction="StartsWith" FilterControlWidth="75%">
                                <HeaderStyle Width="210px" Font-Bold="true" HorizontalAlign="Center" Wrap="False" />
                                <ItemStyle Width="210px" HorizontalAlign="Left" VerticalAlign="top" Wrap="False" />
                            </telerik:GridBoundColumn>
                            <telerik:GridBoundColumn DataField="city" FilterControlAltText="Filter city  column"
                                HeaderText="City" SortExpression="city" UniqueName="city" AutoPostBackOnFilter="true"
                                CurrentFilterFunction="StartsWith" FilterControlWidth="75%">
                                <HeaderStyle Width="150px" Font-Bold="true" HorizontalAlign="Center" Wrap="False" />
                                <ItemStyle Width="150px" HorizontalAlign="Left" VerticalAlign="top" Wrap="False" />
                            </telerik:GridBoundColumn>
                            <telerik:GridBoundColumn DataField="zip" FilterControlAltText="Filter zip  column"
                                HeaderText="Zip" SortExpression="zip" UniqueName="zip" AutoPostBackOnFilter="true"
                                CurrentFilterFunction="StartsWith" FilterControlWidth="75%">
                                <HeaderStyle Width="150px" Font-Bold="true" HorizontalAlign="Center" Wrap="False" />
                                <ItemStyle Width="150px" HorizontalAlign="Left" VerticalAlign="top" Wrap="False" />
                            </telerik:GridBoundColumn>
                            <telerik:GridBoundColumn DataField="state" FilterControlAltText="Filter state  column"
                                HeaderText="State" SortExpression="state" UniqueName="state" AutoPostBackOnFilter="true"
                                CurrentFilterFunction="StartsWith" FilterControlWidth="75%">
                                <HeaderStyle Width="150px" Font-Bold="true" HorizontalAlign="Center" Wrap="False" />
                                <ItemStyle Width="150px" HorizontalAlign="Left" VerticalAlign="top" Wrap="False" />
                            </telerik:GridBoundColumn>
                            <telerik:GridBoundColumn DataField="username" FilterControlAltText="Filter username  column"
                                HeaderText="Assigned to" SortExpression="username" UniqueName="username" AutoPostBackOnFilter="true"
                                CurrentFilterFunction="StartsWith" FilterControlWidth="75%">
                                <HeaderStyle Width="100px" Font-Bold="true" HorizontalAlign="Center" Wrap="False" />
                                <ItemStyle Width="100px" HorizontalAlign="Left" VerticalAlign="top" Wrap="False" />
                            </telerik:GridBoundColumn>
                            <telerik:GridBoundColumn DataField="status" FilterControlAltText="Filter status  column"
                                HeaderText="Status" SortExpression="status" UniqueName="status" AutoPostBackOnFilter="true"
                                CurrentFilterFunction="StartsWith" FilterControlWidth="75%">
                                <HeaderStyle Width="120px" Font-Bold="true" HorizontalAlign="Center" Wrap="False" />
                                <ItemStyle Width="120px" HorizontalAlign="Left" VerticalAlign="top" Wrap="False" />
                            </telerik:GridBoundColumn>
                        </Columns>
                    </MasterTableView>
                </telerik:RadGrid>
            </td>
        </tr>
        <tr>
            <td>
                <asp:Button ID="btnDenyPayment" runat="server" Style="display: none" />
                <asp:HiddenField ID="hfProviderPtyID" runat="server" />
                <asp:HiddenField ID="hfContactPhone" runat="server" />
                <asp:HiddenField ID="hfCcClmPayId" runat="server" />
                <asp:HiddenField ID="hfClmHdrID" runat="server" />
                <asp:Button ID="btnMakePayment" runat="server" Style="display: none" />
                <asp:Button ID="btnImage" runat="server" Style="display: none" />
                <asp:Button ID="btnRelease" runat="server" Style="display: none" />
            </td>
        </tr>
        <tr>
            <td colspan="7">
                <table style="table-layout: fixed">
                    <tr>
                        <td style="width: 60px">
                            <asp:Label ID="lblTotal" runat="server" Text="Total"></asp:Label>
                        </td>
                        <td style="width: 170px">
                            <telerik:RadNumericTextBox ID="rntbTotal" runat="server" Width="130px" ClientEvents-OnKeyPress="RestrictEnterKey"
                                EnabledStyle-HorizontalAlign="Right" ReadOnly="true" onkeydown="PreventBackSpaceTemp(this, event);">
                            </telerik:RadNumericTextBox>
                        </td>
                        <td style="width: 100px" align="left">
                            <telerik:RadButton ID="rbtnRefresh" Text="Refresh" runat="server" OnClientClicking="rbtnRefresh_OnClientClicking"
                                Width="80px">
                            </telerik:RadButton>
                        </td>
                        <td style="width: 100px" align="left">
                            <telerik:RadButton ID="rbtnDeny" Text="Deny" runat="server" AutoPostBack="false"
                                Width="80px" OnClientClicking="rbtnDeny_OnClientClicking">
                            </telerik:RadButton>
                        </td>
                        <td style="width: 100px" align="left">
                            <telerik:RadButton ID="rbtnView" Text="View" runat="server" OnClientClicking="rbtnView_OnClientClicking"
                                Width="80px">
                            </telerik:RadButton>
                        </td>
                        <td style="width: 100px" align="left">
                            <telerik:RadButton ID="rbtnImage" Text="Image" runat="server" AutoPostBack="false"
                                Width="80px" OnClientClicking="rbtnImage_OnClientClicking">
                            </telerik:RadButton>
                        </td>
                        <td style="width: 100px" align="left">
                            <telerik:RadButton ID="rbtnEOB" Text="EOB" runat="server" OnClientClicking="rbtnEOB_OnClientClicking"
                                AutoPostBack="false" Width="80px">
                            </telerik:RadButton>
                        </td>
                        <td style="width: 100px" align="left">
                            <telerik:RadButton ID="rbtnPay" Text="Pay" runat="server" AutoPostBack="false" OnClientClicking="rbtnPay_OnClientClicking"
                                Width="80px">
                            </telerik:RadButton>
                        </td>
                        <td style="width: 100px" align="left">
                            <telerik:RadButton ID="rbtnRelease" Text="Release" AutoPostBack="false" runat="server"
                                Width="80px" OnClientClicking="rbtnRelease_OnClientClicking">
                            </telerik:RadButton>
                        </td>
                    </tr>
                </table>
            </td>
        </tr>
        <tr>
            <td colspan="8">
                <table>
                    <tr>
                        <td>
                            <fieldset>
                                <legend>
                                    <asp:Label ID="lblClaimInfo" Text="Claim Info" runat="server"></asp:Label>
                                </legend>
                                <table>
                                    <tr>
                                        <td valign="top">
                                            <asp:Label ID="lblClaimRef" Text="Claim Ref" runat="server"></asp:Label>
                                        </td>
                                        <td valign="top">
                                            <telerik:RadTextBox ID="rtbClaimRef" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                ReadOnly="true" onkeydown="PreventBackSpaceTemp(this, event);">
                                            </telerik:RadTextBox>
                                        </td>
                                        <td align="right" valign="top">
                                            <asp:Label ID="lblPatientACNum" Text="Patient A/C Num" runat="server"></asp:Label>
                                        </td>
                                        <td style="width: 120px" valign="top">
                                            <telerik:RadTextBox ID="rtbPatientACNum" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                ReadOnly="true" onkeydown="PreventBackSpaceTemp(this, event);">
                                            </telerik:RadTextBox>
                                        </td>
                                        <td valign="top">
                                            <asp:Label ID="lblDOS" Text="DOS" runat="server"></asp:Label>
                                        </td>
                                        <td valign="top">
                                            <telerik:RadTextBox ID="rtbDOSFrom" runat="server" Width="100px" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                ReadOnly="true" onkeydown="PreventBackSpaceTemp(this, event);">
                                            </telerik:RadTextBox>
                                        </td>
                                        <td valign="top">
                                            <telerik:RadTextBox ID="rtbDOSTo" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                Width="100px" ReadOnly="true" onkeydown="PreventBackSpaceTemp(this, event);">
                                            </telerik:RadTextBox>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td valign="top">
                                            <asp:Label ID="lblPatientSSN" Text="Patient SSN" runat="server"></asp:Label>
                                        </td>
                                        <td valign="top">
                                            <telerik:RadTextBox ID="rtbPatientSSN1" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                ReadOnly="true" onkeydown="PreventBackSpaceTemp(this, event);">
                                            </telerik:RadTextBox>
                                        </td>
                                        <td valign="top">
                                            <telerik:RadTextBox ID="rtbPatientSSN2" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                ReadOnly="true" onkeydown="PreventBackSpaceTemp(this, event);">
                                            </telerik:RadTextBox>
                                        </td>
                                        <td valign="top">
                                            <telerik:RadTextBox ID="rtbPatientSSN3" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                ReadOnly="true" onkeydown="PreventBackSpaceTemp(this, event);">
                                            </telerik:RadTextBox>
                                        </td>
                                        <td valign="top">
                                            <asp:Label ID="lblDOB" runat="server" Text="DOB"></asp:Label>
                                        </td>
                                        <td valign="top">
                                            <telerik:RadTextBox ID="rtbDOB" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                Width="100px" ReadOnly="true" onkeydown="PreventBackSpaceTemp(this, event);">
                                            </telerik:RadTextBox>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td valign="top">
                                            <asp:Label ID="lblInsuredSSN" Text="Insured SSN" runat="server"></asp:Label>
                                        </td>
                                        <td valign="top">
                                            <telerik:RadTextBox ID="rtbInsuredSSN1" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                ReadOnly="true" onkeydown="PreventBackSpaceTemp(this, event);">
                                            </telerik:RadTextBox>
                                        </td>
                                        <td valign="top">
                                            <telerik:RadTextBox ID="rtbInsuredSSN2" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                ReadOnly="true" onkeydown="PreventBackSpaceTemp(this, event);">
                                            </telerik:RadTextBox>
                                        </td>
                                        <td valign="top">
                                            <telerik:RadTextBox ID="rtbInsuredSSN3" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                ReadOnly="true" onkeydown="PreventBackSpaceTemp(this, event);">
                                            </telerik:RadTextBox>
                                        </td>
                                        <td valign="top">
                                            <asp:Label ID="lblInsuredDOB" runat="server" Text="DOB"></asp:Label>
                                        </td>
                                        <td valign="top">
                                            <telerik:RadTextBox ID="rtbInsuredDOB" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                Width="100px" ReadOnly="true" onkeydown="PreventBackSpaceTemp(this, event);">
                                            </telerik:RadTextBox>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td valign="top">
                                            <asp:Label ID="lblEmployer" runat="server" Text="Employer"></asp:Label>
                                        </td>
                                        <td valign="top">
                                            <telerik:RadTextBox ID="rtbEmployer" runat="server" ReadOnly="true" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                onkeydown="PreventBackSpaceTemp(this, event);">
                                            </telerik:RadTextBox>
                                        </td>
                                        <td valign="top">
                                            <telerik:RadTextBox ID="rtbEmployer2" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                ReadOnly="true" onkeydown="PreventBackSpaceTemp(this, event);">
                                            </telerik:RadTextBox>
                                        </td>
                                        <td valign="top" colspan="2" align="right">
                                            <asp:Label ID="lblInsuredMemberID" Text="Insured Member ID" runat="server"></asp:Label>
                                        </td>
                                        <td valign="top" colspan="4">
                                            <telerik:RadTextBox ID="rtbInsuredMemberID" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey" Width="100px"
                                                ReadOnly="true" onkeydown="PreventBackSpaceTemp(this, event);">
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
            <td colspan="7">
                <table>
                    <tr>
                        <td>
                            <fieldset>
                                <legend>
                                    <asp:Label ID="lblCreditCardInfo" Text="Credit Card Info" runat="server"></asp:Label>
                                </legend>
                                <table>
                                    <tr>
                                        <td style="width: 50px" valign="top">
                                            <asp:Label ID="lblType" runat="server" Text="Type"></asp:Label>
                                        </td>
                                        <td style="width: 120px" valign="top">
                                            <telerik:RadTextBox ID="rtbType" runat="server" Width="100px" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                ReadOnly="true" onkeydown="PreventBackSpaceTemp(this, event);">
                                            </telerik:RadTextBox>
                                        </td>
                                        <td style="width: 60px" valign="top">
                                            <asp:Label ID="lblNumber" runat="server" Text="Number"></asp:Label>
                                        </td>
                                        <td style="width: 120px" valign="top">
                                            <telerik:RadTextBox ID="rtbNumber" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                ReadOnly="true" onkeydown="PreventBackSpaceTemp(this, event);">
                                            </telerik:RadTextBox>
                                        </td>
                                        <td style="width: 60px" valign="top">
                                            <asp:Label ID="lblExpDate" runat="server" Text="Exp Date"></asp:Label>
                                        </td>
                                        <td style="width: 120px" valign="top">
                                            <telerik:RadDatePicker ID="rdpExpDate" runat="server" Width="100px" onkeydown="PreventBackSpaceTemp(this, event);"
                                                MaxDate="01-01-3000" MinDate="01-01-1800">
                                                <DateInput ID="dirdpTo" runat="server" DateFormat="MM-dd-yyyy" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                </DateInput>
                                            </telerik:RadDatePicker>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td style="width: 60px" valign="top">
                                            <asp:Label ID="lblName" runat="server" Text="Name"></asp:Label>
                                        </td>
                                        <td valign="top">
                                            <telerik:RadTextBox ID="rtbName" runat="server" Width="250px" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                ReadOnly="true" onkeydown="PreventBackSpaceTemp(this, event);">
                                            </telerik:RadTextBox>
                                        </td>
                                        <td style="width: 30px" valign="top">
                                            <asp:Label ID="lblSec" runat="server" Text="Sec"></asp:Label>
                                        </td>
                                        <td style="width: 60px" valign="top">
                                            <telerik:RadTextBox ID="rtbSec" runat="server" Width="50px" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                ReadOnly="true" onkeydown="PreventBackSpaceTemp(this, event);">
                                            </telerik:RadTextBox>
                                        </td>
                                        <td style="width: 30px" valign="top">
                                            <asp:Label ID="lblZip" runat="server" Text="Zip"></asp:Label>
                                        </td>
                                        <td style="width: 60px" valign="top">
                                            <telerik:RadTextBox ID="rtbZip" runat="server" Width="50px" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                ReadOnly="true" onkeydown="PreventBackSpaceTemp(this, event);">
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
            <td colspan="6">
                <table>
                    <tr>
                        <td valign="top">
                            <fieldset>
                                <legend>
                                    <asp:Label ID="lblPaymentInfo" Text="Payment Info" runat="server"></asp:Label>
                                </legend>
                                <table>
                                    <tr>
                                        <td style="width: 60px" valign="top">
                                            <asp:Label ID="lblPhone" runat="server" Text="Phone"></asp:Label>
                                        </td>
                                        <td style="width: 130px" valign="top">
                                            <telerik:RadTextBox ID="rtbPhone" runat="server" Width="120px" TabIndex="1" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                MaxLength="60" onkeydown="PreventBackSpaceTemp(this, event);">
                                            </telerik:RadTextBox>
                                        </td>
                                        <td valign="top">
                                            <asp:Label ID="lblContact" runat="server" Text="Contact"></asp:Label>
                                        </td>
                                        <td valign="top">
                                            <telerik:RadTextBox ID="rtbContact" runat="server" Width="150px" TabIndex="2" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                MaxLength="60" onkeydown="PreventBackSpaceTemp(this, event);">
                                            </telerik:RadTextBox>
                                        </td>
                                        <td valign="top">
                                            <asp:Label ID="lblAmtToPay" runat="server" Text="Amt to pay"></asp:Label>
                                        </td>
                                        <td valign="top">
                                            <telerik:RadNumericTextBox ID="rntbAmtToPay" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                EnabledStyle-HorizontalAlign="Right" Width="120px" ReadOnly="true" onkeydown="PreventBackSpaceTemp(this, event);">
                                            </telerik:RadNumericTextBox>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td style="width: 60px" valign="top">
                                            <asp:Label ID="lblAuth" runat="server" Text="Auth"></asp:Label>
                                        </td>
                                        <td style="width: 160px" valign="top">
                                            <telerik:RadTextBox ID="rtbAuth" runat="server" Width="150px" TabIndex="3" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                MaxLength="60" onkeydown="PreventBackSpaceTemp(this, event);">
                                            </telerik:RadTextBox>
                                        </td>
                                        <td valign="top">
                                            <asp:Label ID="lblEmail" runat="server" Text="Email"></asp:Label>
                                        </td>
                                        <td valign="top">
                                            <telerik:RadTextBox ID="rtbEmail" runat="server" Width="180px" TabIndex="4" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                MaxLength="60" onkeydown="PreventBackSpaceTemp(this, event);" Style="text-transform: uppercase">
                                            </telerik:RadTextBox>
                                        </td>
                                        <td valign="top">
                                            <asp:Label ID="lblFax" runat="server" Text="Fax"></asp:Label>
                                        </td>
                                        <td valign="top">
                                            <telerik:RadTextBox ID="rtbFax" runat="server" Width="100px" TabIndex="5" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                MaxLength="60" onkeydown="PreventBackSpaceTemp(this, event);" Style="text-transform: uppercase">
                                            </telerik:RadTextBox>
                                        </td>
                                    </tr>
                                </table>
                                <table>
                                    <tr>
                                        <td style="width: 60px" valign="top">
                                            <asp:Label ID="lblMemo" runat="server" Text="Memo"></asp:Label>
                                        </td>
                                        <td valign="top">
                                            <telerik:RadTextBox ID="rtbMemo" runat="server" TextMode="MultiLine" Width="600px"
                                                TabIndex="6" MaxLength="500" onkeydown="PreventBackSpaceTemp(this, event);">
                                            </telerik:RadTextBox>
                                        </td>
                                    </tr>
                                </table>
                                <table width="95%">
                                    <tr>
                                        <td align="right">
                                            <telerik:RadButton ID="rbPaymentInfoSave" runat="server" Text="Update" AutoPostBack="false"
                                                Width="80px" TabIndex="7" OnClientClicked="rbPaymentInfoSave_OnClientClicked"
                                                CausesValidation="true">
                                            </telerik:RadButton>
                                        </td>
                                        <td>
                                            <telerik:RadButton ID="rbPaymentInfoCancel" runat="server" Text="Cancel" OnClientClicked="rbPaymentInfoCancel_OnClientClicked"
                                                TabIndex="8" AutoPostBack="false" CausesValidation="false" Width="80px">
                                            </telerik:RadButton>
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
    <asp:HiddenField ID="hfFileName" runat="server" />
    <asp:HiddenField ID="hfDefaultToTrdx" runat="server" />
    <asp:Button ID="btnViewAttach" runat="server" Style="display: none" />
    </form>
</body>
</html>
