<%@ Page Language="VB" AutoEventWireup="false" CodeFile="CreditCardReconNew.aspx.vb"
    Inherits="Account_CreditCardReconNew" %>

<%@ Register Src="~/Tools/ucFindBnkAccnts.ascx" TagName="ucFindBnkAccnts" TagPrefix="UC" %>
<%@ Register Src="~/Tools/ucBankAccForGrid.ascx" TagName="ucBankAccForGrid" TagPrefix="UC" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
    <title></title>
</head>
<body>
    <form id="fmCreditCardRecon" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmCreditCardRecon" runat="server" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
                </asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpCreditCardRecon" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="ramPayChkRecon" runat="server">
            <ClientEvents OnRequestStart="onRequestStart" />
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbCreditCardRecon" runat="server">
            <script type="text/javascript">

                var ChkRegisterXML = "";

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
                    var rgChkRegister = $find("<%= rgChkRegister.ClientID %>");
                    rgChkRegister.get_masterTableView().hideFilterItem();
                    $telerik.findElement(rgChkRegister.get_element(), "lbRecClearFilter").style.display = "none";
                    BindChkRegister();
                }

                function rcbBankAcc_OnClientDropDownOpening(sender, args) {
                    if ($find("<%= rgChkRegister.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgChkRegister.ClientID %>").get_masterTableView()) == true) {
                        alert("Please save or cancel changes");
                        args.set_cancel(true);
                    }
                }

                function rcbBankAcc_OnClientSelectedIndexChanged(sender, args) {
                    if (args.get_item() != null) {
                        var bnk_acc_id = sender.get_value();
                        var desc = args.get_item().get_attributes().getAttribute("Description");
                        var bnk_acc_num = args.get_item().get_attributes().getAttribute("AccNum");
                        $find("<%= rtbDesc.ClientID %>").set_value(desc);
                        document.getElementById("<%= hfBnkAccId.ClientID %>").value = bnk_acc_id;
                    }
                    $find("<%= rgChkRegister.ClientID %>").get_masterTableView().set_dataSource(new Array());
                    $find("<%= rgChkRegister.ClientID %>").get_masterTableView().set_virtualItemCount(0);
                    $find("<%= rgChkRegister.ClientID %>").get_masterTableView().dataBind();
                    rgChkRegister_OnGridCreated($find("<%= rgChkRegister.ClientID %>"), '');
                }

                function ucFindBnkAcctsReturn(bnk_acc_id, bnk_acc_code, desc) {
                    document.getElementById("<%= hfBnkAccId.ClientID %>").value = bnk_acc_id;
                    $find("<%= rtbDesc.ClientID %>").set_value(desc);
                    var rcbBankAcc = $find("<%= ucBankAccForGrid.ClientID %>_rcbBankAcc");
                    rcbBankAcc.set_text(bnk_acc_code);
                    $find("<%= rgChkRegister.ClientID %>").get_masterTableView().set_dataSource(new Array());
                    $find("<%= rgChkRegister.ClientID %>").get_masterTableView().set_virtualItemCount(0);
                    $find("<%= rgChkRegister.ClientID %>").get_masterTableView().dataBind();
                    rgChkRegister_OnGridCreated($find("<%= rgChkRegister.ClientID %>"), '');
                }

                function rcbBankAcc_OnClientBlur(sender, args) {
                    if (sender.get_value() == "") {
                        $find("<%= rtbDesc.ClientID %>").set_value("");
                        document.getElementById("<%= hfBnkAccId.ClientID %>").value = "0";
                        $find("<%= rgChkRegister.ClientID %>").get_masterTableView().set_dataSource(new Array());
                        $find("<%= rgChkRegister.ClientID %>").get_masterTableView().set_virtualItemCount(0);
                        $find("<%= rgChkRegister.ClientID %>").get_masterTableView().dataBind();
                        rgChkRegister_OnGridCreated($find("<%= rgChkRegister.ClientID %>"), '');
                    }
                }

                function rgChkRegister_OnGridCreated(sender, args) {
                    var browserWinHeight = document.body.clientHeight;
                    if (typeof (window.innerWidth) == 'number' && window.navigator.appName.indexOf("Microsoft") == -1) {
                        //Non-IE                  
                        browserWinHeight = window.innerHeight;
                    } else if (document.documentElement && (document.documentElement.clientWidth || document.documentElement.clientHeight)) {
                        //IE 6+ in 'standards compliant mode'                   
                        browserWinHeight = document.documentElement.clientHeight;
                    } else if (document.body && (document.body.clientWidth || document.body.clientHeight)) {
                        //IE 4 compatible                  
                        browserWinHeight = document.body.clientHeight;
                    }
                    var lbRecShowFilter = $telerik.findElement($find("<% =rgChkRegister.ClientID %>").get_element(), "lbRecShowFilter")

                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                    var decideHeight = 200;
                    if (browserWinHeight - decideHeight > dataHeight)
                        scrollArea.style.height = dataHeight + 17 + "px";
                    else {
                        if (lbRecShowFilter.innerHTML == "Hide Filter") {
                            scrollArea.style.height = (browserWinHeight - decideHeight - 34) + "px";
                        }
                        else {
                            scrollArea.style.height = browserWinHeight - decideHeight + "px";
                        }
                    }
                }

                function ibSearchBnkAcc_OnClientClick(sender) {
                    if ($find("<%= rgChkRegister.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgChkRegister.ClientID %>").get_masterTableView()) == true) {
                        alert("Please save or cancel changes");
                        return false;
                    }
                    ucSearchBank("ba.reconciliation_flag='Y' AND ba.account_type='CREDITCARD'");
                    return false;
                }

                function BindChkRegister() {
                    $find("<%= ralpCreditCardRecon.ClientID %>").show("<%= tblCreditCardRecon.ClientID %>");
                    var masterTableView = $find("<%= rgChkRegister.ClientID %>").get_masterTableView();
                    if (masterTableView != null) {
                        var hfBnkAccId = document.getElementById("<%= hfBnkAccId.ClientID %>").value
                        var rdpDateFrom = $find("<%= rdpDateFrom.ClientID %>").get_selectedDate();
                        if (rdpDateFrom != null) {
                            rdpDateFrom = rdpDateFrom.format("dd-MMM-yyyy");
                        }
                        var rdpDateTo = $find("<%= rdpDateTo.ClientID %>").get_selectedDate();
                        if (rdpDateTo != null) {
                            rdpDateTo = rdpDateTo.format("dd-MMM-yyyy");
                        }
                        var rcbReconType = $find("<%= rcbReconType.ClientID %>").get_value();
                        var rgChkRegister_HasChanges = $find("<%=rgChkRegister.ClientID%>").get_batchEditingManager().hasChanges($find("<%=rgChkRegister.ClientID%>").get_masterTableView());
                        if (rgChkRegister_HasChanges == true) {
                            ClearBatchEditingChanges($find("<%=rgChkRegister.ClientID%>"));
                        }
                        PageMethods.GetChkRegister(hfBnkAccId, rdpDateFrom, rdpDateTo, rcbReconType, masterTableView.get_currentPageIndex(), masterTableView.get_pageSize(), masterTableView.get_sortExpressions().toString(), masterTableView.get_filterExpressions().toList(), GetChkRegisterSuccess, GetChkRegisterFailure);
                    }
                    return false;
                }

                function GetChkRegisterSuccess(result) {
                    var masterTableView = $find("<%= rgChkRegister.ClientID %>").get_masterTableView();
                    if (result.length > 0) {
                        if (result[0].ErrMsg == "SUCCESS") {
                            masterTableView.set_virtualItemCount(result[0].ClientRowCount);
                            masterTableView.set_dataSource(result);
                            masterTableView.dataBind();
                            rgChkRegister_OnGridCreated($find("<%= rgChkRegister.ClientID %>"), '');
                            if (masterTableView.get_selectedItems().length == 0)
                                masterTableView.selectItem(masterTableView.get_dataItems()[0].get_element());
                        }
                        else {
                            alert(result[0].ErrMsg);
                        }
                    }
                    else {
                        BindEmptyChkRegister();
                    }
                    rgChkRegister_OnGridCreated($find("<%= rgChkRegister.ClientID %>"), '');
                    $find("<%= ralpCreditCardRecon.ClientID %>").hide("<%= tblCreditCardRecon.ClientID %>");
                    return false;
                }

                function GetChkRegisterFailure(result) {
                    $find("<%= ralpCreditCardRecon.ClientID %>").hide("<%= tblCreditCardRecon.ClientID %>");
                    alert(result.get_message());
                    return false;
                }

                function BindEmptyChkRegister() {
                    var masterTableView = $find("<%= rgChkRegister.ClientID %>").get_masterTableView();
                    masterTableView.clearSelectedItems();
                    masterTableView.set_virtualItemCount(0);
                    masterTableView.set_dataSource(new Array());
                    masterTableView.dataBind();
                    rgChkRegister_OnGridCreated($find("<%= rgChkRegister.ClientID %>"), '');
                    return false;
                }

                function rcbReconType_OnClientKeyPressing(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        if (args.get_domEvent().keyCode == "9") {
                            sender.get_highlightedItem().select();
                        }
                    }
                }

                function rgChkRegister_OnCommand(sender, args) {
                    args.set_cancel(true);
                    if (document.getElementById("<%= hfBnkAccId.ClientID %>").value == "0") {
                        alert("Please select a Bank Account");
                        return false;
                    }
                    if (Page_ClientValidate("vgPrint") == false) {
                        return false;
                    }
                    if (args.get_commandName() == "Sort" || args.get_commandName() == "Page" || args.get_commandName() == "PageSize") {
                        if (sender.get_batchEditingManager().hasChanges(sender.get_masterTableView()) == true) {
                            alert("Please save or cancel changes");
                            return false;
                        }
                        else
                            BindChkRegister();
                    }
                }

                function rbScreen_OnClientClicking(sender, args) {
                    var rdpDateFrom = $find("<%= rdpDateFrom.ClientID %>").get_selectedDate();
                    var rdpDateTo = $find("<%= rdpDateTo.ClientID %>").get_selectedDate();
                    if (document.getElementById("<%= hfBnkAccId.ClientID %>").value == "0") {
                        alert("Please select a Bank Account");
                        return false;
                    }
                    if ($find("<%= rgChkRegister.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgChkRegister.ClientID %>").get_masterTableView()) == true) {
                        alert("Please save or cancel changes");
                    }
                    else {
                        if (rdpDateFrom != null && rdpDateTo != null) {
                            BindChkRegister();
                        }
                    }
                }

                function imgRefresh_OnClientClick(sender) {
                    if (document.getElementById("<%= hfBnkAccId.ClientID %>").value == "0") {
                        alert("Please select a Bank Account");
                        return false;
                    }
                    if (Page_ClientValidate("vgPrint") == false) {
                        return false;
                    }
                    var rgChkRegister = $find("<%=rgChkRegister.ClientID %>");
                    var masterTableView = $find("<%=rgChkRegister.ClientID %>").get_masterTableView();
                    var GridHasChanges = rgChkRegister.get_batchEditingManager().hasChanges(masterTableView);
                    if (GridHasChanges == false) {
                        BindChkRegister();
                    }
                    else {
                        alert("Please save or cancel changes");
                    }
                    return false;
                }

                function lbRecShowFilter_OnClientClick(sender) {
                    if (($find("<%= rgChkRegister.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgChkRegister.ClientID %>").get_masterTableView())) == true) {
                        alert("Please save or cancel changes");
                        return false;
                    }
                    if (Page_ClientValidate("vgPrint") == false) {
                        return false;
                    }
                    if (sender.innerHTML == "Show Filter") {
                        $find("<%= rgChkRegister.ClientID %>").get_masterTableView().showFilterItem();
                        sender.innerHTML = "Hide Filter";
                        $telerik.findElement($find("<%= rgChkRegister.ClientID %>").get_element(), "lbRecClearFilter").style.display = "";
                    }
                    else {
                        $find("<%= rgChkRegister.ClientID %>").get_masterTableView().hideFilterItem();
                        sender.innerHTML = "Show Filter";
                        $telerik.findElement($find("<%= rgChkRegister.ClientID %>").get_element(), "lbRecClearFilter").style.display = "none";
                        clearFilter();
                    }
                    rgChkRegister_OnGridCreated($find("<%= rgChkRegister.ClientID %>"), '');
                    return false;
                }

                function lbRecClearFilter_OnClientClick(sender) {
                    if (Page_ClientValidate("vgPrint") == false) {
                        return false;
                    }
                    if (($find("<%= rgChkRegister.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgChkRegister.ClientID %>").get_masterTableView())) == true) {
                        alert("Please save or cancel changes");
                        return false;
                    }
                    else {
                        clearFilter();
                    }
                    return false;
                }

                function clearFilter() {
                    var rgChkRegister = $find("<%= rgChkRegister.ClientID %>");
                    var filterRow = $telerik.$(rgChkRegister.get_element()).find(".rgFilterRow");
                    rgChkRegister.get_masterTableView().get_filterExpressions().clear();
                    $telerik.findControl(filterRow[0], "rdpChkDate").value = "";
                    $telerik.findControl(filterRow[0], "rdpChkDate").clear();
                    $telerik.findElement(filterRow[0], "check_amount").value = "";
                    $telerik.findElement(filterRow[0], "memo").value = "";
                    $telerik.findElement(filterRow[0], "rdpRecDate").value = "";
                    $telerik.findControl(filterRow[0], "rdpRecDate").clear();
                    $telerik.findElement(filterRow[0], "fid_ssn").value = "";
                    $telerik.findElement(filterRow[0], "name").value = "";
                    $telerik.findElement(filterRow[0], "first_name").value = "";
                    rgChkRegister.get_masterTableView().get_filterExpressions().clear();
                    BindChkRegister();
                    return false;
                }

                function lnkGetRecord_OnClientClicking(sender, args) {
                    if (($find("<%= rgChkRegister.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgChkRegister.ClientID %>").get_masterTableView())) == true) {
                        alert("Please save or cancel changes");
                        return false;
                    }
                    if (Page_ClientValidate("vgPrint") == false) {
                        return false;
                    }
                    if ($find("<%= rgChkRegister.ClientID %>").get_masterTableView().get_filterExpressions().toString() == "") {
                        alert("Please enter some filter criteria");
                    }
                    else {
                        BindChkRegister();
                    }
                    return false;
                }

                function rgChkRegister_OnKeyDown(sender, event) {
                    if (event.keyCode == 119) {
                        event.preventDefault();

                        if (document.activeElement.className == "riTextBox riFocused riHover")
                            document.activeElement.control.get_element().blur();
                        if (document.activeElement.className == "rgFilterBox")
                            document.activeElement.blur();

                        setTimeout(function () {
                            if ($find("<%= rgChkRegister.ClientID %>").get_masterTableView().get_filterExpressions().toString() == "")
                                alert("Please enter some filter criteria");
                            else {
                                if (Page_ClientValidate("vgPrint") == false) {
                                    return false;
                                }
                                if (($find("<%= rgChkRegister.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgChkRegister.ClientID %>").get_masterTableView())) == true) {
                                    alert("Please save or cancel changes");
                                    return false;
                                }
                                else {
                                    BindChkRegister();
                                }
                            }
                        }, 50);
                    }
                }

                function rgChkRegister_OnBatchEditCellValueChanged(sender, args) {
                    if (args.get_columnUniqueName() == "reconciliation_date") {
                        var dataItem = args.get_row().control;
                        var chk_reg_id = dataItem.getDataKeyValue("chk_reg_id");
                        var old_reconciliation_date = dataItem.getDataKeyValue("reconciliation_date");
                        if (args.get_columnUniqueName() == "reconciliation_date") {
                            var new_reconciliation_date = args.get_editorValue();
                        }
                        var rlbChkRegister = $find("<%= rlbChkRegister.ClientID%>");
                        var matchItem = rlbChkRegister.findItemByValue(chk_reg_id);
                        if (matchItem == null) {
                            var item = new Telerik.Web.UI.RadListBoxItem();
                            item.set_text(new_reconciliation_date);
                            item.set_value(chk_reg_id);
                            rlbChkRegister.trackChanges();
                            rlbChkRegister.get_items().add(item);
                            rlbChkRegister.commitChanges();
                        }
                        else {
                            if (old_reconciliation_date.trim() != new_reconciliation_date)
                                matchItem.set_text(new_reconciliation_date)
                            else {
                                rlbChkRegister.trackChanges();
                                rlbChkRegister.get_items().remove(matchItem);
                                rlbChkRegister.commitChanges();
                            }
                        }
                    }
                }

                function ChkRegister_XMLForm(chk_reg_id, reconciliation_date) {
                    ChkRegisterXML = ChkRegisterXML + "<chk_rec><chk_reg_id>" + chk_reg_id + "</chk_reg_id>";
                    ChkRegisterXML = ChkRegisterXML + "<reconciliation_date>" + reconciliation_date + "</reconciliation_date></chk_rec>";
                }

                function FormChkRegisterXML() {
                    ChkRegisterXML = "";
                    var reconDate;
                    var rlbChkRegister = $find("<%= rlbChkRegister.ClientID %>");
                    var listBoxItemCount = rlbChkRegister.get_items().get_count();
                    for (listItemIndex = 0; listItemIndex < listBoxItemCount; listItemIndex++) {
                        var item = rlbChkRegister.getItem(listItemIndex);
                        reconDate = item.get_text();
                        if (reconDate != "") {
                            reconDate = new Date(reconDate).format("dd-MMM-yyyy");
                        }
                        ChkRegister_XMLForm(item.get_value(), reconDate);
                    }
                }

                function ibSaveChanges_OnClientClick(sender) {
                    if (Page_ClientValidate("vgPrint") == false) {
                        return false;
                    }
                    $find("<%= ralpCreditCardRecon.ClientID %>").show("<%= tblCreditCardRecon.ClientID %>");
                    var rgChkRegister = $find("<%= rgChkRegister.ClientID %>");
                    var masterTableView = $find("<%= rgChkRegister.ClientID %>").get_masterTableView();
                    var GridHasChanges = rgChkRegister.get_batchEditingManager().hasChanges(masterTableView);
                    if (GridHasChanges == true) {
                        FormChkRegisterXML();
                        PageMethods.ManageChkRegister("<chk_reg>" + ChkRegisterXML + "</chk_reg>", ManageChkRegisterSuccess, ManageChkRegisterFailure)
                    }
                    else {
                        $find("<%= ralpCreditCardRecon.ClientID %>").hide("<%= tblCreditCardRecon.ClientID %>");
                        alert("No Changes to Save");
                    }
                    return false;
                }

                function ibCancelChanges_OnClientClick() {
                    var rgChkRegister = $find("<%= rgChkRegister.ClientID %>");
                    if (Page_ClientValidate("vgPrint") == false) {
                        return false;
                    }
                    if (rgChkRegister.get_batchEditingManager().hasChanges(rgChkRegister.get_masterTableView()) == true) {
                        if (!confirm("There are unsaved changes. Are you sure you want to continue?")) {
                            return false;
                        }
                    }
                    BindChkRegister();
                    return false;
                }

                function ManageChkRegisterSuccess(result) {
                    if (result.split("|")[0] == "ERROR") {
                        $find("<%= ralpCreditCardRecon.ClientID %>").hide("<%= tblCreditCardRecon.ClientID %>");
                        alert(result.split("|")[1]);
                    }
                    else {
                        BindChkRegister();
                    }
                    $find("<%= ralpCreditCardRecon.ClientID %>").hide("<%= tblCreditCardRecon.ClientID %>");
                }

                function ManageChkRegisterFailure(result) {
                    $find("<%= ralpCreditCardRecon.ClientID %>").hide("<%= tblCreditCardRecon.ClientID %>");
                    alert(result.get_message());
                }

                function ClearBatchEditingChanges(sender) {
                    $find("<%= rlbChkRegister.ClientID %>").get_items().clear();
                    sender.get_batchEditingManager()._changes = {};
                    $('#' + sender.get_id() + ' td.rgBatchChanged').removeClass('rgBatchChanged');
                    sender.repaint();
                    return false;
                }

                function rbPdf_OnClientClicking(sender, args) {                             
                    if (document.getElementById("<%= hfBnkAccId.ClientID %>").value == "0") {
                        alert("Please select a Bank Account");
                        return false;
                    }
                    if ($find("<%= rgChkRegister.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgChkRegister.ClientID %>").get_masterTableView()) == true) {
                        alert("Please save or cancel changes");
                        return false;
                    }
                    if (Page_ClientValidate("vgPrint") == false) {
                        return false;
                    }
                    $find("<%= ralpCreditCardRecon.ClientID %>").show("<%= tblCreditCardRecon.ClientID %>");
                    var p_bnk_acc_id = document.getElementById("<%= hfBnkAccId.ClientID %>").value;
                    var p_start_date = $find("<%= rdpDateFrom.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                    var p_end_date = $find("<%= rdpDateTo.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                    var p_recon_type = $find("<%= rcbReconType.ClientID %>").get_value();
                    var p_excel_flag;
                    var rdfformat,trdxformat;
                    if (sender.get_id().toString().indexOf("rbPdf") != -1) {
                        p_excel_flag = "N";
                        rdfformat = "PDF";
                        trdxformat="PDF";
                    }
                    else {
                        p_excel_flag = "Y";
                        rdfformat = "DELIMITEDDATA";
                        trdxformat = "xlsx";
                    }
                  var param = "+P_BNK_ACC_ID=" + p_bnk_acc_id + "+P_START_DATE=" + p_start_date + "+P_END_DATE=" + p_end_date + "+P_RECONCILE_TYPE=" + p_recon_type + "+P_EXCEL_FLAG=" + p_excel_flag;                    
                  if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                    var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;                    
                    var i;
                    for (i = 0; i < radioLength; i++) {
                        if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                            if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                PageMethods.RunCreditCardReconReport(param, trdxformat, GetReportFileNameSuccess, GetReportFileNameFailure);
                                break;
                            }
                            else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {                               
                               wsBackStage.GetReportFileName("credit_card_reconciliation", rdfformat, param, GetReportFileNameSuccess, GetReportFileNameFailure);
                                break;
                            }
                        }

                    }
                }
                    //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"
                    else {
                    if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                        wsBackStage.GetReportFileName("credit_card_reconciliation", rdfformat, param, GetReportFileNameSuccess, GetReportFileNameFailure);
                        }
                        else {
                            PageMethods.RunCreditCardReconReport(param, trdxformat, GetReportFileNameSuccess, GetReportFileNameFailure);
                        }
                    }            
                }

                function GetReportFileNameSuccess(retVal) {
                    retVal = retVal.split("|");
                    if (retVal[0] == "SUCCESS") {
                        document.getElementById("<%= hfReportName.ClientID %>").value = retVal[1];
                        $find("<%= rbFile.ClientID %>").click();
                    }
                    else {
                        alert(retVal[1]);
                    }
                    $find("<%= ralpCreditCardRecon.ClientID %>").hide("<%= tblCreditCardRecon.ClientID %>");
                }

                function GetReportFileNameFailure(result) {
                    $find("<%= ralpCreditCardRecon.ClientID %>").hide("<%= tblCreditCardRecon.ClientID %>");
                    alert(result.get_message());
                }

                function onRequestStart(sender, args) {
                    if (args.get_eventTarget().indexOf("rbFile") >= 0) {
                        args.set_enableAjax(false);
                    }
                }

                function RestrictEnterKey(sender, args) {
                    if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13) || (args.get_keyCode() == 8)) {
                        args.set_cancel(true);
                    }
                }

                function PreventBackSpaceTemp(sender, e) {
                    if (sender.readOnly) {
                        var evt = e || window.event;
                        if (evt) {
                            var keyCode = evt.charCode || evt.keyCode;
                            if (keyCode === 8 || keyCode === 13) {
                                if (evt.preventDefault) {
                                    evt.preventDefault();
                                } else {
                                    evt.returnValue = false;
                                }
                            }
                        }
                    }
                }

                function rgChkRegister_OnBatchEditOpened(sender, args) {
                    rgChkRegister_OnGridCreated($find("<%= rgChkRegister.ClientID %>"), '');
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
        <table id="tblCreditCardRecon" runat="server" width="100%">
            <tr>
                <td>
                    <table id="tblControls" runat="server" style="table-layout: fixed; white-space: nowrap;">
                        <tr>
                            <td style="width: 20px;">
                                <asp:ImageButton ID="ibSearchBnkAcc" runat="server" ImageUrl="~/Picture/FindImage.jpg"
                                    ToolTip="Search Bank" Width="18px" Height="18px" OnClientClick="return ibSearchBnkAcc_OnClientClick(this);" />
                                <UC:ucFindBnkAccnts ID="ucFindBnkAccnts" runat="server" />
                            </td>
                            <td style="width: 115px">
                                <asp:Label ID="lblBnkAcc" runat="server" Text="Bank Code"></asp:Label>
                            </td>
                            <td style="width: 140px">
                                <UC:ucBankAccForGrid ID="ucBankAccForGrid" runat="server" />
                                <asp:HiddenField ID="hfBnkAccId" runat="server" Value="0" />
                            </td>
                            <td colspan="7" style="width: 215px;">
                                <telerik:RadTextBox ID="rtbDesc" runat="server" Width="300px" ReadOnly="true" onkeydown="PreventBackSpaceTemp(this,event)">
                                </telerik:RadTextBox>
                                <asp:Label ID="lblDesc" runat="server" SkinID="NoBold"></asp:Label>
                            </td>
                        </tr>
                        <tr>
                            <td>
                            </td>
                            <td>
                                <asp:Label ID="lblReconType" runat="server" Text="Reconciliation Type"></asp:Label>
                            </td>
                            <td>
                                <telerik:RadComboBox ID="rcbReconType" runat="server" MarkFirstMatch="true" EmptyMessage="Select"
                                    HighlightTemplatedItems="true" Filter="StartsWith" TabIndex="3" Width="130px"
                                    OnClientKeyPressing="rcbReconType_OnClientKeyPressing">
                                    <Items>
                                        <telerik:RadComboBoxItem runat="server" Text="CLEARED" Value="CLEARED" />
                                        <telerik:RadComboBoxItem runat="server" Text="OUTSTANDING" Value="OUTSTANDING" Selected="true" />
                                        <telerik:RadComboBoxItem runat="server" Text="VOID" Value="VOID" />
                                        <telerik:RadComboBoxItem runat="server" Text="ALL TYPES" Value="ALLTYPES" />
                                    </Items>
                                </telerik:RadComboBox>
                                <asp:Label ID="lblReconMand" runat="server" Text="*" ForeColor="Red"></asp:Label>
                            </td>
                            <td style="width: 60px;">
                                <asp:Label ID="lblDateFrom" runat="server" Text="Date From"></asp:Label>
                            </td>
                            <td style="width: 100px;">
                                <telerik:RadDatePicker ID="rdpDateFrom" runat="server" Width="100px">
                                    <DateInput ID="diDateFrom" DateFormat="MM-dd-yyyy" runat="server" TabIndex="4" ClientEvents-OnKeyPress="RestrictEnterKey">
                                    </DateInput>
                                </telerik:RadDatePicker>
                                <asp:Label ID="lblDateFromMand" runat="server" Text="*" ForeColor="Red"></asp:Label>
                            </td>
                            <td style="width: 20px;">
                                <asp:Label ID="lblDateTo" runat="server" Text="To"></asp:Label>
                            </td>
                            <td style="width: 110px;">
                                <telerik:RadDatePicker ID="rdpDateTo" runat="server" Width="100px">
                                    <DateInput DateFormat="MM-dd-yyyy" ID="diDateTo" runat="server" TabIndex="5" ClientEvents-OnKeyPress="RestrictEnterKey">
                                    </DateInput>
                                </telerik:RadDatePicker>
                                <asp:Label ID="lblDateToMand" runat="server" Text="*" ForeColor="Red"></asp:Label>
                            </td>
                            <td style="width: 75px;">
                                <telerik:RadButton ID="rbScreen" Text="Screen" TabIndex="6" runat="server" Width="70px"
                                    OnClientClicking="rbScreen_OnClientClicking" AutoPostBack="false" ValidationGroup="vgPrint">
                                </telerik:RadButton>
                            </td>
                            <td style="width: 75px;">
                                <telerik:RadButton ID="rbPdf" Text="PDF" TabIndex="7" runat="server" Width="70px"
                                    AutoPostBack="false" OnClientClicking="rbPdf_OnClientClicking" ValidationGroup="vgPrint">
                                </telerik:RadButton>
                            </td>
                            <td colspan="2">
                                <telerik:RadButton ID="rbExcel" Text="Excel" TabIndex="8" runat="server" Width="70px"
                                    AutoPostBack="false" OnClientClicking="rbPdf_OnClientClicking" ValidationGroup="vgPrint">
                                </telerik:RadButton>
                            </td>
                        </tr>
                        <tr>
                            <td colspan="4">
                            </td>
                            <td>
                                <asp:RequiredFieldValidator ID="rfvDateFrom" runat="server" ControlToValidate="rdpDateFrom"
                                    Display="Dynamic" ForeColor="Red" ErrorMessage="Please enter From Date" ValidationGroup="vgPrint"></asp:RequiredFieldValidator>
                            </td>
                            <td>
                            </td>
                            <td>
                                <asp:RequiredFieldValidator ID="rfvDateTo" runat="server" ControlToValidate="rdpDateTo"
                                    ValidationGroup="vgPrint" Display="Dynamic" ForeColor="Red" ErrorMessage="Please enter To Date"></asp:RequiredFieldValidator>
                                <asp:CompareValidator ID="cvDateTo" runat="server" ControlToValidate="rdpDateTo"
                                    Type="Date" ForeColor="Red" Display="Dynamic" Operator="GreaterThanEqual" ValidationGroup="vgPrint"
                                    ControlToCompare="rdpDateFrom" ErrorMessage="To Date should be greater<br> than or equal to From Date"></asp:CompareValidator>
                            </td>
                            <td colspan="4">
                            </td>
                        </tr>
                    </table>
                    <table id="tblChkReg" runat="server" width="100%" style="table-layout: fixed;">
                        <tr>
                            <td>
                                <telerik:RadGrid ID="rgChkRegister" runat="server" GroupPanelPosition="Top" AllowSorting="true"
                                    AutoGenerateColumns="false" AllowFilteringByColumn="true" Width="100%" ReslovedRenderMode="Classic"
                                    GridLines="None" HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true"
                                    AllowPaging="true" PageSize="100" AllowMultiColumnSorting="true" OnKeyDown="rgChkRegister_OnKeyDown(this,event);">
                                    <ClientSettings>
                                        <Scrolling AllowScroll="true" UseStaticHeaders="true" FrozenColumnsCount="4" />
                                        <ClientEvents OnCommand="rgChkRegister_OnCommand" OnGridCreated="rgChkRegister_OnGridCreated"
                                            OnBatchEditCellValueChanged="rgChkRegister_OnBatchEditCellValueChanged" OnBatchEditOpened="rgChkRegister_OnBatchEditOpened" />
                                        <Selecting AllowRowSelect="true" />
                                    </ClientSettings>
                                    <ValidationSettings ValidationGroup="vgPrint" />
                                    <MasterTableView EditMode="Batch" Width="100%" CommandItemDisplay="Top" AllowMultiColumnSorting="true"
                                        ClientDataKeyNames="chk_reg_id,reconciliation_date">
                                        <BatchEditingSettings EditType="Row" OpenEditingEvent="Click" />
                                        <NoRecordsTemplate>
                                            <left>
                                           No records to display.
                                         </left>
                                        </NoRecordsTemplate>
                                        <CommandItemTemplate>
                                            <table id="tblCmdItemTemp" width="100%" runat="server">
                                                <tr>
                                                    <td style="width: 20px">
                                                        <asp:ImageButton ID="ibSaveChanges" runat="server" ImageUrl="~\Picture\Save.gif"
                                                            ToolTip="Save changes" OnClientClick="return ibSaveChanges_OnClientClick(this);" />
                                                    </td>
                                                    <td style="width: 75px">
                                                        <asp:LinkButton ID="lbSaveChanges" runat="server" Text="Save Changes" OnClientClick="return ibSaveChanges_OnClientClick(this);"></asp:LinkButton>
                                                    </td>
                                                    <td style="width: 20px">
                                                        <asp:ImageButton ID="ibCancelChanges" runat="server" ImageUrl="~\Picture\Cancel.gif"
                                                            ToolTip="Cancel changes" OnClientClick="return ibCancelChanges_OnClientClick(this);" />
                                                    </td>
                                                    <td style="width: 110px; white-space: nowrap;">
                                                        <asp:LinkButton ID="lbCancelChanges" runat="server" Text="Cancel Changes" OnClientClick="return ibCancelChanges_OnClientClick(this);"></asp:LinkButton>
                                                    </td>
                                                    <td align="center" style="text-align: left; white-space: nowrap;">
                                                        <asp:LinkButton ID="lnkGetRecord" runat="server" Text="Get Record(F8)" CommandName="Rebind"
                                                            OnClientClick="return lnkGetRecord_OnClientClicking(this);">
                                                        </asp:LinkButton>
                                                    </td>
                                                    <td style="width: 70px" align="right">
                                                        <asp:LinkButton ID="lbRecClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                            OnClientClick="return lbRecClearFilter_OnClientClick(this);" Visible="true"></asp:LinkButton>
                                                    </td>
                                                    <td style="width: 63px" align="right">
                                                        <asp:LinkButton ID="lbRecShowFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"
                                                            OnClientClick="return lbRecShowFilter_OnClientClick(this);" Visible="true"></asp:LinkButton>
                                                    </td>
                                                    <td style="width: 20px" align="right">
                                                        <asp:ImageButton ID="ibRefreshButton" runat="server" ToolTip="Refresh" ImageUrl="~\Picture\Refresh.png"
                                                            CommandName="RebindGrid" OnClientClick="return imgRefresh_OnClientClick(this)" />
                                                    </td>
                                                </tr>
                                            </table>
                                        </CommandItemTemplate>
                                        <Columns>
                                            <telerik:GridBoundColumn DataField="chk_reg_id" HeaderText="chk_reg_id" SortExpression="chk_reg_id"
                                                ReadOnly="true" FilterControlAltText="Filter chk_reg_id column" AutoPostBackOnFilter="true"
                                                CurrentFilterFunction="StartsWith">
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Width="0px" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="chk_date" HeaderText="Check Date" SortExpression="chk_date"
                                                ReadOnly="true" FilterControlWidth="70px" FilterControlAltText="Filter chk_date column"
                                                AutoPostBackOnFilter="true">
                                                <FilterTemplate>
                                                    <telerik:RadDatePicker ID="rdpChkDate" runat="server" Width="90px" MinDate="01-01-1990"
                                                        MaxDate="01-01-3000" DatePopupButton-Visible="false">
                                                        <DateInput ID="dirdpChkDate" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                                                            ClientEvents-OnBlur="rdpChkDate_OnBlur">
                                                        </DateInput>
                                                    </telerik:RadDatePicker>
                                                    <script type="text/javascript">
                                                        function rdpChkDate_OnBlur(sender, args) {
                                                            if (sender.get_value() != "") {
                                                                var tableView = $find("<%# TryCast(Container, GridItem).OwnerTableView.ClientID %>");
                                                                var date = sender.get_selectedDate().format("MM-dd-yyyy");
                                                                tableView.filter("chk_date", date, "EqualTo");
                                                            }
                                                            else {
                                                                var tableView = $find("<%# TryCast(Container, GridItem).OwnerTableView.ClientID %>");
                                                                var date = sender.get_selectedDate();
                                                                tableView.filter("chk_date", date, "NoFilter");
                                                            }
                                                        }
                                                    </script>
                                                </FilterTemplate>
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Width="110px" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="check_amount" HeaderText="Check Amount" ReadOnly="True"
                                                SortExpression="check_amount" UniqueName="check_amount" FilterControlWidth="70px"
                                                FilterControlAltText="Filter check_amount column" AutoPostBackOnFilter="true"
                                                CurrentFilterFunction="EqualTo">
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Width="120px" />
                                                <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="memo" HeaderText="Comments" ReadOnly="true" SortExpression="memo"
                                                UniqueName="memo" FilterControlWidth="260px" FilterControlAltText="Filter memo column"
                                                AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Width="300px" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridTemplateColumn DataField="reconciliation_date" FilterControlAltText="Filter reconciliation_date column"
                                                HeaderText="Cleared Date" SortExpression="reconciliation_date" UniqueName="reconciliation_date"
                                                AutoPostBackOnFilter="true" FilterControlWidth="70px">
                                                <FilterTemplate>
                                                    <telerik:RadDatePicker ID="rdpRecDate" runat="server" Width="90px" MinDate="01-01-1990"
                                                        MaxDate="01-01-3000" DatePopupButton-Visible="false">
                                                        <DateInput ID="dirdpRecDate" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                                                            ClientEvents-OnBlur="rdpRecDate_OnBlur">
                                                        </DateInput>
                                                    </telerik:RadDatePicker>
                                                    <script type="text/javascript">
                                                        function rdpRecDate_OnBlur(sender, args) {
                                                            if (sender.get_value() != "") {
                                                                var tableView = $find("<%# TryCast(Container, GridItem).OwnerTableView.ClientID %>");
                                                                var date = sender.get_selectedDate().format("MM-dd-yyyy");
                                                                tableView.filter("reconciliation_date", date, "EqualTo");
                                                            }
                                                            else {
                                                                var tableView = $find("<%# TryCast(Container, GridItem).OwnerTableView.ClientID %>");
                                                                var date = sender.get_selectedDate();
                                                                tableView.filter("reconciliation_date", date, "NoFilter");
                                                            }
                                                        }
                                                    </script>
                                                </FilterTemplate>
                                                <EditItemTemplate>
                                                    <telerik:RadDatePicker ID="rdpClearedDate" runat="server" Width="100px">
                                                        <DateInput ID="dirdpClearedDate" DateFormat="MM-dd-yyyy" runat="server">
                                                        </DateInput>
                                                    </telerik:RadDatePicker>
                                                </EditItemTemplate>
                                                <ClientItemTemplate>
                                                    #= reconciliation_date #
                                                </ClientItemTemplate>
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Width="110px" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridBoundColumn DataField="fid_ssn" HeaderText="TIN/SSN" SortExpression="fid_ssn"
                                                AutoPostBackOnFilter="true" UniqueName="fid_ssn" ReadOnly="true" FilterControlWidth="70px"
                                                FilterControlAltText="Filter fid_ssn column" CurrentFilterFunction="StartsWith">
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Width="110px" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="name" FilterControlAltText="Filter name column"
                                                AutoPostBackOnFilter="true" FilterControlWidth="260px" HeaderText="Name" SortExpression="NAME"
                                                UniqueName="name" ReadOnly="true" CurrentFilterFunction="StartsWith">
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Width="300px" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="first_name" HeaderText="First Name" SortExpression="first_name"
                                                AutoPostBackOnFilter="true" ReadOnly="true" FilterControlWidth="165px" FilterControlAltText="Filter first_name column"
                                                CurrentFilterFunction="StartsWith">
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Width="200px" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" />
                                            </telerik:GridBoundColumn>
                                        </Columns>
                                    </MasterTableView>
                                </telerik:RadGrid>
                                <telerik:RadListBox ID="rlbChkRegister" runat="server" Style="display: none;">
                                </telerik:RadListBox>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
            <tr align="center">
                <td>
                    <telerik:RadButton ID="rbFile" runat="server" Style="display: none;">
                    </telerik:RadButton>
                    <asp:HiddenField ID="hfReportName" runat="server" />
                </td>
            </tr>
        </table>
    </div>
        <asp:HiddenField ID="hfDefaultToTrdx" runat="server" />
    </form>
</body>
</html>
