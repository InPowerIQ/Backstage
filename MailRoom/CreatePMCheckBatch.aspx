<%@ Page Language="VB" AutoEventWireup="false" CodeFile="CreatePMCheckBatch.aspx.vb"
    Inherits="MailRoom_CreatePMCheckBatch" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
    <title></title>
</head>
<body>
    <form id="fmCreatePMChkBat" runat="server">
        <telerik:RadAjaxLoadingPanel ID="ralpCreatePMChkBat" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadScriptManager ID="rsmCreatePMChkBat" runat="server" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js"></asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js"></asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js"></asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadScriptBlock ID="rsbPlans" runat="server">
            <script type="text/javascript">
                var sumAmount = 0;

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
                    if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13) || (args.get_keyCode == 8) || (args.get_keyCode == 46)) {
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

                function pageLoad() {
                    $(document).ready(function () { $("input").attr("autocomplete", "off"); });
                    BindEmpGrid();
                }

                function BindEmpGrid() {
                    $find("<%= rntbTotChkAmount.ClientID%>").set_value(sumAmount);
                    $find("<%= rntbSelectedChkAmount.ClientID%>").set_value("0");
                    var rgCheckBatch = $find("<%= rgCheckBatch.ClientID%>").get_masterTableView();
                    rgCheckBatch.set_virtualItemCount(0);
                    rgCheckBatch.set_dataSource(new Array());
                    rgCheckBatch.dataBind();
                    rgCheckBatch_OnGridCreated($find("<%= rgCheckBatch.ClientID%>"), '');
                }

                function rgCheckBatch_OnGridCreated(sender, args) {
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
                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                    if ((browserWinHeight - 190) > dataHeight)
                        scrollArea.style.height = dataHeight + 17 + "px";
                    else
                        scrollArea.style.height = (browserWinHeight - 190) + "px";

                }

                function rgCheckBatch_OnRowDataBound(sender, args) {
                    if (sumAmount == "0") {
                        sumAmount = parseFloat(numberFormat(args.get_dataItem()["open_amount"]));
                    }
                    else {
                        sumAmount = parseFloat(sumAmount) + parseFloat(numberFormat(args.get_dataItem()["open_amount"]));
                    }
                }

                function rgCheckBatch_OnCommand(sender, args) {
                    args.set_cancel(true);
                    if (args.get_commandName() == "Filter" || args.get_commandName() == "Sort") {
                        if ($find("<%= rgCheckBatch.ClientID%>").get_masterTableView().get_dataItems().length == 0) {
                            BindEmpGrid();
                            return false;
                        }
                    }
                    BindrgCheckBatch();
                    return false;
                }

                function rbGetPayments_OnClientClicking() {
                    BindrgCheckBatch();
                    return false;
                }

                function BindrgCheckBatch() {
                    var masterTableView = $find("<%= rgCheckBatch.ClientID %>").get_masterTableView();
                    $find('<%= ralpCreatePMChkBat.ClientID %>').show('<%= rgCheckBatch.ClientID %>');
                    sumAmount = "0";
                    PageMethods.GetPMInvoice(masterTableView.get_sortExpressions().toString(), masterTableView.get_filterExpressions().toList(), GetPMInvoiceSuccess, GetPMInvoiceFailure);
                    masterTableView.clearSelectedItems();
                    $find('<%= rntbSelectedChkAmount.ClientID %>').set_value("0");
                    return false;
                }

                function GetPMInvoiceSuccess(PMInvoiceList) {
                    var rgCheckBatch = $find('<%= rgCheckBatch.ClientID %>').get_masterTableView();
                    if (PMInvoiceList.length > 0) {
                        if (PMInvoiceList[0].ErrMsg == "SUCCESS") {
                            rgCheckBatch.set_dataSource(PMInvoiceList);
                            rgCheckBatch.dataBind();

                        }
                        else {
                            alert(PMInvoiceList[0].ErrMsg);
                        }
                    }
                    else {
                        BindEmpGrid();
                    }
                    rgCheckBatch_OnGridCreated($find('<%= rgCheckBatch.ClientID %>'), '');
                    $find('<%= ralpCreatePMChkBat.ClientID %>').hide('<%= rgCheckBatch.ClientID %>');
                    $find('<%= rntbTotChkAmount.ClientID %>').set_value(sumAmount);
                    return false;
                }

                function GetPMInvoiceFailure() {
                    $find('<%= ralpCreatePMChkBat.ClientID %>').hide('<%= rgCheckBatch.ClientID %>');
                    alert(result.get_message());
                }

                function rgCheckBatch_OnRowSelected(sender, args) {
                    var payeeName = args.get_tableView().get_dataItems()[args.get_itemIndexHierarchical()].get_element().cells[7].innerHTML.trim();
                    var payeeAddress = args.get_tableView().get_dataItems()[args.get_itemIndexHierarchical()].get_element().cells[8].innerHTML.trim();
                    var selectedAmount = $find("<%= rntbSelectedChkAmount.ClientID %>").get_value();
                    var amount = numberFormat(sender.get_masterTableView().get_dataItems()[args.get_itemIndexHierarchical()].get_element().cells[1].innerText);
                    if (selectedAmount != "") {
                        amount = parseFloat(amount) + parseFloat(selectedAmount);
                    }
                    $find("<%= rntbSelectedChkAmount.ClientID %>").set_value(amount);
                    if (payeeName == "") {
                        alert("Payee Name not found for the Health Center '" + args.get_tableView().get_dataItems()[args.get_itemIndexHierarchical()].get_element().cells[3].innerHTML.trim() + "'.");
                        args.get_tableView().deselectItem(args.get_itemIndexHierarchical());
                    }
                    else if (payeeAddress == "") {
                        alert("Payee Address not found for the Health Center '" + args.get_tableView().get_dataItems()[args.get_itemIndexHierarchical()].get_element().cells[3].innerHTML.trim() + "'.");
                        args.get_tableView().deselectItem(args.get_itemIndexHierarchical());
                    }
                    else if (payeeName == "" && payeeAddress == "") {
                        alert("Payee Name,Address not found for the Health Center '" + args.get_tableView().get_dataItems()[args.get_itemIndexHierarchical()].get_element().cells[3].innerHTML.trim() + "'.");
                        args.get_tableView().deselectItem(args.get_itemIndexHierarchical());
                    }

                }

                function rgCheckBatch_OnRowDeselected(sender, args) {
                    var selectedAmount = $find("<%= rntbSelectedChkAmount.ClientID %>").get_value();
                    var amount = numberFormat(sender.get_masterTableView().get_dataItems()[args.get_itemIndexHierarchical()].get_element().cells[1].innerText);
                    if (selectedAmount != "") {
                        amount = parseFloat(selectedAmount) - parseFloat(amount);
                    }
                    $find("<%= rntbSelectedChkAmount.ClientID %>").set_value(amount);
                }

                function numberFormat(currency) {
                    var curr = currency.toString().split(".");
                    var number = curr[0].replace(/[^0-9]/g, '');
                    if (curr[1] != undefined)
                        return number + "." + curr[1];
                    else
                        return number;
                }

                // Tab selecting event
                function rtsCreateBatch_OnClientTabSelecting(sender, args) {
                    var rgChecks = $find("<%= rgChecks.ClientID %>");
                    if (rgChecks != null) {
                        if (rgChecks.get_batchEditingManager().hasChanges(rgChecks.get_masterTableView())) {
                            alert("Please Save or Cancel the changes");
                            args.set_cancel(true);
                            return false;
                        }
                    }
                }

                function rtsCreateBatch_OnClientTabSelected(sender, args) {
                    if ($find("<%=rtsCreateBatch.ClientID %>").get_selectedTab().get_value() == "PC")
                        if (document.getElementById("<%= hfBatchID.ClientID %>").value == "0") {
                            BindEmptyGrid();
                        }
                    rgCheckBatch_OnGridCreated($find("<%= rgCheckBatch.ClientID%>"), '');
                    return false;
                }

                function BindEmptyGrid() {
                    var rgChecks = $find("<%=rgChecks.ClientID%>").get_masterTableView();
                    rgChecks.set_virtualItemCount(0);
                    rgChecks.set_dataSource(new Array());
                    rgChecks.dataBind();
                    rgChecks_OnGridCreated($find("<%= rgChecks.ClientID %>"), '');
                }

                // when clicking Create Batch Button
                function rbCreateBatch_OnClientClicking(sender, args) {
                    var rtbDescription = $find("<%= rtbDescription.ClientID %>");
                    var length = $find("<%= rgCheckBatch.ClientID %>").get_masterTableView().get_selectedItems().length;
                    if (rtbDescription.get_value() == "") {
                        args.set_cancel(true);
                        alert("Please enter Description");
                    }
                    else if (length == 0) {
                        args.set_cancel(true);
                        alert("Please select Invoice");
                    }
                    else
                        args.set_cancel(false);
                }

                function rbCreateBatch_OnClientClicked(sender, args) {
                    var pm_inv_id = "";
                    var rgCheckBatch = $find("<%= rgCheckBatch.ClientID %>").get_masterTableView();
                    var invoiceCount = rgCheckBatch.get_selectedItems().length;
                    var description = $find("<%= rtbDescription.ClientID %>").get_value();
                    for (var index = 0; index < invoiceCount; index++) {
                        var row = rgCheckBatch.get_selectedItems()[index];
                        if (pm_inv_id == "") {
                            pm_inv_id = row.get_dataItem().pm_inv_id;
                        }
                        else {
                            pm_inv_id = pm_inv_id + "," + row.get_dataItem().pm_inv_id;
                        }
                    }
                    $find('<%= ralpCreatePMChkBat.ClientID %>').show('<%= tblCreatePMChkBat.ClientID %>');
                    PageMethods.GeneraterbCreateBatch(pm_inv_id, description, GeneraterbCreateBatchSuccess, GeneraterbCreateBatchFailure);
                    return false;
                }

                function GeneraterbCreateBatchSuccess(result) {
                    if (result.split("|")[0] == "SUCCESS") {
                        $find("<%= rtbDescription.ClientID %>").set_value("");
                        document.getElementById("<%= hfBatchID.ClientID %>").value = result.split("|")[1];
                        $find('<%= ralpCreatePMChkBat.ClientID %>').hide('<%= tblCreatePMChkBat.ClientID %>');
                        $find("<%= rtsCreateBatch.ClientID %>").set_selectedIndex(1);
                        $find("<%= rmCreateBatch.ClientID %>").set_selectedIndex(1);
                        BindTblBatch();
                        BindrgPrintCheck();
                        BindrgCheckBatch();
                        alert("Batch '" + result.split("|")[1] + "' created successfully.");
                    } else {
                        alert(result.split("|")[1]);
                        $find('<%= ralpCreatePMChkBat.ClientID %>').hide('<%= tblCreatePMChkBat.ClientID %>');
                    }
                    return false;
                }

                function GeneraterbCreateBatchFailure(result) {
                    $find('<%= ralpCreatePMChkBat.ClientID %>').hide('<%= tblCreatePMChkBat.ClientID %>');
                    alert(result.get_message());
                }
                //End

                function imgBatch_OnClientClick(sender, args) {
                    var rgChecks = $find("<%= rgChecks.ClientID %>");
                    if (rgChecks.get_batchEditingManager().hasChanges(rgChecks.get_masterTableView())) {
                        alert("Please Save or Cancel the changes");
                        return false;
                    }

                    $find('<%= rwBatch.ClientID %>').set_title("Batches");
                    document.getElementById("<%= cbShowAll.ClientID %>").checked = false;
                    $find("<%= rtbSearchBatchID.ClientID %>").set_value("");
                    $find("<%= rtbSearchBatchName.ClientID %>").set_value("");
                    $find("<%= rdpBatchDate.ClientID %>").set_selectedDate(null);
                    BindBatchGrid();
                    $find('<%= rwBatch.ClientID %>').show();
                    return false;
                }

                function rbFind_OnClientClicked(sender, args) {
                    BindBatchGrid();
                    return false;
                }

                function rgBatches_OnCommand(sender, args) {
                    BindBatchGrid();
                    args.set_cancel(true);
                }

                function rgBatches_OnGridCreated(sender, args) {
                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                    var decidedHt = 350;

                    if (decidedHt > dataHeight) {
                        scrollArea.style.height = dataHeight + 17 + "px";
                        sender.GridHeaderDiv.style.marginRight = "0px";
                        sender.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                    }
                    else {
                        scrollArea.style.height = decidedHt + "px";
                        sender.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                    }
                }

                function BindBatchGrid() {
                    var cbShowAll = document.getElementById("<%= cbShowAll.ClientID %>").checked;
                    $find('<%= ralpCreatePMChkBat.ClientID %>').show('<%= rgBatches.ClientID %>');
                    var filterCond = "";
                    var masterTableView = $find("<%= rgBatches.ClientID %>").get_masterTableView();
                    if ($find("<%= rtbSearchBatchID.ClientID %>").get_value() != "") {
                        filterCond = filterCond + " AND chk_bat_id like '" + $find("<%= rtbSearchBatchID.ClientID %>").get_value() + "%'";
                    }
                    if ($find("<%= rtbSearchBatchName.ClientID %>").get_value() != "") {
                        filterCond = filterCond + " AND batch_name like '" + $find("<%= rtbSearchBatchName.ClientID %>").get_value() + "%'";
                    }
                    if ($find("<%= rdpBatchDate.ClientID %>").get_selectedDate() != null) {
                        filterCond = filterCond + " AND batch_date = '" + $find("<%= rdpBatchDate.ClientID %>").get_selectedDate().format("dd-MMM-yy") + "'";
                    }
                    PageMethods.GetCheckBatches(masterTableView.get_sortExpressions().toString(), filterCond, cbShowAll, GetCheckBatchesSuccess, GetCheckBatchesFailure);
                    return false;
                }

                function GetCheckBatchesSuccess(BatList) {
                    var rgBatches = $find('<%= rgBatches.ClientID %>').get_masterTableView();
                    if (BatList.length > 0) {
                        if (BatList[0].ErrMsg == "SUCCESS") {
                            rgBatches.set_dataSource(BatList);
                            rgBatches.dataBind();
                            $find('<%= rgBatches.ClientID %>').clearSelectedItems();
                        }
                        else {
                            alert(BatList[0].ErrMsg);
                        }
                    }
                    else {
                        EmptyGrid();
                    }
                    rgBatches_OnGridCreated($find('<%= rgBatches.ClientID %>'), '');
                    $find('<%= ralpCreatePMChkBat.ClientID %>').hide('<%= rgBatches.ClientID %>');
                    $find("<%= rwBatch.ClientID %>").set_height(document.getElementById("<%= tblBatches.ClientID %>").clientHeight + 50);
                    return false;
                }

                function GetCheckBatchesFailure() {
                    alert("Problem in loading Batches. Please contact Administrator.");
                    $find('<%= ralpCreatePMChkBat.ClientID %>').hide('<%= rgBatches.ClientID %>');
                }

                function EmptyGrid() {
                    $find('<%= rgBatches.ClientID %>').get_masterTableView().set_dataSource(new Array());
                    $find('<%= rgBatches.ClientID %>').get_masterTableView().dataBind();
                }

                function rgBatches_OnRowSelected(sender, args) {
                    document.getElementById("<%= hfBatchID.ClientID %>").value = args.get_item().get_dataItem()["ChkBatID"];
                    BindTblBatch();
                    BindrgPrintCheck();
                    return false;
                }

                function BindTblBatch() {
                    PageMethods.GetBatchList(document.getElementById("<%= hfBatchID.ClientID %>").value, function GetBatchListSuccess(result) {
                        if (result.split("|")[0] == "SUCCESS") {
                            $find("<%= rtbBatchID.ClientID %>").set_value(result.split("|")[1]);
                            $find("<%= rtbBatchName.ClientID %>").set_value(result.split("|")[2]);
                            $find("<%= rdiBatchDate.ClientID %>").set_value(result.split("|")[3]);
                            $find("<%= rtbStatus.ClientID %>").set_value(result.split("|")[4]);
                            $find("<%= rtbChkCount.ClientID %>").set_value(result.split("|")[5]);
                            $find("<%= rtbTotal.ClientID %>").set_value(result.split("|")[6]);
                        }
                        else {
                            alert(result.split("|")[0]);
                        }
                        return false;
                    }, GetBatchListFailure);
                    $find('<%= rwBatch.ClientID %>').close();
                    return false;
                }

                function GetBatchListFailure() {
                    alert("Problem in loading Details. Please contact Administrator.");
                }

                function rgChecks_OnGridCreated(sender, args) {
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
                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                    if ((browserWinHeight - 250) > dataHeight)
                        scrollArea.style.height = dataHeight + 17 + "px";
                    else
                        scrollArea.style.height = (browserWinHeight - 250) + "px";
                }

                function BindrgPrintCheck() {
                    var masterTableView = $find("<%= rgChecks.ClientID %>").get_masterTableView();
                    $find('<%= ralpCreatePMChkBat.ClientID %>').show('<%= tblPrintCheck.ClientID %>');
                    PageMethods.GetChecks(document.getElementById("<%= hfBatchID.ClientID %>").value, document.getElementById("<%= hfChkStatus.ClientID %>").value, document.getElementById("<%= hfChkStatusID.ClientID %>").value, masterTableView.get_sortExpressions().toString(), masterTableView.get_filterExpressions().toList(), GetChecksSuccess, GetChecksFailure)
                    return false;
                }

                function GetChecksSuccess(PrintBatList) {
                    var rgChecks = $find('<%= rgChecks.ClientID %>').get_masterTableView();
                    if (PrintBatList.length > 0) {
                        if (PrintBatList[0].ErrMsg == "SUCCESS") {
                            rgChecks.set_dataSource(PrintBatList);
                            rgChecks.dataBind();
                            $find('<%= rgChecks.ClientID %>').clearSelectedItems();

                        } else {
                            alert(PrintBatList[0].ErrMsg);
                        }
                    } else {
                        BindEmptyGrid();
                    }
                    $find('<%= ralpCreatePMChkBat.ClientID %>').hide('<%= tblPrintCheck.ClientID %>');
                    rgChecks_OnGridCreated($find('<%= rgChecks.ClientID %>'), '');
                    return false;
                }

                function GetChecksFailure() {
                    $find('<%= ralpCreatePMChkBat.ClientID %>').hide('<%= tblPrintCheck.ClientID %>');
                    alert(result.get_message());
                }

                function rcbViewOnly_OnClientSelectedIndexChanged(sender, args) {
                    document.getElementById("<%= hfChkStatus.ClientID %>").value = args.get_item().get_text();
                    document.getElementById("<%= hfChkStatusID.ClientID %>").value = args.get_item().get_value();
                    BindrgPrintCheck();
                }

                function rgChecks_OnBatchEditOpening(sender, args) {
                    $find('<%= rgChecks.ClientID %>').clearSelectedItems();
                    if (args.get_columnUniqueName() != "Memo") {
                        args.set_cancel(true);
                    }
                }

                function rgChecks_OnBatchEditOpened(sender, args) {
                    if (args.get_columnUniqueName() == "Memo") {
                        rgChecks_OnGridCreated($find("<%= rgChecks.ClientID %>"), '');
                    }
                }

                function ClearBatchEditingChanges(sender) {
                    $find("<%= rlbChecks.ClientID %>").get_items().clear();
                    sender.get_batchEditingManager()._changes = {};
                    $('#' + sender.get_id() + ' td.rgBatchChanged').removeClass('rgBatchChanged');
                    sender.repaint();
                    return false;
                }

                function ibRefreshCancelButton_Click(sender, args) {
                    var rgChecks = $find("<%= rgChecks.ClientID %>");
                    if (rgChecks.get_batchEditingManager().hasChanges(rgChecks.get_masterTableView())) {
                        if (!confirm("There are Unsaved changes. Are you sure you want to continue?")) {
                            return false;
                        } else {
                            ClearBatchEditingChanges($find("<%=rgChecks.ClientID%>"));
                            BindrgPrintCheck();
                        }
                    } else {
                        BindrgPrintCheck();
                    }
                    return false;
                }

                function rgChecks_OnBatchEditCellValueChanged(sender, args) {
                    if (args.get_columnUniqueName() == "Memo") {
                        var dataItem = args.get_row().control;
                        var chk_reg_id = dataItem.getDataKeyValue("chk_reg_id");
                        var old_memo = dataItem.getDataKeyValue("MEMO");
                        var new_memo = args.get_editorValue();
                        var rlbChecks = $find("<%= rlbChecks.ClientID%>");
                        var matchItem = rlbChecks.findItemByValue(chk_reg_id);
                        if (matchItem == null) {
                            var item = new Telerik.Web.UI.RadListBoxItem();
                            item.set_text(new_memo);
                            item.set_value(chk_reg_id);
                            rlbChecks.trackChanges();
                            rlbChecks.get_items().add(item);
                            rlbChecks.commitChanges();
                        }
                        else {
                            if (old_memo != new_memo)
                                matchItem.set_text(new_memo)
                            else {
                                rlbChecks.trackChanges();
                                rlbChecks.get_items().remove(matchItem);
                                rlbChecks.commitChanges();
                            }
                        }
                    }
                }

                function FormMemoXML() {
                    MemoXML = "";
                    var memo;
                    var rlbChecks = $find("<%= rlbChecks.ClientID%>");
                    var listBoxItemCount = rlbChecks.get_items().get_count();
                    for (listItemIndex = 0; listItemIndex < listBoxItemCount; listItemIndex++) {
                        var item = rlbChecks.getItem(listItemIndex);
                        memo = item.get_text();
                        MemoXMLForm(item.get_value(), memo);
                    }
                }

                function MemoXMLForm(chk_reg_id, memo) {
                    MemoXML = MemoXML + "<chk_rec><chk_reg_id>" + chk_reg_id + "</chk_reg_id>";
                    MemoXML = MemoXML + "<memo>" + memo + "</memo></chk_rec>";
                }

                function ibSaveChangesButton_OnClientClick(sender, args) {
                    $find('<%= ralpCreatePMChkBat.ClientID %>').show('<%= tblPrintCheck.ClientID %>');
                    var rgChecks = $find("<%= rgChecks.ClientID %>");
                    var masterTableView = $find("<%= rgChecks.ClientID %>").get_masterTableView();
                    var GridHasChanges = rgChecks.get_batchEditingManager().hasChanges(masterTableView);
                    if (GridHasChanges == true) {
                        FormMemoXML();
                        PageMethods.ManagePrintChecks("<chk_reg>" + MemoXML + "</chk_reg>", ManagePrintChecksSuccess, ManagePrintChecksFailure);

                    } else {
                        $find('<%= ralpCreatePMChkBat.ClientID %>').hide('<%= tblPrintCheck.ClientID %>');
                        alert("No changes to save");
                    }
                    ClearBatchEditingChanges($find("<%=rgChecks.ClientID%>"));
                    return false;
                }

                function ManagePrintChecksSuccess(result) {
                    if (result.split("|")[0] == "ERROR") {
                        $find('<%= ralpCreatePMChkBat.ClientID %>').hide('<%= tblPrintCheck.ClientID %>');
                        alert(result.split("|")[1]);
                        $find('<%= rgChecks.ClientID %>').clearSelectedItems();
                    }
                    else {
                        $find("<%= rlbChecks.ClientID %>").get_items().clear();
                        BindrgPrintCheck();
                    }
                    $find('<%= ralpCreatePMChkBat.ClientID %>').hide('<%= tblPrintCheck.ClientID %>');
                }

                function ManagePrintChecksFailure(result) {
                    $find('<%= ralpCreatePMChkBat.ClientID %>').hide('<%= tblPrintCheck.ClientID %>');
                    alert(result.get_message());
                }

                function ibExportToExcel_Click(sender, args) {
                    $find("<%= rbHiddenExportExcel.ClientID %>").click();
                    return false;
                }

                function rgChecks_OnCommand(sender, args) {
                    args.set_cancel(true);
                    var rgChecks = $find("<%= rgChecks.ClientID %>");
                    if (args.get_commandName() == "Filter" || args.get_commandName() == "Sort") {
                        if (rgChecks.get_batchEditingManager().hasChanges(rgChecks.get_masterTableView())) {
                            alert("Please Save or Cancel the changes.");
                            args.set_cancel(true);
                        } else {
                            $find("<%= rgChecks.ClientID%>").get_masterTableView().clearSelectedItems();
                            if (document.getElementById("<%= hfBatchID.ClientID %>").value == "0") {
                                BindEmptyGrid();
                            }
                            else {
                                BindrgPrintCheck();
                            }
                            return false;
                        }
                    }
                }

                // View only Drop Down Opening
                function rcbViewOnly_OnClientDropDownOpening(sender, args) {
                    var rgChecks = $find("<%= rgChecks.ClientID %>");
                    if (rgChecks.get_batchEditingManager().hasChanges(rgChecks.get_masterTableView())) {
                        alert("Please Save or Cancel the changes");
                        args.set_cancel(true);
                        return false;
                    }
                }

                function rcbViewOnly_OnClientKeyPressing(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        if ((args.get_domEvent().keyCode == "9") || (args.get_domEvent().keyCode == "13")) {
                            sender.get_highlightedItem().select();
                        }
                    }
                }

                function rcbViewOnly_OnClientItemsRequested(sender, args) {
                    if (sender.get_items().get_count() != 0) {
                        var comboItem = new Telerik.Web.UI.RadComboBoxItem();
                        comboItem.set_text("All");
                        comboItem.set_value("0");
                        sender.get_items().insert(0, comboItem);
                        sender.commitChanges();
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

                function rbPrintChecks_OnClientClicking(sender, args) {
                    var rgChecks = $find("<%= rgChecks.ClientID %>");
                    if (rgChecks.get_batchEditingManager().hasChanges(rgChecks.get_masterTableView())) {
                        alert("Please Save or Cancel the changes");
                        args.set_cancel(true);
                        return false;
                    }

                    args.set_cancel(false);
                    var tblPrintCheck = document.getElementById("tblPrintCheck");
                    if ($find("<%= rgChecks.ClientID %>").get_masterTableView().get_dataItems() == 0) {
                        alert("Please select a Batch and Print.");
                        args.set_cancel(true);
                    }
                    else if ($telerik.findControl(tblPrintCheck, "rtbStatus").get_value() == "PROCESSED") {
                        alert("Check Batch printed already.");
                        args.set_cancel(true);
                    }
                    else if ($find("<%= rgChecks.ClientID %>").get_selectedItems().length != 0)
                        alert("This will print all the checks in the Batch not only the selected ones.");
                }

                function rbRePrintChecks_OnClientClicking(sender, args) {
                    var rgChecks = $find("<%= rgChecks.ClientID %>");
                    if (rgChecks.get_batchEditingManager().hasChanges(rgChecks.get_masterTableView())) {
                        alert("Please Save or Cancel the changes");
                        args.set_cancel(true);
                        return false;
                    }
                    args.set_cancel(false);
                    if ($telerik.findControl(tblPrintCheck, "rtbStatus").get_value() == "NEW" || $telerik.findControl(tblPrintCheck, "rtbStatus").get_value() == "REISSUE") {
                        alert("Check Batch not printed yet.");
                        args.set_cancel(true);
                    }
                    else if ($find("<%= rgChecks.ClientID %>").get_selectedItems().length == 0) {
                        alert("Please select check and proceed.");
                        args.set_cancel(true);
                    }
                }

                function rbRePrintChecks_OnClientClicked(sender, args) {
                    CheckXML = "";
                    var printCheck = sender.get_id().toString();
                    var rgChecks = $find("<%= rgChecks.ClientID %>").get_masterTableView();
                    if (printCheck == "rbRePrintChecks") {
                        var IdCount = rgChecks.get_selectedItems().length;
                        CheckXML = "<ChkReg>"
                        for (var index = 0; index < IdCount; index++) {
                            var row = rgChecks.get_selectedItems()[index];
                            CheckXML = CheckXML + "<ChkRegID>" + row.get_dataItem().chk_reg_id + "</ChkRegID>";
                            document.getElementById("<%= hfChkRegID.ClientID %>").value = row.get_dataItem().chk_reg_id + "|chk_reg_id";
                        }
                        CheckXML = CheckXML + "</ChkReg>"
                    } else {
                        document.getElementById("<%= hfChkRegID.ClientID %>").value = "";
                    }
                    PageMethods.GetrbPrintChecks(printCheck, CheckXML, document.getElementById("<%= hfBatchID.ClientID %>").value, function GetrbPrintChecksSuccess(result) {
                        if (sender.get_id().toString() == "rbRePrintChecks" && rgChecks.get_selectedItems().length != 1) {
                            document.getElementById("<%= hfChkRegID.ClientID %>").value = result.split("|")[1] + "|prt_bat_id";
                        }
                        if (result.split("|")[0] == "SUCCESS") {
                            BindrgPrintCheck();
                            BindTblBatch();
                            document.getElementById("<%= hfCalReport.ClientID %>").value = "Yes"
                            $find('<%= rgChecks.ClientID %>').clearSelectedItems();
                        } else {
                            alert(result.split("|")[1]);
                        }
                        if (document.getElementById("hfCalReport") != null) {
                            if (document.getElementById("<%= hfCalReport.ClientID %>").value == "Yes") {
                                if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                                    var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                                    var i;
                                    for (i = 0; i < radioLength; i++) {
                                        if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                            if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                                // To call new trdx report via webservice call
                                                document.getElementById("<%=btnTrdxPrint.ClientID %>").click();
                                                break;
                                            }
                                            else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                                // To Call  rdf report
                                                document.getElementById("<%= btnDummyPrintchecks.ClientID %>").click();
                                                break;
                                            }
                                        }
                                    }
                                }
                                //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"
                                else {
                                    if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                                        // To Call  rdf report
                                        document.getElementById("<%= btnDummyPrintchecks.ClientID %>").click();
                                    }
                                    else {
                                        //To call new trdx report via webservice call
                                        document.getElementById("<%=btnTrdxPrint.ClientID %>").click();
                                    }
                                }
                                document.getElementById("<%= hfCalReport.ClientID %>").value = "No";
                            }
                        }
                        return false;
                    }, GetrbPrintChecksFailure);
                    return false;
                }

                function GetrbPrintChecksFailure() {
                    alert(result.get_message());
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
        <div>
            <table id="tblCheck" runat="server" width="100%">
                <tr>
                    <td>
                        <telerik:RadTabStrip ID="rtsCreateBatch" runat="server" MultiPageID="rmCreateBatch"
                            AutoPostBack="false" ResolvedRenderMode="Classic" SelectedIndex="0" OnClientTabSelected="rtsCreateBatch_OnClientTabSelected" OnClientTabSelecting="rtsCreateBatch_OnClientTabSelecting">
                            <Tabs>
                                <telerik:RadTab Text="Create Batch" Value="CB" PageViewID="rpvCreateBatch">
                                </telerik:RadTab>
                                <telerik:RadTab Text="Print Check" Value="PC" PageViewID="rpvPrintCheck">
                                </telerik:RadTab>
                            </Tabs>
                        </telerik:RadTabStrip>
                        <telerik:RadMultiPage ID="rmCreateBatch" runat="server" Width="100%" SelectedIndex="0"
                            RenderSelectedPageOnly="false">
                            <telerik:RadPageView ID="rpvCreateBatch" runat="server" Width="100%">
                                <table id="tblCreatePMChkBat" runat="server" width="100%" style="table-layout: fixed">
                                    <tr>
                                        <td style="width: 65px;">
                                            <asp:Label ID="lblDescription" runat="server" Text="Description" Width="20px"></asp:Label>
                                        </td>
                                        <td style="width: 290px;">
                                            <telerik:RadTextBox ID="rtbDescription" runat="server" Width="270px">
                                            </telerik:RadTextBox>
                                        </td>
                                        <td style="width: 50px;">
                                            <asp:Label ID="lblSelectedChkAmount" runat="server" Text="Selected" Width="20px"></asp:Label>
                                        </td>
                                        <td style="width: 120px;">
                                            <telerik:RadNumericTextBox ID="rntbSelectedChkAmount" runat="server" Width="100px" EnabledStyle-HorizontalAlign="Right"
                                                ReadOnly="true" ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                            </telerik:RadNumericTextBox>
                                        </td>
                                        <td style="width: 30px;">
                                            <asp:Label ID="lblTotalChkAmount" runat="server" Text="Total" Width="20px"></asp:Label>
                                        </td>
                                        <td style="width: 120px;">
                                            <telerik:RadNumericTextBox ID="rntbTotChkAmount" runat="server" Width="100px" ReadOnly="true" EnabledStyle-HorizontalAlign="Right"
                                                ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                            </telerik:RadNumericTextBox>
                                        </td>
                                        <td>
                                            <telerik:RadButton ID="rbGetPayments" runat="server" Text="Get Payments" Font-Bold="true"
                                                AutoPostBack="false" OnClientClicking="rbGetPayments_OnClientClicking">
                                            </telerik:RadButton>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td colspan="7">
                                            <telerik:RadGrid ID="rgCheckBatch" runat="server" Width="100%" AutoGenerateColumns="false"
                                                AllowSorting="true" AllowMultiRowSelection="true" AllowAutomaticInserts="true" AllowMultiColumnSorting="true"
                                                AllowFilteringByColumn="true">
                                                <ClientSettings Selecting-AllowRowSelect="true">
                                                    <ClientEvents OnRowSelected="rgCheckBatch_OnRowSelected" OnRowDeselected="rgCheckBatch_OnRowDeselected"
                                                        OnGridCreated="rgCheckBatch_OnGridCreated" OnCommand="rgCheckBatch_OnCommand" OnRowDataBound="rgCheckBatch_OnRowDataBound" />
                                                    <Scrolling AllowScroll="true" UseStaticHeaders="true" FrozenColumnsCount="3" />
                                                    <Selecting UseClientSelectColumnOnly="true" />
                                                </ClientSettings>
                                                <MasterTableView AutoGenerateColumns="false" DataKeyNames="PM_INV_ID"
                                                    ClientDataKeyNames="pm_inv_id, invoice_date, open_amount, name, hc_name, grp_num, payee_name, payee_address" AllowMultiColumnSorting="true">
                                                    <BatchEditingSettings EditType="Row" />
                                                    <NoRecordsTemplate>
                                                        No records to display.
                                                    </NoRecordsTemplate>
                                                    <Columns>
                                                        <telerik:GridClientSelectColumn>
                                                            <HeaderStyle Width="35px" HorizontalAlign="Center" />
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" />
                                                        </telerik:GridClientSelectColumn>
                                                        <telerik:GridBoundColumn DataField="open_amount" FilterControlWidth="90px" Visible="True"
                                                            DataFormatString="{0:0.00}" AutoPostBackOnFilter="true" DataType="System.Decimal" CurrentFilterFunction="EqualTo"
                                                            FilterControlAltText="Filter open_amount column" HeaderText="Check Amount" UniqueName="INVOICE_AMOUNT">
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="130px" />
                                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Right" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="name" FilterControlWidth="250px" FilterControlAltText="Filter name column"
                                                            AutoPostBackOnFilter="true" HeaderText="Group Name" UniqueName="NAME" CurrentFilterFunction="StartsWith">
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="290px" />
                                                            <ItemStyle VerticalAlign="Top" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="hc_name" FilterControlWidth="250px" AutoPostBackOnFilter="true"
                                                            FilterControlAltText="Filter hc_name column" HeaderText="Health Center Name" UniqueName="HC_NAME" CurrentFilterFunction="StartsWith">
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="290px" />
                                                            <ItemStyle VerticalAlign="Top" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="grp_num" FilterControlWidth="100px" FilterControlAltText="Filter grp_num column"
                                                            AutoPostBackOnFilter="true" HeaderText="Group Num" UniqueName="GRP_NUM" CurrentFilterFunction="StartsWith">
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="140px" />
                                                            <ItemStyle VerticalAlign="Top" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="pm_inv_id" FilterControlWidth="70px" Visible="True" CurrentFilterFunction="EqualTo"
                                                            AutoPostBackOnFilter="true" FilterControlAltText="Filter pm_inv_id column" HeaderText="Invoice #"
                                                            UniqueName="PM_INV_ID">
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="110px" />
                                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Right" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridDateTimeColumn DataField="invoice_date" HeaderText="Invoice Date" DataFormatString="{0:MM-dd-yyyy}"
                                                            HeaderStyle-Width="130px" DataType="System.DateTime" PickerType="None"
                                                            FilterDateFormat="MM-dd-yyyy" UniqueName="INVOICE_DATE" ItemStyle-HorizontalAlign="Center" FilterControlAltText="Filter invoice_date column"
                                                            ItemStyle-VerticalAlign="Top" ItemStyle-Width="130px" HeaderStyle-HorizontalAlign="Center"
                                                            HeaderStyle-VerticalAlign="Top" HeaderStyle-Font-Bold="true" CurrentFilterFunction="Equalto"
                                                            AutoPostBackOnFilter="true" FilterControlWidth="80%">
                                                        </telerik:GridDateTimeColumn>
                                                        <telerik:GridBoundColumn DataField="payee_name" FilterControlWidth="160px" Visible="True"
                                                            AutoPostBackOnFilter="true" FilterControlAltText="Filter payee_name column" HeaderText="Payee Name"
                                                            UniqueName="PAYEE_NAME" CurrentFilterFunction="StartsWith">
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="200px" />
                                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="payee_address" FilterControlWidth="260px" Visible="True"
                                                            AutoPostBackOnFilter="true" FilterControlAltText="Filter payee_address column" HeaderText="Payee Address"
                                                            UniqueName="PAYEE_ADDRESS" CurrentFilterFunction="StartsWith">
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="300px" />
                                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" />
                                                        </telerik:GridBoundColumn>
                                                    </Columns>
                                                </MasterTableView>
                                            </telerik:RadGrid>
                                        </td>
                                    </tr>
                                    <tr align="center">
                                        <td colspan="7">
                                            <telerik:RadButton ID="rbCreateBatch" runat="server" Text="Create Batch" Width="200px" AutoPostBack="false"
                                                Font-Bold="true" OnClientClicking="rbCreateBatch_OnClientClicking" OnClientClicked="rbCreateBatch_OnClientClicked">
                                            </telerik:RadButton>
                                        </td>
                                    </tr>
                                </table>
                            </telerik:RadPageView>
                            <telerik:RadPageView ID="rpvPrintCheck" runat="server" Width="100%">
                                <table id="tblPrintCheck" runat="server" width="100%" style="table-layout: fixed">
                                    <tr>
                                        <td>
                                            <table id="tblBatch" runat="server" width="60%" style="table-layout: fixed;">
                                                <tr>
                                                    <td align="left" rowspan="2" style="vertical-align: top; width: 20px;">
                                                        <asp:ImageButton ID="imgBatch" runat="server" ImageUrl="~/Picture/FindImageTrans.png"
                                                            Width="20px" Height="20px" ToolTip="Search Batch" OnClientClick="return imgBatch_OnClientClick(this,'');" />
                                                    </td>
                                                    <td align="left" style="width: 70px;">
                                                        <asp:Label ID="lblBatch" runat="server" Text="Batch"></asp:Label>
                                                    </td>
                                                    <td align="left" style="width: 135px;">
                                                        <telerik:RadTextBox ID="rtbBatchID" runat="server" Width="115px"
                                                            ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                                            ReadOnly="true" Style="text-transform: uppercase;">
                                                        </telerik:RadTextBox>
                                                    </td>
                                                    <td align="left" style="width: 80px;">
                                                        <asp:Label ID="lblBatchName" runat="server" Text="Batch Name"></asp:Label>
                                                    </td>
                                                    <td align="left" style="width: 220px;">
                                                        <telerik:RadTextBox ID="rtbBatchName" runat="server" Width="200px"
                                                            ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                                            ReadOnly="true" Style="text-transform: uppercase;">
                                                        </telerik:RadTextBox>
                                                    </td>
                                                    <td align="left" style="width: 35px;">
                                                        <asp:Label ID="lblDate" runat="server" Text="Date"></asp:Label>
                                                    </td>
                                                    <td align="left" style="width: 170px;">
                                                        <telerik:RadDateInput ID="rdiBatchDate" Width="80px" ReadOnly="true" runat="server"
                                                            ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                                        </telerik:RadDateInput>
                                                    </td>
                                                    <td align="left" style="width: 40px;">
                                                        <asp:Label ID="lblStatus" runat="server" Text="Status"></asp:Label>
                                                    </td>
                                                    <td align="left" style="width: 120px;">
                                                        <telerik:RadTextBox ID="rtbStatus" runat="server" Width="100px"
                                                            ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                                            ReadOnly="true" Style="text-transform: uppercase;">
                                                        </telerik:RadTextBox>
                                                    </td>
                                                </tr>
                                                <tr>
                                                    <td align="left">
                                                        <asp:Label ID="lblViewOnly" runat="server" Text="View Only"></asp:Label>
                                                    </td>
                                                    <td align="left">
                                                        <telerik:RadComboBox ID="rcbViewOnly" runat="server" EnableLoadOnDemand="true" AutoPostBack="false" Width="115px" OnClientItemsRequested="rcbViewOnly_OnClientItemsRequested"
                                                            OnClientSelectedIndexChanged="rcbViewOnly_OnClientSelectedIndexChanged" MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true" EmptyMessage="All"
                                                            OnClientKeyPressing="rcbViewOnly_OnClientKeyPressing" Filter="StartsWith" DataTextField="chk_status" DataValueField="chk_status_id" OnClientDropDownOpening="rcbViewOnly_OnClientDropDownOpening">
                                                            <WebServiceSettings Path="CreatePMCheckBatch.aspx" Method="GetBatchStatus"></WebServiceSettings>
                                                        </telerik:RadComboBox>
                                                    </td>
                                                    <td align="left">
                                                        <asp:Label ID="lblChkCount" runat="server" Text="Check Count"></asp:Label>
                                                    </td>
                                                    <td align="left" style="width: 50px;">
                                                        <telerik:RadNumericTextBox ID="rtbChkCount" runat="server" Width="50px" EnabledStyle-HorizontalAlign="Right" NumberFormat-DecimalDigits="0"
                                                            ReadOnly="true" ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                                        </telerik:RadNumericTextBox>
                                                    </td>
                                                    <td align="left">
                                                        <asp:Label ID="lblTotal" runat="server" Text="Total"></asp:Label>
                                                    </td>
                                                    <td align="left">
                                                        <telerik:RadNumericTextBox ID="rtbTotal" runat="server" Width="150px" EnabledStyle-HorizontalAlign="Right" NumberFormat-DecimalDigits="2"
                                                            ReadOnly="true" ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                                        </telerik:RadNumericTextBox>
                                                    </td>
                                                    <td>
                                                        <telerik:RadButton ID="rbHiddenExportExcel" runat="server" Style="display: none;"></telerik:RadButton>
                                                    </td>
                                                </tr>
                                                <tr>
                                                    <td colspan="7" align="right">
                                                        <telerik:RadButton ID="rbPrintChecks" runat="server" Text="Print Checks" Width="100px"
                                                            OnClientClicking="rbPrintChecks_OnClientClicking" Font-Bold="true" OnClientClicked="rbRePrintChecks_OnClientClicked">
                                                        </telerik:RadButton>
                                                    </td>
                                                    <td colspan="2" align="center">
                                                        <telerik:RadButton ID="rbRePrintChecks" runat="server" Text="Reprint Checks" Width="110px"
                                                            OnClientClicking="rbRePrintChecks_OnClientClicking" OnClientClicked="rbRePrintChecks_OnClientClicked"
                                                            Font-Bold="true">
                                                        </telerik:RadButton>
                                                        <asp:HiddenField ID="hfCalReport" runat="server" Value="No" />
                                                    </td>
                                                </tr>
                                            </table>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td>
                                            <telerik:RadGrid ID="rgChecks" runat="server" AutoGenerateColumns="false" Width="100%"
                                                ResolvedRenderMode="Classic" AllowSorting="true" AllowFilteringByColumn="true"
                                                AllowMultiRowSelection="true">
                                                <ExportSettings OpenInNewWindow="true" Excel-Format="Xlsx" ExportOnlyData="true"></ExportSettings>
                                                <ClientSettings EnablePostBackOnRowClick="false" Selecting-AllowRowSelect="true" Scrolling-FrozenColumnsCount="5"
                                                    Scrolling-ScrollHeight="100px" Scrolling-AllowScroll="true" Scrolling-UseStaticHeaders="true"
                                                    Scrolling-SaveScrollPosition="true">
                                                    <ClientEvents OnGridCreated="rgChecks_OnGridCreated" OnBatchEditOpening="rgChecks_OnBatchEditOpening"
                                                        OnBatchEditOpened="rgChecks_OnBatchEditOpened" OnCommand="rgChecks_OnCommand" OnBatchEditCellValueChanged="rgChecks_OnBatchEditCellValueChanged" />
                                                </ClientSettings>
                                                <MasterTableView Width="100%" AllowMultiColumnSorting="true" EditMode="Batch" CommandItemDisplay="Top"
                                                    TableLayout="Fixed" AlternatingItemStyle-BackColor="White" ClientDataKeyNames="chk_reg_id,MEMO">
                                                    <BatchEditingSettings EditType="Row" />
                                                    <CommandItemTemplate>
                                                        <table id="tblCmdItmTmplte" runat="server">
                                                            <tr>
                                                                <td style="padding-left: 20px;">
                                                                    <asp:ImageButton ID="imgSaveChanges" runat="server" ImageUrl="~/Picture/Save.gif"
                                                                        ToolTip="Save changes" Style="vertical-align: middle;" OnClientClick="return ibSaveChangesButton_OnClientClick(this);" />
                                                                    <asp:LinkButton ID="lnkSaveChanges" runat="server" Text="Save changes" ForeColor="White"
                                                                        Font-Underline="false" OnClientClick="return ibSaveChangesButton_OnClientClick(this);"></asp:LinkButton>
                                                                </td>
                                                                <td style="padding-left: 20px;">
                                                                    <asp:ImageButton ID="imgCancelChanges" runat="server" ImageUrl="~/Picture/Cancel.gif"
                                                                        ToolTip="Cancel changes" Style="vertical-align: middle;" OnClientClick="return ibRefreshCancelButton_Click(this);" />
                                                                    <asp:LinkButton ID="lnkCancelChanges" runat="server" Text="Cancel changes" ForeColor="White"
                                                                        Font-Underline="false" OnClientClick="return ibRefreshCancelButton_Click(this);"></asp:LinkButton>
                                                                </td>
                                                                <td style="padding-left: 1180px;">
                                                                    <asp:ImageButton ID="imgbtnRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                        ToolTip="Refresh" Style="vertical-align: middle;" OnClientClick="return ibRefreshCancelButton_Click(this);" />
                                                                    <asp:LinkButton ID="lnkRefresh" runat="server" Text="Refresh" ForeColor="White"
                                                                        Font-Underline="false" OnClientClick="return ibRefreshCancelButton_Click(this);"></asp:LinkButton>
                                                                </td>
                                                                <td style="padding-left: 10px;">
                                                                    <asp:ImageButton ID="imgbtnExportToExcel" runat="server" ImageUrl="~/Picture/ExportToExcel.gif"
                                                                        Style="vertical-align: middle;" OnClientClick="return ibExportToExcel_Click(this);" />
                                                                </td>
                                                            </tr>
                                                        </table>
                                                    </CommandItemTemplate>
                                                    <NoRecordsTemplate>
                                                        No records to display.
                                                    </NoRecordsTemplate>
                                                    <Columns>
                                                        <telerik:GridClientSelectColumn Exportable="false">
                                                            <HeaderStyle Width="35px" HorizontalAlign="Center" />
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="35px" />
                                                        </telerik:GridClientSelectColumn>
                                                        <telerik:GridBoundColumn DataField="amount_chk" FilterControlWidth="90px" DataFormatString="{0:0.00}" DataType="System.Decimal" AutoPostBackOnFilter="true"
                                                            FilterControlAltText="Filter amount_chk column" HeaderText="Check Amount" AllowFiltering="true" UniqueName="amount_chk" CurrentFilterFunction="EqualTo">
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="130px" />
                                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Right" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="chk_number" FilterControlWidth="90px" Visible="True"
                                                            DataType="System.Int32" AutoPostBackOnFilter="true" AllowFiltering="true" FilterControlAltText="Filter chk_number column"
                                                            HeaderText="Check Number" UniqueName="chk_number" CurrentFilterFunction="EqualTo">
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="130px" />
                                                            <ItemStyle VerticalAlign="Top" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridDateTimeColumn DataField="chk_date" HeaderText="Check Date" DataFormatString="{0:MM-dd-yyyy}"
                                                            HeaderStyle-Width="120px" DataType="System.DateTime" PickerType="None"
                                                            FilterDateFormat="MM-dd-yyyy" UniqueName="chk_date" ItemStyle-HorizontalAlign="Center"
                                                            ItemStyle-VerticalAlign="Top" ItemStyle-Width="120px" HeaderStyle-HorizontalAlign="Center"
                                                            HeaderStyle-VerticalAlign="Top" HeaderStyle-Font-Bold="true" CurrentFilterFunction="Equalto"
                                                            AutoPostBackOnFilter="true" FilterControlWidth="80%">
                                                        </telerik:GridDateTimeColumn>
                                                        <telerik:GridBoundColumn DataField="chk_status" FilterControlWidth="90px" Visible="True"
                                                            AutoPostBackOnFilter="true" AllowFiltering="true" FilterControlAltText="Filter chk_status column" HeaderText="Status"
                                                            UniqueName="chk_status" CurrentFilterFunction="StartsWith">
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="130px" />
                                                            <ItemStyle VerticalAlign="Top" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="pm_inv_id" FilterControlWidth="70px" Visible="True"
                                                            AutoPostBackOnFilter="true" FilterControlAltText="Filter pm_inv_id column" HeaderText="Invoice #"
                                                            UniqueName="pm_inv_id" CurrentFilterFunction="EqualTo" AllowFiltering="true">
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="110px" />
                                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Right" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="Name" FilterControlWidth="250px" FilterControlAltText="Filter Name column"
                                                            AutoPostBackOnFilter="true" HeaderText="Group Name" UniqueName="Name" AllowFiltering="true" CurrentFilterFunction="StartsWith">
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="290px" />
                                                            <ItemStyle VerticalAlign="Top" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="hc_name" AllowFiltering="true" FilterControlWidth="250px" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith"
                                                            FilterControlAltText="Filter hc_name column" HeaderText="Health Center Name" UniqueName="hc_name">
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="290px" />
                                                            <ItemStyle VerticalAlign="Top" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="bnk_acc_code" FilterControlWidth="70px" Visible="True" CurrentFilterFunction="StartsWith"
                                                            AutoPostBackOnFilter="true" FilterControlAltText="Filter bnk_acc_code column" HeaderText="Bank Code"
                                                            UniqueName="bnk_acc_code">
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="110px" />
                                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="Description" FilterControlWidth="160px" Visible="True" CurrentFilterFunction="StartsWith"
                                                            AutoPostBackOnFilter="true" FilterControlAltText="Filter Description column" HeaderText="Bank"
                                                            UniqueName="Description">
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="200px" />
                                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="payee_name" FilterControlWidth="160px" Visible="True" CurrentFilterFunction="StartsWith"
                                                            AutoPostBackOnFilter="true" FilterControlAltText="Filter payee_name column" HeaderText="Payee Name"
                                                            UniqueName="PAYEE_NAME" AllowFiltering="true">
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="200px" />
                                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="payee_address" FilterControlWidth="260px" Visible="True" CurrentFilterFunction="StartsWith"
                                                            AutoPostBackOnFilter="true" FilterControlAltText="Filter payee_address column" HeaderText="Payee Address"
                                                            UniqueName="payee_address">
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="300px" />
                                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="reprint_count" FilterControlWidth="70px" Visible="True" CurrentFilterFunction="EqualTo"
                                                            DataType="System.Int32" AutoPostBackOnFilter="true" FilterControlAltText="Filter reprint_count column"
                                                            HeaderText="Reprints" UniqueName="reprint_count">
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="110px" />
                                                            <ItemStyle VerticalAlign="Top" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="amount_void" FilterControlWidth="90px" Visible="True" CurrentFilterFunction="EqualTo"
                                                            DataType="System.Decimal" AutoPostBackOnFilter="true" FilterControlAltText="Filter amount_void column"
                                                            HeaderText="Amount Voided" DataFormatString="{0:0.00}" UniqueName="amount_void">
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="130px" />
                                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Right" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridDateTimeColumn DataField="chk_void_date" HeaderText="Voided Date" DataFormatString="{0:MM-dd-yyyy}"
                                                            HeaderStyle-Width="120px" DataType="System.DateTime" PickerType="None"
                                                            FilterDateFormat="MM-dd-yyyy" UniqueName="chk_void_date" ItemStyle-HorizontalAlign="Center"
                                                            ItemStyle-VerticalAlign="Top" ItemStyle-Width="120px" HeaderStyle-HorizontalAlign="Center"
                                                            HeaderStyle-VerticalAlign="Top" HeaderStyle-Font-Bold="true" CurrentFilterFunction="Equalto"
                                                            AutoPostBackOnFilter="true" FilterControlWidth="80%">
                                                        </telerik:GridDateTimeColumn>
                                                        <telerik:GridTemplateColumn DataField="MEMO" FilterControlWidth="250px" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith"
                                                            HeaderText="Memo" UniqueName="Memo">
                                                            <EditItemTemplate>
                                                                <telerik:RadTextBox ID="rtbMemo" runat="server" Width="250px" MaxLength="80">
                                                                </telerik:RadTextBox>
                                                            </EditItemTemplate>
                                                            <ClientItemTemplate>
                                                                #= MEMO#
                                                            </ClientItemTemplate>
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="290px" />
                                                            <ItemStyle VerticalAlign="Top" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridBoundColumn DataField="chk_bat_id" Visible="true" FilterControlWidth="70px" CurrentFilterFunction="EqualTo"
                                                            AutoPostBackOnFilter="true" HeaderText="Check Batch #" UniqueName="chk_bat_id"
                                                            FilterControlAltText="Filter chk_bat_id column">
                                                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" Width="110px" />
                                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Right" />
                                                        </telerik:GridBoundColumn>
                                                    </Columns>
                                                </MasterTableView>
                                            </telerik:RadGrid>
                                            <telerik:RadListBox ID="rlbChecks" runat="server" Style="display: none;">
                                            </telerik:RadListBox>
                                        </td>
                                    </tr>
                                </table>
                            </telerik:RadPageView>
                        </telerik:RadMultiPage>
                    </td>
                </tr>
            </table>
            <telerik:RadWindow ID="rwBatch" runat="server" Behaviors="Close,Move" EnableShadow="true"
                Modal="true" VisibleStatusbar="false" Opacity="100" Width="640px">
                <ContentTemplate>
                    <table id="tblBatches" runat="server" width="100%" style="table-layout: fixed;">
                        <tr>
                            <td style="width: 60px; padding-left: 20px;">
                                <asp:Label ID="lblBatchID" runat="server" Text="Batch"></asp:Label>
                            </td>
                            <td style="width: 170px;">
                                <telerik:RadTextBox ID="rtbSearchBatchID" runat="server" Width="155px">
                                </telerik:RadTextBox>
                            </td>
                            <td style="width: 70px;">
                                <asp:Label ID="lblSearchBatchName" runat="server" Text="Batch Name"></asp:Label>
                            </td>
                            <td style="width: 210px;">
                                <telerik:RadTextBox ID="rtbSearchBatchName" runat="server" Width="200px">
                                </telerik:RadTextBox>
                            </td>
                        </tr>
                        <tr>
                            <td style="width: 60px; padding-left: 20px;">
                                <asp:Label ID="lblBatchDate" runat="server" Text="Batch Date"></asp:Label>
                            </td>
                            <td style="width: 170px;">
                                <telerik:RadDatePicker ID="rdpBatchDate" runat="server" Width="100px">
                                    <DateInput runat="server" DateFormat="MM-dd-yyyy">
                                    </DateInput>
                                </telerik:RadDatePicker>
                            </td>
                            <td colspan="2">&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;
                            <asp:CheckBox ID="cbShowAll" runat="server" Text="Show All" />
                            </td>
                        </tr>
                        <tr align="center">
                            <td colspan="4">
                                <telerik:RadButton ID="rbFind" runat="server" Text="Find" OnClientClicked="rbFind_OnClientClicked"
                                    AutoPostBack="false">
                                </telerik:RadButton>
                            </td>
                        </tr>
                        <tr>
                            <td colspan="4">
                                <telerik:RadGrid ID="rgBatches" runat="server" AutoGenerateColumns="false" Width="100%"
                                    AllowSorting="true">
                                    <ClientSettings EnablePostBackOnRowClick="false">
                                        <Selecting AllowRowSelect="true" />
                                        <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                        <ClientEvents OnCommand="rgBatches_OnCommand" OnRowSelected="rgBatches_OnRowSelected" />
                                    </ClientSettings>
                                    <MasterTableView AllowMultiColumnSorting="true" Width="100%">
                                        <NoRecordsTemplate>
                                            No records to display.
                                        </NoRecordsTemplate>
                                        <Columns>
                                            <telerik:GridClientSelectColumn>
                                                <HeaderStyle Width="35px" HorizontalAlign="Center" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="35px" />
                                            </telerik:GridClientSelectColumn>
                                            <telerik:GridBoundColumn DataField="ChkBatID" HeaderText="Batch" UniqueName="ChkBatID"
                                                SortExpression="chk_bat_id">
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="100px" />
                                                <ItemStyle VerticalAlign="Top" HorizontalAlign="Right" Width="100px" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="BatName" HeaderText="Batch Name" UniqueName="BatName"
                                                SortExpression="batch_name">
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" />
                                                <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="BatchDate" HeaderText="Date" UniqueName="BatchDate"
                                                SortExpression="batch_date">
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="120px" />
                                                <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" Width="120px" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="Status" HeaderText="Status" UniqueName="Status"
                                                SortExpression="chk_bat_status">
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="100px" />
                                                <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" Width="100px" />
                                            </telerik:GridBoundColumn>
                                        </Columns>
                                    </MasterTableView>
                                </telerik:RadGrid>
                            </td>
                        </tr>
                    </table>
                </ContentTemplate>
            </telerik:RadWindow>
            <asp:Button ID="btnDummyPrintchecks" runat="server" Style="display: none;" />
            <asp:Button ID="btnTrdxPrint" runat="server" Style="display: none;" />
            <asp:HiddenField ID="hfBatchID" runat="server" Value="0" />
            <asp:HiddenField ID="hfChkStatus" runat="server" Value="All" />
            <asp:HiddenField ID="hfChkStatusID" runat="server" Value="0" />
            <asp:HiddenField ID="hfChkRegID" runat="server" Value="" />
            <asp:HiddenField ID ="hfDefaultToTrdx" runat="server" />
            <asp:HiddenField ID="hfLogoPath" runat="server" />
        </div>
    </form>
</body>
</html>
