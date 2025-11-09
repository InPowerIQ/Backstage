<%@ Page Language="VB" AutoEventWireup="false" CodeFile="ClaimsMain.aspx.vb" Inherits="Claims_ClaimsMain" %>

<%@ Register Src="~/Tools/ucExecuteNote.ascx" TagName="ucExecuteNote" TagPrefix="uc" %>
<%@ Register Src="~/Tools/ucClmHistoryView.ascx" TagName="ucClmHistoryView" TagPrefix="UC" %>
<%@ Register Src="~/Tools/ucClientNotes.ascx" TagName="ucClientNotes" TagPrefix="UC" %>
<%@ Register Src="~/Tools/ucHotKeys.ascx" TagName="ucHotKeys" TagPrefix="UC" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
    <style type="text/css">
        div.RadGrid .rgBatchChanged
        {
            background-color: Yellow;
            background-image: none;
        }
    </style>
</head>
<body>
    <form id="frmClaimsMain" runat="server">
        <telerik:RadScriptManager ID="rdmClaimsMain" runat="server" EnablePageMethods="true"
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
        <telerik:RadAjaxLoadingPanel ID="ralpClaimsMain" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="ramClaimsMain" runat="server">
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbClaimsMain" runat="server">
            <script type="text/javascript">
                var isClaimEntryClicked = "", ClaimInboxXml = "", frm_typ_id = "", description = "", PageIndex = "0";
                var InitialInboxPageSize = "N", InitialOutboxPageSize = "N", InitialItemExpand = "N", restrictPageCommand = "N", ViewClaimImg = "";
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

                function pageLoad() {
                    if ($find("<%= rpbClaimsMain.ClientID %>").get_expandedItem().get_value() == "INBOX") {
                    var rgClaimsInbox = $find("<%= rgClaimsInbox.ClientID %>");
                    if (InitialInboxPageSize == "N") {
                        rgClaimsInbox.get_masterTableView().set_pageSize(10);
                        InitialInboxPageSize = "Y";
                    }
                    else {
                        BindClaimInboxOutbox(rgClaimsInbox, "INBOX");
                    }
                }
                else {
                    BindClaimInboxOutbox($find("<%= rgClaimsOutbox.ClientID %>"), "OUTBOX");
                    }
                }

                function imgHotKeys_OnMouseOver(sender, args) {
                    var radToolTip = $find("<%= ucHotKeys.ClientID %>" + "_rtHotKey");
                    radToolTip.show();
                    $telerik.findControl(document, "rtHotKey").set_targetControlID(sender.id);
                    ShowHideHotKeys('N', 'Y', 'N', 'N', 'N', 'N', 'N');
                }

                function tblClaimsMain_onkeydown(sender, e) {
                    if (e.keyCode == 119) {
                        document.activeElement.blur();
                        setTimeout(function () {
                            if ($find("<%= rpbClaimsMain.ClientID %>").get_expandedItem().get_value() == "INBOX") {
                            $find("<%= rgClaimsInbox.ClientID %>").get_masterTableView().fireCommand("Filter", "");
                        }
                        else {
                            $find("<%= rgClaimsOutbox.ClientID %>").get_masterTableView().fireCommand("Filter", "");
                            }
                        }, 50);

                        return false;
                    }
                }

                function RestrictEnterKey(sender, args) {
                    if (args.get_keyCode() == 13 || args.get_keyCode() == 10) {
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

                function rpbClaimsMain_OnClientItemClicking(sender, args) {
                    InitialItemExpand = "Y";
                    var rgClaimsInbox = $find("<%= rgClaimsInbox.ClientID %>");
                var rgClaimsOutbox = $find("<%= rgClaimsOutbox.ClientID %>");
                if (document.getElementById("<%= cbPay.ClientID %>").checked || document.getElementById("<%= cbCancel.ClientID %>").checked || document.getElementById("<%= cbAll.ClientID %>").checked) {

                        if (args._item.get_value() == "INBOX") {
                            //                        BindClaimsEmptyGrid(rgClaimsInbox);
                            var returnMsg = CheckValidation("INBOX");
                            if (returnMsg == "TRUE") {
                                BindClaimInboxOutbox(rgClaimsInbox, "INBOX");
                            }
                            else if (returnMsg == "FALSE") {
                                BindClaimsEmptyGrid(rgClaimsInbox);
                            }
                        }
                        else if (args._item.get_value() == "OUTBOX") {
                            if (InitialOutboxPageSize == "N") {
                                rgClaimsOutbox.get_masterTableView().set_pageSize(10);
                                InitialOutboxPageSize = "Y";
                            }
                            else {
                                //                            BindClaimsEmptyGrid(rgClaimsOutbox);
                                var returnMsg = CheckValidation("OUTBOX");
                                if (returnMsg == "TRUE") {
                                    BindClaimInboxOutbox(rgClaimsOutbox, "OUTBOX");
                                }
                                else if (returnMsg == "FALSE") {
                                    BindClaimsEmptyGrid(rgClaimsOutbox);
                                }
                            }
                        }
                    }
                    else {
                        if (args._item.get_value() == "INBOX") {
                            BindClaimInboxOutbox(rgClaimsInbox, "INBOX");
                        }
                        else if (args._item.get_value() == "OUTBOX") {
                            if (InitialOutboxPageSize == "N") {
                                rgClaimsOutbox.get_masterTableView().set_pageSize(10);
                                InitialOutboxPageSize = "Y";
                            }
                            else {
                                BindClaimInboxOutbox(rgClaimsOutbox, "OUTBOX");
                            }
                        }
                    }
                }

                function rpbClaimsMain_OnClientItemExpand(sender, args) {
                    if (InitialItemExpand == "N") {
                        var rgClaimsInbox = $find("<%= rgClaimsInbox.ClientID %>");
                    var rgClaimsOutbox = $find("<%= rgClaimsOutbox.ClientID %>");
                    if (document.getElementById("<%= cbPay.ClientID %>").checked || document.getElementById("<%= cbCancel.ClientID %>").checked || document.getElementById("<%= cbAll.ClientID %>").checked) {

                            if (args._item.get_value() == "INBOX") {
                                //                            BindClaimsEmptyGrid(rgClaimsInbox);
                                var returnMsg = CheckValidation("INBOX");
                                if (returnMsg == "TRUE") {
                                    BindClaimInboxOutbox(rgClaimsInbox, "INBOX");
                                }
                                else if (returnMsg == "FALSE") {
                                    BindClaimsEmptyGrid(rgClaimsInbox);
                                }
                            }
                            else if (args._item.get_value() == "OUTBOX") {
                                if (InitialOutboxPageSize == "N") {
                                    rgClaimsOutbox.get_masterTableView().set_pageSize(10);
                                    InitialOutboxPageSize = "Y";
                                }
                                else {
                                    //                                BindClaimsEmptyGrid(rgClaimsOutbox);
                                    var returnMsg = CheckValidation("OUTBOX");
                                    if (returnMsg == "TRUE") {
                                        BindClaimInboxOutbox(rgClaimsOutbox, "OUTBOX");
                                    }
                                    else if (returnMsg == "FALSE") {
                                        BindClaimsEmptyGrid(rgClaimsOutbox);

                                    }
                                }
                            }
                        }
                        else {
                            if (args._item.get_value() == "INBOX") {
                                BindClaimInboxOutbox(rgClaimsInbox, "INBOX");
                            }
                            else if (args._item.get_value() == "OUTBOX") {
                                if (InitialOutboxPageSize == "N") {
                                    rgClaimsOutbox.get_masterTableView().set_pageSize(10);
                                    InitialOutboxPageSize = "Y";
                                }
                                else {
                                    BindClaimInboxOutbox(rgClaimsOutbox, "OUTBOX");
                                }
                            }
                        }
                    }
                    InitialItemExpand = "N";
                }


                function BindClaimInboxOutbox(sender, ClmType) {
                    $find("<%= ralpClaimsMain.ClientID %>").show("<%= tblClaimsMain.ClientID %>");
                if (sender.get_id() == "rpbClaimsMain_i0_rgClaimsInbox")
                    ClearBatchEditingChanges(sender);
                //                sender.get_masterTableView().clearSelectedItems();
                var cbNote = (document.getElementById("<%= cbNote.ClientID %>").checked == true) ? "TRUE" : "FALSE";
                var cbPay = (document.getElementById("<%= cbPay.ClientID %>").checked == true) ? "TRUE" : "FALSE";
                var cbCancel = (document.getElementById("<%= cbCancel.ClientID %>").checked == true) ? "TRUE" : "FALSE";
                var cbAll = (document.getElementById("<%= cbAll.ClientID %>").checked == true) ? "TRUE" : "FALSE";
                var filterExpressionsAsSQL = getFilterExpression(sender);
                document.getElementById("<%= tblClaimsMain.ClientID %>").style.height = 490 + "px";
                PageIndex = sender.get_masterTableView().get_currentPageIndex();
                PageMethods.GetClaims(sender.get_masterTableView().get_currentPageIndex(), sender.get_masterTableView().get_pageSize(), sender.get_masterTableView().get_sortExpressions().toString(), ClmType, document.getElementById("<%= hfAuditClmStaId.ClientID %>").value, document.getElementById("<%= hfHraplusFrmTypId.ClientID %>").value, document.getElementById("<%= hfFlexFrmTypId.ClientID %>").value, document.getElementById("<%= hfPayClmStaId.ClientID %>").value, document.getElementById("<%= hfPaidClmStaId.ClientID %>").value, document.getElementById("<%= hfEstClmStaId.ClientID %>").value, document.getElementById("<%= hfCancelClmStaId.ClientID %>").value, document.getElementById("<%= hfUserIsAuditor.ClientID %>").value, document.getElementById("<%= hfRoleCount.ClientID %>").value, cbNote, cbPay, cbCancel, cbAll,document.getElementById("<%= hfMedvivFrmTypId.ClientID %>").value, filterExpressionsAsSQL, GetClaimsSuccess, GetClaimsFailure);
                }

                function getFilterExpression(sender) {
                    var FilterExpressionQuery = "";
                    var l_filterExpression = "";

                    var filterRow = $telerik.$(sender.get_element()).find(".rgFilterRow");

                    var claim_ref = $telerik.findElement(filterRow[0], "claim_ref");
                    var grp_num = $telerik.findElement(filterRow[0], "grp_num");
                    var description = $telerik.findElement(filterRow[0], "description");
                    var in_claim_age = $telerik.findElement(filterRow[0], "in_claim_age");
                    var username = $telerik.findElement(filterRow[0], "username");
                    var received_date = $telerik.findElement(filterRow[0], "received_date");
                    var patient_fid_ssn = $telerik.findElement(filterRow[0], "patient_fid_ssn");
                    var patient_member_id = $telerik.findElement(filterRow[0], "patient_member_id");
                    var patient_last_name = $telerik.findElement(filterRow[0], "patient_last_name");
                    var patient_first_name = $telerik.findElement(filterRow[0], "patient_first_name");
                    var provider_fid_ssn = $telerik.findElement(filterRow[0], "provider_fid_ssn");
                    var provider_last_name = $telerik.findElement(filterRow[0], "provider_last_name");
                    var provider_first_name = $telerik.findElement(filterRow[0], "provider_first_name");
                    var prv_examiner = $telerik.findElement(filterRow[0], "prv_examiner");
                    var clm_paid_amt = $telerik.findElement(filterRow[0], "clm_paid_amt");
                    var acc_lvl_code = $telerik.findElement(filterRow[0], "acc_lvl_code");
                    var frm_typ_code = $telerik.findElement(filterRow[0], "frm_typ_code");
                    var SuspendClaim = $telerik.findElement(filterRow[0], "SuspendClaim");

                    if (claim_ref.value != "") {
                        FilterExpressionQuery = getFilterQuery("claim_ref", claim_ref.value.trim(), sender.get_masterTableView().getColumnByUniqueName("claim_ref").get_filterFunction());
                        if (FilterExpressionQuery != "") {
                            l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                        }
                    }
                    if (grp_num.value != "") {
                        FilterExpressionQuery = getFilterQuery("grp_num", grp_num.value.trim(), sender.get_masterTableView().getColumnByUniqueName("grp_num").get_filterFunction());
                        if (FilterExpressionQuery != "") {
                            l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                        }
                    }
                    if (description.value != "") {
                        FilterExpressionQuery = getFilterQuery("description", description.value.trim(), sender.get_masterTableView().getColumnByUniqueName("description").get_filterFunction());
                        if (FilterExpressionQuery != "") {
                            l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                        }
                    }
                    if (in_claim_age.value != "") {
                        FilterExpressionQuery = getFilterQuery("in_claim_age", in_claim_age.value.trim(), sender.get_masterTableView().getColumnByUniqueName("in_claim_age").get_filterFunction());
                        if (FilterExpressionQuery != "") {
                            l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                        }
                    }
                    if (username.value != "") {
                        FilterExpressionQuery = getFilterQuery("username", username.value.trim(), sender.get_masterTableView().getColumnByUniqueName("username").get_filterFunction());
                        if (FilterExpressionQuery != "") {
                            l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                        }
                    }
                    if (received_date.value != "") {
                        FilterExpressionQuery = getFilterQuery("received_date", new Date(received_date.value.trim()).format("dd-MMM-yyyy"), sender.get_masterTableView().getColumnByUniqueName("received_date").get_filterFunction());
                        if (FilterExpressionQuery != "") {
                            l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                        }
                    }
                    if (patient_fid_ssn.value != "") {
                        FilterExpressionQuery = getFilterQuery("patient_fid_ssn", patient_fid_ssn.value.trim(), sender.get_masterTableView().getColumnByUniqueName("patient_fid_ssn").get_filterFunction());
                        if (FilterExpressionQuery != "") {
                            l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                        }
                    }
                    if (patient_member_id.value != "") {
                        FilterExpressionQuery = getFilterQuery("patient_member_id", patient_member_id.value.trim(), sender.get_masterTableView().getColumnByUniqueName("patient_member_id").get_filterFunction());
                        if (FilterExpressionQuery != "") {
                            l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                        }
                    }
                    if (patient_last_name.value != "") {
                        FilterExpressionQuery = getFilterQuery("patient_last_name", patient_last_name.value.trim(), sender.get_masterTableView().getColumnByUniqueName("patient_last_name").get_filterFunction());
                        if (FilterExpressionQuery != "") {
                            l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                        }
                    }
                    if (patient_first_name.value != "") {
                        FilterExpressionQuery = getFilterQuery("patient_first_name", patient_first_name.value.trim(), sender.get_masterTableView().getColumnByUniqueName("patient_first_name").get_filterFunction());
                        if (FilterExpressionQuery != "") {
                            l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                        }
                    }
                    if (provider_fid_ssn.value != "") {
                        FilterExpressionQuery = getFilterQuery("provider_fid_ssn", provider_fid_ssn.value.trim(), sender.get_masterTableView().getColumnByUniqueName("provider_fid_ssn").get_filterFunction());
                        if (FilterExpressionQuery != "") {
                            l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                        }
                    }
                    if (provider_last_name.value != "") {
                        FilterExpressionQuery = getFilterQuery("provider_last_name", provider_last_name.value.trim(), sender.get_masterTableView().getColumnByUniqueName("provider_last_name").get_filterFunction());
                        if (FilterExpressionQuery != "") {
                            l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                        }
                    }
                    if (provider_first_name.value != "") {
                        FilterExpressionQuery = getFilterQuery("provider_first_name", provider_first_name.value.trim(), sender.get_masterTableView().getColumnByUniqueName("provider_first_name").get_filterFunction());
                        if (FilterExpressionQuery != "") {
                            l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                        }
                    }
                    if (prv_examiner != null) {
                        if (prv_examiner.value != "") {
                            FilterExpressionQuery = getFilterQuery("prv_examiner", prv_examiner.value.trim(), sender.get_masterTableView().getColumnByUniqueName("prv_examiner").get_filterFunction());
                            if (FilterExpressionQuery != "") {
                                l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                            }
                        }
                    }
                    if (clm_paid_amt != null) {
                        if (clm_paid_amt.value != "") {
                            FilterExpressionQuery = getFilterQuery("clm_paid_amt", clm_paid_amt.value.trim(), sender.get_masterTableView().getColumnByUniqueName("clm_paid_amt").get_filterFunction());
                            if (FilterExpressionQuery != "") {
                                l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                            }
                        }
                    }
                    if (acc_lvl_code.value != "") {
                        FilterExpressionQuery = getFilterQuery("acc_lvl_code", acc_lvl_code.value.trim(), sender.get_masterTableView().getColumnByUniqueName("acc_lvl_code").get_filterFunction());
                        if (FilterExpressionQuery != "") {
                            l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                        }
                    }
                    if (frm_typ_code.value != "") {
                        FilterExpressionQuery = getFilterQuery("frm_typ_code", frm_typ_code.value.trim(), sender.get_masterTableView().getColumnByUniqueName("frm_typ_code").get_filterFunction());
                        if (FilterExpressionQuery != "") {
                            l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                        }
                    }
                    if (SuspendClaim != null) {
                        if (SuspendClaim.value != "") {
                            FilterExpressionQuery = getFilterQuery("SuspendClaim", SuspendClaim.value.trim(), sender.get_masterTableView().getColumnByUniqueName("SuspendClaim").get_filterFunction());
                            if (FilterExpressionQuery != "") {
                                l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                            }
                        }
                    }
                    return l_filterExpression;
                }

                function getFilterQuery(fieldName, FieldValue, filterFunction) {
                    var FilterExpressionVal = "";
                    var strExpression;
                    switch (filterFunction) {
                        case "NoFilter":
                            FilterExpressionVal = "1 = 1";
                            break;
                        case "Contains":
                            if (FieldValue != "") {
                                FilterExpressionVal = String.format(" {0} LIKE '%{1}%' ", fieldName, FieldValue);
                                break;
                            }
                        case "DoesNotContain":
                            if (FieldValue != "") {
                                FilterExpressionVal = String.format(" {0} NOT LIKE '%{1}%' ", fieldName, FieldValue);
                                break;
                            }
                        case "StartsWith":
                            if (FieldValue != "") {
                                FilterExpressionVal = String.format(" {0} LIKE '{1}%' ", fieldName, FieldValue);
                                break;
                            }
                        case "EndsWith":
                            if (FieldValue != "") {
                                FilterExpressionVal = String.format(" {0} LIKE '%{1}' ", fieldName, FieldValue);
                                break;
                            }
                        case "EqualTo":
                            if (FieldValue != "") {
                                FilterExpressionVal = String.format(" {0} = '{1}' ", fieldName, FieldValue);
                                break;
                            }
                        case "NotEqualTo":
                            if (FieldValue != "") {
                                FilterExpressionVal = String.format(" {0} <> '{1}' ", fieldName, FieldValue);
                                break;
                            }
                        case "GreaterThan":
                            if (FieldValue != "") {
                                FilterExpressionVal = String.format(" {0} > '{1}' ", fieldName, FieldValue);
                                break;
                            }
                        case "LessThan":
                            if (FieldValue != "") {
                                FilterExpressionVal = String.format(" {0} < '{1}' ", fieldName, FieldValue);
                                break;
                            }
                        case "GreaterThanOrEqualTo":
                            if (FieldValue != "") {
                                FilterExpressionVal = String.format(" {0} >= '{1}' ", fieldName, FieldValue);
                                break;
                            }
                        case "LessThanOrEqualTo":
                            if (FieldValue != "") {
                                FilterExpressionVal = String.format(" {0} <= '{1}' ", fieldName, FieldValue);
                                break;
                            }
                        case "Between":
                            if (FieldValue != "") {
                                strExpression = FieldValue.split(" ")
                                FilterExpressionVal = String.format(" ({0} >= '{1}') AND ({0} <= '{2}') ", fieldName, strExpression[0], strExpression[1]);
                                break;
                            }
                        case "NotBetween":
                            if (FieldValue != "") {
                                strExpression = FieldValue.split(" ")
                                FilterExpressionVal = String.format(" ({0} < '{1}') OR ({0} > '{2}') ", fieldName, strExpression[0], strExpression[1]);
                                break;
                            }
                        case "IsEmpty":
                            if (FieldValue != "") {
                                FilterExpressionVal = String.format(" {0} = '{1}' ", fieldName, FieldValue);
                                break;
                            }
                        case "NotIsEmpty":
                            if (FieldValue != "") {
                                FilterExpressionVal = String.format(" {0} <> '{1}' ", fieldName, FieldValue);
                                break;
                            }
                        case "IsNull":
                            if (FieldValue != "") {
                                FilterExpressionVal = String.format(" {0} IS NULL ", fieldName);
                                break;
                            }
                        case "NotIsNull":
                            if (FieldValue != "") {
                                FilterExpressionVal = String.format(" NOT {0} IS NULL ", fieldName);
                                break;
                            }
                    }
                    return FilterExpressionVal;
                }

                function GetClaimsSuccess(result) {
                    var sender;
                    var ClmType = "";
                    var claimCount = "";
                    var rpbClaimsMain = $find("<%= rpbClaimsMain.ClientID %>");
                if (rpbClaimsMain.get_expandedItem().get_value() == "INBOX") {
                    sender = $find("<%= rgClaimsInbox.ClientID %>");
                    ClmType = "INBOX";
                }
                else {
                    sender = $find("<%= rgClaimsOutbox.ClientID %>");
                    ClmType = "OUTBOX";
                }
                if (result.length > 0) {
                    if (result[0].ErrMsg == "SUCCESS") {
                        claimCount = result[0].RowCount;
                        restrictPageCommand = "Y";
                        sender.get_masterTableView().set_virtualItemCount(result[0].RowCount);
                        sender.get_masterTableView().set_dataSource(result);
                        sender.get_masterTableView().dataBind();
                        sender.get_masterTableView().set_currentPageIndex(PageIndex);
                        restrictPageCommand = "N";
                        ClaimsMainGridCreated(sender, '');
                    }
                    else {
                        alert(result[0].ErrMsg);
                    }
                }
                else {
                    claimCount = "0";
                    BindClaimsEmptyGrid(sender);
                }
                if (ClmType == "INBOX") {
                    rpbClaimsMain.get_items().getItem(0).set_text("Inbox: " + claimCount);
                }
                else if (ClmType == "OUTBOX") {
                    rpbClaimsMain.get_items().getItem(1).set_text("Outbox: " + claimCount);
                }

                var cbNote = (document.getElementById("<%= cbNote.ClientID %>").checked == true) ? "TRUE" : "FALSE";
                var cbPay = (document.getElementById("<%= cbPay.ClientID %>").checked == true) ? "TRUE" : "FALSE";
                var cbCancel = (document.getElementById("<%= cbCancel.ClientID %>").checked == true) ? "TRUE" : "FALSE";
                var cbAll = (document.getElementById("<%= cbAll.ClientID %>").checked == true) ? "TRUE" : "FALSE";
                var NeededClaimtype = "";
                if (ClmType == "INBOX") {
                    NeededClaimtype = "OUTBOX";
                }
                else {
                    NeededClaimtype = "INBOX";
                }
                PageMethods.GetClaimCount(NeededClaimtype, document.getElementById("<%= hfAuditClmStaId.ClientID %>").value, document.getElementById("<%= hfHraplusFrmTypId.ClientID %>").value, document.getElementById("<%= hfFlexFrmTypId.ClientID %>").value, document.getElementById("<%= hfPayClmStaId.ClientID %>").value, document.getElementById("<%= hfPaidClmStaId.ClientID %>").value, document.getElementById("<%= hfEstClmStaId.ClientID %>").value, document.getElementById("<%= hfCancelClmStaId.ClientID %>").value, document.getElementById("<%= hfUserIsAuditor.ClientID %>").value, document.getElementById("<%= hfRoleCount.ClientID %>").value, cbNote, cbPay, cbCancel, cbAll, GetClaimCountSuccess, GetClaimCountFailure);
                }

                function GetClaimsFailure(result) {
                    alert(result.get_message());
                    $find("<%= ralpClaimsMain.ClientID %>").hide("<%= tblClaimsMain.ClientID %>");
                }

                function GetClaimCountSuccess(result) {
                    if (result.split("|")[0] == "SUCCESS") {
                        if (result.split("|")[2] == "INBOX") {
                            $find("<%= rpbClaimsMain.ClientID %>").get_items().getItem(0).set_text("Inbox: " + result.split("|")[1]);
                    }
                    else if (result.split("|")[2] == "OUTBOX") {
                        $find("<%= rpbClaimsMain.ClientID %>").get_items().getItem(1).set_text("Outbox: " + result.split("|")[1]);
                    }
                }
                else {
                    alert(result);
                }
                $find("<%= ralpClaimsMain.ClientID %>").hide("<%= tblClaimsMain.ClientID %>");
                }

                function GetClaimCountFailure(result) {
                    alert(result.get_message());
                    $find("<%= ralpClaimsMain.ClientID %>").hide("<%= tblClaimsMain.ClientID %>");
                }

                function BindClaimsEmptyGrid(sender) {
                    var Grid = sender.get_masterTableView();
                    var rpbClaimsMain = $find("<%= rpbClaimsMain.ClientID %>");
                    if (sender.get_id() == "rpbClaimsMain_i0_rgClaimsInbox") {
                        rpbClaimsMain.get_items().getItem(0).set_text("Inbox: ");
                        ClearBatchEditingChanges(sender);
                    }
                    else {
                        rpbClaimsMain.get_items().getItem(1).set_text("Outbox: ");
                    }
                    Grid.clearSelectedItems();
                    Grid.set_virtualItemCount(0);
                    Grid.set_dataSource(new Array());
                    Grid.dataBind();
                    ClaimsMainGridCreated(sender, '');
                }

                function CheckBoxChecked() {
                    if (document.getElementById("<%= cbPay.ClientID %>").checked || document.getElementById("<%= cbCancel.ClientID %>").checked || document.getElementById("<%= cbAll.ClientID %>").checked) {
                    if ($find("<%= rpbClaimsMain.ClientID %>").get_expandedItem().get_value() == "INBOX") {
                        BindClaimsEmptyGrid($find("<%= rgClaimsInbox.ClientID %>"));
                    }
                    else {
                        BindClaimsEmptyGrid($find("<%= rgClaimsOutbox.ClientID %>"));
                    }
                    var returnMsg = CheckValidation($find("<%= rpbClaimsMain.ClientID %>").get_expandedItem().get_value());
                        if (returnMsg == "TRUE") {
                            alert("Please click Get Claims button to see claims");
                        }
                        else if (returnMsg == "FALSE") {
                            alert("Please provide search criteria to see claims");
                        }
                    } else {
                        alert("Please click Get Claims button to see claims");
                    }
                }

                function CheckValidation(rpbClaimsMain) {
                    var sender;
                    var ReturnMag = "";
                //                var rpbClaimsMain = $find("<%= rpbClaimsMain.ClientID %>").get_expandedItem().get_value();
                if (rpbClaimsMain == "INBOX") {
                    sender = $find("<%= rgClaimsInbox.ClientID %>");
                }
                else {
                    sender = $find("<%= rgClaimsOutbox.ClientID %>");
                    }
                    var filterRow = $telerik.$(sender.get_element()).find(".rgFilterRow");

                    var claim_ref = $telerik.findElement(filterRow[0], "claim_ref");
                    var grp_num = $telerik.findElement(filterRow[0], "grp_num");
                    var description = $telerik.findElement(filterRow[0], "description");
                    var in_claim_age = $telerik.findElement(filterRow[0], "in_claim_age");
                    var username = $telerik.findElement(filterRow[0], "username");
                    var received_date = $telerik.findElement(filterRow[0], "received_date");
                    var patient_fid_ssn = $telerik.findElement(filterRow[0], "patient_fid_ssn");
                    var patient_member_id = $telerik.findElement(filterRow[0], "patient_member_id");
                    var patient_last_name = $telerik.findElement(filterRow[0], "patient_last_name");
                    var patient_first_name = $telerik.findElement(filterRow[0], "patient_first_name");
                    var provider_fid_ssn = $telerik.findElement(filterRow[0], "provider_fid_ssn");
                    var provider_last_name = $telerik.findElement(filterRow[0], "provider_last_name");
                    var provider_first_name = $telerik.findElement(filterRow[0], "provider_first_name");
                    var prv_examiner = $telerik.findElement(filterRow[0], "prv_examiner");
                    var clm_paid_amt = $telerik.findElement(filterRow[0], "clm_paid_amt");
                    var acc_lvl_code = $telerik.findElement(filterRow[0], "acc_lvl_code");
                    var frm_typ_code = $telerik.findElement(filterRow[0], "frm_typ_code");
                    var SuspendClaim = $telerik.findElement(filterRow[0], "SuspendClaim");
                    if (rpbClaimsMain == "INBOX") {
                        if (claim_ref.value == "" && grp_num.value == "" && description.value == "" && in_claim_age.value == "" && username.value == "" && received_date.value == "" &&
                            patient_fid_ssn.value == "" && patient_member_id.value == "" && patient_last_name.value == "" && patient_first_name.value == "" && provider_fid_ssn.value == "" && provider_last_name.value == "" &&
                            provider_first_name.value == "" && prv_examiner.value == "" && clm_paid_amt.value == "" && acc_lvl_code.value == "" && frm_typ_code.value == "") {
                            ReturnMag = "FALSE";
                        }
                        else {
                            ReturnMag = "TRUE";
                        }
                    }
                    else {
                        if (claim_ref.value == "" && grp_num.value == "" && description.value == "" && in_claim_age.value == "" && username.value == "" && received_date.value == "" &&
                            patient_fid_ssn.value == "" && patient_member_id.value == "" && patient_last_name.value == "" && patient_first_name.value == "" && provider_fid_ssn.value == "" && provider_last_name.value == "" &&
                            provider_first_name.value == "" && acc_lvl_code.value == "" && frm_typ_code.value == "" && SuspendClaim.value == "") {
                            ReturnMag = "FALSE";
                        }
                        else {
                            ReturnMag = "TRUE";
                        }
                    }
                    return ReturnMag;
                }

                function ClaimsMain_OnClientKeyPressing(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        if (args.get_domEvent().keyCode == "9" || args.get_domEvent().keyCode == "13") {
                            sender.set_value(sender.get_highlightedItem().get_value());
                        }
                    }
                }
                function ClaimsMain_OnClientItemsRequested(sender, args) {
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
                                    alert(sender.get_items().getItem(0).get_attributes().getAttribute("ErrorMsg"));
                                    sender.get_items().clear();
                                    return false;
                                }
                            }
                        }
                    }
                }

                function rcbForms_OnClientSelectedIndexChanged(sender, args) {
                    if (sender.get_value() != "") {
                        frm_typ_id = sender.get_selectedItem().get_attributes().getAttribute("frm_typ_id");
                        description = sender.get_selectedItem().get_attributes().getAttribute("description");
                    }
                }

                function GetRadWindow() {
                    var oWindow = null;
                    if (window.radWindow) oWindow = window.radWindow; //Will work in Moz in all cases, including clasic dialog
                    else if (window.frameElement.radWindow) oWindow = window.frameElement.radWindow; //IE (and Moz az well) 
                    return oWindow;
                }
               function getRadWindow() {
                var oWindow = null;
                if (window.radWindow)
                    oWindow = window.radWindow;
                else if (window.frameElement.radWindow)
                    oWindow = window.frameElement.radWindow;
                return oWindow;
                }
                function rbNew_OnClientClicked(sender, args) {
                    var rcbForms = $find("<%= rcbForms.ClientID %>");
                if ($find("<%= rcbForms.ClientID %>").get_value() != "") {
                    GetRadWindow().BrowserWindow.pageLoad();
                    var page = GetRadWindow().BrowserWindow.CheckWindowOpen("Claims/ClaimsEntry.aspx?Formvalue=" + rcbForms.get_text());
                    if (page != "already_exist") {
                        GetRadWindow().BrowserWindow.openNewWindow("Claims/ClaimsEntry.aspx?Formvalue=" + "" + "," + rcbForms.get_text() + "," + rcbForms.get_value() + "," + '<%= Session("org_usr_id") %>' + ",NEW,ClaimsMain", description, null);
                        }
                    } else {
                        alert("Please select form type");
                    }
                }


                function imgEdit_OnClientClick(sender, args) {
                    ViewClaimImg = sender;
                    sender.disabled = true;
                    var rgClaimsInbox = $find("<%= rgClaimsInbox.ClientID%>");
                rgClaimsInbox.clearSelectedItems();
                rgClaimsInbox.get_masterTableView().selectItem(sender.parentNode.parentNode.rowIndex - 1)
                var InboxSelectedItem = rgClaimsInbox.get_masterTableView().get_selectedItems()[0];
                GetRadWindow().BrowserWindow.pageLoad();
                var page = GetRadWindow().BrowserWindow.CheckWindowOpen("Claims/ClaimsEntry.aspx?Formvalue=" + InboxSelectedItem.getDataKeyValue("frm_typ_code"));
                if (page != "already_exist") {
                    var grp_id = "";
                    document.getElementById("<%= ucExecuteNote.ClientID %>" + "_hfAllowSeq").value = "";
                    document.getElementById("<%= ucExecuteNote.ClientID %>" + "_hfExecFlag").value = "Y";
                    document.getElementById("<%= ucExecuteNote.ClientID %>" + "_hfContextId").value = "CLM_HDR_ID";
                    document.getElementById("<%= ucExecuteNote.ClientID %>" + "_hfClmHdrID").value = InboxSelectedItem.getDataKeyValue("clm_hdr_id");
                    if (InboxSelectedItem.getDataKeyValue("grp_id") != null) {
                        grp_id = InboxSelectedItem.getDataKeyValue("grp_id");
                    }
                    document.getElementById("<%= ucExecuteNote.ClientID %>" + "_hfGrpID").value = grp_id;
                    document.getElementById("<%= ucExecuteNote.ClientID %>" + "_hfProviderPtyId").value = InboxSelectedItem.getDataKeyValue("provider_pty_id");
                    document.getElementById("<%= ucExecuteNote.ClientID %>" + "_hfPtyID").value = InboxSelectedItem.getDataKeyValue("patient_pty_id");
                        NoteIndex = 0;
                        ucExecuteNote();
                        isClaimEntryClicked = "TRUE";
                    }
                    else if (page == "already_exist") {
                        sender.disabled = false;
                    }
                    return false;
                }

                function imgOutboxEdit_OnClientClick(sender, args) {
                    ViewClaimImg = sender;
                    sender.disabled = true;
                    var rgClaimsOutbox = $find("<%= rgClaimsOutbox.ClientID%>");
                rgClaimsOutbox.clearSelectedItems();
                rgClaimsOutbox.get_masterTableView().selectItem(sender.parentNode.parentNode.rowIndex - 1)
                var OutBoxSelectedItem = rgClaimsOutbox.get_masterTableView().get_selectedItems()[0];
                GetRadWindow().BrowserWindow.pageLoad();
                var page = GetRadWindow().BrowserWindow.CheckWindowOpen("Claims/ClaimsEntry.aspx?Formvalue=" + OutBoxSelectedItem.getDataKeyValue("frm_typ_code"));
                if (page != "already_exist") {
                    var grp_id = "";
                    document.getElementById("<%= ucExecuteNote.ClientID %>" + "_hfAllowSeq").value = "";
                    document.getElementById("<%= ucExecuteNote.ClientID %>" + "_hfExecFlag").value = "Y";
                    document.getElementById("<%= ucExecuteNote.ClientID %>" + "_hfContextId").value = "CLM_HDR_ID";
                    document.getElementById("<%= ucExecuteNote.ClientID %>" + "_hfClmHdrID").value = OutBoxSelectedItem.getDataKeyValue("clm_hdr_id");
                    if (OutBoxSelectedItem.getDataKeyValue("grp_id") != null) {
                        grp_id = OutBoxSelectedItem.getDataKeyValue("grp_id");
                    }
                    document.getElementById("<%= ucExecuteNote.ClientID %>" + "_hfGrpID").value = grp_id;
                    document.getElementById("<%= ucExecuteNote.ClientID %>" + "_hfProviderPtyId").value = OutBoxSelectedItem.getDataKeyValue("provider_pty_id");
                    document.getElementById("<%= ucExecuteNote.ClientID %>" + "_hfPtyID").value = OutBoxSelectedItem.getDataKeyValue("patient_pty_id");
                        NoteIndex = 0;
                        ucExecuteNote();
                        isClaimEntryClicked = "TRUE";
                    }
                    else if (page == "already_exist") {
                        sender.disabled = false;
                    }
                    return false;
                }

                function ucExecuteNoteReturn() {
                    var ReportType = "";
                     if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                            var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                            var i;
                            for (i = 0; i < radioLength; i++) {
                                if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                    if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                        ReportType = "trdx";
                                    }
                                    else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                        ReportType = "rdf";
                                    }
                                }
                            }
                        }
                        else {
                            if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                                ReportType = "rdf";
                            }
                            else {
                                ReportType = "trdx";
                            }
                        }
                    if (isClaimEntryClicked == "TRUE") {
                        isClaimEntryClicked = "FALSE";
                        var item = $find("<%= rpbClaimsMain.ClientID %>").get_expandedItem().get_value();
                     if (item == "INBOX") {
                         var rgClaimsInbox = $find("<%= rgClaimsInbox.ClientID %>").get_masterTableView();
                        var InboxSelectedItem = rgClaimsInbox.get_selectedItems()[0];
                        var clm_hdr_id = InboxSelectedItem.getDataKeyValue("clm_hdr_id");
                        var orig_clm_hdr_id = "";
                        if (InboxSelectedItem.getDataKeyValue("orig_clm_hdr_id") != null) {
                            orig_clm_hdr_id = InboxSelectedItem.getDataKeyValue("orig_clm_hdr_id");
                        }
                        PageMethods.GetAttachment(clm_hdr_id, orig_clm_hdr_id,ReportType,
                            function GetClaimAttachmentSuccess(result) {
                                if (result.split("|")[0] == "SUCCESS") {
                                    if (result.split("|")[1] != "") {
                                        document.getElementById("<%= hfFileName.ClientID %>").value = result.split("|")[1];
                                                            document.getElementById("<%= btnform.ClientID %>").click();
                                                            GetRadWindow().BrowserWindow.openNewWindow("Claims/ClaimsEntry.aspx?Formvalue=" + clm_hdr_id + "," + InboxSelectedItem.getDataKeyValue("frm_typ_code") + "," + InboxSelectedItem.getDataKeyValue("frm_typ_id") + "," + InboxSelectedItem.getDataKeyValue("org_usr_id") + ",EDIT,ClaimsMain" + "&DefaultToTrdx=" + document.getElementById("<%=hfDefaulttoTrdx.ClientID %>").value+"&ShowReportButton=" + document.getElementById("<%=hfShowRptButton.ClientID %>").value, InboxSelectedItem.getDataKeyValue("frmDesc"), null);
                                                            ViewClaimImg.disabled = false;
                                                        }
                                                        else if (result.split("|")[2] != "") {
                                                            wsClaims.GetAttachmentImage(result.split("|")[2],
                                                                function RunAttachmentSuccess(retval) {
                                                                    if (retval.split("|")[0] == "SUCCESS") {
                                                                        document.getElementById("<%= hfFileName.ClientID %>").value = retval.split("|")[1];
                                                                               document.getElementById("<%=btnViewAttach.ClientID %>").click();
                                                                               GetRadWindow().BrowserWindow.openNewWindow("Claims/ClaimsEntry.aspx?Formvalue=" + clm_hdr_id + "," + InboxSelectedItem.getDataKeyValue("frm_typ_code") + "," + InboxSelectedItem.getDataKeyValue("frm_typ_id") + "," + InboxSelectedItem.getDataKeyValue("org_usr_id") + ",EDIT,ClaimsMain" + "&DefaultToTrdx=" + document.getElementById("<%=hfDefaulttoTrdx.ClientID %>").value+"&ShowReportButton=" + document.getElementById("<%=hfShowRptButton.ClientID %>").value, InboxSelectedItem.getDataKeyValue("frmDesc"), null);
                                                                               ViewClaimImg.disabled = false;
                                                                           }
                                                                           else {
                                                                               alert(retval.split("|")[0]);
                                                                               GetRadWindow().BrowserWindow.openNewWindow("Claims/ClaimsEntry.aspx?Formvalue=" + clm_hdr_id + "," + InboxSelectedItem.getDataKeyValue("frm_typ_code") + "," + InboxSelectedItem.getDataKeyValue("frm_typ_id") + "," + InboxSelectedItem.getDataKeyValue("org_usr_id") + ",EDIT,ClaimsMain" + "&DefaultToTrdx=" + document.getElementById("<%=hfDefaulttoTrdx.ClientID %>").value+"&ShowReportButton=" + document.getElementById("<%=hfShowRptButton.ClientID %>").value, InboxSelectedItem.getDataKeyValue("frmDesc"), null);
                                                                        ViewClaimImg.disabled = false;
                                                                    }
                                                                },
                                                                function RunAttachmentFailure(retval) {
                                                                    ViewClaimImg.disabled = false;
                                                                    alert(retval.get_message());
                                                                });
                                                        }
                                                        else {
                                                            GetRadWindow().BrowserWindow.openNewWindow("Claims/ClaimsEntry.aspx?Formvalue=" + clm_hdr_id + "," + InboxSelectedItem.getDataKeyValue("frm_typ_code") + "," + InboxSelectedItem.getDataKeyValue("frm_typ_id") + "," + InboxSelectedItem.getDataKeyValue("org_usr_id") + ",EDIT,ClaimsMain" + "&DefaultToTrdx=" + document.getElementById("<%=hfDefaulttoTrdx.ClientID %>").value+"&ShowReportButton=" + document.getElementById("<%=hfShowRptButton.ClientID %>").value, InboxSelectedItem.getDataKeyValue("frmDesc"), null);
                                        ViewClaimImg.disabled = false;
                                    }
                                }
                                else {
                                    alert(result);
                                    GetRadWindow().BrowserWindow.openNewWindow("Claims/ClaimsEntry.aspx?Formvalue=" + clm_hdr_id + "," + InboxSelectedItem.getDataKeyValue("frm_typ_code") + "," + InboxSelectedItem.getDataKeyValue("frm_typ_id") + "," + InboxSelectedItem.getDataKeyValue("org_usr_id") + ",EDIT,ClaimsMain", InboxSelectedItem.getDataKeyValue("frmDesc"), null);
                                    ViewClaimImg.disabled = false;
                                }
                            },
                            function GetClaimAttachmentFailure(result) {
                                ViewClaimImg.disabled = false;
                                alert(result.get_message());
                            });
                    }
                    else {
                        var rgClaimsOutbox = $find("<%= rgClaimsOutbox.ClientID %>").get_masterTableView();
                        var OutboxSelectedItem = $find("<%= rgClaimsOutbox.ClientID %>").get_masterTableView().get_selectedItems()[0];
                        var clm_hdr_id = OutboxSelectedItem.getDataKeyValue("clm_hdr_id");
                        var orig_clm_hdr_id = "";
                        if (OutboxSelectedItem.getDataKeyValue("orig_clm_hdr_id") != null) {
                            orig_clm_hdr_id = OutboxSelectedItem.getDataKeyValue("orig_clm_hdr_id");
                        }
                        PageMethods.GetAttachment(clm_hdr_id, orig_clm_hdr_id, ReportType,
                            function GetClaimAttachmentSuccess(result) {
                                if (result.split("|")[0] == "SUCCESS") {
                                    if (result.split("|")[1] != "") {
                                        document.getElementById("<%= hfFileName.ClientID %>").value = result.split("|")[1];
                                                            document.getElementById("<%= btnform.ClientID %>").click();
                                                            GetRadWindow().BrowserWindow.openNewWindow("Claims/ClaimsEntry.aspx?Formvalue=" + clm_hdr_id + "," + OutboxSelectedItem.getDataKeyValue("frm_typ_code") + "," + OutboxSelectedItem.getDataKeyValue("frm_typ_id") + "," + OutboxSelectedItem.getDataKeyValue("org_usr_id") + ",VIEW,ClaimsMain", OutboxSelectedItem.getDataKeyValue("frmDesc"), null);
                                                            ViewClaimImg.disabled = false;
                                                        }
                                                        else if (result.split("|")[2] != "") {
                                                            wsClaims.GetAttachmentImage(result.split("|")[2],
                                                                function RunAttachmentSuccess(retval) {
                                                                    if (retval.split("|")[0] == "SUCCESS") {
                                                                        document.getElementById("<%= hfFileName.ClientID %>").value = retval.split("|")[1];
                                                                            document.getElementById("<%=btnViewAttach.ClientID %>").click();
                                                        GetRadWindow().BrowserWindow.openNewWindow("Claims/ClaimsEntry.aspx?Formvalue=" + clm_hdr_id + "," + OutboxSelectedItem.getDataKeyValue("frm_typ_code") + "," + OutboxSelectedItem.getDataKeyValue("frm_typ_id") + "," + OutboxSelectedItem.getDataKeyValue("org_usr_id") + ",VIEW,ClaimsMain", OutboxSelectedItem.getDataKeyValue("frmDesc"), null);
                                                        ViewClaimImg.disabled = false;
                                                    }
                                                    else {
                                                        alert(retval.split("|")[0]);
                                                        GetRadWindow().BrowserWindow.openNewWindow("Claims/ClaimsEntry.aspx?Formvalue=" + clm_hdr_id + "," + OutboxSelectedItem.getDataKeyValue("frm_typ_code") + "," + OutboxSelectedItem.getDataKeyValue("frm_typ_id") + "," + OutboxSelectedItem.getDataKeyValue("org_usr_id") + ",VIEW,ClaimsMain", OutboxSelectedItem.getDataKeyValue("frmDesc"), null);
                                                        ViewClaimImg.disabled = false;
                                                    }
                                                },
                                                function RunAttachmentFailure(retval) {
                                                    ViewClaimImg.disabled = false;
                                                    alert(retval.get_message());
                                                });
                                        }
                                        else {
                                            GetRadWindow().BrowserWindow.openNewWindow("Claims/ClaimsEntry.aspx?Formvalue=" + clm_hdr_id + "," + OutboxSelectedItem.getDataKeyValue("frm_typ_code") + "," + OutboxSelectedItem.getDataKeyValue("frm_typ_id") + "," + OutboxSelectedItem.getDataKeyValue("org_usr_id") + ",VIEW,ClaimsMain", OutboxSelectedItem.getDataKeyValue("frmDesc"), null);
                                            ViewClaimImg.disabled = false;
                                        }
                                    }
                                    else {
                                        alert(result);
                                        GetRadWindow().BrowserWindow.openNewWindow("Claims/ClaimsEntry.aspx?Formvalue=" + clm_hdr_id + "," + OutboxSelectedItem.getDataKeyValue("frm_typ_code") + "," + OutboxSelectedItem.getDataKeyValue("frm_typ_id") + "," + OutboxSelectedItem.getDataKeyValue("org_usr_id") + ",VIEW,ClaimsMain", OutboxSelectedItem.getDataKeyValue("frmDesc"), null);
                                        ViewClaimImg.disabled = false;
                                    }

                                },
                                function GetClaimAttachmentFailure(result) {
                                    ViewClaimImg.disabled = false;
                                    alert(result.get_message());
                                });
                        }
                    }
                }

                function rbGetClaims_OnClientClicking(sender, args) {
                    $find("<%= rgClaimsInbox.ClientID %>").get_masterTableView().clearSelectedItems();
                $find("<%= rgClaimsOutbox.ClientID %>").get_masterTableView().clearSelectedItems();
                    $telerik.$("#rbSearch").click();
                }

                function rbSearch_OnClientClicking(sender, args) {
                    var rgClaimsInbox = $find("<%= rgClaimsInbox.ClientID %>");
                var rgClaimsOutbox = $find("<%= rgClaimsOutbox.ClientID %>");
                var rpbClaimsMain = $find("<%= rpbClaimsMain.ClientID %>").get_expandedItem().get_value();

                if (document.getElementById("<%= cbPay.ClientID %>").checked || document.getElementById("<%= cbCancel.ClientID %>").checked || document.getElementById("<%= cbAll.ClientID %>").checked) {
                        var returnMsg = CheckValidation(rpbClaimsMain);
                        if (returnMsg == "TRUE") {
                            if (rpbClaimsMain == "INBOX") {
                                BindClaimInboxOutbox(rgClaimsInbox, "INBOX");
                            }
                            else {
                                BindClaimInboxOutbox(rgClaimsOutbox, "OUTBOX");
                            }
                        }
                        else if (returnMsg == "FALSE") {
                            alert("Please provide search criteria to see claims");
                        }
                    }
                    else {
                        if (rpbClaimsMain == "INBOX") {
                            var GridHasChanges = rgClaimsInbox.get_batchEditingManager().hasChanges(rgClaimsInbox.get_masterTableView());
                            if (GridHasChanges == true) {
                                if (confirm("There are unsaved changes. Are you sure you want to continue?") == true) {
                                    BindClaimInboxOutbox(rgClaimsInbox, "INBOX");
                                }
                            }
                            else {
                                BindClaimInboxOutbox(rgClaimsInbox, "INBOX");
                            }
                        }
                        else {
                            BindClaimInboxOutbox(rgClaimsOutbox, "OUTBOX");
                        }
                    }
                }

                function rbClear_OnClientClicked(sender, args) {
                    var rpbClaimsMain = $find("<%= rpbClaimsMain.ClientID %>").get_expandedItem().get_value();
                var rgClaimsInbox = $find("<%= rgClaimsInbox.ClientID %>");
                var rgClaimsOutbox = $find("<%= rgClaimsOutbox.ClientID %>");
                var sender;
                var ReturnMag = "";
                if (rpbClaimsMain == "INBOX") {
                    sender = rgClaimsInbox;
                }
                else {
                    sender = rgClaimsOutbox;
                }
                var filterRow = $telerik.$(sender.get_element()).find(".rgFilterRow");

                $telerik.findElement(filterRow[0], "claim_ref").value = "";
                $telerik.findElement(filterRow[0], "grp_num").value = "";
                $telerik.findElement(filterRow[0], "description").value = "";
                $telerik.findElement(filterRow[0], "in_claim_age").value = "";
                $telerik.findElement(filterRow[0], "username").value = "";
                $telerik.findElement(filterRow[0], "received_date").value = "";
                $telerik.findElement(filterRow[0], "patient_fid_ssn").value = "";
                $telerik.findElement(filterRow[0], "patient_member_id").value = "";
                $telerik.findElement(filterRow[0], "patient_last_name").value = "";
                $telerik.findElement(filterRow[0], "patient_first_name").value = "";
                $telerik.findElement(filterRow[0], "provider_fid_ssn").value = "";
                $telerik.findElement(filterRow[0], "provider_last_name").value = "";
                $telerik.findElement(filterRow[0], "provider_first_name").value = "";

                var prv_examiner = $telerik.findElement(filterRow[0], "prv_examiner");
                if (prv_examiner != null) {
                    prv_examiner.value = "";
                }

                var clm_paid_amt = $telerik.findElement(filterRow[0], "clm_paid_amt");
                if (clm_paid_amt != null) {
                    clm_paid_amt.value = "";
                }
                $telerik.findElement(filterRow[0], "acc_lvl_code").value = "";
                $telerik.findElement(filterRow[0], "frm_typ_code").value = "";

                var SuspendClaim = $telerik.findElement(filterRow[0], "SuspendClaim");
                if (SuspendClaim != null) {
                    SuspendClaim.value = "";
                }
                if (document.getElementById("<%= cbPay.ClientID %>").checked || document.getElementById("<%= cbCancel.ClientID %>").checked || document.getElementById("<%= cbAll.ClientID %>").checked) {
                        if (rpbClaimsMain == "INBOX") {
                            BindClaimsEmptyGrid(rgClaimsInbox);
                        }
                        else if (rpbClaimsMain == "OUTBOX") {
                            BindClaimsEmptyGrid(rgClaimsOutbox);
                        }
                    } else {
                        if (rpbClaimsMain == "INBOX") {
                            BindClaimInboxOutbox(rgClaimsInbox, "INBOX");
                        }
                        else {
                            BindClaimInboxOutbox(rgClaimsOutbox, "OUTBOX");
                        }
                    }
                }


                function ClaimsMainGridCreated(sender, args) {
                    var browserWinHeight;
                    if (typeof (window.innerWidth) == 'number') {
                        //Non-IE                  
                        browserWinHeight = window.innerHeight;
                    } else if (document.documentElement && (document.documentElement.clientWidth || document.documentElement.clientHeight)) {
                        //IE 6+ in 'standards compliant mode'                   
                        browserWinHeight = document.documentElement.clientHeight;
                    } else if (document.body && (document.body.clientWidth || document.body.clientHeight)) {
                        //IE 4 compatible                  
                        browserWinHeight = document.body.clientHeight;
                    }

                    var decidedHt = browserWinHeight * 0.43;
                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                    if (scrollArea != null) {
                        if (decidedHt > dataHeight) {
                            scrollArea.style.height = dataHeight + 17 + "px";
                        }
                        else {
                            scrollArea.style.height = decidedHt + "px";
                        }
                    }
                }

                function rgClaimsInbox_OnCommand(sender, args) {
                    args.set_cancel(true);
                    var rgClaimsInbox = $find("<%= rgClaimsInbox.ClientID %>");
                if (restrictPageCommand == "N") {
                    if (document.getElementById("<%= cbPay.ClientID %>").checked || document.getElementById("<%= cbCancel.ClientID %>").checked || document.getElementById("<%= cbAll.ClientID %>").checked) {
                            var returnMsg = CheckValidation("INBOX");
                            if (returnMsg == "TRUE") {
                                BindClaimInboxOutbox(rgClaimsInbox, "INBOX");
                            }
                            else if (returnMsg == "FALSE") {
                                BindClaimsEmptyGrid(rgClaimsInbox);
                            }
                        }
                        else {
                            if (args.get_commandName() == "Filter" || args.get_commandName() == "Sort" || args.get_commandName() == "Page" || args.get_commandName() == "PageSize") {
                                var GridHasChanges = rgClaimsInbox.get_batchEditingManager().hasChanges(rgClaimsInbox.get_masterTableView());
                                if (GridHasChanges == true) {
                                    if (confirm("There are unsaved changes. Are you sure you want to continue?") == true) {
                                        BindClaimInboxOutbox(rgClaimsInbox, "INBOX");
                                    }
                                }
                                else {
                                    rgClaimsInbox.get_masterTableView().clearSelectedItems();
                                    BindClaimInboxOutbox(rgClaimsInbox, "INBOX");
                                }
                            }
                        }
                    }
                }

                function rgClaimsInbox_OnRowDataBound(sender, args) {
                    var cbNotePending = args.get_item().findElement("cbNotePending");
                    var rtbInboxClaimRef = args.get_item().findElement("rtbInboxClaimRef");
                    var rtbInboxPatientLName = args.get_item().findElement("rtbInboxPatientLName");
                    var patient_last_name = args.get_dataItem()["patient_last_name"];
                    var rtbInboxProvLName = args.get_item().findElement("rtbInboxProvLName");
                    var provider_last_name = args.get_dataItem()["provider_last_name"]
                    var color = args.get_dataItem()["claim_color"];
                    var ClaimRef = args.get_item().get_cell("claim_ref");
                    var StatusCode = args.get_item().get_cell("description");

                    if (args.get_dataItem()["claim_pending"] == "FALSE")
                        cbNotePending.checked = false;
                    else
                        cbNotePending.checked = true;


                    rtbInboxClaimRef.value = args.get_dataItem()["claim_ref"];

                    args.get_item().findElement("rtbInboxPatientSSN").value = args.get_dataItem()["patient_fid_ssn"];
                    args.get_item().findElement("rtbInboxPatientMemID").value = args.get_dataItem()["patient_member_id"];

                    rtbInboxPatientLName.value = patient_last_name;
                    rtbInboxPatientLName.title = patient_last_name;

                    args.get_item().findElement("rtbInboxProviderSSN").value = args.get_dataItem()["provider_fid_ssn"];

                    rtbInboxProvLName.value = provider_last_name;
                    rtbInboxProvLName.title = provider_last_name;

                    ClaimRef.style.backgroundColor = "";
                    rtbInboxClaimRef.style.color = "#000000";
                    if (color == "BLACK_ON_GRAY") {
                        ClaimRef.style.backgroundColor = "#808080";
                    }
                    else if (color == "WHITE_ON_DARKRED") {
                        ClaimRef.style.backgroundColor = "#8B0000";
                        rtbInboxClaimRef.style.color = "white";
                    }
                    else if (color == "WHITE_ON_BLACK") {
                        ClaimRef.style.backgroundColor = "#000000";
                        rtbInboxClaimRef.style.color = "white";
                    }
                    else if (color == "BLACK_ON_LIGHTYELLOW") {
                        ClaimRef.style.backgroundColor = "#FFFFAD";
                    }
                    else if (color == "BLACK_ON_LIGHTMAGENTA") {
                        ClaimRef.style.backgroundColor = "#FFBBFF";
                    }
                    else if (color == "BLACK_ON_LIGHTGREEN") {
                        ClaimRef.style.backgroundColor = "#90EE90";
                    }
                    else if (color == "WHITE_ON_BLUE") {
                        ClaimRef.style.backgroundColor = "#4C4CFF";
                        rtbInboxClaimRef.style.color = "white";
                    }
                    StatusCode.style.backgroundColor = "";
                    if (args.get_dataItem()["clm_sta_code_color"] == "BLACK_ON_LIGHTMAGENTA_AUDIT") {
                        StatusCode.style.backgroundColor = "#FFBBFF";
                    }
                }

                function rgClaimsOutbox_OnCommand(sender, args) {
                    args.set_cancel(true);
                    if (restrictPageCommand == "N") {
                        var rgClaimsOutbox = $find("<%= rgClaimsOutbox.ClientID %>");
                    if (document.getElementById("<%= cbPay.ClientID %>").checked || document.getElementById("<%= cbCancel.ClientID %>").checked || document.getElementById("<%= cbAll.ClientID %>").checked) {
                            var returnMsg = CheckValidation("OUTBOX");
                            if (returnMsg == "TRUE") {
                                BindClaimInboxOutbox(rgClaimsOutbox, "OUTBOX");
                            }
                            else if (returnMsg == "FALSE") {
                                BindClaimsEmptyGrid(rgClaimsOutbox);
                            }
                        }
                        else {
                            if (args.get_commandName() == "Filter" || args.get_commandName() == "Sort" || args.get_commandName() == "Page" || args.get_commandName() == "PageSize") {
                                rgClaimsOutbox.get_masterTableView().clearSelectedItems();
                                BindClaimInboxOutbox(rgClaimsOutbox, "OUTBOX");
                            }
                        }
                    }
                }

                function rgClaimsOutbox_OnRowDataBound(sender, args) {
                    var cbNotePending = args.get_item().findElement("cbNotePending");
                    var rtbOutboxClaimRef = args.get_item().findElement("rtbOutboxClaimRef");
                    var color = args.get_dataItem()["claim_color"];
                    var ClaimRef = args.get_item().get_cell("claim_ref");
                    var rtbOutboxPatientLName = args.get_item().findElement("rtbOutboxPatientLName");
                    var patient_last_name = args.get_dataItem()["patient_last_name"];
                    var rtbOutboxProvLName = args.get_item().findElement("rtbOutboxProvLName");
                    var provider_last_name = args.get_dataItem()["provider_last_name"];

                    if (args.get_dataItem()["claim_pending"] == "FALSE")
                        cbNotePending.checked = false;
                    else
                        cbNotePending.checked = true;

                    rtbOutboxClaimRef.value = args.get_dataItem()["claim_ref"];

                    args.get_item().findElement("rtbOutboxPatientSSN").value = args.get_dataItem()["patient_fid_ssn"];
                    args.get_item().findElement("rtbOutboxPatientMemID").value = args.get_dataItem()["patient_member_id"];

                    rtbOutboxPatientLName.value = patient_last_name;
                    rtbOutboxPatientLName.title = patient_last_name;

                    args.get_item().findElement("rtbOutboxProviderSSN").value = args.get_dataItem()["provider_fid_ssn"];

                    rtbOutboxProvLName.value = provider_last_name;
                    rtbOutboxProvLName.title = provider_last_name;

                    ClaimRef.style.backgroundColor = "";
                    rtbOutboxClaimRef.style.color = "#000000";

                    if (color == "BLACK_ON_GRAY") {
                        ClaimRef.style.backgroundColor = "#808080";
                    }
                    else if (color == "WHITE_ON_DARKRED") {
                        ClaimRef.style.backgroundColor = "#8B0000";
                        rtbOutboxClaimRef.style.color = "white";
                    }
                    else if (color == "WHITE_ON_BLACK") {
                        ClaimRef.style.backgroundColor = "#000000";
                        rtbOutboxClaimRef.style.color = "white";
                    }
                    else if (color == "BLACK_ON_LIGHTYELLOW") {
                        ClaimRef.style.backgroundColor = "#FFFFAD";
                    }
                    else if (color == "BLACK_ON_LIGHTMAGENTA") {
                        ClaimRef.style.backgroundColor = "#FFBBFF";
                    }
                    else if (color == "BLACK_ON_LIGHTGREEN") {
                        ClaimRef.style.backgroundColor = "#90EE90";
                    }
                    else if (color == "WHITE_ON_BLUE") {
                        ClaimRef.style.backgroundColor = "#4C4CFF";
                        rtbOutboxClaimRef.style.color = "white";
                    }
                }

                function rbInboxComplete_OnClientClicked(sender, args) {
                    var rgClaimsInbox = $find("<%= rgClaimsInbox.ClientID %>").get_masterTableView();
                if (rgClaimsInbox.get_selectedItems().length == 0) {
                    alert("Please select a claim.");
                }
                else {
                    $find("<%= ralpClaimsMain.ClientID %>").show("<%= tblClaimsMain.ClientID %>");
                        var selectedRows = rgClaimsInbox.get_selectedItems();
                        var l_HdrId = "";
                        for (var item = 0; item < selectedRows.length; item++) {
                            if (l_HdrId == "") {
                                l_HdrId = selectedRows[item].getDataKeyValue("clm_hdr_id");
                            }
                            else {
                                l_HdrId = l_HdrId + "," + selectedRows[item].getDataKeyValue("clm_hdr_id");
                            }
                        }
                        setCompleteFlag(l_HdrId, "Y");
                    }
                }

                function setCompleteFlag(l_HdrId, CompleteFlag) {
                    PageMethods.setCompleteFlag(l_HdrId, CompleteFlag, GetCompleteFlagSuccess, GetCompleteFlagFailure);
                }

                function GetCompleteFlagSuccess(result) {
                    if (result != "") {
                        var resultVal = result.split("|");
                        var finalresult = "";
                        for (i = 0; i < result.split("|").length; i++) {
                            finalresult = finalresult + resultVal[i] + ("\r\n");
                        }
                        $find("<%= rtbError.ClientID %>").set_value(finalresult);
                    $find("<%= rwError.ClientID %>").show();
                }
                if ($find("<%= rpbClaimsMain.ClientID %>").get_expandedItem().get_value() == "INBOX") {
                    BindClaimInboxOutbox($find("<%= rgClaimsInbox.ClientID %>"), "INBOX");
                }
                else {
                    BindClaimInboxOutbox($find("<%= rgClaimsOutbox.ClientID %>"), "OUTBOX");
                }
                $find("<%= ralpClaimsMain.ClientID %>").hide("<%= tblClaimsMain.ClientID %>");
                }

                function GetCompleteFlagFailure(result) {
                    alert(result.get_message());
                    $find("<%= ralpClaimsMain.ClientID %>").hide("<%= tblClaimsMain.ClientID %>");
                }

                function rbInboxHistory_OnClientClicked(sender, args) {
                    var rgClaimsInbox = $find("<%= rgClaimsInbox.ClientID %>").get_masterTableView();
                if (rgClaimsInbox.get_selectedItems().length > 1) {
                    alert("Please select only one claim to view History at a time.");
                }
                else if (rgClaimsInbox.get_selectedItems().length == 0) {
                    alert("Please select a claim.");
                }
                else {
                    document.getElementById("<%= ucClmHistoryView.ClientID %>" + "_hfClmHdrId").value = rgClaimsInbox.get_selectedItems()[0].getDataKeyValue("clm_hdr_id");
                    $find("<%= ucClmHistoryView.ClientID %>" + "_rwHistory").show();
                        ucClmHistory();
                    }
                    return false;
                }

                function rbInboxNotes_OnClientClicked(sender, args) {
                    var rgClaimsInbox = $find("<%= rgClaimsInbox.ClientID %>").get_masterTableView();
                if (rgClaimsInbox.get_selectedItems().length > 1) {
                    alert("Please select only one claim to view Notes at a time.");
                }
                else if (rgClaimsInbox.get_selectedItems().length == 0) {
                    alert("Please select a claim.");
                }
                else {
                    BindEmptyNotesGrid();
                    var grp_id = "";
                    document.getElementById("<%= ucClientNotes.ClientID %>" + "_hfExecFlag").value = "N";
                    document.getElementById("<%= ucClientNotes.ClientID %>" + "_hfContextId").value = "CLM_HDR_ID";
                    document.getElementById("<%= ucClientNotes.ClientID %>" + "_hfClmHdrID").value = rgClaimsInbox.get_selectedItems()[0].getDataKeyValue("clm_hdr_id");
                    document.getElementById("<%= ucClientNotes.ClientID %>" + "_hfPtyID").value = rgClaimsInbox.get_selectedItems()[0].getDataKeyValue("patient_pty_id");
                    document.getElementById("<%= ucClientNotes.ClientID %>" + "_hfProviderPtyId").value = rgClaimsInbox.get_selectedItems()[0].getDataKeyValue("provider_pty_id");
                    if (rgClaimsInbox.get_selectedItems()[0].getDataKeyValue("grp_id") != null) {
                        grp_id = rgClaimsInbox.get_selectedItems()[0].getDataKeyValue("grp_id");
                    }
                    document.getElementById("<%= ucClientNotes.ClientID %>" + "_hfGrpID").value = grp_id;
                    $find("<%= ucClientNotes.ClientID %>" + "_rwNotes").show();
                        GetBindNotes();
                    }
                }

                function rbtnOK_Click(sender, args) {
                    $find("<%=rwError.ClientID%>").close();
                    return false;
                }

                // Hide the Loading panel while show history window
                function hideAjax() {
                    $find("<%= ralpClaimsMain.ClientID %>").hide("<%= tblClaimsMain.ClientID %>");
                }

                function rbRoute_OnClientClicked(sender, args) {
                    var rgClaimsOutbox = $find("<%= rgClaimsOutbox.ClientID %>");
                if (rgClaimsOutbox.get_masterTableView().get_selectedItems().length == 0) {
                    alert("Please select a claim.");
                }
                else {
                    $find("<%= ralpClaimsMain.ClientID %>").show("<%= tblClaimsMain.ClientID %>");
                        var selectedRows = rgClaimsOutbox.get_masterTableView().get_selectedItems();
                        var l_HdrId = "";
                        for (var item = 0; item < selectedRows.length; item++) {
                            if (l_HdrId == "") {
                                l_HdrId = selectedRows[item].getDataKeyValue("clm_hdr_id");
                            }
                            else {
                                l_HdrId = l_HdrId + "," + selectedRows[item].getDataKeyValue("clm_hdr_id");
                            }
                        }
                        PageMethods.RouteClaim(l_HdrId, GetRouteClaimSuccess, GetRouteClaimFailure);
                    }
                }

                function GetRouteClaimSuccess(result) {
                    if (result != "") {
                        var resultVal = result.split("|");
                        var finalresult = "";
                        for (i = 0; i < result.split("|").length; i++) {
                            finalresult = finalresult + resultVal[i] + ("\r\n");
                        }
                        $find("<%= rtbError.ClientID %>").set_value(finalresult);
                    $find("<%= rwError.ClientID %>").show();
                }
                $find("<%= ralpClaimsMain.ClientID %>").hide("<%= tblClaimsMain.ClientID %>");
                BindClaimInboxOutbox($find("<%= rgClaimsOutbox.ClientID %>"), "OUTBOX");
                }

                function GetRouteClaimFailure(result) {
                    alert(result.get_message());
                    $find("<%= ralpClaimsMain.ClientID %>").hide("<%= tblClaimsMain.ClientID %>");
                }

                function rbOutboxHistory_OnClientClicked(sender, args) {
                    var rgClaimsOutbox = $find("<%= rgClaimsOutbox.ClientID %>").get_masterTableView();
                if (rgClaimsOutbox.get_selectedItems().length > 1) {
                    alert("Please select only one claim to View History at a time.");
                }
                else if (rgClaimsOutbox.get_selectedItems().length == 0) {
                    alert("Please select a claim.");
                }
                else {
                    document.getElementById("<%= ucClmHistoryView.ClientID %>" + "_hfClmHdrId").value = rgClaimsOutbox.get_selectedItems()[0].getDataKeyValue("clm_hdr_id");
                    $find("<%= ucClmHistoryView.ClientID %>" + "_rwHistory").show();
                        ucClmHistory();
                    }
                }

                function rbRetrieve_OnClientClicked(sender, args) {
                    var rgClaimsOutbox = $find("<%= rgClaimsOutbox.ClientID %>");
                if (rgClaimsOutbox.get_masterTableView().get_selectedItems().length == 0) {
                    alert("Please select a claim.");
                }
                else {
                    if (confirm("Do you want to retrieve the selected claims to the inbox?")) {
                        $find("<%= ralpClaimsMain.ClientID %>").show("<%= tblClaimsMain.ClientID %>");
                            var selectedRows = rgClaimsOutbox.get_masterTableView().get_selectedItems();
                            var l_HdrId = "";
                            for (var item = 0; item < selectedRows.length; item++) {
                                if (l_HdrId == "") {
                                    l_HdrId = selectedRows[item].getDataKeyValue("clm_hdr_id");
                                }
                                else {
                                    l_HdrId = l_HdrId + "," + selectedRows[item].getDataKeyValue("clm_hdr_id");
                                }
                            }
                            setCompleteFlag(l_HdrId, "N");
                        }
                    }
                }

                function rcbAssignedTo_OnClientDropDownClosed(sender, args) {
                    if (sender.get_text() != "" && sender.get_value() != "") {
                        document.getElementById("<%=hfAssignedToCodeCopy.ClientID %>").value = sender.get_text();
                    document.getElementById("<%=hfAssignedToIDCopy.ClientID %>").value = sender.get_value();
                        document.getElementById(sender.get_id().replace("username_rcbAssignedTo", "org_usr_id_hfEditOrgUsrId")).value = sender.get_value();
                    }
                }

                function rcbStatus_OnClientDropDownClosed(sender, args) {
                    if (sender.get_value() != "") {
                        document.getElementById(sender.get_id().replace("description_rcbStatus", "clm_sta_id_hfClmStaId")).value = sender.get_value();
                    }
                }

                function rgClaimsInbox_OnBatchEditCellValueChanged(sender, args) {
                    if (args.get_row().id.toString().indexOf("-") == -1) {
                        if (args.get_columnUniqueName() == "clm_sta_id" || args.get_columnUniqueName() == "org_usr_id") {
                            var dataItem = sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1];
                            var clm_hdr_id = dataItem.getDataKeyValue("clm_hdr_id");
                            var old_clm_sta_id = dataItem.getDataKeyValue("clm_sta_id");
                            var old_org_usr_id = dataItem.getDataKeyValue("org_usr_id");
                            if (args.get_columnUniqueName() == "clm_sta_id") {
                                var clm_sta_id = args.get_editorValue();
                                var org_usr_id = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "org_usr_id"));
                            }
                            else {
                                var clm_sta_id = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "clm_sta_id"));
                                var org_usr_id = args.get_editorValue();
                            }
                            var rlbClaimInbox = $find("<%= rlbClaimInbox.ClientID %>");
                            var matchItem = rlbClaimInbox.findItemByValue(clm_hdr_id);
                            if (matchItem == null) {
                                var item = new Telerik.Web.UI.RadListBoxItem();
                                item.set_text(clm_sta_id + "|" + org_usr_id);
                                item.set_value(clm_hdr_id);
                                rlbClaimInbox.trackChanges();
                                rlbClaimInbox.get_items().add(item);
                                rlbClaimInbox.commitChanges();
                            }
                            else {
                                if (clm_sta_id != old_clm_sta_id || org_usr_id != old_org_usr_id) {
                                    matchItem.set_text(clm_sta_id + "|" + org_usr_id);
                                }
                                else {
                                    rlbClaimInbox.trackChanges();
                                    rlbClaimInbox.get_items().remove(matchItem);
                                    rlbClaimInbox.commitChanges();
                                }
                            }
                        }
                    }
                }

                function rgClaimsInbox_OnBatchEditClosed(sender, args) {
                    if (args.get_columnUniqueName() == "clm_sta_id") {
                        ClaimsMainGridCreated($find("<%= rgClaimsInbox.ClientID %>"), '');
                    }
                }

                function ibSaveChanges_OnClientClick(sender) {
                    var rgClaimsInbox = $find("<%= rgClaimsInbox.ClientID %>");
                if (rgClaimsInbox.get_batchEditingManager().hasChanges(rgClaimsInbox.get_masterTableView()) != true) {
                    alert("No changes to save");
                } else {
                    var result;
                    var ClaimsInboxHasChanges = rgClaimsInbox.get_batchEditingManager().hasChanges(rgClaimsInbox.get_masterTableView());
                    if (ClaimsInboxHasChanges == true) {
                        result = FormClaimInboxXml();
                        if (result == false) {
                            return false;
                        }
                        $find("<%= ralpClaimsMain.ClientID %>").show("<%= tblClaimsMain.ClientID %>");
                            PageMethods.ClmInbox_Update("<CLAIM_HDR>" + ClaimInboxXml + "</CLAIM_HDR>", ClmInboxUpdateSuccess, ClmInboxUpdateFailure);
                        }
                    }
                    return false;
                }

                function ClmInboxUpdateSuccess(result) {
                    if (result == "SUCCESS") {
                        var rgClaimsInbox = $find("<%= rgClaimsInbox.ClientID %>");
                    BindClaimInboxOutbox(rgClaimsInbox, "INBOX");
                }
                else {
                    alert(result);
                }
                $find("<%= ralpClaimsMain.ClientID %>").hide("<%= tblClaimsMain.ClientID %>");
                }

                function ClmInboxUpdateFailure(result) {
                    alert(result.get_message());
                    $find("<%= ralpClaimsMain.ClientID %>").hide("<%= tblClaimsMain.ClientID %>");
                }

                function FormClaimInboxXml() {
                    var result;
                    ClaimInboxXml = "";
                    //for update items
                    var rlbClaimInbox = $find("<%= rlbClaimInbox.ClientID %>");
                    var listBoxItemCount = rlbClaimInbox.get_items().get_count();
                    for (var listItemIndex = 0; listItemIndex < listBoxItemCount; listItemIndex++) {
                        var item = rlbClaimInbox.getItem(listItemIndex);
                        if (item.get_text().split("|")[0] == "" || item.get_text().split("|")[1] == "") {
                            return false;
                        }
                        AppendClaimInboxXml(item.get_value(), item.get_text().split("|")[0], item.get_text().split("|")[1]);
                    }
                }

                function AppendClaimInboxXml(clm_hdr_id, clm_sta_id, org_usr_id) {

                    ClaimInboxXml = ClaimInboxXml + "<CLM_HDRS><CLM_HDR_ID>" + clm_hdr_id + "</CLM_HDR_ID>";
                    ClaimInboxXml = ClaimInboxXml + "<CLM_STA_ID>" + clm_sta_id + "</CLM_STA_ID>";
                    ClaimInboxXml = ClaimInboxXml + "<ORG_USR_ID>" + org_usr_id + "</ORG_USR_ID></CLM_HDRS>";
                }

                function rcbAssignedTo_OnClientItemsRequesting(sender, args) {
                    args.get_context()["matchStr"] = sender.get_text();
                }

                function ClearBatchEditingChanges(sender) {
                    if ($find("<%= rpbClaimsMain.ClientID %>").get_expandedItem().get_value() == "INBOX") {
                    $find("<%= rlbClaimInbox.ClientID %>").get_items().clear();

                        sender.get_batchEditingManager()._changes = {};
                        $('#' + sender.get_id() + ' td.rgBatchChanged').removeClass('rgBatchChanged')
                        sender.repaint();
                        return false;
                    }
                }
                function lbCancelChanges_OnClientClick(sender, args) {
                    var rgClaimsInbox = $find("<%= rgClaimsInbox.ClientID %>");
                    if (rgClaimsInbox.get_masterTableView().get_dataItems().length == 0)
                        return false;
                    var GridHasChanges = rgClaimsInbox.get_batchEditingManager().hasChanges(rgClaimsInbox.get_masterTableView());

                    if (GridHasChanges == true) {
                        if (confirm("There are unsaved changes. Are you sure you want to continue?") == false)
                            return false;
                    }

                    BindClaimInboxOutbox(rgClaimsInbox, "INBOX");
                    return false;
                }

                function rcbAssignedTo_onkeydown(sender, e) {
                    if (e.keyCode == '<%= Resources.ShortCutKeys.CopyField %>') {
                    if (document.getElementById("<%=hfAssignedToCodeCopy.ClientID %>").value != "" && document.getElementById("<%=hfAssignedToIDCopy.ClientID %>").value != "") {
                        $find(sender.id).set_text(document.getElementById("<%=hfAssignedToCodeCopy.ClientID %>").value);
                        $find(sender.id).requestItems();
                        document.getElementById(sender.id.replace("username_rcbAssignedTo", "org_usr_id_hfEditOrgUsrId")).value = document.getElementById("<%=hfAssignedToIDCopy.ClientID %>").value;
                            return false;
                        }
                    }
                }

            </script>
        </telerik:RadScriptBlock>
        <div>
            <table id="tblClaimsMain" runat="server" width="100%" style="table-layout: fixed"
                cellpadding="0" cellspacing="0" onkeydown="return tblClaimsMain_onkeydown(this, event);"
                tabindex="0">
                <tr>
                    <td valign="top">
                        <table id="tblClaims" cellpadding="0" cellspacing="0" runat="server" width="100%"
                            style="table-layout: fixed;">
                            <tr>
                                <td style="width: 60px;" valign="top">
                                    <asp:CheckBox ID="cbNote" runat="server" Text="Note?" Checked="true" TabIndex="1" />
                                </td>
                                <td style="width: 50px;" valign="top">
                                    <asp:CheckBox ID="cbPay" runat="server" Text="Pay?" onclick="return CheckBoxChecked();"
                                        TabIndex="2" />
                                </td>
                                <td style="width: 70px" valign="top">
                                    <asp:CheckBox ID="cbCancel" runat="server" Text="Cancel?" onclick="return CheckBoxChecked();"
                                        TabIndex="3" />
                                </td>
                                <td style="width: 80px" valign="top">
                                    <asp:CheckBox ID="cbAll" runat="server" Text="All Users?" onclick="return CheckBoxChecked();"
                                        TabIndex="4" />
                                </td>
                                <td style="width: 100px; padding-bottom: 2px" valign="top">
                                    <telerik:RadButton ID="rbGetClaims" runat="server" Text="Get Claims - F8" OnClientClicking="rbGetClaims_OnClientClicking"
                                        Width="90px" TabIndex="5" AutoPostBack="false">
                                    </telerik:RadButton>
                                </td>
                                <td style="width: 100px; padding-bottom: 2px" valign="top">
                                    <telerik:RadButton ID="rbClear" runat="server" AutoPostBack="false" OnClientClicked="rbClear_OnClientClicked"
                                        Width="90px" Text="Clear" TabIndex="6">
                                    </telerik:RadButton>
                                </td>
                                <td align="right" valign="top">
                                    <asp:Label ID="lblForm" runat="server" Text="Form"></asp:Label>
                                </td>
                                <td align="right" style="width: 110px" valign="top">
                                    <telerik:RadComboBox Filter="StartsWith" ID="rcbForms" runat="server" AppendDataBoundItems="true"
                                        Width="100px" EmptyMessage="Select" MarkFirstMatch="true" DropDownWidth="220px"
                                        DataValueField="frm_typ_id" DataTextField="frm_typ_code" HighlightTemplatedItems="true"
                                        TabIndex="7" AutoPostBack="false" EnableLoadOnDemand="true" OnClientItemsRequested="ClaimsMain_OnClientItemsRequested"
                                        OnClientSelectedIndexChanged="rcbForms_OnClientSelectedIndexChanged" ChangeTextOnKeyBoardNavigation="true"
                                        OnClientKeyPressing="ClaimsMain_OnClientKeyPressing">
                                        <HeaderTemplate>
                                            <table>
                                                <tr>
                                                    <td align="left" style="width: 80px; white-space: nowrap" valign="top">
                                                        <asp:Label ID="lblForm" runat="server" Text="Form Type">
                                                        </asp:Label>
                                                    </td>
                                                    <td align="left" style="width: 140px;" valign="top">
                                                        <asp:Label ID="lblDesc" runat="server" Text="Description">
                                                        </asp:Label>
                                                    </td>
                                                </tr>
                                            </table>
                                        </HeaderTemplate>
                                        <ClientItemTemplate>
                                                    <table>
                                                                   <tr>
                                                                      <td align="left" style="width: 80px;" valign="top" >
                                                                                   #= Attributes.frm_typ_code #     
                                                                                  </td>
                                                                             <td align="left" style="width: 140px;" valign="top" >
                                                                                   #= Attributes.description #     
                                                                                  </td>
                                                                                
                                                                              </tr>
                                                                                        </table>
                                        </ClientItemTemplate>
                                        <WebServiceSettings Path="../wsClaims.asmx" Method="GetrcbForms">
                                        </WebServiceSettings>
                                    </telerik:RadComboBox>
                                </td>
                                <td align="right" style="width: 60px; padding-bottom: 2px" valign="top">
                                    <telerik:RadButton ID="rbNew" runat="server" Text="New" AutoPostBack="false" OnClientClicked="rbNew_OnClientClicked"
                                        ToolTip="Enter value for New" TabIndex="8">
                                    </telerik:RadButton>
                                </td>
                            </tr>
                            <tr>
                                <td colspan="9" valign="top">
                                    <telerik:RadPanelBar ID="rpbClaimsMain" runat="server" Width="100%" ExpandMode="SingleExpandedItem"
                                        OnClientItemClicking="rpbClaimsMain_OnClientItemClicking" OnClientItemExpand="rpbClaimsMain_OnClientItemExpand">
                                        <Items>
                                            <telerik:RadPanelItem runat="server" Text="Inbox" Font-Bold="true" Value="INBOX"
                                                Expanded="true">
                                                <ContentTemplate>
                                                    <fieldset style="padding: 5px;">
                                                        <table width="100%" style="table-layout: fixed;">
                                                            <tr>
                                                                <td valign="top">
                                                                    <telerik:RadGrid ID="rgClaimsInbox" runat="server" AllowFilteringByColumn="true"
                                                                        PageSize="50" Width="100%" AllowMultiRowSelection="true" AllowSorting="true"
                                                                        PagerStyle-AlwaysVisible="true">
                                                                        <GroupingSettings CaseSensitive="false" />
                                                                        <ValidationSettings ValidationGroup="vgClmInbox" />
                                                                        <ClientSettings>
                                                                            <Selecting AllowRowSelect="true" />
                                                                            <Scrolling AllowScroll="true" UseStaticHeaders="true" FrozenColumnsCount="8" SaveScrollPosition="true" />
                                                                            <ClientEvents OnGridCreated="ClaimsMainGridCreated" OnCommand="rgClaimsInbox_OnCommand"
                                                                                OnBatchEditClosed="rgClaimsInbox_OnBatchEditClosed" OnRowDataBound="rgClaimsInbox_OnRowDataBound"
                                                                                OnBatchEditCellValueChanged="rgClaimsInbox_OnBatchEditCellValueChanged" />
                                                                        </ClientSettings>
                                                                        <MasterTableView AutoGenerateColumns="False" ClientDataKeyNames="clm_hdr_id, frm_typ_code, patient_pty_id, provider_pty_id, grp_id, frm_typ_id, frmDesc, org_usr_id, prv_examiner, clm_paid_amt, claim_color, orig_clm_hdr_id"
                                                                            HeaderStyle-Font-Bold="true" HeaderStyle-HorizontalAlign="Center" HeaderStyle-Wrap="false"
                                                                            EditMode="Batch" AllowSorting="true" CommandItemDisplay="Top" HeaderStyle-VerticalAlign="top"
                                                                            AllowMultiColumnSorting="true" AllowPaging="true">
                                                                            <CommandItemSettings ShowAddNewRecordButton="false" />
                                                                            <BatchEditingSettings EditType="Row" OpenEditingEvent="Click" />
                                                                            <CommandItemTemplate>
                                                                                <table width="100%">
                                                                                    <tr>
                                                                                        <td style="padding-left: 10px; white-space: nowrap;">
                                                                                            <asp:ImageButton ID="ibSaveChanges" runat="server" ImageUrl="~\Picture\Save.gif"
                                                                                                OnClientClick="return ibSaveChanges_OnClientClick(this)" />
                                                                                        </td>
                                                                                        <td style="white-space: nowrap;">
                                                                                            <asp:LinkButton ID="lbSaveChanges" runat="server" Text="Save changes" OnClientClick="return ibSaveChanges_OnClientClick(this)"></asp:LinkButton>
                                                                                        </td>
                                                                                        <td style="padding-left: 10px; white-space: nowrap;">
                                                                                            <asp:ImageButton ID="ibCancelChanges" runat="server" ImageUrl="~\Picture\Cancel.gif"
                                                                                                OnClientClick="return lbCancelChanges_OnClientClick(this)" />
                                                                                        </td>
                                                                                        <td style="white-space: nowrap;">
                                                                                            <asp:LinkButton ID="lbCancelChanges" runat="server" Text="Cancel changes" OnClientClick="return lbCancelChanges_OnClientClick(this)"></asp:LinkButton>
                                                                                        </td>
                                                                                        <td align="right" style="width: 94%; white-space: nowrap;">
                                                                                        </td>
                                                                                        <td align="right" style="width: 40%; white-space: nowrap;">
                                                                                            <asp:ImageButton ID="imgHotKeys" runat="server" OnClientClick="return false" OnMouseOver="return imgHotKeys_OnMouseOver(this);"
                                                                                                ImageUrl="~/Picture/HotKeys.png" Height="18px" Width="18px" />
                                                                                        </td>
                                                                                        <td align="right" width="5%" style="white-space: nowrap;">
                                                                                            <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                                                Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" OnClientClick="return lbCancelChanges_OnClientClick(this)" />
                                                                                        </td>
                                                                                    </tr>
                                                                                </table>
                                                                            </CommandItemTemplate>
                                                                            <Columns>
                                                                                <telerik:GridClientSelectColumn UniqueName="ClinetSelectColumn" HeaderStyle-HorizontalAlign="Center"
                                                                                    ItemStyle-HorizontalAlign="Center" HeaderStyle-Width="30px" ItemStyle-VerticalAlign="Middle">
                                                                                </telerik:GridClientSelectColumn>
                                                                                <telerik:GridTemplateColumn UniqueName="InboxEdit" AllowFiltering="false">
                                                                                    <ItemTemplate>
                                                                                        <asp:ImageButton ID="imgEdit" runat="server" ToolTip="Edit Claim" ImageUrl="~/Picture/ClaimEntry.png"
                                                                                            OnClientClick="return imgEdit_OnClientClick(this)" Width="18px" Height="18px" />
                                                                                    </ItemTemplate>
                                                                                    <HeaderStyle Width="35px" HorizontalAlign="Center" VerticalAlign="Top" />
                                                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Middle" Wrap="false" />
                                                                                </telerik:GridTemplateColumn>
                                                                                <telerik:GridTemplateColumn DataField="claim_ref" HeaderText="Claim Num" SortExpression="claim_ref"
                                                                                    UniqueName="claim_ref" FilterControlWidth="80%" CurrentFilterFunction="StartsWith"
                                                                                    AndCurrentFilterFunction="StartsWith">
                                                                                    <ItemTemplate>
                                                                                        <asp:TextBox ID="rtbInboxClaimRef" runat="server" onkeydown="PreventBackSpaceTemp(this, event);"
                                                                                            ClientEvents-OnKeyPress="RestrictEnterKey" BackColor="Transparent" BorderColor="Transparent"
                                                                                            ForeColor="Black" ReadOnly="true" Width="100%"></asp:TextBox>
                                                                                    </ItemTemplate>
                                                                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="120px" />
                                                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Middle" />
                                                                                </telerik:GridTemplateColumn>
                                                                                <telerik:GridBoundColumn DataField="grp_num" HeaderText="Group" SortExpression="grp_num"
                                                                                    ReadOnly="true" UniqueName="grp_num" CurrentFilterFunction="StartsWith" AndCurrentFilterFunction="StartsWith"
                                                                                    HeaderStyle-Width="110px" FilterControlWidth="75%" ItemStyle-VerticalAlign="Middle">
                                                                                </telerik:GridBoundColumn>
                                                                                <telerik:GridTemplateColumn HeaderText="Status" HeaderStyle-Wrap="true" DataField="description"
                                                                                    CurrentFilterFunction="StartsWith" AndCurrentFilterFunction="StartsWith" UniqueName="description"
                                                                                    HeaderStyle-Width="120px" FilterControlWidth="70%" ItemStyle-Wrap="false" ItemStyle-VerticalAlign="Middle"
                                                                                    SortExpression="description">
                                                                                    <ClientItemTemplate>
                                                                                    #=description#
                                                                                    </ClientItemTemplate>
                                                                                    <EditItemTemplate>
                                                                                        <telerik:RadComboBox ID="rcbStatus" runat="server" EnableLoadOnDemand="true" AutoPostBack="false"
                                                                                            OnClientKeyPressing="ClaimsMain_OnClientKeyPressing" ChangeTextOnKeyBoardNavigation="true"
                                                                                            OnClientItemsRequested="ClaimsMain_OnClientItemsRequested" Filter="StartsWith"
                                                                                            TabIndex="10" MarkFirstMatch="true" HighlightTemplatedItems="true" OnClientDropDownClosed="rcbStatus_OnClientDropDownClosed"
                                                                                            Width="100px">
                                                                                            <WebServiceSettings Path="ClaimsMain.aspx" Method="GetStatus">
                                                                                            </WebServiceSettings>
                                                                                            <ClientItemTemplate>
                                                                                            #= Text#
                                                                                            </ClientItemTemplate>
                                                                                        </telerik:RadComboBox>
                                                                                        <asp:Label ID="lblManStatus" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                                                        <br />
                                                                                        <asp:RequiredFieldValidator ID="rfvStatus" runat="server" ControlToValidate="rcbStatus"
                                                                                            Display="Dynamic" ErrorMessage="Select the Status" Font-Size="Smaller" ForeColor="Red"
                                                                                            ValidationGroup="vgClmInbox"></asp:RequiredFieldValidator>
                                                                                    </EditItemTemplate>
                                                                                </telerik:GridTemplateColumn>
                                                                                <telerik:GridTemplateColumn DataField="clm_sta_id" UniqueName="clm_sta_id" AllowFiltering="false">
                                                                                    <EditItemTemplate>
                                                                                        <asp:HiddenField ID="hfClmStaId" runat="server" />
                                                                                    </EditItemTemplate>
                                                                                    <ClientItemTemplate>  
                                                                    #=clm_sta_id#                                                                                             
                                                                                    </ClientItemTemplate>
                                                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="0px" />
                                                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" />
                                                                                </telerik:GridTemplateColumn>
                                                                                <telerik:GridBoundColumn UniqueName="in_claim_age" DataField="in_claim_age" HeaderText="Age"
                                                                                    CurrentFilterFunction="EqualTo" AndCurrentFilterFunction="EqualTo" ReadOnly="true"
                                                                                    ItemStyle-HorizontalAlign="Right" HeaderStyle-Width="70px" FilterControlWidth="60%"
                                                                                    ItemStyle-VerticalAlign="Middle" SortExpression="in_claim_age">
                                                                                </telerik:GridBoundColumn>
                                                                                <telerik:GridTemplateColumn HeaderText="Assigned To" HeaderStyle-Wrap="true" DataField="username"
                                                                                    UniqueName="username" CurrentFilterFunction="StartsWith" AndCurrentFilterFunction="StartsWith"
                                                                                    HeaderStyle-Width="120px" FilterControlWidth="80%" ItemStyle-Wrap="false" ItemStyle-VerticalAlign="Middle"
                                                                                    SortExpression="username">
                                                                                    <ClientItemTemplate>
                                                                                    #=username#
                                                                                    </ClientItemTemplate>
                                                                                    <EditItemTemplate>
                                                                                        <telerik:RadComboBox ID="rcbAssignedTo" runat="server" MarkFirstMatch="true" EnableLoadOnDemand="true"
                                                                                            Width="100px" HighlightTemplatedItems="true" OnClientKeyPressing="ClaimsMain_OnClientKeyPressing"
                                                                                            DropDownWidth="550px" ChangeTextOnKeyBoardNavigation="true" AppendDataBoundItems="true"
                                                                                            TabIndex="11" OnClientItemsRequesting="rcbAssignedTo_OnClientItemsRequesting"
                                                                                            OnClientDropDownClosed="rcbAssignedTo_OnClientDropDownClosed" OnClientItemsRequested="ClaimsMain_OnClientItemsRequested"
                                                                                            onkeydown="return rcbAssignedTo_onkeydown(this, event)">
                                                                                            <WebServiceSettings Path="ClaimsMain.aspx" Method="GetUsers">
                                                                                            </WebServiceSettings>
                                                                                            <HeaderTemplate>
                                                                                                <table style="width: 505px" cellspacing="0" cellpadding="0">
                                                                                                    <tr>
                                                                                                        <td style="width: 155px;" align="left">
                                                                                                            <asp:Label ID="lblHeaderUsername" runat="server" Width="100px" Text="Username"></asp:Label>
                                                                                                        </td>
                                                                                                        <td style="width: 175px;" align="left">
                                                                                                            <asp:Label ID="lblHeaderLastName" runat="server" Width="100px" Text="Last Name"></asp:Label>
                                                                                                        </td>
                                                                                                        <td style="width: 175px;" align="left">
                                                                                                            <asp:Label ID="lblHeaderFirstName" runat="server" Width="100px" Text="First Name"></asp:Label>
                                                                                                        </td>
                                                                                                    </tr>
                                                                                                </table>
                                                                                            </HeaderTemplate>
                                                                                            <ClientItemTemplate>
                                                    <table style="width: 505px" cellspacing="0" cellpadding="0">
                                                        <tr>
                                                            <td style="width: 155px;" valign="top">
                                                                #= Text #
                                                            </td>
                                                            <td style="width: 175px;" valign="top">
                                                                #= Attributes.last_name #
                                                            </td>
                                                            <td style="width: 175px;" valign="top">
                                                                #= Attributes.first_name #
                                                            </td>
                                                        </tr>
                                                    </table>
                                                                                            </ClientItemTemplate>
                                                                                        </telerik:RadComboBox>
                                                                                        <asp:Label ID="lblManUser" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                                                        <br />
                                                                                        <asp:RequiredFieldValidator ID="rfvUser" runat="server" ControlToValidate="rcbAssignedTo"
                                                                                            Display="Dynamic" ErrorMessage="Select the User" Font-Size="Smaller" ForeColor="Red"
                                                                                            ValidationGroup="vgClmInbox"></asp:RequiredFieldValidator>
                                                                                    </EditItemTemplate>
                                                                                </telerik:GridTemplateColumn>
                                                                                <telerik:GridTemplateColumn DataField="org_usr_id" UniqueName="org_usr_id" AllowFiltering="false">
                                                                                    <EditItemTemplate>
                                                                                        <asp:HiddenField ID="hfEditOrgUsrId" runat="server" />
                                                                                    </EditItemTemplate>
                                                                                    <ClientItemTemplate>  
                                                                    #=org_usr_id#                                                                                             
                                                                                    </ClientItemTemplate>
                                                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="0px" />
                                                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" />
                                                                                </telerik:GridTemplateColumn>
                                                                                <telerik:GridTemplateColumn DataField="claim_pending" UniqueName="claim_pending"
                                                                                    HeaderText="Note Pend?" AllowFiltering="false">
                                                                                    <ItemTemplate>
                                                                                        <asp:CheckBox ID="cbNotePending" runat="server" Enabled="false" />
                                                                                    </ItemTemplate>
                                                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="80px" />
                                                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Middle" />
                                                                                </telerik:GridTemplateColumn>
                                                                                <telerik:GridDateTimeColumn DataField="received_date" HeaderText="Received" ReadOnly="true"
                                                                                    FilterControlWidth="75%" HeaderStyle-Width="110px" DataType="System.DateTime"
                                                                                    PickerType="None" SortExpression="received_date" FilterDateFormat="MM-dd-yyyy"
                                                                                    UniqueName="received_date" ItemStyle-HorizontalAlign="Center" ItemStyle-VerticalAlign="Middle"
                                                                                    ItemStyle-Width="110px" HeaderStyle-HorizontalAlign="Center" HeaderStyle-VerticalAlign="Top"
                                                                                    HeaderStyle-Font-Bold="true" ItemStyle-Wrap="false" CurrentFilterFunction="EqualTo"
                                                                                    AndCurrentFilterFunction="EqualTo">
                                                                                </telerik:GridDateTimeColumn>
                                                                                <telerik:GridTemplateColumn DataField="patient_fid_ssn" HeaderText="Patient" SortExpression="patient_fid_ssn"
                                                                                    CurrentFilterFunction="StartsWith" AndCurrentFilterFunction="StartsWith" UniqueName="patient_fid_ssn"
                                                                                    FilterControlWidth="70%">
                                                                                    <ItemTemplate>
                                                                                        <telerik:RadTextBox ID="rtbInboxPatientSSN" runat="server" onkeydown="PreventBackSpaceTemp(this, event);"
                                                                                            ClientEvents-OnKeyPress="RestrictEnterKey" BackColor="Transparent" BorderColor="Transparent"
                                                                                            ReadOnly="true" Width="100%">
                                                                                        </telerik:RadTextBox>
                                                                                    </ItemTemplate>
                                                                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Middle" />
                                                                                </telerik:GridTemplateColumn>
                                                                                <telerik:GridTemplateColumn DataField="patient_member_id" HeaderText="Member ID" SortExpression="patient_member_id"
                                                                                    CurrentFilterFunction="StartsWith" AndCurrentFilterFunction="StartsWith" UniqueName="patient_member_id"
                                                                                    FilterControlWidth="80%">
                                                                                    <ItemTemplate>
                                                                                        <telerik:RadTextBox ID="rtbInboxPatientMemID" runat="server" onkeydown="PreventBackSpaceTemp(this, event);"
                                                                                            ClientEvents-OnKeyPress="RestrictEnterKey" BackColor="Transparent" BorderColor="Transparent"
                                                                                            ReadOnly="true" Width="100%">
                                                                                        </telerik:RadTextBox>
                                                                                    </ItemTemplate>
                                                                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="120px" />
                                                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Middle" />
                                                                                </telerik:GridTemplateColumn>
                                                                                <telerik:GridTemplateColumn DataField="patient_last_name" HeaderText="Patient L Name"
                                                                                    SortExpression="patient_last_name" CurrentFilterFunction="StartsWith" AndCurrentFilterFunction="StartsWith"
                                                                                    UniqueName="patient_last_name" FilterControlWidth="80%">
                                                                                    <ItemTemplate>
                                                                                        <telerik:RadTextBox ID="rtbInboxPatientLName" runat="server" onkeydown="PreventBackSpaceTemp(this, event);"
                                                                                            ClientEvents-OnKeyPress="RestrictEnterKey" BackColor="Transparent" BorderColor="Transparent"
                                                                                            ReadOnly="true" Width="100%">
                                                                                        </telerik:RadTextBox>
                                                                                    </ItemTemplate>
                                                                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="120px" />
                                                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Middle" Wrap="false" />
                                                                                </telerik:GridTemplateColumn>
                                                                                <telerik:GridBoundColumn DataField="patient_first_name" HeaderText="Patient F Name"
                                                                                    ReadOnly="true" SortExpression="patient_first_name" UniqueName="patient_first_name"
                                                                                    CurrentFilterFunction="StartsWith" AndCurrentFilterFunction="StartsWith" FilterControlWidth="80%"
                                                                                    ItemStyle-VerticalAlign="Middle" HeaderStyle-Width="120px" ItemStyle-Wrap="false">
                                                                                </telerik:GridBoundColumn>
                                                                                <telerik:GridTemplateColumn DataField="provider_fid_ssn" HeaderText="Provider" SortExpression="provider_fid_ssn"
                                                                                    CurrentFilterFunction="StartsWith" AndCurrentFilterFunction="StartsWith" UniqueName="provider_fid_ssn"
                                                                                    FilterControlWidth="70%">
                                                                                    <ItemTemplate>
                                                                                        <telerik:RadTextBox ID="rtbInboxProviderSSN" runat="server" onkeydown="PreventBackSpaceTemp(this, event);"
                                                                                            ClientEvents-OnKeyPress="RestrictEnterKey" BackColor="Transparent" BorderColor="Transparent"
                                                                                            ReadOnly="true" Width="100%">
                                                                                        </telerik:RadTextBox>
                                                                                    </ItemTemplate>
                                                                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Middle" />
                                                                                </telerik:GridTemplateColumn>
                                                                                <telerik:GridTemplateColumn DataField="provider_last_name" HeaderText="Prov L Name"
                                                                                    SortExpression="provider_last_name" CurrentFilterFunction="StartsWith" AndCurrentFilterFunction="StartsWith"
                                                                                    UniqueName="provider_last_name" FilterControlWidth="80%">
                                                                                    <ItemTemplate>
                                                                                        <telerik:RadTextBox ID="rtbInboxProvLName" runat="server" onkeydown="PreventBackSpaceTemp(this, event);"
                                                                                            ClientEvents-OnKeyPress="RestrictEnterKey" BackColor="Transparent" BorderColor="Transparent"
                                                                                            ReadOnly="true" Width="100%">
                                                                                        </telerik:RadTextBox>
                                                                                    </ItemTemplate>
                                                                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="200px" />
                                                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Middle" Wrap="false" />
                                                                                </telerik:GridTemplateColumn>
                                                                                <telerik:GridBoundColumn DataField="provider_first_name" HeaderText="Prov F Name"
                                                                                    ReadOnly="true" SortExpression="provider_first_name" UniqueName="provider_first_name"
                                                                                    HeaderStyle-Width="120px" CurrentFilterFunction="StartsWith" AndCurrentFilterFunction="StartsWith"
                                                                                    FilterControlWidth="80%" ItemStyle-VerticalAlign="Middle" ItemStyle-Wrap="false">
                                                                                </telerik:GridBoundColumn>
                                                                                <telerik:GridBoundColumn DataField="prv_examiner" HeaderText="Prev Examiner" SortExpression="prv_examiner"
                                                                                    ReadOnly="true" UniqueName="prv_examiner" CurrentFilterFunction="StartsWith"
                                                                                    AndCurrentFilterFunction="StartsWith" HeaderStyle-Width="120px" FilterControlWidth="80%"
                                                                                    ItemStyle-VerticalAlign="Middle" ItemStyle-Wrap="false">
                                                                                </telerik:GridBoundColumn>
                                                                                <telerik:GridBoundColumn DataField="clm_paid_amt" HeaderText="Amount to Pay" SortExpression="clm_paid_amt"
                                                                                    DataFormatString="{0:n2}" ReadOnly="true" ItemStyle-HorizontalAlign="Right" UniqueName="clm_paid_amt"
                                                                                    CurrentFilterFunction="EqualTo" AndCurrentFilterFunction="EqualTo" HeaderStyle-Width="100px"
                                                                                    FilterControlWidth="70%" ItemStyle-VerticalAlign="Middle">
                                                                                </telerik:GridBoundColumn>
                                                                                <telerik:GridBoundColumn DataField="acc_lvl_code" HeaderText="Level" SortExpression="acc_lvl_code"
                                                                                    CurrentFilterFunction="StartsWith" AndCurrentFilterFunction="StartsWith" ReadOnly="true"
                                                                                    UniqueName="acc_lvl_code" HeaderStyle-Width="100px" FilterControlWidth="70%"
                                                                                    ItemStyle-VerticalAlign="Middle">
                                                                                </telerik:GridBoundColumn>
                                                                                <telerik:GridBoundColumn DataField="frm_typ_code" HeaderText="Form Type" SortExpression="frm_typ_code"
                                                                                    ReadOnly="true" UniqueName="frm_typ_code" CurrentFilterFunction="StartsWith"
                                                                                    AndCurrentFilterFunction="StartsWith" HeaderStyle-Width="100px" FilterControlWidth="70%"
                                                                                    ItemStyle-VerticalAlign="Middle">
                                                                                </telerik:GridBoundColumn>
                                                                            </Columns>
                                                                        </MasterTableView>
                                                                    </telerik:RadGrid>
                                                                    <telerik:RadListBox ID="rlbClaimInbox" runat="server" Style="display: none;">
                                                                    </telerik:RadListBox>
                                                                </td>
                                                            </tr>
                                                            <tr>
                                                                <td valign="top">
                                                                    <table align="right">
                                                                        <tr>
                                                                            <td valign="top">
                                                                                <telerik:RadButton ID="rbInboxComplete" runat="server" Text="Complete" Width="80px"
                                                                                    OnClientClicked="rbInboxComplete_OnClientClicked" AutoPostBack="false">
                                                                                </telerik:RadButton>
                                                                            </td>
                                                                            <td valign="top">
                                                                                <telerik:RadButton ID="rbInboxHistory" runat="server" Text="History" Width="80px"
                                                                                    OnClientClicked="rbInboxHistory_OnClientClicked" AutoPostBack="false">
                                                                                </telerik:RadButton>
                                                                            </td>
                                                                            <td valign="top">
                                                                                <telerik:RadButton ID="rbInboxNotes" runat="server" Text="Notes" Width="80px" OnClientClicked="rbInboxNotes_OnClientClicked"
                                                                                    AutoPostBack="false">
                                                                                </telerik:RadButton>
                                                                            </td>
                                                                        </tr>
                                                                    </table>
                                                                </td>
                                                            </tr>
                                                        </table>
                                                </ContentTemplate>
                                            </telerik:RadPanelItem>
                                        </Items>
                                        <Items>
                                            <telerik:RadPanelItem runat="server" Text="Outbox" Font-Bold="true" Value="OUTBOX">
                                                <ContentTemplate>
                                                    <table width="100%" style="table-layout: fixed;">
                                                        <tr>
                                                            <td valign="top">
                                                                <telerik:RadGrid ID="rgClaimsOutbox" runat="server" AllowFilteringByColumn="true"
                                                                    PageSize="50" AllowPaging="true" AllowMultiRowSelection="true" AllowSorting="true"
                                                                    PagerStyle-AlwaysVisible="true">
                                                                    <GroupingSettings CaseSensitive="false" />
                                                                    <ClientSettings>
                                                                        <Selecting AllowRowSelect="true" />
                                                                        <Scrolling AllowScroll="true" UseStaticHeaders="true" FrozenColumnsCount="6" ScrollHeight="220px" />
                                                                        <ClientEvents OnGridCreated="ClaimsMainGridCreated" OnCommand="rgClaimsOutbox_OnCommand"
                                                                            OnRowDataBound="rgClaimsOutbox_OnRowDataBound" />
                                                                    </ClientSettings>
                                                                    <MasterTableView AutoGenerateColumns="False" HeaderStyle-Font-Bold="true" HeaderStyle-HorizontalAlign="Center"
                                                                        HeaderStyle-Wrap="false" ClientDataKeyNames="clm_hdr_id, frm_typ_code, frm_typ_id, frmDesc, org_usr_id, orig_clm_hdr_id"
                                                                        AllowSorting="true" AllowMultiColumnSorting="true" CommandItemDisplay="None">
                                                                        <Columns>
                                                                            <telerik:GridClientSelectColumn UniqueName="ClinetSelectColumn" HeaderStyle-HorizontalAlign="Center"
                                                                                ItemStyle-HorizontalAlign="Center" HeaderStyle-Width="30px" ItemStyle-VerticalAlign="Middle">
                                                                            </telerik:GridClientSelectColumn>
                                                                            <telerik:GridTemplateColumn UniqueName="OutboxEdit" AllowFiltering="false">
                                                                                <ItemTemplate>
                                                                                    <asp:ImageButton ID="imgOutboxEdit" runat="server" ToolTip="View Claim" ImageUrl="~/Picture/ClaimEntry.png"
                                                                                        Width="18px" Height="18px" OnClientClick="return imgOutboxEdit_OnClientClick(this)" />
                                                                                </ItemTemplate>
                                                                                <HeaderStyle Width="35px" HorizontalAlign="Center" VerticalAlign="Top" />
                                                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Middle" Wrap="false" />
                                                                            </telerik:GridTemplateColumn>
                                                                            <telerik:GridTemplateColumn DataField="claim_ref" HeaderText="Claim Num" SortExpression="claim_ref"
                                                                                UniqueName="claim_ref" FilterControlWidth="80%" CurrentFilterFunction="StartsWith"
                                                                                AndCurrentFilterFunction="StartsWith">
                                                                                <ItemTemplate>
                                                                                    <asp:TextBox ID="rtbOutboxClaimRef" runat="server" onkeydown="PreventBackSpaceTemp(this, event);"
                                                                                        ClientEvents-OnKeyPress="RestrictEnterKey" BackColor="Transparent" BorderColor="Transparent"
                                                                                        ForeColor="Black" ReadOnly="true" Width="100%"></asp:TextBox>
                                                                                </ItemTemplate>
                                                                                <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="120px" />
                                                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Middle" />
                                                                            </telerik:GridTemplateColumn>
                                                                            <telerik:GridBoundColumn DataField="grp_num" HeaderText="Group" SortExpression="grp_num"
                                                                                ItemStyle-VerticalAlign="Middle" CurrentFilterFunction="StartsWith" AndCurrentFilterFunction="StartsWith"
                                                                                UniqueName="grp_num" HeaderStyle-Width="110px" FilterControlWidth="75%">
                                                                            </telerik:GridBoundColumn>
                                                                            <telerik:GridBoundColumn DataField="description" HeaderText="Status" SortExpression="description"
                                                                                ItemStyle-VerticalAlign="Middle" CurrentFilterFunction="StartsWith" AndCurrentFilterFunction="StartsWith"
                                                                                UniqueName="description" HeaderStyle-Width="120px" FilterControlWidth="80%">
                                                                            </telerik:GridBoundColumn>
                                                                            <telerik:GridBoundColumn UniqueName="in_claim_age" DataField="in_claim_age" HeaderText="Age"
                                                                                ItemStyle-VerticalAlign="Middle" SortExpression="in_claim_age" CurrentFilterFunction="EqualTo"
                                                                                AndCurrentFilterFunction="EqualTo" ItemStyle-HorizontalAlign="Right" HeaderStyle-Width="70px"
                                                                                FilterControlWidth="60%">
                                                                            </telerik:GridBoundColumn>
                                                                            <telerik:GridBoundColumn DataField="username" HeaderText="Assigned To" SortExpression="username"
                                                                                ItemStyle-VerticalAlign="Middle" CurrentFilterFunction="StartsWith" AndCurrentFilterFunction="StartsWith"
                                                                                UniqueName="username" HeaderStyle-Width="120px" ItemStyle-Wrap="false" FilterControlWidth="80%">
                                                                            </telerik:GridBoundColumn>
                                                                            <telerik:GridTemplateColumn DataField="claim_pending" UniqueName="claim_pending"
                                                                                SortExpression="claim_pending" HeaderText="Note Pend?" AllowFiltering="false">
                                                                                <ItemTemplate>
                                                                                    <asp:CheckBox ID="cbNotePending" runat="server" Enabled="false" />
                                                                                </ItemTemplate>
                                                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="80px" />
                                                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Middle" />
                                                                            </telerik:GridTemplateColumn>
                                                                            <telerik:GridDateTimeColumn DataField="received_date" HeaderText="Received" ReadOnly="true"
                                                                                FilterControlWidth="70%" HeaderStyle-Width="110px" DataType="System.DateTime"
                                                                                PickerType="None" SortExpression="received_date" FilterDateFormat="MM-dd-yyyy"
                                                                                UniqueName="received_date" ItemStyle-HorizontalAlign="Center" ItemStyle-VerticalAlign="Middle"
                                                                                ItemStyle-Width="110px" HeaderStyle-HorizontalAlign="Center" HeaderStyle-VerticalAlign="Top"
                                                                                HeaderStyle-Font-Bold="true" ItemStyle-Wrap="false" CurrentFilterFunction="EqualTo"
                                                                                AndCurrentFilterFunction="EqualTo">
                                                                            </telerik:GridDateTimeColumn>
                                                                            <telerik:GridTemplateColumn DataField="patient_fid_ssn" HeaderText="Patient" SortExpression="patient_fid_ssn"
                                                                                CurrentFilterFunction="StartsWith" AndCurrentFilterFunction="StartsWith" UniqueName="patient_fid_ssn"
                                                                                FilterControlWidth="70%">
                                                                                <ItemTemplate>
                                                                                    <telerik:RadTextBox ID="rtbOutboxPatientSSN" runat="server" onkeydown="PreventBackSpaceTemp(this, event);"
                                                                                        ClientEvents-OnKeyPress="RestrictEnterKey" BackColor="Transparent" BorderColor="Transparent"
                                                                                        ReadOnly="true" Width="100%">
                                                                                    </telerik:RadTextBox>
                                                                                </ItemTemplate>
                                                                                <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Middle" />
                                                                            </telerik:GridTemplateColumn>
                                                                            <telerik:GridTemplateColumn DataField="patient_member_id" HeaderText="Member ID" SortExpression="patient_member_id"
                                                                                CurrentFilterFunction="StartsWith" AndCurrentFilterFunction="StartsWith" UniqueName="patient_member_id"
                                                                                FilterControlWidth="80%">
                                                                                <ItemTemplate>
                                                                                    <telerik:RadTextBox ID="rtbOutboxPatientMemID" runat="server" onkeydown="PreventBackSpaceTemp(this, event);"
                                                                                        ClientEvents-OnKeyPress="RestrictEnterKey" BackColor="Transparent" BorderColor="Transparent"
                                                                                        ReadOnly="true" Width="100%">
                                                                                    </telerik:RadTextBox>
                                                                                </ItemTemplate>
                                                                                <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="120px" />
                                                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Middle" />
                                                                            </telerik:GridTemplateColumn>
                                                                            <telerik:GridTemplateColumn DataField="patient_last_name" HeaderText="Patient L Name"
                                                                                SortExpression="patient_last_name" CurrentFilterFunction="StartsWith" AndCurrentFilterFunction="StartsWith"
                                                                                UniqueName="patient_last_name" FilterControlWidth="80%">
                                                                                <ItemTemplate>
                                                                                    <telerik:RadTextBox ID="rtbOutboxPatientLName" runat="server" onkeydown="PreventBackSpaceTemp(this, event);"
                                                                                        ClientEvents-OnKeyPress="RestrictEnterKey" BackColor="Transparent" BorderColor="Transparent"
                                                                                        ReadOnly="true" Width="100%">
                                                                                    </telerik:RadTextBox>
                                                                                </ItemTemplate>
                                                                                <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="120px" />
                                                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Middle" Wrap="false" />
                                                                            </telerik:GridTemplateColumn>
                                                                            <telerik:GridBoundColumn DataField="patient_first_name" HeaderText="Patient F Name"
                                                                                ItemStyle-VerticalAlign="Middle" SortExpression="patient_first_name" UniqueName="patient_first_name"
                                                                                CurrentFilterFunction="StartsWith" AndCurrentFilterFunction="StartsWith" HeaderStyle-Width="120px"
                                                                                FilterControlWidth="80%" ItemStyle-Wrap="false">
                                                                            </telerik:GridBoundColumn>
                                                                            <telerik:GridBoundColumn DataField="acc_lvl_code" HeaderText="Level" SortExpression="acc_lvl_code"
                                                                                ItemStyle-VerticalAlign="Middle" UniqueName="acc_lvl_code" CurrentFilterFunction="StartsWith"
                                                                                AndCurrentFilterFunction="StartsWith" HeaderStyle-Width="100px" FilterControlWidth="70%">
                                                                            </telerik:GridBoundColumn>
                                                                            <telerik:GridTemplateColumn DataField="provider_fid_ssn" HeaderText="Provider" SortExpression="provider_fid_ssn"
                                                                                CurrentFilterFunction="StartsWith" AndCurrentFilterFunction="StartsWith" UniqueName="provider_fid_ssn"
                                                                                FilterControlWidth="70%">
                                                                                <ItemTemplate>
                                                                                    <telerik:RadTextBox ID="rtbOutboxProviderSSN" runat="server" onkeydown="PreventBackSpaceTemp(this, event);"
                                                                                        ClientEvents-OnKeyPress="RestrictEnterKey" BackColor="Transparent" BorderColor="Transparent"
                                                                                        ReadOnly="true" Width="100%">
                                                                                    </telerik:RadTextBox>
                                                                                </ItemTemplate>
                                                                                <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Middle" />
                                                                            </telerik:GridTemplateColumn>
                                                                            <telerik:GridTemplateColumn DataField="provider_last_name" HeaderText="Prov L Name"
                                                                                SortExpression="provider_last_name" CurrentFilterFunction="StartsWith" AndCurrentFilterFunction="StartsWith"
                                                                                UniqueName="provider_last_name" FilterControlWidth="80%">
                                                                                <ItemTemplate>
                                                                                    <telerik:RadTextBox ID="rtbOutboxProvLName" runat="server" onkeydown="PreventBackSpaceTemp(this, event);"
                                                                                        ClientEvents-OnKeyPress="RestrictEnterKey" BackColor="Transparent" BorderColor="Transparent"
                                                                                        ReadOnly="true" Width="100%">
                                                                                    </telerik:RadTextBox>
                                                                                </ItemTemplate>
                                                                                <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="200px" />
                                                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Middle" Wrap="false" />
                                                                            </telerik:GridTemplateColumn>
                                                                            <telerik:GridBoundColumn DataField="provider_first_name" HeaderText="Prov F Name"
                                                                                ItemStyle-VerticalAlign="Middle" SortExpression="provider_first_name" UniqueName="provider_first_name"
                                                                                CurrentFilterFunction="StartsWith" AndCurrentFilterFunction="StartsWith" HeaderStyle-Width="120px"
                                                                                FilterControlWidth="80%" ItemStyle-Wrap="false">
                                                                            </telerik:GridBoundColumn>
                                                                            <telerik:GridBoundColumn DataField="frm_typ_code" HeaderText="Form Type" SortExpression="frm_typ_code"
                                                                                ItemStyle-VerticalAlign="Middle" UniqueName="frm_typ_code" CurrentFilterFunction="StartsWith"
                                                                                AndCurrentFilterFunction="StartsWith" HeaderStyle-Width="100px" FilterControlWidth="70%">
                                                                            </telerik:GridBoundColumn>
                                                                            <telerik:GridBoundColumn DataField="SuspendClaim" HeaderText="Route Status" SortExpression="SuspendClaim"
                                                                                ItemStyle-VerticalAlign="Middle" UniqueName="SuspendClaim" HeaderStyle-Width="100px"
                                                                                CurrentFilterFunction="StartsWith" AndCurrentFilterFunction="StartsWith" FilterControlWidth="70%">
                                                                            </telerik:GridBoundColumn>
                                                                        </Columns>
                                                                    </MasterTableView>
                                                                </telerik:RadGrid>
                                                            </td>
                                                        </tr>
                                                        <tr>
                                                            <td width="100%">
                                                                <table align="right">
                                                                    <tr>
                                                                        <td valign="top">
                                                                            <telerik:RadButton ID="rbRetrieve" runat="server" Text="Retrieve" Width="80px" OnClientClicked="rbRetrieve_OnClientClicked"
                                                                                AutoPostBack="false">
                                                                            </telerik:RadButton>
                                                                        </td>
                                                                        <td valign="top">
                                                                            <telerik:RadButton ID="rbOutboxHistory" runat="server" Text="History" Width="80px"
                                                                                OnClientClicked="rbOutboxHistory_OnClientClicked" AutoPostBack="false">
                                                                            </telerik:RadButton>
                                                                        </td>
                                                                        <td valign="top">
                                                                            <telerik:RadButton ID="rbRoute" runat="server" Text="Route" Width="80px" OnClientClicked="rbRoute_OnClientClicked"
                                                                                AutoPostBack="false">
                                                                            </telerik:RadButton>
                                                                        </td>
                                                                    </tr>
                                                                </table>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </ContentTemplate>
                                            </telerik:RadPanelItem>
                                        </Items>
                                    </telerik:RadPanelBar>
                                    <asp:HiddenField ID="hfAuditClmStaId" runat="server" />
                                    <asp:HiddenField ID="hfHraplusFrmTypId" runat="server" />
                                    <asp:HiddenField ID="hfFlexFrmTypId" runat="server" />
                                    <asp:HiddenField ID="hfMedvivFrmTypId" runat="server" />
                                    <asp:HiddenField ID="hfPayClmStaId" runat="server" />
                                    <asp:HiddenField ID="hfPaidClmStaId" runat="server" />
                                    <asp:HiddenField ID="hfEstClmStaId" runat="server" />
                                    <asp:HiddenField ID="hfCancelClmStaId" runat="server" />
                                    <asp:HiddenField ID="hfUserIsAuditor" runat="server" />
                                    <asp:HiddenField ID="hfRoleCount" runat="server" />
                                    <asp:HiddenField ID="hfFileName" runat="server" />
                                    <asp:HiddenField ID="hfAssignedToCodeCopy" runat="server" />
                                    <asp:HiddenField ID="hfAssignedToIDCopy" runat="server" />
                                    <asp:HiddenField ID="hfShowRptButton" runat="server" />
                                    <asp:HiddenField ID="hfDefaultToTrdx" runat="server" />
                                    <UC:ucClmHistoryView ID="ucClmHistoryView" runat="server" />
                                    <UC:ucExecuteNote ID="ucExecuteNote" runat="server" />
                                    <UC:ucHotKeys ID="ucHotKeys" runat="server" />
                                    <asp:Button ID="btnform" runat="server" Style="display: none" />
                                    <asp:Button ID="btnViewAttach" runat="server" Style="display: none" />
                                    <telerik:RadButton ID="rbSearch" runat="server" OnClientClicking="rbSearch_OnClientClicking"
                                        AutoPostBack="false" Style="display: none">
                                    </telerik:RadButton>
                                    <div id="divNotes" runat="server" style="display: none;">
                                        <UC:ucClientNotes ID="ucClientNotes" runat="server" />
                                    </div>
                                </td>
                            </tr>
                            <tr>
                                <td valign="top">
                                    <telerik:RadWindow ID="rwError" runat="server" Behaviors="Close, Move, Resize" Height="250px"
                                        Style="display: none" DestroyOnClose="true" VisibleStatusbar="false" Title="Result"
                                        Modal="true" Width="680px">
                                        <ContentTemplate>
                                            <table id="tblResult" runat="server" width="650px">
                                                <tr>
                                                    <td valign="top">
                                                        <telerik:RadTextBox ID="rtbError" runat="server" TextMode="MultiLine" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                            onkeydown="PreventBackSpaceTemp(this, event);" Width="95%" Height="150px" ReadOnly="true">
                                                        </telerik:RadTextBox>
                                                    </td>
                                                </tr>
                                                <tr>
                                                    <td align="center" valign="top">
                                                        <telerik:RadButton ID="rbtnOK" runat="server" Text="OK" OnClientClicking="rbtnOK_Click"
                                                            AutoPostBack="false">
                                                        </telerik:RadButton>
                                                    </td>
                                                </tr>
                                            </table>
                                        </ContentTemplate>
                                    </telerik:RadWindow>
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
