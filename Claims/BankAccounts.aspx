<%@ Page Language="VB" AutoEventWireup="false" CodeFile="BankAccounts.aspx.vb" Inherits="Claims_BankAccounts" %>

<%@ Register Src="~/Tools/ucFindBnkAccnts.ascx" TagName="ucFindBnkAccnts" TagPrefix="UC" %>
<%@ Register Src="~/Tools/ucAddress.ascx" TagName="ucAddress" TagPrefix="UC" %>
<%@ Register Src="~/Tools/ucClientAttachments.ascx" TagName="ucClientAttachments" TagPrefix="UC" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="fmBnkAccnts" runat="server">
        <div>
            <telerik:RadScriptManager ID="rsmBnkAccnts" runat="server" EnablePageMethods="true">
                <Scripts>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js"></asp:ScriptReference>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js"></asp:ScriptReference>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js"></asp:ScriptReference>
                </Scripts>
            </telerik:RadScriptManager>
            <telerik:RadScriptBlock ID="rsbBnkAccnts" runat="server">
                <script language="javascript" type="text/javascript">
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

                    function pageLoad() {
                        var rgACHAgreements = $find("<%= rgACHAgreements.ClientID %>");
                        rgACHAgreements.get_masterTableView().hideFilterItem();
                        $telerik.findElement(rgACHAgreements.get_element(), "lnkACHClearFilter").style.display = "none";
                        if ($find("<%= rtsBnkAccnt.ClientID %>").get_selectedTab().get_value() == "ACHAgreements") {
                            if (document.getElementById("<%= hfBankAccid.ClientID %>").value != "")
                                BindACHAgrGrid();
                            else
                                EmptyACHAgrGrid();
                        }
                    }

                    function imgbtnFind_OnClientClick(sender) {
                        var WhereStr = "";
                        ucSearchBank(WhereStr);
                        return false;
                    }

                    function ucFindBnkAcctsReturn(BnkAccountId, BnkCode, description) {
                        document.getElementById("<%= hfBankAccid.ClientID %>").value = BnkAccountId;
                        document.getElementById("<%= hfBankName.ClientID %>").value = description;
                        document.getElementById("<%= btnBnkAccnt.ClientID %>").click();
                        return false;
                    }

                    function RestrictEnterKey(sender, args) {
                        if (args.get_keyCode() == 13 || args.get_keyCode() == 10) {
                            args.set_cancel(true);
                        }
                    }

                    function OnClientKeyPressing(sender, args) {
                        if (sender.get_highlightedItem() != null) {
                            if (args.get_domEvent().keyCode == "9") {
                                sender.set_value(sender.get_highlightedItem().get_value());
                            }
                        }
                    }

                    function rbDelete_OnClientClicking(sender, args) {
                        if (!confirm("Are you sure you want to delete this Bank Account Details?")) {
                            args.set_cancel(true);
                        }
                    }

                    //ACHAgreement

                    function rgACHAgreements_OnGridCreated(sender, args) {
                        var browserWinHeight = document.body.clientHeight;
                        if (typeof (window.innerWidth) == 'number' && window.navigator.appName.indexOf("Microsoft") == -1) {
                            browserWinHeight = window.innerHeight;
                        } else if (document.documentElement && (document.documentElement.clientWidth || document.documentElement.clientHeight)) {
                            browserWinHeight = document.documentElement.clientHeight;
                        } else if (document.body && (document.body.clientWidth || document.body.clientHeight)) {
                            browserWinHeight = document.body.clientHeight;
                        }
                        var scrollArea = sender.GridDataDiv;
                        var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                        if (((browserWinHeight - 250) / 2) - 40 > dataHeight) {
                            scrollArea.style.height = dataHeight + 18 + "px";
                        }
                        else {
                            scrollArea.style.height = ((browserWinHeight - 250) / 2) - 40 + "px";
                        }
                        if (sender.get_id().indexOf("rgACHAgreements") != -1) {
                            if (window.innerWidth < 1500) {
                                sender.get_element().style.width = 100 + "%";
                            }
                            else {
                                sender.get_element().style.width = "1500px";
                            }
                        }
                    }

                    function rgACHAgreements_OnCommand(sender, args) {
                        args.set_cancel(true);
                        if (args.get_commandName() == "Edit") {
                            sender.get_masterTableView().selectItem(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].get_element());
                            document.getElementById("<%= hfACHAgrID.ClientID%>").value = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("ach_agr_id");
                            $find("<%=rtbBankName.ClientID %>").set_value(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("bank_name"));
                            var rcbAccType = $find("<%=rcbAccType.ClientID %>");
                            rcbAccType.set_text(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("account_type"));
                            rcbAccType.set_value(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("account_type"));
                            $find("<%=rtbRoutingNumber.ClientID %>").set_value(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("routing_number"));
                            $find("<%=rtbAccNumber.ClientID %>").set_value(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("account_number"));
                            $find("<%=rtbTaxID.ClientID %>").set_value(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("tax_id"));
                            $find("<%=rtbBankAddress.ClientID %>").set_value(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("bank_street_address"));
                            $find("<%=rtbBankCity.ClientID %>").set_value(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("bank_city"));
                            $find("<%=rtbBankState.ClientID %>").set_value(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("bank_state"));
                            $find("<%=rtbBankZip.ClientID %>").set_value(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("bank_zip"));
                            $find("<%=rtbPhoneNum.ClientID %>").set_value(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("bank_phone_num"));
                            $find("<%=rtbContact.ClientID %>").set_value(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("bank_contact_person"));
                            $find("<%=rtbContactName.ClientID %>").set_value(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("contact"));
                            $find("<%=rtbContactEmail.ClientID %>").set_value(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("contact_email"));
                            $find("<%=rtbContactNum.ClientID %>").set_value(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("contact_phone_num"));
                            $find("<%=rdpEffectiveDate.ClientID %>").get_dateInput().set_value(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("effective_date"));
                            $find("<%=rtbComments.ClientID %>").set_value(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("comments"));
                            $('#' + "<%=rtbBankName.ClientID %>").attr('readonly', true);
                            $('#' + "<%=rtbRoutingNumber.ClientID %>").attr('readonly', true);
                            $('#' + "<%=rtbAccNumber.ClientID %>").attr('readonly', true);
                            $('#' + "<%=rtbTaxID.ClientID %>").attr('readonly', true);
                            $find("<%=rcbAccType.ClientID %>").enable();
                            $find("<%=rdpEffectiveDate.ClientID %>").set_enabled(true);
                            ValidatorEnable(document.getElementById("<%= cvTerminationDate.ClientID %>"), false);
                            ValidatorEnable(document.getElementById("<%= rfvTaxID.ClientID %>"), false);
                            var termDate = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("termination_date");
                            if (termDate != "" || termDate != null)
                                $find("<%=rdpTerminationDate.ClientID %>").get_dateInput().set_value(termDate);
                            else
                                $find("<%=rdpTerminationDate.ClientID %>").get_dateInput().set_value("");
                            PageMethods.EditACHAgreements(document.getElementById("<%= hfACHAgrID.ClientID %>").value, EditACHAgreementsSuccess, EditACHAgreementsFailure);
                            $find("<%= rwACHAgreement.ClientID %>").set_title("Edit Bank: " + sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("bank_name"));
                            $find("<%= rwACHAgreement.ClientID %>").show();
                        }
                        if (args.get_commandName() == "Delete") {
                            if (confirm("Are you sure you want to delete this Bank Detail - " + sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("bank_name") + "?")) {
                                wsClaims.InsertUpdDelACHAgreement("DELETE", sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("ach_agr_id"), "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", InsertUpdDelACHAgreementSuccess, InsertUpdDelACHAgreementFailure);
                            }
                        }

                        if ((args.get_commandName() == "Page" || args.get_commandName() == "Sort" || args.get_commandName() == "Filter")) {
                            BindACHAgrGrid();
                        }
                    }

                    function EditACHAgreementsSuccess(result) {
                        if (result.split("|")[0] != 0) {
                            $find("<%=rdpEffectiveDate.ClientID %>").set_enabled(false);
                            $find("<%=rcbAccType.ClientID %>").disable();
                        }
                        $find("<%= ralpBnkAccnts.ClientID %>").hide("<%= tblBankAccnts.ClientID %>");
                    }

                    function EditACHAgreementsFailure(result) {
                        $find("<%= ralpBnkAccnts.ClientID %>").hide("<%=tblBankAccnts.ClientID %>");
                        $find("<%= rwACHAgreement.ClientID %>").close();
                        alert(result.get_message());
                    }

                    function BindACHAgrGrid(sender, args) {
                        $find("<%=ralpBnkAccnts.ClientID %>").show("<%=tblBankAccnts.ClientID %>");
                        var masterTableView = $find("<%= rgACHAgreements.ClientID%>").get_masterTableView();
                        wsClaims.GetACHAgreements("", document.getElementById("<%= hfBankAccid.ClientID %>").value, masterTableView.get_sortExpressions().toString(), masterTableView.get_filterExpressions().toList(), GetACHAgreementsSuccess, GetACHAgreementsFailure);
                    }

                    function GetACHAgreementsSuccess(result) {
                        var rgACHAgreements = $find("<%= rgACHAgreements.ClientID%>").get_masterTableView();
                        if (result.length > 0) {
                            if (result[0].ErrMsg == "SUCCESS") {
                                rgACHAgreements.set_dataSource(result);
                                rgACHAgreements.dataBind();
                                rgACHAgreements_OnGridCreated($find("<%= rgACHAgreements.ClientID %>"), '');
                            }
                            else {
                                alert(result[0].ErrMsg);
                            }
                        }
                        else {
                            EmptyACHAgrGrid();
                            $find("<%=ralpBnkAccnts.ClientID %>").hide("<%=tblBankAccnts.ClientID %>");
                            return false;
                        }
                        $find("<%=ralpBnkAccnts.ClientID %>").hide("<%=tblBankAccnts.ClientID %>");
                    }

                    function GetACHAgreementsFailure(result) {
                        $find("<%=ralpBnkAccnts.ClientID %>").hide("<%=tblBankAccnts.ClientID %>");
                        alert(result.get_message());
                    }

                    function EmptyACHAgrGrid() {
                        $find("<%=rgACHAgreements.ClientID %>").get_masterTableView().set_virtualItemCount(0);
                        $find("<%=rgACHAgreements.ClientID %>").get_masterTableView().set_dataSource(new Array());
                        $find("<%=rgACHAgreements.ClientID %>").get_masterTableView().dataBind();
                        rgACHAgreements_OnGridCreated($find("<%= rgACHAgreements.ClientID %>"), '');
                    }

                    function addACHAgreements_OnClientClick(sender, args) {
                        if (document.getElementById("<%= hfBankAccid.ClientID %>").value == "") {
                            alert("Please select a Bank Account or save if this is a new Bank Account ");
                            return false;
                        }
                        if (document.getElementById("<%= hfDescription.ClientID %>").value != 0) {
                            $find("<%=rtbBankName.ClientID %>").set_value(document.getElementById("<%= hfDescription.ClientID %>").value);
                        }
                        $('#' + "<%=rtbBankName.ClientID %>").attr('readonly', true);
                        $find("<%=rtbRoutingNumber.ClientID %>").set_value(document.getElementById("<%= hfRoutingNum.ClientID %>").value);
                        $('#' + "<%=rtbRoutingNumber.ClientID %>").attr('readonly', true);
                        $find("<%=rtbAccNumber.ClientID %>").set_value(document.getElementById("<%= hfAccountNum.ClientID %>").value);
                        $('#' + "<%=rtbAccNumber.ClientID %>").attr('readonly', true);
                        $find("<%=rtbBankZip.ClientID %>").set_value(document.getElementById("<%= hfZip.ClientID %>").value);
                        $find("<%=rdpEffectiveDate.ClientID %>").set_enabled(true);
                        ValidatorEnable(document.getElementById("<%= rfvTaxID.ClientID %>"), false);
                        $find("<%=rdpEffectiveDate.ClientID %>").set_selectedDate(new Date);
                        $('#' + "<%=rtbTaxID.ClientID %>").attr('readonly', false);
                        $find("<%=rcbAccType.ClientID %>").set_text("CHECKING");
                        $find("<%=rcbAccType.ClientID %>").set_value("CHECKING");
                        ValidatorEnable(document.getElementById("<%= cvTerminationDate.ClientID %>"), true);
                        $find("<%=rcbAccType.ClientID %>").enable();
                        $find("<%= rwACHAgreement.ClientID %>").set_title("Add ACH Agreements");
                        $find("<%= rwACHAgreement.ClientID %>").show();
                        return false;
                    }

                    function lnkACHShowFilter_OnClientClick(sender, args) {
                        if (sender.innerHTML == "Show Filter") {
                            if (document.getElementById("<%= hfBankAccid.ClientID %>").value == "") {
                                alert("Please select a Bank Account or save if this is a new Bank Account ");
                                return false;
                            }
                            else {
                                $find("<%= rgACHAgreements.ClientID%>").get_masterTableView().showFilterItem();
                                sender.innerHTML = "Hide Filter";
                                $telerik.findElement($find("<%= rgACHAgreements.ClientID%>").get_element(), "lnkACHClearFilter").style.display = "";
                                ClearAddFilterACH();
                            }
                        }
                        else {
                            $find("<%= rgACHAgreements.ClientID%>").get_masterTableView().hideFilterItem();
                            sender.innerHTML = "Show Filter";
                            $telerik.findElement($find("<%= rgACHAgreements.ClientID%>").get_element(), "lnkACHClearFilter").style.display = "none";
                            ClearAddFilterACH();
                        }
                        return false;
                    }

                    function lnkACHClearFilter_OnClientClick() {
                        ClearAddFilterACH();
                        return false;
                    }

                    function ClearAddFilterACH() {
                        var rgACHAgreements = $find("<%= rgACHAgreements.ClientID %>");
                        var filterRow = $telerik.$(rgACHAgreements.get_element()).find(".rgFilterRow");
                        var bankName = $telerik.findElement(filterRow[0], "bank_name");
                        var accType = $telerik.findElement(filterRow[0], "account_type");
                        var routingNumber = $telerik.findElement(filterRow[0], "routing_number");
                        var accNumber = $telerik.findElement(filterRow[0], "account_number");
                        var taxID = $telerik.findElement(filterRow[0], "tax_id");
                        var bankAddress = $telerik.findElement(filterRow[0], "bank_street_address");
                        var bankCity = $telerik.findElement(filterRow[0], "bank_city");
                        var bankState = $telerik.findElement(filterRow[0], "bank_state");
                        var bankZip = $telerik.findElement(filterRow[0], "bank_zip");
                        var phoneNum = $telerik.findElement(filterRow[0], "bank_phone_num");
                        var contact = $telerik.findElement(filterRow[0], "bank_contact_person");
                        var contactName = $telerik.findElement(filterRow[0], "contact");
                        var contactEmail = $telerik.findElement(filterRow[0], "contact_email");
                        var contactNum = $telerik.findElement(filterRow[0], "contact_phone_num");
                        var comments = $telerik.findElement(filterRow[0], "comments");
                        var effDate = $telerik.findElement(filterRow[0], "effective_date");
                        var termDate = $telerik.findElement(filterRow[0], "termination_date");

                        rgACHAgreements.get_masterTableView().get_filterExpressions().clear();

                        if (bankName.value != "" || accType.value != "" || routingNumber.value != "" || accNumber.value != "" || taxID.value != "" || bankAddress.value != "" || bankCity.value != "" || bankState.value != "" || bankZip.value != "" || phoneNum.value != "" || contact.value != "" || contactName.value != "" || contactEmail.value != "" || contactNum.value != "" || comments.value != "" || effDate.value != "" || termDate.value != "") {
                            if (document.getElementById("<%= hfACHAgrID.ClientID %>").value != "") {
                                BindACHAgrGrid();
                            }
                        }
                        bankName.value = "";
                        accType.value = "";
                        routingNumber.value = "";
                        accNumber.value = "";
                        taxID.value = "";
                        bankAddress.value = "";
                        bankCity.value = "";
                        bankState.value = "";
                        bankZip.value = "";
                        phoneNum.value = "";
                        contact.value = "";
                        contactName.value = "";
                        contactEmail.value = "";
                        contactNum.value = "";
                        comments.value = "";
                        effDate.value = "";
                        termDate.value = "";
                        BindACHAgrGrid();
                        return false;
                    }

                    function imgRefreshACH_OnClientClick(sender, args) {
                        BindACHAgrGrid();
                        return false;
                    }

                    function rbACHSave_OnClientClicked(sender, args) {
                        var mode = "";
                        var effectiveDate, achagrID, bnkAccId;
                        var rdpTerminationDate = "";
                        ValidatorEnable(document.getElementById("<%= rfvBankName.ClientID %>"), true);
                        ValidatorEnable(document.getElementById("<%= rfvAccType.ClientID %>"), true);
                        ValidatorEnable(document.getElementById("<%= rfvRoutingNumber.ClientID %>"), true);
                        ValidatorEnable(document.getElementById("<%= rfvAccNumber.ClientID %>"), true);
                        ValidatorEnable(document.getElementById("<%= rfvEffectiveDate.ClientID %>"), true);
                        ValidatorEnable(document.getElementById("<%= rfvTaxID.ClientID %>"), true);
                        if (!Page_ClientValidate("vgBank")) {
                            return false;
                        }
                        achagrID = document.getElementById("<%= hfACHAgrID.ClientID %>").value;
                        bnkAccId = document.getElementById("<%= hfBankAccid.ClientID %>").value;
                        effectiveDate = $find("<%=rdpEffectiveDate.ClientID %>").get_selectedDate().format("dd-MMM-yyyy");
                        var termDate = "";
                        if (($find("<%=rdpTerminationDate.ClientID %>").get_selectedDate() != null) && ($find("<%=rdpTerminationDate.ClientID %>").get_selectedDate() != "")) {
                            termDate = $find("<%=rdpTerminationDate.ClientID %>").get_selectedDate().format("dd-MMM-yyyy");
                        }
                        effectiveDate = new Date(effectiveDate);
                        termDate = new Date(termDate);
                        if (document.getElementById("<%= hfACHAgrID.ClientID %>").value == "") {
                            mode = "INSERT";
                            if (termDate < effectiveDate) {
                                if (confirm("This bank account record will be considered as termed or deleted record .  Are you sure you want to change this ? ") == false) {
                                    ValidatorEnable(document.getElementById("<%= cvTerminationDate.ClientID %>"), false);
                                }
                            }
                        }
                        else {
                            mode = "UPDATE";
                            if (termDate < effectiveDate) {
                                if (confirm("This bank account record will be considered as termed or deleted record .  Are you sure you want to change this ? ") == false) {
                                    ValidatorEnable(document.getElementById("<%= cvTerminationDate.ClientID %>"), false);
                                }
                            }
                        }
                        if (($find("<%=rdpEffectiveDate.ClientID %>").get_selectedDate() != null) && ($find("<%=rdpEffectiveDate.ClientID %>").get_selectedDate() != "")) {
                            var rdpEffectiveDate = $find("<%=rdpEffectiveDate.ClientID %>").get_selectedDate().format("dd-MMM-yyyy");
                        }
                        if (($find("<%=rdpTerminationDate.ClientID %>").get_selectedDate() != null) && ($find("<%=rdpTerminationDate.ClientID %>").get_selectedDate() != "")) {
                            rdpTerminationDate = $find("<%=rdpTerminationDate.ClientID %>").get_selectedDate().format("dd-MMM-yyyy");
                        }

                        var rtbBankName = $find("<%=rtbBankName.ClientID %>").get_value();
                        var rcbAccType = $find("<%=rcbAccType.ClientID %>").get_value();
                        var rtbRoutingNumber = $find("<%=rtbRoutingNumber.ClientID %>").get_value();
                        var len = $find("<%=rtbRoutingNumber.ClientID %>").get_value().toString().length;
                        if (len != 9) {
                            alert("Routing number should be 9 digit.");
                            return false;
                        }
                        var rtbAccNumber = $find("<%=rtbAccNumber.ClientID %>").get_value();
                        var rtbTaxID = $find("<%=rtbTaxID.ClientID %>").get_value();
                        var rtbBankAddress = $find("<%=rtbBankAddress.ClientID %>").get_value();
                        var rtbBankCity = $find("<%=rtbBankCity.ClientID %>").get_value();
                        var rtbBankState = $find("<%=rtbBankState.ClientID %>").get_value();
                        var rtbPhoneNum = $find("<%=rtbPhoneNum.ClientID %>").get_value();
                        var rtbContact = $find("<%=rtbContact.ClientID %>").get_value();
                        var rtbContactName = $find("<%=rtbContactName.ClientID %>").get_value();
                        var rtbContactEmail = $find("<%=rtbContactEmail.ClientID %>").get_value();
                        var rtbContactNum = $find("<%=rtbContactNum.ClientID %>").get_value();
                        var rtbComments = $find("<%=rtbComments.ClientID %>").get_value();
                        var rtbBankZip = $find("<%=rtbBankZip.ClientID %>").get_value();
                        var length = $find("<%=rtbBankZip.ClientID %>").get_value().toString().length;
                        if (length != "" && length != 5 && length != 9) {
                            alert("Please enter a valid Zip code");
                            return false;
                        }
                        wsClaims.InsertUpdDelACHAgreement(mode, achagrID, "", bnkAccId, rtbBankName, rcbAccType, rtbRoutingNumber, rtbAccNumber, rtbTaxID, rdpEffectiveDate, rdpTerminationDate, rtbBankAddress, rtbBankCity, rtbBankState, rtbBankZip, rtbPhoneNum, rtbContact, rtbContactName, rtbContactEmail, rtbContactNum, rtbComments, InsertUpdDelACHAgreementSuccess, InsertUpdDelACHAgreementFailure);
                        $find("<%= ralpBnkAccnts.ClientID %>").show("<%=tblBankAccnts.ClientID %>");
                        return false;
                    }

                    function InsertUpdDelACHAgreementSuccess(result) {
                        if (result.split("|")[0] == "SUCCESS") {
                            $find("<%= ralpBnkAccnts.ClientID %>").hide("<%=tblBankAccnts.ClientID %>");
                            $find("<%= rwACHAgreement.ClientID %>").close();
                            BindACHAgrGrid();
                            rgACHAgreements_OnGridCreated($find("<%= rgACHAgreements.ClientID %>"), '');
                        }
                        else if ((result.split("|")[0] >= 1) && (result.split("|")[1] >= 1)) {
                            alert("Cannot delete this record since it has transaction/attachments.");
                        }
                        else if (result.split("|")[0] >= 1) {
                            alert("Cannot delete this record since it has attachments");
                        }
                        else if (result.split("|")[1] >= 1) {
                            alert("Cannot delete this record since it has transaction.");
                        }
                        else if (result.split("|")[0] != "SUCCESS") {
                            alert("Already active record exists in ACH Agreements.");
                        }
                        $find("<%= ralpBnkAccnts.ClientID %>").hide("<%= tblBankAccnts.ClientID %>");
                    }

                    function InsertUpdDelACHAgreementFailure(result) {
                        $find("<%= ralpBnkAccnts.ClientID %>").hide("<%=tblBankAccnts.ClientID %>");
                        $find("<%= rwACHAgreement.ClientID %>").close();
                        alert(result.get_message());
                    }

                    function rwACHAgreement_OnClientClose(sender, args) {
                        $find("<%=rtbBankName.ClientID %>").clear();
                        ValidatorEnable(document.getElementById("<%= rfvBankName.ClientID %>"), false);
                        $find("<%=rcbAccType.ClientID %>").clearSelection();
                        ValidatorEnable(document.getElementById("<%= rfvAccType.ClientID %>"), false);
                        $find("<%=rtbRoutingNumber.ClientID %>").clear();
                        ValidatorEnable(document.getElementById("<%= rfvRoutingNumber.ClientID %>"), false);
                        $find("<%=rtbAccNumber.ClientID %>").clear();
                        ValidatorEnable(document.getElementById("<%= rfvAccNumber.ClientID %>"), false);
                        $find("<%=rtbTaxID.ClientID %>").clear();
                        ValidatorEnable(document.getElementById("<%= rfvTaxID.ClientID %>"), false);
                        ValidatorEnable(document.getElementById("<%= rfvEffectiveDate.ClientID %>"), false);
                        $find("<%=rdpTerminationDate.ClientID %>").clear();
                        document.getElementById("<%= hfACHAgrID.ClientID%>").value = "";
                        $find("<%=rtbBankAddress.ClientID %>").clear();
                        $find("<%=rtbBankState.ClientID %>").clear();
                        $find("<%=rtbBankCity.ClientID %>").clear();
                        $find("<%=rtbBankZip.ClientID %>").clear();
                        $find("<%=rtbPhoneNum.ClientID %>").clear();
                        $find("<%=rtbContact.ClientID %>").clear();
                        $find("<%=rtbContactName.ClientID %>").clear();
                        $find("<%=rtbContactEmail.ClientID %>").clear();
                        $find("<%=rtbContactNum.ClientID %>").clear();
                        $find("<%=rtbComments.ClientID %>").clear();
                        $find("<%= rcbAccType.ClientID %>").hideDropDown();
                    }

                    function rbACHCancel_OnClientClicked() {
                        $find("<%= rwACHAgreement.ClientID %>").close();
                    }

                    function imgACHAttachment_onclick(sender) {
                        var RowIndex = sender.parentElement.parentElement.rowIndex - 1;
                        var achAgrID = $find("<%= rgACHAgreements.ClientID %>").get_masterTableView().get_dataItems()[RowIndex].getDataKeyValue("ach_agr_id");
                        document.getElementById("<%=ucClientAttachments.ClientID %>_hfCurrentContextAttchmtId").value = "BNK_ACC_ID";
                        document.getElementById("<%= ucClientAttachments.ClientID %>" + "_hfACHAgrID").value = achAgrID;
                        document.getElementById("<%= ucClientAttachments.ClientID %>" + "_hfShowHierarchy").value = "N";
                        $find("<%= ucClientAttachments.ClientID%>_rwAttachment").show();
                        GetBindAttachments();
                        return false;
                    }

                </script>
            </telerik:RadScriptBlock>
            <telerik:RadAjaxLoadingPanel ID="ralpBnkAccnts" runat="server">
            </telerik:RadAjaxLoadingPanel>
            <telerik:RadAjaxManager ID="ramBnkAccnts" runat="server">
                <AjaxSettings>
                    <telerik:AjaxSetting AjaxControlID="tblBankAccnts">
                        <UpdatedControls>
                            <telerik:AjaxUpdatedControl ControlID="tblBankAccnts" LoadingPanelID="ralpBnkAccnts" />
                        </UpdatedControls>
                    </telerik:AjaxSetting>
                </AjaxSettings>
               <AjaxSettings>
                    <telerik:AjaxSetting AjaxControlID="tblAttachmtDetails">
                        <UpdatedControls>
                            <telerik:AjaxUpdatedControl ControlID="tblAttachmtDetails" LoadingPanelID="ralpBnkAccnts" />
                            <telerik:AjaxUpdatedControl ControlID="tblAttachmtDtl" />
                        </UpdatedControls>
                    </telerik:AjaxSetting>
                </AjaxSettings>
            </telerik:RadAjaxManager>
            <table id="tblBankAccnts" runat="server">
                <tr>
                    <td>
                        <table width="100%">
                            <tr>
                                <td>
                                    <telerik:RadDataForm ID="rdfBankAccnt" runat="server" DataKeyNames="BNK_ACC_ID" DataSourceID="edsBankAccnt"
                                        ResolvedRenderMode="Classic" DataSourceCount="0">
                                        <ValidationSettings CommandsToValidate="PeformInsert,Update" ValidationGroup="vgBanks" />
                                        <ItemTemplate>
                                        </ItemTemplate>
                                        <EditItemTemplate>
                                            <table id="tblBnkAccounts" runat="server" width="100%">
                                                <tr style="white-space: nowrap">
                                                    <td rowspan="9" valign="top" style="width: 4%">
                                                        <asp:ImageButton ID="imgbtnFind" runat="server" ImageUrl="~/Picture/FindImage.jpg"
                                                            Width="20px" Height="20px" OnClientClick="return imgbtnFind_OnClientClick(this)" />&nbsp;
                                                    <asp:ImageButton ID="imgAdd" runat="server" ImageUrl="~/Picture/AddRecord.gif" ToolTip="Add Bank Account"
                                                        Width="18px" Height="18px" CommandName="InitInsert" OnClick="imgAdd_OnClick" />
                                                    </td>
                                                    <td style="white-space: nowrap">
                                                        <asp:Label ID="lblBankCode" runat="server" Text="Bank Code"></asp:Label>
                                                    </td>
                                                    <td>
                                                        <telerik:RadTextBox ID="rtbBankCode" MaxLength="10" Text='<%# Bind("BNK_ACC_CODE") %>'
                                                            runat="server" Style="text-transform: uppercase" BorderColor="Black" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                        </telerik:RadTextBox>
                                                        <asp:Label ID="lblrfvBnkCode" runat="server" Text="*" ForeColor="red"></asp:Label>
                                                        <br />
                                                        <asp:RequiredFieldValidator ID="rfvBnkCode" Display="Dynamic" runat="server" ControlToValidate="rtbBankCode"
                                                            ErrorMessage="Please enter Bank Code" ForeColor="Red"
                                                            ValidationGroup="vgBanks"></asp:RequiredFieldValidator>
                                                    </td>
                                                    <td style="white-space: nowrap">
                                                        <asp:Label ID="lblDescription" runat="server" Text="Description"></asp:Label>
                                                    </td>
                                                    <td>
                                                        <telerik:RadTextBox ID="rtbDescription" runat="server" Text='<%# Bind("DESCRIPTION") %>'
                                                            MaxLength="60" Style="text-transform: uppercase" BorderColor="Black" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                        </telerik:RadTextBox>
                                                        <asp:Label ID="lblRfvDesc" runat="server" Text="*" ForeColor="red"></asp:Label>
                                                        <br />
                                                        <asp:RequiredFieldValidator ID="rfvDesc" Display="Dynamic" runat="server" ControlToValidate="rtbDescription"
                                                            ErrorMessage="Please enter Description" ForeColor="Red"
                                                            ValidationGroup="vgBanks"></asp:RequiredFieldValidator>
                                                    </td>
                                                    <td style="white-space: nowrap">
                                                        <asp:Label ID="lblAccountNo" runat="server" Text="Account Number"></asp:Label>
                                                    </td>
                                                    <td>
                                                        <telerik:RadTextBox ID="rtbAccountNo" runat="server" Text='<%# Bind("BNK_ACC_NUM") %>'
                                                            MaxLength="20" Style="text-transform: uppercase" BorderColor="Black" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                        </telerik:RadTextBox>
                                                        <asp:Label ID="lblrfvAccntNum" runat="server" Text="*" ForeColor="red"></asp:Label>
                                                        <br />
                                                        <asp:RequiredFieldValidator ID="rfvAccntNum" runat="server" Display="Dynamic" ControlToValidate="rtbAccountNo"
                                                            ErrorMessage="Please enter Account Number" ForeColor="Red"
                                                            ValidationGroup="vgBanks"></asp:RequiredFieldValidator>
                                                    </td>
                                                </tr>
                                                <tr>
                                                    <td style="white-space: nowrap">
                                                        <asp:Label ID="lblLastChkNo" runat="server" Text="Last Check Num"></asp:Label>
                                                    </td>
                                                    <td>
                                                        <telerik:RadNumericTextBox ID="rtbLastChkNo" runat="server" Text='<%# Bind("LAST_CHK_NUM") %>'
                                                            MaxLength="20" BorderColor="Black" NumberFormat-DecimalDigits="0" NumberFormat-GroupSeparator=""
                                                            ClientEvents-OnKeyPress="RestrictEnterKey">
                                                        </telerik:RadNumericTextBox>
                                                        <asp:Label ID="lblrfvLastChkNum" runat="server" Text="*" ForeColor="red"></asp:Label>
                                                        <br />
                                                        <asp:RequiredFieldValidator ID="rfvLastChkNum" Display="Dynamic" runat="server" ControlToValidate="rtbLastChkNo"
                                                            ErrorMessage="Please enter Last Chk Num" ForeColor="Red"
                                                            ValidationGroup="vgBanks"></asp:RequiredFieldValidator>
                                                    </td>
                                                    <td style="white-space: nowrap">
                                                        <asp:Label ID="lblPayment" runat="server" Text="Payment Grouping"></asp:Label>
                                                    </td>
                                                    <td>
                                                        <telerik:RadComboBox ID="rcbPymntGrpng" runat="server" Filter="StartsWith" MarkFirstMatch="true"
                                                            SelectedValue='<%# Bind("PAYMENT_GROUPING_OPTION") %>' OnClientKeyPressing="OnClientKeyPressing">
                                                            <Items>
                                                                <telerik:RadComboBoxItem Text="Can Not Cross Group/Div" Value="GROUP_DIV" />
                                                                <telerik:RadComboBoxItem Text="Cross Group/Div" Value="NONE" />
                                                                <telerik:RadComboBoxItem Text="Cross Div, Not Groups" Value="GROUP_ONLY" />
                                                            </Items>
                                                        </telerik:RadComboBox>
                                                        <asp:Label ID="lblrfvPymntGrp" runat="server" Text="*" ForeColor="red"></asp:Label>
                                                        <br />
                                                        <asp:RequiredFieldValidator ID="rfvPymntGrpng" runat="server" Display="Dynamic" ControlToValidate="rcbPymntGrpng"
                                                            ErrorMessage="Please select Payment Grouping" ForeColor="Red"
                                                            ValidationGroup="vgBanks"></asp:RequiredFieldValidator>
                                                    </td>
                                                    <td style="white-space: nowrap">
                                                        <asp:Label ID="lblChkNum" runat="server" Text="Chk Num Format Width"></asp:Label>
                                                    </td>
                                                    <td style="white-space: nowrap">
                                                        <telerik:RadNumericTextBox ID="rtbChkNum" MaxLength="2" runat="server" Text='<%# Bind("CHECK_NUM_FORMAT_WIDTH") %>'
                                                            BorderColor="Black" NumberFormat-DecimalDigits="0" MaxValue="10" Width="30%"
                                                            MinValue="6" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                        </telerik:RadNumericTextBox>
                                                        <asp:Label ID="lblrfvChkNum" runat="server" Text="*" ForeColor="red"></asp:Label>
                                                        <asp:CheckBox ID="cbReconcile" runat="server" Text="Reconcile?" Checked='<%# IIF(Eval("RECONCILIATION_FLAG")="Y","True","False") %>' />
                                                    </td>
                                                </tr>
                                                <tr>
                                                    <td style="white-space: nowrap">
                                                        <asp:Label ID="lblFraction" runat="server" Text="Fraction Number"></asp:Label>
                                                    </td>
                                                    <td>
                                                        <telerik:RadTextBox ID="rtbFractionNum" runat="server" Text='<%# Bind("ROUTING_NUMBER") %>'
                                                            Style="text-transform: uppercase" BorderColor="Black" MaxLength="40" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                        </telerik:RadTextBox>
                                                        <asp:Label ID="lblrfvFrac" runat="server" Text="*" ForeColor="red"></asp:Label>
                                                        <br />
                                                        <asp:RequiredFieldValidator ID="rfvFraction" runat="server" Display="Dynamic" ControlToValidate="rtbFractionNum"
                                                            ErrorMessage="Please enter Fraction Number" ForeColor="Red"
                                                            ValidationGroup="vgBanks"></asp:RequiredFieldValidator>
                                                    </td>
                                                    <td style="white-space: nowrap">
                                                        <asp:Label ID="lblABA" runat="server" Text="ABA/ Routing"></asp:Label>
                                                    </td>
                                                    <td>
                                                        <telerik:RadTextBox ID="rtbABA" runat="server" Text='<%# Bind("ABA_NUMBER") %>' MaxLength="40"
                                                            BorderColor="Black" Style="text-transform: uppercase" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                        </telerik:RadTextBox>
                                                    </td>
                                                    <td style="white-space: nowrap">
                                                        <asp:Label ID="lblAccntName" runat="server" Text="Account Name"></asp:Label>
                                                    </td>
                                                    <td>
                                                        <telerik:RadTextBox ID="rtbAccntName" runat="server" Text='<%# Bind("BNK_ACC_NAME") %>'
                                                            MaxLength="40" Style="text-transform: uppercase" BorderColor="Black" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                        </telerik:RadTextBox>
                                                    </td>
                                                </tr>
                                                <tr>
                                                    <td style="white-space: nowrap">
                                                        <asp:Label ID="lblAccntDesc" runat="server" Text="Account Description"></asp:Label>
                                                    </td>
                                                    <td>
                                                        <telerik:RadTextBox ID="rtbAccntDesc" runat="server" Text='<%# Bind("BNK_ACC_DESC") %>'
                                                            MaxLength="40" BorderColor="Black" Style="text-transform: uppercase" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                        </telerik:RadTextBox>
                                                    </td>
                                                    <td style="white-space: nowrap">
                                                        <asp:Label ID="lblsig1" runat="server" Text="Signature 1"></asp:Label>
                                                    </td>
                                                    <td>
                                                        <telerik:RadComboBox ID="rcbSignature" runat="server" DataSourceID="sdsSignatures"
                                                            DataTextField="name" DataValueField="sig_id" DropDownWidth="400px" MarkFirstMatch="true"
                                                            Filter="StartsWith" OnClientKeyPressing="OnClientKeyPressing" EmptyMessage="Select"
                                                            SelectedValue='<%# Bind("SIG_ID_1") %>'>
                                                            <HeaderTemplate>
                                                                <table width="400px">
                                                                    <tr>
                                                                        <td style="width: 200px;" align="left">
                                                                            <asp:Label ID="lblHdrName" runat="server" Text="Name"></asp:Label>
                                                                        </td>
                                                                        <td style="width: 180px;" align="left">
                                                                            <asp:Label ID="lblHdrFileName" runat="server" Text="File Name"></asp:Label>
                                                                        </td>
                                                                    </tr>
                                                                </table>
                                                            </HeaderTemplate>
                                                            <ItemTemplate>
                                                                <table width="400px">
                                                                    <tr>
                                                                        <td style="width: 200px;">
                                                                            <asp:Label ID="lblName" runat="server" SkinID="NoBold" Width="200px" Text='<%# Eval("name") %>'></asp:Label>
                                                                        </td>
                                                                        <td style="width: 180px;">
                                                                            <asp:Label ID="lblFileName" runat="server" SkinID="NoBold" Width="180px" Text='<%# Eval("file_name") %>'></asp:Label>
                                                                        </td>
                                                                    </tr>
                                                                </table>
                                                            </ItemTemplate>
                                                        </telerik:RadComboBox>
                                                    </td>
                                                    <td style="white-space: nowrap">
                                                        <asp:Label ID="lblThresoldAmt" runat="server" Text="Threshold Amount"></asp:Label>
                                                    </td>
                                                    <td>
                                                        <telerik:RadNumericTextBox ID="rtbThresoldAmt" runat="server" BorderColor="Black"
                                                            Text='<%# Bind("THRESHOLD_AMT") %>' MaxLength="13" NumberFormat-AllowRounding="true"
                                                            Type="Number" NumberFormat-DecimalDigits="2" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                        </telerik:RadNumericTextBox>
                                                    </td>
                                                </tr>
                                                <tr>
                                                    <td style="white-space: nowrap">
                                                        <asp:Label ID="lblSig2" runat="server" Text="Signature 2"></asp:Label>
                                                    </td>
                                                    <td>
                                                        <telerik:RadComboBox ID="rcbSig2" runat="server" DataSourceID="sdsSignatures" DataTextField="name"
                                                            DataValueField="sig_id" DropDownWidth="400px" HighlightTemplatedItems="true"
                                                            MarkFirstMatch="true" Filter="StartsWith" OnClientKeyPressing="OnClientKeyPressing"
                                                            EmptyMessage="Select" SelectedValue='<%# Bind("SIG_ID_2") %>'>
                                                            <HeaderTemplate>
                                                                <table width="400px">
                                                                    <tr>
                                                                        <td style="width: 200px;" align="left">
                                                                            <asp:Label ID="lblHdrName" runat="server" Text="Name"></asp:Label>
                                                                        </td>
                                                                        <td style="width: 180px;" align="left">
                                                                            <asp:Label ID="lblHdrFileName" runat="server" Text="File Name"></asp:Label>
                                                                        </td>
                                                                    </tr>
                                                                </table>
                                                            </HeaderTemplate>
                                                            <ItemTemplate>
                                                                <table width="400px">
                                                                    <tr>
                                                                        <td style="width: 200px;">
                                                                            <asp:Label ID="lblName" runat="server" SkinID="NoBold" Width="200px" Text='<%# Eval("name") %>'></asp:Label>
                                                                        </td>
                                                                        <td style="width: 180px;">
                                                                            <asp:Label ID="lblFileName" runat="server" SkinID="NoBold" Width="180px" Text='<%# Eval("file_name") %>'></asp:Label>
                                                                        </td>
                                                                    </tr>
                                                                </table>
                                                            </ItemTemplate>
                                                        </telerik:RadComboBox>
                                                    </td>
                                                    <td style="white-space: nowrap">
                                                        <asp:Label ID="lblAccntTyp" runat="server" Text="Account Type"></asp:Label>
                                                    </td>
                                                    <td>
                                                        <telerik:RadComboBox ID="rcbAccntType" runat="server" SelectedValue='<%# Bind("ACCOUNT_TYPE") %>'
                                                            Filter="StartsWith" MarkFirstMatch="true" OnClientKeyPressing="OnClientKeyPressing">
                                                            <Items>
                                                                <telerik:RadComboBoxItem Text="CHECKING" Value="CHECKING" />
                                                                <telerik:RadComboBoxItem Text="CREDITCARD" Value="CREDITCARD" />
                                                            </Items>
                                                        </telerik:RadComboBox>
                                                        <asp:Label ID="lblrfvAccntTyp" runat="server" Text="*" ForeColor="red"></asp:Label>
                                                        <br />
                                                        <asp:RequiredFieldValidator ID="rfvAccntTyp" Display="Dynamic" runat="server" ControlToValidate="rcbAccntType"
                                                            ErrorMessage="Please select Account Type" ForeColor="Red" ValidationGroup="vgBanks"></asp:RequiredFieldValidator>
                                                    </td>
                                                    <td style="white-space: nowrap">
                                                        <asp:Label ID="lblInterBnkCode" runat="server" Text="Inter Bnk Acc Code"></asp:Label>
                                                    </td>
                                                    <td>
                                                        <telerik:RadTextBox ID="rtbInterBnkCode" runat="server" Text='<%# Bind("INTERFACE_BNK_ACC_CODE") %>'
                                                            MaxLength="10" Style="text-transform: uppercase" BorderColor="Black" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                        </telerik:RadTextBox>
                                                    </td>
                                                </tr>
                                                <tr>
                                                    <td colspan="6" align="left" style="height: 40px; vertical-align: middle">
                                                        <asp:Label ID="lblCrd" runat="server" Text="Credit Card Info" BorderColor="Black"></asp:Label>
                                                    </td>
                                                </tr>
                                                <tr>
                                                    <td style="width: 12%;">
                                                        <asp:Label ID="lblType" runat="server" Text="Type"></asp:Label>
                                                    </td>
                                                    <td style="width: 17%;">
                                                        <telerik:RadComboBox ID="rcbType" runat="server" SelectedValue='<%# Bind("CC_TYPE") %>'
                                                            Filter="StartsWith" MarkFirstMatch="true" OnClientKeyPressing="OnClientKeyPressing"
                                                            EmptyMessage="Select">
                                                            <Items>
                                                                <telerik:RadComboBoxItem runat="server" Text="MASTER" Value="MASTER" />
                                                                <telerik:RadComboBoxItem runat="server" Text="VISA" Value="VISA" />
                                                                <telerik:RadComboBoxItem runat="server" Text="AMEX" Value="AMEX" />
                                                                <telerik:RadComboBoxItem runat="server" Text="DISCOVER" Value="DISCOVER" />
                                                            </Items>
                                                        </telerik:RadComboBox>
                                                    </td>
                                                    <td style="width: 11%;">
                                                        <asp:Label ID="lblNumber" runat="server" Text="Number"></asp:Label>
                                                    </td>
                                                    <td style="width: 17%;">
                                                        <telerik:RadTextBox ID="rtbNumber" runat="server" Style="text-transform: uppercase"
                                                            Text='<%# Bind("CC_NUMBER") %>' MaxLength="20" Resize="None" BorderColor="Black"
                                                            ClientEvents-OnKeyPress="RestrictEnterKey">
                                                        </telerik:RadTextBox>
                                                    </td>
                                                    <td style="width: 14%;">
                                                        <asp:Label ID="lblExpDate" runat="server" Text="Exp Date"></asp:Label>
                                                    </td>
                                                    <td>
                                                        <telerik:RadDatePicker ID="rdpExpDate" BorderColor="Black" runat="server" Culture="en-US"
                                                            Width="100px" MaxDate="01-01-3000" DbSelectedDate='<%# Bind("CC_EXPIRY_DATE", "{0:MM-dd-yyyy}") %>'
                                                            MinDate="01-01-1800" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                            <DateInput ID="diExpDate" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy">
                                                            </DateInput>
                                                        </telerik:RadDatePicker>
                                                    </td>
                                                </tr>
                                                <tr>
                                                    <td style="width: 114px;">
                                                        <asp:Label ID="lblNameOnCard" runat="server" Text="Name On Card"></asp:Label>
                                                    </td>
                                                    <td style="width: 173px;">
                                                        <telerik:RadTextBox ID="rtbNameOnCard" runat="server" Text='<%# Bind("CC_NAME_ON_CARD") %>'
                                                            MaxLength="80" Resize="None" Style="text-transform: uppercase" BorderColor="Black"
                                                            ClientEvents-OnKeyPress="RestrictEnterKey">
                                                        </telerik:RadTextBox>
                                                    </td>
                                                    <td style="width: 106px;">
                                                        <asp:Label ID="lblSec" runat="server" Text="Sec"></asp:Label>
                                                    </td>
                                                    <td style="width: 181px;">
                                                        <telerik:RadTextBox ID="rtbSec" runat="server" Text='<%# Bind("CC_SECURITY_CODE") %>'
                                                            Style="text-transform: uppercase" MaxLength="10" Resize="None" BorderColor="Black"
                                                            ClientEvents-OnKeyPress="RestrictEnterKey">
                                                        </telerik:RadTextBox>
                                                    </td>
                                                    <td style="width: 134px;">
                                                        <asp:Label ID="lblZip" runat="server" Text="Zip"></asp:Label>
                                                    </td>
                                                    <td>
                                                        <telerik:RadTextBox ID="rtbZip" Style="text-transform: uppercase" runat="server"
                                                            Width="74px" MaxLength="5" Text='<%# Bind("CC_ZIP") %>' Resize="None" BorderColor="Black"
                                                            ClientEvents-OnKeyPress="RestrictEnterKey">
                                                        </telerik:RadTextBox>
                                                    </td>
                                                </tr>
                                                <tr>
                                                    <td style="width: 114px;">
                                                        <asp:Label ID="lblAddress" runat="server" Text="Address"></asp:Label>
                                                    </td>
                                                    <td colspan="3">
                                                        <telerik:RadTextBox ID="rtbAddress" runat="server" Text='<%# Bind("CC_BILLING_ADDRESS") %>'
                                                            Style="text-transform: uppercase" MaxLength="80" Resize="None" BorderColor="Black"
                                                            ClientEvents-OnKeyPress="RestrictEnterKey" Width="148%">
                                                        </telerik:RadTextBox>
                                                    </td>
                                                </tr>
                                            </table>
                                            <table width="100%">
                                                <tr>
                                                    <td align="center" width="100%">
                                                        <telerik:RadButton ID="btnInsert" runat="server" Text="Update" CommandName="Update"
                                                            ToolTip="Update" CausesValidation="true" ValidationGroup="vgBanks">
                                                        </telerik:RadButton>
                                                        <telerik:RadButton ID="btnCancel" runat="server" Text="Cancel" CommandName="Cancel">
                                                        </telerik:RadButton>
                                                        <telerik:RadButton ID="rbDelete" runat="server" Text="Delete" CommandName="Delete"
                                                            OnClientClicking="rbDelete_OnClientClicking">
                                                        </telerik:RadButton>
                                                    </td>
                                                </tr>
                                            </table>
                                        </EditItemTemplate>
                                        <EmptyDataTemplate>
                                            <table id="tblBnkAccounts" runat="server" width="100%">
                                                <tr style="white-space: nowrap">
                                                    <td rowspan="9" valign="top" style="width: 4%">
                                                        <asp:ImageButton ID="imgbtnFind" runat="server" ImageUrl="~/Picture/FindImage.jpg"
                                                            Width="20px" Height="20px" OnClientClick="return imgbtnFind_OnClientClick(this)" />&nbsp;
                                                    <asp:ImageButton ID="imgAdd" runat="server" ImageUrl="~/Picture/AddRecord.gif" ToolTip="Add Bank Account"
                                                        Width="18px" Height="18px" CommandName="InitInsert" OnClick="imgAdd_OnClick" />
                                                    </td>
                                                    <td style="white-space: nowrap">
                                                        <asp:Label ID="lblBankCode" runat="server" Text="Bank Code"></asp:Label>
                                                    </td>
                                                    <td>
                                                        <telerik:RadTextBox ID="rtbBankCode" MaxLength="10" runat="server" Style="text-transform: uppercase"
                                                            BorderColor="Black" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                        </telerik:RadTextBox>
                                                        <asp:Label ID="lblrfvBnkCode" runat="server" Text="*" ForeColor="red"></asp:Label>
                                                        <br />
                                                        <asp:RequiredFieldValidator ID="rfvBnkCode" Display="Dynamic" runat="server" ControlToValidate="rtbBankCode"
                                                            ErrorMessage="Please enter Bank Code" ForeColor="Red"
                                                            ValidationGroup="vgBanks"></asp:RequiredFieldValidator>
                                                    </td>
                                                    <td style="white-space: nowrap">
                                                        <asp:Label ID="lblDescription" runat="server" Text="Description"></asp:Label>
                                                    </td>
                                                    <td>
                                                        <telerik:RadTextBox ID="rtbDescription" runat="server" MaxLength="60" Style="text-transform: uppercase"
                                                            BorderColor="Black" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                        </telerik:RadTextBox>
                                                        <asp:Label ID="lblRfvDesc" runat="server" Text="*" ForeColor="red"></asp:Label>
                                                        <br />
                                                        <asp:RequiredFieldValidator ID="rfvDesc" Display="Dynamic" runat="server" ControlToValidate="rtbDescription"
                                                            ErrorMessage="Please enter Description" ForeColor="Red"
                                                            ValidationGroup="vgBanks"></asp:RequiredFieldValidator>
                                                    </td>
                                                    <td style="white-space: nowrap">
                                                        <asp:Label ID="lblAccountNo" runat="server" Text="Account Number"></asp:Label>
                                                    </td>
                                                    <td>
                                                        <telerik:RadTextBox ID="rtbAccountNo" runat="server" MaxLength="20" Style="text-transform: uppercase"
                                                            BorderColor="Black" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                        </telerik:RadTextBox>
                                                        <asp:Label ID="lblrfvAccntNum" runat="server" Text="*" ForeColor="red"></asp:Label>
                                                        <br />
                                                        <asp:RequiredFieldValidator ID="rfvAccntNum" runat="server" Display="Dynamic" ControlToValidate="rtbAccountNo"
                                                            ErrorMessage="Please enter Account Number" ForeColor="Red"
                                                            ValidationGroup="vgBanks"></asp:RequiredFieldValidator>
                                                    </td>
                                                </tr>
                                                <tr>
                                                    <td style="white-space: nowrap">
                                                        <asp:Label ID="lblLastChkNo" runat="server" Text="Last Check Num"></asp:Label>
                                                    </td>
                                                    <td>
                                                        <telerik:RadNumericTextBox ID="rtbLastChkNo" runat="server" MaxLength="20" BorderColor="Black"
                                                            NumberFormat-DecimalDigits="0" NumberFormat-GroupSeparator="" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                        </telerik:RadNumericTextBox>
                                                        <asp:Label ID="lblrfvLastChkNum" runat="server" Text="*" ForeColor="red"></asp:Label>
                                                        <br />
                                                        <asp:RequiredFieldValidator ID="rfvLastChkNum" Display="Dynamic" runat="server" ControlToValidate="rtbLastChkNo"
                                                            ErrorMessage="Please enter Last Chk Num" ForeColor="Red"
                                                            ValidationGroup="vgBanks"></asp:RequiredFieldValidator>
                                                    </td>
                                                    <td style="white-space: nowrap">
                                                        <asp:Label ID="lblPayment" runat="server" Text="Payment Grouping"></asp:Label>
                                                    </td>
                                                    <td>
                                                        <telerik:RadComboBox ID="rcbPymntGrpng" runat="server" Filter="StartsWith" MarkFirstMatch="true"
                                                            OnClientKeyPressing="OnClientKeyPressing">
                                                            <Items>
                                                                <telerik:RadComboBoxItem Text="Can Not Cross Group/Div" Value="GROUP_DIV" />
                                                                <telerik:RadComboBoxItem Text="Cross Group/Div" Value="NONE" />
                                                                <telerik:RadComboBoxItem Text="Cross Div, Not Groups" Value="GROUP_ONLY" />
                                                            </Items>
                                                        </telerik:RadComboBox>
                                                        <asp:Label ID="lblrfvPymntGrp" runat="server" Text="*" ForeColor="red"></asp:Label>
                                                        <br />
                                                        <asp:RequiredFieldValidator ID="rfvPymntGrpng" runat="server" Display="Dynamic" ControlToValidate="rcbPymntGrpng"
                                                            ErrorMessage="Please select Payment Grouping" ForeColor="Red"
                                                            ValidationGroup="vgBanks"></asp:RequiredFieldValidator>
                                                    </td>
                                                    <td style="white-space: nowrap">
                                                        <asp:Label ID="lblChkNum" runat="server" Text="Chk Num Format Width"></asp:Label>
                                                    </td>
                                                    <td style="white-space: nowrap">
                                                        <telerik:RadNumericTextBox ID="rtbChkNum" MaxLength="2" runat="server" BorderColor="Black"
                                                            NumberFormat-DecimalDigits="0" MaxValue="10" Width="30%" MinValue="6" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                        </telerik:RadNumericTextBox>
                                                        <asp:Label ID="lblrfvChkNum" runat="server" Text="*" ForeColor="red"></asp:Label>
                                                        <asp:CheckBox ID="cbReconcile" runat="server" Text="Reconcile?" />
                                                    </td>
                                                </tr>
                                                <tr>
                                                    <td style="white-space: nowrap">
                                                        <asp:Label ID="lblFraction" runat="server" Text="Fraction Number"></asp:Label>
                                                    </td>
                                                    <td>
                                                        <telerik:RadTextBox ID="rtbFractionNum" runat="server" Style="text-transform: uppercase"
                                                            BorderColor="Black" MaxLength="40" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                        </telerik:RadTextBox>
                                                        <asp:Label ID="lblrfvFrac" runat="server" Text="*" ForeColor="red"></asp:Label>
                                                        <br />
                                                        <asp:RequiredFieldValidator ID="rfvFraction" runat="server" Display="Dynamic" ControlToValidate="rtbFractionNum"
                                                            ErrorMessage="Please enter Fraction Number" ForeColor="Red"
                                                            ValidationGroup="vgBanks"></asp:RequiredFieldValidator>
                                                    </td>
                                                    <td style="white-space: nowrap">
                                                        <asp:Label ID="lblABA" runat="server" Text="ABA/ Routing"></asp:Label>
                                                    </td>
                                                    <td>
                                                        <telerik:RadTextBox ID="rtbABA" runat="server" MaxLength="40" BorderColor="Black"
                                                            Style="text-transform: uppercase" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                        </telerik:RadTextBox>
                                                    </td>
                                                    <td style="white-space: nowrap">
                                                        <asp:Label ID="lblAccntName" runat="server" Text="Account Name"></asp:Label>
                                                    </td>
                                                    <td>
                                                        <telerik:RadTextBox ID="rtbAccntName" runat="server" MaxLength="40" Style="text-transform: uppercase"
                                                            BorderColor="Black" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                        </telerik:RadTextBox>
                                                    </td>
                                                </tr>
                                                <tr>
                                                    <td style="white-space: nowrap">
                                                        <asp:Label ID="lblAccntDesc" runat="server" Text="Account Description"></asp:Label>
                                                    </td>
                                                    <td>
                                                        <telerik:RadTextBox ID="rtbAccntDesc" runat="server" MaxLength="40" BorderColor="Black"
                                                            Style="text-transform: uppercase" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                        </telerik:RadTextBox>
                                                    </td>
                                                    <td style="white-space: nowrap">
                                                        <asp:Label ID="lblsig1" runat="server" Text="Signature 1"></asp:Label>
                                                    </td>
                                                    <td>
                                                        <telerik:RadComboBox ID="rcbSignature" runat="server" DataSourceID="sdsSignatures"
                                                            DataTextField="name" DataValueField="sig_id" DropDownWidth="400px" HighlightTemplatedItems="true"
                                                            MarkFirstMatch="true" EmptyMessage="Select" Filter="StartsWith" OnClientKeyPressing="OnClientKeyPressing">
                                                            <HeaderTemplate>
                                                                <table width="400px">
                                                                    <tr>
                                                                        <td style="width: 200px;" align="left">
                                                                            <asp:Label ID="lblHdrName" runat="server" Text="Name"></asp:Label>
                                                                        </td>
                                                                        <td style="width: 180px;" align="left">
                                                                            <asp:Label ID="lblHdrFileName" runat="server" Text="File Name"></asp:Label>
                                                                        </td>
                                                                    </tr>
                                                                </table>
                                                            </HeaderTemplate>
                                                            <ItemTemplate>
                                                                <table width="400px">
                                                                    <tr>
                                                                        <td style="width: 200px;">
                                                                            <asp:Label ID="lblName" runat="server" SkinID="NoBold" Width="200px"></asp:Label>
                                                                        </td>
                                                                        <td style="width: 180px;">
                                                                            <asp:Label ID="lblFileName" runat="server" SkinID="NoBold" Width="180px"></asp:Label>
                                                                        </td>
                                                                    </tr>
                                                                </table>
                                                            </ItemTemplate>
                                                        </telerik:RadComboBox>
                                                    </td>
                                                    <td style="white-space: nowrap">
                                                        <asp:Label ID="lblThresoldAmt" runat="server" Text="Threshold Amount"></asp:Label>
                                                    </td>
                                                    <td>
                                                        <telerik:RadNumericTextBox ID="rtbThresoldAmt" runat="server" BorderColor="Black"
                                                            MaxLength="13" NumberFormat-AllowRounding="true" Type="Number" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                        </telerik:RadNumericTextBox>
                                                    </td>
                                                </tr>
                                                <tr>
                                                    <td style="white-space: nowrap">
                                                        <asp:Label ID="lblSig2" runat="server" Text="Signature 2"></asp:Label>
                                                    </td>
                                                    <td>
                                                        <telerik:RadComboBox ID="rcbSig2" runat="server" DataSourceID="sdsSignatures" DataTextField="name"
                                                            DataValueField="sig_id" DropDownWidth="400px" HighlightTemplatedItems="true"
                                                            MarkFirstMatch="true" EmptyMessage="Select" Filter="StartsWith" OnClientKeyPressing="OnClientKeyPressing">
                                                            <HeaderTemplate>
                                                                <table width="400px">
                                                                    <tr>
                                                                        <td style="width: 200px;" align="left">
                                                                            <asp:Label ID="lblHdrName" runat="server" Text="Name"></asp:Label>
                                                                        </td>
                                                                        <td style="width: 180px;" align="left">
                                                                            <asp:Label ID="lblHdrFileName" runat="server" Text="File Name"></asp:Label>
                                                                        </td>
                                                                    </tr>
                                                                </table>
                                                            </HeaderTemplate>
                                                            <ItemTemplate>
                                                                <table width="400px">
                                                                    <tr>
                                                                        <td style="width: 200px;">
                                                                            <asp:Label ID="lblName" runat="server" SkinID="NoBold" Width="200px"></asp:Label>
                                                                        </td>
                                                                        <td style="width: 180px;">
                                                                            <asp:Label ID="lblFileName" runat="server" SkinID="NoBold" Width="180px"></asp:Label>
                                                                        </td>
                                                                    </tr>
                                                                </table>
                                                            </ItemTemplate>
                                                        </telerik:RadComboBox>
                                                    </td>
                                                    <td style="white-space: nowrap">
                                                        <asp:Label ID="lblAccntTyp" runat="server" Text="Account Type"></asp:Label>
                                                    </td>
                                                    <td>
                                                        <telerik:RadComboBox ID="rcbAccntType" runat="server" Filter="StartsWith" OnClientKeyPressing="OnClientKeyPressing"
                                                            MarkFirstMatch="true">
                                                            <Items>
                                                                <telerik:RadComboBoxItem Text="CHECKING" Value="CHECKING" />
                                                                <telerik:RadComboBoxItem Text="CREDITCARD" Value="CREDITCARD" />
                                                            </Items>
                                                        </telerik:RadComboBox>
                                                        <asp:Label ID="lblrfvAccntTyp" runat="server" Text="*" ForeColor="red"></asp:Label>
                                                        <br />
                                                        <asp:RequiredFieldValidator ID="rfvAccntTyp" Display="Dynamic" runat="server" ControlToValidate="rcbAccntType"
                                                            ErrorMessage="Please select Account Type" ForeColor="Red" ValidationGroup="vgBanks"></asp:RequiredFieldValidator>
                                                    </td>
                                                    <td style="white-space: nowrap">
                                                        <asp:Label ID="lblInterBnkCode" runat="server" Text="Inter Bnk Acc Code"></asp:Label>
                                                    </td>
                                                    <td>
                                                        <telerik:RadTextBox ID="rtbInterBnkCode" runat="server" MaxLength="10" Style="text-transform: uppercase"
                                                            BorderColor="Black" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                        </telerik:RadTextBox>
                                                    </td>
                                                </tr>
                                                <tr>
                                                    <td colspan="6" align="left" style="height: 40px; vertical-align: middle">
                                                        <asp:Label ID="lblCrd" runat="server" Text="Credit Card Info" BorderColor="Black"></asp:Label>
                                                    </td>
                                                </tr>
                                                <tr>
                                                    <td style="width: 12%;">
                                                        <asp:Label ID="lblType" runat="server" Text="Type"></asp:Label>
                                                    </td>
                                                    <td style="width: 17%;">
                                                        <telerik:RadComboBox ID="rcbType" runat="server" Filter="StartsWith" MarkFirstMatch="true"
                                                            OnClientKeyPressing="OnClientKeyPressing" EmptyMessage="Select">
                                                            <Items>
                                                                <telerik:RadComboBoxItem runat="server" Text="MASTER" Value="MASTER" />
                                                                <telerik:RadComboBoxItem runat="server" Text="VISA" Value="VISA" />
                                                                <telerik:RadComboBoxItem runat="server" Text="AMEX" Value="AMEX" />
                                                                <telerik:RadComboBoxItem runat="server" Text="DISCOVER" Value="DISCOVER" />
                                                            </Items>
                                                        </telerik:RadComboBox>
                                                    </td>
                                                    <td style="width: 11%;">
                                                        <asp:Label ID="lblNumber" runat="server" Text="Number"></asp:Label>
                                                    </td>
                                                    <td style="width: 17%;">
                                                        <telerik:RadTextBox ID="rtbNumber" runat="server" Style="text-transform: uppercase"
                                                            MaxLength="20" Resize="None" BorderColor="Black" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                        </telerik:RadTextBox>
                                                    </td>
                                                    <td style="width: 14%;">
                                                        <asp:Label ID="lblExpDate" runat="server" Text="Exp Date"></asp:Label>
                                                    </td>
                                                    <td>
                                                        <telerik:RadDatePicker ID="rdpExpDate" BorderColor="Black" runat="server" Culture="en-US"
                                                            Width="100px" MaxDate="01-01-3000" MinDate="01-01-1800" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                            <DateInput ID="diExpDate" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy">
                                                            </DateInput>
                                                        </telerik:RadDatePicker>
                                                    </td>
                                                </tr>
                                                <tr>
                                                    <td style="width: 114px;">
                                                        <asp:Label ID="lblNameOnCard" runat="server" Text="Name On Card"></asp:Label>
                                                    </td>
                                                    <td style="width: 173px;">
                                                        <telerik:RadTextBox ID="rtbNameOnCard" runat="server" MaxLength="80" Resize="None"
                                                            Style="text-transform: uppercase" BorderColor="Black" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                        </telerik:RadTextBox>
                                                    </td>
                                                    <td style="width: 106px;">
                                                        <asp:Label ID="lblSec" runat="server" Text="Sec"></asp:Label>
                                                    </td>
                                                    <td style="width: 181px;">
                                                        <telerik:RadTextBox ID="rtbSec" runat="server" Style="text-transform: uppercase"
                                                            MaxLength="10" Resize="None" BorderColor="Black" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                        </telerik:RadTextBox>
                                                    </td>
                                                    <td style="width: 134px;">
                                                        <asp:Label ID="lblZip" runat="server" Text="Zip"></asp:Label>
                                                    </td>
                                                    <td>
                                                        <telerik:RadTextBox ID="rtbZip" Style="text-transform: uppercase" runat="server"
                                                            Width="74px" MaxLength="5" Resize="None" BorderColor="Black" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                        </telerik:RadTextBox>
                                                    </td>
                                                </tr>
                                                <tr>
                                                    <td style="width: 114px;">
                                                        <asp:Label ID="lblAddress" runat="server" Text="Address"></asp:Label>
                                                    </td>
                                                    <td colspan="3">
                                                        <telerik:RadTextBox ID="rtbAddress" runat="server" Style="text-transform: uppercase"
                                                            MaxLength="80" Resize="None" BorderColor="Black" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                            Width="148%">
                                                        </telerik:RadTextBox>
                                                    </td>
                                                </tr>
                                            </table>
                                        </EmptyDataTemplate>
                                        <InsertItemTemplate>
                                            <table id="tblBnkAccounts" runat="server" width="100%">
                                                <tr style="white-space: nowrap">
                                                    <td rowspan="9" valign="top" style="width: 4%">
                                                        <asp:ImageButton ID="imgbtnFind" runat="server" ImageUrl="~/Picture/FindImage.jpg"
                                                            Width="20px" Height="20px" OnClientClick="return imgbtnFind_OnClientClick(this)" />&nbsp;
                                                    <asp:ImageButton ID="imgAdd" runat="server" ImageUrl="~/Picture/AddRecord.gif" ToolTip="Add Bank Account"
                                                        Width="18px" Height="18px" CommandName="InitInsert" OnClick="imgAdd_OnClick" />
                                                    </td>
                                                    <td style="white-space: nowrap">
                                                        <asp:Label ID="lblBankCode" runat="server" Text="Bank Code"></asp:Label>
                                                    </td>
                                                    <td>
                                                        <telerik:RadTextBox ID="rtbBankCode" MaxLength="10" Text='<%# Bind("BNK_ACC_CODE") %>'
                                                            runat="server" Style="text-transform: uppercase" BorderColor="Black" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                        </telerik:RadTextBox>
                                                        <asp:Label ID="lblrfvBnkCode" runat="server" Text="*" ForeColor="red"></asp:Label>
                                                        <br />
                                                        <asp:RequiredFieldValidator ID="rfvBnkCode" Display="Dynamic" runat="server" ControlToValidate="rtbBankCode"
                                                            ErrorMessage="Please enter Bank Code" ForeColor="Red"
                                                            ValidationGroup="vgBanks"></asp:RequiredFieldValidator>
                                                    </td>
                                                    <td style="white-space: nowrap">
                                                        <asp:Label ID="lblDescription" runat="server" Text="Description"></asp:Label>
                                                    </td>
                                                    <td>
                                                        <telerik:RadTextBox ID="rtbDescription" runat="server" Text='<%# Bind("DESCRIPTION") %>'
                                                            MaxLength="60" Style="text-transform: uppercase" BorderColor="Black" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                        </telerik:RadTextBox>
                                                        <asp:Label ID="lblRfvDesc" runat="server" Text="*" ForeColor="red"></asp:Label>
                                                        <br />
                                                        <asp:RequiredFieldValidator ID="rfvDesc" Display="Dynamic" runat="server" ControlToValidate="rtbDescription"
                                                            ErrorMessage="Please enter Description" ForeColor="Red"
                                                            ValidationGroup="vgBanks"></asp:RequiredFieldValidator>
                                                    </td>
                                                    <td style="white-space: nowrap">
                                                        <asp:Label ID="lblAccountNo" runat="server" Text="Account Number"></asp:Label>
                                                    </td>
                                                    <td>
                                                        <telerik:RadTextBox ID="rtbAccountNo" runat="server" Text='<%# Bind("BNK_ACC_NUM") %>'
                                                            MaxLength="20" Style="text-transform: uppercase" BorderColor="Black" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                        </telerik:RadTextBox>
                                                        <asp:Label ID="lblrfvAccntNum" runat="server" Text="*" ForeColor="red"></asp:Label>
                                                        <br />
                                                        <asp:RequiredFieldValidator ID="rfvAccntNum" runat="server" Display="Dynamic" ControlToValidate="rtbAccountNo"
                                                            ErrorMessage="Please enter Account Number" ForeColor="Red"
                                                            ValidationGroup="vgBanks"></asp:RequiredFieldValidator>
                                                    </td>
                                                </tr>
                                                <tr>
                                                    <td style="white-space: nowrap">
                                                        <asp:Label ID="lblLastChkNo" runat="server" Text="Last Check Num"></asp:Label>
                                                    </td>
                                                    <td>
                                                        <telerik:RadNumericTextBox ID="rtbLastChkNo" runat="server" Text='<%# Bind("LAST_CHK_NUM") %>'
                                                            MaxLength="20" BorderColor="Black" NumberFormat-DecimalDigits="0" NumberFormat-GroupSeparator=""
                                                            ClientEvents-OnKeyPress="RestrictEnterKey">
                                                        </telerik:RadNumericTextBox>
                                                        <asp:Label ID="lblrfvLastChkNum" runat="server" Text="*" ForeColor="red"></asp:Label>
                                                        <br />
                                                        <asp:RequiredFieldValidator ID="rfvLastChkNum" Display="Dynamic" runat="server" ControlToValidate="rtbLastChkNo"
                                                            ErrorMessage="Please enter Last Chk Num" ForeColor="Red"
                                                            ValidationGroup="vgBanks"></asp:RequiredFieldValidator>
                                                    </td>
                                                    <td style="white-space: nowrap">
                                                        <asp:Label ID="lblPayment" runat="server" Text="Payment Grouping"></asp:Label>
                                                    </td>
                                                    <td>
                                                        <telerik:RadComboBox ID="rcbPymntGrpng" runat="server" SelectedValue='<%# Bind("PAYMENT_GROUPING_OPTION") %>'
                                                            Filter="StartsWith" MarkFirstMatch="true" OnClientKeyPressing="OnClientKeyPressing">
                                                            <Items>
                                                                <telerik:RadComboBoxItem Text="Can Not Cross Group/Div" Value="GROUP_DIV" />
                                                                <telerik:RadComboBoxItem Text="Cross Group/Div" Value="NONE" />
                                                                <telerik:RadComboBoxItem Text="Cross Div, Not Groups" Value="GROUP_ONLY" />
                                                            </Items>
                                                        </telerik:RadComboBox>
                                                        <asp:Label ID="lblrfvPymntGrp" runat="server" Text="*" ForeColor="red"></asp:Label>
                                                        <br />
                                                        <asp:RequiredFieldValidator ID="rfvPymntGrpng" runat="server" Display="Dynamic" ControlToValidate="rcbPymntGrpng"
                                                            ErrorMessage="Please select Payment Grouping" ForeColor="Red"
                                                            ValidationGroup="vgBanks"></asp:RequiredFieldValidator>
                                                    </td>
                                                    <td style="white-space: nowrap">
                                                        <asp:Label ID="lblChkNum" runat="server" Text="Chk Num Format Width"></asp:Label>
                                                    </td>
                                                    <td style="white-space: nowrap">
                                                        <telerik:RadNumericTextBox ID="rtbChkNum" MaxLength="2" runat="server" Text='<%# Bind("CHECK_NUM_FORMAT_WIDTH") %>'
                                                            BorderColor="Black" NumberFormat-DecimalDigits="0" MaxValue="10" Width="30%"
                                                            MinValue="6" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                        </telerik:RadNumericTextBox>
                                                        <asp:Label ID="lblrfvChkNum" runat="server" Text="*" ForeColor="red"></asp:Label>
                                                        <asp:CheckBox ID="cbReconcile" runat="server" Text="Reconcile?" Checked='<%# IIf(Eval("RECONCILIATION_FLAG") = "Y", "True", "False") %>' />
                                                    </td>
                                                </tr>
                                                <tr>
                                                    <td style="white-space: nowrap">
                                                        <asp:Label ID="lblFraction" runat="server" Text="Fraction Number"></asp:Label>
                                                    </td>
                                                    <td>
                                                        <telerik:RadTextBox ID="rtbFractionNum" runat="server" Text='<%# Bind("ROUTING_NUMBER") %>'
                                                            Style="text-transform: uppercase" BorderColor="Black" MaxLength="40" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                        </telerik:RadTextBox>
                                                        <asp:Label ID="lblrfvFrac" runat="server" Text="*" ForeColor="red"></asp:Label>
                                                        <br />
                                                        <asp:RequiredFieldValidator ID="rfvFraction" runat="server" Display="Dynamic" ControlToValidate="rtbFractionNum"
                                                            ErrorMessage="Please enter Fraction Number" ForeColor="Red"
                                                            ValidationGroup="vgBanks"></asp:RequiredFieldValidator>
                                                    </td>
                                                    <td style="white-space: nowrap">
                                                        <asp:Label ID="lblABA" runat="server" Text="ABA/ Routing"></asp:Label>
                                                    </td>
                                                    <td>
                                                        <telerik:RadTextBox ID="rtbABA" runat="server" Text='<%# Bind("ABA_NUMBER") %>' MaxLength="40"
                                                            BorderColor="Black" Style="text-transform: uppercase" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                        </telerik:RadTextBox>
                                                    </td>
                                                    <td style="white-space: nowrap">
                                                        <asp:Label ID="lblAccntName" runat="server" Text="Account Name"></asp:Label>
                                                    </td>
                                                    <td>
                                                        <telerik:RadTextBox ID="rtbAccntName" runat="server" Text='<%# Bind("BNK_ACC_NAME") %>'
                                                            MaxLength="40" Style="text-transform: uppercase" BorderColor="Black" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                        </telerik:RadTextBox>
                                                    </td>
                                                </tr>
                                                <tr>
                                                    <td style="white-space: nowrap">
                                                        <asp:Label ID="lblAccntDesc" runat="server" Text="Account Description"></asp:Label>
                                                    </td>
                                                    <td>
                                                        <telerik:RadTextBox ID="rtbAccntDesc" runat="server" Text='<%# Bind("BNK_ACC_DESC") %>'
                                                            MaxLength="40" BorderColor="Black" Style="text-transform: uppercase" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                        </telerik:RadTextBox>
                                                    </td>
                                                    <td style="white-space: nowrap">
                                                        <asp:Label ID="lblsig1" runat="server" Text="Signature 1"></asp:Label>
                                                    </td>
                                                    <td>
                                                        <telerik:RadComboBox ID="rcbSignature" runat="server" DataSourceID="sdsSignatures"
                                                            DataTextField="name" DataValueField="sig_id" DropDownWidth="400px" HighlightTemplatedItems="true"
                                                            MarkFirstMatch="true" EmptyMessage="Select" SelectedValue='<%# Bind("SIG_ID_1") %>'
                                                            Filter="StartsWith" OnClientKeyPressing="OnClientKeyPressing">
                                                            <HeaderTemplate>
                                                                <table width="400px">
                                                                    <tr>
                                                                        <td style="width: 200px;" align="left">
                                                                            <asp:Label ID="lblHdrName" runat="server" Text="Name"></asp:Label>
                                                                        </td>
                                                                        <td style="width: 180px;" align="left">
                                                                            <asp:Label ID="lblHdrFileName" runat="server" Text="File Name"></asp:Label>
                                                                        </td>
                                                                    </tr>
                                                                </table>
                                                            </HeaderTemplate>
                                                            <ItemTemplate>
                                                                <table width="400px">
                                                                    <tr>
                                                                        <td style="width: 200px;">
                                                                            <asp:Label ID="lblName" runat="server" SkinID="NoBold" Width="200px" Text='<%# Eval("name") %>'></asp:Label>
                                                                        </td>
                                                                        <td style="width: 180px;">
                                                                            <asp:Label ID="lblFileName" runat="server" SkinID="NoBold" Width="180px" Text='<%# Eval("file_name") %>'></asp:Label>
                                                                        </td>
                                                                    </tr>
                                                                </table>
                                                            </ItemTemplate>
                                                        </telerik:RadComboBox>
                                                    </td>
                                                    <td style="white-space: nowrap">
                                                        <asp:Label ID="lblThresoldAmt" runat="server" Text="Threshold Amount"></asp:Label>
                                                    </td>
                                                    <td>
                                                        <telerik:RadNumericTextBox ID="rtbThresoldAmt" runat="server" BorderColor="Black"
                                                            Text='<%# Bind("THRESHOLD_AMT") %>' MaxLength="13" NumberFormat-AllowRounding="true"
                                                            Type="Number" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                        </telerik:RadNumericTextBox>
                                                    </td>
                                                </tr>
                                                <tr>
                                                    <td style="white-space: nowrap">
                                                        <asp:Label ID="lblSig2" runat="server" Text="Signature 2"></asp:Label>
                                                    </td>
                                                    <td>
                                                        <telerik:RadComboBox ID="rcbSig2" runat="server" DataSourceID="sdsSignatures" DataTextField="name"
                                                            DataValueField="sig_id" DropDownWidth="400px" HighlightTemplatedItems="true"
                                                            MarkFirstMatch="true" EmptyMessage="Select" SelectedValue='<%# Bind("SIG_ID_2") %>'
                                                            Filter="StartsWith" OnClientKeyPressing="OnClientKeyPressing">
                                                            <HeaderTemplate>
                                                                <table width="400px">
                                                                    <tr>
                                                                        <td style="width: 200px;" align="left">
                                                                            <asp:Label ID="lblHdrName" runat="server" Text="Name"></asp:Label>
                                                                        </td>
                                                                        <td style="width: 180px;" align="left">
                                                                            <asp:Label ID="lblHdrFileName" runat="server" Text="File Name"></asp:Label>
                                                                        </td>
                                                                    </tr>
                                                                </table>
                                                            </HeaderTemplate>
                                                            <ItemTemplate>
                                                                <table width="400px">
                                                                    <tr>
                                                                        <td style="width: 200px;">
                                                                            <asp:Label ID="lblName" runat="server" SkinID="NoBold" Width="200px" Text='<%# Eval("name") %>'></asp:Label>
                                                                        </td>
                                                                        <td style="width: 180px;">
                                                                            <asp:Label ID="lblFileName" runat="server" SkinID="NoBold" Width="180px" Text='<%# Eval("file_name") %>'></asp:Label>
                                                                        </td>
                                                                    </tr>
                                                                </table>
                                                            </ItemTemplate>
                                                        </telerik:RadComboBox>
                                                    </td>
                                                    <td style="white-space: nowrap">
                                                        <asp:Label ID="lblAccntTyp" runat="server" Text="Account Type"></asp:Label>
                                                    </td>
                                                    <td>
                                                        <telerik:RadComboBox ID="rcbAccntType" runat="server" SelectedValue='<%# Bind("ACCOUNT_TYPE") %>'
                                                            Filter="StartsWith" MarkFirstMatch="true" OnClientKeyPressing="OnClientKeyPressing">
                                                            <Items>
                                                                <telerik:RadComboBoxItem Text="CHECKING" Value="CHECKING" />
                                                                <telerik:RadComboBoxItem Text="CREDITCARD" Value="CREDITCARD" />
                                                            </Items>
                                                        </telerik:RadComboBox>
                                                        <asp:Label ID="lblrfvAccntTyp" runat="server" Text="*" ForeColor="red"></asp:Label>
                                                        <br />
                                                        <asp:RequiredFieldValidator ID="rfvAccntTyp" Display="Dynamic" runat="server" ControlToValidate="rcbAccntType"
                                                            ErrorMessage="Please select Account Type" ForeColor="Red" ValidationGroup="vgBanks"></asp:RequiredFieldValidator>
                                                    </td>
                                                    <td style="white-space: nowrap">
                                                        <asp:Label ID="lblInterBnkCode" runat="server" Text="Inter Bnk Acc Code"></asp:Label>
                                                    </td>
                                                    <td>
                                                        <telerik:RadTextBox ID="rtbInterBnkCode" runat="server" Text='<%# Bind("INTERFACE_BNK_ACC_CODE") %>'
                                                            MaxLength="10" Style="text-transform: uppercase" BorderColor="Black" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                        </telerik:RadTextBox>
                                                    </td>
                                                </tr>
                                                <tr>
                                                    <td colspan="6" align="left" style="height: 40px; vertical-align: middle">
                                                        <asp:Label ID="lblCrd" runat="server" Text="Credit Card Info" BorderColor="Black"></asp:Label>
                                                    </td>
                                                </tr>
                                                <tr>
                                                    <td style="width: 12%;">
                                                        <asp:Label ID="lblType" runat="server" Text="Type"></asp:Label>
                                                    </td>
                                                    <td style="width: 17%;">
                                                        <telerik:RadComboBox ID="rcbType" runat="server" SelectedValue='<%# Bind("CC_TYPE") %>'
                                                            Filter="StartsWith" MarkFirstMatch="true" EmptyMessage="Select" OnClientKeyPressing="OnClientKeyPressing">
                                                            <Items>
                                                                <telerik:RadComboBoxItem runat="server" Text="MASTER" Value="MASTER" />
                                                                <telerik:RadComboBoxItem runat="server" Text="VISA" Value="VISA" />
                                                                <telerik:RadComboBoxItem runat="server" Text="AMEX" Value="AMEX" />
                                                                <telerik:RadComboBoxItem runat="server" Text="DISCOVER" Value="DISCOVER" />
                                                            </Items>
                                                        </telerik:RadComboBox>
                                                    </td>
                                                    <td style="width: 11%;">
                                                        <asp:Label ID="lblNumber" runat="server" Text="Number"></asp:Label>
                                                    </td>
                                                    <td style="width: 17%;">
                                                        <telerik:RadTextBox ID="rtbNumber" runat="server" Style="text-transform: uppercase"
                                                            Text='<%# Bind("CC_NUMBER") %>' MaxLength="20" Resize="None" BorderColor="Black"
                                                            ClientEvents-OnKeyPress="RestrictEnterKey">
                                                        </telerik:RadTextBox>
                                                    </td>
                                                    <td style="width: 14%;">
                                                        <asp:Label ID="lblExpDate" runat="server" Text="Exp Date"></asp:Label>
                                                    </td>
                                                    <td>
                                                        <telerik:RadDatePicker ID="rdpExpDate" BorderColor="Black" runat="server" Culture="en-US"
                                                            Width="100px" MaxDate="01-01-3000" DbSelectedDate='<%# Bind("CC_EXPIRY_DATE", "{0:MM-dd-yyyy}") %>'
                                                            MinDate="01-01-1800" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                            <DateInput ID="diExpDate" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy">
                                                            </DateInput>
                                                        </telerik:RadDatePicker>
                                                    </td>
                                                </tr>
                                                <tr>
                                                    <td style="width: 114px;">
                                                        <asp:Label ID="lblNameOnCard" runat="server" Text="Name On Card"></asp:Label>
                                                    </td>
                                                    <td style="width: 173px;">
                                                        <telerik:RadTextBox ID="rtbNameOnCard" runat="server" Text='<%# Bind("CC_NAME_ON_CARD") %>'
                                                            MaxLength="80" Resize="None" Style="text-transform: uppercase" BorderColor="Black"
                                                            ClientEvents-OnKeyPress="RestrictEnterKey">
                                                        </telerik:RadTextBox>
                                                    </td>
                                                    <td style="width: 106px;">
                                                        <asp:Label ID="lblSec" runat="server" Text="Sec"></asp:Label>
                                                    </td>
                                                    <td style="width: 181px;">
                                                        <telerik:RadTextBox ID="rtbSec" runat="server" Text='<%# Bind("CC_SECURITY_CODE") %>'
                                                            Style="text-transform: uppercase" MaxLength="10" Resize="None" BorderColor="Black"
                                                            ClientEvents-OnKeyPress="RestrictEnterKey">
                                                        </telerik:RadTextBox>
                                                    </td>
                                                    <td style="width: 134px;">
                                                        <asp:Label ID="lblZip" runat="server" Text="Zip"></asp:Label>
                                                    </td>
                                                    <td>
                                                        <telerik:RadTextBox ID="rtbZip" Style="text-transform: uppercase" runat="server"
                                                            Width="74px" MaxLength="5" Text='<%# Bind("CC_ZIP") %>' Resize="None" BorderColor="Black"
                                                            ClientEvents-OnKeyPress="RestrictEnterKey">
                                                        </telerik:RadTextBox>
                                                    </td>
                                                </tr>
                                                <tr>
                                                    <td style="width: 114px;">
                                                        <asp:Label ID="lblAddress" runat="server" Text="Address"></asp:Label>
                                                    </td>
                                                    <td colspan="3">
                                                        <telerik:RadTextBox ID="rtbAddress" runat="server" Text='<%# Bind("CC_BILLING_ADDRESS") %>'
                                                            Style="text-transform: uppercase" MaxLength="80" Resize="None" BorderColor="Black"
                                                            ClientEvents-OnKeyPress="RestrictEnterKey" Width="148%">
                                                        </telerik:RadTextBox>
                                                    </td>
                                                </tr>
                                            </table>
                                            <table width="100%">
                                                <tr>
                                                    <td align="center" width="100%">
                                                        <telerik:RadButton ID="btnInsert" runat="server" Text="Save" CommandName="PerformInsert"
                                                            ToolTip="Save" CausesValidation="true" ValidationGroup="vgBanks">
                                                        </telerik:RadButton>
                                                        <telerik:RadButton ID="btnCancel" runat="server" Text="Cancel" CommandName="Cancel"
                                                            ToolTip="Cancel" CausesValidation="true">
                                                        </telerik:RadButton>
                                                    </td>
                                                </tr>
                                            </table>
                                        </InsertItemTemplate>
                                    </telerik:RadDataForm>
                                </td>
                            </tr>
                        </table>
                        <asp:EntityDataSource ID="edsBankAccnt" runat="server" DefaultContainerName="AdmClaimsEntities"
                            EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                            AutoGenerateWhereClause="false" EntitySetName="BANK_ACCOUNTS" Include="ADDRESSES">
                            <InsertParameters>
                                <asp:Parameter DbType="String" Name="RECONCILIATION_FLAG" DefaultValue="N" />
                                <asp:Parameter DbType="String" Name="POSITIVE_PAY_FLAG" DefaultValue="N" />
                                <asp:Parameter DbType="String" Name="DEFAULT_MAIL_FLAG" DefaultValue="N" />
                            </InsertParameters>
                            <UpdateParameters>
                                <asp:Parameter DbType="String" Name="RECONCILIATION_FLAG" />
                                <asp:Parameter DbType="String" Name="POSITIVE_PAY_FLAG" DefaultValue="N" />
                                <asp:Parameter DbType="String" Name="DEFAULT_MAIL_FLAG" DefaultValue="N" />
                            </UpdateParameters>
                        </asp:EntityDataSource>
                        <asp:SqlDataSource ID="sdsSignatures" runat="server" ProviderName="System.Data.OracleClient"
                            SelectCommand="SELECT
	                                            sig_id
	                                            , name
	                                            , file_name
                                            FROM
                                            	signatures
                                            Order By
                                            	name"></asp:SqlDataSource>
                        <table runat="server">
                            <tr>
                                <td>
                                    <telerik:RadTabStrip ID="rtsBnkAccnt" runat="server" MultiPageID="rmpBnkAccnt">
                                        <Tabs>
                                            <telerik:RadTab Text="Address" runat="server" PageViewID="rpvAddress" Value="Address"
                                                Selected="true" PostBack="true">
                                            </telerik:RadTab>
                                            <telerik:RadTab Text="ACH Agreements" PageViewID="rpvACHAgreements" Value="ACHAgreements"
                                                runat="server" PostBack="true">
                                            </telerik:RadTab>
                                        </Tabs>
                                    </telerik:RadTabStrip>
                                </td>
                            </tr>
                            <tr>
                                <td>
                                    <telerik:RadMultiPage ID="rmpBnkAccnt" runat="server" SelectedIndex="0">
                                        <telerik:RadPageView ID="rpvAddress" runat="server">
                                            <UC:ucAddress ID="ucAddress" runat="server" />
                                        </telerik:RadPageView>
                                        <telerik:RadPageView ID="rpvACHAgreements" runat="server">
                                            <telerik:RadGrid ID="rgACHAgreements" runat="server" GridLines="None" Width="100%" AllowSorting="true" GroupPanelPosition="Top" ResolvedRenderMode="Classic" AutoGenerateColumns="false"
                                                EnableViewState="false" AllowFilteringByColumn="true">
                                                <ClientSettings EnablePostBackOnRowClick="false">
                                                    <ClientEvents OnGridCreated="rgACHAgreements_OnGridCreated" OnCommand="rgACHAgreements_OnCommand" />
                                                    <Scrolling AllowScroll="true" UseStaticHeaders="true" FrozenColumnsCount="5" />
                                                    <Selecting AllowRowSelect="true" />
                                                </ClientSettings>
                                                <MasterTableView AutoGenerateColumns="false" CommandItemDisplay="Top" ClientDataKeyNames=" ach_agr_id, bnk_acc_id, irs_payee_id, bank_name, account_type, routing_number, account_number,tax_id, effective_date, termination_date, 
                                                          bank_street_address, bank_city, bank_state, bank_zip, bank_phone_num, bank_contact_person, contact, contact_email, contact_phone_num, comments"
                                                    AllowSorting="true" AllowMultiColumnSorting="true">
                                                    <CommandItemSettings AddNewRecordText="Add Bank" RefreshText="" />
                                                    <NoRecordsTemplate>
                                                        No records to display
                                                    </NoRecordsTemplate>
                                                    <CommandItemTemplate>
                                                        <table id="tblBankCmItmTmplte" runat="server" width="100%" style="table-layout: fixed;">
                                                            <tr>
                                                                <td style="width: 20px">
                                                                    <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                                        ToolTip="Add ACH Agreements" CommandName="InitInsert" OnClientClick="return addACHAgreements_OnClientClick (this);" />
                                                                </td>
                                                                <td style="white-space: nowrap">
                                                                    <asp:LinkButton ID="addACHAgreements" runat="server" Text="Add ACH Agreements" ForeColor="White"
                                                                        CommandName="InitInsert" OnClientClick="return addACHAgreements_OnClientClick (this);"></asp:LinkButton>
                                                                </td>
                                                                <td align="right" style="white-space: nowrap; width: 70px;">
                                                                    <asp:LinkButton ID="lnkACHClearFilter" runat="server" Text="Clear Filter"
                                                                        OnClientClick="return lnkACHClearFilter_OnClientClick(this);"></asp:LinkButton>
                                                                </td>
                                                                <td align="right" style="white-space: nowrap; width: 63px;">
                                                                    <asp:LinkButton ID="lnkACHShowFilter" runat="server" Text="Show Filter"
                                                                        OnClientClick="return lnkACHShowFilter_OnClientClick(this);"></asp:LinkButton>
                                                                </td>
                                                                <td align="right" width="20px" style="white-space: nowrap">
                                                                    <asp:ImageButton ID="imgRefreshACH" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                        Width="18px" Height="18px" ToolTip="Refresh" OnClientClick="return imgRefreshACH_OnClientClick (this);" />
                                                                </td>
                                                            </tr>
                                                        </table>
                                                    </CommandItemTemplate>
                                                    <Columns>
                                                        <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="EditACHAgreements">
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Width="50px" />
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Width="50px" />
                                                        </telerik:GridEditCommandColumn>
                                                        <telerik:GridTemplateColumn HeaderText="" FilterControlAltText="Filter column2 column" UniqueName="ATTACHBUTTON" AllowFiltering="false" Display="true">
                                                            <ItemTemplate>
                                                                <asp:ImageButton ID="imgACHAttachment" runat="server" ToolTip="Attachments" ImageUrl="~/Picture/paper_clip.png"
                                                                    CommandName="PlnAttachment" Width="18px" Height="18px" OnClientClick="return imgACHAttachment_onclick(this);" />
                                                            </ItemTemplate>
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="50px" />
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridBoundColumn DataField="bank_name" FilterControlAltText="Filter bank_name column" HeaderText="Bank Name" SortExpression="bank_name"
                                                            UniqueName="bank_name" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" FilterControlWidth="88%">
                                                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="top" Wrap="False"
                                                                Width="250px" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="top" Wrap="False" Width="250px" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="account_type" FilterControlAltText="Filter account_type column"
                                                            HeaderText="Account Type" SortExpression="account_type" UniqueName="account_type" CurrentFilterFunction="StartsWith"
                                                            AutoPostBackOnFilter="true" FilterControlWidth="80%">
                                                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="top" Wrap="False"
                                                                Width="120px" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="top" Wrap="true" Width="120px" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="routing_number" FilterControlAltText="Filter routing_number column"
                                                            HeaderText="Routing Number" SortExpression="routing_number" UniqueName="routing_number" CurrentFilterFunction="StartsWith"
                                                            AutoPostBackOnFilter="true" FilterControlWidth="70%">
                                                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="top" Wrap="False"
                                                                Width="120px" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="top" Wrap="true" Width="120px" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="account_number" FilterControlAltText="Filter account_number column"
                                                            HeaderText="Account Number" SortExpression="account_number" UniqueName="account_number"
                                                            CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" FilterControlWidth="70%">
                                                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="top" Wrap="False"
                                                                Width="120px" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="top" Wrap="true" Width="120px" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="tax_id" FilterControlAltText="Filter tax_id column"
                                                            HeaderText="Tax ID" SortExpression="tax_id" UniqueName="tax_id"
                                                            CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" FilterControlWidth="70%">
                                                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="top" Wrap="False"
                                                                Width="120px" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="top" Wrap="true" Width="120px" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridDateTimeColumn DataField="effective_date" HeaderText="Effective Date"
                                                            DataFormatString="{0:MM-dd-yyyy}" FilterControlWidth="80%" HeaderStyle-Width="120px"
                                                            DataType="System.DateTime" PickerType="None" SortExpression="effective_date" FilterDateFormat="MM-dd-yyyy"
                                                            UniqueName="effective_date" ItemStyle-HorizontalAlign="Center" ItemStyle-VerticalAlign="Top"
                                                            ItemStyle-Width="120px" HeaderStyle-HorizontalAlign="Center" HeaderStyle-VerticalAlign="Top"
                                                            HeaderStyle-Font-Bold="true" CurrentFilterFunction="Equalto" AutoPostBackOnFilter="true">
                                                        </telerik:GridDateTimeColumn>
                                                        <telerik:GridDateTimeColumn DataField="termination_date" HeaderText="Termination Date"
                                                            DataFormatString="{0:MM-dd-yyyy}" FilterControlWidth="80%" HeaderStyle-Width="130px"
                                                            DataType="System.DateTime" PickerType="None" SortExpression="termination_date" FilterDateFormat="MM-dd-yyyy"
                                                            UniqueName="termination_date" ItemStyle-HorizontalAlign="Center" ItemStyle-VerticalAlign="Top"
                                                            ItemStyle-Width="130px" HeaderStyle-HorizontalAlign="Center" HeaderStyle-VerticalAlign="Top"
                                                            HeaderStyle-Font-Bold="true" CurrentFilterFunction="Equalto" AutoPostBackOnFilter="true">
                                                        </telerik:GridDateTimeColumn>
                                                        <telerik:GridBoundColumn DataField="bank_street_address" FilterControlAltText="Filter bank_street_address column"
                                                            HeaderText="Bank Street Address" SortExpression="bank_street_address" UniqueName="bank_street_address"
                                                            CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" FilterControlWidth="80%">
                                                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="top" Wrap="False"
                                                                Width="170px" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="top" Wrap="true" Width="170px" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="bank_city" FilterControlAltText="Filter bank_city column"
                                                            HeaderText="Bank City" SortExpression="bank_city" UniqueName="bank_city" CurrentFilterFunction="StartsWith"
                                                            AutoPostBackOnFilter="true" FilterControlWidth="70%">
                                                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="top" Wrap="False"
                                                                Width="100px" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="top" Wrap="true" Width="100px" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="bank_state" FilterControlAltText="Filter bank_state column"
                                                            HeaderText="Bank State" SortExpression="bank_state" UniqueName="bank_state" CurrentFilterFunction="StartsWith"
                                                            AutoPostBackOnFilter="true" FilterControlWidth="70%">
                                                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="top" Wrap="False"
                                                                Width="100px" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="top" Wrap="true" Width="100px" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="bank_zip" FilterControlAltText="Filter bank_zip column"
                                                            HeaderText="Bank ZIP" SortExpression="bank_zip" UniqueName="bank_zip" CurrentFilterFunction="StartsWith"
                                                            AutoPostBackOnFilter="true" FilterControlWidth="60%">
                                                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="top" Wrap="False"
                                                                Width="80px" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="top" Wrap="true" Width="80px" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="bank_phone_num" FilterControlAltText="Filter bank_phone_num column"
                                                            HeaderText="Bank Phone Number" SortExpression="bank_phone_num" UniqueName="bank_phone_num"
                                                            CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" FilterControlWidth="80%">
                                                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="top" Wrap="False"
                                                                Width="140px" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="top" Wrap="true" Width="140px" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="bank_contact_person" FilterControlAltText="Filter bank_contact_person column"
                                                            HeaderText="Bank Contact Person" SortExpression="bank_contact_person" UniqueName="bank_contact_person"
                                                            CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" FilterControlWidth="80%">
                                                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="top" Wrap="False"
                                                                Width="140px" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="top" Wrap="true" Width="140px" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="contact" FilterControlAltText="Filter contact column"
                                                            HeaderText="Client's Contact Person" SortExpression="contact" UniqueName="contact"
                                                            CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" FilterControlWidth="80%">
                                                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="top" Wrap="False"
                                                                Width="180px" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="top" Wrap="true" Width="180px" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="contact_email" FilterControlAltText="Filter contact_email column"
                                                            HeaderText="Client's Contact Email" SortExpression="contact_email" UniqueName="contact_email"
                                                            CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" FilterControlWidth="80%">
                                                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="top" Wrap="False"
                                                                Width="180px" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="top" Wrap="true" Width="180px" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="contact_phone_num" FilterControlAltText="Filter contact_phone_num column"
                                                            HeaderText="Client's Contact Number" SortExpression="contact_phone_num" UniqueName="contact_phone_num"
                                                            CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" FilterControlWidth="80%">
                                                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="top" Wrap="False"
                                                                Width="170px" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="top" Wrap="true" Width="170px" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="comments" FilterControlAltText="Filter comments column"
                                                            HeaderText="Comments" SortExpression="comments" UniqueName="comments" CurrentFilterFunction="StartsWith"
                                                            AutoPostBackOnFilter="true" FilterControlWidth="80%">
                                                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="top" Wrap="False"
                                                                Width="150px" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="top" Wrap="true" Width="150px" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" FilterControlAltText="Filter column column"
                                                            UniqueName="DeleteACHAgreements">
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                                                        </telerik:GridButtonColumn>
                                                    </Columns>
                                                </MasterTableView>
                                            </telerik:RadGrid>
                                            <telerik:RadWindow ID="rwACHAgreement" runat="server" Modal="true" VisibleStatusbar="false" KeepInScreenBounds="true"
                                                Behaviors="Move, Close" Title="Insurance Info" Width="1000px" Height="480px" OnClientClose="rwACHAgreement_OnClientClose">
                                                <ContentTemplate>
                                                    <fieldset id="fsFinInst" style="border-width: 2px; width: 930px;">
                                                        <legend>
                                                            <asp:Label ID="lblFinInst" runat="server" Text="[ Financial Institution Information ]" Font-Bold="true"
                                                                Font-Size="12px" Style="vertical-align: text-top;"></asp:Label>
                                                        </legend>
                                                        <table id="tblACHAgr" runat="server" width="100%" style="table-layout: fixed;">
                                                            <tr>
                                                                <td>
                                                                    <table width="720px" style="table-layout: fixed;">
                                                                        <tr>
                                                                            <td style="width: 80px" valign="top">
                                                                                <asp:Label ID="lblBankName" runat="server" Text="Bank Name"></asp:Label>
                                                                            </td>
                                                                            <td style="width: 210px" valign="top">
                                                                                <telerik:RadTextBox ID="rtbBankName" runat="server" MaxLength="40" Width="190px" ClientEvents-OnKeyPress="RestrictEnterKey" Style="text-transform: uppercase">
                                                                                </telerik:RadTextBox>
                                                                                <asp:Label ID="lblManName" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                                                <br />
                                                                                <asp:RequiredFieldValidator ID="rfvBankName" runat="server" ControlToValidate="rtbBankName"
                                                                                    Display="Dynamic" ErrorMessage="Please enter Name" ForeColor="Red" ValidationGroup="vgBank"></asp:RequiredFieldValidator>
                                                                            </td>
                                                                            <td style="width: 80px" valign="top" nowrap="nowrap">
                                                                                <asp:Label ID="lblAccType" runat="server" Text="Account Type"></asp:Label>
                                                                            </td>
                                                                            <td style="width: 210px; padding-left: 15px;" valign="top">
                                                                                <telerik:RadComboBox ID="rcbAccType" runat="server" MarkFirstMatch="true" MaxLength="10" Filter="StartsWith" HighlightTemplatedItems="true"
                                                                                    ChangeTextOnKeyBoardNavigation="true" AppendDataBoundItems="true" DropDownWidth="150px" Width="90%" EnableLoadOnDemand="true">
                                                                                    <Items>
                                                                                        <telerik:RadComboBoxItem Text="CHECKING" Value="CHECKING" Selected="true" />
                                                                                        <telerik:RadComboBoxItem Text="SAVING" Value="SAVING" />
                                                                                    </Items>
                                                                                </telerik:RadComboBox>
                                                                                <asp:Label ID="lblManAccType" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                                                <br />
                                                                                <asp:RequiredFieldValidator ID="rfvAccType" runat="server" ControlToValidate="rcbAccType"
                                                                                    Display="Dynamic" ErrorMessage="Please select Account Type" ForeColor="Red" ValidationGroup="vgBank"></asp:RequiredFieldValidator>
                                                                            </td>
                                                                            <td style="width: 80px; padding-left: 15px;" valign="top">
                                                                                <asp:Label ID="lblRoutingNumber" runat="server" Text="Routing Number"></asp:Label>
                                                                            </td>
                                                                            <td style="width: 210px" valign="top">
                                                                                <telerik:RadTextBox ID="rtbRoutingNumber" NumberFormat-DecimalDigits="0" NumberFormat-GroupSeparator="" runat="server"
                                                                                    ClientEvents-OnKeyPress="RestrictEnterKey" MaxLength="9" Width="190px" Style="text-transform: uppercase">
                                                                                </telerik:RadTextBox>
                                                                                <asp:Label ID="lblManRoutingNumber" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                                                <br />
                                                                                <asp:RequiredFieldValidator ID="rfvRoutingNumber" runat="server" ControlToValidate="rtbRoutingNumber"
                                                                                    Display="Dynamic" ErrorMessage="Please enter Routing Number" ForeColor="Red" ValidationGroup="vgBank"></asp:RequiredFieldValidator>
                                                                            </td>
                                                                        </tr>
                                                                    </table>
                                                                </td>
                                                            </tr>
                                                            <tr>
                                                                <td>
                                                                    <table width="720px" style="table-layout: fixed;">
                                                                        <tr>
                                                                            <td style="width: 80px" valign="top">
                                                                                <asp:Label ID="lblAccNumber" runat="server" Text="Account Number"></asp:Label>
                                                                            </td>
                                                                            <td style="width: 210px;" valign="top">
                                                                                <telerik:RadTextBox ID="rtbAccNumber" MaxLength="20" NumberFormat-DecimalDigits="0" NumberFormat-GroupSeparator="" runat="server"
                                                                                    ClientEvents-OnKeyPress="RestrictEnterKey" Width="190px" Style="text-transform: uppercase">
                                                                                </telerik:RadTextBox>
                                                                                <asp:Label ID="lblManAccNumber" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                                                <br />
                                                                                <asp:RequiredFieldValidator ID="rfvAccNumber" runat="server" ControlToValidate="rtbAccNumber"
                                                                                    Display="Dynamic" ErrorMessage="Please enter Account Number" ForeColor="Red" ValidationGroup="vgBank"></asp:RequiredFieldValidator>
                                                                            </td>
                                                                            <td style="width: 80px" valign="top">
                                                                                <asp:Label ID="lblTaxID" runat="server" Text="Tax ID"></asp:Label>
                                                                            </td>
                                                                            <td style="width: 210px; padding-left: 15px;" valign="top">
                                                                                <telerik:RadTextBox ID="rtbTaxID" MaxLength="20" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey" Width="190px" Style="text-transform: uppercase">
                                                                                </telerik:RadTextBox>
                                                                                <asp:Label ID="lblManTaxID" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                                                <br />
                                                                                <asp:RequiredFieldValidator ID="rfvTaxID" runat="server" ControlToValidate="rtbTaxID"
                                                                                    Display="Dynamic" ErrorMessage="Please enter Tax ID" ForeColor="Red" ValidationGroup="vgBank"></asp:RequiredFieldValidator>
                                                                            </td>
                                                                            <td style="width: 80px; padding-left: 15px;" valign="top">
                                                                                <asp:Label ID="lblEffectiveDate" runat="server" Text="Effective Date"></asp:Label>
                                                                            </td>
                                                                            <td style="width: 210px;" valign="top">
                                                                                <telerik:RadDatePicker ID="rdpEffectiveDate" runat="server" Style="width: 100px;" AutoPostBack="false"
                                                                                    MinDate="01/01/1800" MaxDate="01/01/3000" DateInput-DateFormat="MM-dd-yyyy">
                                                                                    <DateInput ID="diEffectiveDate" runat="server" DisplayDateFormat="MM-dd-yyyy" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                                                    </DateInput>
                                                                                </telerik:RadDatePicker>
                                                                                <asp:Label ID="lblManEffectiveDate" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                                                <br />
                                                                                <asp:RequiredFieldValidator ID="rfvEffectiveDate" runat="server" ControlToValidate="rdpEffectiveDate"
                                                                                    Display="Dynamic" ErrorMessage="Please enter Effective Date" ForeColor="Red" ValidationGroup="vgBank"></asp:RequiredFieldValidator>
                                                                            </td>
                                                                    </table>
                                                                </td>
                                                            </tr>
                                                            <tr>
                                                                <td>
                                                                    <table width="720px" style="table-layout: fixed;">
                                                                        <tr>
                                                                            <td style="width: 80px;" valign="top">
                                                                                <asp:Label ID="lblTerminationDate" runat="server" Text="Termination Date"></asp:Label>
                                                                            </td>
                                                                            <td style="width: 210px" valign="top">
                                                                                <telerik:RadDatePicker ID="rdpTerminationDate" runat="server" Style="width: 100px;" AutoPostBack="false"
                                                                                    MinDate="01/01/1800" MaxDate="01/01/3000" DateInput-DateFormat="MM-dd-yyyy">
                                                                                    <DateInput ID="diTerminationDate" runat="server" DisplayDateFormat="MM-dd-yyyy" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                                                    </DateInput>
                                                                                </telerik:RadDatePicker>
                                                                                <br />
                                                                                <asp:CompareValidator ID="cvTerminationDate" runat="server" ControlToCompare="rdpEffectiveDate"
                                                                                    ErrorMessage="Termination Date should be greater than or equal to Effective Date."
                                                                                    ForeColor="Red" ControlToValidate="rdpTerminationDate" Operator="GreaterThanEqual" Display="Dynamic" ValidationGroup="vgBank"></asp:CompareValidator>
                                                                            </td>
                                                                            <td style="width: 80px" valign="top">
                                                                                <asp:Label ID="lblAddress" runat="server" Text="Bank Street Address"></asp:Label>
                                                                            </td>
                                                                            <td style="width: 210px; padding-left: 15px;" valign="top">
                                                                                <telerik:RadTextBox ID="rtbBankAddress" runat="server" MaxLength="60" Width="190px" ClientEvents-OnKeyPress="RestrictEnterKey" Style="text-transform: uppercase">
                                                                                </telerik:RadTextBox>
                                                                            </td>
                                                                            <td style="width: 80px; padding-left: 15px;" valign="top">
                                                                                <asp:Label ID="lblCity" runat="server" Text="Bank City"></asp:Label>
                                                                            </td>
                                                                            <td style="width: 210px;" valign="top">
                                                                                <telerik:RadTextBox ID="rtbBankCity" runat="server" MaxLength="30" Width="190px" ClientEvents-OnKeyPress="RestrictEnterKey" Style="text-transform: uppercase">
                                                                                </telerik:RadTextBox>
                                                                            </td>

                                                                        </tr>
                                                                    </table>
                                                                </td>
                                                            </tr>
                                                            <tr>
                                                                <td>
                                                                    <table width="720px" style="table-layout: fixed;">
                                                                        <tr>
                                                                            <td style="width: 80px;" valign="top">
                                                                                <asp:Label ID="lblState" runat="server" Text="Bank State"></asp:Label>
                                                                            </td>
                                                                            <td style="width: 210px" valign="top">
                                                                                <telerik:RadTextBox ID="rtbBankState" runat="server" InputType="Text" MaxLength="2" ClientEvents-OnKeyPress="RestrictEnterKey" Width="80px" Style="text-transform: uppercase">
                                                                                </telerik:RadTextBox>
                                                                            </td>
                                                                            <td style="width: 80px" valign="top">
                                                                                <asp:Label ID="lblZip" runat="server" Text="Bank ZIP"></asp:Label>
                                                                            </td>
                                                                            <td style="width: 210px; padding-left: 15px;" valign="top">
                                                                                <telerik:RadTextBox ID="rtbBankZip" runat="server" NumberFormat-DecimalDigits="0" NumberFormat-GroupSeparator="" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                                                    Width="80px" Style="text-transform: uppercase">
                                                                                </telerik:RadTextBox>
                                                                            </td>
                                                                            <td style="width: 80px; padding-left: 15px;" valign="top">
                                                                                <asp:Label ID="lblPhoneNum" runat="server" Text="Bank Phone Number"></asp:Label>
                                                                            </td>
                                                                            <td style="width: 210px;" valign="top">
                                                                                <telerik:RadNumericTextBox ID="rtbPhoneNum" runat="server" NumberFormat-DecimalDigits="0" NumberFormat-GroupSeparator="" ClientEvents-OnKeyPress="RestrictEnterKey" MaxLength="20" Width="190px" Style="text-transform: uppercase">
                                                                                </telerik:RadNumericTextBox>
                                                                            </td>

                                                                        </tr>
                                                                    </table>
                                                                </td>
                                                            </tr>
                                                            <tr>
                                                                <td>
                                                                    <table width="720px" style="table-layout: fixed;">
                                                                        <tr>
                                                                            <td style="width: 26px;" valign="top">
                                                                                <asp:Label ID="lblContact" runat="server" Text="Bank Contact Person"></asp:Label>
                                                                            </td>
                                                                            <td style="width: 210px" valign="top">
                                                                                <telerik:RadTextBox ID="rtbContact" runat="server" MaxLength="40" Width="190px" ClientEvents-OnKeyPress="RestrictEnterKey" Style="text-transform: uppercase">
                                                                                </telerik:RadTextBox>
                                                                            </td>
                                                                        </tr>
                                                                    </table>
                                                                </td>
                                                            </tr>
                                                        </table>
                                                    </fieldset>
                                                    <fieldset style="border-width: 2px; width: 930px;">
                                                        <legend>
                                                            <asp:Label ID="lblContactPerson" runat="server" Text="[ Client's Contact Person ]" Font-Bold="true"
                                                                Font-Size="12px" Style="vertical-align: text-top;"></asp:Label>
                                                        </legend>
                                                        <table id="tblContact" runat="server" width="100%" style="table-layout: fixed;">
                                                            <tr>
                                                                <td>
                                                                    <table width="900px" style="table-layout: fixed;">
                                                                        <td style="width: 80px" valign="top">
                                                                            <asp:Label ID="lblContactName" runat="server" Text="Name"></asp:Label>
                                                                        </td>
                                                                        <td style="width: 210px;" valign="top">
                                                                            <telerik:RadTextBox ID="rtbContactName" runat="server" MaxLength="60" Width="190px" ClientEvents-OnKeyPress="RestrictEnterKey" Style="text-transform: uppercase">
                                                                            </telerik:RadTextBox>
                                                                        </td>
                                                                        <td style="width: 80px" valign="top">
                                                                            <asp:Label ID="lblContactEmail" runat="server" Text="Email"></asp:Label>
                                                                        </td>
                                                                        <td style="width: 210px; padding-left: 15px;" valign="top">
                                                                            <telerik:RadTextBox ID="rtbContactEmail" runat="server" MaxLength="60" Width="190px" ClientEvents-OnKeyPress="RestrictEnterKey" Style="text-transform: uppercase">
                                                                            </telerik:RadTextBox>
                                                                        </td>
                                                                        <td style="width: 80px; padding-left: 15px;" valign="top">
                                                                            <asp:Label ID="lblContactNum" runat="server" Text="Phone Number"></asp:Label>
                                                                        </td>
                                                                        <td style="width: 210px" valign="top">
                                                                            <telerik:RadNumericTextBox ID="rtbContactNum" runat="server" MaxLength="20" Width="190px" NumberFormat-DecimalDigits="0" NumberFormat-GroupSeparator="" ClientEvents-OnKeyPress="RestrictEnterKey" Style="text-transform: uppercase">
                                                                            </telerik:RadNumericTextBox>
                                                                        </td>
                                                            </tr>
                                                        </table>
                                                        </td>
                                                     </tr>
                                                   </table>                        
                                                    </fieldset>
                                                    <table id="tblBankSave" runat="server" width="100%" style="table-layout: fixed;">
                                                        <tr>
                                                            <td>
                                                                <table width="720px" style="table-layout: fixed;">
                                                                    <tr style="padding-top: 5px;">
                                                                        <td style="width: 50px" valign="top">
                                                                            <asp:Label ID="lblComments" runat="server" Text="Comments"></asp:Label>
                                                                        </td>
                                                                        <td style="padding-left: 45px;">
                                                                            <telerik:RadTextBox ID="rtbComments" Width="813px" runat="server" TextMode="MultiLine" Rows="4" MaxLength="4000" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                                            </telerik:RadTextBox>
                                                                        </td>
                                                                    </tr>
                                                                </table>
                                                            </td>
                                                        </tr>
                                                        <tr>
                                                            <td>
                                                                <table>
                                                                    <tr align="center">
                                                                        <td width="350px"></td>
                                                                        <td colspan="4" align="center" valign="top">
                                                                            <telerik:RadButton ID="rbACHSave" runat="server" Text="Save" AutoPostBack="false" ValidationGroup="vgBank" OnClientClicked="rbACHSave_OnClientClicked"
                                                                                Width="100px" CausesValidation="true">
                                                                            </telerik:RadButton>
                                                                            <telerik:RadButton ID="rbACHCancel" runat="server" Text="Cancel" OnClientClicked="rbACHCancel_OnClientClicked"
                                                                                AutoPostBack="false" Width="100px" CausesValidation="false">
                                                                            </telerik:RadButton>
                                                                        </td>
                                                                    </tr>
                                                                </table>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </ContentTemplate>
                                            </telerik:RadWindow>
                                            <asp:HiddenField ID="hfACHAgrID" runat="server" Value="" />
                                            <asp:HiddenField ID="hfBankName" runat="server" Value="" />
                                            <asp:HiddenField ID="hfRoutingNum" runat="server" Value="" />
                                            <asp:HiddenField ID="hfAccountNum" runat="server" Value="" />
                                            <asp:HiddenField ID="hfZip" runat="server" Value="" />
                                            <asp:HiddenField ID="hfDescription" runat="server" Value="" />
                                        </telerik:RadPageView>
                                    </telerik:RadMultiPage>
                                </td>
                            </tr>
                            <tr>
                                <td>
                                    <asp:HiddenField ID="hfBankAccid" runat="server" />
                                </td>
                            </tr>
                            <tr>
                                <td>
                                    <UC:ucFindBnkAccnts ID="ucFindBnkAccnts" runat="server" />
                                </td>
                            </tr>
                        </table>
                    </td>
                    <td>
                        <asp:Button ID="btnBnkAccnt" runat="server" Style="display: none" />
                    </td>
                </tr>
            </table>
            <div>
                <UC:ucClientAttachments ID="ucClientAttachments" runat="server" />
            </div>
        </div>
    </form>
</body>
</html>