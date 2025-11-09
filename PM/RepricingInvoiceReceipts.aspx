<%@ Page Language="VB" AutoEventWireup="false" CodeFile="RepricingInvoiceReceipts.aspx.vb"
    Inherits="PM_RepricingInvoiceReceipts" %>

<%@ Register Src="~/Tools/ucHotKeys.ascx" TagName="ucHotKeys" TagPrefix="uc" %>
<%@ Register Src="~/Tools/ucClientAttachments.ascx" TagName="ucClientAttachments" TagPrefix="uc" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
    <style type="text/css">
        .RightAlign {
            text-align: right;
        }

        .LeftAlign {
            text-align: left;
        }
    </style>
</head>
<body>
    <form id="form1" runat="server">
        <telerik:RadScriptManager ID="rsmInvoiceReceipts" runat="server" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js"></asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js"></asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js"></asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpInvoiceReceipts" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="ramInvoiceReceipts" runat="server">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblInvReceipts">
                </telerik:AjaxSetting>
                <telerik:AjaxSetting AjaxControlID="tblAttachmtDetails">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblAttachmtDetails" LoadingPanelID="ralpInvoiceReceipts" />
                        <telerik:AjaxUpdatedControl ControlID="tblAttachmtDtl" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbInvoiceReceipts" runat="server">
            <script type="text/javascript">
                var ReceiptsBatchXML;
                var clearFilterVar = "NO";
                var populateRecFlag = "N";
                var alertFlag = "YES";
                var writeOffMemoIndex = "";

                function pageLoad() {
                    $(document).ready(function () { $("input").attr("autocomplete", "off"); });
                    if (document.getElementById("<%=hfView.ClientID  %>").value == "View") {
                        var rtsInvoiceReceiptBatch = $find("<%=rtsInvoiceReceiptBatch.ClientID  %>");
                        rtsInvoiceReceiptBatch.findTabByText("Query Receipt").set_selected("true");
                        rtsInvoiceReceiptBatch.findTabByText("Receipt Batches").set_visible(false);
                        rtsInvoiceReceiptBatch.findTabByText("Apply Receipt").set_visible(false);
                        rtsInvoiceReceiptBatch.findTabByText("Cancel Invoice").set_visible(false);
                    }

                    //To set the current server date as Default
                    wsBackStage.GetServerCurrentDate(function GetServerCurrentDateSuccess(retDate) {
                        $find("<%= rdpReceiptBatchDate.ClientID %>").set_selectedDate(retDate);
                    }, function GetServerCurrentDateFailure(retVal) {
                        alert(retVal.get_message());
                    });

                    //For Receipt Batches
                    var tabStrip = $find("<%= rtsInvoiceReceiptBatch.ClientID %>");
                    if (tabStrip != null) {
                        if (tabStrip.get_selectedTab().get_text() == "Receipt Batches") {
                            if (document.getElementById("<%= hfRecpBatchId.ClientID %>").value == "") {
                                document.getElementById("<%= ibAddInvoiceReceipts.ClientID %>").style.display = "none";
                                document.getElementById("<%= rbDelReceiptBatch.ClientID %>").style.display = "none";
                                document.getElementById("<%=  rbPrintReceiptBatch.ClientID %>").style.display = "none";

                                BindEmptyReceipts($find("<%= rgInvoiceReceipts.ClientID %>"));
                                rgInvoiceReceipts_OnGridCreated($find("<%= rgInvoiceReceipts.ClientID %>"), '');
                                $telerik.findElement($find("<%= rgInvoiceReceipts.ClientID %>").get_element(), "lnkRcptsClrFilter").style.display = "none";
                                $find("<%= rgInvoiceReceipts.ClientID %>").get_masterTableView().hideFilterItem();
                            }
                        }
                    }

                    // For Query receipt
                    var rgRepInvReceiptQuery = $find("<%= rgRepInvReceiptQuery.ClientID %>");
                    var rgRepAppiedInvQuery = $find("<%= rgRepAppiedInvQuery.ClientID %>");
                    rgRepInvReceiptQuery.get_masterTableView().hideFilterItem();
                    $telerik.findElement(rgRepInvReceiptQuery.get_element(), "lnkQueryReciptClearFilter").style.display = "none";
                    rgRepAppiedInvQuery.get_masterTableView().hideFilterItem();
                    $telerik.findElement(rgRepAppiedInvQuery.get_element(), "lnkRepAppClearFilter").style.display = "none";


                    // For Query Invoices
                    var rgQueryInvApplied = $find("<%= rgQueryInvApplied.ClientID %>");
                    rgQueryInvApplied.get_masterTableView().hideFilterItem();
                    $telerik.findElement(rgQueryInvApplied.get_element(), "lnkAppClearFilter").style.display = "none";

                    var rgQueryInvReceipts = $find("<%= rgQueryInvReceipts.ClientID %>");
                    rgQueryInvReceipts.get_masterTableView().hideFilterItem();
                    $telerik.findElement(rgQueryInvReceipts.get_element(), "lnkRecClearFilter").style.display = "none";

                    //For Cancel Invoice
                    var rgCancelInvoice = $find("<%= rgCancelInvoice.ClientID %>");
                    rgCancelInvoice.get_masterTableView().hideFilterItem();
                    $telerik.findElement(rgCancelInvoice.get_element(), "lnkCancelClearFilter").style.display = "none";

                    var rgCancelInvoiceReceipts = $find("<%= rgCancelInvoiceReceipts.ClientID %>");
                    rgCancelInvoiceReceipts.get_masterTableView().hideFilterItem();
                    $telerik.findElement(rgCancelInvoiceReceipts.get_element(), "lnkCancelRecClearFilter").style.display = "none";

                }

                // RedirectToWelcomeScreen
                function RedirectToWelcomeScreen() {
                    var url = location.href;
                    var urlparts = url.split("/");
                    var refloc = '';
                    if (urlparts[2].substr(9, 1) == ":") {
                        refloc = "/" + urlparts[3];
                    }
                    window.top.location.href = urlparts[0] + "/" + urlparts[2] + refloc + "/WelcomeScreen.aspx";
                }

                function rtsInvoiceReceiptBatch_OnClientTabSelected(sender, args) {
                    var SelTab = sender.get_selectedTab().get_value();

                    if (SelTab == "Receipt Batches") {
                        BindReceipts();
                    }

                    if (SelTab == "ApplyReceipt") {
                        if ($find("<%= rcbAppGroup.ClientID %>").get_value() == "") {
                            $find("<%= rcbAppGroup.ClientID %>").clearSelection();
                            $find("<%= rcbAppGroup.ClientID %>").get_items().clear();
                            $find("<%= rtbName.ClientID %>").set_value("");
                            $find("<%= rtbDocumentNum.ClientID %>").set_value("");
                            $find("<%= rtbRecpDate.ClientID %>").set_value("");
                            $find("<%= rtbdocumentType.ClientID %>").set_value("");
                            $find("<%= rtbAmount.ClientID %>").set_value("");
                            $find("<%= rtbOpenAmount.ClientID %>").set_value("");
                            $find("<%= rtbAppliedAmount.ClientID %>").set_value("");
                            $find("<%= rgApply.ClientID %>").get_element().style.display = "none";
                        }
                        else {
                            if ($find("<%= rcbAppGroup.ClientID %>").get_value() != "" && document.getElementById("<%= hfReprRepId.ClientID %>").value != "0") {
                                $find("<%= rgApply.ClientID %>").get_element().style.display = "";
                            }
                        }
                    }
                    else if (SelTab == "Query Invoice") {
                        if ($find("<%= rcbActGrp.ClientID %>").get_value() == "") {
                            BindEmptyrgQueryInvApplied();
                        }
                        else {
                            BindrgQueryInvApplied();
                        }
                    }

                    else if (SelTab == "Query Receipt") {
                        if ($find("<%= rcbActiveGrp.ClientID %>").get_value() == "") {
                            BindEmptyrgRepInvReceiptQuery();
                        }
                        else {
                            BindrgRepInvReceiptQuery();
                        }
                    }
                    else if (SelTab == "Cancel Invoice") {
                        if ($find("<%= rcbCancelInvoiceGrp.ClientID %>").get_value() == "") {
                            BindEmptyrgCancelInvoice();
                        }
                        else {
                            BindrgCancelInvoice();
                        }
                    }
                }


                function rtsInvoiceReceiptBatch_OnClientTabSelecting(sender, args) {

                    var SelTab = sender.get_selectedTab().get_value();

                    if (SelTab == "ApplyReceipt") {
                        var masterTableView = $find("<%= rgApply.ClientID %>").get_masterTableView();
                        if ($find("<%= rlbInvoice.ClientID %>").get_items().get_count() != 0) {
                            alert("Please save or cancel changes.")
                            args.set_cancel(true);
                            return false;
                        }
                        var itemCount = masterTableView.get_dataItems().length;
                        for (itemIndex = 0; itemIndex < itemCount; itemIndex++) {
                            var rntbAppAmtCtrl = masterTableView.get_dataItems()[itemIndex].findControl("rntbAppAmt");
                            var rntbwriteoffAmtCtrl = masterTableView.get_dataItems()[itemIndex].findControl("rntbwriteoffAmt");
                            if ((rntbAppAmtCtrl.get_element().style.backgroundColor == "rgb(255, 106, 106)") || (rntbwriteoffAmtCtrl.get_element().style.backgroundColor == "rgb(255, 106, 106)")) {
                                alert("Please save or cancel changes.")
                                args.set_cancel(true);
                                return false;
                            }
                        }
                    }
                    if (SelTab == "Receipt Batches") {
                        if ($find("<%= rgInvoiceReceipts.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgInvoiceReceipts.ClientID %>").get_masterTableView())) {
                            alert("Please save or cancel changes.")
                            args.set_cancel(true);
                            return false;
                        }
                    }
                }


                // RestrictEnterKey
                function RestrictEnterKey(sender, args) {
                    if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13) || (args.get_keyCode() == 8)) {
                        args.set_cancel(true);
                    }
                }

                // PreventBackSpaceTemp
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

                // OnClientKeyPressing
                function OnClientKeyPressing(sender, args) {
                    if (args.get_domEvent().keyCode == "38" || args.get_domEvent().keyCode == "40") {
                        sender.showDropDown();
                    }
                    if (sender.get_highlightedItem() != null) {
                        if (args.get_domEvent().keyCode == "9" || args.get_domEvent().keyCode == "13") {
                            sender.get_highlightedItem().select();
                        }
                    }
                }
                // Receipt Batch - Search
                function ibSearchReceipts_OnClientClick(sender) { 
                    var rgInvoiceReceipts = $find("<%= rgInvoiceReceipts.ClientID %>");
                    if (rgInvoiceReceipts.get_masterTableView().get_dataItems().length != 0) {
                        if ($find("rgInvoiceReceipts").get_batchEditingManager().get_currentlyEditedRow() != null) {
                            alert("Please save or cancel changes.");
                            return false;
                        }
                        if (rgInvoiceReceipts.get_batchEditingManager().hasChanges(rgInvoiceReceipts.get_masterTableView()) || (rgInvoiceReceipts.get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0)) {
                            alert("Please save or cancel changes.")
                            return false;
                        }
                    }
                    $find("<%= rtbRwRecDescription.ClientID %>").set_value("");
                    $find("<%= rdpRwRecpDate.ClientID %>").set_selectedDate("");
                    $find("<%= rwReceipts.ClientID %>").show();
                    BindBatch();
                    return false;
                }

                // Receipt Batch - Empty Grid
                function BindEmptyReceiptsBatch() {
                    var masterTableView = $find("<%= rgReceiptBatch.ClientID%>").get_masterTableView();
                    masterTableView.clearSelectedItems();
                    masterTableView.set_virtualItemCount(0);
                    masterTableView.set_dataSource(new Array());
                    masterTableView.dataBind();
                    rgReceiptBatch_OnGridCreated($find("<%= rgReceiptBatch.ClientID%>"), '');
                    $find("<%= rwReceipts.ClientID %>").set_height(document.getElementById("<%= tblReceipts.ClientID %>").clientHeight + 70);
                    return false;
                }

                // Receipt Batch - Grid Created
                function rgReceiptBatch_OnGridCreated(sender, args) {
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
                    var scrollArea = $find("<%= rgReceiptBatch.ClientID %>").GridDataDiv;
                    var provdecidedHt = browserWinHeight * 0.4;

                    if (scrollArea != null) {
                        var dataHeight = $find("<%= rgReceiptBatch.ClientID %>").get_masterTableView().get_element().clientHeight;
                        if (provdecidedHt > dataHeight) {
                            scrollArea.style.height = dataHeight + "px";
                        }

                        else {
                            scrollArea.style.height = provdecidedHt + "px";
                        }
                    }
                }


                // Receipt Batch - OnCommand
                function rgReceiptBatch_OnCommand(sender, args) {
                    args.set_cancel(true);
                    if ((args.get_commandName() == "Page" || args.get_commandName() == "PageSize")) {
                        BindBatch();
                    }
                    return false;
                }

                // Receipt Batch - Find
                function rbBatchFind_OnClientClicked() {
                    BindBatch();
                }

                // Bind Receipt Batch 
                function BindBatch() {
                    var bchDate = $find("<%= rdpRwRecpDate.ClientID %>").get_selectedDate();
                    $find("<%= ralpInvoiceReceipts.ClientID %>").show("<%= rgReceiptBatch.ClientID %>");
                    var filterCond = "";
                    var masterTableView = $find("<%= rgReceiptBatch.ClientID %>").get_masterTableView();
                    if ($find("<%= rtbRwRecDescription.ClientID %>").get_value() != "") {
                        if (filterCond == "")
                            filterCond = filterCond + " description like '" + $find("<%= rtbRwRecDescription.ClientID %>").get_value() + "%'";
                        else
                            filterCond = filterCond + " AND description like '" + $find("<%= rtbRwRecDescription.ClientID %>").get_value() + "%'";
                    }
                    if ($find("<%= rdpRwRecpDate.ClientID %>").get_selectedDate() != null) {
                        if (filterCond == "")
                            filterCond = filterCond + " batch_date = '" + $find("<%= rdpRwRecpDate.ClientID %>").get_selectedDate().format("dd-MMM-yy") + "'";
                        else
                            filterCond = filterCond + " AND batch_date = '" + $find("<%= rdpRwRecpDate.ClientID %>").get_selectedDate().format("dd-MMM-yy") + "'";
                    }
                    PageMethods.GetFindReceiptBatches(masterTableView.get_sortExpressions().toString(), filterCond, masterTableView.get_currentPageIndex(), masterTableView.get_pageSize(), GetReceiptBatchesSuccess, GetReceiptBatchesFailure);
                }

                // Receipt Batch Success Event
                function GetReceiptBatchesSuccess(ReceiptBatchList) {
                    var rgReceiptBatch = $find("<%= rgReceiptBatch.ClientID %>").get_masterTableView();
                    if (ReceiptBatchList.length > 0) {
                        if (ReceiptBatchList[0].ErrMsg == "SUCCESS") {
                            rgReceiptBatch.set_virtualItemCount(ReceiptBatchList[0].RowCount);
                            rgReceiptBatch.set_dataSource(ReceiptBatchList);
                            rgReceiptBatch.dataBind();
                            $find("<%= rgReceiptBatch.ClientID %>").clearSelectedItems();

                        }
                        else {
                            alert(ReceiptBatchList[0].ErrMsg);
                        }
                    }
                    else {

                        BindEmptyReceiptsBatch();
                    }
                    rgReceiptBatch_OnGridCreated($find("<%= rgReceiptBatch.ClientID %>"), '');
                    $find("<%= ralpInvoiceReceipts.ClientID %>").hide("<%= rgReceiptBatch.ClientID %>");
                    $find("<%= rwReceipts.ClientID %>").set_height(document.getElementById("<%= tblReceipts.ClientID %>").clientHeight + 50);
                    $find("<%= rdpRwRecpDate.ClientID %>").get_dateInput().focus();
                }

                // Receipt Batch Failure Event
                function GetReceiptBatchesFailure(result) {

                    $find("<%= ralpInvoiceReceipts.ClientID %>").hide("<%= rgReceiptBatch.ClientID %>");
                    alert(result.get_message());
                }

                // Receipt Batch - Row Selected
                function rgReceiptBatch_OnRowSelected(sender, args) {
                    document.getElementById("<%= hfRecpBatchId.ClientID %>").value = args.get_tableView().get_dataItems()[args.get_itemIndexHierarchical()].get_cell("repr_recp_bch_id").innerHTML.trim();
                    $find("<%= rwReceipts.ClientID %>").close();
                    document.getElementById("<%= ibAddInvoiceReceipts.ClientID %>").style.display = "";
                    document.getElementById("<%= rbDelReceiptBatch.ClientID %>").style.display = "";
                    document.getElementById("<%= rbPrintReceiptBatch.ClientID %>").style.display = "";
                    document.getElementById("<%= ibSaveReceiptBatch.ClientId %>").title = "Update";
                    BindReceiptBatch();
                }

                // Receipt Batch - Add
                function ibAddInvoiceReceipts_OnClientClick(sender) {
                    var rgInvoiceReceipts = $find("<%= rgInvoiceReceipts.ClientID %>");
                    if (rgInvoiceReceipts.get_masterTableView().get_dataItems().length != 0) {
                        if (rgInvoiceReceipts.get_batchEditingManager().hasChanges(rgInvoiceReceipts.get_masterTableView()) || (rgInvoiceReceipts.get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0)) {
                            alert("Please save or cancel changes.")
                            return false;
                        }
                    }
                    document.getElementById("<%= ibAddInvoiceReceipts.ClientID %>").style.display = "none";
                    document.getElementById("<%= rbDelReceiptBatch.ClientID %>").style.display = "none";
                    document.getElementById("<%= rbPrintReceiptBatch.ClientID %>").style.display = "none";
                    document.getElementById("<%= ibSaveReceiptBatch.ClientId %>").title = "Save"
                    defaultReceiptBatch();
                    return false;
                }
                // Function- defaultReceiptBatch
                function defaultReceiptBatch() {
                    $find("<%= ralpInvoiceReceipts.ClientID %>").show("<%= tblInvReceipts.ClientID %>");
                    $find("<%= rtbReceiptBatchDescription.ClientID %>").set_value("");
                    $find("<%= rtbReceiptBatchDescription.ClientID %>").focus();
                    document.getElementById("<%= hfRecpBatchId.ClientID %>").value = "";
                    wsBackStage.GetServerCurrentDate(function GetServerCurrentDateSuccess(retDate) {
                        $find("<%= rdpReceiptBatchDate.ClientID %>").set_selectedDate(retDate);
                    }, function GetServerCurrentDateFailure(retVal) {
                        alert(retVal.get_message());
                    });
                    BindEmptyReceipts();
                    $find("<%= ralpInvoiceReceipts.ClientID %>").hide("<%= tblInvReceipts.ClientID %>");
                }

                // Receipt Batch - Insert/Update
                function ibSaveReceiptBatch_OnClientClick(sender, args) {
                    var mode;
                    var rgInvoiceReceipts = $find("<%= rgInvoiceReceipts.ClientID %>");
                    if (!Page_ClientValidate("vgInvoiceReceiptBatch")) {
                        Page_BlockSubmit = false;
                        return false;
                    }
                    else {
                        if (document.getElementById("<%= hfRecpBatchId.ClientID %>").value == "") {
                            if (rgInvoiceReceipts.get_masterTableView().get_dataItems().length != 0) {
                                if (rgInvoiceReceipts.get_batchEditingManager().hasChanges(rgInvoiceReceipts.get_masterTableView()) || (rgInvoiceReceipts.get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0)) {
                                    alert("Please save or cancel changes.")
                                    return false;
                                }
                            }
                            mode = "INSERT";
                            $find("<%= ralpInvoiceReceipts.ClientID %>").show("<%= tblInvReceipts.ClientID %>");
                            PageMethods.Ins_Upd_Del_ReceiptsBatch(mode, document.getElementById("<%= hfRecpBatchId.ClientID %>").value, $find("<%= rdpReceiptBatchDate.ClientID%>").get_selectedDate().format("MM-dd-yyyy"), $find("<%= rtbReceiptBatchDescription.ClientID %>").get_value().toUpperCase(), Ins_Upd_Del_ReceiptsBatchSuccess, Ins_Upd_Del_ReceiptsBatchFailure)
                        }
                        else {
                            if (rgInvoiceReceipts.get_masterTableView().get_dataItems().length != 0) {
                                if (rgInvoiceReceipts.get_batchEditingManager().hasChanges(rgInvoiceReceipts.get_masterTableView()) || (rgInvoiceReceipts.get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0)) {
                                    alert("Please save or cancel changes.")
                                    return false;
                                }
                            }
                            mode = "UPDATE";
                            $find("<%= ralpInvoiceReceipts.ClientID %>").show("<%= tblInvReceipts.ClientID %>");
                            PageMethods.Ins_Upd_Del_ReceiptsBatch(mode, document.getElementById("<%= hfRecpBatchId.ClientID %>").value, $find("<%= rdpReceiptBatchDate.ClientID%>").get_selectedDate().format("MM-dd-yyyy"), $find("<%= rtbReceiptBatchDescription.ClientID %>").get_value().toUpperCase(), Ins_Upd_Del_ReceiptsBatchSuccess, Ins_Upd_Del_ReceiptsBatchFailure)
                        }
                    }

                    return false;
                }

                //Repricinginvoice - Attachment

                function imgbtnReprAttachment_OnclientClick(sender) {
                    var ReprRecp = sender.getAttribute("repr_recp_id");
                    var tabStrip = $find("<%= rtsInvoiceReceiptBatch.ClientID %>");
                    var rgAttachment = $find("<%= ucClientAttachments.ClientID %>_rwAttachment_C_rgAttachment");

                    if (tabStrip.get_selectedTab().get_text() == "Receipt Batches") {
                        var rgInvoiceReceipts = $find("rgInvoiceReceipts").get_masterTableView();
                        var rowindex = sender.parentNode.parentNode.rowIndex;

                        if (rgInvoiceReceipts.get_selectedItems()[0].get_itemIndex() != rowindex - 1) {
                            if (rgInvoiceReceipts.get_dataItems().length > 0) {
                                rgInvoiceReceipts.clearSelectedItems();
                                rgInvoiceReceipts.selectItem(rowindex - 1);
                            }
                        }
                        
                        var doc_num = $find("rgInvoiceReceipts").get_selectedItems()[0].getDataKeyValue("document_num");
                        document.getElementById("<%=ucClientAttachments.ClientID %>" + "_rwAttachment_C_hfAttWndTitle").value = "Attachments for Repricing Invoice Reciepts - " + doc_num;
                        $telerik.findElement(rgAttachment.get_element(), "AddNewRecordButton").style.display = "";
                        $telerik.findElement(rgAttachment.get_element(), "InitInsertButton").style.display = "";
                        document.getElementById("ucClientAttachments_rwAttachment_C_hfShowAccumulator").value = "";
                    }

                    else if (tabStrip.get_selectedTab().get_text() == "Query Receipt") {
                        var rgRepInvReceiptQuery = $find("rgRepInvReceiptQuery").get_masterTableView();
                        var rowindex = sender.parentNode.parentNode.rowIndex;

                        if (rgRepInvReceiptQuery.get_selectedItems()[0].get_itemIndex() != rowindex - 1) {
                            if (rgRepInvReceiptQuery.get_dataItems().length > 0) {
                                rgRepInvReceiptQuery.clearSelectedItems();
                                rgRepInvReceiptQuery.selectItem(rowindex - 1);
                            }
                        }

                        var recp_doc_num = $find("rgRepInvReceiptQuery").get_selectedItems()[0].getDataKeyValue("document_num");
                        document.getElementById("<%=ucClientAttachments.ClientID %>" + "_rwAttachment_C_hfAttWndTitle").value = "Attachments for Repricing Invoice Reciepts - " + recp_doc_num;                        
                        $telerik.findElement(rgAttachment.get_element(), "AddNewRecordButton").style.display = "none";
                        $telerik.findElement(rgAttachment.get_element(), "InitInsertButton").style.display = "none";
                        document.getElementById("<%= ucClientAttachments.ClientID %>_rwAttachment_C_hfShowAccumulator").value = "SHOW_ACCUM";
                    }

                    else if (tabStrip.get_selectedTab().get_text() == "Query Invoice") {
                        var rgQueryInvReceipts = $find("rgQueryInvReceipts").get_masterTableView();
                        var rowindex = sender.parentNode.parentNode.rowIndex;

                        if (rgQueryInvReceipts.get_selectedItems()[0].get_itemIndex() != rowindex - 1) {
                            if (rgQueryInvReceipts.get_dataItems().length > 0) {
                                rgQueryInvReceipts.clearSelectedItems();
                                rgQueryInvReceipts.selectItem(rowindex - 1);
                            }
                        }
                        
                        var inv_doc_num = $find("rgQueryInvReceipts").get_selectedItems()[0].getDataKeyValue("document_num");
                        document.getElementById("<%=ucClientAttachments.ClientID %>" + "_rwAttachment_C_hfAttWndTitle").value = "Attachments for Repricing Invoice Reciepts - " + inv_doc_num;                        
                        $telerik.findElement(rgAttachment.get_element(), "AddNewRecordButton").style.display = "none";
                        $telerik.findElement(rgAttachment.get_element(), "InitInsertButton").style.display = "none";
                        document.getElementById("<%= ucClientAttachments.ClientID %>_rwAttachment_C_hfShowAccumulator").value = "SHOW_ACCUM";
                    }

                    else if (tabStrip.get_selectedTab().get_text() == "Cancel Invoice") {
                        var rgCancelInvoiceReceipts = $find("rgCancelInvoiceReceipts").get_masterTableView();
                        var rowindex = sender.parentNode.parentNode.rowIndex;

                        if (rgCancelInvoiceReceipts.get_selectedItems()[0].get_itemIndex() != rowindex - 1) {
                            if (rgCancelInvoiceReceipts.get_dataItems().length > 0) {
                                rgCancelInvoiceReceipts.clearSelectedItems();
                                rgCancelInvoiceReceipts.selectItem(rowindex - 1);
                            }
                        }
                        
                        var cnl_doc_num = $find("rgCancelInvoiceReceipts").get_selectedItems()[0].getDataKeyValue("document_num");
                        document.getElementById("<%=ucClientAttachments.ClientID %>" + "_rwAttachment_C_hfAttWndTitle").value = "Attachments for Repricing Invoice Reciepts - " + cnl_doc_num;                        
                        $telerik.findElement(rgAttachment.get_element(), "AddNewRecordButton").style.display = "none";
                        $telerik.findElement(rgAttachment.get_element(), "InitInsertButton").style.display = "none";
                        document.getElementById("<%= ucClientAttachments.ClientID %>_rwAttachment_C_hfShowAccumulator").value = "SHOW_ACCUM";
                    }


                    document.getElementById("<%=ucClientAttachments.ClientID %>" + "_hfCurrentContextAttchmtId").value = "REPR_RECP_ID";
                    document.getElementById("<%=ucClientAttachments.ClientID %>" + "_hfPmReprRecpId").value = ReprRecp;
                    document.getElementById("<%=ucClientAttachments.ClientID %>" + "_hfShowHierarchy").value = "N";

                    $find("<%=ucClientAttachments.ClientID %>_rwAttachment").show();
                    GetBindAttachments();
                    return false;
                }

                // Receipt Batch - Success Event
                function Ins_Upd_Del_ReceiptsBatchSuccess(result) {
                    if (result.split("|")[0] == "SUCCESS") {
                        if (result.split("|")[2] == "INSERT" || result.split("|")[2] == "UPDATE") {
                            document.getElementById("<%= hfRecpBatchId.ClientID %>").value = result.split("|")[1];
                            document.getElementById("<%= ibAddInvoiceReceipts.ClientID %>").style.display = "";
                            document.getElementById("<%= rbDelReceiptBatch.ClientID %>").style.display = "";
                            document.getElementById("<%= rbPrintReceiptBatch.ClientID %>").style.display = "";
                            document.getElementById("<%= ibSaveReceiptBatch.ClientId %>").title = "Update";
                        }
                        else {
                            document.getElementById("<%= hfRecpBatchId.ClientID %>").value = "";
                            defaultReceiptBatch();
                            document.getElementById("<%= ibAddInvoiceReceipts.ClientID %>").style.display = "none";
                            document.getElementById("<%= rbDelReceiptBatch.ClientID %>").style.display = "none";
                            document.getElementById("<%= rbPrintReceiptBatch.ClientID %>").style.display = "none";
                            $find("<%= rtbReceiptBatchDescription.ClientID %>").set_value("");
                        }
                    }
                    else {
                        alert(result.split("|")[1]);
                    }
                    BindReceipts();
                    $find("<%= ralpInvoiceReceipts.ClientID %>").hide("<%= tblInvReceipts.ClientID %>");
                    return false;
                }

                // Receipt Batch - Failure Event
                function Ins_Upd_Del_ReceiptsBatchFailure(result) {
                    $find("<%= ralpInvoiceReceipts.ClientID %>").hide("<%= tblInvReceipts.ClientID %>");
                    alert(result.get_message());
                    return false;
                }

                // Receipt Batch - Cancel
                function ibCancelReceiptBatch_OnClientClick(sender, args) {
                    var rgInvoiceReceipts = $find("<%= rgInvoiceReceipts.ClientID %>");
                    if (rgInvoiceReceipts.get_masterTableView().get_dataItems().length != 0) {
                        if (rgInvoiceReceipts.get_batchEditingManager().hasChanges(rgInvoiceReceipts.get_masterTableView()) || (rgInvoiceReceipts.get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0)) {
                            alert("Please save or cancel changes.")
                            return false;
                        }
                    }
                    if (document.getElementById("<%= hfRecpBatchId.ClientID %>").value == "") {
                        defaultReceiptBatch();
                    }
                    else {
                        ClearBatchEditingChanges($find("<%= rgInvoiceReceipts.ClientID %>"));
                        BindReceiptBatch();
                    }
                    return false;
                }

                // Delete Batch
                function rbDelReceiptBatch_OnClientClicking() {
                    if ($find("<%= rgInvoiceReceipts.ClientID %>").get_masterTableView().get_dataItems().length != 0) {
                    if (($find("<%= rgInvoiceReceipts.ClientID%>").get_batchEditingManager().hasChanges($find("<%= rgInvoiceReceipts.ClientID%>").get_masterTableView()) == true) || ($find("<%= rgInvoiceReceipts.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0)) {
                            alert("Please save or cancel changes.");
                            return false;
                        }
                    }
                    var batchID = document.getElementById("<%= hfRecpBatchId.ClientID %>").value;
                    var delConfirm = confirm("Are you sure you want to delete this Batch?");
                    if (batchID != "" && delConfirm) {
                        $find("<%= ralpInvoiceReceipts.ClientID %>").hide("<%= tblInvReceipts.ClientID %>");
                        PageMethods.Ins_Upd_Del_ReceiptsBatch("DELETE", batchID, "", "", Ins_Upd_Del_ReceiptsBatchSuccess, Ins_Upd_Del_ReceiptsBatchFailure);
                    }
                    return false;
                }
                // Print Batch
                function rbPrintReceiptBatch_OnClientClicking(sender) {
                    if ($find("<%= rgInvoiceReceipts.ClientID %>").get_masterTableView().get_dataItems().length != 0) {
                        if ($find("<%= rgInvoiceReceipts.ClientID %>").get_batchEditingManager().get_currentlyEditedRow() != null) {
                        alert("Please save or cancel changes.");
                                return false;
                            }
                        if (($find("<%= rgInvoiceReceipts.ClientID%>").get_batchEditingManager().hasChanges($find("<%= rgInvoiceReceipts.ClientID%>").get_masterTableView()) == true) || ($find("<%= rgInvoiceReceipts.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0)) {
                        alert("Please save or cancel changes.");
                                return false;
                            }    
                    }
                    $find("<%= ralpInvoiceReceipts.ClientID %>").show("<%= tblInvReceipts.ClientID %>");
                    var Param = "+P_REPR_RECP_BCH_ID=" + document.getElementById("<%= hfRecpBatchId.ClientID %>").value;
                    var destFileName = "RepricingReceiptsList";
                    var destFileFormat = "pdf";
                    PageMethods.RunRepricingReport(Param, destFileFormat, destFileName, RunReprReportSuccess, RunReprReportFailure);
                }
                function RunReprReportSuccess(retVal) {
                    if (retVal.split("|")[0] == "SUCCESS") {
                        document.getElementById("<%= hfParam.ClientID %>").value = retVal.split("|")[1];
                        $find("<%=rbFile.ClientID %>").click();
                    }
                    else {
                        alert(retVal.split("|")[1]);
                        return false;
                    }
                    $find("<%= ralpInvoiceReceipts.ClientID %>").hide("<%= tblInvReceipts.ClientID %>");
                }
                function RunReprReportFailure(retVal) {
                    $find("<%= ralpInvoiceReceipts.ClientID %>").hide("<%= tblInvReceipts.ClientID %>");
                    alert(retVal.get_message());
                }

                function ClearBatchEditingChanges(sender) {
                    $find("<%= rlbReceipts.ClientID %>").get_items().clear();
                    sender.get_batchEditingManager()._changes = {};
                    $('#' + sender.get_id() + ' td.rgBatchChanged').removeClass('rgBatchChanged')
                    sender.repaint();
                    return false;
                }
                // BindReceiptBatch
                function BindReceiptBatch() {
                    if (document.getElementById("<%= hfRecpBatchId.ClientID %>").value != "") {
                        $find("<%= ralpInvoiceReceipts.ClientID%>").show("<%=tblInvReceipts.ClientID%>");
                        PageMethods.GetReceiptBatches(document.getElementById("<%=hfRecpBatchId.ClientID %>").value, BindBatchReceiptsSuccess, BindBatchReceiptsFailure);
                    }
                    return false;
                }
                // BindBatchReceipts - Success
                function BindBatchReceiptsSuccess(retList) {
                    if (retList.split("|")[0] == "SUCCESS") {
                        $find("<%= rdpReceiptBatchDate.ClientID %>").set_selectedDate(new Date(retList.split("|")[1]));
                        $find("<%= rtbReceiptBatchDescription.ClientID %>").set_value(retList.split("|")[2]);
                        BindReceipts();
                    }
                    else {
                        alert(retList.split("|")[1]);
                    }
                    $find("<%= ralpInvoiceReceipts.ClientID%>").hide("<%=tblInvReceipts.ClientID%>");
                    return false;
                }
                // BindBatchReceipts - Failure
                function BindBatchReceiptsFailure(result) {
                    $find("<%=ralpInvoiceReceipts.ClientID%>").hide("<%=tblInvReceipts.ClientID%>");
                    alert(result.get_message());
                    return false;
                }
                // Receipts Grid Created

                function rgInvoiceReceipts_OnGridCreated(sender, args) {
                    var browserWinHeight;
                    if (typeof (window.innerWidth) == 'number') {
                        //Non-IE                  
                        browserWinHeight = window.innerHeight;
                        browserWinWidth = window.innerWidth;
                    } else if (document.documentElement && (document.documentElement.clientWidth || document.documentElement.clientHeight)) {
                        //IE 6+ in 'standards compliant mode'                   
                        browserWinHeight = document.documentElement.clientHeight;
                        browserWinWidth = document.documentElement.clientHeight;
                    } else if (document.body && (document.body.clientWidth || document.body.clientHeight)) {
                        //IE 4 compatible                  
                        browserWinHeight = document.body.clientHeight;
                        browserWinWidth = document.body.clientHeight;
                    }
                    if ($find("<%=rgInvoiceReceipts.ClientID %>") != null) {
                        var rgInvoiceReceipts = $find("<%= rgInvoiceReceipts.ClientID %>");
                        var scrollArea = rgInvoiceReceipts.GridDataDiv;
                        var provdecidedHt = browserWinHeight - 240;

                        if (scrollArea != null) {
                            var dataHeight = rgInvoiceReceipts.get_masterTableView().get_element().clientHeight;
                            if (provdecidedHt > dataHeight) {
                                scrollArea.style.height = dataHeight + 17 + "px"; rgInvoiceReceipts_OnBatchEditClosed
                                rgInvoiceReceipts.GridHeaderDiv.style.marginRight = "0px";
                                rgInvoiceReceipts.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                            }
                            else {
                                scrollArea.style.height = provdecidedHt + "px";
                                rgInvoiceReceipts.GridHeaderDiv.style.marginRight = "17px";
                                rgInvoiceReceipts.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                            }
                        }
                    }
                }


                // Receipts - Empty Grid
                function BindEmptyReceipts() {
                    var masterTableView = $find("<%= rgInvoiceReceipts.ClientID%>").get_masterTableView();
                    DeleteNegativeIndexItem($find("<%=rgInvoiceReceipts.ClientID%>"));
                    masterTableView.clearSelectedItems();
                    masterTableView.set_virtualItemCount(0);
                    masterTableView.set_dataSource(new Array());
                    masterTableView.dataBind();
                    rgInvoiceReceipts_OnGridCreated($find("<%= rgInvoiceReceipts.ClientID%>"), '');
                }

                // Receipts - OnCommand
                function rgInvoiceReceipts_OnCommand(sender, args) {
                    args.set_cancel(true);
                    if (clearFilterVar == "NO") {
                        if (args.get_commandName() == "Sort") {
                            if ($find("<%= rgInvoiceReceipts.ClientID%>").get_masterTableView().get_dataItems().length != 0) {
                                if (($find("<%= rgInvoiceReceipts.ClientID%>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) || ($find("<%=rgInvoiceReceipts.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgInvoiceReceipts.ClientID %>").get_masterTableView())) == true) {
                                    alert("Please save or cancel changes.");
                                    return false;
                                }
                            }
                            BindReceipts();
                            return false;
                        }
                    }
                }

                // Fucntion - DeleteNegativeIndexItem
                function DeleteNegativeIndexItem(sender) {
                    var masterTableView = sender.get_masterTableView();
                    var itemCount = masterTableView.get_dataItems().length;
                    if (itemCount > 0) {
                        for (var itemIndex = 0; itemIndex < itemCount; itemIndex++) {
                            if (masterTableView.get_dataItems()[0].get_itemIndexHierarchical() < 0) {
                                sender.get_batchEditingManager().deleteRecord(masterTableView, masterTableView.get_dataItems()[0].get_element());
                            }
                            else
                                break;
                        }
                    }
                }

                // Bind Receipts
                function BindReceipts() {
                    if (document.getElementById("<%= hfRecpBatchId.ClientID %>").value != "") {
                        var masterTableView = $find("rgInvoiceReceipts").get_masterTableView();
                        $find("<%= ralpInvoiceReceipts.ClientID %>").show("<%= tblInvReceipts.ClientID %>");
                        var rgInvoiceReceipts = $find("<%= rgInvoiceReceipts.ClientID %>").get_masterTableView();
                        PageMethods.GetReceipts(document.getElementById("<%= hfRecpBatchId.ClientID %>").value, masterTableView.get_sortExpressions().toString(),
                            masterTableView.get_filterExpressions().toList(), BindReceiptSuccess, BindReceiptFailure);
                    }
                    else {
                        BindEmptyReceipts();
                    }
                    return false;
                }
                // Receipts Success Event
                function BindReceiptSuccess(BatchReceipt) {
                    var rgInvoiceReceipts = $find("<%= rgInvoiceReceipts.ClientID%>").get_masterTableView();
                    ClearBatchEditingChanges($find("<%= rgInvoiceReceipts.ClientID%>"));
                    DeleteNegativeIndexItem($find("<%= rgInvoiceReceipts.ClientID%>"));
                    if (BatchReceipt.length > 0) {
                        if (BatchReceipt[0].ErrMsg == "SUCCESS") {
                            rgInvoiceReceipts.set_virtualItemCount(BatchReceipt[0].RowCount);
                            rgInvoiceReceipts.set_dataSource(BatchReceipt);
                            rgInvoiceReceipts.clearSelectedItems();
                            rgInvoiceReceipts.dataBind();
                            rgInvoiceReceipts_OnGridCreated($find("<%= rgInvoiceReceipts.ClientID%>"), '');
                            if (rgInvoiceReceipts.get_selectedItems().length == 0)
                                rgInvoiceReceipts.selectItem(rgInvoiceReceipts.get_dataItems()[0].get_element());
                        }
                        else {
                            alert(BatchReceipt[0].ErrMsg);
                        }
                    }
                    else {
                        BindEmptyReceipts();
                    }

                    $find("<%= ralpInvoiceReceipts.ClientID %>").hide("<%= tblInvReceipts.ClientID %>");
                    return false;
                }

                // Receipts Failure Event
                function BindReceiptFailure() {
                    $find("<%= ralpInvoiceReceipts.ClientID %>").hide("<%= tblInvReceipts.ClientID %>");
                    alert(Result.get_messgae());
                    return false;
                }

                // Receipts ClearFilter
                function lnkRcptsClrFilter_OnClientClick(sender) {
                    if ($find("<%= rgInvoiceReceipts.ClientID%>").get_masterTableView().get_dataItems().length != 0) {
                        if (($find("<%=rgInvoiceReceipts.ClientID%>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) || ($find("<%= rgInvoiceReceipts.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgInvoiceReceipts.ClientID %>").get_masterTableView())) == true) {
                            alert("Please save or cancel changes.");
                            return false;
                        }
                    }
                    clearReceipts();
                    return false;
                }

                // Function - ClearFilter
                function clearReceipts() {
                    var rgInvoiceReceipts = $find("<%= rgInvoiceReceipts.ClientID%>");
                    var FilterRow = $telerik.$(rgInvoiceReceipts.get_element()).find(".rgFilterRow");
                    $telerik.findElement(FilterRow[0], "grp_num").value = "";
                    $telerik.findElement(FilterRow[0], "grp_id").value = "";
                    $telerik.findElement(FilterRow[0], "name").value = "";
                    $telerik.findElement(FilterRow[0], "document_num").value = "";
                    $telerik.findElement(FilterRow[0], "amount").value = "";
                    $telerik.findElement(FilterRow[0], "memo").value = "";
                    var rcbPaymentType = $telerik.findControl(FilterRow[0], "rcbPaymentType");
                    if (rcbPaymentType.get_value() != "All")
                        rcbPaymentType.findItemByText("All").select();
                    rgInvoiceReceipts.get_masterTableView().get_filterExpressions().clear();

                    BindReceipts();
                }

                // Receipts - ShowFilter
                function lnkRcptsShowFilter_OnClientClick(sender) {
                    if ($find("<%= rgInvoiceReceipts.ClientID%>").get_masterTableView().get_dataItems().length != 0) {
                        if (($find("<%= rgInvoiceReceipts.ClientID%>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) || ($find("<%=rgInvoiceReceipts.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgInvoiceReceipts.ClientID %>").get_masterTableView())) == true) {
                            alert("Please save or cancel changes.");
                            return false;
                        }
                    }
                    if (sender.innerHTML == "Show Filter") {
                        $find("<%= rgInvoiceReceipts.ClientID%>").get_masterTableView().showFilterItem();
                        sender.innerHTML = "Hide Filter";
                        $telerik.findElement($find("<%= rgInvoiceReceipts.ClientID%>").get_element(), "lnkRcptsClrFilter").style.display = "";
                        rgInvoiceReceipts_OnGridCreated($find("<%= rgInvoiceReceipts.ClientID%>"), '');
                    }
                    else {
                        $find("<%= rgInvoiceReceipts.ClientID%>").get_masterTableView().hideFilterItem();
                        sender.innerHTML = "Show Filter";
                        $telerik.findElement($find("<%= rgInvoiceReceipts.ClientID%>").get_element(), "lnkRcptsClrFilter").style.display = "none";
                        clearReceipts();
                    }
                    return false;
                }

                // Receipts - Refresh
                function imgRcptsRefresh_OnClientClick(sender) {
                    if ($find("<%= rgInvoiceReceipts.ClientID%>").get_masterTableView().get_dataItems().length != 0) {
                        if (($find("<%= rgInvoiceReceipts.ClientID%>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) || ($find("<%= rgInvoiceReceipts.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgInvoiceReceipts.ClientID %>").get_masterTableView())) == true) {
                            alert("Please save or cancel changes.");
                            return false;
                        }
                    }
                    BindReceipts();
                    return false;
                }

                // Add New Receipts
                function ibAddNewReceipts_OnClientClick(sender) {
                    if (document.getElementById("<%= hfRecpBatchId.ClientID %>").value == "") {
                        alert("Please Select/Create a Batch");
                    }
                    else {
                        $find("<%= rgInvoiceReceipts.ClientID%>").get_batchEditingManager().addNewRecord($find("<%= rgInvoiceReceipts.ClientID%>").get_masterTableView());
                    }
                    rgInvoiceReceipts_OnGridCreated($find("<%= rgInvoiceReceipts.ClientID%>"), '');
                    return false;
                }


                // BatchEditClosed
                function rgInvoiceReceipts_OnBatchEditClosed(sender, args) {
                    if (args.get_columnUniqueName() == "grp_num") {
                        rgInvoiceReceipts_OnGridCreated($find("<%= rgInvoiceReceipts.ClientID%>"), '');
                    }
                }

                // OnBatchEditOpening
                function rgInvoiceReceipts_OnBatchEditOpening(sender, args) {
                    if (args.get_columnUniqueName() == "grp_num" || args.get_columnUniqueName() == "amount" || args.get_columnUniqueName() == "payment_type" || args.get_columnUniqueName() == "document_num") {
                        if (args.get_row().control.get_itemIndexHierarchical() >= 0) {
                            var lblApplied = args.get_row().control.getDataKeyValue("AppFlag");
                            if (lblApplied == "Y") {
                                args.set_cancel(true);
                            }
                        }
                    }

                }

                // rgInvoiceReceipts - OnBatchEditOpened
                function rgInvoiceReceipts_OnBatchEditOpened(sender, args) {
                    if (args.get_columnUniqueName() == "grp_num") {
                        var rcbGroup = $telerik.findControl(args.get_cell(), "rcbGroup");
                        if (rcbGroup != null) {
                            rcbGroup.clearItems();
                        }
                        rgInvoiceReceipts_OnGridCreated($find("<%= rgInvoiceReceipts.ClientID%>"), '');
                    }
                    if (args.get_row().id.split("__")[1] < 0) {
                        if (args.get_columnUniqueName() == "amount") {
                            var rntbAmount = $telerik.findControl(args.get_cell(), "rntbAmount");
                            if (rntbAmount.get_value() == "") {
                                rntbAmount.set_value("0");
                            }
                        }
                        if (args.get_columnUniqueName() == "payment_type") {
                            var defaultValue = $find("<%= rcbDefault.ClientID%>").get_text();
                            if ($telerik.findControl(args.get_cell(), "rcbPaymentType").get_value() == "") {
                                var DocumentType = $telerik.findControl(args.get_cell(), "rcbPaymentType").findItemByText(defaultValue);
                                DocumentType.select();
                            }
                        }
                    }
                    if (populateRecFlag == "Y") {
                        var selectedItemToCopy = sender.get_masterTableView().get_selectedItems()[0];
                        var masterTableView = sender.get_masterTableView();

                        if (args.get_columnUniqueName() == "grp_num") {
                            var rcbGroup = $telerik.findControl(args.get_cell(), "rcbGroup");
                            var grp_num;
                            grp_num = masterTableView.getCellByColumnUniqueName(selectedItemToCopy, "grp_num").children[0].innerHTML.trim();
                            rcbGroup.clearSelection();
                            rcbGroup.get_items().clear();
                            rcbGroup.set_text(grp_num);
                        }
                        if (args.get_columnUniqueName() == "name") {
                            var grp_name;
                            grp_name = masterTableView.getCellByColumnUniqueName(selectedItemToCopy, "name").children[0].innerHTML.trim();
                            $telerik.findElement(args.get_cell(), "lblEdGrpName").innerHTML = grp_name;
                        }
                        if (args.get_columnUniqueName() == "AppFlag") {
                            var AppFlag;
                            AppFlag = masterTableView.getCellByColumnUniqueName(selectedItemToCopy, "AppFlag").children[0].innerHTML.trim();
                            $telerik.findElement(args.get_cell(), "lblApplied").innerHTML = AppFlag;
                        }
                        if (args.get_columnUniqueName() == "grp_id") {
                            var grp_id;
                            grp_id = masterTableView.getCellByColumnUniqueName(selectedItemToCopy, "grp_id").children[0].innerHTML.trim();
                            $telerik.findElement(args.get_cell(), "lblGrpId").innerHTML = grp_id;
                        }
                        if (args.get_columnUniqueName() == "document_num") {
                            var doc_num;
                            doc_num = masterTableView.getCellByColumnUniqueName(selectedItemToCopy, "document_num").children[0].innerHTML.trim();
                            $telerik.findControl(args.get_cell(), "rtbDocumentNumber").set_value(doc_num);
                        }
                        if (args.get_columnUniqueName() == "payment_type") {
                            var pym_type;
                            pym_type = masterTableView.getCellByColumnUniqueName(selectedItemToCopy, "payment_type").children[0].innerHTML.trim();
                            $telerik.findControl(args.get_cell(), "rcbPaymentType").findItemByValue(pym_type).select();
                        }
                        if (args.get_columnUniqueName() == "amount") {
                            var amount;
                            amount = masterTableView.getCellByColumnUniqueName(selectedItemToCopy, "amount").children[0].innerHTML.trim();
                            $telerik.findControl(args.get_cell(), "rntbAmount").set_value(amount);
                        }
                        if (args.get_columnUniqueName() == "memo") {
                            var memo;
                            memo = masterTableView.getCellByColumnUniqueName(selectedItemToCopy, "memo").children[0].innerHTML.trim();
                            if (memo == "&nbsp;")
                                memo = "";
                            $telerik.findControl(args.get_cell(), "rtbmemo").set_value(memo);
                        }
                    }
                    return false;
                }

                // rgInvoiceReceipts - CancelChanges
                function ibRecCancelChanges_OnClientClick(sender, args) {
                    var rgInvoiceReceipts = $find("<%= rgInvoiceReceipts.ClientID%>");
                    if (rgInvoiceReceipts.get_batchEditingManager().hasChanges(rgInvoiceReceipts.get_masterTableView()) == true) {
                        if (!confirm("There are unsaved changes. Are you sure you want to continue?")) {
                            return false;
                        }
                        ClearBatchEditingChanges(rgInvoiceReceipts);
                        DeleteNegativeIndexItem(rgInvoiceReceipts);
                    }
                    BindReceipts();
                    return false;
                }

                // rgInvoiceReceipts - SaveChanges
                function ibRecSaveChanges_OnClientClick(sender) {
                    if ($find("<%= rgInvoiceReceipts.ClientID %>").get_batchEditingManager().get_currentlyEditedRow() != null) {
                        return false;
                    }
                    var rgInvoiceReceipts = $find("<%= rgInvoiceReceipts.ClientID %>");
                    if (!rgInvoiceReceipts.get_batchEditingManager().hasChanges(rgInvoiceReceipts.get_masterTableView())) {
                        alert("No Changes to save");
                        return false;
                    }
                    else {
                        if (rgInvoiceReceipts.get_batchEditingManager().hasChanges(rgInvoiceReceipts.get_masterTableView()) == true) {
                            $find("<%= ralpInvoiceReceipts.ClientID %>").show("<%= tblInvReceipts.ClientID %>");
                            FormReceiptsXML();
                            PageMethods.InsertUpdateDeleteReceipt("<Bch>" + ReceiptsBatchXML + "</Bch>", InsertUpdateDeleteReceiptSuccess, InsertUpdateDeleteReceiptFailure);
                            return false;
                        }
                    }
                }

                // Insert - Receipt - Success
                function InsertUpdateDeleteReceiptSuccess(result) {
                    if (result == "SUCCESS") {
                        ClearBatchEditingChanges($find("<%= rgInvoiceReceipts.ClientID %>"));
                        BindReceipts();
                    }
                    else {
                        alert(result.split("|")[1]);
                    }
                    $find("<%= ralpInvoiceReceipts.ClientID%>").hide("<%=tblInvReceipts.ClientID%>");
                    return false;
                }

                // Insert - Receipt - Failure
                function InsertUpdateDeleteReceiptFailure(result) {
                    $find("<%= ralpInvoiceReceipts.ClientID %>").hide("<%= tblInvReceipts.ClientID %>");
                    alert(result.get_message());
                }

                // Function - FormReceiptsXML
                function FormReceiptsXML() {
                    ReceiptsBatchXML = "";
                    var ReplaceSpecialChars = { "<": "~CHR(60)~", ">": "~CHR(62)~", "&": "~CHR(38)~", '"': "~CHR(34)~", "'": "~CHR(39)~" };
                    // Update Items

                    var rlbReceipt = $find("<%= rlbReceipts.ClientID %>");
                    var listBoxItemCount = rlbReceipt.get_items().get_count();
                    for (var listItemIndex = 0; listItemIndex < listBoxItemCount; listItemIndex++) {
                        var item = rlbReceipt.getItem(listItemIndex);
                        AppendReceiptsBatchXML('UPDATE', item.get_value(), item.get_text().split("|")[0], item.get_text().split("|")[1], item.get_text().split("|")[2], item.get_text().split("|")[3].replace(/,/g, ''), item.get_text().split("|")[4]);
                    }
                    // Insert Items
                    var masterTableView = $find("<%= rgInvoiceReceipts.ClientID%>").get_masterTableView();
                    var rgInvoiceReceipts = $find("<%= rgInvoiceReceipts.ClientID%>")
                    var dataItemCount = masterTableView.get_dataItems().length;

                    for (var ItemIndex = 0; ItemIndex < dataItemCount; ItemIndex++) {
                        var dataItem = masterTableView.get_dataItems()[ItemIndex];
                        if (dataItem.get_itemIndexHierarchical() < 0) {
                            var repr_recp_id, bthc_date, memo, payment_type, doc_num, amount, grp_id;
                            var repr_recp_id_cell, btch_date_cell, memo_cell, payment_type_cell, doc_num_cell, amount_cell, grp_id_cell;
                            amount_cell = dataItem.get_cell("amount");
                            amount = rgInvoiceReceipts.get_batchEditingManager().getCellValue(amount_cell).replace(/,/g, '');
                            doc_num_cell = dataItem.get_cell("document_num");
                            doc_num = rgInvoiceReceipts.get_batchEditingManager().getCellValue(doc_num_cell);
                            payment_type_cell = dataItem.get_cell("payment_type");
                            payment_type = rgInvoiceReceipts.get_batchEditingManager().getCellValue(payment_type_cell);
                            memo_cell = dataItem.get_cell("memo");
                            memo = rgInvoiceReceipts.get_batchEditingManager().getCellValue(memo_cell).replace(/<|>|&|"|'/g, function (match) { return ReplaceSpecialChars[match] });
                            if (memo == "null") {
                                memo = "";
                            }
                            grp_id_cell = dataItem.get_cell("grp_id");
                            grp_id = rgInvoiceReceipts.get_batchEditingManager().getCellValue(grp_id_cell);
                            AppendReceiptsBatchXML('INSERT', "", memo, payment_type, doc_num, amount, grp_id);
                        }
                        else
                            break;
                    }

                }

                // Function - AppendReceiptsBatchXML
                function AppendReceiptsBatchXML(mode, repr_recp_id, memo, payment_type, doc_num, amount, grp_id) {
                    ReceiptsBatchXML = ReceiptsBatchXML + "<Dtl>";
                    ReceiptsBatchXML = ReceiptsBatchXML + "<mode>" + mode + "</mode>";
                    ReceiptsBatchXML = ReceiptsBatchXML + "<RecpId>" + repr_recp_id + "</RecpId>";
                    ReceiptsBatchXML = ReceiptsBatchXML + "<BchId>" + document.getElementById("<%=hfRecpBatchId.ClientID %>").value + "</BchId>";
                    ReceiptsBatchXML = ReceiptsBatchXML + "<memo>" + memo + "</memo>";
                    ReceiptsBatchXML = ReceiptsBatchXML + "<PayTyp>" + payment_type + "</PayTyp>";
                    ReceiptsBatchXML = ReceiptsBatchXML + "<Doc>" + doc_num + "</Doc>";
                    ReceiptsBatchXML = ReceiptsBatchXML + "<Amt>" + amount + "</Amt>";
                    ReceiptsBatchXML = ReceiptsBatchXML + "<GrpId>" + grp_id + "</GrpId>"
                    ReceiptsBatchXML = ReceiptsBatchXML + "</Dtl>";
                }

                // rgInvoiceReceipts - OnRowDataBound
                function rgInvoiceReceipts_OnRowDataBound(sender, args) {
                    if (args.get_item().findElement("DelReceipt") != null) {
                        document.getElementById(args.get_item().findElement("DelReceipt").id).setAttribute("repr_recp_id", args.get_dataItem()["repr_recp_id"]);
                        document.getElementById(args.get_item().findElement("DelReceipt").id).setAttribute("name", args.get_dataItem()["name"]);
                        document.getElementById(args.get_item().findElement("DelReceipt").id).setAttribute("document_num", args.get_dataItem()["document_num"]);
                        document.getElementById(args.get_item().findElement("DelReceipt").id).setAttribute("onclick", "javascript:return DeleteReceipt(this);");
                    }
                    if (args.get_item().findElement("imgbtnReprAttach") != null) {
                        args.get_item().findElement("imgbtnReprAttach").setAttribute("repr_recp_id", args.get_dataItem()["repr_recp_id"]);
                    }
                }


                // Function - DeleteReceipt
                function DeleteReceipt(sender) {
                    var recId = sender.getAttribute("repr_recp_id");
                    var name = sender.getAttribute("name");
                    var documentNum = sender.getAttribute("document_num");
                    var rgInvoiceReceipts = $find("<%= rgInvoiceReceipts.ClientID%>");
                    if (confirm("Are you sure you want to delete - '" + name + "' with Chk/Doc Num '" + documentNum + "'?")) {
                        if ($find("<%= rgInvoiceReceipts.ClientID%>").get_batchEditingManager().hasChanges($find("<%= rgInvoiceReceipts.ClientID%>").get_masterTableView()) == false) {
                            ReceiptsBatchXML = "";
                            AppendReceiptsBatchXML('DELETE', recId, '', '', '', '', '');
                            $find("<%=ralpInvoiceReceipts.ClientID%>").show("<%=tblInvReceipts.ClientID%>");
                            PageMethods.InsertUpdateDeleteReceipt("<Bch>" + ReceiptsBatchXML + "</Bch>", InsertUpdateDeleteReceiptSuccess, InsertUpdateDeleteReceiptFailure);
                        }
                        else {
                            alert("Please save or cancel changes.");
                        }
                        return false;
                    }
                    return false;
                }

                // rgInvoiceReceipts - OnBatchEditCellValueChanged
                function rgInvoiceReceipts_OnBatchEditCellValueChanged(sender, args) {
                    if (args.get_row().id.toString().indexOf("-") == -1) {
                        if (args.get_columnUniqueName() == "grp_id" || args.get_columnUniqueName() == "amount" || args.get_columnUniqueName() == "document_num" || args.get_columnUniqueName() == "payment_type" || args.get_columnUniqueName() == "memo") {
                            var dataItem = args.get_row().control;
                            var repr_recp_id = dataItem.getDataKeyValue("repr_recp_id");
                            var oldGrpId = dataItem.getDataKeyValue("grp_id");
                            var oldAmount = dataItem.getDataKeyValue("amount")
                            var oldDocument_num = dataItem.getDataKeyValue("document_num");
                            var oldPayment_type = dataItem.getDataKeyValue("payment_type");
                            var oldMemo = dataItem.getDataKeyValue("memo");
                            var Recp_btch_id = document.getElementById("<%=hfRecpBatchId.ClientID %>").value;
                            var newGrpId, newAmount, newDocument_num, newPayment_type, newMemo;

                            if (args.get_columnUniqueName() == "amount") {
                                newAmount = args.get_editorValue();
                                newDocument_num = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "document_num"));
                                newPayment_type = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "payment_type"));
                                newMemo = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "memo"));
                                newGrpId = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "grp_id"));
                            }
                            if (args.get_columnUniqueName() == "document_num") {
                                newDocument_num = args.get_editorValue();
                                newAmount = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "amount"));
                                newPayment_type = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "payment_type"));
                                newMemo = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "memo"));
                                newGrpId = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "grp_id"));
                            }
                            if (args.get_columnUniqueName() == "payment_type") {
                                newPayment_type = args.get_editorValue().toUpperCase();
                                newAmount = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "amount"));
                                newDocument_num = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "document_num"));
                                newMemo = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "memo"));
                                newGrpId = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "grp_id"));
                            }
                            if (args.get_columnUniqueName() == "memo") {
                                newMemo = args.get_editorValue();
                                newAmount = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "amount"));
                                newDocument_num = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "document_num"));
                                newPayment_type = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "payment_type"));
                                newGrpId = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "grp_id"));
                            }
                            if (args.get_columnUniqueName() == "grp_id") {
                                newGrpId = args.get_editorValue()
                                newAmount = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "amount"));
                                newDocument_num = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "document_num"));
                                newPayment_type = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "payment_type"));
                                newMemo = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "memo"));
                            }
                            if (newMemo == "null") {
                                newMemo = "";
                            }
                            var rlbReceipts = $find("<%= rlbReceipts.ClientID%>");
                            var matchItem = rlbReceipts.findItemByValue(repr_recp_id);
                            if (matchItem == null) {
                                var item = new Telerik.Web.UI.RadListBoxItem();
                                item.set_text(newMemo + "|" + newPayment_type + "|" + newDocument_num + "|" + newAmount + "|" + newGrpId);
                                item.set_value(repr_recp_id);
                                rlbReceipts.trackChanges();
                                rlbReceipts.get_items().add(item);
                                rlbReceipts.commitChanges();
                            }
                            else {
                                if (newAmount != oldAmount || newDocument_num != oldDocument_num || newPayment_type != oldPayment_type || newMemo != oldMemo || newGrpId != oldGrpId) {
                                    matchItem.set_text(newMemo + "|" + newPayment_type + "|" + newDocument_num + "|" + newAmount + "|" + newGrpId);
                                }
                                else {
                                    rlbReceipts.trackChanges();
                                    rlbReceipts.get_items().remove(matchItem);
                                    rlbReceipts.commitChanges();
                                }
                            }
                        }
                    }
                }

                // Group - Requesting
                function rcbGroup_OnClientItemsRequesting(sender, args) {
                    args.get_context()["matchStr"] = sender.get_text();
                }

                function rcb_OnClientItemsRequested(sender, args) {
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


                // Group - DropDownClosed
                function rcbGroup_OnClientDropDownClosed(sender, args) {
                    if (sender.get_value() != "") {
                        if (sender.get_selectedItem() != null) {
                            $telerik.findElement(document, "lblEdGrpName").innerHTML = sender.get_selectedItem().get_attributes().getAttribute("name");
                            $telerik.findElement(document, "lblGrpId").innerHTML = sender.get_selectedItem().get_value();
                        }
                    }
                    else {
                        $telerik.findElement(document, "lblEdGrpName").innerHTML = "";
                        sender.set_text("");
                        sender.set_value("");
                    }
                }

                // Group - ClientValidationFunction
                function cvGroup_ClientValidationFunction(sender, args) {
                    var lblEdGrpName = $telerik.findElement(document, "lblEdGrpName");
                    if (lblEdGrpName.innerHTML == "") {
                        args.IsValid = false;
                    }
                    else {
                        args.IsValid = true;
                    }
                }

                function rcbPaymentType_OnClientItemsRequesting(sender, args) {
                    sender.RequestItems();
                }

                // ------------------------F3, F4, F6, F8 Option - Begin ---------------------

                function GetSelectedItem() {
                    var masterTableView = $find("<%= rgInvoiceReceipts.ClientID %>").get_masterTableView();
                    var currentRecIndex = $find("<%= rgInvoiceReceipts.ClientID %>").get_batchEditingManager().get_currentlyEditedRow().id.split("__")[1];

                    if (currentRecIndex < 0) {
                        if (masterTableView.get_selectedItems().length == 0) {
                            alert("Please select a record");
                            return false;
                        }
                        selectedItem = masterTableView.get_selectedItems()[0];
                        if (currentRecIndex == selectedItem.get_itemIndexHierarchical())
                            return false;
                    }
                    else if (currentRecIndex == 0) {
                        alert("No record to copy.");
                        return false;
                    }
                    else {
                        selectedItem = masterTableView.get_dataItems()[parseInt(currentRecIndex) + GetAddedRecordCount() - 1];
                    }
                }

                function GetAddedRecordCount() {
                    var count = 0;
                    var totItemCount = $find("<%= rgInvoiceReceipts.ClientID %>").get_masterTableView().get_dataItems().length;
                    for (itemIndex = 0; itemIndex < totItemCount; itemIndex++) {
                        if ($find("<%= rgInvoiceReceipts.ClientID %>").get_masterTableView().get_dataItems()[itemIndex].get_itemIndexHierarchical() < 0)
                            count++;
                        else
                            break;
                    }
                    return count;
                }

                // Group - onkeyDown
                function rcbGroup_onkeyDown(sender, eve) {
                    if (eve.keyCode == '<%= Resources.ShortCutKeys.CopyField %>') {
                        var masterTableView = $find("<%= rgInvoiceReceipts.ClientID %>").get_masterTableView();
                        var grp_name, grp_num, grp_id;

                        if (GetSelectedItem() == false)
                            return false;

                        sender.control.clearSelection();
                        sender.control.get_items().clear();
                        grp_num = masterTableView.getCellByColumnUniqueName(selectedItem, "grp_num").children[0].innerHTML.trim();
                        grp_name = masterTableView.getCellByColumnUniqueName(selectedItem, "name").children[0].innerHTML.trim();
                        grp_id = masterTableView.getCellByColumnUniqueName(selectedItem, "grp_id").children[0].innerHTML.trim();

                        sender.control.set_text(grp_num);
                        sender.control.set_value(grp_id);
                        $telerik.findElement(document, "lblEdGrpName").innerHTML = grp_name;
                        $telerik.findElement(document, "lblGrpId").innerHTML = grp_id;
                        eve.preventDefault();
                    }
                }

                function imgHotKeys_OnMouseOver(sender, args) {
                    var grid = sender.id.split("_")[0];
                    var radToolTip = $find("<%= ucHotKeys.ClientID %>" + "_rtHotKey");
                    radToolTip.show();
                    $telerik.findControl(document, "rtHotKey").set_targetControlID(sender.id);
                    ShowHideHotKeys('N', 'Y', 'Y', 'Y', 'N', 'N', 'N', 'N', 'N', 'N', 'N');
                }

                function rgInvoiceReceipts_onkeydown(sender, eve) {
                    if (eve.keyCode == 119) {
                        eve.preventDefault();

                        if (document.activeElement.className == "riTextBox riFocused riHover")
                            document.activeElement.control.get_element().blur();
                        if (document.activeElement.className == "rgFilterBox")
                            document.activeElement.blur();

                        setTimeout(function () {
                            var rgInvoiceReceipts = $find("<%= rgInvoiceReceipts.ClientID %>");
                            if (rgInvoiceReceipts.get_masterTableView().get_dataItems().length > 0) {
                                if (rgInvoiceReceipts.get_batchEditingManager().hasChanges(rgInvoiceReceipts.get_masterTableView()) || (rgInvoiceReceipts.get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0)) {
                                    alert("Please save or cancel changes.")
                                    return false;
                                }
                            }
                            BindReceipts();
                            return false;
                        }, 50);
                    }

                    if (eve.keyCode == '<%= Resources.ShortCutKeys.CopyAllField %>') {
                        eve.preventDefault();
                        var masterTableView = $find("<%= rgInvoiceReceipts.ClientID %>").get_masterTableView();
                        if (masterTableView.get_selectedItems().length == 0) {
                            alert("Please Select/Create a Batch");
                            return false;
                        }
                        populateRecFlag = "Y";
                        RecInsert_Click();
                        populateRecFlag = "N";
                    }
                    if (eve.keyCode == '<%= Resources.ShortCutKeys.AddNewRecord %>') {
                        RecInsert_Click();
                        eve.preventDefault();
                    }
                }

                function RecInsert_Click() {
                    if (document.getElementById("<%= hfRecpBatchId.ClientID %>").value != "") {
                        var grid = $find("<%= rgInvoiceReceipts.ClientID %>");
                        if ($telerik.findElement(grid.get_element(), "lnkRcptsClrFilter").innerHTML.trim() == "Hide Filter") {
                            alert("Please hide filter");
                            return false;
                        }
                        grid.get_masterTableView().fireCommand("InitInsert", "");
                    }
                    else if (document.getElementById("<%= hfRecpBatchId.ClientID %>").value == "") {
                        alert("Please Select/Create a Batch");
                    }
                    return false;
                }

                function rtbDocumentNumber_onkeyDown(sender, eve) {
                    if (eve.keyCode == '<%= Resources.ShortCutKeys.CopyField %>') {
                        var masterTableView = $find("<%= rgInvoiceReceipts.ClientID %>").get_masterTableView();
                        var doc_num;

                        if (GetSelectedItem() == false)
                            return false;

                        doc_num = masterTableView.getCellByColumnUniqueName(selectedItem, "document_num").children[0].innerHTML.trim();
                        sender.control.set_value(doc_num);
                        eve.preventDefault();
                    }
                }

                function rcbPaymentType_onkeyDown(sender, eve) {
                    if (eve.keyCode == '<%= Resources.ShortCutKeys.CopyField %>') {
                        var masterTableView = $find("<%= rgInvoiceReceipts.ClientID %>").get_masterTableView();
                        var pay_type;

                        if (GetSelectedItem() == false)
                            return false;

                        pay_type = masterTableView.getCellByColumnUniqueName(selectedItem, "payment_type").children[0].innerHTML.trim();
                        sender.control.findItemByValue(pay_type).select();
                        eve.preventDefault();
                    }
                }

                function rntbAmount_onkeyDown(sender, eve) {
                    if (eve.keyCode == '<%= Resources.ShortCutKeys.CopyField %>') {
                        var masterTableView = $find("<%= rgInvoiceReceipts.ClientID %>").get_masterTableView();
                        var amount;

                        if (GetSelectedItem() == false)
                            return false;

                        amount = masterTableView.getCellByColumnUniqueName(selectedItem, "amount").children[0].innerHTML.trim();
                        sender.control.set_value(amount);
                        eve.preventDefault();
                    }
                }

                function rtbmemo_onkeyDown(sender, eve) {
                    if (eve.keyCode == '<%= Resources.ShortCutKeys.CopyField %>') {
                        var masterTableView = $find("<%= rgInvoiceReceipts.ClientID %>").get_masterTableView();
                        var memo;

                        if (GetSelectedItem() == false)
                            return false;

                        memo = masterTableView.getCellByColumnUniqueName(selectedItem, "memo").children[0].innerHTML.trim();
                        if (memo == "&nbsp;")
                            memo = "";
                        sender.control.set_value(memo);
                        eve.preventDefault();
                    }
                    else if (eve.keyCode == '<%= Resources.ShortCutKeys.NextField %>') {
                        RecInsert_Click();
                    }
                }

                function lnkGetReceipts_OnClientClicking(sender, args) {
                    if ($find("<%= rgInvoiceReceipts.ClientID%>").get_masterTableView().get_dataItems().length != 0) {
                        if (($find("<%= rgInvoiceReceipts.ClientID%>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) || ($find("<%= rgInvoiceReceipts.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgInvoiceReceipts.ClientID %>").get_masterTableView())) == true) {
                            alert("Please save or cancel changes.");
                            return false;
                        }
                    }
                    BindReceipts();
                    return false;
                }

               // ------------------------F3, F4, F6, F8 Option - End ---------------------

            </script>
        </telerik:RadScriptBlock>
        <telerik:RadScriptBlock ID="rsbApplyReceipts" runat="server">
            <script type="text/javascript">
                var ApplyInvoiceXML;
                var totAppAmt = 0; // Calculate the Previously applied amount for Invoice
                var restrictAppvaluechanged = "N", restrictWriteoffvaluechanged = "N", restrictWriteoffMemovaluechanged = "N"; //Restrict the onValueChanged(applied,writeoff) 
                var appliedcolorflag = "N";
                var writeoffkeypress = "N";


                function rcbAppGroup_OnClientSelectedIndexChanged(sender, args) {
                    if (sender.get_value() != "") {
                        document.getElementById("<%= hfGrpcheck.ClientID %>").value = $find("<%= rcbAppGroup.ClientID %>").get_value()
                        $find("<%= rtbName.ClientID %>").set_value(sender.get_selectedItem().get_attributes().getAttribute("name"));
                        $find("<%= rtbDocumentNum.ClientID %>").set_value("");
                        $find("<%= rtbRecpDate.ClientID %>").set_value("");
                        $find("<%= rtbdocumentType.ClientID %>").set_value("");
                        $find("<%= rtbAmount.ClientID %>").set_value("");
                        $find("<%= rtbOpenAmount.ClientID %>").set_value("");
                        $find("<%= rtbAppliedAmount.ClientID %>").set_value("");
                        document.getElementById("<%=hfReprRepId.ClientID%>").value = 0;
                        $find("<%= rgApply.ClientID %>").get_element().style.display = "none";
                    }
                }

                function rcbAppGroup_OnClientDropDownOpening(sender, args) {
                    var masterTableView = $find("<%= rgApply.ClientID %>").get_masterTableView();
                    if ($find("<%= rlbInvoice.ClientID %>").get_items().get_count() != 0) {
                        alert("Please save or cancel changes.")
                        setTimeout(function () {
                            sender.get_inputDomElement().blur();
                        }, 15);
                        args.set_cancel(true);
                        return false;
                    }
                    var itemCount = masterTableView.get_dataItems().length;
                    for (itemIndex = 0; itemIndex < itemCount; itemIndex++) {
                        var rntbAppAmtCtrl = masterTableView.get_dataItems()[itemIndex].findControl("rntbAppAmt");
                        var rntbwriteoffAmtCtrl = masterTableView.get_dataItems()[itemIndex].findControl("rntbwriteoffAmt");
                        if ((rntbAppAmtCtrl.get_element().style.backgroundColor == "rgb(255, 106, 106)") || (rntbwriteoffAmtCtrl.get_element().style.backgroundColor == "rgb(255, 106, 106)") || ($find("<%= rtbOpenAmount.ClientID %>").get_value() < 0)) {
                            alert("Please save or cancel changes.")
                            args.set_cancel(true);
                            return false;
                        }
                    }
                }

                function rcbAppGroup_OnClientDropDownClosed(sender, args) {
                    if (sender.get_value() == "") {
                        sender.clearSelection();
                        sender.clearItems();
                        $find("<%= rtbName.ClientID %>").set_value("");
                        $find("<%= rtbDocumentNum.ClientID %>").set_value("");
                        $find("<%= rtbRecpDate.ClientID %>").set_value("");
                        $find("<%= rtbdocumentType.ClientID %>").set_value("");
                        $find("<%= rtbAmount.ClientID %>").set_value("");
                        $find("<%= rtbOpenAmount.ClientID %>").set_value("");
                        $find("<%= rtbAppliedAmount.ClientID %>").set_value("");
                        $find("<%= rgApply.ClientID %>").get_element().style.display = "none";
                    }
                }

                function ibSearchInvoice_OnClientClick(sender) {
                    var filterCond = "";
                    $find("<%= rtbDocNum.ClientID %>").set_value("");
                    $find("<%= rdpRecpDate.ClientID %>").set_selectedDate("");
                    var masterTableView = $find("<%= rgApply.ClientID %>").get_masterTableView();

                    if ($find("<%= rlbInvoice.ClientID %>").get_items().get_count() != 0) {
                        alert("Please save or cancel changes.")
                        return false;
                    }
                    var itemCount = masterTableView.get_dataItems().length;
                    for (itemIndex = 0; itemIndex < itemCount; itemIndex++) {
                        var rntbAppAmtCtrl = masterTableView.get_dataItems()[itemIndex].findControl("rntbAppAmt");
                        var rntbwriteoffAmtCtrl = masterTableView.get_dataItems()[itemIndex].findControl("rntbwriteoffAmt");
                        if ((rntbAppAmtCtrl.get_element().style.backgroundColor == "rgb(255, 106, 106)") || (rntbwriteoffAmtCtrl.get_element().style.backgroundColor == "rgb(255, 106, 106)") || ($find("<%= rtbOpenAmount.ClientID %>").get_value() < 0)) {
                            alert("Please save or cancel changes.")
                            return false;
                        }
                    }
                    if ($find("<%= rcbAppGroup.ClientID %>").get_value() == 0) {
                        alert("Please select a group.");
                        return false;
                    }
                    else {
                        $find("<%= rwApplyReceipts.ClientID %>").set_title("Select Invoice Receipts");
                        $find("<%= rwApplyReceipts.ClientID %>").show();
                        $find("<%= ralpInvoiceReceipts.ClientID %>").show("<%= rgSearchReceipts.ClientID %>");
                        PageMethods.GetAppReceipts($find("<%= rcbAppGroup.ClientID %>").get_value(), masterTableView.get_sortExpressions().toString(), filterCond, masterTableView.get_currentPageIndex(), masterTableView.get_pageSize(), GetAppReceiptsSuccess, GetAppReceiptsFailure);
                    }
                    return false;
                }

                function BindAppOpenReceipts() {
                    $find("<%= ralpInvoiceReceipts.ClientID %>").show("<%= rgSearchReceipts.ClientID %>");
                    var rgSearchReceipts = $find("<%= rgSearchReceipts.ClientID %>").get_masterTableView();
                    var filterCond = "";
                    if ($find("<%= rdpRecpDate.ClientID %>").get_selectedDate() != null) {
                        if (filterCond == "")
                            filterCond = filterCond + " batch_date  = '" + $find("<%= rdpRecpDate.ClientID %>").get_selectedDate().format("dd-MMM-yyyy") + " ' ";
                        else
                             filterCond = filterCond + " AND batch_date  = '" + $find("<%= rdpRecpDate.ClientID %>").get_selectedDate().format("dd-MMM-yyyy") + " ' ";
                    }
                    if ($find("<%= rtbDocNum.ClientID %>").get_value() != "") {
                        if (filterCond == "")
                            filterCond = filterCond + " document_num like '" + $find("<%= rtbDocNum.ClientID %>").get_value() + "%'";
                        else
                            filterCond = filterCond + " AND document_num like '" + $find("<%= rtbDocNum.ClientID %>").get_value() + "%'";
                    }
                    rgSearchReceipts.clearSelectedItems();
                    PageMethods.GetAppReceipts($find("<%= rcbAppGroup.ClientID %>").get_value(), rgSearchReceipts.get_sortExpressions().toString(), filterCond, rgSearchReceipts.get_currentPageIndex(), rgSearchReceipts.get_pageSize(), GetAppReceiptsSuccess, GetAppReceiptsFailure);
                    return false;
                }

                function GetAppReceiptsSuccess(AppRecList) {
                    var rgSearchReceipts = $find("<%= rgSearchReceipts.ClientID %>").get_masterTableView();
                    if (AppRecList.length > 0) {
                        if (AppRecList[0].ErrMsg == "SUCCESS") {
                             rgSearchReceipts.set_virtualItemCount(AppRecList[0].RowCount);
                            rgSearchReceipts.set_dataSource(AppRecList);
                            rgSearchReceipts.dataBind();
                            rgSearchReceipts.clearSelectedItems();
                        }
                        else {
                            alert(AppRecList[0].ErrMsg);
                        }
                    }
                    else {
                        BindEmptyAppOpenReceipts();
                    }
                    rgSearchReceipts_OnGridCreated($find("<%= rgSearchReceipts.ClientID %>"), '');
                    $find("<%= rwApplyReceipts.ClientID %>").set_height(document.getElementById("<%= tblSearchApplyRec.ClientID %>").clientHeight + 50);
                    $find("<%= rdpRecpDate.ClientID %>").get_dateInput().focus();
                    $find("<%= ralpInvoiceReceipts.ClientID %>").hide("<%= rgSearchReceipts.ClientID %>");
                    return false;
                }

                function GetAppReceiptsFailure(result) {
                    $find("<%= ralpInvoiceReceipts.ClientID %>").hide("<%= rgSearchReceipts.ClientID %>");
                    alert(result.get_message());
                }

                function BindEmptyAppOpenReceipts() {
                    var rgSearchReceipts = $find("<%= rgSearchReceipts.ClientID %>").get_masterTableView();
                    rgSearchReceipts.clearSelectedItems();
                    rgSearchReceipts.set_virtualItemCount(0);
                    rgSearchReceipts.set_dataSource(new Array());
                    rgSearchReceipts.dataBind();
                    rgSearchReceipts_OnGridCreated($find("<%= rgSearchReceipts.ClientID %>"), '');

                }

                function rgSearchReceipts_OnCommand(sender, args) {
                    args.set_cancel(true);
                    if (args.get_commandName() == "Sort" || args.get_commandName() == "Page" || args.get_commandName() == "PageSize") {
                        BindAppOpenReceipts();
                    }
                    return false;
                }

                function rbApplyRecFind_OnClientClicked(sender, args) {
                    BindAppOpenReceipts();
                }

                function rgSearchReceipts_OnGridCreated(sender, args) {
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
                    var scrollArea = $find("<%= rgSearchReceipts.ClientID %>").GridDataDiv;
                    var provdecidedHt = browserWinHeight * 0.4;

                    if (scrollArea != null) {
                        var dataHeight = $find("<%= rgSearchReceipts.ClientID %>").get_masterTableView().get_element().clientHeight;
                        if (provdecidedHt > dataHeight) {
                            scrollArea.style.height = dataHeight + "px";
                            $find("<%= rgSearchReceipts.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                            $find("<%= rgSearchReceipts.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }

                        else {
                            scrollArea.style.height = provdecidedHt + "px";
                            $find("<%= rgSearchReceipts.ClientID %>").GridHeaderDiv.style.marginRight = "17px";
                            $find("<%= rgSearchReceipts.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }
                    }
                }

                function rgSearchReceipts_OnRowSelected(sender, args) {
                    var grp_id = args.get_tableView().get_dataItems()[args.get_itemIndexHierarchical()].get_cell("grp_id").innerHTML.trim();
                    document.getElementById("<%= hfReprRepId.ClientID %>").value = args.get_tableView().get_dataItems()[args.get_itemIndexHierarchical()].get_cell("repr_recp_id").innerHTML.trim();
                    $find("<%= rtbDocumentNum.ClientID %>").set_value(args.get_tableView().get_dataItems()[args.get_itemIndexHierarchical()].get_cell("document_num").innerHTML.trim());
                    $find("<%= rtbRecpDate.ClientID %>").set_value(args.get_tableView().get_dataItems()[args.get_itemIndexHierarchical()].get_cell("batch_date").innerHTML.trim());
                    $find("<%= rtbdocumentType.ClientID %>").set_value(args.get_tableView().get_dataItems()[args.get_itemIndexHierarchical()].get_cell("payment_type").innerHTML.trim());
                    $find("<%= rtbAmount.ClientID %>").set_value(args.get_tableView().get_dataItems()[args.get_itemIndexHierarchical()].get_cell("amount").innerHTML.trim());
                    $find("<%= rtbOpenAmount.ClientID %>").set_value(args.get_tableView().get_dataItems()[args.get_itemIndexHierarchical()].get_cell("open_amount").innerHTML.trim());
                    $find("<%= rtbAppliedAmount.ClientID %>").set_value(args.get_tableView().get_dataItems()[args.get_itemIndexHierarchical()].get_cell("applied_amount").innerHTML.trim());
                    document.getElementById("<%= hfRecOpenAmt.ClientID %>").value = args.get_tableView().get_dataItems()[args.get_itemIndexHierarchical()].get_cell("open_amount").innerHTML.trim();
                    document.getElementById("<%= hfRecAppAmt.ClientID %>").value = args.get_tableView().get_dataItems()[args.get_itemIndexHierarchical()].get_cell("applied_amount").innerHTML.trim();
                    $find("<%= rtbDocNum.ClientID %>").set_value("");
                    $find("<%= rdpRecpDate.ClientID %>").set_selectedDate("");
                    $find("<%= rwApplyReceipts.ClientID %>").close();
                    $find("<%= rgApply.ClientID %>").get_element().style.display = "";
                    document.getElementById("hfPreAppAmt").value = 0;
                    if (grp_id == document.getElementById("<%= hfGrpcheck.ClientID %>").value) {
                        BindAppInvoice();
                    }
                    else {
                        alert("Receipt group (" + grp_id + " )" + " is not matching with the selected group (" + document.getElementById("<%= hfGrpcheck.ClientID %>").value + ")");
                        return false;
                    }
                }

                function rtbOpenAmount_OnMouseOver(sender, args) {
                    if (sender.get_value() < 0) {
                        document.getElementById("<%= rtbOpenAmount.ClientID %>").style.backgroundColor = "#FF6A6A";  // Red Color                   
                    }
                }

                function rtbOpenAmount_OnMouseOut(sender, args) {
                    if (sender.get_value() < 0) {
                        document.getElementById("<%= rtbOpenAmount.ClientID %>").style.backgroundColor = "#FF6A6A";  // Red Color                   
                    }
                }

                function rtbAppliedAmount_OnMouseOver(sender, args) {
                    if (appliedcolorflag == "Y") {
                        document.getElementById("<%= rtbAppliedAmount.ClientID %>").style.backgroundColor = "#80FF80"; // Green Color
                    }
                    else {
                        document.getElementById("<%= rtbAppliedAmount.ClientID %>").style.backgroundColor = "#FFFFFF"; // White Color
                    }
                }

                function rtbAppliedAmount_OnMouseOut(sender, args) {
                    if (appliedcolorflag == "Y") {
                        document.getElementById("<%= rtbAppliedAmount.ClientID %>").style.backgroundColor = "#80FF80"; // Green Color
                    }
                    else {
                        document.getElementById("<%= rtbAppliedAmount.ClientID %>").style.backgroundColor = "#FFFFFF"; // White Color
                    }
                }


                function rgApply_OnGridCreated(sender, args) {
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
                    var scrollArea = $find("<%= rgApply.ClientID %>").GridDataDiv;
                    var provdecidedHt = browserWinHeight * 0.6;

                    if (scrollArea != null) {
                        var dataHeight = $find("<%= rgApply.ClientID %>").get_masterTableView().get_element().clientHeight;
                        if (provdecidedHt > dataHeight) {
                            scrollArea.style.height = dataHeight + "px";
                            $find("<%= rgApply.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                            $find("<%= rgApply.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }

                        else {
                            scrollArea.style.height = provdecidedHt + "px";
                            $find("<%= rgApply.ClientID %>").GridHeaderDiv.style.marginRight = "17px";
                            $find("<%= rgApply.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }
                    }
                }

                function rgApply_OnRowDataBound(sender, args) {
                    var masterTableView = $find("<%= rgApply.ClientID%>").get_masterTableView();
                    var rowIndex = args.get_item().get_itemIndexHierarchical();
                    var hfInvOpenAmt = args.get_item().findElement("hfInvOpenAmt");  // Invoice Open Amount (hfInvOpenAmt)
                    hfInvOpenAmt.value = args.get_dataItem()["open_amount"].replace(/,/g, '');;

                    var hfInvAppAmt = args.get_item().findElement("hfInvAppAmt"); // Invoice Applied Amount (hfInvAppAmt)
                    hfInvAppAmt.value = args.get_dataItem()["applied_amount"].replace(/,/g, '');

                    var hfwriteoffAmt = args.get_item().findElement("hfwriteoffAmt"); // Invoice Writeoff Amount (hfwriteoffAmt)
                    hfwriteoffAmt.value = args.get_dataItem()["writeoff_amount"].replace(/,/g, '');;

                    restrictWriteoffvaluechanged = "Y";

                    var rntbwriteoffAmt = masterTableView.get_dataItems()[rowIndex].findControl("rntbwriteoffAmt"); //Reset backgroundcolor as white (rebind)
                    rntbwriteoffAmt.get_styles().EnabledStyle[0] = "background-color: #FFFFFF";
                    rntbwriteoffAmt.get_styles().HoveredStyle[0] = "background-color: #FFFFFF";
                    rntbwriteoffAmt.get_styles().FocusedStyle[0] = "background-color: #FFFFFF";
                    rntbwriteoffAmt.updateCssClass();
                    if (hfwriteoffAmt.value == 0) {
                        rntbwriteoffAmt.set_value("");
                    }
                    else {
                        rntbwriteoffAmt.set_value(hfwriteoffAmt.value);
                    }
                    restrictWriteoffvaluechanged = "N";
                    restrictAppvaluechanged = "Y";
                    var rntbAppAmt = masterTableView.get_dataItems()[rowIndex].findControl("rntbAppAmt");  //Reset backgroundcolor as white (rebind)
                    rntbAppAmt.get_styles().EnabledStyle[0] = "background-color: #FFFFFF";
                    rntbAppAmt.get_styles().HoveredStyle[0] = "background-color: #FFFFFF";
                    rntbAppAmt.get_styles().FocusedStyle[0] = "background-color: #FFFFFF";
                    rntbAppAmt.updateCssClass();
                    if (hfInvAppAmt.value == 0) {
                        rntbAppAmt.set_value("");
                    }
                    else {
                        rntbAppAmt.set_value(hfInvAppAmt.value);
                        totAppAmt = parseFloat(totAppAmt) + parseFloat(hfInvAppAmt.value);
                        document.getElementById("<%= hfPreAppAmt.ClientID%>").value = totAppAmt;   // Previous Applied Amount for Invoices(hfPreAppAmt)
                    }
                    if (args.get_item().findElement("rntbAppAmt") != null) {
                        args.get_item().findControl("rntbAppAmt").get_element().setAttribute("INDEX", args.get_item().get_itemIndexHierarchical());
                        args.get_item().findControl("rntbAppAmt").get_element().setAttribute("onkeydown", "return rntbAppAmt_onkeydown(this , event ," + args.get_item().get_itemIndexHierarchical() + ")");
                        args.get_item().findControl("rntbAppAmt").get_element().setAttribute("OnMouseDown", "return rntbAppAmt_OnMouseDown(this ," + args.get_item().get_itemIndexHierarchical() + ")");
                    }

                    if (args.get_item().findElement("rntbwriteoffAmt") != null) {
                        args.get_item().findControl("rntbwriteoffAmt").get_element().setAttribute("INDEX", args.get_item().get_itemIndexHierarchical());
                        args.get_item().findControl("rntbwriteoffAmt").get_element().setAttribute("onkeydown", "return rntbwriteoffAmt_onkeydown(this , event ," + args.get_item().get_itemIndexHierarchical() + ")");
                        args.get_item().findControl("rntbwriteoffAmt").get_element().setAttribute("OnMouseDown", "return rntbwriteoffAmt_OnMouseDown(this ," + args.get_item().get_itemIndexHierarchical() + ")");
                    }
                    if (args.get_item().findElement("rtbWriteoffMemo") != null) {
                        args.get_item().findControl("rtbWriteoffMemo").get_element().setAttribute("INDEX", args.get_item().get_itemIndexHierarchical());
                        args.get_item().findControl("rtbWriteoffMemo").get_element().setAttribute("onkeydown", "return rtbWriteoffMemo_onkeydown(this , event ," + args.get_item().get_itemIndexHierarchical() + ")");
                        args.get_item().findControl("rtbWriteoffMemo").get_element().setAttribute("OnMouseDown", "return rtbWriteoffMemo_OnMouseDown(this ," + args.get_item().get_itemIndexHierarchical() + ")");
                    }
                    restrictAppvaluechanged = "N";

                    var rtbWriteoffMemo = masterTableView.get_dataItems()[rowIndex].findControl("rtbWriteoffMemo");
                    var hfwriteoffmemo = args.get_item().findElement("hfwriteoffmemo"); // Invoice Writeoff Memo (hfwriteoffmemo)
                    hfwriteoffmemo.value = args.get_dataItem()["writeoff_memo"];
                    rtbWriteoffMemo.set_value(hfwriteoffmemo.value);
                }

                function rntbAppAmt_onkeydown(sender, event, itemIndex) {
                    var masterTableView = $find("<%= rgApply.ClientID %>").get_masterTableView();
                    if (event.keyCode == 38) {
                        if ($find("<%=rgApply.ClientID%>").get_masterTableView().get_dataItems()[(itemIndex - 1)] != undefined) {
                            $find("<%=rgApply.ClientID%>").get_masterTableView().get_dataItems()[itemIndex].set_selected(false);
                            $find("<%=rgApply.ClientID%>").get_masterTableView().get_dataItems()[(itemIndex - 1)].set_selected(true);
                            $find("<%=rgApply.ClientID%>").get_masterTableView().get_dataItems()[itemIndex - 1].findElement("rntbAppAmt").focus();
                        }
                        else
                            $find("<%=rgApply.ClientID%>").get_masterTableView().get_dataItems()[itemIndex].findElement("rntbAppAmt").focus();                                                 
                        return false;
                    }
                    else if (event.keyCode == 40) {
                        if ($find("<%=rgApply.ClientID%>").get_masterTableView().get_dataItems()[(itemIndex + 1)] != undefined) {
                            $find("<%=rgApply.ClientID%>").get_masterTableView().get_dataItems()[itemIndex].set_selected(false);
                            $find("<%=rgApply.ClientID%>").get_masterTableView().get_dataItems()[(itemIndex + 1)].set_selected(true);
                            $find("<%=rgApply.ClientID%>").get_masterTableView().get_dataItems()[itemIndex + 1].findElement("rntbAppAmt").focus();
                        }
                        else
                            $find("<%=rgApply.ClientID%>").get_masterTableView().get_dataItems()[itemIndex].findElement("rntbAppAmt").focus();
                        return false;
                    }

                    else if (event.keyCode == 39) {
                        $find("<%=rgApply.ClientID%>").get_masterTableView().get_dataItems()[itemIndex].findElement("rntbwriteoffAmt").focus();
                        return false;
                    }

                    else if ((event.shiftKey) && (event.keyCode == 9)) {
                        if ($find("<%=rgApply.ClientID%>").get_masterTableView().get_dataItems()[(itemIndex - 1)] != undefined) {
                            $find("<%=rgApply.ClientID%>").get_masterTableView().get_dataItems()[itemIndex].set_selected(false);
                            $find("<%=rgApply.ClientID%>").get_masterTableView().get_dataItems()[(itemIndex - 1)].set_selected(true);
                            $find("<%=rgApply.ClientID%>").get_masterTableView().get_dataItems()[itemIndex - 1].findElement("rtbWriteoffMemo").focus();
                        }
                        else
                            $find("<%=rgApply.ClientID%>").get_masterTableView().get_dataItems()[itemIndex].findElement("rntbAppAmt").focus();
                        return false;
                    }
                }

                function rntbAppAmt_OnMouseDown(sender, rowIndex) {                    
                    $find("<%= rgApply.ClientID %>").get_masterTableView().clearSelectedItems();
                    $find("<%= rgApply.ClientID %>").get_masterTableView().get_dataItems()[rowIndex].set_selected(true);
                    $find("<%=rgApply.ClientID%>").get_masterTableView().get_dataItems()[rowIndex].findElement("rntbAppAmt").focus();
                }

                function rntbwriteoffAmt_OnMouseDown(sender, rowIndex) {                    
                    $find("<%= rgApply.ClientID %>").get_masterTableView().clearSelectedItems();
                    $find("<%= rgApply.ClientID %>").get_masterTableView().get_dataItems()[rowIndex].set_selected(true);
                    $find("<%=rgApply.ClientID%>").get_masterTableView().get_dataItems()[rowIndex].findElement("rntbwriteoffAmt").focus();
                }

                function rntbwriteoffAmt_onkeydown(sender, event, itemIndex) {
                    var masterTableView = $find("<%= rgApply.ClientID %>").get_masterTableView();
                    if (event.keyCode == 38) {                                               
                        if ($find("<%=rgApply.ClientID%>").get_masterTableView().get_dataItems()[(itemIndex - 1)] != undefined) {
                            $find("<%=rgApply.ClientID%>").get_masterTableView().get_dataItems()[itemIndex].set_selected(false);
                            $find("<%=rgApply.ClientID%>").get_masterTableView().get_dataItems()[(itemIndex - 1)].set_selected(true);
                            $find("<%=rgApply.ClientID%>").get_masterTableView().get_dataItems()[itemIndex - 1].findElement("rntbwriteoffAmt").focus();
                        }
                        else
                            $find("<%=rgApply.ClientID%>").get_masterTableView().get_dataItems()[itemIndex].findElement("rntbwriteoffAmt").focus();
                        return false;
                    }

                    else if (event.keyCode == 40) {
                        if ($find("<%=rgApply.ClientID%>").get_masterTableView().get_dataItems()[(itemIndex + 1)] != undefined) {
                            $find("<%=rgApply.ClientID%>").get_masterTableView().get_dataItems()[itemIndex].set_selected(false);
                            $find("<%=rgApply.ClientID%>").get_masterTableView().get_dataItems()[(itemIndex + 1)].set_selected(true);
                            $find("<%=rgApply.ClientID%>").get_masterTableView().get_dataItems()[itemIndex + 1].findElement("rntbwriteoffAmt").focus();
                        }
                        else
                            $find("<%=rgApply.ClientID%>").get_masterTableView().get_dataItems()[itemIndex].findElement("rntbwriteoffAmt").focus();
                        return false;
                    }
                    else if (event.keyCode == 39) {
                        $find("<%=rgApply.ClientID%>").get_masterTableView().get_dataItems()[itemIndex].findElement("rtbWriteoffMemo").focus();
                        return false;
                    }
                    else if ((event.keyCode == 37) || ((event.shiftKey) && (event.keyCode == 9))) {
                        $find("<%=rgApply.ClientID%>").get_masterTableView().get_dataItems()[itemIndex].findElement("rntbAppAmt").focus();
                        return false;
                    }
                    else if (event.keyCode == 9) {
                        $find("<%=rgApply.ClientID%>").get_masterTableView().get_dataItems()[itemIndex].findElement("rtbWriteoffMemo").focus();
                        return false;
                    }
                }

                function rtbWriteoffMemo_OnMouseDown(sender, rowIndex) {
                     if (writeOffMemoIndex == "") {
                        var masterTableView = $find("<%= rgApply.ClientID %>").get_masterTableView();
                        masterTableView.clearSelectedItems();
                        masterTableView.get_dataItems()[rowIndex].set_selected(true);
                        masterTableView.get_dataItems()[rowIndex].findElement("rtbWriteoffMemo").focus();
                        var writeoffAmount = masterTableView.get_dataItems()[rowIndex].findControl("rntbwriteoffAmt").get_value();
                        var writeoffmemo = masterTableView.get_dataItems()[rowIndex].findControl("rtbWriteoffMemo").get_textBoxValue();
                        if (writeoffAmount > 0 && writeoffmemo == "") {
                            writeOffMemoIndex = rowIndex;
                        }
                        else {
                            writeOffMemoIndex = "";
                        }
                    }
                }

                function rtbWriteoffMemo_onkeydown(sender, event, itemIndex) {
                    var masterTableView = $find("<%= rgApply.ClientID %>").get_masterTableView();
                    if (event.keyCode == 38) {
                        if ($find("<%=rgApply.ClientID%>").get_masterTableView().get_dataItems()[(itemIndex - 1)] != undefined) {
                            $find("<%=rgApply.ClientID%>").get_masterTableView().get_dataItems()[itemIndex].set_selected(false);
                            $find("<%=rgApply.ClientID%>").get_masterTableView().get_dataItems()[(itemIndex - 1)].set_selected(true);
                            $find("<%=rgApply.ClientID%>").get_masterTableView().get_dataItems()[itemIndex - 1].findElement("rtbWriteoffMemo").focus();
                        }
                        else
                            $find("<%=rgApply.ClientID%>").get_masterTableView().get_dataItems()[itemIndex].findElement("rtbWriteoffMemo").focus();
                        return false;
                    }
                    else if (event.keyCode == 40) {
                        if ($find("<%=rgApply.ClientID%>").get_masterTableView().get_dataItems()[(itemIndex + 1)] != undefined) {
                            $find("<%=rgApply.ClientID%>").get_masterTableView().get_dataItems()[itemIndex].set_selected(false);
                            $find("<%=rgApply.ClientID%>").get_masterTableView().get_dataItems()[(itemIndex + 1)].set_selected(true);
                            $find("<%=rgApply.ClientID%>").get_masterTableView().get_dataItems()[itemIndex + 1].findElement("rtbWriteoffMemo").focus();
                        }
                        else
                            $find("<%=rgApply.ClientID%>").get_masterTableView().get_dataItems()[itemIndex].findElement("rtbWriteoffMemo").focus();
                        return false;
                    }
                    else if ((event.keyCode == 37) || ((event.shiftKey) && (event.keyCode == 9))) {
                        $find("<%=rgApply.ClientID%>").get_masterTableView().get_dataItems()[itemIndex].findElement("rntbwriteoffAmt").focus();
                        return false;
                    }
                    else if (event.keyCode == 9) {
                        if ($find("<%=rgApply.ClientID%>").get_masterTableView().get_dataItems()[(itemIndex + 1)] != undefined) {
                            $find("<%=rgApply.ClientID%>").get_masterTableView().get_dataItems()[itemIndex].set_selected(false);
                            $find("<%=rgApply.ClientID%>").get_masterTableView().get_dataItems()[(itemIndex + 1)].set_selected(true);
                            $find("<%=rgApply.ClientID%>").get_masterTableView().get_dataItems()[itemIndex + 1].findElement("rntbAppAmt").focus();
                        }
                        else
                            $find("<%=rgApply.ClientID%>").get_masterTableView().get_dataItems()[itemIndex].findElement("rtbWriteoffMemo").focus();
                        return false;
                    }
                }                

                function BindAppInvoice() {
                    $find("<%= ralpInvoiceReceipts.ClientID %>").show("<%= tblInvReceipts.ClientID %>");
                    PageMethods.GetAppInvoice(document.getElementById("<%= hfReprRepId.ClientID %>").value, $find("<%= rcbAppGroup.ClientID %>").get_value(), GetAppInvoiceSuccess, GetAppInvoiceFailure);
                    return false;
                }

                function GetAppInvoiceSuccess(AppInvList) {
                    var rgApply = $find("<%= rgApply.ClientID %>").get_masterTableView();
                    if (AppInvList.length > 0) {
                        if (AppInvList[0].ErrMsg == "SUCCESS") {
                            rgApply.set_dataSource(AppInvList);
                            totAppAmt = 0;
                            document.getElementById("hfPreAppAmt").value = 0;
                            $find("<%= rlbInvoice.ClientID %>").get_items().clear(); // clear variables
                            appliedcolorflag = "N";
                            rgApply.dataBind();
                            $find("<%= rgApply.ClientID %>").clearSelectedItems();
                        }
                        else {
                            alert(AppInvList[0].ErrMsg);
                        }
                    }
                    else {
                        BindEmptyAppInvoice();
                    }
                    rgApply_OnGridCreated($find("<%= rgApply.ClientID %>"), '');
                    $find("<%= ralpInvoiceReceipts.ClientID %>").hide("<%= tblInvReceipts.ClientID %>");
                }

                function GetAppInvoiceFailure(result) {
                    $find("<%= ralpInvoiceReceipts.ClientID %>").hide("<%= tblInvReceipts.ClientID %>");
                    alert(result.get_message());
                }

                function BindEmptyAppInvoice() {
                    var rgApply = $find("<%= rgApply.ClientID %>").get_masterTableView();
                    rgApply.clearSelectedItems();
                    rgApply.set_virtualItemCount(0);
                    rgApply.set_dataSource(new Array());
                    rgApply.dataBind();
                    rgApply_OnGridCreated($find("<%= rgApply.ClientID %>"), '');
                }

                function rgApply_OnCommand(sender, args) {
                    args.set_cancel(true);
                }

                function rntbAppAmt_OnValueChanging(sender, args) {
                    var appliedAmount = sender.get_textBoxValue();
                    if (appliedAmount < 0) {
                        alert("Invoice applied amount should not exceed the invoice open amount.");
                        args.set_cancel(true);
                    }
                    return false;
                }

                function rntbAppAmt_OnValueChanged(sender, args) {
                    if (restrictAppvaluechanged == "N") {
                        var rowIndex = sender.get_element().parentNode.parentNode.parentNode.rowIndex - 1;
                        var masterTableView = $find("<%= rgApply.ClientID %>").get_masterTableView();

                        var hfInvOpenAmt = masterTableView.get_dataItems()[rowIndex].findElement("hfInvOpenAmt").value;  // Invoice Open Amount
                        hfInvOpenAmt = hfInvOpenAmt.replace(/,/g, '');

                        var repr_inv_id = masterTableView.get_dataItems()[rowIndex].getDataKeyValue("repr_inv_id");

                        var openAmount = masterTableView.getCellByColumnUniqueName(masterTableView.get_dataItems()[rowIndex], "open_amount").innerHTML;  // Current Invoice Open Amount

                        var hfInvAppAmt = masterTableView.get_dataItems()[rowIndex].findElement("hfInvAppAmt").value; // Invoice Applied Amount
                        hfInvAppAmt = hfInvAppAmt.replace(/,/g, '');

                        var hfwriteoffAmt = masterTableView.get_dataItems()[rowIndex].findElement("hfwriteoffAmt").value; // Invoice Writeoff Amount
                        hfwriteoffAmt = hfwriteoffAmt.replace(/,/g, '');

                        var writeoffAmount = masterTableView.get_dataItems()[rowIndex].findControl("rntbwriteoffAmt").get_value();
                        var rntbwriteoffAmtCtrl = masterTableView.get_dataItems()[rowIndex].findControl("rntbwriteoffAmt");

                        if (writeoffAmount == "") {
                            writeoffAmount = 0;
                        }
                        var appliedAmount = sender.get_value();
                        if (appliedAmount == "") {
                            appliedAmount = 0;
                        }
                        var hfwriteoffmemo = masterTableView.get_dataItems()[rowIndex].findElement("hfwriteoffmemo").value;
                        var writeoffmemo = masterTableView.get_dataItems()[rowIndex].findControl("rtbWriteoffMemo").get_value();                       

                        var totalAmt = parseFloat(writeoffAmount) + parseFloat(appliedAmount);  // sum of current appliedamt & writeooffamt

                        var totalInvAmt = parseFloat(hfInvOpenAmt) + parseFloat(hfInvAppAmt) + parseFloat(hfwriteoffAmt); // sum of Invoiceamt(total of openamt,appliedamt,writeoffamt)


                        if ((totalInvAmt < totalAmt) || (totalInvAmt < appliedAmount)) {  // check appliedamt greaterthan invoiceamt && totalamt greaterthan invoiceamt
                            if (appliedAmount != 0) {
                                sender.get_styles().EnabledStyle[0] = "background-color: #FF6A6A";  // Red Color
                                sender.get_styles().HoveredStyle[0] = "background-color: #FF6A6A";
                                sender.get_styles().FocusedStyle[0] = "background-color: #FF6A6A";
                                sender.updateCssClass();
                                alert("Invoice applied amount should not exceed the invoice open amount '" + openAmount + "'");
                                return false;
                            }
                            else {
                                sender.get_styles().EnabledStyle[0] = "background-color: #FFFFFF";  // White Color
                                sender.get_styles().HoveredStyle[0] = "background-color: #FFFFFF";
                                sender.get_styles().FocusedStyle[0] = "background-color: #FFFFFF";
                                sender.updateCssClass();
                            }
                        }
                        else {
                            if ((hfInvAppAmt != appliedAmount) || (hfwriteoffAmt != writeoffAmount) || (hfwriteoffmemo != writeoffmemo)) { // check same value is re-entered
                                StoreInvoice(appliedAmount + "|" + writeoffAmount + "|" + writeoffmemo, repr_inv_id);
                                if (appliedAmount == 0) {
                                    sender.get_styles().EnabledStyle[0] = "background-color: #FFFFFF";  // White Color
                                    sender.get_styles().HoveredStyle[0] = "background-color: #FFFFFF";
                                    sender.get_styles().FocusedStyle[0] = "background-color: #FFFFFF";
                                    sender.updateCssClass();
                                }
                                else {
                                    sender.get_styles().EnabledStyle[0] = "background-color: #80FF80";  // Green Color
                                    sender.get_styles().HoveredStyle[0] = "background-color: #80FF80";
                                    sender.get_styles().FocusedStyle[0] = "background-color: #80FF80";
                                    sender.updateCssClass();
                                }
                            }
                            else {
                                sender.get_styles().EnabledStyle[0] = "background-color: #FFFFFF";  // White Color
                                sender.get_styles().HoveredStyle[0] = "background-color: #FFFFFF";
                                sender.get_styles().FocusedStyle[0] = "background-color: #FFFFFF";
                                sender.updateCssClass();
                                var rlbInvoice = $find("<%= rlbInvoice.ClientID %>"); // same value(old) is re-entered remove from listbox                          
                                var matchItem = rlbInvoice.findItemByValue(repr_inv_id);
                                if (matchItem != null) {
                                    rlbInvoice.trackChanges();
                                    rlbInvoice.get_items().remove(matchItem);
                                    rlbInvoice.commitChanges();
                                }
                            }

                            if (rntbwriteoffAmtCtrl.get_element().style.backgroundColor == "rgb(255, 106, 106)") {
                                if ((totalInvAmt >= writeoffAmount)) {
                                    rntbwriteoffAmtCtrl.get_styles().EnabledStyle[0] = "background-color: #80FF80";  // Green Color
                                    rntbwriteoffAmtCtrl.get_styles().HoveredStyle[0] = "background-color: #80FF80";
                                    rntbwriteoffAmtCtrl.get_styles().FocusedStyle[0] = "background-color: #80FF80";
                                    rntbwriteoffAmtCtrl.updateCssClass();
                                }
                            }
                            // set value for Invoice openamt
                            masterTableView.getCellByColumnUniqueName(masterTableView.get_dataItems()[rowIndex], "open_amount").innerHTML = (RoundNum(parseFloat(hfInvOpenAmt) + parseFloat(hfInvAppAmt) + parseFloat(hfwriteoffAmt) - parseFloat(totalAmt), 2)).toString().replace(/\B(?=(\d{3})+(?!\d))/g, ",");
                            calculateInvoice();
                        }
                    }
                }

                function rntbwriteoffAmt_OnValueChanging(sender, args) {
                    var writeoffAmount = sender.get_textBoxValue();
                    if (writeoffAmount < 0) {
                        alert("Invoice writeoff amount should not exceed the invoice open amount.");
                        args.set_cancel(true);
                    }
                }

                function rntbwriteoffAmt_OnValueChanged(sender, args) {
                    if (restrictWriteoffvaluechanged == "N") {
                        var rowIndex = sender.get_element().parentNode.parentNode.parentNode.rowIndex - 1;
                        var masterTableView = $find("<%= rgApply.ClientID %>").get_masterTableView();
                        var repr_inv_id = masterTableView.get_dataItems()[rowIndex].getDataKeyValue("repr_inv_id");

                        var hfInvAppAmt = masterTableView.get_dataItems()[rowIndex].findElement("hfInvAppAmt").value; // Invoice Applied Amount
                        hfInvAppAmt = hfInvAppAmt.replace(/,/g, '');

                        var hfwriteoffAmt = masterTableView.get_dataItems()[rowIndex].findElement("hfwriteoffAmt").value; // Invoice Writeoff Amount
                        hfwriteoffAmt = hfwriteoffAmt.replace(/,/g, '');

                        var hfInvOpenAmt = masterTableView.get_dataItems()[rowIndex].findElement("hfInvOpenAmt").value; // Invoice Open Amount
                        hfInvOpenAmt = hfInvOpenAmt.replace(/,/g, '');

                        var appliedAmount = masterTableView.get_dataItems()[rowIndex].findControl("rntbAppAmt").get_value(); // current invoice appliedamt
                        var rntbAppAmtCtrl = masterTableView.get_dataItems()[rowIndex].findControl("rntbAppAmt");
                        if (appliedAmount == "") {
                            appliedAmount = 0;
                        }
                        var hfwriteoffmemo = masterTableView.get_dataItems()[rowIndex].findElement("hfwriteoffmemo").value;
                        var writeoffmemo = masterTableView.get_dataItems()[rowIndex].findControl("rtbWriteoffMemo").get_value();
                        var rtbWriteoffMemoCtrl = masterTableView.get_dataItems()[rowIndex].findControl("rtbWriteoffMemo");

                        var openAmount = masterTableView.getCellByColumnUniqueName(masterTableView.get_dataItems()[rowIndex], "open_amount").innerHTML; // current invoice openamt

                        var RecOpenAmount = $find("<%= rtbOpenAmount.ClientID %>").get_value();

                        var writeoffAmount = sender.get_value();
                        if (writeoffAmount == "") {
                            writeoffAmount = 0;
                        }

                        var totalInvAmt = parseFloat(hfInvOpenAmt) + parseFloat(hfInvAppAmt) + parseFloat(hfwriteoffAmt); // sum of Invoiceamt(total of openamt,appliedamt,writeoffamt)

                        var totalAmount = parseFloat(appliedAmount) + parseFloat(writeoffAmount); // sum of current appliedamt & writeooffamt                       

                        if ((totalAmount > totalInvAmt) || (writeoffAmount > totalInvAmt)) { // check writeoff greaterthan invoiceamt && totalamt greaterthan invoiceamt
                            if (writeoffAmount != 0) {
                                sender.get_styles().EnabledStyle[0] = "background-color: #FF6A6A";  // Red Color
                                sender.get_styles().HoveredStyle[0] = "background-color: #FF6A6A";
                                sender.get_styles().FocusedStyle[0] = "background-color: #FF6A6A";
                                sender.updateCssClass();
                                alert("Invoice writeoff amount should not exceed the invoice open amount '" + openAmount + "'");
                                return false;
                            }
                            else {
                                sender.get_styles().EnabledStyle[0] = "background-color: #FFFFFF";  // White Color
                                sender.get_styles().HoveredStyle[0] = "background-color: #FFFFFF";
                                sender.get_styles().FocusedStyle[0] = "background-color: #FFFFFF";
                                sender.updateCssClass();
                            }
                        }
                        else {
                            if ((hfInvAppAmt != appliedAmount) || (hfwriteoffAmt != writeoffAmount) || (hfwriteoffmemo != writeoffmemo)) {  // check same value is re-entered
                                StoreInvoice(appliedAmount + "|" + writeoffAmount + "|" + writeoffmemo, repr_inv_id);
                                if (writeoffAmount == 0) {
                                    sender.get_styles().EnabledStyle[0] = "background-color: #FFFFFF";  // White Color
                                    sender.get_styles().HoveredStyle[0] = "background-color: #FFFFFF";
                                    sender.get_styles().FocusedStyle[0] = "background-color: #FFFFFF";
                                    sender.updateCssClass();
                                }
                                else {
                                    sender.get_styles().EnabledStyle[0] = "background-color: #80FF80";  // Green Color
                                    sender.get_styles().HoveredStyle[0] = "background-color: #80FF80";
                                    sender.get_styles().FocusedStyle[0] = "background-color: #80FF80";
                                    sender.updateCssClass();
                                }
                            }
                            else {
                                sender.get_styles().EnabledStyle[0] = "background-color: #FFFFFF";  // White Color
                                sender.get_styles().HoveredStyle[0] = "background-color: #FFFFFF";
                                sender.get_styles().FocusedStyle[0] = "background-color: #FFFFFF";
                                sender.updateCssClass();
                                var rlbInvoice = $find("<%= rlbInvoice.ClientID %>"); // same value(old) is re-entered remove from listbox                          
                                var matchItem = rlbInvoice.findItemByValue(repr_inv_id);
                                if (matchItem != null) {
                                    rlbInvoice.trackChanges();
                                    rlbInvoice.get_items().remove(matchItem);
                                    rlbInvoice.commitChanges();
                                }
                            }

                            if (rntbAppAmtCtrl.get_element().style.backgroundColor == "rgb(255, 106, 106)") {
                                if ((totalInvAmt >= appliedAmount)) {
                                    if (appliedAmount != 0) {
                                        rntbAppAmtCtrl.get_styles().EnabledStyle[0] = "background-color: #80FF80";  // Green Color
                                        rntbAppAmtCtrl.get_styles().HoveredStyle[0] = "background-color: #80FF80";
                                        rntbAppAmtCtrl.get_styles().FocusedStyle[0] = "background-color: #80FF80";
                                        rntbAppAmtCtrl.updateCssClass();
                                    }
                                    else {
                                        sender.get_styles().EnabledStyle[0] = "background-color: #FFFFFF";  // White Color
                                        sender.get_styles().HoveredStyle[0] = "background-color: #FFFFFF";
                                        sender.get_styles().FocusedStyle[0] = "background-color: #FFFFFF";
                                        sender.updateCssClass();
                                    }
                                    calculateInvoice();
                                }
                            }

                            var hfInvOpenAmt = masterTableView.get_dataItems()[rowIndex].findElement("hfInvOpenAmt").value;
                            hfInvOpenAmt = hfInvOpenAmt.replace(/,/g, '');
                            masterTableView.getCellByColumnUniqueName(masterTableView.get_dataItems()[rowIndex], "open_amount").innerHTML = (RoundNum(parseFloat(hfInvOpenAmt) + parseFloat(hfwriteoffAmt) + parseFloat(hfInvAppAmt) - parseFloat(totalAmount), 2)).toString().replace(/\B(?=(\d{3})+(?!\d))/g, ","); // Calculate Invoice OpenAmt
                        }
                         if (writeoffAmount > 0 && rtbWriteoffMemoCtrl.get_value() == "") {
                            rtbWriteoffMemoCtrl.focus();
                            return false;
                        }
                    }
                }

                function rtbWriteoffMemo_OnValueChanged(sender, args) {
                    if (restrictWriteoffMemovaluechanged == "N") {

                        var rowIndex = sender.get_element().parentNode.parentNode.parentNode.rowIndex - 1;
                        var masterTableView = $find("<%= rgApply.ClientID %>").get_masterTableView();
                        var repr_inv_id = masterTableView.get_dataItems()[rowIndex].getDataKeyValue("repr_inv_id");

                        var hfInvAppAmt = masterTableView.get_dataItems()[rowIndex].findElement("hfInvAppAmt").value; // Invoice Applied Amount
                        hfInvAppAmt = hfInvAppAmt.replace(/,/g, '');

                        var hfwriteoffAmt = masterTableView.get_dataItems()[rowIndex].findElement("hfwriteoffAmt").value; // Invoice Writeoff Amount
                        var hfwriteoffAmt = hfwriteoffAmt.replace(/,/g, '');

                        var hfInvOpenAmt = masterTableView.get_dataItems()[rowIndex].findElement("hfInvOpenAmt").value; // Invoice Open Amount
                        hfInvOpenAmt = hfInvOpenAmt.replace(/,/g, '');

                        var appliedAmount = masterTableView.get_dataItems()[rowIndex].findControl("rntbAppAmt").get_value(); // current invoice appliedamt
                        var rntbAppAmtCtrl = masterTableView.get_dataItems()[rowIndex].findControl("rntbAppAmt");

                        if (appliedAmount == "") {
                            appliedAmount = 0;
                        }

                        var openAmount = masterTableView.getCellByColumnUniqueName(masterTableView.get_dataItems()[rowIndex], "open_amount").innerHTML; // current invoice openamt

                        var RecOpenAmount = $find("<%= rtbOpenAmount.ClientID %>").get_value();

                        var writeoffAmount = masterTableView.get_dataItems()[rowIndex].findControl("rntbwriteoffAmt").get_value();
                        var rntbwriteoffAmtCtrl = masterTableView.get_dataItems()[rowIndex].findControl("rntbwriteoffAmt");

                        if (writeoffAmount == "") {
                            writeoffAmount = 0;
                        }

                        var hfwriteoffmemo = masterTableView.get_dataItems()[rowIndex].findElement("hfwriteoffmemo").value;
                        var writeoffmemo = sender.get_value();

                        if ((hfInvAppAmt != appliedAmount) || (hfwriteoffAmt != writeoffAmount) || (hfwriteoffmemo != writeoffmemo)) {  // check same value is re-entered
                            StoreInvoice(appliedAmount + "|" + writeoffAmount + "|" + writeoffmemo, repr_inv_id);
                        }
                        else {
                            var rlbInvoice = $find("<%= rlbInvoice.ClientID %>"); // same value(old) is re-entered remove from listbox                          
                            var matchItem = rlbInvoice.findItemByValue(repr_inv_id);
                            if (matchItem != null) {
                                rlbInvoice.trackChanges();
                                rlbInvoice.get_items().remove(matchItem);
                                rlbInvoice.commitChanges();
                            }
                        }
                        writeOffMemoIndex = "";
                    }
                }

                function rtbWriteoffMemo_OnBlur(sender, args) {
                    var rowIndex = sender.get_element().parentNode.parentNode.parentNode.rowIndex - 1;
                    if (writeOffMemoIndex != "") {
                        if (writeOffMemoIndex != rowIndex)
                            return false;
                    }
                    if (writeOffMemoIndex == "") {
                        rowIndex = sender.get_element().parentNode.parentNode.parentNode.rowIndex - 1;
                    }
                    else {
                        rowIndex = writeOffMemoIndex;
                    }
                    var writeoffmemo = sender.get_textBoxValue();
                    var masterTableView = $find("<%= rgApply.ClientID %>").get_masterTableView();
                    var writeoffAmount = masterTableView.get_dataItems()[rowIndex].findControl("rntbwriteoffAmt").get_value();
                    var rtbWriteoffMemo = masterTableView.get_dataItems()[rowIndex].findControl("rtbWriteoffMemo");

                    if (writeoffAmount > 0 && writeoffmemo == "") {
                        alert("Please enter Memo");
                        setTimeout(function () {
                            rtbWriteoffMemo.focus();
                        }, 50);
                        masterTableView.selectItem(rowIndex);
                        return false;
                    }
                }


                function StoreInvoice(text, value) {
                    var rlbInvoice = $find("<%= rlbInvoice.ClientID %>");
                    var matchItem = rlbInvoice.findItemByValue(value);
                    if (matchItem != null) {
                        rlbInvoice.trackChanges();
                        rlbInvoice.get_items().remove(matchItem);
                        rlbInvoice.commitChanges();
                    }
                    var item = new Telerik.Web.UI.RadListBoxItem();
                    item.set_text(text);
                    item.set_value(value);
                    rlbInvoice.trackChanges();
                    rlbInvoice.get_items().add(item);
                    rlbInvoice.commitChanges();
                }

                function calculateInvoice() {  // calculate value for receipt openamt and appliedamt
                    var masterTableView = $find("<%= rgApply.ClientID %>").get_masterTableView();

                    var hfRecOpenAmt = document.getElementById("<%= hfRecOpenAmt.ClientID %>").value; // Receipt Open Amout
                    hfRecOpenAmt = hfRecOpenAmt.replace(/,/g, '');
                    var itemCount = masterTableView.get_dataItems().length;
                    var sumAppAmt = 0;
                    for (itemIndex = 0; itemIndex < itemCount; itemIndex++) {
                        var rntbAppAmtCtrl = masterTableView.get_dataItems()[itemIndex].findControl("rntbAppAmt");
                        if (rntbAppAmtCtrl.get_element().style.backgroundColor != "rgb(255, 106, 106)") { // Checking textbox color (Red)
                            var hfInvAppAmt = masterTableView.get_dataItems()[itemIndex].findElement("hfInvAppAmt").value; // Invoice Applied Amount
                            hfInvAppAmt = hfInvAppAmt.replace(/,/g, '');
                            var rntbAppAmt = masterTableView.get_dataItems()[itemIndex].findControl("rntbAppAmt").get_value();
                            if (rntbAppAmt == "")
                                rntbAppAmt = 0;
                            sumAppAmt = RoundNum(parseFloat(sumAppAmt) + parseFloat(rntbAppAmt), 2);   // sum of currently appliedamt of Invoice
                        }
                    }
                    sumAppAmt = RoundNum(sumAppAmt, 2);
                    var hfRecAppAmt = document.getElementById("<%= hfRecAppAmt.ClientID %>").value; // Receipt Applied Amount
                    hfRecAppAmt = hfRecAppAmt.replace(/,/g, '');
                    var hfPreAppAmt = document.getElementById("<%= hfPreAppAmt.ClientID %>").value; // Invoice Applied Amount
                    hfPreAppAmt = hfPreAppAmt.replace(/,/g, '');

                    var calRecOpenAmt = (RoundNum(parseFloat(hfRecOpenAmt) - parseFloat(sumAppAmt) + parseFloat(hfPreAppAmt), 2)).toString().replace(/\B(?=(\d{3})+(?!\d))/g, ","); // Receipt Open Amount Calculation

                    $find("<%= rtbOpenAmount.ClientID %>").set_value(calRecOpenAmt);

                    //changing textbox color (Open Amount)
                    if (calRecOpenAmt < 0) {
                        document.getElementById("<%= rtbOpenAmount.ClientID %>").style.backgroundColor = "#FF6A6A";  // Red Color 
                        alert("Receipt applied amount should not exceed the receipt open amount.");
                    }
                    $find("<%= rtbAppliedAmount.ClientID %>").set_value((RoundNum(parseFloat(hfRecAppAmt) + parseFloat(sumAppAmt) - parseFloat(hfPreAppAmt), 2)).toString().replace(/\B(?=(\d{3})+(?!\d))/g, ",")); // Receipt Applied Amount Calculation             

                    //changing textbox color (Applied Amount)
                    if (document.getElementById("<%= hfRecAppAmt.ClientID %>").value == sumAppAmt) {
                        document.getElementById("<%= rtbAppliedAmount.ClientID %>").style.backgroundColor = "#FFFFFF"; // White Color
                        appliedcolorflag = "N";
                    }
                    else {
                        document.getElementById("<%= rtbAppliedAmount.ClientID %>").style.backgroundColor = "#80FF80"; // Green Color
                        appliedcolorflag = "Y";
                    }

                    if (sumAppAmt == 0) {
                        document.getElementById("<%= rtbAppliedAmount.ClientID %>").style.backgroundColor = "#FFFFFF";
                        appliedcolorflag = "N";
                    }
                }


                function RoundNum(num, length) {
                    var number = Math.round(num * Math.pow(10, length)) / Math.pow(10, length);
                    number = number.toFixed(2);
                    return number;
                }


                function BindReceipt() { // after saving applied invoice to rebind the receipt record
                    var hfReprRepId = document.getElementById("<%= hfReprRepId.ClientID %>").value;
                    if (hfReprRepId != null) {
                        PageMethods.GetReceipt(hfReprRepId, GetReceiptSuccess, GetReceiptFailure);
                    }
                }


                function GetReceiptSuccess(result) {
                    if (result["ErrMsg"] == "SUCCESS") {
                        document.getElementById("<%= hfReprRepId.ClientID %>").value = result["repr_recp_id"];
                        $find("<%= rtbDocumentNum.ClientID %>").set_value(result["document_num"]);
                        $find("<%= rtbRecpDate.ClientID %>").set_value(result["batch_date"]);
                        $find("<%= rtbdocumentType.ClientID %>").set_value(result["payment_type"]);
                        $find("<%= rtbAmount.ClientID %>").set_value(result["amount"]);
                        $find("<%= rtbOpenAmount.ClientID %>").set_value(result["open_amount"]);
                        $find("<%= rtbAppliedAmount.ClientID %>").set_value(result["applied_amount"]);
                        document.getElementById("<%= hfRecOpenAmt.ClientID %>").value = result["open_amount"];
                        document.getElementById("<%= hfRecAppAmt.ClientID %>").value = result["applied_amount"];
                    }
                    else {
                        alert(result["ErrMsg"]);
                    }
                }


                function GetReceiptFailure(result) {
                    alert(result.get_message());
                    return false;
                }

                function ibSaveChanges_OnClientClick(sender) {
                    var masterTableView = $find("<%= rgApply.ClientID %>").get_masterTableView();
                    var itemCount = masterTableView.get_dataItems().length;
                    for (itemIndex = 0; itemIndex < itemCount; itemIndex++) {
                        var rntbAppAmtCtrl = masterTableView.get_dataItems()[itemIndex].findControl("rntbAppAmt");
                        var rntbwriteoffAmtCtrl = masterTableView.get_dataItems()[itemIndex].findControl("rntbwriteoffAmt");
                        var rtbWriteoffMemoCtrl = masterTableView.get_dataItems()[itemIndex].findControl("rtbWriteoffMemo");

                        // var openAmount = masterTableView.getCellByColumnUniqueName(masterTableView.get_dataItems()[itemIndex], "open_amount").innerHTML;
                        if (rntbAppAmtCtrl.get_element().style.backgroundColor == "rgb(255, 106, 106)") {
                            alert("Invoice applied amount should not exceed the invoice open amount.");
                            rntbAppAmtCtrl.focus();
                            return false;
                        }
                        else if (rntbwriteoffAmtCtrl.get_element().style.backgroundColor == "rgb(255, 106, 106)") {
                            alert("Invoice writeoff amount should not exceed the invoice open amount.");
                            rntbwriteoffAmtCtrl.focus();
                            return false;
                        }
                        else if (rntbwriteoffAmtCtrl.get_value() > 0 && rtbWriteoffMemoCtrl.get_value() == "") {
                            alert("Please enter Memo.");
                            return false;
                        }
                    }

                    if ($find("<%= rtbOpenAmount.ClientID %>").get_value() < 0) {
                        alert("Receipt applied amount should not exceed the receipt open amount.");
                        return false;
                    }

                    if ($find("<%= rlbInvoice.ClientID %>").get_items().get_count() == 0) {
                        alert("No changes to save");
                        return false;
                    }
                    else {

                        FormApplyXML();
                        $find("<%= ralpInvoiceReceipts.ClientID %>").show("<%= rpvApplyReceipts.ClientID %>");
                        PageMethods.ManageInvoiceXML(document.getElementById("<%= hfReprRepId.ClientID %>").value, "<app_repr_dtls>" + ApplyInvoiceXML + "</app_repr_dtls>", ManageInvoiceXMLSuccess, ManageInvoiceXMLFailure);
                        return false;
                    }

                }


                function ManageInvoiceXMLSuccess(result) {
                    $find("<%= ralpInvoiceReceipts.ClientID %>").hide("<%= rpvApplyReceipts.ClientID %>");
                    if (result.split("|")[0] == "ERROR") {
                        alert(result.split("|")[1]);
                    }
                    else {
                        BindReceipt();
                        BindAppInvoice();
                    }
                }

                function ManageInvoiceXMLFailure(result) {
                    $find("<%= ralpInvoiceReceipts.ClientID %>").hide("<%= rpvApplyReceipts.ClientID %>");
                    $find("<%= rlbInvoice.ClientID %>").get_items().clear();
                    alert(result.get_message());
                }

                function ibCancelChanges_OnClientClick(sender) {
                    var masterTableView = $find("<%= rgApply.ClientID %>").get_masterTableView();
                    if ($find("<%= rlbInvoice.ClientID %>").get_items().get_count() != 0) {
                        if (confirm("There are unsaved changes. Are you sure you want to continue?") == false) {
                            return false;
                        }
                        else {
                            BindReceipt();
                            BindAppInvoice();
                            return false;
                        }
                    }

                    var itemCount = masterTableView.get_dataItems().length;
                    for (itemIndex = 0; itemIndex < itemCount; itemIndex++) {
                        var rntbAppAmtCtrl = masterTableView.get_dataItems()[itemIndex].findControl("rntbAppAmt");
                        var rntbwriteoffAmtCtrl = masterTableView.get_dataItems()[itemIndex].findControl("rntbwriteoffAmt");                       
                        if ((rntbAppAmtCtrl.get_element().style.backgroundColor == "rgb(255, 106, 106)") || (rntbwriteoffAmtCtrl.get_element().style.backgroundColor == "rgb(255, 106, 106)") || ($find("<%= rtbOpenAmount.ClientID %>").get_value() < 0)) {
                            if (confirm("There are unsaved changes. Are you sure you want to continue?") == false) {
                                return false;
                            }
                        }
                        BindReceipt();
                        BindAppInvoice();
                        return false;
                    }
                }

                function ibRefreshReceiptsHdr_OnClientClick(sender) {
                    var masterTableView = $find("<%= rgApply.ClientID %>").get_masterTableView();
                    if ($find("<%= rlbInvoice.ClientID %>").get_items().get_count() != 0) {
                        alert("Please save or cancel changes.")
                        return false;
                    }
                    var itemCount = masterTableView.get_dataItems().length;
                    for (itemIndex = 0; itemIndex < itemCount; itemIndex++) {
                        var rntbAppAmtCtrl = masterTableView.get_dataItems()[itemIndex].findControl("rntbAppAmt");
                        var rntbwriteoffAmtCtrl = masterTableView.get_dataItems()[itemIndex].findControl("rntbwriteoffAmt");
                        if ((rntbAppAmtCtrl.get_element().style.backgroundColor == "rgb(255, 106, 106)") || (rntbwriteoffAmtCtrl.get_element().style.backgroundColor == "rgb(255, 106, 106)") || ($find("<%= rtbOpenAmount.ClientID %>").get_value() < 0)) {
                            alert("Please save or cancel changes")
                            return false;
                        }
                        else {

                            BindReceipt();
                            BindAppInvoice();
                            return false;
                        }

                    }
                    return false;
                }


                function FormApplyXML() {
                    ApplyInvoiceXML = "";
                    var rlbInvoice = $find("<%= rlbInvoice.ClientID %>");
                    var listBoxItemCount = rlbInvoice.get_items().get_count();
                    for (listItemIndex = 0; listItemIndex < listBoxItemCount; listItemIndex++) {
                        var item = rlbInvoice.getItem(listItemIndex);
                        ApplyInvoice_FormXML(item.get_value(), item.get_text().split("|")[0], item.get_text().split("|")[1], item.get_text().split("|")[2])
                    }
                }


                function ApplyInvoice_FormXML(Invoice_id, applied_amt, writeoff_amt, writeoff_memo) {

                    ApplyInvoiceXML = ApplyInvoiceXML + "<app_dtl><repr_inv_id>" + Invoice_id + "</repr_inv_id>";
                    ApplyInvoiceXML = ApplyInvoiceXML + "<app_amt>" + applied_amt + "</app_amt>";
                    ApplyInvoiceXML = ApplyInvoiceXML + "<wo_amt>" + writeoff_amt + "</wo_amt>";
                    ApplyInvoiceXML = ApplyInvoiceXML + "<wo_memo>" + writeoff_memo + "</wo_memo></app_dtl>";

                }

            </script>
        </telerik:RadScriptBlock>
        <telerik:RadScriptBlock ID="rsbQueryReceipts" runat="server">
            <script type="text/javascript">

                function rgRepInvReceiptQuery_OnGridCreated(sender, args) {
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
                    var scrollArea = $find("<%= rgRepInvReceiptQuery.ClientID %>").GridDataDiv;
                    var provdecidedHt = browserWinHeight * 0.25;

                    if (scrollArea != null) {
                        var dataHeight = $find("<%= rgRepInvReceiptQuery.ClientID %>").get_masterTableView().get_element().clientHeight;
                        if (provdecidedHt > dataHeight) {
                            scrollArea.style.height = dataHeight + "px";
                            $find("<%= rgRepInvReceiptQuery.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                            $find("<%= rgRepInvReceiptQuery.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }

                        else {
                            scrollArea.style.height = provdecidedHt + "px";
                            $find("<%= rgRepInvReceiptQuery.ClientID %>").GridHeaderDiv.style.marginRight = "17px";
                            $find("<%= rgRepInvReceiptQuery.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }
                    }
                }

                function rcbActiveGrp_OnClientSelectedIndexChanged(sender, args) {
                    if (sender.get_value() != "") {
                        $find("<%= rtbActiveGrp.ClientID %>").set_value(sender.get_selectedItem().get_attributes().getAttribute("name"));
                        BindrgRepInvReceiptQuery();
                    }
                }

                function rcbActiveGrp_OnClientDropDownClosed(sender, args) {
                    if (sender.get_value() == "") {
                        $find("<%= rtbActiveGrp.ClientID %>").set_value("");
                        BindEmptyrgRepInvReceiptQuery();
                    }
                }

                function rgRepInvReceiptQuery_OnCommand(sender, args) {
                    args.set_cancel(true);
                    if ($find("<%= rcbActiveGrp.ClientID %>").get_value() == "") {
                        alert("Please select a group");
                        return false;
                    }
                    if (args.get_commandName() == "Sort" || args.get_commandName() == "Page" || args.get_commandName() == "PageSize") {
                        BindrgRepInvReceiptQuery();

                    }
                    return false;
                }

                function rgRepInvReceiptQuery_OnRowSelected(sender, args) {
                    BindQueryApplied();
                }

                function rgRepInvReceiptQuery_OnRowDataBound(sender, args) {

                    if (args.get_item().findElement("imgbtnReprAttach") != null) {
                        args.get_item().findElement("imgbtnReprAttach").setAttribute("repr_recp_id", args.get_dataItem()["rr_repr_recp_id"]);
                    }
                }

                function lnkQueryReciptClearFilter_OnClientClick(sender, args) {
                    ClearFilterQueryReceipt();
                    return false;
                }

                function ClearFilterQueryReceipt(sender, args) {
                    var rgRepInvReceiptQuery = $find("<%= rgRepInvReceiptQuery.ClientID %>");
                    var filterRow = $telerik.$(rgRepInvReceiptQuery.get_element()).find(".rgFilterRow");
                    rgRepInvReceiptQuery.get_masterTableView().get_filterExpressions().clear();
                    $telerik.findElement(filterRow[0], "document_num").value = "";
                    $telerik.findElement(filterRow[0], "rdpBatchDate").value = "";
                    $telerik.findControl(filterRow[0], "rdpBatchDate").clear();
                    $telerik.findElement(filterRow[0], "open_amount").value = "";
                    $telerik.findElement(filterRow[0], "applied_amount").value = "";
                    var rcbDocumentType = $telerik.findControl(filterRow[0], "rcbDocumentType");
                    if (rcbDocumentType.get_value() != "All")
                        rcbDocumentType.findItemByText("All").select();
                    $telerik.findElement(filterRow[0], "amount").value = "";
                    BindrgRepInvReceiptQuery();
                    return false;
                }


                function lnkQueryReciptShowHideFilter_OnClientClick(sender, args) {
                    if ($find("<%= rcbActiveGrp.ClientID %>").get_value() == "") {
                        alert("Please select a group");
                        return false;
                    }
                    if (sender.innerHTML == "Show Filter") {
                        $find("<%= rgRepInvReceiptQuery.ClientID %>").get_masterTableView().showFilterItem();
                        sender.innerHTML = "Hide Filter";
                        $telerik.findElement($find("<%= rgRepInvReceiptQuery.ClientID %>").get_element(), "lnkQueryReciptClearFilter").style.display = "";
                        rgRepInvReceiptQuery_OnGridCreated($find("<%= rgRepInvReceiptQuery.ClientID %>"), '');
                    }
                    else {
                        $find("<%= rgRepInvReceiptQuery.ClientID %>").get_masterTableView().hideFilterItem();
                        sender.innerHTML = "Show Filter";
                        $telerik.findElement($find("<%= rgRepInvReceiptQuery.ClientID %>").get_element(), "lnkQueryReciptClearFilter").style.display = "none";
                        ClearFilterQueryReceipt();
                    }
                    return false;
                }

                function imgQueryReceiptRefresh_OnClientClick(sender, args) {
                    if ($find("<%= rcbActiveGrp.ClientID %>").get_value() == "") {
                        alert("Please select a group");
                    }
                    else {
                        BindrgRepInvReceiptQuery();
                    }
                    return false;
                }

                function BindrgRepInvReceiptQuery() {
                    if ($find("<%= rcbActiveGrp.ClientID %>").get_value() == "") {
                        alert("Please select a group");
                        return false;
                    }
                    $find("<%= ralpInvoiceReceipts.ClientID%>").show("<%= tblInvReceipts.ClientID%>");
                    var rgRepInvReceiptQuery = $find("<%= rgRepInvReceiptQuery.ClientID%>").get_masterTableView();
                    PageMethods.GetQueryreceipts($find("<%= rcbActiveGrp.ClientID %>").get_value(), rgRepInvReceiptQuery.get_currentPageIndex(), rgRepInvReceiptQuery.get_pageSize(), rgRepInvReceiptQuery.get_sortExpressions().toString(), rgRepInvReceiptQuery.get_filterExpressions().toList(), GetQueryreceiptsSuccess, GetQueryreceiptsFailure);

                }


                function GetQueryreceiptsSuccess(QueryRecList) {
                    var rgRepInvReceiptQuery = $find("<%= rgRepInvReceiptQuery.ClientID%>").get_masterTableView();
                    if (QueryRecList.length > 0) {
                        if (QueryRecList[0].errMsg == "SUCCESS") {
                            rgRepInvReceiptQuery.set_virtualItemCount(QueryRecList[0].rows_count);
                            rgRepInvReceiptQuery.clearSelectedItems();
                            rgRepInvReceiptQuery.set_dataSource(QueryRecList);
                            rgRepInvReceiptQuery.dataBind();
                            rgRepInvReceiptQuery_OnGridCreated($find("<%= rgRepInvReceiptQuery.ClientID%>"), '');
                            if (rgRepInvReceiptQuery.get_selectedItems().length == 0)
                                rgRepInvReceiptQuery.selectItem(rgRepInvReceiptQuery.get_dataItems()[0].get_element());
                        }
                        else {
                            alert(QueryRecList[0].errMsg);
                        }
                    }
                    else {
                        BindEmptyrgRepInvReceiptQuery();
                    }
                    $find("<%= ralpInvoiceReceipts.ClientID%>").hide("<%= tblInvReceipts.ClientID%>");
                    return false;
                }

                function GetQueryreceiptsFailure(QueryRecList) {
                    $find("<%= ralpInvoiceReceipts.ClientID%>").hide("<%= tblInvReceipts.ClientID%>");
                    alert(QueryRecList.get_message());
                    return false;
                }


                function BindEmptyrgRepInvReceiptQuery() {
                    var rgRepInvReceiptQuery = $find("<%= rgRepInvReceiptQuery.ClientID %>").get_masterTableView();
                    rgRepInvReceiptQuery.clearSelectedItems();
                    rgRepInvReceiptQuery.set_virtualItemCount(0);
                    rgRepInvReceiptQuery.set_dataSource(new Array());
                    rgRepInvReceiptQuery.dataBind();
                    BindEmptyQueryApplied();
                    rgRepInvReceiptQuery_OnGridCreated($find("<%= rgRepInvReceiptQuery.ClientID %>"), '');
                }

                function lnkGetInvoiceReceipts_OnClientClicking(sender, args) {
                    if ($find("<%= rcbActiveGrp.ClientID %>").get_value() == "") {
                        alert("Please select a group");
                        return false;
                    }

                    BindrgRepInvReceiptQuery();

                    return false;
                }

                function rgRepInvReceiptQuery_OnkeyDown(sender, event) {
                    if (event.keyCode == 119) {
                        event.preventDefault();

                        if (document.activeElement.className == "riTextBox riFocused riHover")
                            document.activeElement.control.get_element().blur();
                        if (document.activeElement.className == "rgFilterBox")
                            document.activeElement.blur();

                        if ($find("<%= rcbActiveGrp.ClientID %>").get_value() == "") {
                            alert("Please select a group");
                            return false;
                        }

                        setTimeout(function () {
                            BindrgRepInvReceiptQuery();
                            return false;

                        }, 50);
                    }
                    return false;
                }

                function rgRepAppiedInvQuery_OnGridCreated(sender, args) {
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
                    var scrollArea = $find("<%= rgRepAppiedInvQuery.ClientID %>").GridDataDiv;
                    var provdecidedHt = browserWinHeight * 0.2;

                    if (scrollArea != null) {
                        var dataHeight = $find("<%= rgRepAppiedInvQuery.ClientID %>").get_masterTableView().get_element().clientHeight;
                        if (provdecidedHt > dataHeight) {
                            scrollArea.style.height = dataHeight + "px";
                            $find("<%= rgRepAppiedInvQuery.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                            $find("<%= rgRepAppiedInvQuery.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }

                        else {
                            scrollArea.style.height = provdecidedHt + "px";
                            $find("<%= rgRepAppiedInvQuery.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                            $find("<%= rgRepAppiedInvQuery.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }
                    }
                }

                function BindQueryApplied() {
                    $find("<%= ralpInvoiceReceipts.ClientID%>").show("<%= tblInvReceipts.ClientID%>");
                    var masterTableView = $find("<%= rgRepInvReceiptQuery.ClientID %>").get_masterTableView();
                    if (masterTableView != null) {
                        var repr_recp_id = masterTableView.get_selectedItems()[0].getDataKeyValue("repr_recp_id");
                        if (repr_recp_id == null) {
                            repr_recp_id = "";
                        }
                        var rgRepAppiedInvQuery = $find("<%= rgRepAppiedInvQuery.ClientID%>").get_masterTableView();
                        PageMethods.GetQueryApplied(repr_recp_id, rgRepAppiedInvQuery.get_currentPageIndex(), rgRepAppiedInvQuery.get_pageSize(), rgRepAppiedInvQuery.get_sortExpressions().toString(), rgRepAppiedInvQuery.get_filterExpressions().toList(), GetQueryAppliedSuccess, GetQueryAppliedFailure);
                    }
                    return false;
                }


                function GetQueryAppliedSuccess(QueryAppList) {
                    var rgRepAppiedInvQuery = $find("<%= rgRepAppiedInvQuery.ClientID%>").get_masterTableView();
                    if (QueryAppList.length > 0) {
                        if (QueryAppList[0].errMsg == "SUCCESS") {
                            rgRepAppiedInvQuery.set_virtualItemCount(QueryAppList[0].rows_count);
                            rgRepAppiedInvQuery.clearSelectedItems();
                            rgRepAppiedInvQuery.set_dataSource(QueryAppList);
                            rgRepAppiedInvQuery.dataBind();
                            rgRepAppiedInvQuery_OnGridCreated($find("<%= rgRepAppiedInvQuery.ClientID%>"), '');
                            if (rgRepAppiedInvQuery.get_selectedItems().length == 0)
                                rgRepAppiedInvQuery.selectItem(rgRepAppiedInvQuery.get_dataItems()[0].get_element());
                        }

                        else {
                            alert(QueryAppList[0].errMsg);
                        }
                    }
                    else {
                        BindEmptyQueryApplied();
                    }
                    $find("<%= ralpInvoiceReceipts.ClientID%>").hide("<%=tblInvReceipts.ClientID%>");
                }

                function GetQueryAppliedFailure(QueryAppList) {
                    $find("<%= ralpInvoiceReceipts.ClientID%>").hide("<%= tblInvReceipts.ClientID%>");
                    alert(QueryAppList.get_message());
                }

                function BindEmptyQueryApplied() {
                    var rgRepAppiedInvQuery = $find("<%= rgRepAppiedInvQuery.ClientID %>").get_masterTableView();
                    rgRepAppiedInvQuery.clearSelectedItems();
                    rgRepAppiedInvQuery.set_virtualItemCount(0);
                    rgRepAppiedInvQuery.set_dataSource(new Array());
                    rgRepAppiedInvQuery.dataBind();
                    rgRepAppiedInvQuery_OnGridCreated($find("<%= rgRepAppiedInvQuery.ClientID %>"), '');
                }

                function lnkRepAppShowHideFilter_OnClientClick(sender, args) {
                    if ($find("<%= rcbActiveGrp.ClientID %>").get_value() == "") {
                        alert("Please select a group");
                        return false;
                    }
                    if ($find("<%= rgRepInvReceiptQuery.ClientID %>").get_masterTableView().get_selectedItems().length != 0) {
                        if (sender.innerHTML == "Show Filter") {
                            $find("<%= rgRepAppiedInvQuery.ClientID %>").get_masterTableView().showFilterItem();
                            sender.innerHTML = "Hide Filter";
                            $telerik.findElement($find("<%= rgRepAppiedInvQuery.ClientID %>").get_element(), "lnkRepAppClearFilter").style.display = "";
                            rgRepAppiedInvQuery_OnGridCreated($find("<%= rgRepAppiedInvQuery.ClientID %>"), '');
                        }
                        else {
                            $find("<%= rgRepAppiedInvQuery.ClientID %>").get_masterTableView().hideFilterItem();
                            sender.innerHTML = "Show Filter";
                            $telerik.findElement($find("<%= rgRepAppiedInvQuery.ClientID %>").get_element(), "lnkRepAppClearFilter").style.display = "none";
                            ClearFilterQueryApplied();
                        }
                    }
                    return false;
                }


                function lnkRepAppClearFilter_OnClientClick(sender, args) {
                    ClearFilterQueryApplied();
                    return false;
                }

                function ClearFilterQueryApplied(sender, args) {
                    var rgRepAppiedInvQuery = $find("<%= rgRepAppiedInvQuery.ClientID %>");
                    var filterRow = $telerik.$(rgRepAppiedInvQuery.get_element()).find(".rgFilterRow");
                    rgRepAppiedInvQuery.get_masterTableView().get_filterExpressions().clear();
                    $telerik.findElement(filterRow[0], "repr_inv_id").value = "";
                    $telerik.findElement(filterRow[0], "total_amount").value = "";
                    $telerik.findElement(filterRow[0], "applied_amount").value = "";
                    $telerik.findElement(filterRow[0], "rdpAppliedDate").value = "";
                    $telerik.findControl(filterRow[0], "rdpAppliedDate").clear();
                    $telerik.findElement(filterRow[0], "open_amount").value = "";
                    $telerik.findElement(filterRow[0], "writeoff_amount").value = "";
                    $telerik.findElement(filterRow[0], "writeoff_memo").value = "";
                    BindQueryApplied();
                    return false;
                }

                function imgRepAppRefresh_OnClientClick(sender, args) {
                    if ($find("<%= rcbActiveGrp.ClientID %>").get_value() == "") {
                        alert("Please select a group");
                        return false;
                    }
                    if ($find("<%= rgRepInvReceiptQuery.ClientID %>").get_masterTableView().get_selectedItems().length != 0) {
                        BindQueryApplied();
                    }
                    else {
                        BindEmptyQueryApplied();
                    }
                    return false;
                }

                function rgRepAppiedInvQuery_OnCommand(sender, args) {
                    args.set_cancel(true);
                    if ($find("<%= rcbActiveGrp.ClientID %>").get_value() == "") {
                        alert("Please select a group");
                        return false;
                    }
                    if (args.get_commandName() == "Sort" || args.get_commandName() == "Page" || args.get_commandName() == "PageSize") {
                        BindQueryApplied();

                    }
                    return false;
                }

                function rgRepAppiedInvQuery_OnkeyDown(sender, event) {
                    if (event.keyCode == 119) {
                        event.preventDefault();

                        if (document.activeElement.className == "riTextBox riFocused riHover")
                            document.activeElement.control.get_element().blur();
                        if (document.activeElement.className == "rgFilterBox")
                            document.activeElement.blur();

                        if ($find("<%= rcbActiveGrp.ClientID %>").get_value() == "") {
                            alert("Please select a group");
                            return false;
                        }
                        setTimeout(function () {

                            BindQueryApplied();


                        }, 50);
                    }
                    return false;
                }

                function lnkGetAppliedInvoices_OnClientClicking(sender, args) {
                    if ($find("<%= rcbActiveGrp.ClientID %>").get_value() == "") {
                        alert("Please select a group");
                        return false;
                    }

                    BindQueryApplied();
                    return false;

                }

            </script>
        </telerik:RadScriptBlock>
        <telerik:RadScriptBlock ID="rsbQueryInvoice" runat="server">
            <script type="text/javascript">
                var selcheckbox = "N";
                //Applied Invoice - Begin
                function rgQueryInvApplied_OnCommand(sender, args) {
                    args.set_cancel(true);
                    if ($find("<%= rcbActGrp.ClientID %>").get_value() == "") {
                        alert("Please select a group");
                        return false;
                    }
                    if (args.get_commandName() == "Sort" || args.get_commandName() == "PageSize" || args.get_commandName() == "Page" || args.get_commandName() == "Filter") {
                        BindrgQueryInvApplied();
                    }
                    return false;
                }

                function rcbActGroup_OnClientSelectedIndexChanged(sender, args) {
                    if (sender.get_value() != "") {
                        $find("<%= rtbActGrp.ClientID %>").set_value(sender.get_selectedItem().get_attributes().getAttribute("name"));
                        BindrgQueryInvApplied();
                    }
                }

                function rcbActGrp_OnClientDropDownClosed(sender, args) {
                    if (sender.get_value() == "") {
                        $find("<%= rtbActGrp.ClientID %>").set_value("");
                        BindEmptyrgQueryInvApplied();
                    }
                }

                function cbShowAll_onclick(sender) {
                    if ($find("<%= rtbActGrp.ClientID %>").get_value() == "") {
                        alert("Please select a group");
                        return false;
                    }
                    else {
                        BindrgQueryInvApplied();
                    }
                }

                function BindrgQueryInvApplied() {
                    if ($find("<%= rcbActGrp.ClientID %>").get_value() == "") {
                        alert("Please select a group");
                        return false;
                    }
                    $find("<%= ralpInvoiceReceipts.ClientID %>").show("<%= tblQueryInvoice.ClientID %>");
                    var masterTableView = $find("<%= rgQueryInvApplied.ClientID %>").get_masterTableView();
                    if ($telerik.findElement($find("<%= rgQueryInvApplied.ClientID %>").get_element(), "cbShowAll").checked == true) {
                        var flag = "Y";
                    }
                    else {
                        var flag = "N";
                    }
                    PageMethods.GetQueryInvoiceApplied($find("<%= rcbActGrp.ClientID %>").get_value(), flag, masterTableView.get_currentPageIndex(), masterTableView.get_pageSize(),
                        masterTableView.get_sortExpressions().toString(), masterTableView.get_filterExpressions().toList(),
                        GetQueryInvoiceAppliedSuccess, GetQueryInvoiceAppliedFailure);
                }

                function GetQueryInvoiceAppliedSuccess(Result) {
                    var masterTableView = $find("<%= rgQueryInvApplied.ClientID %>").get_masterTableView();
                    if (Result.length > 0) {
                        if (Result[0].ErrMsg == "SUCCESS") {
                            masterTableView.set_virtualItemCount(Result[0].RowCount);
                            masterTableView.set_dataSource(Result);
                            masterTableView.clearSelectedItems();
                            masterTableView.dataBind();
                            $find("<%= ralpInvoiceReceipts.ClientID %>").hide("<%= tblQueryInvoice.ClientID %>");
                            if (masterTableView.get_selectedItems().length == 0)
                                masterTableView.selectItem(masterTableView.get_dataItems()[0].get_element());
                        }
                        else {
                            $find("<%= ralpInvoiceReceipts.ClientID %>").hide("<%= tblQueryInvoice.ClientID %>");
                            alert(Result[0].ErrMsg);
                            return false;
                        }
                    }
                    else {
                        BindEmptyrgQueryInvApplied();
                    }
                    $find("<%= ralpInvoiceReceipts.ClientID %>").hide("<%= tblQueryInvoice.ClientID %>");
                    rgQueryInvApplied_OnGridCreated($find("<%= rgQueryInvApplied.ClientID %>"), '');
                    return false;
                }

                function GetQueryInvoiceAppliedFailure(Result) {
                    $find("<%= ralpInvoiceReceipts.ClientID %>").hide("<%= tblQueryInvoice.ClientID %>");
                    alert(Result.get_message());
                    return false;
                }

                function rgQueryInvApplied_OnGridCreated(sender, args) {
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
                    var scrollArea = $find("<%= rgQueryInvApplied.ClientID %>").GridDataDiv;
                    var provdecidedHt = browserWinHeight * 0.25;

                    if (scrollArea != null) {
                        var dataHeight = $find("<%= rgQueryInvApplied.ClientID %>").get_masterTableView().get_element().clientHeight;
                        if (provdecidedHt > dataHeight) {
                            scrollArea.style.height = dataHeight + "px";
                            $find("<%= rgQueryInvApplied.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                            $find("<%= rgQueryInvApplied.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }
                        else {
                            scrollArea.style.height = provdecidedHt + "px";
                            $find("<%= rgQueryInvApplied.ClientID %>").GridHeaderDiv.style.marginRight = "17px";
                            $find("<%= rgQueryInvApplied.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }
                    }
                }

                function BindEmptyrgQueryInvApplied() {
                    var masterTableView = $find("<%= rgQueryInvApplied.ClientID%>").get_masterTableView();
                    masterTableView.clearSelectedItems();
                    masterTableView.set_virtualItemCount(0);
                    masterTableView.set_dataSource(new Array());
                    masterTableView.dataBind();
                    BindEmptyrgQueryInvReceipts();
                    rgQueryInvApplied_OnGridCreated($find("<%= rgQueryInvApplied.ClientID%>"), '');
                }             

                function rgQueryInvApplied_OnRowDataBound(sender, args) {
                    var masterTableView = sender.get_masterTableView();
                    var lnkView = args.get_item().findElement("lnkView");
                    if (lnkView != null) {
                        args.get_item().findElement("lnkView").style.cursor = "";
                        args.get_item().findElement("lnkView").style.textDecoration = "underline";
                        args.get_item().findElement("lnkView").style.color = "blue";
                    }
                    var lnkDetails = args.get_item().findElement("lnkDetails");
                    if (lnkDetails != null) {
                        args.get_item().findElement("lnkDetails").style.cursor = "";
                        args.get_item().findElement("lnkDetails").style.textDecoration = "underline";
                        args.get_item().findElement("lnkDetails").style.color = "blue";
                    }

                    var applied_amount = args.get_dataItem()["applied_amount"];
                    var writeoff_amount = args.get_dataItem()["writeoff_amount"];
                    var status = args.get_dataItem()["status"];                   
                }

                function rgQueryInvApplied_OnRowSelected(sender, args) {
                    BindrgQueryInvReceipts();
                }

                //View Link
                function lnkView_OnClientClick(sender) {
                    var rgQueryInvApplied = $find("<%= rgQueryInvApplied.ClientID %>").get_masterTableView();
                    var rowindex = sender.parentNode.parentNode.rowIndex;
                    if (rgQueryInvApplied.get_selectedItems()[0].get_itemIndex() != rowindex - 1) {
                        if (rgQueryInvApplied.get_dataItems().length > 0) {
                            rgQueryInvApplied.clearSelectedItems();
                            rgQueryInvApplied.selectItem(rowindex - 1);
                        }
                    } 

                    $find("<%= ralpInvoiceReceipts.ClientID %>").show("<%= tblQueryInvoice.ClientID %>");
                    var RepinvId = $find("<%= rgQueryInvApplied.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("repr_inv_id");
                    var Param = "+P_REPR_INV_ID=" + RepinvId;
                    var destFileName = "RepricingInvoice";
                    var destFileFormat = "pdf";
                    PageMethods.RunRepricingReport(Param, destFileFormat, destFileName, RunReportSuccess, RunReportFailure);
                    return false;
                }

                function lnkDetails_OnClientClick(sender) {
                    var rgQueryInvApplied = $find("<%= rgQueryInvApplied.ClientID %>").get_masterTableView();
                    var rowindex = sender.parentNode.parentNode.rowIndex;
                    if (rgQueryInvApplied.get_selectedItems()[0].get_itemIndex() != rowindex - 1) {
                        if (rgQueryInvApplied.get_dataItems().length > 0) {
                            rgQueryInvApplied.clearSelectedItems();
                            rgQueryInvApplied.selectItem(rowindex - 1);
                        }
                    }

                    $find("<%= ralpInvoiceReceipts.ClientID %>").show("<%= tblQueryInvoice.ClientID %>");
                    var RepinvId = $find("<%= rgQueryInvApplied.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("repr_inv_id");
                    var Param = "+P_REPR_INV_ID=" + RepinvId;
                    var destFileFormat = "xlsx";
                    var destFileName = "RepricingDetailsXls";
                    PageMethods.RunRepricingReport(Param, destFileFormat, destFileName, RunReportSuccess, RunReportFailure);
                    return false;
                }

                function RunReportSuccess(retVal) {
                    if (retVal.split("|")[0] == "SUCCESS") {
                        document.getElementById("<%= hfParam.ClientID %>").value = retVal.split("|")[1];
                        $find("<%=rbFile.ClientID %>").click();
                    }
                    else {
                        alert(retVal.split("|")[0]);
                        return false;
                    }
                    $find("<%= ralpInvoiceReceipts.ClientID %>").hide("<%= tblQueryInvoice.ClientID %>");
                }

                function RunReportFailure(retVal) {
                    $find("<%= ralpInvoiceReceipts.ClientID %>").hide("<%= tblQueryInvoice.ClientID %>");
                    alert(retVal.get_message());
                }

                function onRequestStart(sender, args) {
                    args.set_enableAjax(false);
                }

                function lnkGetAppRecord_OnClientClick(sender) {
                    if ($find("<%= rcbActGrp.ClientID %>").get_value() == "") {
                        alert("Please select a group");
                        return false;
                    }
                    BindrgQueryInvApplied();
                    return false;

                }

                function AppgridKeyDown(evt) {
                    if (evt.keyCode == 119) {
                        if (document.activeElement.className == "riTextBox riFocused riHover")
                            document.activeElement.control.get_element().blur();
                        if (document.activeElement.className == "rgFilterBox")
                            document.activeElement.blur();

                        if ($find("<%= rcbActGrp.ClientID %>").get_value() == "") {
                            alert("Please select a group");
                            return false;
                        }
                        setTimeout(function () {
                            BindrgQueryInvApplied();

                        }, 50);
                    }
                }

                function imgAppRefresh_OnClientClick(sender) {
                    if ($find("<%= rcbActGrp.ClientID %>").get_value() == "") {
                        alert("Please select a group");
                    }
                    else {
                        BindrgQueryInvApplied();
                    }

                    return false;
                }

                function lnkAppShowHideFilter_OnClientClick(sender) {
                    if ($find("<%= rcbActGrp.ClientID %>").get_value() == "") {
                        alert("Please select a group");
                        return false;
                    }
                    if (sender.innerHTML == "Show Filter") {
                        $find("<%= rgQueryInvApplied.ClientID %>").get_masterTableView().showFilterItem();
                        sender.innerHTML = "Hide Filter";
                        $telerik.findElement($find("<%= rgQueryInvApplied.ClientID %>").get_element(), "lnkAppClearFilter").style.display = "";
                    }
                    else {
                        $find("<%= rgQueryInvApplied.ClientID %>").get_masterTableView().hideFilterItem();
                        sender.innerHTML = "Show Filter";
                        $telerik.findElement($find("<%= rgQueryInvApplied.ClientID %>").get_element(), "lnkAppClearFilter").style.display = "none";
                        lnkAppClearFilter();
                    }
                    rgQueryInvApplied_OnGridCreated($find("<%= rgQueryInvApplied.ClientID %>"), '');
                    return false;
                }

                function lnkAppClearFilter_OnClientClick(sender, args) {
                    lnkAppClearFilter();
                    return false;
                }

                function lnkAppClearFilter() {
                    var rgQueryInvApplied = $find("<%= rgQueryInvApplied.ClientID %>");
                    var filterRow = $telerik.$(rgQueryInvApplied.get_element()).find(".rgFilterRow");
                    $telerik.findElement(filterRow[0], "repr_inv_id").value = "";
                    $telerik.findElement(filterRow[0], "rdpInvDate").value = "";
                    $telerik.findControl(filterRow[0], "rdpInvDate").clear();
                    var rcbstatus = $telerik.findControl(filterRow[0], "rcbstatus");
                    if (rcbstatus.get_value() != "ALL")
                        rcbstatus.findItemByText("ALL").select();
                    $telerik.findElement(filterRow[0], "total_amount").value = "";
                    $telerik.findElement(filterRow[0], "writeoff_amount").value = "";
                    $telerik.findElement(filterRow[0], "writeoff_memo").value = "";
                    $telerik.findElement(filterRow[0], "applied_amount").value = "";
                    $telerik.findElement(filterRow[0], "open_amount").value = "";
                    $telerik.findElement(filterRow[0], "cancel_reason").value = "";
                    $telerik.findElement(filterRow[0], "last_updated_by").value = "";
                    rgQueryInvApplied.get_masterTableView().get_filterExpressions().clear();
                    BindrgQueryInvApplied();
                    return false;
                }

                //Applied Invoice - End

                // QueryInvoiceReceipts
                function rgQueryInvReceipts_OnCommand(sender, args) {
                    args.set_cancel(true);
                    if ($find("<%= rcbActGrp.ClientID %>").get_value() == "") {
                        alert("Please select a group");
                        return false;
                    }
                    if ($find("<%= rgQueryInvReceipts.ClientID %>").get_masterTableView().get_selectedItems().length != 0) {
                        if (args.get_commandName() == "Sort" || args.get_commandName() == "PageSize" || args.get_commandName() == "Page") {
                            BindrgQueryInvReceipts();
                        }
                    }
                    return false;
                }

                function rgQueryInvReceipts_OnRowDataBound(sender, args) {

                    if (args.get_item().findElement("imgbtnReprAttach") != null) {
                        args.get_item().findElement("imgbtnReprAttach").setAttribute("repr_recp_id", args.get_dataItem()["repr_recp_id"]);
                    }
                }

                function rgQueryInvReceipts_OnGridCreated(sender, args) {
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
                    var scrollArea = $find("<%= rgQueryInvReceipts.ClientID %>").GridDataDiv;
                    var provdecidedHt = browserWinHeight * 0.2;

                    if (scrollArea != null) {
                        var dataHeight = $find("<%= rgQueryInvReceipts.ClientID %>").get_masterTableView().get_element().clientHeight;
                        if (provdecidedHt > dataHeight) {
                            scrollArea.style.height = dataHeight + "px";
                            $find("<%= rgQueryInvReceipts.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                            $find("<%= rgQueryInvReceipts.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }

                        else {
                            scrollArea.style.height = provdecidedHt + "px";
                            $find("<%= rgQueryInvReceipts.ClientID %>").GridHeaderDiv.style.marginRight = "17px";
                            $find("<%= rgQueryInvReceipts.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }
                    }
                }

                function BindrgQueryInvReceipts() {
                    if ($find("<%= rcbActGrp.ClientID %>").get_value() == "") {
                        alert("Please select a group");
                        return false;
                    }
                    $find("<%= ralpInvoiceReceipts.ClientID %>").show("<%= tblQueryInvoice.ClientID %>");
                    var masterTableView = $find("<%= rgQueryInvReceipts.ClientID %>").get_masterTableView();
                    if ($find("<%=rgQueryInvApplied.ClientID %>").get_masterTableView().get_dataItems().length > 0) {
                        var repr_inv_id = $find("<%=rgQueryInvApplied.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("repr_inv_id");
                        if (repr_inv_id != null) {
                            PageMethods.GetQueryInvoiceReceipts(repr_inv_id, masterTableView.get_currentPageIndex(), masterTableView.get_pageSize(), masterTableView.get_sortExpressions().toString(), masterTableView.get_filterExpressions().toList(),
                                GetQueryInvoiceReceiptsSuccess, GetQueryInvoiceReceiptsFailure);
                        }
                    }
                    return false;
                }

                function GetQueryInvoiceReceiptsSuccess(Result) {
                    var masterTableView = $find("<%= rgQueryInvReceipts.ClientID %>").get_masterTableView();
                    if (Result.length > 0) {
                        if (Result[0].ErrMsg == "SUCCESS") {
                            masterTableView.set_virtualItemCount(Result[0].RowCount);
                            masterTableView.set_dataSource(Result);
                            masterTableView.clearSelectedItems();
                            masterTableView.dataBind();
                            if (masterTableView.get_selectedItems().length == 0)
                                masterTableView.selectItem(masterTableView.get_dataItems()[0].get_element());
                        }
                        else {
                            $find("<%= ralpInvoiceReceipts.ClientID %>").hide("<%= tblQueryInvoice.ClientID %>");
                            alert(Result[0].ErrMsg);
                            return false;
                        }
                    }
                    else {
                        BindEmptyrgQueryInvReceipts();
                    }
                    $find("<%= ralpInvoiceReceipts.ClientID %>").hide("<%= tblQueryInvoice.ClientID %>");
                    rgQueryInvReceipts_OnGridCreated($find("<%= rgQueryInvReceipts.ClientID %>"), '');
                    return false;
                }

                function GetQueryInvoiceReceiptsFailure(Result) {
                    $find("<%= ralpInvoiceReceipts.ClientID %>").hide("<%= tblQueryInvoice.ClientID %>");
                    alert(Result.get_message());
                    return false;
                }

                function BindEmptyrgQueryInvReceipts() {
                    var masterTableView = $find("<%= rgQueryInvReceipts.ClientID%>").get_masterTableView();
                    masterTableView.clearSelectedItems();
                    masterTableView.set_virtualItemCount(0);
                    masterTableView.set_dataSource(new Array());
                    masterTableView.dataBind();
                    rgQueryInvReceipts_OnGridCreated($find("<%= rgQueryInvReceipts.ClientID%>"), '');
                }

                function lnkGetRecRecord_OnClientClick(sender) {
                    if ($find("<%= rcbActGrp.ClientID %>").get_value() == "") {
                        alert("Please select a group");
                        return false;
                    }
                    BindrgQueryInvReceipts();
                    return false;


                }

                function RecgridKeyDown(evt) {
                    if (evt.keyCode == 119) {

                        if (document.activeElement.className == "riTextBox riFocused riHover")
                            document.activeElement.control.get_element().blur();
                        if (document.activeElement.className == "rgFilterBox")
                            document.activeElement.blur();

                        if ($find("<%= rcbActGrp.ClientID %>").get_value() == "") {
                            alert("Please select a group");
                            return false;
                        }
                        setTimeout(function () {
                            BindrgQueryInvReceipts();

                        }, 70);
                    }
                }

                function imgRecRefresh_OnClientClick(sender) {
                    if ($find("<%= rcbActGrp.ClientID %>").get_value() == "") {
                        alert("Please select a group");
                        return false;
                    }
                    if ($find("<%= rgQueryInvReceipts.ClientID %>").get_masterTableView().get_selectedItems().length != 0) {
                        BindrgQueryInvReceipts();
                    }
                    else {
                        BindEmptyrgQueryInvReceipts();
                    }
                    return false;
                }

                function lnkRecShowHideFilter_OnClientClick(sender) {
                    if ($find("<%= rcbActGrp.ClientID %>").get_value() == "") {
                        alert("Please select a group");
                        return false;
                    }
                    if ($find("<%= rgQueryInvApplied.ClientID %>").get_masterTableView().get_selectedItems().length != 0) {
                        if (sender.innerHTML == "Show Filter") {
                            $find("<%= rgQueryInvReceipts.ClientID %>").get_masterTableView().showFilterItem();
                            sender.innerHTML = "Hide Filter";
                            $telerik.findElement($find("<%= rgQueryInvReceipts.ClientID %>").get_element(), "lnkRecClearFilter").style.display = "";
                        }
                        else {
                            $find("<%= rgQueryInvReceipts.ClientID %>").get_masterTableView().hideFilterItem();
                            sender.innerHTML = "Show Filter";
                            $telerik.findElement($find("<%= rgQueryInvReceipts.ClientID %>").get_element(), "lnkRecClearFilter").style.display = "none";
                            lnkRecClearFilter();
                        }
                    }
                    return false;
                }

                function lnkRecClearFilter_OnClientClick(sender, args) {
                    lnkRecClearFilter();
                    return false;
                }

                function lnkRecClearFilter() {
                    var rgQueryInvReceipts = $find("<%= rgQueryInvReceipts.ClientID %>");
                    var filterRow = $telerik.$(rgQueryInvReceipts.get_element()).find(".rgFilterRow");
                    var document_num = $telerik.findElement(filterRow[0], "document_num").value = "";
                    var batch_date = $telerik.findElement(filterRow[0], "batch_date").value = "";
                    var rcbPaymentType = $telerik.findControl(filterRow[0], "rcbPaymentType");
                    if (rcbPaymentType.get_value() != "ALL")
                        rcbPaymentType.findItemByText("ALL").select();
                    var applied_amount = $telerik.findElement(filterRow[0], "applied_amount").value = "";

                    rgQueryInvReceipts.get_masterTableView().get_filterExpressions().clear();
                    BindrgQueryInvReceipts();

                }

            </script>
        </telerik:RadScriptBlock>
        <telerik:RadScriptBlock ID="rsbCancelInvoice" runat="server">
            <script type="text/javascript">
                var selcheckbox = "N";
                function rgCancelInvoice_OnCommand(sender, args) {
                    args.set_cancel(true);
                    if ($find("<%= rcbCancelInvoiceGrp.ClientID %>").get_value() == "") {
                        alert("Please select a group");
                        return false;
                    }
                    if (args.get_commandName() == "Sort" || args.get_commandName() == "PageSize" || args.get_commandName() == "Page") {
                        BindrgCancelInvoice();
                    }
                    return false;
                }

                function rcbCancelInvoiceGrp_OnClientSelectedIndexChanged(sender, args) {
                    if (sender.get_value() != "") {
                        $find("<%= rtbCancelInvoiceGrp.ClientID %>").set_value(sender.get_selectedItem().get_attributes().getAttribute("name"));
                        BindrgCancelInvoice();
                    }
                }

                function rcbCancelInvoiceGrp_OnClientDropDownClosed(sender, args) {
                    if (sender.get_value() == "") {
                        $find("<%= rtbCancelInvoiceGrp.ClientID %>").set_value("");
                        BindEmptyrgCancelInvoice();
                    }
                }
                function rwCancelInvoice_OnClientClose(sender, args) {
                    ValidatorEnable(document.getElementById("<%= rfvCancelReason.ClientID %>"), false);
                    $find("<%= rwCancelInvoice.ClientID %>").close();
                }

                function rbCancelReason_OnClientClicking(sender, args) {
                    ValidatorEnable(document.getElementById("<%= rfvCancelReason.ClientID %>"), false);
                    $find("<%= rtbCancelReason.ClientID %>").clear();
                    $find("<%= rwCancelInvoice.ClientID %>").close();
                }

                function rwOnclientshow(sender) {
                    $find("<%= rtbCancelReason.ClientID%>").focus();
                }

                function rbSaveReason_OnClientClicking(sender, args) {
                    ValidatorEnable(document.getElementById("<%= rfvCancelReason.ClientID %>"), true);
                    if (!Page_ClientValidate("vgCancelReprInvoiceValidation")) {
                        args.set_cancel(true);
                        return false;
                    }
                    var RepInvID = "";
                    var rgCancelInvoice = $find("<%= rgCancelInvoice.ClientID%>").get_masterTableView();
                    var itemCount = rgCancelInvoice.get_dataItems().length;
                    if (!$telerik.findElement($find("<%= rgCancelInvoice.ClientID%>").get_element(), "SelSelectCheckBox").checked || rgCancelInvoice.get_filterExpressions().toList() != "") {
                        for (itemIndex = 0; itemIndex < itemCount; itemIndex++) {
                            var applied_amount = rgCancelInvoice.getCellByColumnUniqueName(rgCancelInvoice.get_dataItems()[itemIndex], "applied_amount").innerHTML;
                            var writeoff_amount = rgCancelInvoice.getCellByColumnUniqueName(rgCancelInvoice.get_dataItems()[itemIndex], "writeoff_amount").innerHTML;
                            var status = rgCancelInvoice.getCellByColumnUniqueName(rgCancelInvoice.get_dataItems()[itemIndex], "status").innerHTML;
                            var cancelreason = $find("<%= rtbCancelReason.ClientID %>").get_value();
                            if (rgCancelInvoice.get_dataItems()[itemIndex].get_selected() == true) {
                                if ((applied_amount == 0.00) && (writeoff_amount == 0.00) && (status != "CANCELLED")) {
                                    if (RepInvID == "") {
                                        RepInvID = rgCancelInvoice.get_dataItems()[itemIndex].getDataKeyValue("repr_inv_id");
                                    }
                                    else {
                                        RepInvID = RepInvID + "," + rgCancelInvoice.get_dataItems()[itemIndex].getDataKeyValue("repr_inv_id");
                                    }
                                }
                            }
                        }
                        $find("<%= ralpInvoiceReceipts.ClientID %>").show("<%= rpvCancelInvoice.ClientID %>");
                        PageMethods.CancelInvoices("N", RepInvID, "CANCELLED", cancelreason, CancelInvoicesSuccess, CancelInvoicesFailure);
                    }
                    return false;
                    $find("<%= rwCancelInvoice.ClientID %>").close();
                }

                function rbCancelInvoice_OnClientClicking(sender, args) {
                    var rgCancelInvoice = $find("<%= rgCancelInvoice.ClientID%>").get_masterTableView();
                    if ($find("<%= rtbCancelInvoiceGrp.ClientID %>").get_value() == "") {
                        alert("Please select a group");
                        args.set_cancel(true);
                        return false;
                    }
                    var selRecCount = rgCancelInvoice.get_selectedItems().length;
                    if (selRecCount > 0) {
                        for (itemIndex = 0; itemIndex < selRecCount; itemIndex++) {
                            if ($telerik.findElement(rgCancelInvoice.get_selectedItems()[itemIndex].get_element(), "SelSelectCheckBox").checked == true) {
                                break;
                            }
                            else {
                                if (selRecCount - 1 == itemIndex) {
                                    alert("Please select the checkbox for atleast one invoice");
                                    return false;
                                }
                            }
                        }
                    }
                    else {
                        alert("Please select the checkbox for atleast one invoice");
                        args.set_cancel(true);
                        return false;
                    }

                    $find("<%= rwCancelInvoice.ClientID %>").show();
                }

                function CancelInvoicesSuccess(result) {
                    $find("<%= ralpInvoiceReceipts.ClientID %>").hide("<%= rpvCancelInvoice.ClientID %>");
                    if (result.split("|")[0] == "SUCCESS") {
                        $find("<%= rwCancelInvoice.ClientID %>").close();
                        BindrgCancelInvoice();
                        return false;
                    }
                    else {
                        alert(result.split("|")[1]);
                    }
                }

                function CancelInvoicesFailure(result) {
                    $find("<%= ralpInvoiceReceipts.ClientID %>").hide("<%= rpvCancelInvoice.ClientID %>");
                    alert(result.split("|")[1]);
                }

                function cbCancelShowAll_onclick(sender) {
                    if ($find("<%= rtbCancelInvoiceGrp.ClientID %>").get_value() == "") {
                        alert("Please select a group");
                        return false;
                    }
                    else {
                        BindrgCancelInvoice();
                    }
                }

                function BindrgCancelInvoice() {
                    if ($find("<%= rcbCancelInvoiceGrp.ClientID %>").get_value() == "") {
                        alert("Please select a group");
                        return false;
                    }
                    $find("<%= ralpInvoiceReceipts.ClientID %>").show("<%= tblCancelInvoice.ClientID %>");
                    var masterTableView = $find("<%= rgCancelInvoice.ClientID %>").get_masterTableView();
                    if ($telerik.findElement($find("<%= rgCancelInvoice.ClientID %>").get_element(), "cbShowAll").checked == true) {
                        var flag = "Y";
                    }
                    else {
                        var flag = "N";
                    }
                    PageMethods.GetQueryInvoiceApplied($find("<%= rcbCancelInvoiceGrp.ClientID %>").get_value(), flag, masterTableView.get_currentPageIndex(), masterTableView.get_pageSize(),
                        masterTableView.get_sortExpressions().toString(), masterTableView.get_filterExpressions().toList(),
                        GetCancelInvoiceSuccess, GetCancelInvoiceFailure);
                }

                function GetCancelInvoiceSuccess(Result) {
                    var masterTableView = $find("<%= rgCancelInvoice.ClientID %>").get_masterTableView();
                    if (Result.length > 0) {
                        if (Result[0].ErrMsg == "SUCCESS") {
                            masterTableView.set_virtualItemCount(Result[0].RowCount);
                            masterTableView.set_dataSource(Result);
                            masterTableView.clearSelectedItems();
                            masterTableView.dataBind();
                            $find("<%= ralpInvoiceReceipts.ClientID %>").hide("<%= tblCancelInvoice.ClientID %>");
                            if (masterTableView.get_selectedItems().length == 0)
                                masterTableView.selectItem(masterTableView.get_dataItems()[0].get_element());
                        }
                        else {
                            $find("<%= ralpInvoiceReceipts.ClientID %>").hide("<%= tblCancelInvoice.ClientID %>");
                            alert(Result[0].ErrMsg);
                            return false;
                        }
                    }
                    else {
                        BindEmptyrgCancelInvoice();
                    }
                    $find("<%= ralpInvoiceReceipts.ClientID %>").hide("<%= tblCancelInvoice.ClientID %>");
                    rgCancelInvoice_OnGridCreated($find("<%= rgCancelInvoice.ClientID %>"), '');
                    return false;
                }

                function GetCancelInvoiceFailure(Result) {
                    $find("<%= ralpInvoiceReceipts.ClientID %>").hide("<%= tblCancelInvoice.ClientID %>");
                    alert(Result.get_message());
                    return false;
                }

                function rgCancelInvoice_OnGridCreated(sender, args) {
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
                    var scrollArea = $find("<%= rgCancelInvoice.ClientID %>").GridDataDiv;
                    var provdecidedHt = browserWinHeight * 0.2;

                    if (scrollArea != null) {
                        var dataHeight = $find("<%= rgCancelInvoice.ClientID %>").get_masterTableView().get_element().clientHeight;
                        if (provdecidedHt > dataHeight) {
                            scrollArea.style.height = dataHeight + "px";
                            $find("<%= rgCancelInvoice.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                            $find("<%= rgCancelInvoice.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }

                        else {
                            scrollArea.style.height = provdecidedHt + "px";
                            $find("<%= rgCancelInvoice.ClientID %>").GridHeaderDiv.style.marginRight = "17px";
                            $find("<%= rgCancelInvoice.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }
                    }
                }

                function BindEmptyrgCancelInvoice() {
                    var masterTableView = $find("<%= rgCancelInvoice.ClientID%>").get_masterTableView();
                    masterTableView.clearSelectedItems();
                    masterTableView.set_virtualItemCount(0);
                    masterTableView.set_dataSource(new Array());
                    masterTableView.dataBind();
                    BindEmptyrgCancelInvoiceReceipts();
                    rgCancelInvoice_OnGridCreated($find("<%= rgCancelInvoice.ClientID%>"), '');
                }

                function rgCancelInvoice_OnDataBound(sender, args) {
                    var rgCancelInvoice = $find("<%= rgCancelInvoice.ClientID%>");
                    var SelSelectCheckBox = $telerik.findElement(rgCancelInvoice.get_element(), "SelSelectCheckBox");
                    SelSelectCheckBox.setAttribute("onclick", "return SelSelectCheckBox_onclick(this)");
                }

                function SelSelectCheckBox_onclick(sender) {
                    if (sender.checked) {
                        selcheckbox = "Y";
                        $find("rgCancelInvoice").get_masterTableView().clearSelectedItems();
                        $find("rgCancelInvoice")._selectAllRows("rgCancelInvoice_ctl00", "", event);
                        BindEmptyrgCancelInvoiceReceipts();
                        selcheckbox = "N";
                    }
                    else {
                        $find("rgCancelInvoice").get_masterTableView().clearSelectedItems();
                    }
                }

                function rgCancelInvoice_OnRowDataBound(sender, args) {
                    var masterTableView = sender.get_masterTableView();
                    var lnkView = args.get_item().findElement("lnkView");
                    if (lnkView != null) {
                        args.get_item().findElement("lnkView").style.cursor = "";
                        args.get_item().findElement("lnkView").style.textDecoration = "underline";
                        args.get_item().findElement("lnkView").style.color = "blue";
                    }
                    var lnkDetails = args.get_item().findElement("lnkDetails");
                    if (lnkDetails != null) {
                        args.get_item().findElement("lnkDetails").style.cursor = "";
                        args.get_item().findElement("lnkDetails").style.textDecoration = "underline";
                        args.get_item().findElement("lnkDetails").style.color = "blue";
                    }

                    var applied_amount = args.get_dataItem()["applied_amount"];
                    var writeoff_amount = args.get_dataItem()["writeoff_amount"];
                    var status = args.get_dataItem()["status"];
                    if ((applied_amount != 0.00) || (writeoff_amount != 0.00) || (status == "CANCELLED")) {
                        args.get_item().findElement("SelSelectCheckBox").disabled = true;
                        args.get_item().findElement("SelSelectCheckBox").checked = false;

                    }
                    else {
                        args.get_item().findElement("SelSelectCheckBox").disabled = false;
                    }
                }

                function rgCancelInvoice_OnRowSelecting(sender, args) {
                    var masterTableView = $find("<%= rgCancelInvoice.ClientID%>").get_masterTableView();
                    var applied_amount = masterTableView.get_dataItems()[args.get_itemIndexHierarchical()].getDataKeyValue("applied_amount");
                    var writeoff_amount = masterTableView.get_dataItems()[args.get_itemIndexHierarchical()].getDataKeyValue("writeoff_amount");
                    var status = masterTableView.get_dataItems()[args.get_itemIndexHierarchical()].getDataKeyValue("status");
                    if (selcheckbox == "Y") {
                        if ((applied_amount != 0.00) || (writeoff_amount != 0.00) || (status == "CANCELLED")) {
                            args.set_cancel(true);
                        }
                        if ((masterTableView.get_dataItems().length - 1) == (args.get_itemIndexHierarchical())) {
                            $telerik.findElement($find("rgCancelInvoice").get_element(), "SelSelectCheckBox").checked = true;
                        }
                    }
                }

                function rgCancelInvoice_OnRowSelected(sender, args) {
                    var masterTableView = $find("<%= rgCancelInvoice.ClientID%>").get_masterTableView();
                    var applied_amount = masterTableView.get_dataItems()[args.get_itemIndexHierarchical()].getDataKeyValue("applied_amount");
                    var writeoff_amount = masterTableView.get_dataItems()[args.get_itemIndexHierarchical()].getDataKeyValue("writeoff_amount");
                    var status = masterTableView.get_dataItems()[args.get_itemIndexHierarchical()].getDataKeyValue("status");
                    if ((applied_amount != 0.00) || (writeoff_amount != 0.00) || (status == "CANCELLED")) {
                        args.get_item().findElement("SelSelectCheckBox").disabled = true;
                        args.get_item().findElement("SelSelectCheckBox").checked = false;

                    }
                    else {
                        args.get_item().findElement("SelSelectCheckBox").disabled = false;
                    }

                    if (selcheckbox == "N" && $telerik.findElement($find("rgCancelInvoice").get_element(), "SelSelectCheckBox").checked == false) {
                        BindrgCancelInvoiceReceipts();
                    }

                }

                //View Link
                function lnkCancelView_OnClientClick(sender) {
                    var rgCancelInvoice = $find("<%= rgCancelInvoice.ClientID %>").get_masterTableView();
                    var rowindex = sender.parentNode.parentNode.rowIndex;
                    if (rgCancelInvoice.get_selectedItems()[0].get_itemIndex() != rowindex - 1) {
                        if (rgCancelInvoice.get_dataItems().length > 0) {
                            rgCancelInvoice.clearSelectedItems();
                            rgCancelInvoice.selectItem(rowindex - 1);
                        }
                    }

                    $find("<%= ralpInvoiceReceipts.ClientID %>").show("<%= tblCancelInvoice.ClientID %>");
                    var RepinvId = $find("<%= rgCancelInvoice.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("repr_inv_id");
                    var Param = "+P_REPR_INV_ID=" + RepinvId;
                    var destFileName = "RepricingInvoice";
                    var destFileFormat = "pdf";
                    PageMethods.RunRepricingReport(Param, destFileFormat, destFileName, RunCancelReportSuccess, RunCancelReportFailure);
                    return false;
                }

                function lnkCancelDetails_OnClientClick(sender) {
                    var rgCancelInvoice = $find("<%= rgCancelInvoice.ClientID %>").get_masterTableView();
                    var rowindex = sender.parentNode.parentNode.rowIndex;
                    if (rgCancelInvoice.get_selectedItems()[0].get_itemIndex() != rowindex - 1) {
                        if (rgCancelInvoice.get_dataItems().length > 0) {
                            rgCancelInvoice.clearSelectedItems();
                            rgCancelInvoice.selectItem(rowindex - 1);
                        }
                    }

                    $find("<%= ralpInvoiceReceipts.ClientID %>").show("<%= tblCancelInvoice.ClientID %>");
                    var RepinvId = $find("<%= rgCancelInvoice.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("repr_inv_id");
                    var Param = "+P_REPR_INV_ID=" + RepinvId;
                    var destFileFormat = "xlsx";
                    var destFileName = "RepricingDetailsXls";
                    PageMethods.RunRepricingReport(Param, destFileFormat, destFileName, RunCancelReportSuccess, RunCancelReportFailure);
                    return false;
                }

                function RunCancelReportSuccess(retVal) {
                    if (retVal.split("|")[0] == "SUCCESS") {
                        document.getElementById("<%= hfParam.ClientID %>").value = retVal.split("|")[1];
                        $find("<%=rbFile.ClientID %>").click();
                    }
                    else {
                        alert(retVal.split("|")[0]);
                        return false;
                    }
                    $find("<%= ralpInvoiceReceipts.ClientID %>").hide("<%= tblCancelInvoice.ClientID %>");
                }

                function RunCancelReportFailure(retVal) {
                    $find("<%= ralpInvoiceReceipts.ClientID %>").hide("<%= tblCancelInvoice.ClientID %>");
                    alert(retVal.get_message());
                }

                function onRequestStart(sender, args) {
                    args.set_enableAjax(false);
                }

                function lnkCancelGetRecord_OnClientClick(sender) {
                    if ($find("<%= rcbCancelInvoiceGrp.ClientID %>").get_value() == "") {
                        alert("Please select a group");
                        return false;
                    }
                    BindrgCancelInvoice();
                    return false;
                }

                function CancelgridKeyDown(evt) {
                    if (evt.keyCode == 119) {
                        if (document.activeElement.className == "riTextBox riFocused riHover")
                            document.activeElement.control.get_element().blur();
                        if (document.activeElement.className == "rgFilterBox")
                            document.activeElement.blur();

                        if ($find("<%= rcbCancelInvoiceGrp.ClientID %>").get_value() == "") {
                            alert("Please select a group");
                            return false;
                        }
                        setTimeout(function () {
                            BindrgCancelInvoice();
                        }, 50);
                    }
                }

                function imgCancelRefresh_OnClientClick(sender) {
                    if ($find("<%= rcbCancelInvoiceGrp.ClientID %>").get_value() == "") {
                        alert("Please select a group");
                    }
                    else {
                        BindrgCancelInvoice();
                    }

                    return false;
                }

                function lnkCancelShowHideFilter_OnClientClick(sender) {
                    if ($find("<%= rcbCancelInvoiceGrp.ClientID %>").get_value() == "") {
                        alert("Please select a group");
                        return false;
                    }
                    if (sender.innerHTML == "Show Filter") {
                        $find("<%= rgCancelInvoice.ClientID %>").get_masterTableView().showFilterItem();
                        sender.innerHTML = "Hide Filter";
                        $telerik.findElement($find("<%= rgCancelInvoice.ClientID %>").get_element(), "lnkCancelClearFilter").style.display = "";
                    }
                    else {
                        $find("<%= rgCancelInvoice.ClientID %>").get_masterTableView().hideFilterItem();
                        sender.innerHTML = "Show Filter";
                        $telerik.findElement($find("<%= rgCancelInvoice.ClientID %>").get_element(), "lnkCancelClearFilter").style.display = "none";
                        lnkCancelClearFilter();
                    }
                    rgCancelInvoice_OnGridCreated($find("<%= rgCancelInvoice.ClientID %>"), '');
                    return false;
                }

                function lnkCancelClearFilter_OnClientClick(sender, args) {
                    lnkCancelClearFilter();
                    return false;
                }

                function lnkCancelClearFilter() {
                    var rgCancelInvoice = $find("<%= rgCancelInvoice.ClientID %>");
                    var filterRow = $telerik.$(rgCancelInvoice.get_element()).find(".rgFilterRow");
                    $telerik.findElement(filterRow[0], "repr_inv_id").value = "";
                    $telerik.findElement(filterRow[0], "rdpInvDate").value = "";
                    $telerik.findControl(filterRow[0], "rdpInvDate").clear();
                    var rcbstatus = $telerik.findControl(filterRow[0], "rcbstatus");
                    if (rcbstatus.get_value() != "ALL")
                        rcbstatus.findItemByText("ALL").select();
                    $telerik.findElement(filterRow[0], "total_amount").value = "";
                    $telerik.findElement(filterRow[0], "writeoff_amount").value = "";
                    $telerik.findElement(filterRow[0], "writeoff_memo").value = "";
                    $telerik.findElement(filterRow[0], "applied_amount").value = "";
                    $telerik.findElement(filterRow[0], "open_amount").value = "";
                    $telerik.findElement(filterRow[0], "cancel_reason").value = "";
                    $telerik.findElement(filterRow[0], "last_updated_by").value = "";
                    rgCancelInvoice.get_masterTableView().get_filterExpressions().clear();
                    BindrgCancelInvoice();
                    return false;
                }

                //Cancel Invoice - End

                // CancelInvoiceReceipts
                function rgCancelInvoiceReceipts_OnCommand(sender, args) {
                    args.set_cancel(true);
                    if ($find("<%= rcbCancelInvoiceGrp.ClientID %>").get_value() == "") {
                        alert("Please select a group");
                        return false;
                    }
                    if ($find("<%= rgCancelInvoiceReceipts.ClientID %>").get_masterTableView().get_selectedItems().length != 0) {
                        if (args.get_commandName() == "Sort" || args.get_commandName() == "PageSize" || args.get_commandName() == "Page") {
                            BindrgCancelInvoiceReceipts();
                        }
                    }
                    return false;
                }

                function rgCancelInvoiceReceipts_OnRowDataBound(sender, args) {

                    if (args.get_item().findElement("imgbtnReprAttach") != null) {
                        args.get_item().findElement("imgbtnReprAttach").setAttribute("repr_recp_id", args.get_dataItem()["repr_recp_id"]);
                    }
                }

                function rgCancelInvoiceReceipts_OnGridCreated(sender, args) {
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
                    var scrollArea = $find("<%= rgCancelInvoiceReceipts.ClientID %>").GridDataDiv;
                    var provdecidedHt = browserWinHeight * 0.2;

                    if (scrollArea != null) {
                        var dataHeight = $find("<%= rgCancelInvoiceReceipts.ClientID %>").get_masterTableView().get_element().clientHeight;
                        if (provdecidedHt > dataHeight) {
                            scrollArea.style.height = dataHeight + "px";
                            $find("<%= rgCancelInvoiceReceipts.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                            $find("<%= rgCancelInvoiceReceipts.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }

                        else {
                            scrollArea.style.height = provdecidedHt + "px";
                            $find("<%= rgCancelInvoiceReceipts.ClientID %>").GridHeaderDiv.style.marginRight = "17px";
                            $find("<%= rgCancelInvoiceReceipts.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }
                    }
                }

                function BindrgCancelInvoiceReceipts() {
                    if ($find("<%= rcbCancelInvoiceGrp.ClientID %>").get_value() == "") {
                        alert("Please select a group");
                        return false;
                    }
                    $find("<%= ralpInvoiceReceipts.ClientID %>").show("<%= tblCancelInvoice.ClientID %>");
                    var masterTableView = $find("<%= rgCancelInvoiceReceipts.ClientID %>").get_masterTableView();
                    if ($find("<%=rgCancelInvoice.ClientID %>").get_masterTableView().get_dataItems().length > 0) {
                        var repr_inv_id = $find("<%=rgCancelInvoice.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("repr_inv_id");
                        if (repr_inv_id != null) {
                            PageMethods.GetQueryInvoiceReceipts(repr_inv_id, masterTableView.get_currentPageIndex(), masterTableView.get_pageSize(), masterTableView.get_sortExpressions().toString(), masterTableView.get_filterExpressions().toList(),
                                GetCancelInvoiceReceiptsSuccess, GetCancelInvoiceReceiptsFailure);
                        }
                    }
                    return false;
                }

                function GetCancelInvoiceReceiptsSuccess(Result) {
                    var masterTableView = $find("<%= rgCancelInvoiceReceipts.ClientID %>").get_masterTableView();
                    if (Result.length > 0) {
                        if (Result[0].ErrMsg == "SUCCESS") {
                            masterTableView.set_virtualItemCount(Result[0].RowCount);
                            masterTableView.set_dataSource(Result);
                            masterTableView.clearSelectedItems();
                            masterTableView.dataBind();
                            if (masterTableView.get_selectedItems().length == 0)
                                masterTableView.selectItem(masterTableView.get_dataItems()[0].get_element());
                        }
                        else {
                            $find("<%= ralpInvoiceReceipts.ClientID %>").hide("<%= tblCancelInvoice.ClientID %>");
                            alert(Result[0].ErrMsg);
                            return false;
                        }
                    }
                    else {
                        BindEmptyrgCancelInvoiceReceipts();
                    }
                    $find("<%= ralpInvoiceReceipts.ClientID %>").hide("<%= tblCancelInvoice.ClientID %>");
                    rgCancelInvoiceReceipts_OnGridCreated($find("<%= rgCancelInvoiceReceipts.ClientID %>"), '');
                    return false;
                }

                function GetCancelInvoiceReceiptsFailure(Result) {
                    $find("<%= ralpInvoiceReceipts.ClientID %>").hide("<%= tblCancelInvoice.ClientID %>");
                    alert(Result.get_message());
                    return false;
                }

                function BindEmptyrgCancelInvoiceReceipts() {
                    var masterTableView = $find("<%= rgCancelInvoiceReceipts.ClientID%>").get_masterTableView();
                    masterTableView.clearSelectedItems();
                    masterTableView.set_virtualItemCount(0);
                    masterTableView.set_dataSource(new Array());
                    masterTableView.dataBind();
                    rgCancelInvoiceReceipts_OnGridCreated($find("<%= rgCancelInvoiceReceipts.ClientID%>"), '');
                }

                function lnkGetCancelRecRecord_OnClientClick(sender) {
                    if ($find("<%= rcbCancelInvoiceGrp.ClientID %>").get_value() == "") {
                        alert("Please select a group");
                        return false;
                    }
                    BindrgCancelInvoiceReceipts();
                    return false;
                }

                function CnclRecgridKeyDown(evt) {
                    if (evt.keyCode == 119) {

                        if (document.activeElement.className == "riTextBox riFocused riHover")
                            document.activeElement.control.get_element().blur();
                        if (document.activeElement.className == "rgFilterBox")
                            document.activeElement.blur();

                        if ($find("<%= rcbCancelInvoiceGrp.ClientID %>").get_value() == "") {
                            alert("Please select a group");
                            return false;
                        }
                        setTimeout(function () {
                            BindrgCancelInvoiceReceipts();
                        }, 70);
                    }
                }

                function imgCancelRecRefresh_OnClientClick(sender) {
                    if ($find("<%= rcbCancelInvoiceGrp.ClientID %>").get_value() == "") {
                        alert("Please select a group");
                        return false;
                    }
                    if ($find("<%= rgCancelInvoiceReceipts.ClientID %>").get_masterTableView().get_selectedItems().length != 0) {
                        BindrgCancelInvoiceReceipts();
                    }
                    else {
                        BindEmptyrgCancelInvoiceReceipts();
                    }
                    return false;
                }

                function lnkCancelRecShowHideFilter_OnClientClick(sender) {
                    if ($find("<%= rcbCancelInvoiceGrp.ClientID %>").get_value() == "") {
                        alert("Please select a group");
                        return false;
                    }
                    if ($find("<%= rgCancelInvoice.ClientID %>").get_masterTableView().get_selectedItems().length != 0) {
                        if (sender.innerHTML == "Show Filter") {
                            $find("<%= rgCancelInvoiceReceipts.ClientID %>").get_masterTableView().showFilterItem();
                            sender.innerHTML = "Hide Filter";
                            $telerik.findElement($find("<%= rgCancelInvoiceReceipts.ClientID %>").get_element(), "lnkCancelRecClearFilter").style.display = "";
                        }
                        else {
                            $find("<%= rgCancelInvoiceReceipts.ClientID %>").get_masterTableView().hideFilterItem();
                            sender.innerHTML = "Show Filter";
                            $telerik.findElement($find("<%= rgCancelInvoiceReceipts.ClientID %>").get_element(), "lnkCancelRecClearFilter").style.display = "none";
                            lnkCancelRecClearFilter();
                        }
                    }
                    return false;
                }

                function lnkCancelRecClearFilter_OnClientClick(sender, args) {
                    lnkCancelRecClearFilter();
                    return false;
                }

                function lnkCancelRecClearFilter() {
                    var rgCancelInvoiceReceipts = $find("<%= rgCancelInvoiceReceipts.ClientID %>");
                    var filterRow = $telerik.$(rgCancelInvoiceReceipts.get_element()).find(".rgFilterRow");
                    var document_num = $telerik.findElement(filterRow[0], "document_num").value = "";
                    var batch_date = $telerik.findElement(filterRow[0], "batch_date").value = "";
                    var rcbPaymentType = $telerik.findControl(filterRow[0], "rcbPaymentType");
                    if (rcbPaymentType.get_value() != "ALL")
                        rcbPaymentType.findItemByText("ALL").select();
                    var applied_amount = $telerik.findElement(filterRow[0], "applied_amount").value = "";

                    rgCancelInvoiceReceipts.get_masterTableView().get_filterExpressions().clear();
                    BindrgCancelInvoiceReceipts();
                }
                  // CancelInvoiceReceipts - End
            </script>
        </telerik:RadScriptBlock>
        <uc:ucHotKeys ID="ucHotKeys" runat="server" />
        <uc:ucClientAttachments ID="ucClientAttachments" runat="server" />
        <div>
            <table id="tblInvReceipts" runat="server">
                <tr>
                    <td>
                        <telerik:RadTabStrip ID="rtsInvoiceReceiptBatch" runat="server" resolvedrendermode="Classic"
                            MultiPageID="rmpInvoiceReceiptBatch" Width="100%" SelectedIndex="0" OnClientTabSelected="rtsInvoiceReceiptBatch_OnClientTabSelected"
                            OnClientTabSelecting="rtsInvoiceReceiptBatch_OnClientTabSelecting">
                            <Tabs>
                                <telerik:RadTab Text="Receipt Batches" Value="Receipt Batches" Selected="True" PageViewID="rpvInvoiceReceiptBatch">
                                </telerik:RadTab>
                                <telerik:RadTab Text="Apply Receipt" Value="ApplyReceipt" PageViewID="rpvApplyReceipts">
                                </telerik:RadTab>
                                <telerik:RadTab Text="Query Receipt" Value="Query Receipt" PageViewID="rpvQueryReceipt">
                                </telerik:RadTab>
                                <telerik:RadTab Text="Query Invoice" Value="Query Invoice" PageViewID="rpvQueryInvoice">
                                </telerik:RadTab>
                                <telerik:RadTab Text="Cancel Invoice" Value="Cancel Invoice" PageViewID="rpvCancelInvoice">
                                </telerik:RadTab>
                            </Tabs>
                        </telerik:RadTabStrip>
                    </td>
                </tr>
                <tr>
                    <td>
                        <telerik:RadMultiPage ID="rmpInvoiceReceiptBatch" runat="server" SelectedIndex="0">
                            <telerik:RadPageView ID="rpvInvoiceReceiptBatch" runat="server">
                                <table>
                                    <tr>
                                        <td>
                                            <table>
                                                <tr>
                                                    <td valign="top">
                                                        <asp:ImageButton ID="ibSearchInvoiceReceipts" runat="server" ImageUrl="~/Picture/FindImage.jpg" TabIndex="1"
                                                            Width="18px" Height="18px" ToolTip="Search Receipt Batch" OnClientClick="return ibSearchReceipts_OnClientClick(this);" />
                                                    </td>
                                                    <td valign="top">
                                                        <asp:ImageButton ID="ibAddInvoiceReceipts" runat="server" ImageUrl="~/Picture/AddRecord.gif" TabIndex="2"
                                                            CommandName="InitInsert" ToolTip="Add Receipt Batch" OnClientClick="return ibAddInvoiceReceipts_OnClientClick(this);" />
                                                    </td>
                                                    <td align="center">
                                                        <asp:Label ID="lblDate" runat="server" Text="Date">
                                                        </asp:Label>
                                                    </td>
                                                    <td valign="top" style="width: 120px">
                                                        <telerik:RadDatePicker ID="rdpReceiptBatchDate" runat="server" Width="100px" TabIndex="3">
                                                            <DateInput ID="diDate" runat="server" DateFormat="MM-dd-yyyy" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                            </DateInput>
                                                        </telerik:RadDatePicker>
                                                        <asp:Label ID="lblBatchDate" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                    </td>
                                                    <td align="center">
                                                        <asp:Label ID="lblDescription" runat="server" Text="Description">
                                                        </asp:Label>
                                                    </td>
                                                    <td valign="top">
                                                        <telerik:RadTextBox ID="rtbReceiptBatchDescription" runat="server" Style="text-transform: uppercase"
                                                            ClientEvents-OnKeyPress="RestrictEnterKey" MaxLength="60" onkeydown="PreventBackSpaceTemp(this, event);"
                                                            Width="270px" TabIndex="4">
                                                        </telerik:RadTextBox>
                                                        <asp:Label ID="lblDescStar" runat="server" Text="*" ForeColor="Red"></asp:Label>

                                                    </td>
                                                    <td valign="top">
                                                        <asp:ImageButton ID="ibSaveReceiptBatch" runat="server" ImageUrl="~/Picture/Update.gif"
                                                            CommandName="Update" ToolTip="Save" ValidationGroup="vgInvoiceReceiptBatch"
                                                            OnClientClick="return ibSaveReceiptBatch_OnClientClick(this);" TabIndex="5" />
                                                    </td>
                                                    <td valign="top">
                                                        <asp:ImageButton ID="ibCancelReceiptBatch" runat="server" ImageUrl="~/Picture/Cancel.gif" TabIndex="6"
                                                            CommandName="Cancel" ToolTip="Cancel" Width="18px" Height="18px" OnClientClick="return ibCancelReceiptBatch_OnClientClick(this);" />
                                                    </td>
                                                    <td valign="top">
                                                        <telerik:RadButton ID="rbDelReceiptBatch" runat="server" Text="Delete" CommandName="Delete" ToolTip="Delete"
                                                            BorderStyle="Solid" OnClientClicking="rbDelReceiptBatch_OnClientClicking" AutoPostBack="false" TabIndex="7">
                                                        </telerik:RadButton>
                                                    </td>
                                                    <td valign="top">
                                                    <telerik:RadButton ID="rbPrintReceiptBatch" runat="server" Text="Print" CommandName="Print" ToolTip="Print"
                                                      BorderStyle="Solid" OnClientClicking="rbPrintReceiptBatch_OnClientClicking" AutoPostBack="false" TabIndex="8">
                                                        </telerik:RadButton>
                                                    </td>
                                                </tr>
                                                <tr>
                                                    <td colspan="4" style="padding-left: 58px">
                                                        <asp:RequiredFieldValidator ID="rfvDate" runat="server" ControlToValidate="rdpReceiptBatchDate"
                                                            Display="Dynamic" ErrorMessage="Please enter Date" ForeColor="Red" ValidationGroup="vgInvoiceReceiptBatch"></asp:RequiredFieldValidator>
                                                    </td>
                                                    <td colspan="2" style="padding-left: 70px">
                                                        <asp:RequiredFieldValidator ID="rfvDescription" runat="server" ControlToValidate="rtbReceiptBatchDescription"
                                                            Display="Dynamic" ErrorMessage="Please enter Description" ForeColor="Red" ValidationGroup="vgInvoiceReceiptBatch"></asp:RequiredFieldValidator>
                                                    </td>
                                                </tr>
                                            </table>
                                        </td>
                                    </tr>
                                </table>
                                <table id="tblInvoiceReceipts" runat="server" style="table-layout: fixed;">
                                    <tr>
                                        <td>
                                            <telerik:RadGrid ID="rgInvoiceReceipts" runat="server" AutoGenerateColumns="False"
                                                AllowFilteringByColumn="true" AllowSorting="true" PageSize="100" onkeydown="rgInvoiceReceipts_onkeydown(this, event);">
                                                <ValidationSettings ValidationGroup="vgReceipts" />
                                                <ClientSettings>
                                                    <ClientEvents OnCommand="rgInvoiceReceipts_OnCommand" OnGridCreated="rgInvoiceReceipts_OnGridCreated"
                                                        OnBatchEditOpening="rgInvoiceReceipts_OnBatchEditOpening" OnBatchEditOpened="rgInvoiceReceipts_OnBatchEditOpened"
                                                        OnRowDataBound="rgInvoiceReceipts_OnRowDataBound" OnBatchEditCellValueChanged="rgInvoiceReceipts_OnBatchEditCellValueChanged"
                                                        OnBatchEditClosed="rgInvoiceReceipts_OnBatchEditClosed"  />
                                                    <Scrolling AllowScroll="True" UseStaticHeaders="True" />
                                                    <Selecting AllowRowSelect="true" />
                                                </ClientSettings>
                                                <MasterTableView EditMode="Batch" CommandItemDisplay="Top" AllowMultiColumnSorting="true"
                                                    ClientDataKeyNames="repr_recp_id, memo, grp_num, name, payment_type, document_num, repr_recp_bch_id, rrct_date, AppFlag, amount">
                                                    <BatchEditingSettings EditType="Row" OpenEditingEvent="Click" />
                                                    <CommandItemSettings AddNewRecordText="Add Receipt" />
                                                    <NoRecordsTemplate>
                                                        <center>
                                                            No Receipt records to display.</center>
                                                    </NoRecordsTemplate>
                                                    <CommandItemTemplate>
                                                        <table id="tblCommandReceipts" runat="server" width="100%">
                                                            <tr>
                                                                <td style="width: 20px">
                                                                    <asp:ImageButton ID="ibAddNewReceipts" runat="server" ImageUrl="~\Picture\AddRecord.gif"
                                                                        OnClientClick="return ibAddNewReceipts_OnClientClick(this);" ToolTip="Add Receipt" TabIndex="9" />
                                                                </td>
                                                                <td style="width: 70px">
                                                                    <asp:LinkButton ID="lbAddNewReceipts" runat="server" Text="Add Receipt" OnClientClick="return ibAddNewReceipts_OnClientClick(this);"
                                                                        CommandName="InitInsert" TabIndex="10"></asp:LinkButton>
                                                                </td>
                                                                <td style="width: 20px">
                                                                    <asp:ImageButton ID="ibSaveChanges" runat="server" ImageUrl="~\Picture\Save.gif" TabIndex="11"
                                                                        OnClientClick="return ibRecSaveChanges_OnClientClick(this);" ToolTip="Save changes" />
                                                                </td>
                                                                <td style="width: 75px">
                                                                    <asp:LinkButton ID="lbSaveChanges" runat="server" Text="Save changes" TabIndex="12"
                                                                        OnClientClick="return ibRecSaveChanges_OnClientClick(this);"></asp:LinkButton>
                                                                </td>
                                                                <td style="width: 20px">
                                                                    <asp:ImageButton ID="ibCancelChanges" runat="server" ImageUrl="~\Picture\Cancel.gif" ToolTip="Cancel changes"
                                                                        OnClientClick="return ibRecCancelChanges_OnClientClick(this);" TabIndex="13" />
                                                                </td>
                                                                <td style="white-space: nowrap;">
                                                                    <asp:LinkButton ID="lbCancelChanges" runat="server" Text="Cancel changes" OnClientClick="return ibRecCancelChanges_OnClientClick(this);" TabIndex="14"></asp:LinkButton>
                                                                </td>
                                                                <td>
                                                                    <asp:LinkButton ID="lnkGetReceipts" runat="server" Text="Get Receipts (F8)" CommandName="Rebind"
                                                                        OnClientClick="return lnkGetReceipts_OnClientClicking(this);" TabIndex="15">
                                                                    </asp:LinkButton>
                                                                </td>
                                                                <td style="width: 70px" align="right">
                                                                    <asp:LinkButton ID="lnkRcptsClrFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                                        OnClientClick="return lnkRcptsClrFilter_OnClientClick(this);" TabIndex="16">
                                                                    </asp:LinkButton>
                                                                </td>
                                                                <td style="width: 63px" align="right">
                                                                    <asp:LinkButton ID="lnkRcptsShowFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"
                                                                        OnClientClick="return lnkRcptsShowFilter_OnClientClick(this);" TabIndex="17">
                                                                    </asp:LinkButton>
                                                                </td>
                                                                <td align="right" style="white-space: nowrap; width: 25px">
                                                                    <asp:ImageButton ID="imgHotKeys" runat="server" OnClientClick="return false" OnMouseOver="return imgHotKeys_OnMouseOver(this);"
                                                                        ImageUrl="~/Picture/HotKeys.png" Height="18px" Width="18px" />
                                                                </td>
                                                                <td style="width: 20px" align="right">
                                                                    <asp:ImageButton ID="imgRcptsRefresh" runat="server" ImageUrl="~/Picture/Refresh.png" TabIndex="18"
                                                                        Width="18px" Height="18px" ToolTip="Refresh" OnClientClick="return imgRcptsRefresh_OnClientClick(this);" />
                                                                </td>
                                                            </tr>
                                                        </table>
                                                    </CommandItemTemplate>
                                                    <Columns>
                                                        <telerik:GridTemplateColumn HeaderText="" ItemStyle-VerticalAlign="Top" Display="true" UniqueName="attachment"
                                                            AllowFiltering="false" AllowSorting="false">
                                                            <ItemTemplate>
                                                                <asp:ImageButton ID="imgbtnReprAttach" runat="server" ToolTip="Attachment" ImageUrl="~/Picture/paper_clip.png"
                                                                    Width="18px" Height="18px" OnClientClick="return imgbtnReprAttachment_OnclientClick(this);" />
                                                            </ItemTemplate>
                                                            <HeaderStyle Width="30px" VerticalAlign="Top"></HeaderStyle>
                                                            <ItemStyle HorizontalAlign="Center" Width="30px" VerticalAlign="Top" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="grp_num" FilterControlAltText="Filter grp_num column"
                                                            AutoPostBackOnFilter="true" HeaderText="Group #" UniqueName="grp_num" FilterControlWidth="70%"
                                                            SortExpression="grp_num" CurrentFilterFunction="StartsWith">
                                                            <EditItemTemplate>
                                                                <telerik:RadComboBox ID="rcbGroup" runat="server" Width="130px" DropDownWidth="350px"
                                                                    EnableLoadOnDemand="true" MarkFirstMatch="true" OnClientItemsRequesting="rcbGroup_OnClientItemsRequesting"
                                                                    Filter="StartsWith" OnClientDropDownClosed="rcbGroup_OnClientDropDownClosed"
                                                                    DataTextField="grp_num" SelectedValue='<%# Bind("grp_id") %>' DataValueField="grp_id"
                                                                    OnClientItemsRequested="rcb_OnClientItemsRequested" ChangeTextOnKeyBoardNavigation="true"
                                                                    OnClientKeyPressing="OnClientKeyPressing" AutoPostBack="false" HighlightTemplatedItems="true"
                                                                    onkeydown="return rcbGroup_onkeyDown(this, event);" TabIndex="19">
                                                                    <HeaderTemplate>
                                                                        <table>
                                                                            <tr>
                                                                                <td align="left" style="width: 100px;">
                                                                                    <asp:Label ID="lblGroupNum" runat="server" Text="Group Num"></asp:Label>
                                                                                </td>
                                                                                <td align="left" style="width: 230px;">
                                                                                    <asp:Label ID="lblGroupName" runat="server" Text="Name"></asp:Label>
                                                                                </td>
                                                                            </tr>
                                                                        </table>
                                                                    </HeaderTemplate>
                                                                    <ClientItemTemplate> 
                                                                    <table>
                                                                        <tr>
                                                                            <td align="left" style="width: 100px;">
                                                                                #= Text #  
                                                                            </td>
                                                                            <td align="left" style="width: 200px;">
                                                                            #= Attributes.name #   
                                                                            </td>
                                                                        </tr>
                                                                    </table>
                                                                    </ClientItemTemplate>
                                                                    <WebServiceSettings Path="../wsRepricingInv.asmx" Method="ActiveContractGrp">
                                                                    </WebServiceSettings>
                                                                </telerik:RadComboBox>
                                                                <br />
                                                                <asp:CustomValidator ID="cvGroup" runat="server" ControlToValidate="rcbGroup" Display="Dynamic"
                                                                    ValidateEmptyText="true" ErrorMessage="Please select Group"
                                                                    Font-Size="11px" ForeColor="Red" ClientValidationFunction="cvGroup_ClientValidationFunction"></asp:CustomValidator>
                                                            </EditItemTemplate>
                                                            <ClientItemTemplate>
                                                        #= grp_num #
                                                            </ClientItemTemplate>
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="130px" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="130px" Wrap="false" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn HeaderText="" DataField="AppFlag"
                                                            UniqueName="AppFlag" AllowSorting="false">
                                                            <EditItemTemplate>
                                                                <asp:Label ID="lblApplied" runat="server"></asp:Label>
                                                            </EditItemTemplate>
                                                            <ClientItemTemplate>
                                                             #= AppFlag #
                                                            </ClientItemTemplate>
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="0px" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="0px" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="name" FilterControlAltText="Filter name column"
                                                            AutoPostBackOnFilter="true" HeaderText="Group Name" UniqueName="name" FilterControlWidth="80%"
                                                            SortExpression="name" CurrentFilterFunction="StartsWith">
                                                            <EditItemTemplate>
                                                                <asp:Label ID="lblEdGrpName" runat="server" SkinID="NoBold"></asp:Label>
                                                            </EditItemTemplate>
                                                            <ClientItemTemplate>
                                                        #= name #
                                                            </ClientItemTemplate>
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="200px" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="200px" Wrap="false" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="grp_id" FilterControlAltText="Filter grp_id column"
                                                            HeaderText="" UniqueName="grp_id" Visible="true">
                                                            <ClientItemTemplate>
                                                            #= grp_id  #
                                                            </ClientItemTemplate>
                                                            <EditItemTemplate>
                                                                <asp:Label ID="lblGrpId" runat="server">
                                                                </asp:Label>
                                                            </EditItemTemplate>
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="0px" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="0px" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="amount" HeaderText="Amount" UniqueName="amount" FilterControlWidth="70%"
                                                            AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo" FilterControlAltText="Filter amount column"
                                                            SortExpression="amount" DataType="System.Decimal">
                                                            <EditItemTemplate>
                                                                <telerik:RadNumericTextBox ID="rntbAmount" NumberFormat-DecimalDigits="2" runat="server" MaxLength="12"
                                                                    EnabledStyle-HorizontalAlign="Right" Width="100px" ClientEvents-OnKeyPress="RestrictEnterKey" TabIndex="20"
                                                                    onkeydown="return rntbAmount_onkeyDown(this, event);" Text='<%# Bind("amount") %>' MinValue="0">
                                                                </telerik:RadNumericTextBox>
                                                                <asp:Label ID="lblRfAmount" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                                <br>
                                                                <asp:RequiredFieldValidator ID="rfvAmount" runat="server" Display="Dynamic" ErrorMessage="Please enter Amount"
                                                                    Font-Size="11px" ValidationGroup="vgReceipts" ControlToValidate="rntbAmount"
                                                                    ForeColor="Red"></asp:RequiredFieldValidator>
                                                            </EditItemTemplate>
                                                            <ClientItemTemplate>
                                                        #= amount #
                                                            </ClientItemTemplate>
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Width="130px" />
                                                            <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="130px" Wrap="false" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="payment_type" SortExpression="payment_type"
                                                            UniqueName="payment_type" FilterControlAltText="Filter payment_type column" HeaderText="Document Type"
                                                            AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" FilterControlWidth="70%">
                                                            <FilterTemplate>
                                                                <telerik:RadComboBox ID="rcbPaymentType" runat="server" Width="100px" 
                                                                    SelectedValue='<%# TryCast(Container, GridItem).OwnerTableView.GetColumn("payment_type").CurrentFilterValue %>'
                                                                    OnClientSelectedIndexChanged="rcbPaymentTypeSelectedIndexChanged" MarkFirstMatch="true"
                                                                    OnClientItemsRequesting="rcbPaymentType_OnClientItemsRequesting" Filter="StartsWith"
                                                                    ChangeTextOnKeyBoardNavigation="true" OnClientKeyPressing="OnClientKeyPressing">
                                                                    <Items>
                                                                        <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                                        <telerik:RadComboBoxItem runat="server" Text="CHECK" Value="CHECK" />
                                                                        <telerik:RadComboBoxItem runat="server" Text="EFT" Value="EFT" />
                                                                    </Items>
                                                                </telerik:RadComboBox>
                                                                <telerik:RadScriptBlock ID="rsbDocumentType" runat="server">
                                                                    <script type="text/javascript">
                                                                        function rcbPaymentTypeSelectedIndexChanged(sender, args) {
                                                                            var tableView = $find("<%# TryCast(Container, GridItem).OwnerTableView.ClientID %>");
                                                                            if (args.get_item().get_value() == "All")
                                                                                tableView.filter("payment_type", args.get_item().get_value(), "NoFilter");
                                                                            else
                                                                                tableView.filter("payment_type", args.get_item().get_value(), "EqualTo");
                                                                        }
                                                                    </script>
                                                                </telerik:RadScriptBlock>
                                                            </FilterTemplate>
                                                            <EditItemTemplate>
                                                                <telerik:RadComboBox ID="rcbPaymentType" runat="server" Width="100px" SelectedValue='<%# Bind("payment_type") %>'
                                                                    MarkFirstMatch="true" Filter="StartsWith" ChangeTextOnKeyBoardNavigation="true" TabIndex="21"
                                                                    EnableLoadOnDemand="True" OnClientKeyPressing="OnClientKeyPressing" onkeydown="return rcbPaymentType_onkeyDown(this, event);">
                                                                    <Items>
                                                                        <telerik:RadComboBoxItem runat="server" Text="CHECK" Value="CHECK" />
                                                                        <telerik:RadComboBoxItem runat="server" Text="EFT" Value="EFT" />
                                                                    </Items>
                                                                </telerik:RadComboBox>
                                                                <asp:Label ID="lblRfPaymentType" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                            </EditItemTemplate>
                                                            <ClientItemTemplate>
                                                             #= payment_type  #
                                                            </ClientItemTemplate>
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Width="100px" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="100px" Wrap="false" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="document_num" FilterControlAltText="Filter document_num column"
                                                            HeaderText="Document #" SortExpression="document_num" UniqueName="document_num"
                                                            FilterControlWidth="70%" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                            <EditItemTemplate>
                                                                <div id="divDocumentNumber" runat="server" style="table-layout: fixed;">
                                                                    <telerik:RadTextBox ID="rtbDocumentNumber" runat="server" Width="150px" MaxLength="20"
                                                                        Text='<%# Bind("document_num") %>' ClientEvents-OnKeyPress="RestrictEnterKey"
                                                                        onkeydown="return rtbDocumentNumber_onkeyDown(this, event);" TabIndex="22">
                                                                    </telerik:RadTextBox>
                                                                    <asp:Label ID="lblRfDocumentNumber" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                                    <br>
                                                                    <asp:RequiredFieldValidator ID="rfvDocumentNumber" runat="server" Display="Dynamic"
                                                                        ValidationGroup="vgReceipts" ControlToValidate="rtbDocumentNumber" ErrorMessage="Please enter Document#"
                                                                        ForeColor="Red"></asp:RequiredFieldValidator>
                                                                </div>
                                                            </EditItemTemplate>
                                                            <ClientItemTemplate>
                                                            #= document_num  #
                                                            </ClientItemTemplate>
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="false"
                                                                Width="150px" />
                                                            <ItemStyle VerticalAlign="Top" Width="150px" Wrap="false" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="memo" FilterControlAltText="Filter memo column"
                                                            HeaderText="Memo" AutoPostBackOnFilter="true" SortExpression="memo" UniqueName="memo"
                                                            FilterControlWidth="70%" CurrentFilterFunction="StartsWith">
                                                            <EditItemTemplate>
                                                                <telerik:RadTextBox ID="rtbmemo" runat="server" Width="200px" Text='<%# Bind("memo") %>' TabIndex="23"
                                                                    ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="return rtbmemo_onkeyDown(this, event);">
                                                                </telerik:RadTextBox>
                                                            </EditItemTemplate>
                                                            <ClientItemTemplate>
                                                        #= memo   #
                                                            </ClientItemTemplate>
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="false"
                                                                Width="180px" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="180px" Wrap="true" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" UniqueName="DelReceipt"
                                                            ConfirmTextFormatString="Are you sure you want to delete this Group - {0}?" ConfirmTextFields="grp_num">
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="30px" Wrap="True" />
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="30px" Wrap="True" />
                                                        </telerik:GridButtonColumn>
                                                    </Columns>
                                                </MasterTableView>
                                            </telerik:RadGrid>
                                            <telerik:RadListBox ID="rlbReceipts" runat="server" Style="display: none;">
                                            </telerik:RadListBox>
                                        </td>
                                    </tr>
                                </table>
                                <table>
                                    <tr>
                                        <td>
                                            <asp:Label ID="lblDefault" runat="server" Text="Default">
                                            </asp:Label>
                                            <telerik:RadComboBox ID="rcbDefault" runat="server" MarkFirstMatch="true" Filter="StartsWith"
                                                ChangeTextOnKeyBoardNavigation="true">
                                                <Items>
                                                    <telerik:RadComboBoxItem runat="server" Text="CHECK" Value="CHECK" />
                                                    <telerik:RadComboBoxItem runat="server" Text="EFT" Value="EFT" />
                                                </Items>
                                            </telerik:RadComboBox>
                                        </td>
                                    </tr>
                                </table>
                            </telerik:RadPageView>
                            <telerik:RadPageView ID="rpvApplyReceipts" runat="server" Width="100%">
                                <table id="tblApplyReceipts" runat="server" width="100%" style="table-layout: fixed;">
                                    <tr>
                                        <td>
                                            <table>
                                                <tr>
                                                    <td style="white-space: nowrap;">
                                                        <asp:Label ID="lblGrpNum" Text="Group #" runat="server"></asp:Label>
                                                    </td>
                                                    <td width="5px"></td>
                                                    <td>
                                                        <telerik:RadComboBox ID="rcbAppGroup" runat="server" AppendDataBoundItems="true"
                                                            OnClientKeyPressing="OnClientKeyPressing" Width="170px" DropDownWidth="550px"
                                                            EnableLoadOnDemand="true" ChangeTextOnKeyBoardNavigation="true" MarkFirstMatch="true"
                                                            AutoPostBack="false" HighlightTemplatedItems="true" OnClientItemsRequesting="rcbGroup_OnClientItemsRequesting"
                                                            OnClientItemsRequested="rcb_OnClientItemsRequested" DataValueField="grp_id" DataTextField="grp_num"
                                                            OnClientSelectedIndexChanged="rcbAppGroup_OnClientSelectedIndexChanged" OnClientDropDownClosed="rcbAppGroup_OnClientDropDownClosed" OnClientDropDownOpening="rcbAppGroup_OnClientDropDownOpening">
                                                            <HeaderTemplate>
                                                                <table>
                                                                    <tr>
                                                                        <td align="left" style="width: 100px;">
                                                                            <asp:Label ID="lblGroupNum" runat="server" Text="Group Num"></asp:Label>
                                                                        </td>
                                                                        <td align="left" style="width: 230px;">
                                                                            <asp:Label ID="lblGroupName" runat="server" Text="Name"></asp:Label>
                                                                        </td>
                                                                    </tr>
                                                                </table>
                                                            </HeaderTemplate>
                                                            <ClientItemTemplate>
                                                                <table>
                                                                    <tr>
                                                                        <td align="left" style="width: 100px;">
                                                                            #= Text #
                                                                        </td>
                                                                        <td align="left" style="width: 230px;">
                                                                            #= Attributes.name # 
                                                                        </td>
                                                                    </tr>
                                                                </table>
                                                            </ClientItemTemplate>
                                                            <WebServiceSettings Path="../wsRepricingInv.asmx" Method="ActiveContractGrp">
                                                            </WebServiceSettings>
                                                        </telerik:RadComboBox>
                                                    </td>
                                                    <td width="10px"></td>
                                                    <td style="white-space: nowrap;">
                                                        <asp:Label ID="lblGroupName" Text="Group Name" runat="server" />
                                                    </td>
                                                    <td width="5px"></td>
                                                    <td>
                                                        <telerik:RadTextBox ID="rtbName" runat="server" ReadOnly="true" Width="300px">
                                                        </telerik:RadTextBox>
                                                    </td>
                                                </tr>
                                            </table>
                                            <table>
                                                <tr>
                                                    <td rowspan="2" valign="top">
                                                        <asp:ImageButton ID="ibSearchInvoice" runat="server" ImageUrl="~/Picture/FindImage.jpg"
                                                            ToolTip="Search Receipts" Width="20px" Height="20px" OnClientClick="return ibSearchInvoice_OnClientClick(this)" />
                                                    </td>
                                                    <td style="white-space: nowrap;">
                                                        <asp:Label ID="lblDocumentNum" runat="server" Text="Document #">
                                                        </asp:Label>
                                                    </td>
                                                    <td>
                                                        <telerik:RadTextBox ID="rtbDocumentNum" runat="server" ReadOnly="true"
                                                            Width="90px" onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                        </telerik:RadTextBox>
                                                    </td>
                                                    <td>
                                                        <asp:Label ID="lblRecpDate" runat="server" Text="Date">
                                                        </asp:Label>
                                                    </td>
                                                    <td>
                                                        <telerik:RadTextBox ID="rtbRecpDate" runat="server" ReadOnly="true" Width="75px"
                                                            onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                        </telerik:RadTextBox>
                                                    </td>
                                                    <td width="5px"></td>
                                                    <td style="white-space: nowrap;">
                                                        <asp:Label ID="lbldocType" runat="server" Text="Document Type">
                                                        </asp:Label>
                                                    </td>
                                                    <td>
                                                        <telerik:RadTextBox ID="rtbdocumentType" runat="server" ReadOnly="true"
                                                            Width="90px" onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                        </telerik:RadTextBox>
                                                    </td>
                                                    <td style="white-space: nowrap;">
                                                        <asp:Label ID="lblAmount" runat="server" Text="Received ">
                                                        </asp:Label>
                                                    </td>
                                                    <td>
                                                        <telerik:RadTextBox ID="rtbAmount" runat="server" ReadOnly="true" Width="90px" EnabledStyle-HorizontalAlign="Right"
                                                            onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                        </telerik:RadTextBox>
                                                    </td>
                                                    <td style="white-space: nowrap;">
                                                        <asp:Label ID="lblOpenAmount" runat="server" Text="Open">
                                                        </asp:Label>
                                                    </td>
                                                    <td>
                                                        <telerik:RadTextBox ID="rtbOpenAmount" runat="server" ReadOnly="true" Width="90px" ClientEvents-OnMouseOver="rtbOpenAmount_OnMouseOver" ClientEvents-OnMouseOut="rtbOpenAmount_OnMouseOut"
                                                            onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                            EnabledStyle-HorizontalAlign="Right">
                                                        </telerik:RadTextBox>
                                                    </td>
                                                    <td style="white-space: nowrap;">
                                                        <asp:Label ID="lblAppliedAmount" runat="server" Text="Applied ">
                                                        </asp:Label>
                                                    </td>
                                                    <td>
                                                        <telerik:RadTextBox ID="rtbAppliedAmount" runat="server" ReadOnly="true" Width="90px" ClientEvents-OnMouseOver="rtbAppliedAmount_OnMouseOver" ClientEvents-OnMouseOut="rtbAppliedAmount_OnMouseOut"
                                                            onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                            EnabledStyle-HorizontalAlign="Right">
                                                        </telerik:RadTextBox>
                                                    </td>
                                                </tr>
                                            </table>
                                            <table id="tblInvoiceApply" runat="server" width="100%">
                                                <tr>
                                                    <td id="tdApplyInvRec" runat="server" width="100%">
                                                        <telerik:RadGrid ID="rgApply" runat="server" AllowFilteringByColumn="false" AllowSorting="false"
                                                            Width="100%" AutoGenerateColumns="false" PageSize="100">
                                                            <ClientSettings>
                                                                <Selecting AllowRowSelect="true"></Selecting>
                                                                <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                                                <ClientEvents OnGridCreated="rgApply_OnGridCreated" OnCommand="rgApply_OnCommand"
                                                                    OnRowDataBound="rgApply_OnRowDataBound" />
                                                            </ClientSettings>
                                                            <MasterTableView AllowMultiColumnSorting="true" CommandItemDisplay="Top" TableLayout="Fixed"
                                                                ClientDataKeyNames="repr_inv_id,open_amount,total_amount,writeoff_memo,memo">
                                                                <NoRecordsTemplate>
                                                                    No records to display.
                                                                </NoRecordsTemplate>
                                                                <CommandItemTemplate>
                                                                    <table width="100%">
                                                                        <tr>
                                                                            <td style="width: 20px">
                                                                                <asp:ImageButton ID="ibSaveChanges" runat="server" ImageUrl="~\Picture\Save.gif" ToolTip="Save changes"
                                                                                    TabIndex="1" OnClientClick=" return ibSaveChanges_OnClientClick(this)" />
                                                                            </td>
                                                                            <td style="width: 75px">
                                                                                <asp:LinkButton ID="lbSaveChanges" runat="server" Text="Save changes" TabIndex="2" ToolTip="Save changes"
                                                                                    OnClientClick=" return ibSaveChanges_OnClientClick(this)"></asp:LinkButton>
                                                                            </td>
                                                                            <td style="width: 20px">
                                                                                <asp:ImageButton ID="ibCancelChanges" runat="server" ImageUrl="~\Picture\Cancel.gif" ToolTip="Cancel changes"
                                                                                    TabIndex="3" OnClientClick="return ibCancelChanges_OnClientClick(this)" />
                                                                            </td>
                                                                            <td style="white-space: nowrap;">
                                                                                <asp:LinkButton ID="lbCancelChanges" runat="server" Text="Cancel changes" TabIndex="4" ToolTip="Cancel changes"
                                                                                    OnClientClick="return ibCancelChanges_OnClientClick(this)"></asp:LinkButton>
                                                                            </td>
                                                                            <td style="width: 20px" align="right">
                                                                                <asp:ImageButton ID="ibRefreshReceiptsHdr" runat="server" ToolTip="Refresh" ImageUrl="~\Picture\Refresh.png"
                                                                                    OnClientClick=" return ibRefreshReceiptsHdr_OnClientClick(this)" />
                                                                            </td>
                                                                        </tr>
                                                                    </table>
                                                                </CommandItemTemplate>
                                                                <Columns>
                                                                    <telerik:GridBoundColumn DataField="repr_inv_id" FilterControlAltText="Filter repr_inv_id column"
                                                                        AutoPostBackOnFilter="true" HeaderText="Invoice #" UniqueName="repr_inv_id" SortExpression="repr_inv_id,open_amount"
                                                                        FilterControlWidth="70px" CurrentFilterFunction="EqualTo">
                                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="110px" />
                                                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Right" Wrap="false" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn DataField="inv_date" FilterControlAltText="Filter inv_date column"
                                                                        AutoPostBackOnFilter="true" HeaderText="Date" UniqueName="inv_date" SortExpression="inv_date"
                                                                        FilterControlWidth="70px" CurrentFilterFunction="EqualTo">
                                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="110px" />
                                                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" Wrap="false" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn DataField="total_amount" FilterControlAltText="Filter total_amount column"
                                                                        AutoPostBackOnFilter="true" HeaderText="Invoice Amount" UniqueName="total_amount"
                                                                        SortExpression="total_amount" FilterControlWidth="70px" CurrentFilterFunction="EqualTo">
                                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="110px" />
                                                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Right" Wrap="false" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridTemplateColumn HeaderText="Applied Amount" UniqueName="applied_amount"
                                                                        AllowFiltering="false">
                                                                        <ItemTemplate>
                                                                            <telerik:RadNumericTextBox ID="rntbAppAmt" runat="server" Width="180px" ClientEvents-OnValueChanged="rntbAppAmt_OnValueChanged" IncrementSettings-InterceptArrowKeys="false" IncrementSettings-InterceptMouseWheel="false"
                                                                                ClientEvents-OnValueChanging="rntbAppAmt_OnValueChanging" ClientEvents-OnKeyPress="RestrictEnterKey" MaxLength="13">
                                                                                <EnabledStyle CssClass="RightAlign" />
                                                                            </telerik:RadNumericTextBox>
                                                                            <asp:HiddenField ID="hfInvOpenAmt" runat="server" Value="0" />
                                                                            <asp:HiddenField ID="hfInvAppAmt" runat="server" Value="0" />
                                                                            <asp:HiddenField ID="hfwriteoffAmt" runat="server" Value="0" />
                                                                            <asp:HiddenField ID="hfwriteoffmemo" runat="server" />
                                                                        </ItemTemplate>
                                                                        <HeaderStyle Font-Bold="true" HorizontalAlign="Center" Width="120px" />
                                                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Right" Wrap="false" />
                                                                    </telerik:GridTemplateColumn>
                                                                    <telerik:GridTemplateColumn HeaderText="Writeoff Amount" UniqueName="writeoff_amount"
                                                                        AllowFiltering="false">
                                                                        <ItemTemplate>
                                                                            <telerik:RadNumericTextBox ID="rntbwriteoffAmt" runat="server" Width="180px" ClientEvents-OnValueChanged="rntbwriteoffAmt_OnValueChanged" IncrementSettings-InterceptArrowKeys="false" IncrementSettings-InterceptMouseWheel="false"
                                                                                ClientEvents-OnValueChanging="rntbwriteoffAmt_OnValueChanging" ClientEvents-OnKeyPress="RestrictEnterKey" MaxLength="13">
                                                                                <EnabledStyle CssClass="RightAlign" />
                                                                            </telerik:RadNumericTextBox>
                                                                        </ItemTemplate>
                                                                        <HeaderStyle Font-Bold="true" HorizontalAlign="Center" Width="120px" />
                                                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Right" Wrap="false" />
                                                                    </telerik:GridTemplateColumn>
                                                                    <telerik:GridTemplateColumn HeaderText="Memo" UniqueName="writeoff_memo"
                                                                        AllowFiltering="false">
                                                                        <ItemTemplate>
                                                                            <telerik:RadTextBox ID="rtbWriteoffMemo" runat="server" Width="180px" ClientEvents-OnValueChanged="rtbWriteoffMemo_OnValueChanged"
                                                                                MaxLength="250" IncrementSettings-InterceptArrowKeys="false" IncrementSettings-InterceptMouseWheel="false"
                                                                                ClientEvents-OnKeyPress="RestrictEnterKey" ClientEvents-OnBlur="rtbWriteoffMemo_OnBlur">
                                                                                <EnabledStyle CssClass="LeftAlign" />
                                                                            </telerik:RadTextBox>
                                                                        </ItemTemplate>
                                                                        <HeaderStyle Font-Bold="true" HorizontalAlign="Center" Width="120px" />
                                                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" Wrap="true" />
                                                                    </telerik:GridTemplateColumn>
                                                                    <telerik:GridBoundColumn DataField="open_amount" FilterControlAltText="Filter open_amount column"
                                                                        AutoPostBackOnFilter="true" HeaderText="Open Amount" UniqueName="open_amount"
                                                                        SortExpression="open_amount" FilterControlWidth="70px" CurrentFilterFunction="EqualTo">
                                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="110px" />
                                                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Right" Wrap="false" />
                                                                    </telerik:GridBoundColumn>
                                                                </Columns>
                                                            </MasterTableView>
                                                        </telerik:RadGrid>
                                                        <asp:HiddenField ID="hfReprRepId" runat="server" Value="0" />
                                                        <asp:HiddenField ID="hfPreAppAmt" runat="server" Value="0" />
                                                    </td>
                                                </tr>
                                            </table>
                                        </td>
                                    </tr>
                                </table>
                            </telerik:RadPageView>
                            <telerik:RadPageView ID="rpvQueryReceipt" runat="server" Width="100%">
                                <table id="tblQueryReceipt" runat="server" width="100%" style="table-layout: fixed;">
                                    <tr>
                                        <td>
                                            <table>
                                                <tr>
                                                    <td style="white-space: nowrap;">
                                                        <asp:Label ID="lblActiveGrp" Text="Group #" runat="server"></asp:Label>
                                                    </td>
                                                    <td width="5px"></td>
                                                    <td>
                                                        <telerik:RadComboBox ID="rcbActiveGrp" runat="server" AppendDataBoundItems="true"
                                                            OnClientKeyPressing="OnClientKeyPressing" Width="170px" DropDownWidth="550px"
                                                            EnableLoadOnDemand="true" ChangeTextOnKeyBoardNavigation="true" MarkFirstMatch="true"
                                                            AutoPostBack="false" HighlightTemplatedItems="true" OnClientItemsRequesting="rcbGroup_OnClientItemsRequesting"
                                                            OnClientItemsRequested="rcb_OnClientItemsRequested" DataValueField="grp_id" DataTextField="grp_num"
                                                            OnClientSelectedIndexChanged="rcbActiveGrp_OnClientSelectedIndexChanged" OnClientDropDownClosed="rcbActiveGrp_OnClientDropDownClosed" OnClientDropDownOpening="">
                                                            <HeaderTemplate>
                                                                <table>
                                                                    <tr>
                                                                        <td align="left" style="width: 100px;">
                                                                            <asp:Label ID="lblActiveGroupNum" runat="server" Text="Group Num"></asp:Label>
                                                                        </td>
                                                                        <td align="left" style="width: 230px;">
                                                                            <asp:Label ID="lblActiveGroupName" runat="server" Text="Name"></asp:Label>
                                                                        </td>
                                                                    </tr>
                                                                </table>
                                                            </HeaderTemplate>
                                                            <ClientItemTemplate>
                                                                <table>
                                                                    <tr>
                                                                        <td align="left" style="width: 100px;">
                                                                            #= Text #
                                                                        </td>
                                                                        <td align="left" style="width: 230px;">
                                                                            #= Attributes.name # 
                                                                        </td>
                                                                    </tr>
                                                                </table>
                                                            </ClientItemTemplate>
                                                            <WebServiceSettings Path="../wsRepricingInv.asmx" Method="ActiveContractGrp">
                                                            </WebServiceSettings>
                                                        </telerik:RadComboBox>
                                                    </td>
                                                    <td width="10px"></td>
                                                    <td style="white-space: nowrap;">
                                                        <asp:Label ID="lblActivename" Text="Group Name" runat="server" />
                                                    </td>
                                                    <td width="5px"></td>
                                                    <td>
                                                        <telerik:RadTextBox ID="rtbActiveGrp" runat="server" ReadOnly="true" Width="300px">
                                                        </telerik:RadTextBox>
                                                    </td>
                                                </tr>
                                            </table>
                                            <table id="tblRepInvReceiptQuery" width="100%" runat="server">
                                                <tr>
                                                    <td>
                                                        <telerik:RadGrid ID="rgRepInvReceiptQuery" runat="server" AllowSorting="true" AllowMultiColumnSorting="true"
                                                            AllowFilteringByColumn="true" AllowPaging="true" PagerStyle-AlwaysVisible="true"
                                                            PageSize="50" OnKeyDown="rgRepInvReceiptQuery_OnkeyDown(this, event);">
                                                            <ClientSettings Selecting-AllowRowSelect="true">
                                                                <ClientEvents OnGridCreated="rgRepInvReceiptQuery_OnGridCreated" OnCommand="rgRepInvReceiptQuery_OnCommand"
                                                                    OnRowSelected="rgRepInvReceiptQuery_OnRowSelected" OnRowDataBound="rgRepInvReceiptQuery_OnRowDataBound" />
                                                                <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                                            </ClientSettings>
                                                            <MasterTableView AutoGenerateColumns="False" CommandItemDisplay="Top" AllowMultiColumnSorting="true"
                                                                ClientDataKeyNames="repr_recp_id, document_num ">
                                                                <NoRecordsTemplate>
                                                                    <center>
                                                                        No Receipt records to display.</center>
                                                                </NoRecordsTemplate>
                                                                <CommandItemTemplate>
                                                                    <table width="100%">
                                                                        <tr>
                                                                            <td style="white-space: nowrap; width: 50px;">
                                                                                <asp:Label ID="lblRepricingInvoiceReceipts" runat="server" Text="Receipts" />
                                                                            </td>
                                                                            <td align="center" style="white-space: nowrap;">
                                                                                <asp:LinkButton ID="lnkGetInvoiceReceipts" runat="server" Text="Get Receipts (F8)" CommandName="Rebind"
                                                                                    OnClientClick="return lnkGetInvoiceReceipts_OnClientClicking(this);">
                                                                                </asp:LinkButton>
                                                                            </td>
                                                                            <td align="right" style="white-space: nowrap; width: 70px;">
                                                                                <asp:LinkButton ID="lnkQueryReciptClearFilter" runat="server" Text="Clear Filter"
                                                                                    OnClientClick="return lnkQueryReciptClearFilter_OnClientClick(this);" CommandName="Clear Filter">
                                                                                </asp:LinkButton>
                                                                            </td>
                                                                            <td align="right" style="white-space: nowrap; width: 63px;">
                                                                                <asp:LinkButton ID="lnkQueryReciptShowHideFilter" runat="server" Text="Show Filter"
                                                                                    OnClientClick="return lnkQueryReciptShowHideFilter_OnClientClick(this);" CommandName="Show Filter">
                                                                                </asp:LinkButton>
                                                                            </td>
                                                                            <td align="right" width="20px" style="white-space: nowrap;">
                                                                                <asp:ImageButton ID="imgQueryReceiptRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                                    Width="18px" Height="18px" ToolTip="Refresh" OnClientClick="return imgQueryReceiptRefresh_OnClientClick(this);" />
                                                                            </td>
                                                                        </tr>
                                                                    </table>
                                                                </CommandItemTemplate>
                                                                <Columns>
                                                                    <telerik:GridTemplateColumn HeaderText="" ItemStyle-VerticalAlign="Top" Display="true" UniqueName="attachment"
                                                                        AllowFiltering="false" AllowSorting="false">
                                                                        <ItemTemplate>
                                                                            <asp:ImageButton ID="imgbtnReprAttach" runat="server" ToolTip="Attachment" ImageUrl="~/Picture/paper_clip.png"
                                                                                Width="18px" Height="18px" OnClientClick="return imgbtnReprAttachment_OnclientClick(this);" />
                                                                        </ItemTemplate>
                                                                        <HeaderStyle Width="10px" VerticalAlign="Top"></HeaderStyle>
                                                                        <ItemStyle HorizontalAlign="Center" Width="10px" VerticalAlign="Top" />
                                                                    </telerik:GridTemplateColumn>
                                                                    <telerik:GridBoundColumn DataField="repr_recp_id " HeaderText="ReceiptID" SortExpression="repr_recp_id"
                                                                        UniqueName="repr_recp_id" FilterControlAltText="Filter ReceiptID column" AutoPostBackOnFilter="false"
                                                                        Display="false">
                                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="False"
                                                                            Width="0px" />
                                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="0px" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn DataField="document_num" FilterControlAltText="Filter document_num column"
                                                                        HeaderText="Document #" SortExpression="document_num" UniqueName="document_num"
                                                                        FilterControlWidth="172px" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="False"
                                                                            Width="20px" />
                                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="20px" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn DataField="batch_date" FilterControlAltText="Filter batch_date column"
                                                                        AutoPostBackOnFilter="true" HeaderText="Date" UniqueName="batch_date" SortExpression="batch_date"
                                                                        FilterControlWidth="200px" CurrentFilterFunction="EqualTo">
                                                                        <FilterTemplate>
                                                                            <telerik:RadDatePicker ID="rdpBatchDate" runat="server" Width="192px" MinDate="01-01-1990"
                                                                                MaxDate="01-01-3000" DatePopupButton-Visible="false">
                                                                                <DateInput ID="dirdpBatchDate" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                                                                                    ClientEvents-OnBlur="rdpBatchDate_OnBlur">
                                                                                </DateInput>
                                                                            </telerik:RadDatePicker>
                                                                            <script type="text/javascript">
                                                                                function rdpBatchDate_OnBlur(sender, args) {
                                                                                    if (sender.get_value() != "") {
                                                                                       var tableView = $find("<%# TryCast(Container, GridItem).OwnerTableView.ClientID %>");
                                                                                        var date = sender.get_selectedDate().format("MM-dd-yyyy");
                                                                                        tableView.filter("batch_date", date, "EqualTo");
                                                                                    }
                                                                                    else {
                                                                                         var tableView = $find("<%# TryCast(Container, GridItem).OwnerTableView.ClientID %>");
                                                                                        var date = sender.get_selectedDate();
                                                                                        tableView.filter("batch_date", date, "NoFilter");
                                                                                    }
                                                                                }
                                                                            </script>
                                                                        </FilterTemplate>
                                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="20px" />
                                                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" Wrap="false" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn DataField="payment_type" FilterControlAltText="Filter payment_type column"
                                                                        HeaderText="Document Type" SortExpression="payment_type" UniqueName="payment_type"
                                                                        AllowSorting="true" AutoPostBackOnFilter="false" FilterControlWidth="180px" CurrentFilterFunction="StartsWith">
                                                                        <FilterTemplate>
                                                                            <telerik:RadComboBox ID="rcbDocumentType" runat="server" Width="180px" TabIndex="3"
                                                                                SelectedValue='<%# TryCast(Container, GridItem).OwnerTableView.GetColumn("payment_type").CurrentFilterValue %>'
                                                                                MarkFirstMatch="true" Filter="StartsWith" ChangeTextOnKeyBoardNavigation="true"
                                                                                OnClientSelectedIndexChanged="rcbDocumentTypeIndexChanged" OnClientKeyPressing="OnClientKeyPressing">
                                                                                <Items>
                                                                                    <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                                                    <telerik:RadComboBoxItem runat="server" Text="CHECK" Value="CHECK" />
                                                                                    <telerik:RadComboBoxItem runat="server" Text="EFT" Value="EFT" />
                                                                                </Items>
                                                                            </telerik:RadComboBox>
                                                                            <telerik:RadScriptBlock ID="rsbFilPayType" runat="server">
                                                                                <script type="text/javascript">
                                                                                    function rcbDocumentTypeIndexChanged(sender, args) {
                                                                                        var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                                        if (args.get_item().get_value() == "All")
                                                                                            tableView.filter("payment_type", args.get_item().get_value(), "NoFilter");
                                                                                        else
                                                                                            tableView.filter("payment_type", args.get_item().get_value(), "EqualTo");
                                                                                    }

                                                                                </script>
                                                                            </telerik:RadScriptBlock>
                                                                        </FilterTemplate>
                                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                                            Width="20px" />
                                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="20px" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn DataField="amount" FilterControlAltText="Filter amount column" DataType="System.Decimal"
                                                                        HeaderText="Received Amount" SortExpression="amount" UniqueName="amount" FilterControlWidth="170px"
                                                                        AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo">
                                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="True"
                                                                            Width="20px" />
                                                                        <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="20px" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn DataField="open_amount" FilterControlAltText="Filter open_amount  column" DataType="System.Decimal"
                                                                        HeaderText="Open Amount" SortExpression="open_amount" UniqueName="open_amount"
                                                                        FilterControlWidth="170px" AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo">
                                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="True"
                                                                            Width="20px" />
                                                                        <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="20px" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn DataField="applied_amount" FilterControlAltText="Filter applied_amount column" DataType="System.Decimal"
                                                                        HeaderText="Applied Amount" SortExpression="applied_amount" UniqueName="applied_amount"
                                                                        FilterControlWidth="170px" AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo">
                                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="True"
                                                                            Width="20px" />
                                                                        <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="20px" />
                                                                    </telerik:GridBoundColumn> 
                                                                </Columns>
                                                            </MasterTableView>
                                                        </telerik:RadGrid>
                                                    </td>
                                                </tr>
                                            </table>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td>
                                            <table id="tblRepAppliedInv" width="100%" runat="server">
                                                <tr>
                                                    <td>
                                                        <telerik:RadGrid ID="rgRepAppiedInvQuery" runat="server" GridLines="None" AllowMultiColumnSorting="true" PageSize="50" OnkeyDown="rgRepAppiedInvQuery_OnkeyDown(this, event);"
                                                            GroupPanelPosition="Top" AllowFilteringByColumn="true" AllowSorting="true" Width="100%" AllowPaging="true" PagerStyle-AlwaysVisible="true">
                                                            <ClientSettings Selecting-AllowRowSelect="true">
                                                                <ClientEvents OnGridCreated="rgRepAppiedInvQuery_OnGridCreated" OnCommand="rgRepAppiedInvQuery_OnCommand" />
                                                                <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                                            </ClientSettings>
                                                            <MasterTableView AutoGenerateColumns="False" CommandItemDisplay="Top" AllowMultiColumnSorting="true" Width="100%">
                                                                <NoRecordsTemplate>
                                                                    <center>
                                                                        No Applied Invoice records to display.</center>
                                                                </NoRecordsTemplate>
                                                                <CommandItemTemplate>
                                                                    <table width="100%">
                                                                        <tr>
                                                                            <td style="white-space: nowrap; width: 33px;">
                                                                                <asp:Label ID="lblRepAppliedInvoice" runat="server" Text="Applied Invoices" />
                                                                            </td>
                                                                            <td align="center" style="white-space: nowrap;">
                                                                                <asp:LinkButton ID="lnkGetAppliedInvoices" runat="server" Text="Get Applied Invoices (F8)" CommandName="Rebind"
                                                                                    OnClientClick="return lnkGetAppliedInvoices_OnClientClicking(this);">
                                                                                </asp:LinkButton>
                                                                            </td>
                                                                            <td align="right" style="white-space: nowrap; width: 70px;">
                                                                                <asp:LinkButton ID="lnkRepAppClearFilter" runat="server" Text="Clear Filter" OnClientClick="return lnkRepAppClearFilter_OnClientClick(this);">
                                                                                </asp:LinkButton>
                                                                            </td>
                                                                            <td align="right" style="white-space: nowrap; width: 63px;">
                                                                                <asp:LinkButton ID="lnkRepAppShowHideFilter" runat="server" Text="Show Filter" OnClientClick="return lnkRepAppShowHideFilter_OnClientClick(this);">
                                                                                </asp:LinkButton>
                                                                            </td>
                                                                            <td align="right" width="20px" style="white-space: nowrap;">
                                                                                <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                                    Width="18px" Height="18px" ToolTip="Refresh" OnClientClick="return imgRepAppRefresh_OnClientClick(this);" />
                                                                            </td>
                                                                        </tr>
                                                                    </table>
                                                                </CommandItemTemplate>
                                                                <Columns>
                                                                    <telerik:GridBoundColumn DataField="repr_inv_id" FilterControlAltText="Filter repr_inv_id column"
                                                                        HeaderText="Invoice #" SortExpression="repr_inv_id" UniqueName="repr_inv_id"
                                                                        FilterControlWidth="153px" CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true">
                                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="False"
                                                                            Width="5px" />
                                                                        <ItemStyle HorizontalAlign="right" VerticalAlign="Top" Width="5px" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn DataField="last_update_date" FilterControlAltText="Filter last_update_date column"
                                                                        AutoPostBackOnFilter="true" HeaderText="Applied Date" UniqueName="last_update_date" SortExpression="last_update_date"
                                                                        FilterControlWidth="100%" CurrentFilterFunction="EqualTo">
                                                                        <FilterTemplate>
                                                                            <telerik:RadDatePicker ID="rdpAppliedDate" runat="server" Width="218px" MinDate="01-01-1990"
                                                                                MaxDate="01-01-3000" DatePopupButton-Visible="false">
                                                                                <DateInput ID="dirdpAppliedDate" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                                                                                    ClientEvents-OnBlur="rdpAppliedDate_OnBlur">
                                                                                </DateInput>
                                                                            </telerik:RadDatePicker>
                                                                            <script type="text/javascript">
                                                                                function rdpAppliedDate_OnBlur(sender, args) {
                                                                                    if (sender.get_value() != "") {
                                                                                        var tableView = $find("<%# TryCast(Container, GridItem).OwnerTableView.ClientID %>");
                                                                                        var date = sender.get_selectedDate().format("MM-dd-yyyy");
                                                                                        tableView.filter("last_update_date", date, "EqualTo");
                                                                                    }
                                                                                    else {
                                                                                        var tableView = $find("<%# TryCast(Container, GridItem).OwnerTableView.ClientID %>");
                                                                                        var date = sender.get_selectedDate();
                                                                                        tableView.filter("last_update_date", date, "NoFilter");
                                                                                    }
                                                                                }
                                                                            </script>
                                                                        </FilterTemplate>
                                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="6px" />
                                                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" Wrap="false" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn DataField="total_amount" DataType="System.Decimal" FilterControlAltText="Filter total_amount column"
                                                                        HeaderText="Invoice Amount" SortExpression="total_amount" UniqueName="total_amount"
                                                                        FilterControlWidth="192px" AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo">
                                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="False"
                                                                            Width="6px" />
                                                                        <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="6px" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn DataField="applied_amount" FilterControlAltText="Filter applied_amount column" DataType="System.Decimal"
                                                                        HeaderText="Applied Amount" SortExpression="applied_amount" UniqueName="applied_amount"
                                                                        FilterControlWidth="192px" AutoPostBackOnFilter="true"
                                                                        CurrentFilterFunction="EqualTo">
                                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="False"
                                                                            Width="6px" />
                                                                        <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="6px" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn DataField="open_amount" DataType="System.Decimal" FilterControlAltText="Filter open_amount column"
                                                                        HeaderText="Open Amount" SortExpression="open_amount" UniqueName="open_amount"
                                                                        FilterControlWidth="153px" AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo">
                                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="False"
                                                                            Width="5px" />
                                                                        <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="5px" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn DataField="writeoff_amount" DataType="System.Decimal" FilterControlAltText="Filter writeoff_amount column"
                                                                        HeaderText="Writeoff Amount" SortExpression="writeoff_amount" UniqueName="writeoff_amount"
                                                                        FilterControlWidth="150px" AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo">
                                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="False"
                                                                            Width="5px" />
                                                                        <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="5px" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn DataField="writeoff_memo" FilterControlAltText="Filter writeoff_memo column"
                                                                        HeaderText="Memo" SortExpression="writeoff_memo" UniqueName="writeoff_memo"
                                                                        FilterControlWidth="150px" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" 
                                                                            Width="5px" />
                                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="5px" Wrap="true" />
                                                                    </telerik:GridBoundColumn>

                                                                </Columns>
                                                            </MasterTableView>
                                                        </telerik:RadGrid>
                                                    </td>
                                                </tr>
                                            </table>
                                        </td>
                                    </tr>
                                </table>
                            </telerik:RadPageView>
                            <telerik:RadPageView ID="rpvQueryInvoice" runat="server" Width="100%">
                                <table id="tblQueryInvoice" runat="server" width="100%">
                                    <tr>
                                        <td>
                                            <table>
                                                <tr>
                                                    <td style="white-space: nowrap;">
                                                        <asp:Label ID="lblActGrp" Text="Group #" runat="server"></asp:Label>
                                                    </td>
                                                    <td width="5px"></td>
                                                    <td>
                                                        <telerik:RadComboBox ID="rcbActGrp" runat="server" AppendDataBoundItems="true"
                                                            OnClientKeyPressing="OnClientKeyPressing" Width="170px" DropDownWidth="550px"
                                                            EnableLoadOnDemand="true" ChangeTextOnKeyBoardNavigation="true" MarkFirstMatch="true"
                                                            AutoPostBack="false" HighlightTemplatedItems="true" OnClientItemsRequesting="rcbGroup_OnClientItemsRequesting"
                                                            OnClientItemsRequested="rcb_OnClientItemsRequested" DataValueField="grp_id" DataTextField="grp_num"
                                                            OnClientSelectedIndexChanged="rcbActGroup_OnClientSelectedIndexChanged" OnClientDropDownClosed="rcbActGrp_OnClientDropDownClosed" OnClientDropDownOpening="">
                                                            <HeaderTemplate>
                                                                <table>
                                                                    <tr>
                                                                        <td align="left" style="width: 100px;">
                                                                            <asp:Label ID="lblActGroupNum" runat="server" Text="Group Num"></asp:Label>
                                                                        </td>
                                                                        <td align="left" style="width: 230px;">
                                                                            <asp:Label ID="lblActGroupName" runat="server" Text="Name"></asp:Label>
                                                                        </td>
                                                                    </tr>
                                                                </table>
                                                            </HeaderTemplate>
                                                            <ClientItemTemplate>
                                                                <table>
                                                                    <tr>
                                                                        <td align="left" style="width: 100px;">
                                                                            #= Text #
                                                                        </td>
                                                                        <td align="left" style="width: 230px;">
                                                                            #= Attributes.name # 
                                                                        </td>
                                                                    </tr>
                                                                </table>
                                                            </ClientItemTemplate>
                                                            <WebServiceSettings Path="../wsRepricingInv.asmx" Method="ActiveContractGrp">
                                                            </WebServiceSettings>
                                                        </telerik:RadComboBox>
                                                    </td>
                                                    <td width="10px"></td>
                                                    <td style="white-space: nowrap;">
                                                        <asp:Label ID="lblActName" Text="Group Name" runat="server" />
                                                    </td>
                                                    <td width="5px"></td>
                                                    <td width="150px">
                                                        <telerik:RadTextBox ID="rtbActGrp" runat="server" ReadOnly="true" Width="300px">
                                                        </telerik:RadTextBox>
                                                    </td>
                                                    <td width="5px"></td>
                                                </tr>
                                            </table>
                                            <table width="100%" runat="server" style="table-layout: fixed">
                                                <tr>
                                                    <td>
                                                        <telerik:RadGrid ID="rgQueryInvApplied" runat="server" Width="100%" GroupPanelPosition="Top" ResolvedRenderMode="classic"
                                                            AllowSorting="true" AllowMultiColumnSorting="true" AllowFilteringByColumn="true" GridLines="None"
                                                            PagerStyle-AlwaysVisible="true" AllowPaging="true" OnkeyDown="AppgridKeyDown(event);" PageSize="100" AllowMultiRowSelection="true">
                                                            <ClientSettings Selecting-AllowRowSelect="true" EnablePostBackOnRowClick="false">
                                                                <ClientEvents OnGridCreated="rgQueryInvApplied_OnGridCreated" OnCommand="rgQueryInvApplied_OnCommand" OnRowSelected="rgQueryInvApplied_OnRowSelected" OnRowDataBound="rgQueryInvApplied_OnRowDataBound" />
                                                                <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                                            </ClientSettings>
                                                            <MasterTableView AutoGenerateColumns="False" ClientDataKeyNames="repr_inv_id,inv_date, applied_amount, writeoff_amount,status,cancel_reason,last_updated_by"
                                                                CommandItemDisplay="Top" AllowMultiColumnSorting="true">
                                                                <NoRecordsTemplate>
                                                                    <center>
                                                                        No Applied Invoice records to display.
                                                                    </center>
                                                                </NoRecordsTemplate>
                                                                <CommandItemTemplate>
                                                                    <table width="100%">
                                                                        <tr>
                                                                            <td style="white-space: nowrap; width: 205px;">
                                                                                <asp:Label ID="lblQueryInvoice" runat="server" Text="Invoices" />
                                                                            </td>
                                                                            <td style="white-space: nowrap;" align="center">
                                                                                <asp:LinkButton ID="lnkGetAppRecord" runat="server" Text="Get Invoices (F8)"
                                                                                    AutoPostBack="true" OnClientClick="return lnkGetAppRecord_OnClientClick(this)"
                                                                                    ToolTip="Get Invoices (F8)">
                                                                                </asp:LinkButton>
                                                                            </td>
                                                                            <td align="right" width="10px" valign="top" style="white-space: nowrap; height: 12px">
                                                                                <asp:CheckBox ID="cbShowAll" runat="server" AutoPostBack="false" onclick="return cbShowAll_onclick(this);" />
                                                                            </td>
                                                                            <td align="right" width="45px" style="white-space: nowrap;">
                                                                                <asp:Label ID="lblShowAll" runat="server" Text="Show Cancelled Invoices" SkinID="NoBold"></asp:Label>
                                                                            </td>
                                                                            <td align="right" style="white-space: nowrap; width: 80px;">
                                                                                <asp:LinkButton ID="lnkAppClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                                                    OnClientClick="return lnkAppClearFilter_OnClientClick(this);">
                                                                                </asp:LinkButton>
                                                                            </td>
                                                                            <td align="right" style="white-space: nowrap; width: 63px;">
                                                                                <asp:LinkButton ID="lnkAppShowHideFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"
                                                                                    OnClientClick="return lnkAppShowHideFilter_OnClientClick(this);">
                                                                                </asp:LinkButton>
                                                                            </td>
                                                                            <td align="right" width="25px" style="white-space: nowrap;">
                                                                                <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png" Width="18px" Height="18px"
                                                                                    ToolTip="Refresh" CommandName="RebindGrid" OnClientClick="return imgAppRefresh_OnClientClick(this);" />
                                                                            </td>
                                                                        </tr>
                                                                    </table>
                                                                </CommandItemTemplate>
                                                                <Columns>
                                                                    <telerik:GridTemplateColumn AllowFiltering="false">
                                                                        <ItemTemplate>
                                                                            <asp:LinkButton ID="lnkView" runat="server" Text="View" ForeColor="Blue"
                                                                                OnClientClick="return lnkView_OnClientClick(this)"></asp:LinkButton>
                                                                        </ItemTemplate>
                                                                        <HeaderStyle Width="40px" HorizontalAlign="Center" />
                                                                        <ItemStyle Width="40px" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" />
                                                                    </telerik:GridTemplateColumn>
                                                                    <telerik:GridTemplateColumn AllowFiltering="false" UniqueName="Export">
                                                                        <ItemTemplate>
                                                                            <asp:LinkButton ID="lnkDetails" runat="server" Text="Details" ForeColor="Blue"
                                                                                OnClientClick="return lnkDetails_OnClientClick(this)"></asp:LinkButton>
                                                                        </ItemTemplate>
                                                                        <HeaderStyle Width="40px" HorizontalAlign="Center" />
                                                                        <ItemStyle Width="40px" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" />
                                                                    </telerik:GridTemplateColumn>
                                                                    <telerik:GridBoundColumn DataField="repr_inv_id" FilterControlAltText="Filter repr_inv_id column" HeaderText="Invoice #"
                                                                        SortExpression="repr_inv_id" UniqueName="repr_inv_id" AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo"
                                                                        FilterControlWidth="45px">
                                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="60px" />
                                                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Right" Width="60px" Wrap="false" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn DataField="inv_date" FilterControlAltText="Filter inv_date column"
                                                                        AutoPostBackOnFilter="true" HeaderText="Invoice Date" UniqueName="inv_date" SortExpression="inv_date"
                                                                        FilterControlWidth="70px" CurrentFilterFunction="EqualTo">
                                                                        <FilterTemplate>
                                                                            <telerik:RadDatePicker ID="rdpInvDate" runat="server" Width="135px" MinDate="01-01-1990"
                                                                                MaxDate="01-01-3000" DatePopupButton-Visible="false">
                                                                                <DateInput ID="dirdpInvDate" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                                                                                    ClientEvents-OnBlur="rdpInvDate_OnBlur">
                                                                                </DateInput>
                                                                            </telerik:RadDatePicker>
                                                                            <script type="text/javascript">
                                                                                function rdpInvDate_OnBlur(sender, args) {
                                                                                    if (sender.get_value() != "") {
                                                                                         var tableView = $find("<%# TryCast(Container, GridItem).OwnerTableView.ClientID %>");
                                                                                        var date = sender.get_selectedDate().format("MM-dd-yyyy");
                                                                                        tableView.filter("inv_date", date, "EqualTo");
                                                                                    }
                                                                                    else {
                                                                                          var tableView = $find("<%# TryCast(Container, GridItem).OwnerTableView.ClientID %>");
                                                                                        var date = sender.get_selectedDate();
                                                                                        tableView.filter("inv_date", date, "NoFilter");
                                                                                    }
                                                                                }
                                                                            </script>
                                                                        </FilterTemplate>
                                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="100px" />
                                                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" Wrap="false" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn DataField="status" FilterControlAltText="Filter status column" HeaderText="Status"
                                                                        SortExpression="status" UniqueName="status" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith"
                                                                        FilterControlWidth="75px">
                                                                        <FilterTemplate>
                                                                            <telerik:RadComboBox ID="rcbstatus" runat="server" Filter="StartsWith" AutoPostBack="false"
                                                                                MarkFirstMatch="true" OnClientSelectedIndexChanged="rcbstatus_OnClientSelectedIndexChanged"
                                                                                Width="90px" SelectedValue='<%# TryCast(Container, GridItem).OwnerTableView.GetColumn("status").CurrentFilterValue %>'>
                                                                                <Items>
                                                                                    <telerik:RadComboBoxItem runat="server" Text="ALL" Value="ALL" Selected="true" />
                                                                                    <telerik:RadComboBoxItem runat="server" Text="NEW" Value="NEW" />
                                                                                    <telerik:RadComboBoxItem runat="server" Text="APPROVED" Value="APPROVED" />
                                                                                    <telerik:RadComboBoxItem runat="server" Text="CANCELLED" Value="CANCELLED" />
                                                                                </Items>
                                                                            </telerik:RadComboBox>
                                                                            <telerik:RadScriptBlock ID="rsbstatus" runat="server">
                                                                                <script type="text/javascript">
                                                                                    function rcbstatus_OnClientSelectedIndexChanged(sender, args) {
                                                                                     var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                                        if (args.get_item().get_value() == "ALL")
                                                                                            tableView.filter("status", args.get_item().get_value(), "NoFilter");
                                                                                        else
                                                                                            tableView.filter("status", args.get_item().get_value(), "EqualTo");
                                                                                    }
                                                                                </script>
                                                                            </telerik:RadScriptBlock>
                                                                        </FilterTemplate>
                                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="70px" />
                                                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" Width="70px" Wrap="false" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn DataField="total_amount" DataType="System.Decimal"
                                                                        FilterControlAltText="Filter total_amount column" HeaderText="Invoice Amount" SortExpression="total_amount"
                                                                        UniqueName="total_amount" FilterControlWidth="100px" CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true">
                                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="100px" />
                                                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Right" Width="100px" Wrap="false" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn DataField="writeoff_amount" DataType="System.Decimal"
                                                                        FilterControlAltText="Filter writeoff_amount column" HeaderText="Writeoff Amount"
                                                                        SortExpression="writeoff_amount" UniqueName="writeoff_amount" FilterControlWidth="100px"
                                                                        CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true">
                                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="100px" />
                                                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Right" Width="100px" Wrap="false" />
                                                                    </telerik:GridBoundColumn>
                                                                      <telerik:GridBoundColumn DataField="writeoff_memo" FilterControlAltText="Filter writeoff_memo column" HeaderText="Memo"
                                                                        SortExpression="writeoff_memo" UniqueName="writeoff_memo" FilterControlWidth="100px"
                                                                        CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="100px" />
                                                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" Width="100px" Wrap="true" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn DataField="applied_amount" DataType="System.Decimal" FilterControlAltText="Filter applied_amount column"
                                                                        HeaderText="Applied Amount" SortExpression="applied_amount" UniqueName="applied_amount" FilterControlWidth="100px"
                                                                        AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo">
                                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="100px" />
                                                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Right" Width="100px" Wrap="false" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn DataField="open_amount" DataType="System.Decimal" FilterControlAltText="Filter open_amount column"
                                                                        HeaderText="Open Amount" SortExpression="open_amount" UniqueName="open_amount" FilterControlWidth="100px"
                                                                        AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo">
                                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="100px" />
                                                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Right" Width="100px" Wrap="false" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn DataField="cancel_reason" FilterControlAltText="Filter cancel_reason column"
                                                                        HeaderText="Cancel Reason" SortExpression="cancel_reason" UniqueName="cancel_reason" FilterControlWidth="100px"
                                                                        AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" MaxLength="4000">
                                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="100px" />
                                                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" Width="100px" Wrap="true" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn DataField="last_updated_by" FilterControlAltText="Filter last_updated_by column"
                                                                        HeaderText="Last Updated By" SortExpression="last_updated_by" UniqueName="last_updated_by" FilterControlWidth="100px"
                                                                        AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="100px" />
                                                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" Width="100px" Wrap="false" />
                                                                    </telerik:GridBoundColumn>
                                                                </Columns>
                                                            </MasterTableView>
                                                        </telerik:RadGrid>
                                                    </td>
                                                </tr>
                                                <tr>
                                                    <td>
                                                        <telerik:RadGrid ID="rgQueryInvReceipts" runat="server" Width="100%" GroupPanelPosition="Top" ResolvedRenderMode="classic"
                                                            AllowSorting="true" AllowMultiColumnSorting="true" AllowFilteringByColumn="true" AllowPaging="true" GridLines="None"
                                                            PagerStyle-AlwaysVisible="true" OnkeyDown="RecgridKeyDown(event);" PageSize="100">
                                                            <ClientSettings Selecting-AllowRowSelect="true" EnablePostBackOnRowClick="false">
                                                                <ClientEvents OnGridCreated="rgQueryInvReceipts_OnGridCreated" OnCommand="rgQueryInvReceipts_OnCommand" OnRowDataBound="rgQueryInvReceipts_OnRowDataBound" />
                                                                <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                                            </ClientSettings>
                                                            <MasterTableView AutoGenerateColumns="False" CommandItemDisplay="Top" AllowMultiColumnSorting="true" ClientDataKeyNames="repr_recp_id, document_num">
                                                                <NoRecordsTemplate>
                                                                    <center>
                                                                        No Receipts records to display.
                                                                    </center>
                                                                </NoRecordsTemplate>
                                                                <CommandItemTemplate>
                                                                    <table width="100%">
                                                                        <tr>
                                                                            <td style="white-space: nowrap; width: 43px;">
                                                                                <asp:Label ID="lblQueryInvoiceReceipts" runat="server" Text="Applied Receipts " />
                                                                            </td>
                                                                            <td style="white-space: nowrap" align="center">
                                                                                <asp:LinkButton ID="lnkGetRecRecord" runat="server" Text="Get Applied Receipts (F8)"
                                                                                    AutoPostBack="false" OnClientClick="return lnkGetRecRecord_OnClientClick(this);"
                                                                                    ToolTip="Get Applied Receipts (F8)">
                                                                                </asp:LinkButton>
                                                                            </td>
                                                                            <td align="right" style="white-space: nowrap; width: 80px;">
                                                                                <asp:LinkButton ID="lnkRecClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                                                    OnClientClick="return lnkRecClearFilter_OnClientClick(this);">
                                                                                </asp:LinkButton>
                                                                            </td>
                                                                            <td align="right" style="white-space: nowrap; width: 63px;">
                                                                                <asp:LinkButton ID="lnkRecShowHideFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"
                                                                                    OnClientClick="return lnkRecShowHideFilter_OnClientClick(this);">
                                                                                </asp:LinkButton>
                                                                            </td>
                                                                            <td align="right" width="25px" style="white-space: nowrap;">
                                                                                <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png" Width="18px" Height="18px"
                                                                                    ToolTip="Refresh" CommandName="RebindGrid" OnClientClick="return imgRecRefresh_OnClientClick(this);" />
                                                                            </td>
                                                                        </tr>
                                                                    </table>
                                                                </CommandItemTemplate>
                                                                <Columns>
                                                                    <telerik:GridTemplateColumn HeaderText="" ItemStyle-VerticalAlign="Top" Display="true" UniqueName="attachment"
                                                                        AllowFiltering="false" AllowSorting="false">
                                                                        <ItemTemplate>
                                                                            <asp:ImageButton ID="imgbtnReprAttach" runat="server" ToolTip="Attachment" ImageUrl="~/Picture/paper_clip.png"
                                                                                Width="18px" Height="18px" OnClientClick="return imgbtnReprAttachment_OnclientClick(this);" />
                                                                        </ItemTemplate>
                                                                        <HeaderStyle Width="50px" VerticalAlign="Top"></HeaderStyle>
                                                                        <ItemStyle HorizontalAlign="Center" Width="50px" VerticalAlign="Top" />
                                                                    </telerik:GridTemplateColumn>
                                                                    <telerik:GridBoundColumn DataField="document_num" FilterControlAltText="Filter document_num column"
                                                                        HeaderText="Document # " SortExpression="document_num" UniqueName="document_num" FilterControlWidth="290px"
                                                                        CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="100px" />
                                                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" Width="100px" Wrap="false" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridDateTimeColumn DataField="batch_date" FilterControlAltText="Filter batch_date column"
                                                                        HeaderText="Date" SortExpression="batch_date" UniqueName="batch_date" FilterControlWidth="290px"
                                                                        AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo" DataFormatString="{0:MM-dd-yyyy}"
                                                                        FilterDateFormat="MM-dd-yyyy" DataType="System.DateTime" PickerType="None">
                                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="100px" />
                                                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" Width="100px" Wrap="false" />
                                                                    </telerik:GridDateTimeColumn>
                                                                    <telerik:GridBoundColumn DataField="payment_type" FilterControlAltText="Filter payment_type column"
                                                                        HeaderText="Document Type" SortExpression="payment_type" UniqueName="payment_type" FilterControlWidth="70%"
                                                                        AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo">
                                                                        <FilterTemplate>
                                                                            <telerik:RadComboBox ID="rcbPaymentType" runat="server" Filter="StartsWith" AutoPostBack="false"
                                                                                MarkFirstMatch="true" OnClientSelectedIndexChanged="rcbPaymentType_OnClientSelectedIndexChanged"
                                                                                Width="280px" SelectedValue='<%# TryCast(Container, GridItem).OwnerTableView.GetColumn("payment_type").CurrentFilterValue %>'>
                                                                                <Items>
                                                                                    <telerik:RadComboBoxItem runat="server" Text="ALL" Value="ALL" Selected="true" />
                                                                                    <telerik:RadComboBoxItem runat="server" Text="CHECK" Value="CHECK" />
                                                                                    <telerik:RadComboBoxItem runat="server" Text="EFT" Value="EFT" />
                                                                                </Items>
                                                                            </telerik:RadComboBox>
                                                                            <telerik:RadScriptBlock ID="rsbPaymentType" runat="server">
                                                                                <script type="text/javascript">
                                                                                    function rcbPaymentType_OnClientSelectedIndexChanged(sender, args) {
                                                                                      var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                                        if (args.get_item().get_value() == "ALL")
                                                                                            tableView.filter("payment_type", args.get_item().get_value(), "NoFilter");
                                                                                        else
                                                                                            tableView.filter("payment_type", args.get_item().get_value(), "EqualTo");
                                                                                    }
                                                                                </script>
                                                                            </telerik:RadScriptBlock>
                                                                        </FilterTemplate>
                                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="90px" />
                                                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" Width="90px" Wrap="false" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn DataField="applied_amount" DataType="System.Decimal" FilterControlAltText="Filter applied_amount column"
                                                                        HeaderText="Applied Amount" SortExpression="applied_amount" UniqueName="applied_amount" FilterControlWidth="285px"
                                                                        AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo">
                                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="100px" />
                                                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Right" Width="100px" Wrap="false" />
                                                                    </telerik:GridBoundColumn>
                                                                </Columns>
                                                            </MasterTableView>
                                                        </telerik:RadGrid>
                                                    </td>
                                                </tr>
                                            </table>
                                        </td>
                                    </tr>
                                </table>
                            </telerik:RadPageView>
                            <telerik:RadPageView ID="rpvCancelInvoice" runat="server" Width="100%">
                                <table id="tblCancelInvoice" runat="server" width="100%">
                                    <tr>
                                        <td>
                                            <table>
                                                <tr>
                                                    <td style="white-space: nowrap;">
                                                        <asp:Label ID="lblCancelInvoiceGrp" Text="Group #" runat="server"></asp:Label>
                                                    </td>
                                                    <td width="5px"></td>
                                                    <td>
                                                        <telerik:RadComboBox ID="rcbCancelInvoiceGrp" runat="server" AppendDataBoundItems="true"
                                                            OnClientKeyPressing="OnClientKeyPressing" Width="170px" DropDownWidth="550px"
                                                            EnableLoadOnDemand="true" ChangeTextOnKeyBoardNavigation="true" MarkFirstMatch="true"
                                                            AutoPostBack="false" HighlightTemplatedItems="true" OnClientItemsRequesting="rcbGroup_OnClientItemsRequesting"
                                                            OnClientItemsRequested="rcb_OnClientItemsRequested" DataValueField="grp_id" DataTextField="grp_num"
                                                            OnClientSelectedIndexChanged="rcbCancelInvoiceGrp_OnClientSelectedIndexChanged" OnClientDropDownClosed="rcbCancelInvoiceGrp_OnClientDropDownClosed" OnClientDropDownOpening="">
                                                            <HeaderTemplate>
                                                                <table>
                                                                    <tr>
                                                                        <td align="left" style="width: 100px;">
                                                                            <asp:Label ID="lblActGroupNum" runat="server" Text="Group Num"></asp:Label>
                                                                        </td>
                                                                        <td align="left" style="width: 230px;">
                                                                            <asp:Label ID="lblActGroupName" runat="server" Text="Name"></asp:Label>
                                                                        </td>
                                                                    </tr>
                                                                </table>
                                                            </HeaderTemplate>
                                                            <ClientItemTemplate>
                                                                <table>
                                                                    <tr>
                                                                        <td align="left" style="width: 100px;">
                                                                            #= Text #
                                                                        </td>
                                                                        <td align="left" style="width: 230px;">
                                                                            #= Attributes.name # 
                                                                        </td>
                                                                    </tr>
                                                                </table>
                                                            </ClientItemTemplate>
                                                            <WebServiceSettings Path="../wsRepricingInv.asmx" Method="ActiveContractGrp">
                                                            </WebServiceSettings>
                                                        </telerik:RadComboBox>
                                                    </td>
                                                    <td width="10px"></td>
                                                    <td style="white-space: nowrap;">
                                                        <asp:Label ID="lblCancelInvoiceGrpName" Text="Group Name" runat="server" />
                                                    </td>
                                                    <td width="5px"></td>
                                                    <td width="150px">
                                                        <telerik:RadTextBox ID="rtbCancelInvoiceGrp" runat="server" ReadOnly="true" Width="300px">
                                                        </telerik:RadTextBox>
                                                    </td>
                                                    <td width="5px"></td>
                                                    <td>
                                                        <telerik:RadButton ID="rbCancelInvoice" runat="server" Text="Cancel Invoice" Style="text-align: center"
                                                            ToolTip="Cancel Invoice" OnClientClicking="rbCancelInvoice_OnClientClicking" AutoPostBack="false">
                                                        </telerik:RadButton>
                                                    </td>
                                                </tr>
                                            </table>
                                            <table width="100%" runat="server" style="table-layout: fixed">
                                                <tr>
                                                    <td>
                                                        <telerik:RadGrid ID="rgCancelInvoice" runat="server" Width="100%" GroupPanelPosition="Top" ResolvedRenderMode="classic"
                                                            AllowSorting="true" AllowMultiColumnSorting="true" AllowFilteringByColumn="true" GridLines="None"
                                                            PagerStyle-AlwaysVisible="true" AllowPaging="true" OnkeyDown="CancelgridKeyDown(event);" PageSize="100" AllowMultiRowSelection="false">
                                                            <ClientSettings Selecting-AllowRowSelect="true" EnablePostBackOnRowClick="false">
                                                                <ClientEvents OnGridCreated="rgCancelInvoice_OnGridCreated" OnCommand="rgCancelInvoice_OnCommand" OnRowSelected="rgCancelInvoice_OnRowSelected" OnRowDataBound="rgCancelInvoice_OnRowDataBound" OnRowSelecting="rgCancelInvoice_OnRowSelecting" OnDataBound="rgCancelInvoice_OnDataBound" />
                                                                <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                                            </ClientSettings>
                                                            <MasterTableView AutoGenerateColumns="False" ClientDataKeyNames="repr_inv_id,inv_date, applied_amount, writeoff_amount,status,cancel_reason,last_updated_by"
                                                                CommandItemDisplay="Top" AllowMultiColumnSorting="true">
                                                                <NoRecordsTemplate>
                                                                    <center>
                                                                        No Applied Invoice records to display.
                                                                    </center>
                                                                </NoRecordsTemplate>
                                                                <CommandItemTemplate>
                                                                    <table width="100%">
                                                                        <tr>
                                                                            <td style="white-space: nowrap; width: 205px;">
                                                                                <asp:Label ID="lblQueryInvoice" runat="server" Text="Invoices" />
                                                                            </td>
                                                                            <td style="white-space: nowrap;" align="center">
                                                                                <asp:LinkButton ID="lnkGetAppRecord" runat="server" Text="Get Invoices (F8)"
                                                                                    AutoPostBack="true" OnClientClick="return lnkCancelGetRecord_OnClientClick(this)"
                                                                                    ToolTip="Get Invoices (F8)">
                                                                                </asp:LinkButton>
                                                                            </td>
                                                                            <td align="right" width="10px" valign="top" style="white-space: nowrap; height: 12px">
                                                                                <asp:CheckBox ID="cbShowAll" runat="server" AutoPostBack="false" onclick="return cbCancelShowAll_onclick(this);" />
                                                                            </td>
                                                                            <td align="right" width="45px" style="white-space: nowrap;">
                                                                                <asp:Label ID="lblShowAll" runat="server" Text="Show Cancelled Invoices" SkinID="NoBold"></asp:Label>
                                                                            </td>
                                                                            <td align="right" style="white-space: nowrap; width: 80px;">
                                                                                <asp:LinkButton ID="lnkCancelClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                                                    OnClientClick="return lnkCancelClearFilter_OnClientClick(this);">
                                                                                </asp:LinkButton>
                                                                            </td>
                                                                            <td align="right" style="white-space: nowrap; width: 63px;">
                                                                                <asp:LinkButton ID="lnkCancelShowHideFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"
                                                                                    OnClientClick="return lnkCancelShowHideFilter_OnClientClick(this);">
                                                                                </asp:LinkButton>
                                                                            </td>
                                                                            <td align="right" width="25px" style="white-space: nowrap;">
                                                                                <asp:ImageButton ID="imgCancelRefresh" runat="server" ImageUrl="~/Picture/Refresh.png" Width="18px" Height="18px"
                                                                                    ToolTip="Refresh" CommandName="RebindGrid" OnClientClick="return imgCancelRefresh_OnClientClick(this);" />
                                                                            </td>
                                                                        </tr>
                                                                    </table>
                                                                </CommandItemTemplate>
                                                                <Columns>
                                                                    <telerik:GridClientSelectColumn UniqueName="Sel">
                                                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="30px" />
                                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="30px" />
                                                                    </telerik:GridClientSelectColumn>
                                                                    <telerik:GridTemplateColumn AllowFiltering="false">
                                                                        <ItemTemplate>
                                                                            <asp:LinkButton ID="lnkCancelView" runat="server" Text="View" ForeColor="Blue"
                                                                                OnClientClick="return lnkCancelView_OnClientClick(this)"></asp:LinkButton>
                                                                        </ItemTemplate>
                                                                        <HeaderStyle Width="40px" HorizontalAlign="Center" />
                                                                        <ItemStyle Width="40px" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" />
                                                                    </telerik:GridTemplateColumn>
                                                                    <telerik:GridTemplateColumn AllowFiltering="false" UniqueName="Export">
                                                                        <ItemTemplate>
                                                                            <asp:LinkButton ID="lnkCancelDetails" runat="server" Text="Details" ForeColor="Blue"
                                                                                OnClientClick="return lnkCancelDetails_OnClientClick(this)"></asp:LinkButton>
                                                                        </ItemTemplate>
                                                                        <HeaderStyle Width="40px" HorizontalAlign="Center" />
                                                                        <ItemStyle Width="40px" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" />
                                                                    </telerik:GridTemplateColumn>
                                                                    <telerik:GridBoundColumn DataField="repr_inv_id" FilterControlAltText="Filter repr_inv_id column" HeaderText="Invoice #"
                                                                        SortExpression="repr_inv_id" UniqueName="repr_inv_id" AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo"
                                                                        FilterControlWidth="45px">
                                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="60px" />
                                                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Right" Width="60px" Wrap="false" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn DataField="inv_date" FilterControlAltText="Filter inv_date column"
                                                                        AutoPostBackOnFilter="true" HeaderText="Invoice Date" UniqueName="inv_date" SortExpression="inv_date"
                                                                        FilterControlWidth="70px" CurrentFilterFunction="EqualTo">
                                                                        <FilterTemplate>
                                                                            <telerik:RadDatePicker ID="rdpInvDate" runat="server" Width="135px" MinDate="01-01-1990"
                                                                                MaxDate="01-01-3000" DatePopupButton-Visible="false">
                                                                                <DateInput ID="dirdpInvDate" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                                                                                    ClientEvents-OnBlur="rdpCanInvDate_OnBlur">
                                                                                </DateInput>
                                                                            </telerik:RadDatePicker>
                                                                             <script type="text/javascript">
                                                                                function rdpCanInvDate_OnBlur(sender, args) {
                                                                                    if (sender.get_value() != "") {
                                                                                         var tableView = $find("<%# TryCast(Container, GridItem).OwnerTableView.ClientID %>");
                                                                                        var date = sender.get_selectedDate().format("MM-dd-yyyy");
                                                                                        tableView.filter("inv_date", date, "EqualTo");
                                                                                    }
                                                                                    else {
                                                                                          var tableView = $find("<%# TryCast(Container, GridItem).OwnerTableView.ClientID %>");
                                                                                        var date = sender.get_selectedDate();
                                                                                        tableView.filter("inv_date", date, "NoFilter");
                                                                                    }
                                                                                }
                                                                            </script>
                                                                        </FilterTemplate>
                                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="100px" />
                                                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" Wrap="false" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn DataField="status" FilterControlAltText="Filter status column" HeaderText="Status"
                                                                        SortExpression="status" UniqueName="status" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith"
                                                                        FilterControlWidth="75px">
                                                                        <FilterTemplate>
                                                                            <telerik:RadComboBox ID="rcbstatus" runat="server" Filter="StartsWith" AutoPostBack="false"
                                                                                MarkFirstMatch="true" OnClientSelectedIndexChanged="rcbCanstatus_OnClientSelectedIndexChanged"
                                                                                Width="90px" SelectedValue='<%# TryCast(Container, GridItem).OwnerTableView.GetColumn("status").CurrentFilterValue %>'>
                                                                                <Items>
                                                                                    <telerik:RadComboBoxItem runat="server" Text="ALL" Value="ALL" Selected="true" />
                                                                                    <telerik:RadComboBoxItem runat="server" Text="NEW" Value="NEW" />
                                                                                    <telerik:RadComboBoxItem runat="server" Text="APPROVED" Value="APPROVED" />
                                                                                    <telerik:RadComboBoxItem runat="server" Text="CANCELLED" Value="CANCELLED" />
                                                                                </Items>
                                                                            </telerik:RadComboBox>
                                                                            <telerik:RadScriptBlock ID="rsbstatus" runat="server">
                                                                                <script type="text/javascript">
                                                                                   function rcbCanstatus_OnClientSelectedIndexChanged(sender, args) {
                                                                                     var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                                        if (args.get_item().get_value() == "ALL")
                                                                                            tableView.filter("status", args.get_item().get_value(), "NoFilter");
                                                                                        else
                                                                                            tableView.filter("status", args.get_item().get_value(), "EqualTo");
                                                                                    }
                                                                                </script>
                                                                            </telerik:RadScriptBlock>
                                                                        </FilterTemplate>
                                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="70px" />
                                                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" Width="70px" Wrap="false" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn DataField="total_amount" DataType="System.Decimal"
                                                                        FilterControlAltText="Filter total_amount column" HeaderText="Invoice Amount" SortExpression="total_amount"
                                                                        UniqueName="total_amount" FilterControlWidth="100px" CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true">
                                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="100px" />
                                                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Right" Width="100px" Wrap="false" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn DataField="writeoff_amount" DataType="System.Decimal"
                                                                        FilterControlAltText="Filter writeoff_amount column" HeaderText="Writeoff Amount"
                                                                        SortExpression="writeoff_amount" UniqueName="writeoff_amount" FilterControlWidth="100px"
                                                                        CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true">
                                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="100px" />
                                                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Right" Width="100px" Wrap="false" />
                                                                    </telerik:GridBoundColumn>
                                                                     <telerik:GridBoundColumn DataField="writeoff_memo" FilterControlAltText="Filter writeoff_memo column" HeaderText="Memo"
                                                                        SortExpression="writeoff_memo" UniqueName="writeoff_memo" FilterControlWidth="100px"
                                                                        CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="100px" />
                                                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" Width="100px" Wrap="true" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn DataField="applied_amount" DataType="System.Decimal" FilterControlAltText="Filter applied_amount column"
                                                                        HeaderText="Applied Amount" SortExpression="applied_amount" UniqueName="applied_amount" FilterControlWidth="100px"
                                                                        AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo">
                                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="100px" />
                                                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Right" Width="100px" Wrap="false" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn DataField="open_amount" DataType="System.Decimal" FilterControlAltText="Filter open_amount column"
                                                                        HeaderText="Open Amount" SortExpression="open_amount" UniqueName="open_amount" FilterControlWidth="100px"
                                                                        AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo">
                                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="100px" />
                                                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Right" Width="100px" Wrap="false" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn DataField="cancel_reason" FilterControlAltText="Filter cancel_reason column"
                                                                        HeaderText="Cancel Reason" SortExpression="cancel_reason" UniqueName="cancel_reason" FilterControlWidth="100px"
                                                                        AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" MaxLength="4000">
                                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="100px" />
                                                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" Width="100px" Wrap="true" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn DataField="last_updated_by" FilterControlAltText="Filter last_updated_by column"
                                                                        HeaderText="Last Updated By" SortExpression="last_updated_by" UniqueName="last_updated_by" FilterControlWidth="100px"
                                                                        AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="100px" />
                                                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" Width="100px" Wrap="false" />
                                                                    </telerik:GridBoundColumn>
                                                                </Columns>
                                                            </MasterTableView>
                                                        </telerik:RadGrid>
                                                    </td>
                                                </tr>
                                                <tr>
                                                    <td>
                                                        <telerik:RadWindow ID="rwCancelInvoice" runat="server" Width="450px" VisibleStatusbar="false"
                                                            Height="220px" Title="Cancel Invoice" Behaviors="Close,Move" KeepInScreenBounds="true"
                                                            Modal="true" OnClientClose="rwCancelInvoice_OnClientClose" OnClientShow="rwOnclientshow">
                                                            <ContentTemplate>
                                                                <table style="width: 100%">
                                                                    <tr>
                                                                        <td>
                                                                            <asp:Label ID="lblReason" Text="Reason For Cancelling Invoice:" runat="server"></asp:Label>
                                                                        </td>
                                                                    </tr>
                                                                    <tr>
                                                                        <td>
                                                                            <telerik:RadTextBox ID="rtbCancelReason" runat="server" TextMode="MultiLine" Width="400px"
                                                                                MaxLength="4000" Height="80px">
                                                                            </telerik:RadTextBox>
                                                                            <asp:Label ID="lblCanReason" Text="*" runat="server" ForeColor="Red"></asp:Label>
                                                                            </br> 
                                                <asp:RequiredFieldValidator ID="rfvCancelReason" runat="server" ControlToValidate="rtbCancelReason" Display="Dynamic"
                                                    ErrorMessage="Please enter cancelling reason" ValidationGroup="vgCancelReprInvoiceValidation" ForeColor="Red"></asp:RequiredFieldValidator>
                                                                        </td>
                                                                    </tr>
                                                                    <tr>
                                                                        <td align="center">
                                                                            <telerik:RadButton ID="rbSavereason" runat="server" Text=" Save " AutoPostBack="false" OnClientClicking="rbSaveReason_OnClientClicking"></telerik:RadButton>
                                                                            <telerik:RadButton ID="rbCancelreason" runat="server" Text="Cancel" AutoPostBack="false" OnClientClicking="rbCancelReason_OnClientClicking"></telerik:RadButton>
                                                                        </td>
                                                                    </tr>
                                                                </table>
                                                            </ContentTemplate>
                                                        </telerik:RadWindow>
                                                    </td>
                                                </tr>

                                                <tr>
                                                    <td>
                                                        <telerik:RadGrid ID="rgCancelInvoiceReceipts" runat="server" Width="100%" GroupPanelPosition="Top" ResolvedRenderMode="classic"
                                                            AllowSorting="true" AllowMultiColumnSorting="true" AllowFilteringByColumn="true" AllowPaging="true" GridLines="None"
                                                            PagerStyle-AlwaysVisible="true" OnkeyDown="CnclRecgridKeyDown(event);" PageSize="100">
                                                            <ClientSettings Selecting-AllowRowSelect="true" EnablePostBackOnRowClick="false">
                                                                <ClientEvents OnGridCreated="rgCancelInvoiceReceipts_OnGridCreated" OnCommand="rgCancelInvoiceReceipts_OnCommand" OnRowDataBound="rgCancelInvoiceReceipts_OnRowDataBound" />
                                                                <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                                            </ClientSettings>
                                                            <MasterTableView AutoGenerateColumns="False" CommandItemDisplay="Top" AllowMultiColumnSorting="true" ClientDataKeyNames="repr_recp_id, document_num">
                                                                <NoRecordsTemplate>
                                                                    <center>
                                                                        No Receipts records to display.
                                                                    </center>
                                                                </NoRecordsTemplate>
                                                                <CommandItemTemplate>
                                                                    <table width="100%">
                                                                        <tr>
                                                                            <td style="white-space: nowrap; width: 43px;">
                                                                                <asp:Label ID="lblCancelInvoiceReceipts" runat="server" Text="Applied Receipts " />
                                                                            </td>
                                                                            <td style="white-space: nowrap" align="center">
                                                                                <asp:LinkButton ID="lnkGetCancelRecord" runat="server" Text="Get Applied Receipts (F8)"
                                                                                    AutoPostBack="false" OnClientClick="return lnkGetCancelRecRecord_OnClientClick(this);"
                                                                                    ToolTip="Get Applied Receipts (F8)">
                                                                                </asp:LinkButton>
                                                                            </td>
                                                                            <td align="right" style="white-space: nowrap; width: 80px;">
                                                                                <asp:LinkButton ID="lnkCancelRecClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                                                    OnClientClick="return lnkCancelRecClearFilter_OnClientClick(this);">
                                                                                </asp:LinkButton>
                                                                            </td>
                                                                            <td align="right" style="white-space: nowrap; width: 63px;">
                                                                                <asp:LinkButton ID="lnkRecShowHideFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"
                                                                                    OnClientClick="return lnkCancelRecShowHideFilter_OnClientClick(this);">
                                                                                </asp:LinkButton>
                                                                            </td>
                                                                            <td align="right" width="25px" style="white-space: nowrap;">
                                                                                <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png" Width="18px" Height="18px"
                                                                                    ToolTip="Refresh" CommandName="RebindGrid" OnClientClick="return imgCancelRecRefresh_OnClientClick(this);" />
                                                                            </td>
                                                                        </tr>
                                                                    </table>
                                                                </CommandItemTemplate>
                                                                <Columns>
                                                                    <telerik:GridTemplateColumn HeaderText="" ItemStyle-VerticalAlign="Top" Display="true" UniqueName="attachment"
                                                                        AllowFiltering="false" AllowSorting="false">
                                                                        <ItemTemplate>
                                                                            <asp:ImageButton ID="imgbtnReprAttach" runat="server" ToolTip="Attachment" ImageUrl="~/Picture/paper_clip.png"
                                                                                Width="18px" Height="18px" OnClientClick="return imgbtnReprAttachment_OnclientClick(this);" />
                                                                        </ItemTemplate>
                                                                        <HeaderStyle Width="50px" VerticalAlign="Top"></HeaderStyle>
                                                                        <ItemStyle HorizontalAlign="Center" Width="50px" VerticalAlign="Top" />
                                                                    </telerik:GridTemplateColumn>
                                                                    <telerik:GridBoundColumn DataField="document_num" FilterControlAltText="Filter document_num column"
                                                                        HeaderText="Document # " SortExpression="document_num" UniqueName="document_num" FilterControlWidth="290px"
                                                                        CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="100px" />
                                                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" Width="100px" Wrap="false" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridDateTimeColumn DataField="batch_date" FilterControlAltText="Filter batch_date column"
                                                                        HeaderText="Date" SortExpression="batch_date" UniqueName="batch_date" FilterControlWidth="290px"
                                                                        AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo" DataFormatString="{0:MM-dd-yyyy}"
                                                                        FilterDateFormat="MM-dd-yyyy" DataType="System.DateTime" PickerType="None">
                                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="100px" />
                                                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" Width="100px" Wrap="false" />
                                                                    </telerik:GridDateTimeColumn>
                                                                    <telerik:GridBoundColumn DataField="payment_type" FilterControlAltText="Filter payment_type column"
                                                                        HeaderText="Document Type" SortExpression="payment_type" UniqueName="payment_type" FilterControlWidth="70%"
                                                                        AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo">
                                                                        <FilterTemplate>
                                                                            <telerik:RadComboBox ID="rcbPaymentType" runat="server" Filter="StartsWith" AutoPostBack="false"
                                                                                MarkFirstMatch="true" OnClientSelectedIndexChanged="rcbCnclPaymentType_OnClientSelectedIndexChanged"
                                                                                Width="280px" SelectedValue='<%# TryCast(Container, GridItem).OwnerTableView.GetColumn("payment_type").CurrentFilterValue %>'>
                                                                                <Items>
                                                                                    <telerik:RadComboBoxItem runat="server" Text="ALL" Value="ALL" Selected="true" />
                                                                                    <telerik:RadComboBoxItem runat="server" Text="CHECK" Value="CHECK" />
                                                                                    <telerik:RadComboBoxItem runat="server" Text="EFT" Value="EFT" />
                                                                                </Items>
                                                                            </telerik:RadComboBox>
                                                                            <telerik:RadScriptBlock ID="rsbPaymentType" runat="server">
                                                                                <script type="text/javascript">  
                                                                                    function rcbCnclPaymentType_OnClientSelectedIndexChanged(sender, args) {
                                                                                      var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                                        if (args.get_item().get_value() == "ALL")
                                                                                            tableView.filter("payment_type", args.get_item().get_value(), "NoFilter");
                                                                                        else
                                                                                            tableView.filter("payment_type", args.get_item().get_value(), "EqualTo");
                                                                                    }
                                                                                </script>
                                                                            </telerik:RadScriptBlock>
                                                                        </FilterTemplate>
                                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="90px" />
                                                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" Width="90px" Wrap="false" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn DataField="applied_amount" DataType="System.Decimal" FilterControlAltText="Filter applied_amount column"
                                                                        HeaderText="Applied Amount" SortExpression="applied_amount" UniqueName="applied_amount" FilterControlWidth="285px"
                                                                        AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo">
                                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="100px" />
                                                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Right" Width="100px" Wrap="false" />
                                                                    </telerik:GridBoundColumn>
                                                                </Columns>
                                                            </MasterTableView>
                                                        </telerik:RadGrid>
                                                    </td>
                                                </tr>
                                            </table>
                                        </td>
                                    </tr>
                                </table>
                            </telerik:RadPageView>
                        </telerik:RadMultiPage>
                    </td>
                </tr>
                <tr>
                    <td>
                        <telerik:RadWindow runat="server" ID="rwReceipts" Title="Receipt Batches" VisibleStatusbar="false"
                            Width="490px" Height="390px" Modal="true" EnableShadow="true" Opacity="100" Behaviors="Move,Close, Resize"
                            KeepInScreenBounds="true">
                            <ContentTemplate>
                                <table id="tblReceipts" runat="server">
                                    <tr>
                                        <td>
                                            <asp:Label ID="lblBtchDate" runat="server" Text="Date">
                                            </asp:Label>
                                        </td>
                                        <td style="width: 100px;">
                                            <telerik:RadDatePicker ID="rdpRwRecpDate" runat="server" Width="100px">
                                                <DateInput ID="dtBtchDate" runat="server" TabIndex="1" DateFormat="MM-dd-yyyy" onkeydown="PreventBackSpaceTemp(this, event);">
                                                </DateInput>
                                            </telerik:RadDatePicker>
                                        </td>
                                        <td>
                                            <asp:Label ID="lblRwDescription" runat="server" Text="Description">
                                            </asp:Label>
                                        </td>
                                        <td>
                                            <telerik:RadTextBox ID="rtbRwRecDescription" TabIndex="2" runat="server" Width="200px"
                                                onkeydown="PreventBackSpaceTemp(this, event);">
                                            </telerik:RadTextBox>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td colspan="4" align="center">
                                            <telerik:RadButton ID="rbBatchFind" runat="server" TabIndex="3" AutoPostBack="false"
                                                Text="Find" OnClientClicking="rbBatchFind_OnClientClicked">
                                            </telerik:RadButton>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td colspan="4">
                                            <telerik:RadGrid ID="rgReceiptBatch" runat="server" AutoGenerateColumns="false" AllowPaging="true"
                                                PagerStyle-AlwaysVisible="true" PageSize="100">
                                                <ClientSettings Selecting-AllowRowSelect="true">
                                                    <ClientEvents OnCommand="rgReceiptBatch_OnCommand" OnGridCreated="rgReceiptBatch_OnGridCreated"
                                                        OnRowSelected="rgReceiptBatch_OnRowSelected" />
                                                    <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                                </ClientSettings>
                                                <MasterTableView AutoGenerateColumns="False" ClientDataKeyNames="repr_recp_bch_id, batch_date, description">
                                                    <NoRecordsTemplate>
                                                        <center>
                                                            No Receipt records to display.</center>
                                                    </NoRecordsTemplate>
                                                    <Columns>
                                                        <telerik:GridClientSelectColumn>
                                                            <HeaderStyle HorizontalAlign="center" Width="50px" />
                                                            <ItemStyle HorizontalAlign="Center" Width="50px" />
                                                        </telerik:GridClientSelectColumn>
                                                        <telerik:GridBoundColumn Display="false" DataField="repr_recp_bch_id">
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn HeaderText="Date" DataField="batch_date">
                                                            <HeaderStyle Width="100px" Font-Bold="true" HorizontalAlign="Center" />
                                                            <ItemStyle Width="100px" HorizontalAlign="Center" VerticalAlign="top" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn HeaderText="Description" DataField="description">
                                                            <HeaderStyle Width="200px" Font-Bold="true" HorizontalAlign="Center" />
                                                            <ItemStyle Width="200px" HorizontalAlign="Left" VerticalAlign="top" />
                                                        </telerik:GridBoundColumn>
                                                    </Columns>
                                                </MasterTableView>
                                            </telerik:RadGrid>
                                        </td>
                                    </tr>
                                </table>
                            </ContentTemplate>
                        </telerik:RadWindow>
                    </td>
                </tr>
                <tr>
                    <td>
                        <asp:HiddenField ID="hfRecpBatchId" runat="server" />
                    </td>
                </tr>
            </table>
            <table id="tblList" runat="server" width="100%">
                <tr>
                    <td>
                        <telerik:RadListBox ID="rlbInvoice" runat="server" Style="display: none;">
                        </telerik:RadListBox>
                    </td>
                </tr>
            </table>
            <table id="tblReport" runat="server" width="100%">
                <tr>
                    <td>
                        <asp:HiddenField ID="hfParam" runat="server" />
                        <telerik:RadButton ID="rbFile" runat="server" Style="display: none;">
                        </telerik:RadButton>
                    </td>
                </tr>
            </table>
            <telerik:RadWindow ID="rwApplyReceipts" runat="server" Behaviors="Close,Move" EnableShadow="true"
                Modal="true" VisibleStatusbar="false" Opacity="100" Width="830px">
                <ContentTemplate>
                    <table id="tblSearchApplyRec" runat="server" width="100%" style="table-layout: fixed;">
                        <tr>
                            <td>
                                <table>
                                    <tr>
                                        <td>
                                            <asp:Label ID="lblRecDate" runat="server" Text="Date">
                                            </asp:Label>
                                        </td>
                                        <td width="1px"></td>
                                        <td>
                                            <telerik:RadDatePicker ID="rdpRecpDate" runat="server" Width="150px" TabIndex="1">
                                                <DateInput ID="diRecpDate" runat="server" DateFormat="MM-dd-yyyy">
                                                </DateInput>
                                            </telerik:RadDatePicker>
                                        </td>
                                        <td width="15px"></td>
                                        <td style="white-space: nowrap;">
                                            <asp:Label ID="lblDocNum" runat="server" Text="Document Number">
                                            </asp:Label>
                                        </td>
                                        <td width="5px"></td>
                                        <td width="50px">
                                            <telerik:RadTextBox ID="rtbDocNum" runat="server" Width="200px" Wrap="false" TabIndex="2">
                                            </telerik:RadTextBox>
                                        </td>
                                        <td width="15px"></td>
                                        <td colspan="4" align="center" width="50px">
                                            <telerik:RadButton ID="rbApplyRecFind" runat="server" OnClientClicked="rbApplyRecFind_OnClientClicked"
                                                AutoPostBack="false" Text="Find" TabIndex="3">
                                            </telerik:RadButton>
                                        </td>
                                    </tr>
                                </table>
                                <table width="100%" style="table-layout: fixed;">
                                    <tr>
                                        <td colspan="4">
                                            <telerik:RadGrid ID="rgSearchReceipts" runat="server" Width="100%" AutoGenerateColumns="false" GridLines="None" GroupPanelPosition="Top"
                                                AllowPaging="true" PagerStyle-AlwaysVisible="true" PageSize="100">
                                                <ClientSettings EnablePostBackOnRowClick="false">
                                                    <Selecting AllowRowSelect="true"></Selecting>
                                                    <Scrolling AllowScroll="true" UseStaticHeaders="true"></Scrolling>
                                                    <ClientEvents OnGridCreated="rgSearchReceipts_OnGridCreated" OnCommand="rgSearchReceipts_OnCommand"
                                                        OnRowSelected="rgSearchReceipts_OnRowSelected" />
                                                </ClientSettings>
                                                <MasterTableView AutoGenerateColumns="False" AllowMultiColumnSorting="true" Width="100%" ClientDataKeyNames="repr_recp_id,open_amount,applied_amount">
                                                    <NoRecordsTemplate>
                                                        No records to display
                                                    </NoRecordsTemplate>
                                                    <Columns>
                                                        <telerik:GridClientSelectColumn>
                                                            <HeaderStyle Width="35px" HorizontalAlign="Center" />
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="35px" />
                                                        </telerik:GridClientSelectColumn>
                                                        <telerik:GridBoundColumn DataField="grp_id"
                                                            HeaderText="Group Num#" UniqueName="grp_id">
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="0px" />
                                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" Wrap="false" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="repr_recp_id" FilterControlAltText="Filter repr_recp_id column"
                                                            HeaderText="repr_recp_id" UniqueName="repr_recp_id" SortExpression="repr_recp_id">
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="0px" />
                                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" Wrap="false" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="repr_recp_bch_id" FilterControlAltText="Filter repr_recp_bch_id column"
                                                            HeaderText="repr_recp_bch_id" UniqueName="repr_recp_bch_id" SortExpression="repr_recp_bch_id">
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="0px" />
                                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" Wrap="false" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="document_num" FilterControlAltText="Filter document_num column"
                                                            HeaderText="Document #" UniqueName="document_num" SortExpression="document_num">
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="70px" />
                                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" Wrap="false" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="batch_date" FilterControlAltText="Filter batch_date column"
                                                            HeaderText="Date" UniqueName="batch_date" SortExpression="batch_date">
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="70px" />
                                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" Wrap="false" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="payment_type" FilterControlAltText="Filter payment_type column"
                                                            HeaderText="Document Type" UniqueName="payment_type" SortExpression="payment_type">
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="70px" />
                                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" Wrap="false" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="amount" FilterControlAltText="Filter amount column"
                                                            HeaderText="Received Amount" UniqueName="amount" SortExpression="amount">
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="70px" />
                                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Right" Wrap="false" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="open_amount" FilterControlAltText="Filter open_amount column"
                                                            HeaderText="Open Amount" UniqueName="open_amount" SortExpression="open_amount">
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="70px" />
                                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Right" Wrap="false" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="applied_amount" FilterControlAltText="Filter applied_amount column"
                                                            HeaderText="Applied Amount" UniqueName="applied_amount" SortExpression="applied_amount">
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="70px" />
                                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Right" Wrap="false" />
                                                        </telerik:GridBoundColumn>
                                                    </Columns>
                                                </MasterTableView>
                                            </telerik:RadGrid>
                                            <asp:HiddenField ID="hfRecOpenAmt" runat="server" Value="0" />
                                            <asp:HiddenField ID="hfRecAppAmt" runat="server" Value="0" />
                                            <asp:HiddenField ID="hfGrpcheck" runat="server" Value="0" />
                                            <asp:HiddenField ID="hfView" runat="server" />
                                        </td>
                                    </tr>
                                </table>
                            </td>
                        </tr>
                    </table>
                </ContentTemplate>
            </telerik:RadWindow>
        </div>
    </form>
</body>
</html>
