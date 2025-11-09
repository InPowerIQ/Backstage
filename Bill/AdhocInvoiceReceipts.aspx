<%@ Page Language="VB" AutoEventWireup="false" CodeFile="AdhocInvoiceReceipts.aspx.vb" Inherits="AdhocInvoiceReceipts" %>

<%@ Register Src="~/Tools/ucGroupForGrid.ascx" TagName="ucGroupForGrid" TagPrefix="UC" %>
<%@ Register Src="~/Tools/ucAdhocBatches.ascx" TagName="ucAdhocBatches" TagPrefix="UC" %>
<%@ Register Src="~/Tools/ucAdhocReceipts.ascx" TagName="ucAdhocReceipts" TagPrefix="UC" %>
<%@ Register Src="~/Tools/ucClientAttachments.ascx" TagName="ucClientAttachments" TagPrefix="UC" %>
<%@ Register Src="~/Tools/ucHotKeys.ascx" TagName="ucHotKeys" TagPrefix="UC" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head id="Head1" runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
    <style type="text/css">
        .RightAlign {
            text-align: right;
        }

        div.RadGrid .rgAltRow td {
            border-style: none !important;
        }
    </style>
</head>
<body>
    <form id="form1" runat="server">
        <telerik:RadScriptManager ID="rsmAdhocInvoiceReceipts" runat="server" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js"></asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js"></asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js"></asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpAdhocInvoiceReceipts" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="ramAdhocInvoiceReceipts" runat="server">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblAdhocInvReceipts">
                </telerik:AjaxSetting>
                <telerik:AjaxSetting AjaxControlID="tblAttachmtDetails">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblAttachmtDetails" LoadingPanelID="ralpAdhocInvoiceReceipts" />
                        <telerik:AjaxUpdatedControl ControlID="tblAttachmtDtl" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbAdhocInvoiceReceipts" runat="server">
            <script type="text/javascript">

                var browserWinHeight;
                var ApplyAdhocInvoiceXML;
                var totAppAmt = 0; // Calculate the Previously applied amount for Invoice
                var restrictAppvaluechanged = "N", restrictWriteoffvaluechanged = "N", restrictWriteoffMemovaluechanged = "N"; //Restrict the onValueChanged(applied,writeoff,writeoffmemo) 
                var appliedcolorflag = "N";
                var alertFlag = "YES";
                var ReceiptsBatchXML = "";
                var populateRecFlag = "N";
                var writeOffMemoIndex = "";
                function pageLoad() {
                    $(document).ready(function () { $("input").attr("autocomplete", "off"); });

                    if (document.getElementById("<%=hfView.ClientID%>").value == "View") {
                        var rtsAdhocInvoiceReceiptBatch = $find("<%= rtsAdhocInvoiceReceiptBatch.ClientID %>");
                        rtsAdhocInvoiceReceiptBatch.findTabByText("Query Receipt").set_selected("true");
                        rtsAdhocInvoiceReceiptBatch.findTabByText("Receipt Batches").set_visible(false);
                        rtsAdhocInvoiceReceiptBatch.findTabByText("Apply Receipt").set_visible(false);
                    }

                    //To set the current server date as Default
                    wsBackStage.GetServerCurrentDate(function GetServerCurrentDateSuccess(retDate) {
                        $find("<%= rdpAdhocReceiptBatchDate.ClientID %>").set_selectedDate(retDate);
                    }, function GetServerCurrentDateFailure(retVal) {
                        alert(retVal.get_message());
                    });

                    var tabStrip = $find("<%= rtsAdhocInvoiceReceiptBatch.ClientID %>");
                    if (tabStrip != null) {
                        if (tabStrip.get_selectedTab().get_text() == "Receipt Batches") {
                            if (document.getElementById("<%= hfRecBatchId.ClientID %>").value == "") {
                                document.getElementById("<%= ibAddAdhocInvoiceReceipts.ClientID %>").style.display = "none";
                                document.getElementById("<%= rbAdhocDelReceiptBatch.ClientID %>").style.display = "none";
                                document.getElementById("<%= rbAdhocPrintReceiptBatch.ClientID%>").style.display = "none";
                                BindEmptyReceiptsBatches();
                                rgAdhocInvoiceReceipts_OnGridCreated($find("<%= rgAdhocInvoiceReceipts.ClientID %>"), '');
                                $telerik.findElement($find("<%= rgAdhocInvoiceReceipts.ClientID %>").get_element(), "lnkAdhocRcptsClrFilter").style.display = "none";
                                $find("<%= rgAdhocInvoiceReceipts.ClientID %>").get_masterTableView().hideFilterItem();
                            }
                        }
                    }

                    //Query Receipt
                    var rgAdhInvQueryReceipt = $find("<%= rgAdhInvQueryReceipt.ClientID %>");
                    rgAdhInvQueryReceipt.get_masterTableView().hideFilterItem();
                    $telerik.findElement(rgAdhInvQueryReceipt.get_element(), "lnkQueryReciptClearFilter").style.display = "none";

                    var rgAdhAppiedInvQuery = $find("<%= rgAdhAppiedInvQuery.ClientID %>");
                    rgAdhAppiedInvQuery.get_masterTableView().hideFilterItem();
                    $telerik.findElement(rgAdhAppiedInvQuery.get_element(), "lnkAdhAppClearFilter").style.display = "none";

                    //Query Invoice
                    var rgAdhQuryInvAppliedHdr = $find("<%= rgAdhQuryInvAppliedHdr.ClientID %>");
                    rgAdhQuryInvAppliedHdr.get_masterTableView().hideFilterItem();
                    $telerik.findElement(rgAdhQuryInvAppliedHdr.get_element(), "lnkQryInvHdrClearFilter").style.display = "none";

                    var rgAdhQuryInvApplied = $find("<%= rgAdhQuryInvApplied.ClientID %>");
                    rgAdhQuryInvApplied.get_masterTableView().hideFilterItem();
                    $telerik.findElement(rgAdhQuryInvApplied.get_element(), "lnkQryInvClearFilter").style.display = "none";

                    var rgAdhQuryInvReceipts = $find("<%= rgAdhQuryInvReceipts.ClientID %>");
                    rgAdhQuryInvReceipts.get_masterTableView().hideFilterItem();
                    $telerik.findElement(rgAdhQuryInvReceipts.get_element(), "lnkQuryInvRecClearFilter").style.display = "none";
                }


                function RedirectToWelcomeScreen() {
                    var url = location.href;
                    var urlparts = url.split("/");
                    var refloc = '';
                    if (urlparts[2].substr(9, 1) == ":") {
                        refloc = "/" + urlparts[3];
                    }
                    window.top.location.href = urlparts[0] + "/" + urlparts[2] + refloc + "/WelcomeScreen.aspx";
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

                // RestrictEnterKey
                function RestrictEnterKey(sender, args) {
                    if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13) || (args.get_keyCode() == 8)) {
                        args.set_cancel(true);
                    }
                }

                function imgHotKeys_OnMouseOver(sender, args) {
                    var grid = sender.id.split("_")[0];
                    var radToolTip = $find("<%= ucHotKeys.ClientID %>" + "_rtHotKey");
                    radToolTip.show();
                    $telerik.findControl(document, "rtHotKey").set_targetControlID(sender.id);
                    ShowHideHotKeys('N', 'Y', 'Y', 'Y', 'N', 'N', 'N', 'N', 'N', 'N', 'N');
                }

                function rtsAdhocInvoiceReceipts_OnClientTabSelected(sender, args) {
                    var SelTab = sender.get_selectedTab().get_value();
                    if (SelTab == "Receipt Batches") {
                        BindReceiptsBatches();
                    }
                    if (SelTab == "Apply Receipt") {
                        var masterTableView = $find("<%= rgAdhocApply.ClientID %>").get_masterTableView();
                        if ($find("<%= rlbInvoice.ClientID %>").get_items().get_count() != 0) {
                            alert("Please save or cancel changes.")
                            args.set_cancel(true);
                            return false;
                        }
                        var itemCount = masterTableView.get_dataItems().length;
                        for (itemIndex = 0; itemIndex < itemCount; itemIndex++) {
                            var rntbAdhocAppAmtCtrl = masterTableView.get_dataItems()[itemIndex].findControl("rntbAdhocAppAmnt");
                            var rntbAdhocwriteoffAmtCtrl = masterTableView.get_dataItems()[itemIndex].findControl("rntbAdhocWriteoffAmnt");
                            if ((rntbAdhocAppAmtCtrl.get_element().style.backgroundColor == "rgb(255, 106, 106)") || (rntbAdhocwriteoffAmtCtrl.get_element().style.backgroundColor == "rgb(255, 106, 106)")) {
                                alert("Please save or cancel changes.")
                                args.set_cancel(true);
                                return false;
                            }
                        }
                        if ($find("<%= ucGroupForGrid.ClientID%>_rcbGroup").get_value() == "") {
                            $find("<%= ucGroupForGrid.ClientID%>_rcbGroup").clearSelection();
                            $find("<%= ucGroupForGrid.ClientID%>_rcbGroup").get_items().clear();
                            $find("<%= rtbName.ClientID %>").set_value("");
                            $find("<%= rtbAppDate.ClientID %>").set_value("");
                            $find("<%= rtbAppDate.ClientID %>").set_value("");
                            $find("<%= rtbAppDocType.ClientID %>").set_value("");
                            $find("<%= rtbAppAmount.ClientID %>").set_value("");
                            $find("<%= rtbAppOpenAmount.ClientID %>").set_value("");
                            $find("<%= rtbAppAppliedAmount.ClientID %>").set_value("");
                            $find("<%= rgAdhocApply.ClientID %>").get_element().style.display = "none";
                        }
                        else {
                            if ($find("<%= ucGroupForGrid.ClientID%>_rcbGroup").get_value() != "" && document.getElementById("<%= hfRecId.ClientID %>").value != "0") {
                                $find("<%= rgAdhocApply.ClientID %>").get_element().style.display = "";
                            }
                        }
                    }

                    else if (SelTab == "Query Receipt") {
                        if ($find("<%=ucQuryRecGroupForGrid.ClientID%>_rcbGroup").get_value() == "" && $find("<%= rdpBatDate.ClientID %>").get_selectedDate() == null) {
                            BindEmptyrgAdhInvQueryReceipt();
                        }
                        else {
                            BindrgAdhInvQueryReceipt();
                        }
                    }

                    else if (SelTab == "Query Invoice") {
                        if ($find("<%=ucAdhGroupForGrid.ClientID%>_rcbGroup").get_value() == "" && $find("<%= rdpInvoiceDate.ClientID %>").get_selectedDate() == null) {
                            BindEmptyrgAdhQueryInvAppliedHdr();
                        }
                        else {
                            BindrgAdhQueryInvAppliedHdr();
                        }
                    }
                }

                function rtsAdhocInvoiceReceiptBatch_OnClientTabSelecting(sender, args) {
                    var SelTab = sender.get_selectedTab().get_value();
                    if (SelTab == "Apply Receipt") {
                        var masterTableView = $find("<%= rgAdhocApply.ClientID %>").get_masterTableView();
                        if ($find("<%= rlbInvoice.ClientID %>").get_items().get_count() != 0) {
                            alert("Please save or cancel changes.")
                            args.set_cancel(true);
                            return false;
                        }
                        var itemCount = masterTableView.get_dataItems().length;
                        for (itemIndex = 0; itemIndex < itemCount; itemIndex++) {
                            var rntbAppAmtCtrl = masterTableView.get_dataItems()[itemIndex].findControl("rntbAdhocAppAmnt");
                            var rntbwriteoffAmtCtrl = masterTableView.get_dataItems()[itemIndex].findControl("rntbAdhocWriteoffAmnt");
                            if ((rntbAppAmtCtrl.get_element().style.backgroundColor == "rgb(255, 106, 106)") || (rntbwriteoffAmtCtrl.get_element().style.backgroundColor == "rgb(255, 106, 106)")) {
                                alert("Please save or cancel changes.")
                                args.set_cancel(true);
                                return false;
                            }
                        }
                    }
                    if (SelTab == "Receipt Batches") {
                        if ($find("<%= rgAdhocInvoiceReceipts.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgAdhocInvoiceReceipts.ClientID %>").get_masterTableView())) {
                            alert("Please save or cancel changes.")
                            args.set_cancel(true);
                            return false;
                        }
                    }
                }

                // Receipt Batch - Start  

                function ibSearchAdhocInvoiceReceipts_OnClientClick(sender) {
                    if ($find("<%= rgAdhocInvoiceReceipts.ClientID %>").get_masterTableView().get_dataItems().length != 0) {
                        if ($find("<%= rgAdhocInvoiceReceipts.ClientID %>").get_batchEditingManager().get_currentlyEditedRow() != null) {
                            alert("Please save or cancel changes.");
                            return false;
                        }
                        if (($find("<%= rgAdhocInvoiceReceipts.ClientID%>").get_batchEditingManager().hasChanges($find("<%= rgAdhocInvoiceReceipts.ClientID%>").get_masterTableView()) == true) || ($find("<%= rgAdhocInvoiceReceipts.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0)) {
                        alert("Please save or cancel changes.");
                            return false;
                        }
                    }
                    document.getElementById("<%= rbAdhocSaveReceiptBatch.ClientID %>").style.display = "";
                    document.getElementById("<%= rbAdhocCancelReceiptBatch.ClientID%>").style.display = "";
                    ucSearchAdhocInvoiceReceiptBatch();
                    return false;
                }

                function BatchReceiptsReturn(BatchDate, Description, BatchID) {
                    $find("<%=rdpAdhocReceiptBatchDate.ClientID %>").set_selectedDate(new Date(BatchDate));
                    $find("<%= rtbAdhocReceiptBatchDescription.ClientID %>").set_value(Description);
                    document.getElementById("<%= hfRecBatchId.ClientID %>").value = BatchID;
                    document.getElementById("<%= ibAddAdhocInvoiceReceipts.ClientID %>").style.display = "";
                    document.getElementById("<%= rbAdhocDelReceiptBatch.ClientID %>").style.display = "";
                    document.getElementById("<%= rbAdhocPrintReceiptBatch.ClientID %>").style.display = "";
                    BindReceiptsBatches();
                }

                function ibAddAdhocInvoiceReceipts_OnClientClick(sender) {
                    var rgAdhocInvoiceReceipts = $find("<%= rgAdhocInvoiceReceipts.ClientID %>");
                    if (rgAdhocInvoiceReceipts.get_masterTableView().get_dataItems().length != 0) {
                        if (rgAdhocInvoiceReceipts.get_batchEditingManager().hasChanges(rgAdhocInvoiceReceipts.get_masterTableView()) || (rgAdhocInvoiceReceipts.get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0)) {
                            alert("Please save or cancel changes.")
                            return false;
                        }
                    }
                    document.getElementById("<%= ibAddAdhocInvoiceReceipts.ClientID %>").style.display = "none";
                    document.getElementById("<%= rbAdhocDelReceiptBatch.ClientID %>").style.display = "none";
                    document.getElementById("<%= rbAdhocPrintReceiptBatch.ClientID %>").style.display = "none";
                    document.getElementById("<%= rbAdhocSaveReceiptBatch.ClientId %>").title = "Save"
                    defaultAdhocReceiptBatch();
                    return false;
                }

                function defaultAdhocReceiptBatch() {
                    $find("<%= ralpAdhocInvoiceReceipts.ClientID%>").show("<%=tblAdhocInvoiceReceipts.ClientID%>");
                    $find("<%= rtbAdhocReceiptBatchDescription.ClientID%>").set_value("");
                    $find("<%=rtbAdhocReceiptBatchDescription.ClientID%>").focus();
                    document.getElementById("<%= hfRecBatchId.ClientID %>").value = "";
                    wsBackStage.GetServerCurrentDate(function GetServerCurrentDateSuccess(retDate) {
                        $find("<%=rdpAdhocReceiptBatchDate.ClientID %>").set_selectedDate(retDate);
                    }, function GetServerCuurentDateFailure(retVal) {
                        alert(retVal.get_message());
                    });
                    BindEmptyReceiptsBatches();
                    $find("<%= ralpAdhocInvoiceReceipts.ClientID %>").hide("<%= tblAdhocInvoiceReceipts.ClientID %>");
                }

                function rbAdhocSaveReceiptBatch_OnClientClicked(sender, args) {
                    var mode;
                    var rgAdhocInvoiceReceipts = $find("<%= rgAdhocInvoiceReceipts.ClientID %>");
                    if (rgAdhocInvoiceReceipts.get_masterTableView().get_dataItems().length != 0) {
                        if (rgAdhocInvoiceReceipts.get_batchEditingManager().hasChanges(rgAdhocInvoiceReceipts.get_masterTableView()) || (rgAdhocInvoiceReceipts.get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0)) {
                            alert("please save or cancel changes.")
                            return false;
                        }
                    }
                    if (!Page_ClientValidate("vgInvoiceReceiptBatch")) {
                        Page_BlockSubmit = false;
                        return false;
                    }
                    else {
                        if (document.getElementById("<%= hfRecBatchId.ClientID%>").value == "") {
                            if (rgAdhocInvoiceReceipts.get_masterTableView().get_dataItems().length != 0) {
                                if (rgAdhocInvoiceReceipts.get_batchEditingManager().hasChanges(rgInvoiceReceipts.get_masterTableView()) || (rgAdhocInvoiceReceipts.get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0)) {
                                    alert("Please save or cancel changes.")
                                    return false;
                                }
                            }
                            mode = "INSERT";
                            $find("<%= ralpAdhocInvoiceReceipts.ClientID %>").show("<%= tblAdhocInvoiceReceipts.ClientID %>");
                            PageMethods.ManageAdhocReceiptsBatches(mode, document.getElementById("<%= hfRecBatchId.ClientID %>").value, $find("<%= rdpAdhocReceiptBatchDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy"), $find("<%= rtbAdhocReceiptBatchDescription.ClientID %>").get_value().toUpperCase(), ManageAdhocReceiptsBatchesSuccess, ManageAdhocReceiptsBatchesFailure)
                        }
                        else {
                            mode = "UPDATE";
                            $find("<%= ralpAdhocInvoiceReceipts.ClientID %>").show("<%= tblAdhocInvoiceReceipts.ClientID %>");
                            PageMethods.ManageAdhocReceiptsBatches(mode, document.getElementById("<%= hfRecBatchId.ClientID %>").value, $find("<%= rdpAdhocReceiptBatchDate.ClientID%>").get_selectedDate().format("MM-dd-yyyy"), $find("<%= rtbAdhocReceiptBatchDescription.ClientID %>").get_value().toUpperCase(), ManageAdhocReceiptsBatchesSuccess, ManageAdhocReceiptsBatchesFailure)

                        }
                    }
                    document.getElementById("<%= ibAddAdhocInvoiceReceipts.ClientID %>").style.display = "";
                    return false;
                }

                function ManageAdhocReceiptsBatchesSuccess(result) {
                    if (result.split("|")[0] == "SUCCESS") {
                        if (result.split("|")[2] == "INSERT" || result.split("|")[2] == "UPDATE") {
                            document.getElementById("<%= hfRecBatchId.ClientID %>").value = result.split("|")[1];
                            document.getElementById("<%= ibAddAdhocInvoiceReceipts.ClientID %>").style.display = "";
                            document.getElementById("<%= rbAdhocDelReceiptBatch.ClientID %>").style.display = "";
                            document.getElementById("<%= rbAdhocPrintReceiptBatch.ClientID %>").style.display = "";
                            document.getElementById("<%= rbAdhocSaveReceiptBatch.ClientId %>").title = "Update";
                        }
                        else {
                            document.getElementById("<%= hfRecBatchId.ClientID %>").value = "";
                            defaultAdhocReceiptBatch();
                            document.getElementById("<%= ibAddAdhocInvoiceReceipts.ClientID %>").style.display = "none";
                            document.getElementById("<%= rbAdhocDelReceiptBatch.ClientID %>").style.display = "none";
                            document.getElementById("<%= rbAdhocPrintReceiptBatch.ClientID %>").style.display = "none";
                            $find("<%= rtbAdhocReceiptBatchDescription.ClientID %>").set_value("");
                        }
                    }
                    else {
                        alert(result.split("|")[1]);
                    }
                    BindReceiptsBatches();
                    $find("<%= ralpAdhocInvoiceReceipts.ClientID %>").hide("<%= tblAdhocInvoiceReceipts.ClientID %>");
                    return false;
                }

                // Receipt Batch - Failure Event
                function ManageAdhocReceiptsBatchesFailure(result) {
                    $find("<%= ralpAdhocInvoiceReceipts.ClientID %>").hide("<%= tblAdhocInvoiceReceipts.ClientID %>");
                    alert(result.get_message());
                    return false;
                }

                // Receipt Batch - Cancel
                function rbAdhocCancelReceiptBatch_OnClientClicked(sender, args) {
                    var rgAdhocInvoiceReceipts = $find("<%= rgAdhocInvoiceReceipts.ClientID %>");
                    if (rgAdhocInvoiceReceipts.get_masterTableView().get_dataItems().length != 0) {
                        if (rgAdhocInvoiceReceipts.get_batchEditingManager().hasChanges(rgAdhocInvoiceReceipts.get_masterTableView()) || (rgAdhocInvoiceReceipts.get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0)) {
                            alert("Please save or cancel changes.")
                            return false;
                        }
                    }
                    if (document.getElementById("<%= hfRecBatchId.ClientID %>").value == "") {
                        defaultAdhocReceiptBatch();
                    }
                    else {
                        BindAdhocReceiptBatch();
                    }
                    return false;
                }

                // Delete Batch
                function rbAdhocDelReceiptBatch_OnClientClicking() {
                    if ($find("<%= rgAdhocInvoiceReceipts.ClientID %>").get_masterTableView().get_dataItems().length != 0) {
                        if (($find("<%= rgAdhocInvoiceReceipts.ClientID%>").get_batchEditingManager().hasChanges($find("<%= rgAdhocInvoiceReceipts.ClientID%>").get_masterTableView()) == true) || ($find("<%= rgAdhocInvoiceReceipts.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0)) {
                            alert("Please save or cancel changes.");
                            return false;
                        }
                    }
                    var batchID = document.getElementById("<%= hfRecBatchId.ClientID %>").value;
                    var delConfirm = confirm("Are you sure you want to delete this Batch?");
                    if (batchID != "" && delConfirm) {
                        $find("<%= ralpAdhocInvoiceReceipts.ClientID %>").hide("<%= tblAdhocInvoiceReceipts.ClientID %>");
                        PageMethods.ManageAdhocReceiptsBatches("DELETE", batchID, "", "", ManageAdhocReceiptsBatchesSuccess, ManageAdhocReceiptsBatchesFailure);
                    }
                    return false;
                }

                function rgAdhocInvoiceReceipts_OnCommand(sender, args) {
                    args.set_cancel(true);
                    if (args.get_commandName() == "Sort") {
                        if ($find("<%= rgAdhocInvoiceReceipts.ClientID%>").get_masterTableView().get_dataItems().length != 0) {
                            if (($find("<%= rgAdhocInvoiceReceipts.ClientID%>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) || ($find("<%= rgAdhocInvoiceReceipts.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgAdhocInvoiceReceipts.ClientID %>").get_masterTableView())) == true) {
                                alert("Please save or cancel changes.");
                                return false;
                            }
                        }
                        BindReceiptsBatches();
                        return false;
                    }

                }

                function BindReceiptsBatches() {
                    var masterTableView = $find("<%= rgAdhocInvoiceReceipts.ClientID%>").get_masterTableView();
                    if (document.getElementById("<%= hfRecBatchId.ClientID %>").value != "") {
                        $find("<%=ralpAdhocInvoiceReceipts.ClientID %>").show("<%=tblAdhocInvoiceReceipts.ClientID %>");
                        PageMethods.GetBatchReceipts(document.getElementById("<%= hfRecBatchId.ClientID %>").value, masterTableView.get_sortExpressions().toString(), masterTableView.get_filterExpressions().toList(), BindRecBatchSuccess, BindReceiptBatchFailure);
                    }
                    else {
                        BindEmptyReceiptsBatches();
                    }
                    return false;
                }

                function BindRecBatchSuccess(recpBatchList) {                   
                    var rgAdhocInvoiceReceipts = $find("<%= rgAdhocInvoiceReceipts.ClientID %>").get_masterTableView();
                    ClearBatchEditingChanges($find("<%= rgAdhocInvoiceReceipts.ClientID%>"));
                    DeleteNegativeIndexItem($find("<%= rgAdhocInvoiceReceipts.ClientID%>"));
                    rgAdhocInvoiceReceipts.clearSelectedItems();
                    if (recpBatchList.length > 0) {
                        if (recpBatchList[0].ErrMsg == "SUCCESS") {
                            rgAdhocInvoiceReceipts.set_virtualItemCount(recpBatchList[0].RowCount);
                            rgAdhocInvoiceReceipts.set_dataSource(recpBatchList);
                            rgAdhocInvoiceReceipts.clearSelectedItems();
                            rgAdhocInvoiceReceipts.dataBind();
                            rgAdhocInvoiceReceipts_OnGridCreated($find("<%= rgAdhocInvoiceReceipts.ClientID%>"), '');
                            if (rgAdhocInvoiceReceipts.get_selectedItems().length == 0)
                                rgAdhocInvoiceReceipts.selectItem(rgAdhocInvoiceReceipts.get_dataItems()[0].get_element());
                        }
                        else {
                            alert(recpBatchList[0].ErrMsg);
                        }
                    }

                    else {
                        BindEmptyReceiptsBatches();
                    }
                    $find("<%= ralpAdhocInvoiceReceipts.ClientID %>").hide("<%= tblAdhocInvoiceReceipts.ClientID %>");
                    return false;
                }

                function BindReceiptBatchFailure() {
                    $find("<%= ralpAdhocInvoiceReceipts.ClientID %>").hide("<%= tblAdhocInvoiceReceipts.ClientID %>");
                    alert(result.get_message());
                }

                function BindEmptyReceiptsBatches() {
                    var masterTableView = $find("<%= rgAdhocInvoiceReceipts.ClientID%>").get_masterTableView();
                    DeleteNegativeIndexItem($find("<%= rgAdhocInvoiceReceipts.ClientID%>"));
                    masterTableView.clearSelectedItems();
                    masterTableView.set_virtualItemCount(0);
                    masterTableView.set_dataSource(new Array());
                    masterTableView.dataBind();
                    rgAdhocInvoiceReceipts_OnGridCreated($find("<%= rgAdhocInvoiceReceipts.ClientID%>"), '');
                }

                // Receipts Grid
                function rgAdhocInvoiceReceipts_OnGridCreated(sender, args) {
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
                    if ($find("<%= rgAdhocInvoiceReceipts.ClientID %>") != null) {
                        var rgAdhocInvoiceReceipts = $find("<%= rgAdhocInvoiceReceipts.ClientID %>");
                        var scrollArea = rgAdhocInvoiceReceipts.GridDataDiv;
                        var provdecidedHt = browserWinHeight - 240;

                        if (scrollArea != null) {
                            var dataHeight = rgAdhocInvoiceReceipts.get_masterTableView().get_element().clientHeight;
                            if (provdecidedHt > dataHeight) {
                                scrollArea.style.height = dataHeight + 35 + "px";
                                rgAdhocInvoiceReceipts.GridHeaderDiv.style.marginRight = "0px";
                                rgAdhocInvoiceReceipts.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                            }
                            else {
                                scrollArea.style.height = provdecidedHt + 35 + "px";
                                rgAdhocInvoiceReceipts.GridHeaderDiv.style.marginRight = "17px";
                                rgAdhocInvoiceReceipts.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                            }
                        }
                    }
                }

                function rgAdhocInvoiceReceipts_OnRowSelected(sender, args) {
                    $find("<%= ucAdhocBatches.ClientID %>" + "_rwAdhocReceipts").close();
                    document.getElementById("<%= ibAddAdhocInvoiceReceipts.ClientID %>").style.display = "";
                    document.getElementById("<%= rbAdhocDelReceiptBatch.ClientID %>").style.display = "";
                    document.getElementById("<%= rbAdhocPrintReceiptBatch.ClientID %>").style.display = "";
                    document.getElementById("<%= rbAdhocSaveReceiptBatch.ClientId %>").title = "Update";
                }

                // Changing the value of the cell
                function rgAdhocInvoiceReceipts_OnBatchEditCellValueChanged(sender, args) {
                    if (args.get_row().id.toString().indexOf("-") == -1) {
                        if (args.get_columnUniqueName() == "adh_rec_id" || args.get_columnUniqueName() == "adh_inv_comp_id" || args.get_columnUniqueName() == "grp_id" ||
                            args.get_columnUniqueName() == "payment_type" || args.get_columnUniqueName() == "document_num" ||
                            args.get_columnUniqueName() == "amount" || args.get_columnUniqueName() == "memo") {

                            var dataItem = args.get_row().control;
                            var adh_rec_id = dataItem.getDataKeyValue("adh_rec_id");
                            var oldadh_inv_comp_id = dataItem.getDataKeyValue("adh_inv_comp_id");
                            var oldgrp_id = dataItem.getDataKeyValue("grp_id")
                            var oldpayment_type = dataItem.getDataKeyValue("payment_type");
                            var olddocument_num = dataItem.getDataKeyValue("document_num");
                            var oldamount = dataItem.getDataKeyValue("amount");
                            var oldmemo = dataItem.getDataKeyValue("memo");

                            var newadh_inv_comp_id, newgrp_id, newpayment_type, newdocument_num, newamount, newmemo;

                            if (args.get_columnUniqueName() == "adh_inv_comp_id") {
                                newadh_inv_comp_id = args.get_editorValue();
                                newgrp_id = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "grp_id"));
                                newamount = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "amount"));
                                newpayment_type = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "payment_type"));
                                newdocument_num = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "document_num"));
                                newmemo = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "memo"));
                            }
                            if (args.get_columnUniqueName() == "grp_id") {
                                newgrp_id = args.get_editorValue();
                                newamount = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "amount"));
                                newpayment_type = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "payment_type"));
                                newdocument_num = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "document_num"));
                                newadh_inv_comp_id = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "adh_inv_comp_id"));
                                newmemo = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "memo"));
                            }
                            if (args.get_columnUniqueName() == "payment_type") {
                                newpayment_type = args.get_editorValue();
                                newgrp_id = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "grp_id"));
                                newamount = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "amount"));
                                newdocument_num = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "document_num"));
                                newadh_inv_comp_id = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "adh_inv_comp_id"));
                                newmemo = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "memo"));
                            }
                            if (args.get_columnUniqueName() == "document_num") {
                                newdocument_num = args.get_editorValue();
                                newgrp_id = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "grp_id"));
                                newamount = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "amount"));
                                newpayment_type = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "payment_type"));
                                newadh_inv_comp_id = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "adh_inv_comp_id"));
                                newmemo = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "memo"));
                            }
                            if (args.get_columnUniqueName() == "amount") {
                                newamount = args.get_editorValue();
                                newgrp_id = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "grp_id"));
                                newpayment_type = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "payment_type"));
                                newdocument_num = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "document_num"));
                                newadh_inv_comp_id = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "adh_inv_comp_id"));
                                newmemo = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "memo"));
                            }
                            if (args.get_columnUniqueName() == "memo") {
                                newmemo = args.get_editorValue();
                                newgrp_id = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "grp_id"));
                                newamount = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "amount"));
                                newpayment_type = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "payment_type"));
                                newdocument_num = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "document_num"));
                                newadh_inv_comp_id = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "adh_inv_comp_id"));
                            }

                            var rlbAdhocReceipts = $find("<%= rlbAdhocReceipts.ClientID %>");
                            var matchItem = rlbAdhocReceipts.findItemByValue(adh_rec_id);
                            if (matchItem == null) {
                                var item = new Telerik.Web.UI.RadListBoxItem();
                                item.set_text(newadh_inv_comp_id + "|" + newgrp_id + "|" + newpayment_type + "|" + newdocument_num + "|" + newamount
                                    + "|" + newmemo);
                                item.set_value(adh_rec_id);
                                rlbAdhocReceipts.trackChanges();
                                rlbAdhocReceipts.get_items().add(item);
                                rlbAdhocReceipts.commitChanges();
                            }
                            else {
                                if (newadh_inv_comp_id != oldadh_inv_comp_id || newgrp_id != oldgrp_id || newpayment_type != oldpayment_type
                                    || newdocument_num != olddocument_num || newamount != oldamount || newmemo != oldmemo) {

                                    matchItem.set_text(newadh_inv_comp_id + "|" + newgrp_id + "|" + newpayment_type + "|" + newdocument_num + "|" + newamount + "|" + newmemo);
                                }
                                else {
                                    rlbAdhocReceipts.trackChanges();
                                    rlbAdhocReceipts.get_items().remove(matchItem);
                                    rlbAdhocReceipts.commitChanges();
                                }
                            }
                        }
                    }
                }

                // OnBatchEditOpening
                function rgAdhocInvoiceReceipts_OnBatchEditOpening(sender, args) {

                    if (args.get_columnUniqueName() == "company_name" || args.get_columnUniqueName() == "grp_num" || args.get_columnUniqueName() == "amount" || args.get_columnUniqueName() == "payment_type" || args.get_columnUniqueName() == "document_num") {
                        if (args.get_row().control.get_itemIndexHierarchical() >= 0) {
                            var lblRecpFlag = args.get_row().control.getDataKeyValue("posted_recp_flag");
                            if (lblRecpFlag == "Y") {
                                args.set_cancel(true);
                            }
                        }
                    }

                }

                function rgAdhocInvoiceReceipts_OnBatchEditOpened(sender, args) {
                    if (args.get_columnUniqueName() == "company_name") {
                        var rcbAdhocCompanyName = $telerik.findControl(args.get_cell(), "rcbAdhocCompanyName");
                        if (rcbAdhocCompanyName != null) {
                            if (rcbAdhocCompanyName.get_value() == "") {
                                rcbAdhocCompanyName.clearItems();
                            }
                        }
                    }
                    if (args.get_columnUniqueName() == "grp_num") {
                        var rcbGroup = $telerik.findControl(args.get_cell(), "ucAdhocGrpforGrid_rcbGroup");
                        if (rcbGroup != null) {
                            if (rcbGroup.get_value() == "") {
                                rcbGroup.clearItems();
                            }
                        }
                    }
                    if (args.get_row().id.split("__")[1] < 0) {
                        if (args.get_columnUniqueName() == "amount") {
                            var rntbAdhocAmount = $telerik.findControl(args.get_cell(), "rntbAdhocAmount");
                            if (rntbAdhocAmount.get_value() == "") {
                                rntbAdhocAmount.set_value("0");
                            }
                        }
                        if (args.get_columnUniqueName() == "payment_type") {
                            var defaultValue = $find("<%= rcbAdhocDefault.ClientID%>").get_text();
                            if ($telerik.findControl(args.get_cell(), "rcbAdhocPaymentType").get_value() == "") {
                                var DocumentType = $telerik.findControl(args.get_cell(), "rcbAdhocPaymentType").findItemByText(defaultValue);
                                DocumentType.select();
                            }
                        }
                    }
                    if (populateRecFlag == "Y") {
                        var selectedItemToCopy = sender.get_masterTableView().get_selectedItems()[0];
                        var masterTableView = sender.get_masterTableView();
                        if (args.get_columnUniqueName() == "company_name") {
                            var rcbAdhocCompanyName = $telerik.findControl(args.get_cell(), "rcbAdhocCompanyName");
                            var company_name, adh_inv_comp_id;
                            company_name = masterTableView.getCellByColumnUniqueName(selectedItemToCopy, "company_name").children[0].innerHTML.trim();
                            adh_inv_comp_id = masterTableView.getCellByColumnUniqueName(selectedItemToCopy, "adh_inv_comp_id").children[0].innerHTML.trim();
                            rcbAdhocCompanyName.clearSelection();
                            rcbAdhocCompanyName.get_items().clear();
                            rcbAdhocCompanyName.set_text(company_name);
                            rcbAdhocCompanyName.set_value(adh_inv_comp_id);
                        }

                        if (args.get_columnUniqueName() == "adh_inv_comp_id") {
                            var adh_inv_comp_id;
                            adh_inv_comp_id = masterTableView.getCellByColumnUniqueName(selectedItemToCopy, "adh_inv_comp_id").children[0].innerHTML.trim();
                            $telerik.findControl(args.get_row(), "rcbAdhocCompanyName").set_value(company_name);
                            $telerik.findElement(args.get_cell(), "lblAdhInvCompId").innerHTML = adh_inv_comp_id;
                        }
                        if (args.get_columnUniqueName() == "grp_num") {
                            var grp_num, grp_id;
                            var rcbAdhocGrp = $telerik.findControl(args.get_cell(), "ucAdhocGrpforGrid_rcbGroup");
                            grp_num = masterTableView.getCellByColumnUniqueName(selectedItemToCopy, "grp_num").children[0].innerHTML.trim();
                            grp_id = masterTableView.getCellByColumnUniqueName(selectedItemToCopy, "grp_id").children[0].innerHTML.trim();
                            rcbAdhocGrp.clearSelection();
                            rcbAdhocGrp.get_items().clear();
                            rcbAdhocGrp.set_text(grp_num);
                            rcbAdhocGrp.set_value(grp_id);


                        }
                        if (args.get_columnUniqueName() == "grp_id") {
                            var grp_id;
                            grp_id = masterTableView.getCellByColumnUniqueName(selectedItemToCopy, "grp_id").children[0].innerHTML.trim();
                            $telerik.findElement(args.get_cell(), "lblAdhInvGrpId").innerHTML = grp_id;
                        }
                        if (args.get_columnUniqueName() == "grp_name") {
                            var grp_name;
                            grp_name = masterTableView.getCellByColumnUniqueName(selectedItemToCopy, "grp_name").children[0].innerHTML.trim();
                            $telerik.findElement(args.get_cell(), "lblAdhocEdGrpName").innerHTML = grp_name;
                        }
                        if (args.get_columnUniqueName() == "posted_recp_flag") {
                            var posted_recp_flag;
                            posted_recp_flag = masterTableView.getCellByColumnUniqueName(selectedItemToCopy, "posted_recp_flag").children[0].innerHTML.trim();
                            $telerik.findElement(args.get_cell(), "lblRecpFlag").innerHTML = posted_recp_flag;

                        }

                        if (args.get_columnUniqueName() == "document_num") {
                            var doc_num;
                            doc_num = masterTableView.getCellByColumnUniqueName(selectedItemToCopy, "document_num").children[0].innerHTML.trim();
                            $telerik.findControl(args.get_cell(), "rtbAdhocDocumentNumber").set_value(doc_num);
                        }
                        if (args.get_columnUniqueName() == "payment_type") {
                            var pym_type;
                            pym_type = masterTableView.getCellByColumnUniqueName(selectedItemToCopy, "payment_type").children[0].innerHTML.trim();
                            $telerik.findControl(args.get_cell(), "rcbAdhocPaymentType").findItemByValue(pym_type).select();
                        }
                        if (args.get_columnUniqueName() == "amount") {
                            var amount;
                            amount = masterTableView.getCellByColumnUniqueName(selectedItemToCopy, "amount").children[0].innerHTML.trim();
                            $telerik.findControl(args.get_cell(), "rntbAdhocAmount").set_value(amount);
                        }
                        if (args.get_columnUniqueName() == "memo") {
                            var memo;
                            memo = masterTableView.getCellByColumnUniqueName(selectedItemToCopy, "memo").children[0].innerHTML.trim();
                            if (memo == "&nbsp;")
                                memo = "";
                            $telerik.findControl(args.get_cell(), "rtbAdhocmemo").set_value(memo);
                        }
                    }
                    return false;

                }

                function rgAdhocInvoiceReceipts_OnBatchEditClosed(sender, args) {
                    if (args.get_columnUniqueName() == "memo") {
                        rgAdhocInvoiceReceipts_OnGridCreated($find("<%= rgAdhocInvoiceReceipts.ClientID %>"), '');
                    }

                }

                function rgAdhocInvoiceReceipts_OnRowDataBound(sender, args) {
                    if (args.get_item().findElement("DeleteReceipt") != null) {
                        document.getElementById(args.get_item().findElement("DeleteReceipt").id).setAttribute("adh_rec_id", args.get_dataItem()["adh_rec_id"]);
                        document.getElementById(args.get_item().findElement("DeleteReceipt").id).setAttribute("grp_name", args.get_dataItem()["grp_name"]);
                        document.getElementById(args.get_item().findElement("DeleteReceipt").id).setAttribute("document_num", args.get_dataItem()["document_num"]);
                        document.getElementById(args.get_item().findElement("DeleteReceipt").id).setAttribute("onclick", "javascript:return DeleteReceipts(this);");
                    }
                    if (args.get_item().findElement("imgAttach") != null) {
                        args.get_item().findElement("imgAttach").setAttribute("adh_rec_id", args.get_dataItem()["adh_rec_id"]);
                    }
                }

                function ibAdhocAddNewReceipts_OnClientClick(sender) {
                    if (document.getElementById("<%= hfRecBatchId.ClientID %>").value == "") {
                        alert("Please Select/Create a Batch");
                    }
                    else {
                        $find("<%= rgAdhocInvoiceReceipts.ClientID%>").get_batchEditingManager().addNewRecord($find("<%= rgAdhocInvoiceReceipts.ClientID%>").get_masterTableView());
                    }
                    rgAdhocInvoiceReceipts_OnGridCreated($find("<%= rgAdhocInvoiceReceipts.ClientID%>"), '');
                    return false;
                }

                // rgAdhocInvoiceReceipts - SaveChanges
                function ibAdhocSaveChanges_OnClientClick(sender) {
                    if ($find("<%= rgAdhocInvoiceReceipts.ClientID %>").get_batchEditingManager().get_currentlyEditedRow() != null) {
                        return false;
                    }
                    var rgAdhocInvoiceReceipts = $find("<%= rgAdhocInvoiceReceipts.ClientID %>");
                    var masterTableView = $find("<%= rgAdhocInvoiceReceipts.ClientID %>").get_masterTableView();
                    var result;
                    var GridHasChanges = rgAdhocInvoiceReceipts.get_batchEditingManager().hasChanges(masterTableView);
                    if (GridHasChanges == true) {
                        result = FormReceiptsBatchXML();
                        $find("<%=ralpAdhocInvoiceReceipts.ClientID %>").show("<%=tblAdhocInvoiceReceipts.ClientID %>");
                        PageMethods.ManageXMLReceiptsBatch("<bch>" + ReceiptsBatchXML + "</bch>", ManageXMLReceiptsBatchSuccess, ManageXMLReceiptsBatchFailure);
                    }
                    else {
                        alert("No Changes to save");
                    }
                    return false;
                }

                function FormReceiptsBatchXML() {
                    ReceiptsBatchXML = "";

                    //Updating
                    var rlbAdhocReceipts = $find("<%= rlbAdhocReceipts.ClientID %>");
                    var listBoxItemCount = rlbAdhocReceipts.get_items().get_count();
                    for (listItemIndex = 0; listItemIndex < listBoxItemCount; listItemIndex++) {
                        var item = rlbAdhocReceipts.getItem(listItemIndex);
                        mode = "UPDATE";
                        var adh_rec_bch_id = document.getElementById("<%= hfRecBatchId.ClientID %>").value;

                        AdhocReceipts_XMLForm(item.get_value(), item.get_text().split("|")[0], item.get_text().split("|")[1], adh_rec_bch_id, item.get_text().split("|")[2],
                            item.get_text().split("|")[3], item.get_text().split("|")[4].replace(/,/g, ''), item.get_text().split("|")[5], mode);
                    }
                    //Inserting
                    var rgAdhocInvoiceReceipts = $find("<%= rgAdhocInvoiceReceipts.ClientID %>");
                    var masterTableView = $find("<%= rgAdhocInvoiceReceipts.ClientID %>").get_masterTableView();
                    var dataItemCount = masterTableView.get_dataItems().length;
                    for (var itemIndex = 0; itemIndex < dataItemCount; itemIndex++) {
                        var dataItem = masterTableView.get_dataItems()[itemIndex];
                        if (dataItem.get_itemIndexHierarchical() < 0) {
                            mode = "INSERT";
                            var adh_rec_id = "";
                            var adh_rec_bch_id = document.getElementById("<%= hfRecBatchId.ClientID %>").value;
                            var adh_inv_comp_id = rgAdhocInvoiceReceipts.get_batchEditingManager().getCellValue(dataItem.get_cell("adh_inv_comp_id"));
                            var grp_id = rgAdhocInvoiceReceipts.get_batchEditingManager().getCellValue(dataItem.get_cell("grp_id"));
                            var payment_type = rgAdhocInvoiceReceipts.get_batchEditingManager().getCellValue(dataItem.get_cell("payment_type"));
                            var document_num = rgAdhocInvoiceReceipts.get_batchEditingManager().getCellValue(dataItem.get_cell("document_num"));
                            var amount = rgAdhocInvoiceReceipts.get_batchEditingManager().getCellValue((dataItem.get_cell("amount"))).replace(/,/g, '');
                            var memo = rgAdhocInvoiceReceipts.get_batchEditingManager().getCellValue(dataItem.get_cell("memo"));

                            AdhocReceipts_XMLForm(adh_rec_id, adh_inv_comp_id, grp_id, adh_rec_bch_id, payment_type, document_num, amount, memo, mode);
                        }
                        else {
                            break;
                        }
                    }
                }

                function AdhocReceipts_XMLForm(adh_rec_id, adh_inv_comp_id, grp_id, adh_rec_bch_id, payment_type, document_num, amount, memo, mode) {
                    ReceiptsBatchXML = ReceiptsBatchXML + "<dtl><adh_rec_id>" + adh_rec_id + "</adh_rec_id>"
                    ReceiptsBatchXML = ReceiptsBatchXML + "<adh_inv_comp_id>" + adh_inv_comp_id + "</adh_inv_comp_id>"
                    ReceiptsBatchXML = ReceiptsBatchXML + "<grp_id>" + grp_id + "</grp_id>"
                    ReceiptsBatchXML = ReceiptsBatchXML + "<adh_rec_bch_id>" + adh_rec_bch_id + "</adh_rec_bch_id>"
                    ReceiptsBatchXML = ReceiptsBatchXML + "<paytyp>" + payment_type + "</paytyp>"
                    ReceiptsBatchXML = ReceiptsBatchXML + "<doc>" + document_num + "</doc>"
                    ReceiptsBatchXML = ReceiptsBatchXML + "<amount>" + amount + "</amount>"
                    ReceiptsBatchXML = ReceiptsBatchXML + "<memo>" + memo + "</memo>"
                    ReceiptsBatchXML = ReceiptsBatchXML + "<mode>" + mode + "</mode></dtl>"

                }

                //Delete Record
                function DeleteReceipts(sender) {
                    var recpId = sender.getAttribute("adh_rec_id");
                    var name = sender.getAttribute("grp_name");
                    var documentNum = sender.getAttribute("document_num");
                    var rgAdhocInvoiceReceipts = $find("<%= rgAdhocInvoiceReceipts.ClientID%>");
                    if (confirm("Are you sure you want to delete - '" + name + "' with Chk/Doc Num '" + documentNum + "'?")) {
                        if ($find("<%= rgAdhocInvoiceReceipts.ClientID%>").get_batchEditingManager().hasChanges($find("<%= rgAdhocInvoiceReceipts.ClientID%>").get_masterTableView()) == false) {
                            ReceiptsBatchXML = "";
                            AdhocReceipts_XMLForm(recpId, '', '', '', '', '', '', '', 'DELETE');
                            $find("<%= ralpAdhocInvoiceReceipts.ClientID%>").show("<%= tblAdhocInvoiceReceipts.ClientID%>");
                            PageMethods.ManageXMLReceiptsBatch("<bch>" + ReceiptsBatchXML + "</bch>", ManageXMLReceiptsBatchSuccess, ManageXMLReceiptsBatchFailure);
                        }
                        else {
                            alert("Please save or cancel changes.");
                        }
                        return false;
                    }
                    return false;
                }
                function ManageXMLReceiptsBatchSuccess(result) {
                    if (result.split("|")[0] != "SUCCESS") {
                        alert(result.split("|")[0]);
                    }
                    else {
                        ClearBatchEditingChanges($find("<%= rgAdhocInvoiceReceipts.ClientID%>"));
                        DeleteNegativeIndexItem($find("<%= rgAdhocInvoiceReceipts.ClientID%>"));
                        BindReceiptsBatches();
                    }
                    $find("<%=ralpAdhocInvoiceReceipts.ClientID %>").hide("<%=tblAdhocInvoiceReceipts.ClientID %>");

                    return false;
                }

                function ManageXMLReceiptsBatchFailure(result) {
                    alert(result.get_message());
                } 

                function ibAdhocCancelChanges_OnClientClick(sender, args) {                  
                    var rgAdhocInvoiceReceipts = $find("<%= rgAdhocInvoiceReceipts.ClientID%>");
                    if (rgAdhocInvoiceReceipts.get_batchEditingManager().hasChanges(rgAdhocInvoiceReceipts.get_masterTableView()) == true) {
                        if (!confirm("There are unsaved changes. Are you sure you want to continue?")) {
                            return false;
                        }
                        ClearBatchEditingChanges(rgAdhocInvoiceReceipts);                        
                    }
                    DeleteNegativeIndexItem(rgAdhocInvoiceReceipts);
                    BindReceiptsBatches();
                    return false;
                }

                function ClearBatchEditingChanges(sender) {                    
                    $find("<%= rlbAdhocReceipts.ClientID %>").get_items().clear();
                    sender.get_batchEditingManager()._changes = {};
                    $('#' + sender.get_id() + ' td.rgBatchChanged').removeClass('rgBatchChanged')
                    sender.repaint();
                    return false;
                }

                function lnkGetAdhocReceipts_OnClientClicking(sender, args) {

                    if ($find("<%= rgAdhocInvoiceReceipts.ClientID%>").get_masterTableView().get_dataItems().length != 0) {
                        if (($find("<%= rgAdhocInvoiceReceipts.ClientID%>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) || ($find("<%= rgAdhocInvoiceReceipts.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgAdhocInvoiceReceipts.ClientID %>").get_masterTableView())) == true) {
                            alert("Please save or cancel changes.");
                            return false;
                        }
                    }
                    BindReceiptsBatches();
                    return false;
                }


                //Receipts ClearFilter
                function lnkAdhocRcptsClrFilter_OnClientClick(sender, args) {
                    if ($find("<%= rgAdhocInvoiceReceipts.ClientID%>").get_masterTableView().get_dataItems().length != 0) {
                        if (($find("<%= rgAdhocInvoiceReceipts.ClientID%>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) || ($find("<%= rgAdhocInvoiceReceipts.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgAdhocInvoiceReceipts.ClientID %>").get_masterTableView())) == true) {
                            alert("Please save or cancel changes.");
                            return false;
                        }
                    }
                    clearAdhocReceipts();
                    return false;
                }

                // Function - ClearFilter
                function clearAdhocReceipts(sender, args) {
                    var rgAdhocInvoiceReceipts = $find("<%= rgAdhocInvoiceReceipts.ClientID%>");
                    var FilterRow = $telerik.$(rgAdhocInvoiceReceipts.get_element()).find(".rgFilterRow");
                    $telerik.findElement(FilterRow[0], "adh_inv_comp_id").value = "";
                    $telerik.findElement(FilterRow[0], "company_name").value = "";
                    $telerik.findElement(FilterRow[0], "grp_num").value = "";
                    $telerik.findElement(FilterRow[0], "grp_id").value = "";
                    $telerik.findElement(FilterRow[0], "grp_name").value = "";
                    $telerik.findElement(FilterRow[0], "document_num").value = "";
                    $telerik.findElement(FilterRow[0], "amount").value = "";
                    $telerik.findElement(FilterRow[0], "memo").value = "";
                    var rcbAdhocPaymentType = $telerik.findControl(FilterRow[0], "rcbAdhocPaymentType");
                    rgAdhocInvoiceReceipts.get_masterTableView().get_filterExpressions().clear();
                    if (rcbAdhocPaymentType.get_value() != "All") {
                        clearFilterVar = "YES";
                        rcbAdhocPaymentType.findItemByText("All").select();
                        clearFilterVar = "NO";
                    }

                    BindReceiptsBatches();
                }

                //Show Filter Receipts
                function lnkAdhocRcptsShowFilter_OnClientClick(sender, args) {
                    if ($find("<%= rgAdhocInvoiceReceipts.ClientID%>").get_masterTableView().get_dataItems().length != 0) {
                        if (($find("<%= rgAdhocInvoiceReceipts.ClientID%>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) || ($find("<%= rgAdhocInvoiceReceipts.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgAdhocInvoiceReceipts.ClientID %>").get_masterTableView())) == true) {
                            alert("Please save or cancel changes.");
                            return false;
                        }
                    }
                    if (sender.innerHTML == "Show Filter") {
                        $find("<%= rgAdhocInvoiceReceipts.ClientID%>").get_masterTableView().showFilterItem();
                        sender.innerHTML = "Hide Filter";
                        $telerik.findElement($find("<%= rgAdhocInvoiceReceipts.ClientID%>").get_element(), "lnkAdhocRcptsClrFilter").style.display = "";
                        rgAdhocInvoiceReceipts_OnGridCreated($find("<%= rgAdhocInvoiceReceipts.ClientID%>"), '');
                    }
                    else {
                        $find("<%= rgAdhocInvoiceReceipts.ClientID%>").get_masterTableView().hideFilterItem();
                        sender.innerHTML = "Show Filter";
                        $telerik.findElement($find("<%= rgAdhocInvoiceReceipts.ClientID%>").get_element(), "lnkAdhocRcptsClrFilter").style.display = "none";
                        clearAdhocReceipts();
                    }
                    return false;
                }

                // Refresh Receipts Grid
                function imgAdhocRcptsRefresh_OnClientClick(sender) {
                    if ($find("<%= rgAdhocInvoiceReceipts.ClientID%>").get_masterTableView().get_dataItems().length != 0) {
                        if (($find("<%= rgAdhocInvoiceReceipts.ClientID%>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) || ($find("<%= rgAdhocInvoiceReceipts.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgAdhocInvoiceReceipts.ClientID %>").get_masterTableView())) == true) {
                            alert("Please save or cancel changes.");
                            return false;
                        }
                    }
                    BindReceiptsBatches();
                    return false;
                }

                function rcbAdhocCompanyName_OnClientItemsRequesting(sender, args) {
                    args.get_context()["matchStr"] = sender.get_text();
                }

                function rcbAdhocCompanyName_OnClientItemsRequested(sender, args) {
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

                function OnClientKeyPressing(sender, args) {
                    if (args.get_domEvent().keyCode == "38" || args.get_domEvent().keyCode == "40") {
                        sender.showDropDown();
                    }
                    if (sender.get_highlightedItem() != null) {
                        if ((args.get_domEvent().keyCode == "9") || (args.get_domEvent().keyCode == "10") || (args.get_domEvent().keyCode == "13")) {
                            sender.get_highlightedItem().select();
                        }
                    }
                }

                function rcbAdhocCompanyName_OnClientDropDownClosed(sender, args) {
                    if (sender.get_value() != "") {
                        if (sender.get_selectedItem() != null) {
                            $telerik.findElement(document, "lblAdhInvCompId").innerHTML = sender.get_value();
                        }
                    }
                    else {
                        $telerik.findElement(document, "lblAdhInvCompId").innerHTML = "";
                        sender.set_text("");
                        sender.set_value("");
                    }
                }


                function rcbAdhocGrp_OnClientDropDownClosed(sender, args) {
                    var lblAdhocEdGrpName = document.getElementById(sender.get_id().replace("grp_num_ucAdhocGrpforGrid_rcbGroup", "grp_name_lblAdhocEdGrpName"));
                    var lblAdhInvGrpId = document.getElementById(sender.get_id().replace("grp_num_ucAdhocGrpforGrid_rcbGroup", "grp_id_lblAdhInvGrpId"));
                    var txtAdhocGrpIDHidden = document.getElementById(sender.get_id().replace("grp_num_ucAdhocGrpforGrid_rcbGroup", "grp_num_txtAdhocGrpIDHidden"));
                    if (sender.get_value() != "") {
                        if (sender.get_selectedItem() != null) {
                            lblAdhInvGrpId.innerHTML = sender.get_value();
                            lblAdhocEdGrpName.innerHTML = sender.get_selectedItem().get_attributes().getAttribute("name");
                            txtAdhocGrpIDHidden.value = sender.get_value();
                        }
                    }
                    else {
                        $telerik.findElement(document, "lblAdhocEdGrpName").innerHTML = "";
                        $telerik.findElement(document, "lblAdhInvGrpId").innerHTML = "";
                        txtAdhocGrpIDHidden.value = "";
                    }
                }

                // Group - ClientValidationFunction
                function cvAdhocGrp_ClientValidationFunction(sender, args) {
                    var lblAdhInvGrpId = $telerik.findElement(document, "lblAdhInvGrpId");
                    if (lblAdhInvGrpId.innerHTML == "") {
                        args.IsValid = false;
                    }
                    else {
                        args.IsValid = true;
                    }
                }
                //Company - ClientValidationFunction
                function cvAdhocCompany_ClientValidationFunction(sender, args) {
                    var lblAdhInvCompId = $telerik.findElement(document, "lblAdhInvCompId");
                    if (lblAdhInvCompId.innerHTML == "") {
                        args.IsValid = false;
                    }
                    else {
                        args.IsValid = true;
                    }
                }
                function BindAdhocReceiptBatch() {
                    if (document.getElementById("<%= hfRecBatchId.ClientID %>").value != "") {
                        $find("<%= ralpAdhocInvoiceReceipts.ClientID%>").show("<%= tblAdhocInvoiceReceipts.ClientID%>");
                        PageMethods.GetAdhocReceiptBatches(document.getElementById("<%= hfRecBatchId.ClientID %>").value, AdhocReceiptBatchSuccess, AdhocReceiptBatchFailure);
                    }
                    return false;
                }
                // BindBatchReceipts - Success
                function AdhocReceiptBatchSuccess(retList) {
                    if (retList.split("|")[0] == "SUCCESS") {
                        $find("<%= rdpAdhocReceiptBatchDate.ClientID %>").set_selectedDate(new Date(retList.split("|")[1]));
                        $find("<%= rtbAdhocReceiptBatchDescription.ClientID %>").set_value(retList.split("|")[2]);
                        BindReceiptsBatches();
                    }
                    else {
                        alert(retList.split("|")[1]);
                    }
                    $find("<%= ralpAdhocInvoiceReceipts.ClientID%>").hide("<%= tblAdhocInvoiceReceipts.ClientID%>");
                    return false;
                }
                // BindBatchReceipts - Failure
                function AdhocReceiptBatchFailure(result) {
                    $find("<%= ralpAdhocInvoiceReceipts.ClientID%>").hide("<%= tblAdhocInvoiceReceipts.ClientID%>");
                    alert(result.get_message());
                    return false;
                }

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
                // Alert for negative amount
                function rntbAdhocAmount_OnValueChanging(sender, args) {
                    var amount = sender.get_textBoxValue();
                    if (amount < 0) {
                        alert("Negative amount should not be entered.");
                        args.set_cancel(true);
                    }
                    return false;
                }
                // ------------------------F3, F4, F6, F8 Option - Begin ---------------------

                function GetSelectedItem() {
                    var masterTableView = $find("<%= rgAdhocInvoiceReceipts.ClientID %>").get_masterTableView();
                    var currentRecIndex = $find("<%= rgAdhocInvoiceReceipts.ClientID %>").get_batchEditingManager().get_currentlyEditedRow().id.split("__")[1];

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
                    var totItemCount = $find("<%= rgAdhocInvoiceReceipts.ClientID %>").get_masterTableView().get_dataItems().length;
                    for (itemIndex = 0; itemIndex < totItemCount; itemIndex++) {
                        if ($find("<%= rgAdhocInvoiceReceipts.ClientID %>").get_masterTableView().get_dataItems()[itemIndex].get_itemIndexHierarchical() < 0)
                            count++;
                        else
                            break;
                    }
                    return count;
                }
                function rcbAdhocCompanyName_onkeyDown(sender, eve) {
                    if (eve.keyCode == '<%= Resources.ShortCutKeys.CopyField %>') {
                        var masterTableView = $find("<%= rgAdhocInvoiceReceipts.ClientID %>").get_masterTableView();
                        var company_name, adh_inv_comp_id;
                        if (GetSelectedItem() == false)
                            return false;
                        sender.control.clearSelection();
                        sender.control.get_items().clear();
                        company_name = masterTableView.getCellByColumnUniqueName(selectedItem, "company_name").children[0].innerHTML.trim();
                        adh_inv_comp_id = masterTableView.getCellByColumnUniqueName(selectedItem, "adh_inv_comp_id").children[0].innerHTML.trim();
                        sender.control.set_text(company_name);
                        sender.control.set_value(adh_inv_comp_id);
                        $telerik.findElement(document, "lblAdhInvCompId").innerHTML = adh_inv_comp_id;
                        eve.preventDefault();
                    }
                }

                function rcbAdhocGrp_onkeyDown(sender, eve) {
                    if (eve.keyCode == '<%= Resources.ShortCutKeys.CopyField %>') {
                        var masterTableView = $find("<%= rgAdhocInvoiceReceipts.ClientID %>").get_masterTableView();
                        var grp_name, grp_num, grp_id;

                        if (GetSelectedItem() == false)
                            return false;

                        sender.control.clearSelection();
                        sender.control.get_items().clear();
                        grp_num = masterTableView.getCellByColumnUniqueName(selectedItem, "grp_num").children[0].innerHTML.trim();
                        grp_name = masterTableView.getCellByColumnUniqueName(selectedItem, "grp_name").children[0].innerHTML.trim();
                        grp_id = masterTableView.getCellByColumnUniqueName(selectedItem, "grp_id").children[0].innerHTML.trim();
                        sender.control.set_text(grp_num);
                        sender.control.set_value(grp_id);
                        $telerik.findElement(document, "lblAdhocEdGrpName").innerHTML = grp_name;
                        $telerik.findElement(document, "lblAdhInvGrpId").innerHTML = grp_id;
                        eve.preventDefault();
                    }
                }

                function rgAdhocInvoiceReceipts_onkeydown(sender, eve) {
                    if (eve.keyCode == 119) {
                        eve.preventDefault();
                        if (document.activeElement.className == "rgFilterBox")
                            document.activeElement.blur();
                        setTimeout(function () {
                            var rgAdhocInvoiceReceipts = $find("<%= rgAdhocInvoiceReceipts.ClientID %>");
                            if (rgAdhocInvoiceReceipts.get_masterTableView().get_dataItems().length > 0) {
                                if (rgAdhocInvoiceReceipts.get_batchEditingManager().hasChanges(rgAdhocInvoiceReceipts.get_masterTableView()) || (rgAdhocInvoiceReceipts.get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0)) {
                                    alert("Please save or cancel changes.")
                                    return false;
                                }
                            }
                            BindReceiptsBatches();
                            return false;
                        }, 50);
                    }
                    if (eve.keyCode == '<%= Resources.ShortCutKeys.CopyAllField %>') {
                        eve.preventDefault();
                        var masterTableView = $find("<%= rgAdhocInvoiceReceipts.ClientID %>").get_masterTableView();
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
                    if (document.getElementById("<%= hfRecBatchId.ClientID %>").value != "") {
                        var grid = $find("<%= rgAdhocInvoiceReceipts.ClientID %>");
                        if ($telerik.findElement(grid.get_element(), "lnkAdhocRcptsClrFilter").innerHTML.trim() == "Hide Filter") {
                            alert("Please hide filter");
                            return false;
                        }
                        grid.get_masterTableView().fireCommand("InitInsert", "");
                    }
                    else if (document.getElementById("<%= hfRecBatchId.ClientID %>").value == "") {
                        alert("Please Select/Create a Batch");
                    }
                    return false;
                }

                function rtbAdhocDocumentNumber_onkeyDown(sender, eve) {
                    if (eve.keyCode == '<%= Resources.ShortCutKeys.CopyField %>') {
                        var masterTableView = $find("<%= rgAdhocInvoiceReceipts.ClientID %>").get_masterTableView();
                        var doc_num;

                        if (GetSelectedItem() == false)
                            return false;

                        doc_num = masterTableView.getCellByColumnUniqueName(selectedItem, "document_num").children[0].innerHTML.trim();
                        sender.control.set_value(doc_num);
                        eve.preventDefault();
                    }
                }
                function rcbAdhocPaymentType_onkeyDown(sender, eve) {
                    if (eve.keyCode == '<%= Resources.ShortCutKeys.CopyField %>') {
                        var masterTableView = $find("<%= rgAdhocInvoiceReceipts.ClientID %>").get_masterTableView();
                        var pay_type;

                        if (GetSelectedItem() == false)
                            return false;

                        pay_type = masterTableView.getCellByColumnUniqueName(selectedItem, "payment_type").children[0].innerHTML.trim();
                        sender.control.findItemByValue(pay_type).select();
                        eve.preventDefault();
                    }
                }

                function rntbAdhocAmount_onkeyDown(sender, eve) {
                    if (eve.keyCode == '<%= Resources.ShortCutKeys.CopyField %>') {
                        var masterTableView = $find("<%= rgAdhocInvoiceReceipts.ClientID %>").get_masterTableView();
                        var amount;

                        if (GetSelectedItem() == false)
                            return false;

                        amount = masterTableView.getCellByColumnUniqueName(selectedItem, "amount").children[0].innerHTML.trim();
                        sender.control.set_value(amount);
                        eve.preventDefault();
                    }
                }

                function rtbAdhocmemo_onkeyDown(sender, eve) {
                    if (eve.keyCode == '<%= Resources.ShortCutKeys.CopyField %>') {
                        var masterTableView = $find("<%= rgAdhocInvoiceReceipts.ClientID %>").get_masterTableView();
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
                function imgAttach_OnClientClick(sender, selectedTab) {
                    var adh_rec_id = sender.getAttribute("adh_rec_id");
                    var rgAttachment = $find("<%= ucClientAttachments.ClientID %>_rwAttachment_C_rgAttachment");
                    if (selectedTab == "RecBatches") {
                        var rgAdhocInvoiceReceipts = $find("rgAdhocInvoiceReceipts").get_masterTableView();
                        var rowindex = sender.parentNode.parentNode.rowIndex;
                        if (rgAdhocInvoiceReceipts.get_dataItems().length > 0) {
                            if (rgAdhocInvoiceReceipts.get_selectedItems()[0].get_itemIndex() != rowindex - 1) {
                                rgAdhocInvoiceReceipts.clearSelectedItems();
                                rgAdhocInvoiceReceipts.selectItem(rowindex - 1);

                            }
                        }
                        var docNum = $find("rgAdhocInvoiceReceipts").get_selectedItems()[0].getDataKeyValue("document_num");
                        $telerik.findElement(rgAttachment.get_element(), "AddNewRecordButton").style.display = "";
                        $telerik.findElement(rgAttachment.get_element(), "InitInsertButton").style.display = "";
                        document.getElementById("ucClientAttachments_rwAttachment_C_hfShowAccumulator").value = "";
                    }

                    else if (selectedTab == "QueryReceipt") {
                        var rgAdhInvQueryReceipt = $find("rgAdhInvQueryReceipt").get_masterTableView();
                        var rowindex = sender.parentNode.parentNode.rowIndex;
                        if (rgAdhInvQueryReceipt.get_dataItems().length > 0) {
                            if (rgAdhInvQueryReceipt.get_selectedItems()[0].get_itemIndex() != rowindex - 1) {
                                rgAdhInvQueryReceipt.clearSelectedItems();
                                rgAdhInvQueryReceipt.selectItem(rowindex - 1);
                            }
                        }
                        var docNum = $find("rgAdhInvQueryReceipt").get_selectedItems()[0].getDataKeyValue("document_num");
                        $telerik.findElement(rgAttachment.get_element(), "AddNewRecordButton").style.display = "none";
                        $telerik.findElement(rgAttachment.get_element(), "InitInsertButton").style.display = "none";
                        document.getElementById("<%= ucClientAttachments.ClientID %>_rwAttachment_C_hfShowAccumulator").value = "SHOW_ACCUM";
                    }
                    else if (selectedTab == "QueryInvoice") {
                        var rgAdhQuryInvReceipts = $find("rgAdhQuryInvReceipts").get_masterTableView();
                        var rowindex = sender.parentNode.parentNode.rowIndex;
                        if (rgAdhQuryInvReceipts.get_dataItems().length > 0) {
                            if (rgAdhQuryInvReceipts.get_selectedItems()[0].get_itemIndex() != rowindex - 1) {
                                rgAdhQuryInvReceipts.clearSelectedItems();
                                rgAdhQuryInvReceipts.selectItem(rowindex - 1);
                            }
                        }
                        var docNum = $find("rgAdhQuryInvReceipts").get_selectedItems()[0].getDataKeyValue("document_num");
                        $telerik.findElement(rgAttachment.get_element(), "AddNewRecordButton").style.display = "none";
                        $telerik.findElement(rgAttachment.get_element(), "InitInsertButton").style.display = "none";
                        document.getElementById("<%= ucClientAttachments.ClientID %>_rwAttachment_C_hfShowAccumulator").value = "SHOW_ACCUM";
                    }
                    document.getElementById("<%= ucClientAttachments.ClientID %>" + "_hfCurrentContextAttchmtId").value = "ADH_REC_ID";
                    document.getElementById("<%= ucClientAttachments.ClientID %>" + "_hfPmAdhRecId").value = adh_rec_id;
                    document.getElementById("<%= ucClientAttachments.ClientID %>" + "_hfShowHierarchy").value = "N";
                    document.getElementById("<%= ucClientAttachments.ClientID %>" + "_rwAttachment_C_hfAttWndTitle").value = "Attachments for Adhoc Invoice Receipts - " + docNum;
                    $find("<%= ucClientAttachments.ClientID %>_rwAttachment").show();
                    GetBindAttachments();
                    return false;
                }
                function rgAdhInvQueryReceipt_OnRowDataBound(sender, args) {
                    if (args.get_item().findElement("imgAttach") != null) {
                        args.get_item().findElement("imgAttach").setAttribute("adh_rec_id", args.get_dataItem()["adh_rec_id"]);
                    }
                }
                function rgAdhQuryInvReceipts_OnRowDataBound(sender, args) {
                    if (args.get_item().findElement("imgAttach") != null) {
                        args.get_item().findElement("imgAttach").setAttribute("adh_rec_id", args.get_dataItem()["adh_rec_id"]);
                    }
                }

                function rbAdhocPrintReceiptBatch_OnClientClicking(sender) {
                   
                    if ($find("<%= rgAdhocInvoiceReceipts.ClientID %>").get_masterTableView().get_dataItems().length != 0) {
                        if ($find("<%= rgAdhocInvoiceReceipts.ClientID %>").get_batchEditingManager().get_currentlyEditedRow() != null) {
                            alert("Please save or cancel changes.");
                            return false;
                        }
                        if (($find("<%= rgAdhocInvoiceReceipts.ClientID%>").get_batchEditingManager().hasChanges($find("<%= rgAdhocInvoiceReceipts.ClientID%>").get_masterTableView()) == true) || ($find("<%= rgAdhocInvoiceReceipts.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0)) {
                            alert("Please save or cancel changes.");
                            return false;
                        }
                    }
                    $find("<%= ralpAdhocInvoiceReceipts.ClientID%>").show("<%= tblAdhocInvReceipts.ClientID%>");
                    var Paramlist = "+P_ADH_REC_BCH_ID=" + document.getElementById("<%= hfRecBatchId.ClientID %>").value;
                    var destFileName = "AdhocReceiptsList"
                    var destFileFormat = "pdf"
                    PageMethods.RunAdhocReport(Paramlist, destFileFormat, destFileName, RunReportSuccess, RunReportFailure);
                }

                function RunReportSuccess(retVal) {
                    if (retVal.split("|")[0] == "SUCCESS") {
                        document.getElementById("<%= hfParam.ClientID %>").value = retVal.split("|")[1];
                        $find("<%=rbFile.ClientID %>").click();
                    }
                    else {
                        alert(retVal.split("|")[1]);
                    }
                    $find("<%= ralpAdhocInvoiceReceipts.ClientID%>").hide("<%= tblAdhocInvReceipts.ClientID%>");
                }

                function RunReportFailure(retVal) {
                    $find("<%= ralpAdhocInvoiceReceipts.ClientID%>").hide("<%= tblAdhocInvReceipts.ClientID%>");
                    alert(retVal.get_message());
                }

                // Receipts Batch - End             

                // Apply Receipts Tab - start

                function rgAdhocApply_OnGridCreated(sender, args) {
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
                    var scrollArea = $find("<%= rgAdhocApply.ClientID %>").GridDataDiv;
                    var provdecidedHt = browserWinHeight - 220;

                    if (scrollArea != null) {
                        var dataHeight = $find("<%= rgAdhocApply.ClientID %>").get_masterTableView().get_element().clientHeight;
                        if (provdecidedHt > dataHeight) {
                            scrollArea.style.height = dataHeight + "px";
                            $find("<%= rgAdhocApply.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                            $find("<%= rgAdhocApply.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }

                        else {
                            scrollArea.style.height = provdecidedHt + "px";
                            $find("<%= rgAdhocApply.ClientID %>").GridHeaderDiv.style.marginRight = "17px";
                            $find("<%= rgAdhocApply.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }
                    }

                }

                function rgAdhocApply_OnCommand(sender, args) {
                    args.set_cancel(true);
                }

                function rgAdhocApply_OnRowDataBound(sender, args) {
                    var masterTableView = $find("<%= rgAdhocApply.ClientID%>").get_masterTableView();
                    var rowIndex = args.get_item().get_itemIndexHierarchical();
                    var hfInvOpenAmt = args.get_item().findElement("hfInvOpenAmt");  // Invoice Open Amount (hfInvOpenAmt)
                    hfInvOpenAmt.value = args.get_dataItem()["balance_amount"].replace(/,/g, '');;

                    var hfInvAppAmt = args.get_item().findElement("hfInvAppAmt"); // Invoice Applied Amount (hfInvAppAmt)
                    hfInvAppAmt.value = args.get_dataItem()["applied_amount"].replace(/,/g, '');

                    var hfwriteoffAmt = args.get_item().findElement("hfwriteoffAmt"); // Invoice Writeoff Amount (hfwriteoffAmt)
                    hfwriteoffAmt.value = args.get_dataItem()["writeoff_amount"].replace(/,/g, '');;

                    restrictWriteoffvaluechanged = "Y";
                    var rntbAdhocwriteoffAmt = masterTableView.get_dataItems()[rowIndex].findControl("rntbAdhocWriteoffAmnt"); //Reset backgroundcolor as white (rebind)
                    rntbAdhocwriteoffAmt.get_styles().EnabledStyle[0] = "background-color: #FFFFFF";
                    rntbAdhocwriteoffAmt.get_styles().HoveredStyle[0] = "background-color: #FFFFFF";
                    rntbAdhocwriteoffAmt.get_styles().FocusedStyle[0] = "background-color: #FFFFFF";
                    rntbAdhocwriteoffAmt.updateCssClass();
                    if (hfwriteoffAmt.value == 0) {
                        rntbAdhocwriteoffAmt.set_value("");
                    }
                    else {
                        rntbAdhocwriteoffAmt.set_value(hfwriteoffAmt.value);
                    }

                    restrictWriteoffvaluechanged = "N";
                    restrictAppvaluechanged = "Y";
                    var rntbAdhocAppAmt = masterTableView.get_dataItems()[rowIndex].findControl("rntbAdhocAppAmnt");  //Reset backgroundcolor as white (rebind)
                    rntbAdhocAppAmt.get_styles().EnabledStyle[0] = "background-color: #FFFFFF";
                    rntbAdhocAppAmt.get_styles().HoveredStyle[0] = "background-color: #FFFFFF";
                    rntbAdhocAppAmt.get_styles().FocusedStyle[0] = "background-color: #FFFFFF";
                    rntbAdhocAppAmt.updateCssClass();
                    if (hfInvAppAmt.value == 0) {
                        rntbAdhocAppAmt.set_value("");
                    }
                    else {
                        rntbAdhocAppAmt.set_value(hfInvAppAmt.value);
                        totAppAmt = parseFloat(totAppAmt) + parseFloat(hfInvAppAmt.value);
                        document.getElementById("<%= hfPreAppAmt.ClientID%>").value = totAppAmt;   // Previous Applied Amount for Invoices(hfPreAppAmt)
                    }
                    if (args.get_item().findElement("rntbAdhocAppAmnt") != null) {
                        args.get_item().findControl("rntbAdhocAppAmnt").get_element().setAttribute("INDEX", args.get_item().get_itemIndexHierarchical());
                        args.get_item().findControl("rntbAdhocAppAmnt").get_element().setAttribute("onkeydown", "return rntbAppAmt_onkeydown(this , event ," + args.get_item().get_itemIndexHierarchical() + ")");
                        args.get_item().findControl("rntbAdhocAppAmnt").get_element().setAttribute("OnMouseDown", "return rntbAppAmt_OnMouseDown(this ," + args.get_item().get_itemIndexHierarchical() + ")");
                    }

                    if (args.get_item().findElement("rntbAdhocWriteoffAmnt") != null) {
                        args.get_item().findControl("rntbAdhocWriteoffAmnt").get_element().setAttribute("INDEX", args.get_item().get_itemIndexHierarchical());
                        args.get_item().findControl("rntbAdhocWriteoffAmnt").get_element().setAttribute("onkeydown", "return rntbwriteoffAmt_onkeydown(this , event ," + args.get_item().get_itemIndexHierarchical() + ")");
                        args.get_item().findControl("rntbAdhocWriteoffAmnt").get_element().setAttribute("OnMouseDown", "return rntbwriteoffAmt_OnMouseDown(this ," + args.get_item().get_itemIndexHierarchical() + ")");
                    }
                    if (args.get_item().findElement("rtbWriteoffMemo") != null) {
                        args.get_item().findControl("rtbWriteoffMemo").get_element().setAttribute("INDEX", args.get_item().get_itemIndexHierarchical());
                        args.get_item().findControl("rtbWriteoffMemo").get_element().setAttribute("onkeydown", "return rtbWriteoffMemo_onkeydown(this , event ," + args.get_item().get_itemIndexHierarchical() + ")");
                        args.get_item().findControl("rtbWriteoffMemo").get_element().setAttribute("OnMouseDown", "return rtbWriteoffMemo_OnMouseDown(this ," + args.get_item().get_itemIndexHierarchical() + ")");
                    }
                    restrictAppvaluechanged = "N";
                    var rtbWriteoffMemo = masterTableView.get_dataItems()[rowIndex].findControl("rtbWriteoffMemo");
                    var hfWriteoffMemo = args.get_item().findElement("hfWriteoffMemo");
                    hfWriteoffMemo.value = args.get_dataItem()["writeoff_memo"];
                    rtbWriteoffMemo.set_value(hfWriteoffMemo.value);
                }

                function rntbAppAmt_onkeydown(sender, event, itemIndex) {
                    var masterTableView = $find("<%= rgAdhocApply.ClientID %>").get_masterTableView();
                    if (event.keyCode == 38) {
                        if ($find("<%=rgAdhocApply.ClientID%>").get_masterTableView().get_dataItems()[(itemIndex - 1)] != undefined) {
                                            $find("<%=rgAdhocApply.ClientID%>").get_masterTableView().get_dataItems()[itemIndex].set_selected(false);
                                            $find("<%=rgAdhocApply.ClientID%>").get_masterTableView().get_dataItems()[(itemIndex - 1)].set_selected(true);
                                            $find("<%=rgAdhocApply.ClientID%>").get_masterTableView().get_dataItems()[itemIndex - 1].findElement("rntbAdhocAppAmnt").focus();
                                        }
                                        else
                                            $find("<%=rgAdhocApply.ClientID%>").get_masterTableView().get_dataItems()[itemIndex].findElement("rntbAdhocAppAmnt").focus();
                                        return false;
                                    }
                                    else if (event.keyCode == 40) {
                                        if ($find("<%=rgAdhocApply.ClientID%>").get_masterTableView().get_dataItems()[(itemIndex + 1)] != undefined) {
                                            $find("<%=rgAdhocApply.ClientID%>").get_masterTableView().get_dataItems()[itemIndex].set_selected(false);
                            $find("<%=rgAdhocApply.ClientID%>").get_masterTableView().get_dataItems()[(itemIndex + 1)].set_selected(true);
                            $find("<%=rgAdhocApply.ClientID%>").get_masterTableView().get_dataItems()[itemIndex + 1].findElement("rntbAdhocAppAmnt").focus();
                        }
                        else
                            $find("<%=rgAdhocApply.ClientID%>").get_masterTableView().get_dataItems()[itemIndex].findElement("rntbAdhocAppAmnt").focus();
                                        return false;
                                    }

                                    else if (event.keyCode == 39) {
                                        $find("<%=rgAdhocApply.ClientID%>").get_masterTableView().get_dataItems()[itemIndex].findElement("rntbAdhocWriteoffAmnt").focus();
                                        return false;
                                    }

                                    else if ((event.shiftKey) && (event.keyCode == 9)) {
                                        if ($find("<%=rgAdhocApply.ClientID%>").get_masterTableView().get_dataItems()[(itemIndex - 1)] != undefined) {
                                            $find("<%=rgAdhocApply.ClientID%>").get_masterTableView().get_dataItems()[itemIndex].set_selected(false);
                            $find("<%=rgAdhocApply.ClientID%>").get_masterTableView().get_dataItems()[(itemIndex - 1)].set_selected(true);
                            $find("<%=rgAdhocApply.ClientID%>").get_masterTableView().get_dataItems()[itemIndex - 1].findElement("rtbWriteoffMemo").focus();
                        }
                        else
                            $find("<%=rgAdhocApply.ClientID%>").get_masterTableView().get_dataItems()[itemIndex].findElement("rntbAdhocAppAmnt").focus();
                        return false;
                    }
                }

                function rntbAppAmt_OnMouseDown(sender, rowIndex) {
                    $find("<%= rgAdhocApply.ClientID %>").get_masterTableView().clearSelectedItems();
                    $find("<%= rgAdhocApply.ClientID %>").get_masterTableView().get_dataItems()[rowIndex].set_selected(true);
                    $find("<%=rgAdhocApply.ClientID%>").get_masterTableView().get_dataItems()[rowIndex].findElement("rntbAdhocAppAmnt").focus();
                }

                function rntbwriteoffAmt_OnMouseDown(sender, rowIndex) {
                    $find("<%= rgAdhocApply.ClientID %>").get_masterTableView().clearSelectedItems();
                    $find("<%= rgAdhocApply.ClientID %>").get_masterTableView().get_dataItems()[rowIndex].set_selected(true);
                    $find("<%=rgAdhocApply.ClientID%>").get_masterTableView().get_dataItems()[rowIndex].findElement("rntbAdhocWriteoffAmnt").focus();
                }

                function rntbwriteoffAmt_onkeydown(sender, event, itemIndex) {
                    var masterTableView = $find("<%= rgAdhocApply.ClientID %>").get_masterTableView();
                    if (event.keyCode == 38) {
                        if ($find("<%=rgAdhocApply.ClientID%>").get_masterTableView().get_dataItems()[(itemIndex - 1)] != undefined) {
                            $find("<%=rgAdhocApply.ClientID%>").get_masterTableView().get_dataItems()[itemIndex].set_selected(false);
                            $find("<%=rgAdhocApply.ClientID%>").get_masterTableView().get_dataItems()[(itemIndex - 1)].set_selected(true);
                            $find("<%=rgAdhocApply.ClientID%>").get_masterTableView().get_dataItems()[itemIndex - 1].findElement("rntbAdhocWriteoffAmnt").focus();
                        }
                        else
                            $find("<%=rgAdhocApply.ClientID%>").get_masterTableView().get_dataItems()[itemIndex].findElement("rntbAdhocWriteoffAmnt").focus();
                        return false;
                    }

                    else if (event.keyCode == 40) {
                        if ($find("<%=rgAdhocApply.ClientID%>").get_masterTableView().get_dataItems()[(itemIndex + 1)] != undefined) {
                            $find("<%=rgAdhocApply.ClientID%>").get_masterTableView().get_dataItems()[itemIndex].set_selected(false);
                            $find("<%=rgAdhocApply.ClientID%>").get_masterTableView().get_dataItems()[(itemIndex + 1)].set_selected(true);
                            $find("<%=rgAdhocApply.ClientID%>").get_masterTableView().get_dataItems()[itemIndex + 1].findElement("rntbAdhocWriteoffAmnt").focus();
                        }
                        else
                            $find("<%=rgAdhocApply.ClientID%>").get_masterTableView().get_dataItems()[itemIndex].findElement("rntbAdhocWriteoffAmnt").focus();
                        return false;
                    }
                        else if (event.keyCode == 39) {
                        $find("<%=rgAdhocApply.ClientID%>").get_masterTableView().get_dataItems()[itemIndex].findElement("rtbWriteoffMemo").focus();
                        return false;
                    }
                    else if ((event.keyCode == 37) || ((event.shiftKey) && (event.keyCode == 9))) {
                        $find("<%=rgAdhocApply.ClientID%>").get_masterTableView().get_dataItems()[itemIndex].findElement("rntbAdhocAppAmnt").focus();
                        return false;
                    }
                    else if (event.keyCode == 9) {
                        $find("<%=rgAdhocApply.ClientID%>").get_masterTableView().get_dataItems()[itemIndex].findElement("rtbWriteoffMemo").focus();
                        return false;
                    }
                }

                function rtbWriteoffMemo_OnMouseDown(sender, rowIndex) {
                    if (writeOffMemoIndex == "") {
                        var masterTableView = $find("<%= rgAdhocApply.ClientID %>").get_masterTableView();
                        masterTableView.clearSelectedItems();
                        masterTableView.get_dataItems()[rowIndex].set_selected(true);
                        masterTableView.get_dataItems()[rowIndex].findElement("rtbWriteoffMemo").focus();
                        var writeoffAmount = masterTableView.get_dataItems()[rowIndex].findControl("rntbAdhocWriteoffAmnt").get_value();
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
                    var masterTableView = $find("<%= rgAdhocApply.ClientID %>").get_masterTableView();
                    if (event.keyCode == 38) {
                        if ($find("<%=rgAdhocApply.ClientID%>").get_masterTableView().get_dataItems()[(itemIndex - 1)] != undefined) {
                            $find("<%=rgAdhocApply.ClientID%>").get_masterTableView().get_dataItems()[itemIndex].set_selected(false);
                            $find("<%=rgAdhocApply.ClientID%>").get_masterTableView().get_dataItems()[(itemIndex - 1)].set_selected(true);
                            $find("<%=rgAdhocApply.ClientID%>").get_masterTableView().get_dataItems()[itemIndex - 1].findElement("rtbWriteoffMemo").focus();
                        }
                        else
                            $find("<%=rgAdhocApply.ClientID%>").get_masterTableView().get_dataItems()[itemIndex].findElement("rtbWriteoffMemo").focus();
                        return false;
                    }
                    else if (event.keyCode == 40) {
                        if ($find("<%=rgAdhocApply.ClientID%>").get_masterTableView().get_dataItems()[(itemIndex + 1)] != undefined) {
                            $find("<%=rgAdhocApply.ClientID%>").get_masterTableView().get_dataItems()[itemIndex].set_selected(false);
                            $find("<%=rgAdhocApply.ClientID%>").get_masterTableView().get_dataItems()[(itemIndex + 1)].set_selected(true);
                            $find("<%=rgAdhocApply.ClientID%>").get_masterTableView().get_dataItems()[itemIndex + 1].findElement("rtbWriteoffMemo").focus();
                        }
                        else
                            $find("<%=rgAdhocApply.ClientID%>").get_masterTableView().get_dataItems()[itemIndex].findElement("rtbWriteoffMemo").focus();
                        return false;
                    }
                    else if ((event.keyCode == 37) || ((event.shiftKey) && (event.keyCode == 9))) {
                        $find("<%=rgAdhocApply.ClientID%>").get_masterTableView().get_dataItems()[itemIndex].findElement("rntbAdhocWriteoffAmnt").focus();
                        return false;
                    }
                    else if (event.keyCode == 9) {
                        if ($find("<%=rgAdhocApply.ClientID%>").get_masterTableView().get_dataItems()[(itemIndex + 1)] != undefined) {
                            $find("<%=rgAdhocApply.ClientID%>").get_masterTableView().get_dataItems()[itemIndex].set_selected(false);
                            $find("<%=rgAdhocApply.ClientID%>").get_masterTableView().get_dataItems()[(itemIndex + 1)].set_selected(true);
                            $find("<%=rgAdhocApply.ClientID%>").get_masterTableView().get_dataItems()[itemIndex + 1].findElement("rntbAdhocAppAmnt").focus();
                        }
                        else
                            $find("<%=rgAdhocApply.ClientID%>").get_masterTableView().get_dataItems()[itemIndex].findElement("rtbWriteoffMemo").focus();
                        return false;
                    }
                }

                function rcbAdhocAppGrp_OnClientSelectedIndexChanged(sender, args) {
                    if (sender.get_value() != "") {
                        $find("<%= rtbName.ClientID %>").set_value(sender.get_selectedItem().get_attributes().getAttribute("name"));
                        document.getElementById("<%= ucAdhocReceipts.ClientID %>" + "_hfAdhGrpId").value = $find("<%= ucGroupForGrid.ClientID%>_rcbGroup").get_value();
                        $find("<%= rtbAppDocNum.ClientID %>").set_value("");
                        $find("<%= rtbAppDate.ClientID %>").set_value("");
                        $find("<%= rtbAppDocType.ClientID %>").set_value("");
                        $find("<%= rtbAppAmount.ClientID %>").set_value("");
                        $find("<%= rtbAppOpenAmount.ClientID %>").set_value("");
                        $find("<%= rtbAppAppliedAmount.ClientID %>").set_value("");
                        document.getElementById("<%=hfRecId.ClientID%>").value = 0;
                        $find("<%= rgAdhocApply.ClientID %>").get_element().style.display = "none";
                    }
                }

                function rcbAdhocAppGroup_OnClientDropDownOpening(sender, args) {
                    var masterTableView = $find("<%= rgAdhocApply.ClientID %>").get_masterTableView();
                    if ($find("<%= rlbInvoice.ClientID %>").get_items().get_count() != 0) {
                        alert("Please save or cancel changes.");
                        setTimeout(function () {
                            sender.get_inputDomElement().blur();
                        }, 15);
                        args.set_cancel(true);
                        return false;
                    }
                    var itemCount = masterTableView.get_dataItems().length;
                    for (itemIndex = 0; itemIndex < itemCount; itemIndex++) {
                        var rntbAppAmtCtrl = masterTableView.get_dataItems()[itemIndex].findControl("rntbAdhocAppAmnt");
                        var rntbwriteoffAmtCtrl = masterTableView.get_dataItems()[itemIndex].findControl("rntbAdhocWriteoffAmnt");
                        if ((rntbAppAmtCtrl.get_element().style.backgroundColor == "rgb(255, 106, 106)") || (rntbwriteoffAmtCtrl.get_element().style.backgroundColor == "rgb(255, 106, 106)") || ($find("<%= rtbAppOpenAmount.ClientID %>").get_value() < 0)) {
                            alert("Please save or cancel changes.");
                            setTimeout(function () {
                                sender.get_inputDomElement().blur();
                            }, 15);
                            args.set_cancel(true);
                            return false;
                        }
                    }

                }


                function rcbAdhocAppGrp_OnClientDropDownClosed(sender, args) {
                    if (sender.get_value() == "") {
                        sender.clearSelection();
                        sender.clearItems();
                        $find("<%= rtbName.ClientID %>").set_value("");
                        $find("<%= rtbAppDocNum.ClientID %>").set_value("");
                        $find("<%= rtbAppDate.ClientID %>").set_value("");
                        $find("<%= rtbAppDocType.ClientID %>").set_value("");
                        $find("<%= rtbAppAmount.ClientID %>").set_value("");
                        $find("<%= rtbAppOpenAmount.ClientID %>").set_value("");
                        $find("<%= rtbAppAppliedAmount.ClientID %>").set_value("");
                        $find("<%= rgAdhocApply.ClientID %>").get_element().style.display = "none";

                    }
                }

                function imgSearchAdhocInvoice_OnClientClick(sender) {
                    var masterTableView = $find("<%= rgAdhocApply.ClientID %>").get_masterTableView();

                    if ($find("<%= rlbInvoice.ClientID %>").get_items().get_count() != 0) {
                        alert("Please save or cancel changes.")
                        return false;
                    }
                    var itemCount = masterTableView.get_dataItems().length;
                    for (itemIndex = 0; itemIndex < itemCount; itemIndex++) {
                        var rntbAdhocAppAmtCtrl = masterTableView.get_dataItems()[itemIndex].findControl("rntbAdhocAppAmnt");
                        var rntbAdhocwriteoffAmtCtrl = masterTableView.get_dataItems()[itemIndex].findControl("rntbAdhocWriteoffAmnt");
                        if ((rntbAdhocAppAmtCtrl.get_element().style.backgroundColor == "rgb(255, 106, 106)") || (rntbAdhocwriteoffAmtCtrl.get_element().style.backgroundColor == "rgb(255, 106, 106)") || ($find("<%= rtbAppOpenAmount.ClientID %>").get_value() < 0)) {
                            alert("Please save or cancel changes.")
                            return false;
                        }
                    }

                    if ($find("<%= ucGroupForGrid.ClientID%>_rcbGroup").get_value() == 0) {
                        alert("Please select a group.");
                        return false;
                    }
                    else {
                        ucSearchAdhocInvoice();
                        return false;
                    }
                }

                function ucAdhocSearchGroupResult(grp_id, adh_rec_id, document_num, batch_date, payment_type, amount, open_amount, applied_amount) {
                    if (grp_id == $find("<%= ucGroupForGrid.ClientID%>_rcbGroup").get_value()) {
                        $find("<%=rtbAppDocNum.ClientID %>").set_value(document_num);
                        $find("<%=rtbAppDate.ClientID %>").set_value(batch_date);
                        $find("<%=rtbAppDocType.ClientID %>").set_value(payment_type);
                        $find("<%=rtbAppAmount.ClientID %>").set_value(amount);
                        $find("<%=rtbAppOpenAmount.ClientID %>").set_value(open_amount);
                        $find("<%=rtbAppAppliedAmount.ClientID %>").set_value(applied_amount);
                        document.getElementById("<%= hfRecId.ClientID %>").value = adh_rec_id;
                        document.getElementById("<%= hfRecOpenAmt.ClientID %>").value = open_amount;
                        document.getElementById("<%= hfRecAppAmt.ClientID %>").value = applied_amount;
                        document.getElementById("<%= hfPreAppAmt.ClientID %>").value = 0;
                        $find("<%= rgAdhocApply.ClientID %>").get_element().style.display = "";
                        BindAdhocAppInvoice();
                    }
                    else {
                        alert("Receipt Group(" + grp_id + " )" + " is not matching with the Selected Group (" + $find("<%= ucGroupForGrid.ClientID%>_rcbGroup").get_value() + ")");
                        return false;
                    }
                }

                function rtbOpenAmount_OnMouseOver(sender, args) {
                    if (sender.get_value() < 0) {
                        document.getElementById("<%= rtbAppOpenAmount.ClientID %>").style.backgroundColor = "#FF6A6A";  // Red Color                          
                    }
                    else if (appliedcolorflag == "Y") {
                        document.getElementById("<%= rtbAppOpenAmount.ClientID %>").style.backgroundColor = "#80FF80";  // Green Color 
                    }
                    else {
                        document.getElementById("<%= rtbAppOpenAmount.ClientID %>").style.backgroundColor = "#FFFFFF"; // White Color
                    }
                }

                function rtbOpenAmount_OnMouseOut(sender, args) {
                    if (sender.get_value() < 0) {
                        document.getElementById("<%= rtbAppOpenAmount.ClientID %>").style.backgroundColor = "#FF6A6A";  // Red Color                   
                    }
                    else if (appliedcolorflag == "Y") {
                        document.getElementById("<%= rtbAppOpenAmount.ClientID %>").style.backgroundColor = "#80FF80";  // Green Color 
                    }
                    else {
                        document.getElementById("<%= rtbAppOpenAmount.ClientID %>").style.backgroundColor = "#FFFFFF"; // White Color
                    }
                }

                function rtbAppliedAmount_OnMouseOver(sender, args) {
                    if (appliedcolorflag == "Y") {
                        document.getElementById("<%= rtbAppAppliedAmount.ClientID %>").style.backgroundColor = "#80FF80"; // Green Color                       
                    }
                    else {
                        document.getElementById("<%= rtbAppAppliedAmount.ClientID %>").style.backgroundColor = "#FFFFFF"; // White Color                     
                    }
                }

                function rtbAppliedAmount_OnMouseOut(sender, args) {
                    if (appliedcolorflag == "Y") {
                        document.getElementById("<%= rtbAppAppliedAmount.ClientID %>").style.backgroundColor = "#80FF80"; // Green Color
                    }
                    else {
                        document.getElementById("<%= rtbAppAppliedAmount.ClientID %>").style.backgroundColor = "#FFFFFF"; // White Color
                    }
                }

                function BindAdhocAppInvoice() {
                    $find("<%= ralpAdhocInvoiceReceipts.ClientID %>").show("<%= tblAdhocInvoiceApply.ClientID %>");
                    PageMethods.GetAdhocAppReceipts(document.getElementById("<%= hfRecId.ClientID %>").value, $find("<%= ucGroupForGrid.ClientID%>_rcbGroup").get_value(), GetAdhocAppInvoiceSuccess, GetAdhocAppInvoiceFailure);
                }

                function GetAdhocAppInvoiceSuccess(AdhocAppInvDataList) {
                    var rgAdhocApply = $find("<%= rgAdhocApply.ClientID %>").get_masterTableView();
                    if (AdhocAppInvDataList.length > 0) {
                        if (AdhocAppInvDataList[0].ErrMsg == "SUCCESS") {
                            rgAdhocApply.set_dataSource(AdhocAppInvDataList);
                            totAppAmt = 0;
                            $find("<%= rlbInvoice.ClientID %>").get_items().clear(); // clear variables  
                            appliedcolorflag = "N";
                            rgAdhocApply.dataBind();
                            $find("<%= rgAdhocApply.ClientID %>").clearSelectedItems();
                        }
                        else {
                            alert(AdhocAppInvDataList[0].ErrMsg);
                        }
                    }
                    else {
                        BindEmptyAdhocAppInvoice();
                    }
                    rgAdhocApply_OnGridCreated($find("<%= rgAdhocApply.ClientID %>"), '');
                    $find("<%= ralpAdhocInvoiceReceipts.ClientID %>").hide("<%= tblAdhocInvoiceApply.ClientID %>");
                }

                function GetAdhocAppInvoiceFailure(result) {
                    $find("<%= ralpAdhocInvoiceReceipts.ClientID %>").hide("<%= tblAdhocInvoiceApply.ClientID %>");
                    alert(result.get_message());
                }

                function RoundNum(num, length) {
                    var number = Math.round(num * Math.pow(10, length)) / Math.pow(10, length);
                    number = number.toFixed(2);
                    return number;
                }

                function BindRecValues() { // after saving applied invoice to rebind the receipt record  
                    var hfRecId = document.getElementById("<%= hfRecId.ClientID %>").value;
                    if (hfRecId != null) {
                        PageMethods.GetReceipt(hfRecId, GetReceiptSuccess, GetReceiptFailure);
                    }
                }

                function GetReceiptSuccess(result) {
                    if (result["ErrMsg"] == "SUCCESS") {
                        document.getElementById("<%= hfRecId.ClientID %>").value = result["adh_rec_id"];
                        $find("<%=rtbAppDocNum.ClientID %>").set_value(result["document_num"]);
                        $find("<%=rtbAppDate.ClientID %>").set_value(result["batch_date"]);
                        $find("<%=rtbAppDocType.ClientID %>").set_value(result["payment_type"]);
                        $find("<%=rtbAppAmount.ClientID %>").set_value(result["amount"]);
                        $find("<%=rtbAppOpenAmount.ClientID %>").set_value(result["open_amount"]);
                        var applied_amount;
                        if (result["applied_amount"] == "") {
                            applied_amount = "0.00";
                        }
                        else {
                            applied_amount = result["applied_amount"];
                        }
                        $find("<%=rtbAppAppliedAmount.ClientID %>").set_value(applied_amount);
                        document.getElementById("<%= hfRecOpenAmt.ClientID %>").value = result["open_amount"];
                        document.getElementById("<%= hfRecAppAmt.ClientID %>").value = applied_amount;
                    }
                    else {
                        alert(result["ErrMsg"]);
                    }

                }

                function GetReceiptFailure(result) {
                    alert(result.get_message());
                    return false;
                }

                function rntbAdhocAppAmt_OnValueChanged(sender, args) {
                    if (restrictAppvaluechanged == "N") {
                        var rowIndex = sender.get_element().parentNode.parentNode.parentNode.rowIndex - 1;
                        var masterTableView = $find("<%= rgAdhocApply.ClientID %>").get_masterTableView();

                        var hfInvOpenAmt = masterTableView.get_dataItems()[rowIndex].findElement("hfInvOpenAmt").value;  // Invoice Open Amount
                        hfInvOpenAmt = hfInvOpenAmt.replace(/,/g, '');

                        var adh_inv_hdr_id = masterTableView.get_dataItems()[rowIndex].getDataKeyValue("adh_inv_hdr_id");

                        var adh_inv_det_id = masterTableView.get_dataItems()[rowIndex].getDataKeyValue("adh_inv_det_id");

                        var openAmount = masterTableView.getCellByColumnUniqueName(masterTableView.get_dataItems()[rowIndex], "balance_amount").innerHTML;  // Current Invoice Open Amount

                        var hfInvAppAmt = masterTableView.get_dataItems()[rowIndex].findElement("hfInvAppAmt").value; // Invoice Applied Amount
                        hfInvAppAmt = hfInvAppAmt.replace(/,/g, '');

                        var hfwriteoffAmt = masterTableView.get_dataItems()[rowIndex].findElement("hfwriteoffAmt").value; // Invoice Writeoff Amount
                        hfwriteoffAmt = hfwriteoffAmt.replace(/,/g, '');

                        var writeoffAmount = masterTableView.get_dataItems()[rowIndex].findControl("rntbAdhocWriteoffAmnt").get_value();
                        var rntbAdhocwriteoffAmtCtrl = masterTableView.get_dataItems()[rowIndex].findControl("rntbAdhocWriteoffAmnt");

                        if (writeoffAmount == "") {
                            writeoffAmount = 0;
                        }
                        var appliedAmount = sender.get_value();
                        if (appliedAmount == "") {
                            appliedAmount = 0;
                        }
                        var hfWriteoffMemo = masterTableView.get_dataItems()[rowIndex].findElement("hfWriteoffMemo").value;
                        var WriteoffMemo = masterTableView.get_dataItems()[rowIndex].findControl("rtbWriteoffMemo").get_value();
                        var totalAmt = parseFloat(writeoffAmount) + parseFloat(appliedAmount);  // sum of current appliedamt & writeooffamt
                        var totalInvAmt = parseFloat(hfInvOpenAmt) + parseFloat(hfInvAppAmt) + parseFloat(hfwriteoffAmt); // sum of Invoiceamt(total of openamt,appliedamt,writeoffamt)
                        if ((totalInvAmt < totalAmt) || (totalInvAmt < appliedAmount)) {  // check appliedamt greaterthan invoiceamt && totalamt greaterthan invoiceamt
                            if (appliedAmount != 0) {
                                sender.get_styles().EnabledStyle[0] = "background-color: #FF6A6A";  // Red Color
                                sender.get_styles().HoveredStyle[0] = "background-color: #FF6A6A";
                                sender.get_styles().FocusedStyle[0] = "background-color: #FF6A6A";
                                sender.updateCssClass();
                                var alertamnt = parseFloat(hfInvAppAmt) + parseFloat(openAmount);
                                alert("Invoice applied amount should not exceed the invoice balance amount '" + alertamnt + "'");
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
                            if ((hfInvAppAmt != appliedAmount) || (hfwriteoffAmt != writeoffAmount) || (hfWriteoffMemo != WriteoffMemo)) { // check same value is re-entered
                                StoreInvoice(adh_inv_hdr_id + "|" + appliedAmount + "|" + writeoffAmount + "|" + WriteoffMemo, adh_inv_det_id);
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
                                var matchItem = rlbInvoice.findItemByValue(adh_inv_det_id);
                                if (matchItem != null) {
                                    rlbInvoice.trackChanges();
                                    rlbInvoice.get_items().remove(matchItem);
                                    rlbInvoice.commitChanges();
                                }
                            }

                            if (rntbAdhocwriteoffAmtCtrl.get_element().style.backgroundColor == "rgb(255, 106, 106)") {
                                if ((totalInvAmt >= writeoffAmount)) {
                                    rntbAdhocwriteoffAmtCtrl.get_styles().EnabledStyle[0] = "background-color: #80FF80";  // Green Color
                                    rntbAdhocwriteoffAmtCtrl.get_styles().HoveredStyle[0] = "background-color: #80FF80";
                                    rntbAdhocwriteoffAmtCtrl.get_styles().FocusedStyle[0] = "background-color: #80FF80";
                                    rntbAdhocwriteoffAmtCtrl.updateCssClass();
                                }
                            }
                            // set value for Invoice openamt
                            masterTableView.getCellByColumnUniqueName(masterTableView.get_dataItems()[rowIndex], "balance_amount").innerHTML = (RoundNum(parseFloat(hfInvOpenAmt) + parseFloat(hfInvAppAmt) + parseFloat(hfwriteoffAmt) - parseFloat(totalAmt), 2)).toString().replace(/\B(?=(\d{3})+(?!\d))/g, ",");
                            calculateInvoice();
                        }
                    }
                }

                function rntbAdhocAppAmt_OnValueChanging(sender, args) {
                    var appliedAmount = sender.get_textBoxValue();
                    if (appliedAmount < 0) {
                        alert("Negative amount should not be entered.");
                        args.set_cancel(true);
                    }
                    return false;
                }
                function rntbAdhocWriteoffAmt_OnValueChanged(sender, args) {
                    if (restrictWriteoffvaluechanged == "N") {
                        var rowIndex = sender.get_element().parentNode.parentNode.parentNode.rowIndex - 1;
                        var masterTableView = $find("<%= rgAdhocApply.ClientID %>").get_masterTableView();

                        var adh_inv_hdr_id = masterTableView.get_dataItems()[rowIndex].getDataKeyValue("adh_inv_hdr_id");
                        var adh_inv_det_id = masterTableView.get_dataItems()[rowIndex].getDataKeyValue("adh_inv_det_id");

                        var hfInvAppAmt = masterTableView.get_dataItems()[rowIndex].findElement("hfInvAppAmt").value; // Invoice Applied Amount
                        hfInvAppAmt = hfInvAppAmt.replace(/,/g, '');

                        var hfwriteoffAmt = masterTableView.get_dataItems()[rowIndex].findElement("hfwriteoffAmt").value; // Invoice Writeoff Amount
                        hfwriteoffAmt = hfwriteoffAmt.replace(/,/g, '');

                        var hfInvOpenAmt = masterTableView.get_dataItems()[rowIndex].findElement("hfInvOpenAmt").value; // Invoice Open Amount
                        hfInvOpenAmt = hfInvOpenAmt.replace(/,/g, '');

                        var appliedAmount = masterTableView.get_dataItems()[rowIndex].findControl("rntbAdhocAppAmnt").get_value(); // current invoice appliedamt
                        var rntbAppAmtCtrl = masterTableView.get_dataItems()[rowIndex].findControl("rntbAdhocAppAmnt");
                        if (appliedAmount == "") {
                            appliedAmount = 0;
                        }
                        var openAmount = masterTableView.getCellByColumnUniqueName(masterTableView.get_dataItems()[rowIndex], "balance_amount").innerHTML; // current invoice openamt

                        var RecOpenAmount = $find("<%= rtbAppOpenAmount.ClientID %>").get_value();

                        var writeoffAmount = sender.get_value();
                        if (writeoffAmount == "") {
                            writeoffAmount = 0;
                        }
                        var hfWriteoffMemo = masterTableView.get_dataItems()[rowIndex].findElement("hfWriteoffMemo").value;
                        var WriteoffMemo = masterTableView.get_dataItems()[rowIndex].findControl("rtbWriteoffMemo").get_value();
                        var rtbWriteoffMemoCtrl = masterTableView.get_dataItems()[rowIndex].findControl("rtbWriteoffMemo");
                        var totalInvAmt = parseFloat(hfInvOpenAmt) + parseFloat(hfInvAppAmt) + parseFloat(hfwriteoffAmt); // sum of Invoiceamt(total of openamt,appliedamt,writeoffamt)

                        var totalAmount = parseFloat(appliedAmount) + parseFloat(writeoffAmount); // sum of current appliedamt & writeooffamt

                        if ((totalAmount > totalInvAmt) || (writeoffAmount > totalInvAmt)) { // check writeoff greaterthan invoiceamt && totalamt greaterthan invoiceamt
                            if (writeoffAmount != 0) {
                                sender.get_styles().EnabledStyle[0] = "background-color: #FF6A6A";  // Red Color
                                sender.get_styles().HoveredStyle[0] = "background-color: #FF6A6A";
                                sender.get_styles().FocusedStyle[0] = "background-color: #FF6A6A";
                                sender.updateCssClass();
                                var alertamnt = parseFloat(hfwriteoffAmt) + parseFloat(openAmount);
                                alert("Invoice writeoff amount should not exceed the invoice balance amount '" + alertamnt + "'");
                                sender.focus();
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
                            if ((hfInvAppAmt != appliedAmount) || (hfwriteoffAmt != writeoffAmount) || (hfWriteoffMemo != WriteoffMemo)) {  // check same value is re-entered
                                StoreInvoice(adh_inv_hdr_id + "|" + appliedAmount + "|" + writeoffAmount + "|" + WriteoffMemo, adh_inv_det_id);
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
                                var matchItem = rlbInvoice.findItemByValue(adh_inv_det_id);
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
                            masterTableView.getCellByColumnUniqueName(masterTableView.get_dataItems()[rowIndex], "balance_amount").innerHTML = (RoundNum(parseFloat(hfInvOpenAmt) + parseFloat(hfwriteoffAmt) + parseFloat(hfInvAppAmt) - parseFloat(totalAmount), 2)).toString().replace(/\B(?=(\d{3})+(?!\d))/g, ","); // Calculate Invoice OpenAmt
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
                        var masterTableView = $find("<%= rgAdhocApply.ClientID %>").get_masterTableView();

                        var adh_inv_hdr_id = masterTableView.get_dataItems()[rowIndex].getDataKeyValue("adh_inv_hdr_id");
                        var adh_inv_det_id = masterTableView.get_dataItems()[rowIndex].getDataKeyValue("adh_inv_det_id");

                        var hfInvAppAmt = masterTableView.get_dataItems()[rowIndex].findElement("hfInvAppAmt").value; // Invoice Applied Amount
                        hfInvAppAmt = hfInvAppAmt.replace(/,/g, '');

                        var hfwriteoffAmt = masterTableView.get_dataItems()[rowIndex].findElement("hfwriteoffAmt").value; // Invoice Writeoff Amount
                        hfwriteoffAmt = hfwriteoffAmt.replace(/,/g, '');

                        var hfInvOpenAmt = masterTableView.get_dataItems()[rowIndex].findElement("hfInvOpenAmt").value; // Invoice Open Amount
                        hfInvOpenAmt = hfInvOpenAmt.replace(/,/g, '');

                        var appliedAmount = masterTableView.get_dataItems()[rowIndex].findControl("rntbAdhocAppAmnt").get_value(); // current invoice appliedamt
                        var rntbAppAmtCtrl = masterTableView.get_dataItems()[rowIndex].findControl("rntbAdhocAppAmnt");
                        if (appliedAmount == "") {
                            appliedAmount = 0;
                        }
                        var openAmount = masterTableView.getCellByColumnUniqueName(masterTableView.get_dataItems()[rowIndex], "balance_amount").innerHTML; // current invoice openamt

                        var RecOpenAmount = $find("<%= rtbAppOpenAmount.ClientID %>").get_value();

                        var writeoffAmount = masterTableView.get_dataItems()[rowIndex].findControl("rntbAdhocWriteoffAmnt").get_value();
                        var rntbAdhocwriteoffAmtCtrl = masterTableView.get_dataItems()[rowIndex].findControl("rntbAdhocWriteoffAmnt");
                        if (writeoffAmount == "") {
                            writeoffAmount = 0;
                        }
                        var hfWriteoffMemo = masterTableView.get_dataItems()[rowIndex].findElement("hfWriteoffMemo").value;
                        var WriteoffMemo = sender.get_value();
                        if ((hfInvAppAmt != appliedAmount) || (hfwriteoffAmt != writeoffAmount) || (hfWriteoffMemo != WriteoffMemo)) {  // check same value is re-entered
                            StoreInvoice(adh_inv_hdr_id + "|" + appliedAmount + "|" + writeoffAmount + "|" + WriteoffMemo, adh_inv_det_id);
                        }
                        else {
                            var rlbInvoice = $find("<%= rlbInvoice.ClientID %>"); // same value(old) is re-entered remove from listbox                          
                            var matchItem = rlbInvoice.findItemByValue(adh_inv_det_id);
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
                    var masterTableView = $find("<%= rgAdhocApply.ClientID %>").get_masterTableView();                    
                    var writeoffAmount = masterTableView.get_dataItems()[rowIndex].findControl("rntbAdhocWriteoffAmnt").get_value();
                    var rtbWriteoffMemoCtrl = masterTableView.get_dataItems()[rowIndex].findControl("rtbWriteoffMemo");
                    if (writeoffAmount > 0 && writeoffmemo == "") {
                        alert("Please enter Memo");
                        setTimeout(function () {
                            rtbWriteoffMemoCtrl.focus();
                        }, 50);
                        masterTableView.selectItem(rowIndex);
                        return false;
                    }
                }

                function rntbAdhocWriteoffAmt_OnValueChanging(sender, args) {
                    var writeoffAmount = sender.get_textBoxValue();
                    if (writeoffAmount < 0) {
                        alert("Negative amount should not be entered.");
                        args.set_cancel(true);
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
                    var masterTableView = $find("<%= rgAdhocApply.ClientID %>").get_masterTableView();

                    var hfRecOpenAmt = document.getElementById("<%= hfRecOpenAmt.ClientID %>").value; // Receipt Open Amout
                    hfRecOpenAmt = hfRecOpenAmt.replace(/,/g, '');
                    var itemCount = masterTableView.get_dataItems().length;
                    var sumAppAmt = 0;
                    for (itemIndex = 0; itemIndex < itemCount; itemIndex++) {
                        var rntbAppAmtCtrl = masterTableView.get_dataItems()[itemIndex].findControl("rntbAdhocAppAmnt");
                        if (rntbAppAmtCtrl.get_element().style.backgroundColor != "rgb(255, 106, 106)") { // Checking textbox color (Red)
                            var hfInvAppAmt = masterTableView.get_dataItems()[itemIndex].findElement("hfInvAppAmt").value; // Invoice Applied Amount
                            hfInvAppAmt = hfInvAppAmt.replace(/,/g, '');
                            var rntbAppAmt = masterTableView.get_dataItems()[itemIndex].findControl("rntbAdhocAppAmnt").get_value();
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

                    $find("<%= rtbAppOpenAmount.ClientID %>").set_value(calRecOpenAmt);

                    //changing textbox color (Open Amount)
                    if (calRecOpenAmt < 0) {
                        document.getElementById("<%= rtbAppOpenAmount.ClientID %>").style.backgroundColor = "#FF6A6A";  // Red Color                         
                        alert("Receipt applied amount should not exceed the receipt open amount.");
                    }
                    $find("<%= rtbAppAppliedAmount.ClientID %>").set_value((RoundNum(parseFloat(hfRecAppAmt) + parseFloat(sumAppAmt) - parseFloat(hfPreAppAmt), 2)).toString().replace(/\B(?=(\d{3})+(?!\d))/g, ",")); // Receipt Applied Amount Calculation             

                    //changing textbox color (Applied Amount)
                    if (document.getElementById("<%= hfRecAppAmt.ClientID %>").value == sumAppAmt) {
                        document.getElementById("<%= rtbAppAppliedAmount.ClientID %>").style.backgroundColor = "#FFFFFF"; // White Color
                        document.getElementById("<%= rtbAppOpenAmount.ClientID %>").style.backgroundColor = "#FFFFFF"; // White Color
                        appliedcolorflag = "N";
                    }
                    else {
                        if (calRecOpenAmt < 0) {
                            document.getElementById("<%= rtbAppOpenAmount.ClientID %>").style.backgroundColor = "#FF6A6A"; // Red Color
                            document.getElementById("<%= rtbAppAppliedAmount.ClientID %>").style.backgroundColor = "#80FF80"; // Green Color
                            appliedcolorflag = "Y";
                        }
                        else {
                            document.getElementById("<%= rtbAppAppliedAmount.ClientID %>").style.backgroundColor = "#80FF80"; // Green Color
                            document.getElementById("<%= rtbAppOpenAmount.ClientID %>").style.backgroundColor = "#80FF80"; // Green Color
                            appliedcolorflag = "Y";
                        }
                    }
                    if (sumAppAmt == 0) {
                        document.getElementById("<%= rtbAppAppliedAmount.ClientID %>").style.backgroundColor = "#FFFFFF"; // White Color
                        appliedcolorflag = "N";
                    }
                }

                function imgSaveChanges_OnClientClick(sender) {                    
                    var masterTableView = $find("<%= rgAdhocApply.ClientID %>").get_masterTableView();
                    var itemCount = masterTableView.get_dataItems().length;
                    for (itemIndex = 0; itemIndex < itemCount; itemIndex++) {
                        var rntbAdhocAppAmtCtrl = masterTableView.get_dataItems()[itemIndex].findControl("rntbAdhocAppAmnt");
                        var rntbAdhocwriteoffAmtCtrl = masterTableView.get_dataItems()[itemIndex].findControl("rntbAdhocWriteoffAmnt");
                        var rtbWriteoffMemoCtrl = masterTableView.get_dataItems()[itemIndex].findControl("rtbWriteoffMemo");
                        if (rntbAdhocAppAmtCtrl.get_element().style.backgroundColor == "rgb(255, 106, 106)") {
                            alert("Invoice applied amount should not exceed the invoice balance amount.");
                            rntbAdhocAppAmtCtrl.focus();
                            return false;
                        }                        
                        else if (rntbAdhocwriteoffAmtCtrl.get_element().style.backgroundColor == "rgb(255, 106, 106)") {
                            alert("Invoice writeoff amount should not exceed the invoice balance amount.");
                            rntbAdhocwriteoffAmtCtrl.focus(); 
                            return false;
                        }
                        else if (rntbAdhocwriteoffAmtCtrl.get_value() > 0 && rtbWriteoffMemoCtrl.get_value() == "") {
                            alert("Please enter Memo");
                            return false;
                        }
                    }
                    if ($find("<%= rtbAppOpenAmount.ClientID %>").get_value() < 0) {
                        alert("Receipt applied amount should not exceed the receipt open amount.");
                        return false;
                    }
                    if ($find("<%= rlbInvoice.ClientID %>").get_items().get_count() == 0) {
                        alert("No changes to save");
                        return false;
                    }
                    else {
                        FormApplyXML();
                        $find("<%= ralpAdhocInvoiceReceipts.ClientID %>").show("<%= rpvApplyReceipt.ClientID %>");
                        PageMethods.ManageInvoiceXML(document.getElementById("<%=hfRecId.ClientID %>").value, "<app_rec_dtls>" + ApplyAdhocInvoiceXML + "</app_rec_dtls>", ManageAdhocInvoiceXMLSuccess, ManageAdhocInvoiceXMLFailure);
                        return false;
                    }
                }

                function imgCancelChanges_OnClientClick(sender) {
                    var masterTableView = $find("<%= rgAdhocApply.ClientID %>").get_masterTableView();
                    if ($find("<%= rlbInvoice.ClientID %>").get_items().get_count() != 0) {
                        if (confirm("There are unsaved changes. Are you sure you want to continue?") == false) {
                            return false;
                        }
                        else {
                            BindRecValues();
                            BindAdhocAppInvoice();
                            return false;
                        }
                    }
                    var itemCount = masterTableView.get_dataItems().length;
                    for (itemIndex = 0; itemIndex < itemCount; itemIndex++) {
                        var rntbAdhocAppAmtCtrl = masterTableView.get_dataItems()[itemIndex].findControl("rntbAdhocAppAmnt");
                        var rntbAdhocwriteoffAmtCtrl = masterTableView.get_dataItems()[itemIndex].findControl("rntbAdhocWriteoffAmnt");
                        if ((rntbAdhocAppAmtCtrl.get_element().style.backgroundColor == "rgb(255, 106, 106)") || (rntbAdhocwriteoffAmtCtrl.get_element().style.backgroundColor == "rgb(255, 106, 106)") || ($find("<%= rtbAppOpenAmount.ClientID %>").get_value() < 0)) {
                            if (confirm("There are unsaved changes. Are you sure you want to continue?") == false) {
                                return false;
                            }
                        }
                        BindRecValues();
                        BindAdhocAppInvoice();
                        return false;
                    }
                }


                function ibRefreshReceiptsHdr_OnClientClick(sender) {
                    var masterTableView = $find("<%= rgAdhocApply.ClientID %>").get_masterTableView();
                    if ($find("<%= rlbInvoice.ClientID %>").get_items().get_count() != 0) {
                        alert("Please save or cancel changes.")
                        return false;
                    }
                    var itemCount = masterTableView.get_dataItems().length;
                    for (itemIndex = 0; itemIndex < itemCount; itemIndex++) {
                        var rntbAdhocAppAmtCtrl = masterTableView.get_dataItems()[itemIndex].findControl("rntbAdhocAppAmnt");
                        var rntbAdhocwriteoffAmtCtrl = masterTableView.get_dataItems()[itemIndex].findControl("rntbAdhocWriteoffAmnt");
                        if ((rntbAdhocAppAmtCtrl.get_element().style.backgroundColor == "rgb(255, 106, 106)") || (rntbAdhocwriteoffAmtCtrl.get_element().style.backgroundColor == "rgb(255, 106, 106)") || ($find("<%= rtbAppOpenAmount.ClientID %>").get_value() < 0)) {
                            alert("Please save or cancel changes")
                            return false;
                        }
                        else {

                            BindRecValues();
                            BindAdhocAppInvoice();
                            return false;
                        }

                    }
                    return false;
                }

                function ManageAdhocInvoiceXMLSuccess(result) {
                    $find("<%= ralpAdhocInvoiceReceipts.ClientID %>").hide("<%= rpvApplyReceipt.ClientID %>");
                    if (result.split("|")[0] == "ERROR") {
                        alert(result.split("|")[1]);
                    }
                    else {
                        BindRecValues();
                        BindAdhocAppInvoice();
                    }
                }


                function ManageAdhocInvoiceXMLFailure() {
                    $find("<%= ralpAdhocInvoiceReceipts.ClientID %>").hide("<%= rpvApplyReceipt.ClientID %>");
                    $find("<%= rlbInvoice.ClientID %>").get_items().clear();
                    alert(result.get_message());
                }


                function FormApplyXML() {
                    ApplyAdhocInvoiceXML = "";
                    var rlbInvoice = $find("<%= rlbInvoice.ClientID %>");
                    var listBoxItemCount = rlbInvoice.get_items().get_count();
                    for (listItemIndex = 0; listItemIndex < listBoxItemCount; listItemIndex++) {
                        var item = rlbInvoice.getItem(listItemIndex);
                        ApplyInvoice_FormXML(item.get_text().split("|")[0], item.get_value(), item.get_text().split("|")[1], item.get_text().split("|")[2], item.get_text().split("|")[3]);
                    }
                }

                function ApplyInvoice_FormXML(inv_hdr_id, inv_det_id, applied_amt, writeoff_amt, writeoff_memo) {
                    ApplyAdhocInvoiceXML = ApplyAdhocInvoiceXML + "<app_dtl><adh_inv_hdr_id>" + inv_hdr_id + "</adh_inv_hdr_id>";
                    ApplyAdhocInvoiceXML = ApplyAdhocInvoiceXML + "<adh_inv_det_id>" + inv_det_id + "</adh_inv_det_id>";
                    ApplyAdhocInvoiceXML = ApplyAdhocInvoiceXML + "<app_amt>" + applied_amt + "</app_amt>";
                    ApplyAdhocInvoiceXML = ApplyAdhocInvoiceXML + "<wo_amt>" + writeoff_amt + "</wo_amt>";
                    ApplyAdhocInvoiceXML = ApplyAdhocInvoiceXML + "<wo_memo>" + writeoff_memo + "</wo_memo></app_dtl>";
                }

                function BindEmptyAdhocAppInvoice() {
                    var rgAdhocApply = $find("<%= rgAdhocApply.ClientID %>").get_masterTableView();
                    rgAdhocApply.clearSelectedItems();
                    rgAdhocApply.set_virtualItemCount(0);
                    rgAdhocApply.set_dataSource(new Array());
                    rgAdhocApply.dataBind();
                    rgAdhocApply_OnGridCreated($find("<%= rgAdhocApply.ClientID %>"), '');
                }

                // Apply Receipt - End

                // Query Receipt - Start

                function rcbQuryRecGroup_OnDropDownClosed(sender, args) {
                    if (sender.get_value() == "") {
                        sender.clearSelection();
                        sender.clearItems();
                        $find("<%= rtbGrpName.ClientID %>").set_value("");
                    }
                }

                function rcbQuryRecGroup_SelectedIndexChanged(sender, args) {
                    if (sender.get_value() != "") {
                        $find("<%= rtbGrpName.ClientID %>").set_value(sender.get_selectedItem().get_attributes().getAttribute("name"));
                    }
                }

                function rbGetRec_OnClientClicking(sender, args) {
                    if ($find("<%=ucQuryRecGroupForGrid.ClientID%>_rcbGroup").get_value() == "" && $find("<%= rdpBatDate.ClientID %>").get_selectedDate() == null) {
                        BindEmptyrgAdhInvQueryReceipt();
                        alert("Please select a Group/Batch Date");
                        return false;
                    }
                    BindrgAdhInvQueryReceipt();
                    return false;
                }

                function rgAdhInvQueryReceipt_OnGridCreated(sender, args) {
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
                    var scrollArea = $find("<%= rgAdhInvQueryReceipt.ClientID %>").GridDataDiv;
                    var provdecidedHt = browserWinHeight * 0.25;

                    if (scrollArea != null) {
                        var dataHeight = $find("<%= rgAdhInvQueryReceipt.ClientID %>").get_masterTableView().get_element().clientHeight;
                        if (provdecidedHt > dataHeight) {
                            scrollArea.style.height = dataHeight + "px";
                            $find("<%= rgAdhInvQueryReceipt.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                            $find("<%= rgAdhInvQueryReceipt.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }

                        else {
                            scrollArea.style.height = provdecidedHt + "px";
                            $find("<%= rgAdhInvQueryReceipt.ClientID %>").GridHeaderDiv.style.marginRight = "17px";
                            $find("<%= rgAdhInvQueryReceipt.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }
                    }
                }

                function rgAdhInvQueryReceipt_OnCommand(sender, args) {
                    args.set_cancel(true);
                    if ($find("<%=ucQuryRecGroupForGrid.ClientID%>_rcbGroup").get_value() == "" && $find("<%= rdpBatDate.ClientID %>").get_selectedDate() == null) {
                        alert("Please select a group");
                        return false;
                    }
                    if (args.get_commandName() == "Sort" || args.get_commandName() == "Page" || args.get_commandName() == "PageSize") {
                        BindrgAdhInvQueryReceipt();
                    }
                    return false;
                }

                function BindrgAdhInvQueryReceipt() {
                    $find("<%= ralpAdhocInvoiceReceipts.ClientID%>").show("<%= tblAdhocInvReceipts.ClientID%>");
                    var rgAdhInvQueryReceipt = $find("<%= rgAdhInvQueryReceipt.ClientID%>").get_masterTableView();
                    var BatDate = $find("<%= rdpBatDate.ClientID %>").get_selectedDate();
                    if (BatDate == null)
                        BatDate = "";
                    else
                        BatDate = BatDate.format("dd-MMM-yyyy").toString();

                    var grpid = $find("<%=ucQuryRecGroupForGrid.ClientID%>_rcbGroup").get_value();
                    document.getElementById("<%= hfComboGrpId.ClientID %>").value = grpid;

                    PageMethods.GetQueryreceipts(document.getElementById("<%= hfComboGrpId.ClientID %>").value, BatDate, rgAdhInvQueryReceipt.get_currentPageIndex(),
                        rgAdhInvQueryReceipt.get_pageSize(), rgAdhInvQueryReceipt.get_sortExpressions().toString(), rgAdhInvQueryReceipt.get_filterExpressions().toList(),
                        GetAdhQueryreceiptsSuccess, GetAdhQueryreceiptsFailure);
                }

                function GetAdhQueryreceiptsSuccess(QueryRecList) {
                    var rgAdhInvQueryReceipt = $find("<%= rgAdhInvQueryReceipt.ClientID%>").get_masterTableView();
                    if (QueryRecList.length > 0) {
                        if (QueryRecList[0].errMsg == "SUCCESS") {
                            rgAdhInvQueryReceipt.set_virtualItemCount(QueryRecList[0].rows_count);
                            rgAdhInvQueryReceipt.clearSelectedItems();
                            rgAdhInvQueryReceipt.set_dataSource(QueryRecList);
                            rgAdhInvQueryReceipt.dataBind();
                            rgAdhInvQueryReceipt_OnGridCreated($find("<%= rgAdhInvQueryReceipt.ClientID%>"), '');
                            if (rgAdhInvQueryReceipt.get_selectedItems().length == 0)
                                rgAdhInvQueryReceipt.selectItem(rgAdhInvQueryReceipt.get_dataItems()[0].get_element());
                        }

                        else {
                            alert(QueryRecList[0].errMsg);
                        }
                    }
                    else {
                        BindEmptyrgAdhInvQueryReceipt();
                    }
                    $find("<%= ralpAdhocInvoiceReceipts.ClientID%>").hide("<%= tblAdhocInvReceipts.ClientID%>");
                    return false;
                }

                function GetAdhQueryreceiptsFailure(QueryRecList) {
                    $find("<%= ralpAdhocInvoiceReceipts.ClientID%>").hide("<%= tblAdhocInvoiceReceipts.ClientID%>");
                    alert(QueryRecList.get_message());
                    return false;
                }

                function rgAdhInvQueryReceipt_OnRowSelected(sender, args) {
                    document.getElementById("<%=hfQueryReceiptHdrId.ClientID %>").value = sender.get_masterTableView().get_dataItems()[args.get_itemIndexHierarchical()].getDataKeyValue("adh_rec_id");
                    BindAdhQueryApplied();
                }

                // For F8 option
                function rgAdhInvReceiptQuery_OnkeyDown(sender, event) {
                    if (event.keyCode == 119) {
                        event.preventDefault();

                        if (document.activeElement.className == "riTextBox riFocused riHover")
                            document.activeElement.control.get_element().blur();
                        if (document.activeElement.className == "rgFilterBox")
                            document.activeElement.blur();

                        setTimeout(function () {
                            if ($find("<%= rgAdhInvQueryReceipt.ClientID %>").get_masterTableView().get_filterExpressions().toString() == "") {
                                alert("Please enter some filter criteria");
                                return false;
                            }
                            else {
                                BindrgAdhInvQueryReceipt();
                                return false;
                            }
                        }, 50);
                    }
                    return false;
                }

                function lnkGetInvoiceReceipts_OnClientClicking(sender, args) {
                    BindrgAdhInvQueryReceipt();
                    return false;
                }

                function lnkQueryReciptClearFilter_OnClientClick(sender, args) {
                    ClearFilterQueryReceipt();
                    return false;
                }

                function ClearFilterQueryReceipt(sender, args) {
                    var rgAdhInvQueryReceipt = $find("<%= rgAdhInvQueryReceipt.ClientID %>");
                    var filterRow = $telerik.$(rgAdhInvQueryReceipt.get_element()).find(".rgFilterRow");
                    $telerik.findElement(filterRow[0], "grp_num").value = "";
                    $telerik.findElement(filterRow[0], "name").value = "";
                    $telerik.findElement(filterRow[0], "document_num").value = "";
                    $telerik.findElement(filterRow[0], "rdpBatchDate").value = "";
                    $telerik.findControl(filterRow[0], "rdpBatchDate").clear();
                    $telerik.findElement(filterRow[0], "amount").value = "";
                    $telerik.findElement(filterRow[0], "open_amount").value = "";
                    $telerik.findElement(filterRow[0], "applied_amount").value = "";
                    $telerik.findElement(filterRow[0], "company_name").value = "";
                    var rcbDocumentType = $telerik.findControl(filterRow[0], "rcbDocumentType");
                    if (rcbDocumentType.get_value() != "All")
                        rcbDocumentType.findItemByText("All").select();
                    rgAdhInvQueryReceipt.get_masterTableView().get_filterExpressions().clear();
                    BindrgAdhInvQueryReceipt();
                    return false;
                }

                function lnkQueryReciptShowHideFilter_OnClientClick(sender, args) {
                    if ($find("<%=ucQuryRecGroupForGrid.ClientID%>_rcbGroup").get_value() == "" && $find("<%= rdpBatDate.ClientID %>").get_selectedDate() == null) {
                        alert("Please select a group");
                        return false;
                    }
                    if (sender.innerHTML == "Show Filter") {
                        $find("<%= rgAdhInvQueryReceipt.ClientID %>").get_masterTableView().showFilterItem();
                        sender.innerHTML = "Hide Filter";
                        $telerik.findElement($find("<%= rgAdhInvQueryReceipt.ClientID %>").get_element(), "lnkQueryReciptClearFilter").style.display = "";
                        rgAdhInvQueryReceipt_OnGridCreated($find("<%= rgAdhInvQueryReceipt.ClientID %>"), '');
                    }
                    else {
                        $find("<%= rgAdhInvQueryReceipt.ClientID %>").get_masterTableView().hideFilterItem();
                        sender.innerHTML = "Show Filter";
                        $telerik.findElement($find("<%= rgAdhInvQueryReceipt.ClientID %>").get_element(), "lnkQueryReciptClearFilter").style.display = "none";
                        ClearFilterQueryReceipt();
                    }
                    return false;
                }

                function imgQueryReceiptRefresh_OnClientClick(sender) {
                    if ($find("<%=ucQuryRecGroupForGrid.ClientID%>_rcbGroup").get_value() == "" && $find("<%= rdpBatDate.ClientID %>").get_selectedDate() == null) {
                        alert("Please select a group");
                        return false;
                    }
                    BindrgAdhInvQueryReceipt();
                    return false;
                }

                function BindEmptyrgAdhInvQueryReceipt() {
                    var rgAdhInvQueryReceipt = $find("<%= rgAdhInvQueryReceipt.ClientID %>").get_masterTableView();
                    rgAdhInvQueryReceipt.clearSelectedItems();
                    rgAdhInvQueryReceipt.set_virtualItemCount(0);
                    rgAdhInvQueryReceipt.set_dataSource(new Array());
                    rgAdhInvQueryReceipt.dataBind();
                    BindEmptyQueryApplied();
                    rgAdhInvQueryReceipt_OnGridCreated($find("<%= rgAdhInvQueryReceipt.ClientID %>"), '');
                }

                function rgAdhAppiedInvQuery_OnGridCreated(sender, args) {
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
                    var scrollArea = $find("<%= rgAdhAppiedInvQuery.ClientID %>").GridDataDiv;
                    var provdecidedHt = browserWinHeight * 0.3;

                    if (scrollArea != null) {
                        var dataHeight = $find("<%= rgAdhAppiedInvQuery.ClientID %>").get_masterTableView().get_element().clientHeight;
                        if (provdecidedHt > dataHeight) {
                            scrollArea.style.height = dataHeight + "px";
                            $find("<%= rgAdhAppiedInvQuery.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                            $find("<%= rgAdhAppiedInvQuery.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }

                        else {
                            scrollArea.style.height = provdecidedHt + "px";
                            $find("<%= rgAdhAppiedInvQuery.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                            $find("<%= rgAdhAppiedInvQuery.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }
                    }
                }

                function rgAdhAppiedInvQuery_OnCommand(sender, args) {
                    args.set_cancel(true);
                    if ($find("<%=ucQuryRecGroupForGrid.ClientID%>_rcbGroup").get_value() == "" && $find("<%= rdpBatDate.ClientID %>").get_selectedDate() == null) {
                        alert("Please select a group");
                        return false;
                    }
                    if (args.get_commandName() == "Sort" || args.get_commandName() == "Page" || args.get_commandName() == "PageSize") {
                        BindAdhQueryApplied();
                    }
                    return false;
                }
                function rgAdhAppiedInvQuery_OnRowDataBound(sender, args){
                    if (args.get_item().findElement("imgInvoiceAttach") != null) {
                        args.get_item().findElement("imgInvoiceAttach").setAttribute("adh_inv_hdr_id", args.get_dataItem()["adh_inv_hdr_id"]);
                    }
                }              

                // For F8 option
                function rgAdhAppiedInvQuery_OnkeyDown(sender, event) {
                    if (event.keyCode == 119) {
                        event.preventDefault();

                        if (document.activeElement.className == "riTextBox riFocused riHover")
                            document.activeElement.control.get_element().blur();
                        if (document.activeElement.className == "rgFilterBox")
                            document.activeElement.blur();

                        setTimeout(function () {
                            if ($find("<%= rgAdhAppiedInvQuery.ClientID %>").get_masterTableView().get_filterExpressions().toString() == "") {
                                alert("Please enter some filter criteria");
                                return false;
                            }
                            else {
                                BindAdhQueryApplied();
                            }

                        }, 50);
                    }
                    return false;
                }

                function BindAdhQueryApplied() {
                    $find("<%= ralpAdhocInvoiceReceipts.ClientID%>").show("<%= tblAdhocInvReceipts.ClientID%>");
                    if (document.getElementById("hfQueryReceiptHdrId").value != null) {
                        var rgAdhAppiedInvQuery = $find("<%= rgAdhAppiedInvQuery.ClientID%>").get_masterTableView();
                        PageMethods.GetQueryApplied(document.getElementById("hfQueryReceiptHdrId").value, rgAdhAppiedInvQuery.get_currentPageIndex(), rgAdhAppiedInvQuery.get_pageSize(), rgAdhAppiedInvQuery.get_sortExpressions().toString(), rgAdhAppiedInvQuery.get_filterExpressions().toList(), GetQueryAppliedSuccess, GetQueryAppliedFailure);
                    }
                    return false;
                }

                function GetQueryAppliedSuccess(QueryAppList) {
                    var rgAdhAppiedInvQuery = $find("<%= rgAdhAppiedInvQuery.ClientID%>").get_masterTableView();
                    if (QueryAppList.length > 0) {
                        if (QueryAppList[0].errMsg == "SUCCESS") {
                            rgAdhAppiedInvQuery.set_virtualItemCount(QueryAppList[0].rows_count);
                            rgAdhAppiedInvQuery.set_dataSource(QueryAppList);
                            rgAdhAppiedInvQuery.clearSelectedItems();
                            rgAdhAppiedInvQuery.dataBind();
                            if (rgAdhAppiedInvQuery.get_selectedItems().length == 0)
                                rgAdhAppiedInvQuery.selectItem(rgAdhAppiedInvQuery.get_dataItems()[0].get_element());
                        }

                        else {
                            alert(QueryAppList[0].errMsg);
                        }
                    }
                    else {
                        BindEmptyQueryApplied();
                    }
                    rgAdhAppiedInvQuery_OnGridCreated($find("<%= rgAdhAppiedInvQuery.ClientID%>"), '');
                    $find("<%= ralpAdhocInvoiceReceipts.ClientID%>").hide("<%= tblAdhocInvReceipts.ClientID%>");
                }

                function GetQueryAppliedFailure(QueryAppList) {
                    $find("<%= ralpAdhocInvoiceReceipts.ClientID%>").hide("<%= tblAdhocInvReceipts.ClientID%>");
                    alert(QueryAppList.get_message());
                }

                function lnkGetAdhAppliedInvoices_OnClientClicking(sender, args) {
                    BindAdhQueryApplied();
                    return false;
                }

                function lnkAdhAppClearFilter_OnClientClick() {
                    ClearFilterQueryApplied();
                    return false;
                }

                function ClearFilterQueryApplied(sender, args) {
                    var rgAdhAppiedInvQuery = $find("<%= rgAdhAppiedInvQuery.ClientID %>");
                    var filterRow = $telerik.$(rgAdhAppiedInvQuery.get_element()).find(".rgFilterRow");
                    rgAdhAppiedInvQuery.get_masterTableView().get_filterExpressions().clear();
                    $telerik.findElement(filterRow[0], "adh_inv_hdr_id").value = "";
                    $telerik.findElement(filterRow[0], "description").value = "";
                    $telerik.findElement(filterRow[0], "rdpAppliedDate").value = "";
                    $telerik.findControl(filterRow[0], "rdpAppliedDate").clear();
                    $telerik.findElement(filterRow[0], "amount").value = "";
                    $telerik.findElement(filterRow[0], "applied_amount").value = "";
                    $telerik.findElement(filterRow[0], "open_amount").value = "";
                    $telerik.findElement(filterRow[0], "writeoff_amount").value = "";
                    $telerik.findElement(filterRow[0], "company_name").value = "";
                    $telerik.findElement(filterRow[0], "writeoff_memo").value = "";
                    BindAdhQueryApplied();
                    return false;
                }

                function lnkAdhAppShowHideFilter_OnClientClick(sender) {
                    if ($find("<%= rgAdhInvQueryReceipt.ClientID %>").get_masterTableView().get_selectedItems().length != 0) {
                        if (sender.innerHTML == "Show Filter") {
                            $find("<%= rgAdhAppiedInvQuery.ClientID %>").get_masterTableView().showFilterItem();
                            sender.innerHTML = "Hide Filter";
                            $telerik.findElement($find("<%= rgAdhAppiedInvQuery.ClientID %>").get_element(), "lnkAdhAppClearFilter").style.display = "";
                            rgAdhAppiedInvQuery_OnGridCreated($find("<%= rgAdhAppiedInvQuery.ClientID %>"), '');
                        }
                        else {
                            $find("<%= rgAdhAppiedInvQuery.ClientID %>").get_masterTableView().hideFilterItem();
                            sender.innerHTML = "Show Filter";
                            $telerik.findElement($find("<%= rgAdhAppiedInvQuery.ClientID %>").get_element(), "lnkAdhAppClearFilter").style.display = "none";
                            ClearFilterQueryApplied();
                        }
                    }
                    return false;
                }

                function imgAdhAppRefresh_OnClientClick(sender) {
                    if ($find("<%= rgAdhInvQueryReceipt.ClientID %>").get_masterTableView().get_selectedItems().length != 0) {
                        BindAdhQueryApplied();
                    }
                    else {
                        BindEmptyQueryApplied();
                    }
                    return false;
                }

                function BindEmptyQueryApplied() {
                    var rgAdhAppiedInvQuery = $find("<%= rgAdhAppiedInvQuery.ClientID %>").get_masterTableView();
                    rgAdhAppiedInvQuery.clearSelectedItems();
                    rgAdhAppiedInvQuery.set_virtualItemCount(0);
                    rgAdhAppiedInvQuery.set_dataSource(new Array());
                    rgAdhAppiedInvQuery.dataBind();
                    rgAdhAppiedInvQuery_OnGridCreated($find("<%= rgAdhAppiedInvQuery.ClientID %>"), '');
                }

                function imgGenInvoiceAttach_OnClientClick(sender, args) { 
                    var adh_inv_hdr_id = sender.getAttribute("adh_inv_hdr_id")
                    var rgAttachment = $find("<%= ucClientAttachments.ClientID %>_rwAttachment_C_rgAttachment");
                    var rgAdhAppiedInvQuery = $find("rgAdhAppiedInvQuery").get_masterTableView();
                    var rowindex = sender.parentNode.parentNode.rowIndex;
                    if (rgAdhAppiedInvQuery.get_dataItems().length > 0) {
                        if (rgAdhAppiedInvQuery.get_selectedItems()[0].get_itemIndex() != rowindex - 1) {
                            rgAdhAppiedInvQuery.clearSelectedItems();
                            rgAdhAppiedInvQuery.selectItem(rowindex - 1);
                        }
                    }
                    document.getElementById("<%= ucClientAttachments.ClientID %>" + "_hfCurrentContextAttchmtId").value = "ADH_INV_HDR_ID";
                    document.getElementById("<%= ucClientAttachments.ClientID %>" + "_hfPmAdhocInvHdrId").value = adh_inv_hdr_id;
                    document.getElementById("<%= ucClientAttachments.ClientID %>" + "_hfShowHierarchy").value = "N";
                    $telerik.findElement(rgAttachment.get_element(), "AddNewRecordButton").style.display = "none";
                    $telerik.findElement(rgAttachment.get_element(), "InitInsertButton").style.display = "none";
                    document.getElementById("<%= ucClientAttachments.ClientID %>_rwAttachment_C_hfShowAccumulator").value = "SHOW_ACCUM";
                    document.getElementById("<%= ucClientAttachments.ClientID %>" + "_rwAttachment_C_hfAttWndTitle").value = "Attachments for Adhoc Invoice Number - " + adh_inv_hdr_id;
                    $find("<%= ucClientAttachments.ClientID %>_rwAttachment").show();
                    GetBindAttachments();
                    return false;
                }
                // Query Receipt - End

                // Query Invoice - Start      

                function rcbAdhGroup_OnDropDownClosed(sender, args) {
                    if (sender.get_value() == "") {
                        sender.clearSelection();
                        sender.clearItems();
                        $find("<%= rtbActGrpName.ClientID %>").set_value("");
                    }
                }

                function rcbAdhGroup_SelectedIndexChanged(sender, args) {
                    if (sender.get_value() != "") {
                        $find("<%= rtbActGrpName.ClientID %>").set_value(sender.get_selectedItem().get_attributes().getAttribute("name"));
                    }
                }

                function rbGetInv_OnClientClicking(sender, args) {
                    if ($find("<%=ucAdhGroupForGrid.ClientID%>_rcbGroup").get_value() == "" && $find("<%= rdpInvoiceDate.ClientID %>").get_selectedDate() == null) {
                        BindEmptyrgAdhQueryInvAppliedHdr();
                        alert("Please select a Group/Invoice Date");
                        return false;
                    }
                    BindrgAdhQueryInvAppliedHdr();
                    return false;
                }

                function rgAdhQuryInvAppliedHdr_OnGridCreated(sender, args) {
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
                    var scrollArea = $find("<%= rgAdhQuryInvAppliedHdr.ClientID %>").GridDataDiv;
                    var provdecidedHt = browserWinHeight * 0.18;

                    if (scrollArea != null) {
                        var dataHeight = $find("<%= rgAdhQuryInvAppliedHdr.ClientID %>").get_masterTableView().get_element().clientHeight;
                        if (provdecidedHt > dataHeight) {
                            scrollArea.style.height = dataHeight + 17 + "px";
                            $find("<%= rgAdhQuryInvAppliedHdr.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                            $find("<%= rgAdhQuryInvAppliedHdr.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }

                        else {
                            scrollArea.style.height = provdecidedHt + "px";
                            $find("<%= rgAdhQuryInvAppliedHdr.ClientID %>").GridHeaderDiv.style.marginRight = "17px";
                            $find("<%= rgAdhQuryInvAppliedHdr.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }
                    }
                }

                function rgAdhQuryInvAppliedHdr_OnCommand(sender, args) {
                    args.set_cancel(true);
                    if ($find("<%=ucAdhGroupForGrid.ClientID%>_rcbGroup").get_value() == "" && $find("<%= rdpInvoiceDate.ClientID %>").get_selectedDate() == null) {
                        alert("Please select a Group/Invoice Date");
                        return false;
                    }
                    if (args.get_commandName() == "Sort" || args.get_commandName() == "PageSize" || args.get_commandName() == "Page") {
                        BindrgAdhQueryInvAppliedHdr();
                    }
                    return false;
                }

                function rgAdhQuryInvAppliedHdr_OnRowSelected(sender, args) {
                    document.getElementById("<%=hfQueryInvoiceHdrId.ClientID %>").value = sender.get_masterTableView().get_dataItems()[args.get_itemIndexHierarchical()].getDataKeyValue("adh_inv_hdr_id");
                    BindrgAdhQueryInvApplied();
                }

                function BindrgAdhQueryInvAppliedHdr() {
                    $find("<%= ralpAdhocInvoiceReceipts.ClientID%>").show("<%= tblAdhocInvReceipts.ClientID%>");
                    var rgAdhQuryInvAppliedHdr = $find("<%= rgAdhQuryInvAppliedHdr.ClientID %>").get_masterTableView();
                    if ($telerik.findElement($find("<%= rgAdhQuryInvAppliedHdr.ClientID %>").get_element(), "cbQuryInvShowAll").checked == true) {
                        var flag = "Y";
                    }
                    else {
                        var flag = "N";
                    }

                    var InvDate = $find("<%= rdpInvoiceDate.ClientID %>").get_selectedDate();
                    if (InvDate == null)
                        InvDate = "";
                    else
                        InvDate = InvDate.format("dd-MMM-yyyy").toString();

                    var grpid = $find("<%=ucAdhGroupForGrid.ClientID%>_rcbGroup").get_value();
                    document.getElementById("<%= hfComboGrpId.ClientID %>").value = grpid;

                    PageMethods.GetAdhQueryInvoiceAppliedHdr(document.getElementById("<%= hfComboGrpId.ClientID %>").value, InvDate, flag, rgAdhQuryInvAppliedHdr.get_currentPageIndex(),
                        rgAdhQuryInvAppliedHdr.get_pageSize(), rgAdhQuryInvAppliedHdr.get_sortExpressions().toString(), rgAdhQuryInvAppliedHdr.get_filterExpressions().toList(),
                        GetAdhQueryInvAppldHdrSuccess, GetAdhQueryInvAppldHdrFailure);
                }

                function GetAdhQueryInvAppldHdrSuccess(Result) {
                    var rgAdhQuryInvAppliedHdr = $find("<%= rgAdhQuryInvAppliedHdr.ClientID %>").get_masterTableView();
                    if (Result.length > 0) {
                        if (Result[0].ErrMsg == "SUCCESS") {
                            rgAdhQuryInvAppliedHdr.set_virtualItemCount(Result[0].RowCount);
                            rgAdhQuryInvAppliedHdr.clearSelectedItems();
                            rgAdhQuryInvAppliedHdr.set_dataSource(Result);
                            rgAdhQuryInvAppliedHdr.dataBind();
                            $find("<%= ralpAdhocInvoiceReceipts.ClientID%>").hide("<%= tblAdhocInvReceipts.ClientID%>");
                            rgAdhQuryInvAppliedHdr_OnGridCreated($find("<%= rgAdhQuryInvAppliedHdr.ClientID %>"), '');
                            if (rgAdhQuryInvAppliedHdr.get_selectedItems().length == 0)
                                rgAdhQuryInvAppliedHdr.selectItem(rgAdhQuryInvAppliedHdr.get_dataItems()[0].get_element());
                        }
                        else {
                            $find("<%= ralpAdhocInvoiceReceipts.ClientID%>").hide("<%= tblAdhocInvReceipts.ClientID%>");
                            alert(Result[0].ErrMsg);
                            return false;
                        }
                    }
                    else {
                        BindEmptyrgAdhQueryInvAppliedHdr();
                    }
                    $find("<%= ralpAdhocInvoiceReceipts.ClientID%>").hide("<%= tblAdhocInvReceipts.ClientID%>");

                    return false;
                }

                function GetAdhQueryInvAppldHdrFailure(Result) {
                    $find("<%= ralpAdhocInvoiceReceipts.ClientID%>").hide("<%= tblAdhocInvReceipts.ClientID%>");
                    alert(Result.get_message());
                    return false;
                }

                function BindEmptyrgAdhQueryInvAppliedHdr() {
                    var masterTableView = $find("<%= rgAdhQuryInvAppliedHdr.ClientID%>").get_masterTableView();
                    masterTableView.clearSelectedItems();
                    masterTableView.set_virtualItemCount(0);
                    masterTableView.set_dataSource(new Array());
                    masterTableView.dataBind();
                    BindEmptyrgQueryInvApplied();
                    rgAdhQuryInvAppliedHdr_OnGridCreated($find("<%= rgAdhQuryInvAppliedHdr.ClientID%>"), '');
                }               

                function lnkGetQuryInvHdrRecord_OnClientClick(sender) {
                    BindrgAdhQueryInvAppliedHdr();
                    return false;
                }


                function rgAdhQuryInvAppliedHdr_OnkeyDown(sender, event) {
                    if (event.keyCode == 119) {
                        event.preventDefault();

                        if (document.activeElement.className == "riTextBox riFocused riHover")
                            document.activeElement.control.get_element().blur();
                        if (document.activeElement.className == "rgFilterBox")
                            document.activeElement.blur();

                        setTimeout(function () {
                            if ($find("<%= rgAdhQuryInvAppliedHdr.ClientID %>").get_masterTableView().get_filterExpressions().toString() == "") {
                                alert("Please enter some filter criteria");
                                return false;
                            }
                            else {
                                BindrgAdhQueryInvAppliedHdr();
                                return false;
                            }
                        }, 50);
                    }
                    return false;
                }

                function lnkQryInvHdrShowHideFilter_OnClientClick(sender) {
                    if ($find("<%=ucAdhGroupForGrid.ClientID%>_rcbGroup").get_value() == "" && $find("<%= rdpInvoiceDate.ClientID %>").get_selectedDate() == null) {
                        alert("Please select a Group/Invoice Date");
                        return false;
                    }
                    if (sender.innerHTML == "Show Filter") {
                        $find("<%= rgAdhQuryInvAppliedHdr.ClientID %>").get_masterTableView().showFilterItem();
                        sender.innerHTML = "Hide Filter";
                        $telerik.findElement($find("<%= rgAdhQuryInvAppliedHdr.ClientID %>").get_element(), "lnkQryInvHdrClearFilter").style.display = "";
                    }
                    else {
                        $find("<%= rgAdhQuryInvAppliedHdr.ClientID %>").get_masterTableView().hideFilterItem();
                        sender.innerHTML = "Show Filter";
                        $telerik.findElement($find("<%= rgAdhQuryInvAppliedHdr.ClientID %>").get_element(), "lnkQryInvHdrClearFilter").style.display = "none";
                        lnkQryInvHdrClearFilter();
                    }
                    rgAdhQuryInvAppliedHdr_OnGridCreated($find("<%= rgAdhQuryInvAppliedHdr.ClientID %>"), '');
                    return false;
                }

                function lnkQryInvHdrClearFilter_OnClientClick(sender, args) {
                    lnkQryInvHdrClearFilter();
                    return false;
                }

                function lnkQryInvHdrClearFilter() {
                    var rgAdhQuryInvAppliedHdr = $find("<%= rgAdhQuryInvAppliedHdr.ClientID %>");
                    var filterRow = $telerik.$(rgAdhQuryInvAppliedHdr.get_element()).find(".rgFilterRow");
                    $telerik.findElement(filterRow[0], "grp_num").value = "";
                    $telerik.findElement(filterRow[0], "name").value = "";
                    $telerik.findElement(filterRow[0], "adh_inv_hdr_id").value = "";
                    $telerik.findElement(filterRow[0], "rdpInvDate").value = "";
                    $telerik.findControl(filterRow[0], "rdpInvDate").clear();
                    $telerik.findElement(filterRow[0], "tot_amt").value = "";
                    $telerik.findElement(filterRow[0], "open_amount").value = "";
                    $telerik.findElement(filterRow[0], "cancel_reason").value = "";
                    $telerik.findElement(filterRow[0], "last_updated_by").value = "";
                    var rcbstatus = $telerik.findControl(filterRow[0], "rcbstatus");
                    if (rcbstatus.get_value() != "ALL")
                        rcbstatus.findItemByText("ALL").select();
                    $telerik.findElement(filterRow[0], "company_name").value = "";
                    rgAdhQuryInvAppliedHdr.get_masterTableView().get_filterExpressions().clear();
                    BindrgAdhQueryInvAppliedHdr();
                    return false;
                }

                function imgQryInvHdrRefresh_OnClientClick(sender) {
                    if ($find("<%=ucAdhGroupForGrid.ClientID%>_rcbGroup").get_value() == "" && $find("<%= rdpInvoiceDate.ClientID %>").get_selectedDate() == null) {
                        alert("Please select a Group/Invoice Date");
                        return false;
                    }
                    BindrgAdhQueryInvAppliedHdr();

                    return false;
                }
                function imgInvoiceAttach_OnClientClick(sender, args) {                    
                    var rgAttachment = $find("<%= ucClientAttachments.ClientID %>_rwAttachment_C_rgAttachment");
                    var rgAdhQuryInvAppliedHdr = $find("rgAdhQuryInvAppliedHdr").get_masterTableView();
                    var rowindex = sender.parentNode.parentNode.rowIndex;
                    if (rgAdhQuryInvAppliedHdr.get_dataItems().length > 0) {
                        if (rgAdhQuryInvAppliedHdr.get_selectedItems()[0].get_itemIndex() != rowindex - 1) {
                            rgAdhQuryInvAppliedHdr.clearSelectedItems();
                            rgAdhQuryInvAppliedHdr.selectItem(rowindex - 1);
                        }
                    }
                    document.getElementById("<%= ucClientAttachments.ClientID %>" + "_hfCurrentContextAttchmtId").value = "ADH_INV_HDR_ID";
                    document.getElementById("<%= ucClientAttachments.ClientID %>" + "_hfPmAdhocInvHdrId").value = document.getElementById("<%= hfQueryInvoiceHdrId.ClientID %>").value;
                    document.getElementById("<%= ucClientAttachments.ClientID %>" + "_hfShowHierarchy").value = "N";
                    $telerik.findElement(rgAttachment.get_element(), "AddNewRecordButton").style.display = "none";
                    $telerik.findElement(rgAttachment.get_element(), "InitInsertButton").style.display = "none";
                    document.getElementById("<%= ucClientAttachments.ClientID %>_rwAttachment_C_hfShowAccumulator").value = "SHOW_ACCUM";
                    document.getElementById("<%= ucClientAttachments.ClientID %>" + "_rwAttachment_C_hfAttWndTitle").value = "Attachments for Adhoc Invoice Number - " + document.getElementById("<%= hfQueryInvoiceHdrId.ClientID %>").value;
                    $find("<%= ucClientAttachments.ClientID %>_rwAttachment").show();
                    GetBindAttachments();
                    return false;
                }

                function rgAdhQuryInvApplied_OnGridCreated(sender, args) {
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
                    var scrollArea = $find("<%= rgAdhQuryInvApplied.ClientID %>").GridDataDiv;
                    var provdecidedHt = browserWinHeight * 0.11;

                    if (scrollArea != null) {
                        var dataHeight = $find("<%= rgAdhQuryInvApplied.ClientID %>").get_masterTableView().get_element().clientHeight;
                        if (provdecidedHt > dataHeight) {
                            scrollArea.style.height = dataHeight + "px";
                            $find("<%= rgAdhQuryInvApplied.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                            $find("<%= rgAdhQuryInvApplied.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }

                        else {
                            scrollArea.style.height = provdecidedHt + "px";
                            $find("<%= rgAdhQuryInvApplied.ClientID %>").GridHeaderDiv.style.marginRight = "17px";
                            $find("<%= rgAdhQuryInvApplied.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }
                    }
                }

                function rgAdhQuryInvApplied_OnCommand(sender, args) {
                    args.set_cancel(true);
                    if ($find("<%=ucAdhGroupForGrid.ClientID%>_rcbGroup").get_value() == "" && $find("<%= rdpInvoiceDate.ClientID %>").get_selectedDate() == null) {
                        alert("Please select a Group/Invoice Date");
                        return false;
                    }
                    if (args.get_commandName() == "Sort" || args.get_commandName() == "PageSize" || args.get_commandName() == "Page") {
                        BindrgAdhQueryInvApplied();
                    }
                    return false;
                }

                function lnkAdhView_OnClientClick(sender) {
                    var rgAdhQuryInvAppliedHdr = $find("<%= rgAdhQuryInvAppliedHdr.ClientID %>").get_masterTableView();
                    var rowindex = sender.parentNode.parentNode.rowIndex;

                    if (rgAdhQuryInvAppliedHdr.get_selectedItems()[0].get_itemIndex() != rowindex - 1) {
                        if (rgAdhQuryInvAppliedHdr.get_dataItems().length > 0) {
                            rgAdhQuryInvAppliedHdr.clearSelectedItems();
                            rgAdhQuryInvAppliedHdr.selectItem(rowindex - 1);
                        }
                    }

                    $find("<%= ralpAdhocInvoiceReceipts.ClientID%>").show("<%= tblAdhocInvReceipts.ClientID%>");
                    var AdhInvHdrId = $find("<%= rgAdhQuryInvAppliedHdr.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("adh_inv_hdr_id");
                    var newDate = new Date($find("<%= rgAdhQuryInvAppliedHdr.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("inv_date"));
                    var InvDate = newDate.format("MMM-yyyy");
                    var Paramlist = "+P_ADH_INV_HDR_ID=" + AdhInvHdrId;
                    var destFileFormat = "pdf";
                    var destFileName = "AdhocInvoice";
                    PageMethods.RunAdhocReport(Paramlist, destFileFormat, destFileName, RunAdhocInvReportSuccess, RunAdhocInvReportFailure)
                    return false;
                }

                function lnkAdhDetails_OnClientClick(sender) {
                    var rgAdhQuryInvAppliedHdr = $find("<%= rgAdhQuryInvAppliedHdr.ClientID %>").get_masterTableView();
                    var rowindex = sender.parentNode.parentNode.rowIndex;

                    if (rgAdhQuryInvAppliedHdr.get_selectedItems()[0].get_itemIndex() != rowindex - 1) {
                        if (rgAdhQuryInvAppliedHdr.get_dataItems().length > 0) {
                            rgAdhQuryInvAppliedHdr.clearSelectedItems();
                            rgAdhQuryInvAppliedHdr.selectItem(rowindex - 1);
                        }
                    }

                    $find("<%= ralpAdhocInvoiceReceipts.ClientID%>").show("<%= tblAdhocInvReceipts.ClientID%>");
                    var AdhInvHdrId = $find("<%= rgAdhQuryInvAppliedHdr.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("adh_inv_hdr_id");
                    var newDate = new Date($find("<%= rgAdhQuryInvAppliedHdr.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("inv_date"));
                    var InvDate = newDate.format("MMM-yyyy");
                    var Paramlist = "+P_ADH_INV_HDR_ID=" + AdhInvHdrId;
                    var destFileFormat = "xlsx";
                    var destFileName = "AdhocDetailsXls";
                    PageMethods.RunAdhocReport(Paramlist, destFileFormat, destFileName, RunAdhocInvReportSuccess, RunAdhocInvReportFailure)
                    return false;
                }

                function RunAdhocInvReportSuccess(retVal) {
                    if (retVal.split("|")[0] == "SUCCESS") {
                        document.getElementById("<%= hfParam.ClientID %>").value = retVal.split("|")[1];
                        $find("<%=rbFile.ClientID %>").click();
                    }
                    else {
                        alert(retVal.split("|")[0]);
                        return false;
                    }
                    $find("<%= ralpAdhocInvoiceReceipts.ClientID%>").hide("<%= tblAdhocInvReceipts.ClientID%>");
                }

                function RunAdhocInvReportFailure(retVal) {
                    $find("<%= ralpAdhocInvoiceReceipts.ClientID%>").hide("<%= tblAdhocInvReceipts.ClientID%>");
                    alert(retVal.get_message());
                }

                function rgAdhQuryInvApplied_OnRowSelected(sender, args) {
                    document.getElementById("<%=hfQueryInvoiceDtlId.ClientID %>").value = sender.get_masterTableView().get_dataItems()[args.get_itemIndexHierarchical()].getDataKeyValue("adh_inv_det_id");
                    BindrgAdhQueryInvReceipts();
                }

                function BindrgAdhQueryInvApplied() {
                    $find("<%= ralpAdhocInvoiceReceipts.ClientID%>").show("<%= tblAdhocInvReceipts.ClientID%>");
                    if (document.getElementById("<%=hfQueryInvoiceHdrId.ClientID%>").value != null) {
                        var rgAdhQuryInvApplied = $find("<%= rgAdhQuryInvApplied.ClientID %>").get_masterTableView();
                        PageMethods.GetAdhQueryInvoiceApplied(document.getElementById("<%=hfQueryInvoiceHdrId.ClientID%>").value, rgAdhQuryInvApplied.get_currentPageIndex(), rgAdhQuryInvApplied.get_pageSize(),
                            rgAdhQuryInvApplied.get_sortExpressions().toString(), rgAdhQuryInvApplied.get_filterExpressions().toList(),
                            GetAdhQueryInvoiceAppliedSuccess, GetAdhQueryInvoiceAppliedFailure);
                    }
                }

                function GetAdhQueryInvoiceAppliedSuccess(Result) {
                    var rgAdhQuryInvApplied = $find("<%= rgAdhQuryInvApplied.ClientID %>").get_masterTableView();
                    if (Result.length > 0) {
                        if (Result[0].ErrMsg == "SUCCESS") {
                            rgAdhQuryInvApplied.set_virtualItemCount(Result[0].RowCount);
                            rgAdhQuryInvApplied.clearSelectedItems();
                            rgAdhQuryInvApplied.set_dataSource(Result);
                            rgAdhQuryInvApplied.dataBind();
                            $find("<%= ralpAdhocInvoiceReceipts.ClientID%>").hide("<%= tblAdhocInvReceipts.ClientID%>");
                            rgAdhQuryInvApplied_OnGridCreated($find("<%= rgAdhQuryInvApplied.ClientID %>"), '');
                            if (rgAdhQuryInvApplied.get_selectedItems().length == 0)
                                rgAdhQuryInvApplied.selectItem(rgAdhQuryInvApplied.get_dataItems()[0].get_element());
                        }
                        else {
                            $find("<%= ralpAdhocInvoiceReceipts.ClientID%>").hide("<%= tblAdhocInvReceipts.ClientID%>");
                            alert(Result[0].ErrMsg);
                            return false;
                        }
                    }
                    else {
                        BindEmptyrgQueryInvApplied();
                    }
                    $find("<%= ralpAdhocInvoiceReceipts.ClientID%>").hide("<%= tblAdhocInvReceipts.ClientID%>");

                    return false;
                }

                function GetAdhQueryInvoiceAppliedFailure(Result) {
                    $find("<%= ralpAdhocInvoiceReceipts.ClientID%>").hide("<%= tblAdhocInvReceipts.ClientID%>");
                    alert(Result.get_message());
                    return false;
                }

                function BindEmptyrgQueryInvApplied() {
                    var masterTableView = $find("<%= rgAdhQuryInvApplied.ClientID%>").get_masterTableView();
                    masterTableView.clearSelectedItems();
                    masterTableView.set_virtualItemCount(0);
                    masterTableView.set_dataSource(new Array());
                    masterTableView.dataBind();
                    BindEmptyrgAdhQueryInvReceipts();
                    rgAdhQuryInvApplied_OnGridCreated($find("<%= rgAdhQuryInvApplied.ClientID%>"), '');
                }

                function lnkGetQuryInvRecord_OnClientClick(sender) {
                    if ($find("<%= rgAdhQuryInvApplied.ClientID %>").get_masterTableView().get_filterExpressions().toString() == "") {
                        alert("Please enter some filter criteria");
                        return false;
                    }
                    else {
                        BindrgAdhQueryInvApplied();
                        return false;
                    }
                }

                function cbQuryInvShowAll_onclick(sender) {
                    if ($find("<%=ucAdhGroupForGrid.ClientID%>_rcbGroup").get_value() == "" && $find("<%= rdpInvoiceDate.ClientID %>").get_selectedDate() == null) {
                        alert("Please select a Group/Invoice Date");
                        return false;
                    }
                    BindrgAdhQueryInvAppliedHdr();
                }

                function AdhQuryInvgridKeyDown(evt) {
                    if (evt.keyCode == 119) {
                        if (document.activeElement.className == "riTextBox riFocused riHover")
                            document.activeElement.control.get_element().blur();
                        if (document.activeElement.className == "rgFilterBox")
                            document.activeElement.blur();

                        setTimeout(function () {
                            if ($find("<%= rgAdhQuryInvApplied.ClientID %>").get_masterTableView().get_filterExpressions().toString() == "") {
                                alert("Please enter some filter criteria");
                                return false;
                            }
                            else {
                                BindrgAdhQueryInvApplied();
                                return false;
                            }
                        }, 50);
                    }
                }

                function lnkQryInvShowHideFilter_OnClientClick(sender) {
                    if ($find("<%=ucAdhGroupForGrid.ClientID%>_rcbGroup").get_value() == "" && $find("<%= rdpInvoiceDate.ClientID %>").get_selectedDate() == null) {
                        alert("Please select a Group/Invoice Date");
                        return false;
                    }
                    if (sender.innerHTML == "Show Filter") {
                        $find("<%= rgAdhQuryInvApplied.ClientID %>").get_masterTableView().showFilterItem();
                        sender.innerHTML = "Hide Filter";
                        $telerik.findElement($find("<%= rgAdhQuryInvApplied.ClientID %>").get_element(), "lnkQryInvClearFilter").style.display = "";
                    }
                    else {
                        $find("<%= rgAdhQuryInvApplied.ClientID %>").get_masterTableView().hideFilterItem();
                        sender.innerHTML = "Show Filter";
                        $telerik.findElement($find("<%= rgAdhQuryInvApplied.ClientID %>").get_element(), "lnkQryInvClearFilter").style.display = "none";
                        lnkQryInvClearFilter();
                    }
                    rgAdhQuryInvApplied_OnGridCreated($find("<%= rgAdhQuryInvApplied.ClientID %>"), '');
                    return false;
                }

                function lnkQryInvClearFilter_OnClientClick(sender, args) {
                    lnkQryInvClearFilter();
                    return false;
                }

                function lnkQryInvClearFilter() {
                    var rgAdhQuryInvApplied = $find("<%= rgAdhQuryInvApplied.ClientID %>");
                    var filterRow = $telerik.$(rgAdhQuryInvApplied.get_element()).find(".rgFilterRow");
                    $telerik.findElement(filterRow[0], "description").value = "";
                    $telerik.findElement(filterRow[0], "amount").value = "";
                    $telerik.findElement(filterRow[0], "open_amount").value = "";
                    $telerik.findElement(filterRow[0], "applied_amount").value = "";
                    $telerik.findElement(filterRow[0], "writeoff_amount").value = "";
                    $telerik.findElement(filterRow[0], "memo").value = "";
                    $telerik.findElement(filterRow[0], "writeoff_memo").value = "";
                    rgAdhQuryInvApplied.get_masterTableView().get_filterExpressions().clear();
                    BindrgAdhQueryInvApplied();
                    return false;
                }

                function imgQryInvRefresh_OnClientClick(sender) {
                    if ($find("<%=ucAdhGroupForGrid.ClientID%>_rcbGroup").get_value() == "" && $find("<%= rdpInvoiceDate.ClientID %>").get_selectedDate() == null) {
                        alert("Please select a Group/Invoice Date");
                        return false;
                    }
                    BindrgAdhQueryInvApplied();
                    return false;
                }

                //For F8 option
                function RecgridKeyDown(evt) {
                    if (evt.keyCode == 119) {

                        if (document.activeElement.className == "riTextBox riFocused riHover")
                            document.activeElement.control.get_element().blur();
                        if (document.activeElement.className == "rgFilterBox")
                            document.activeElement.blur();

                        setTimeout(function () {
                            if ($find("<%= rgAdhQuryInvReceipts.ClientID %>").get_masterTableView().get_filterExpressions().toString() == "") {
                                alert("Please enter some filter criteria");
                                return false;
                            }
                            else {
                                BindrgAdhQueryInvReceipts();
                            }
                        }, 70);
                    }
                }

                function rgAdhQuryInvReceipts_OnGridCreated(sender, args) {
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
                    var scrollArea = $find("<%= rgAdhQuryInvReceipts.ClientID %>").GridDataDiv;
                    var provdecidedHt = browserWinHeight * 0.11;

                    if (scrollArea != null) {
                        var dataHeight = $find("<%= rgAdhQuryInvReceipts.ClientID %>").get_masterTableView().get_element().clientHeight;
                        if (provdecidedHt > dataHeight) {
                            scrollArea.style.height = dataHeight + "px";
                            $find("<%= rgAdhQuryInvReceipts.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                            $find("<%= rgAdhQuryInvReceipts.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }

                        else {
                            scrollArea.style.height = provdecidedHt + "px";
                            $find("<%= rgAdhQuryInvReceipts.ClientID %>").GridHeaderDiv.style.marginRight = "17px";
                            $find("<%= rgAdhQuryInvReceipts.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }
                    }
                }

                function rgAdhQuryInvReceipts_OnCommand(sender, args) {
                    args.set_cancel(true);
                    if ($find("<%= rgAdhQuryInvReceipts.ClientID %>").get_masterTableView().get_selectedItems().length != 0) {
                        if (args.get_commandName() == "Sort" || args.get_commandName() == "PageSize" || args.get_commandName() == "Page") {
                            BindrgAdhQueryInvReceipts();
                        }
                    }
                    return false;
                }

                function BindrgAdhQueryInvReceipts() {
                    $find("<%= ralpAdhocInvoiceReceipts.ClientID%>").show("<%= tblAdhocInvReceipts.ClientID%>");
                    if (document.getElementById("<%=hfQueryInvoiceDtlId.ClientID%>").value != null) {
                        var rgAdhQuryInvReceipts = $find("<%= rgAdhQuryInvReceipts.ClientID %>").get_masterTableView();
                        PageMethods.GetAdhQueryInvoiceReceipts(document.getElementById("<%=hfQueryInvoiceDtlId.ClientID%>").value, rgAdhQuryInvReceipts.get_currentPageIndex(), rgAdhQuryInvReceipts.get_pageSize(),
                            rgAdhQuryInvReceipts.get_sortExpressions().toString(), rgAdhQuryInvReceipts.get_filterExpressions().toList(),
                            GetAdhQueryInvoiceReceiptsSuccess, GetAdhQueryInvoiceReceiptsFailure);
                    }
                    return false;
                }

                function GetAdhQueryInvoiceReceiptsSuccess(Result) {
                    var masterTableView = $find("<%= rgAdhQuryInvReceipts.ClientID %>").get_masterTableView();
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
                            $find("<%= ralpAdhocInvoiceReceipts.ClientID%>").hide("<%= tblAdhocInvReceipts.ClientID%>");
                            alert(Result[0].ErrMsg);
                            return false;
                        }
                    }
                    else {
                        BindEmptyrgAdhQueryInvReceipts();
                    }
                    $find("<%= ralpAdhocInvoiceReceipts.ClientID%>").hide("<%= tblAdhocInvReceipts.ClientID%>");
                    rgAdhQuryInvReceipts_OnGridCreated($find("<%= rgAdhQuryInvReceipts.ClientID %>"), '');
                    return false;
                }

                function GetAdhQueryInvoiceReceiptsFailure(Result) {
                    $find("<%= ralpAdhocInvoiceReceipts.ClientID%>").hide("<%= tblAdhocInvReceipts.ClientID%>");
                    alert(Result.get_message());
                    return false;
                }

                function BindEmptyrgAdhQueryInvReceipts() {
                    var masterTableView = $find("<%= rgAdhQuryInvReceipts.ClientID%>").get_masterTableView();
                    masterTableView.clearSelectedItems();
                    masterTableView.set_virtualItemCount(0);
                    masterTableView.set_dataSource(new Array());
                    masterTableView.dataBind();
                    rgAdhQuryInvReceipts_OnGridCreated($find("<%= rgAdhQuryInvReceipts.ClientID%>"), '');
                }

                function lnkGetQuryInvRecRecord_OnClientClick(sender) {
                    if ($find("<%= rgAdhQuryInvReceipts.ClientID %>").get_masterTableView().get_filterExpressions().toString() == "") {
                        alert("Please enter some filter criteria");
                        return false;
                    }
                    else {
                        BindrgAdhQueryInvReceipts();
                        return false;
                    }
                }

                function lnkQuryInvRecShowHideFilter_OnClientClick(sender) {
                    if ($find("<%= rgAdhQuryInvApplied.ClientID %>").get_masterTableView().get_selectedItems().length != 0) {
                        if (sender.innerHTML == "Show Filter") {
                            $find("<%= rgAdhQuryInvReceipts.ClientID %>").get_masterTableView().showFilterItem();
                            sender.innerHTML = "Hide Filter";
                            $telerik.findElement($find("<%= rgAdhQuryInvReceipts.ClientID %>").get_element(), "lnkQuryInvRecClearFilter").style.display = "";
                        }
                        else {
                            $find("<%= rgAdhQuryInvReceipts.ClientID %>").get_masterTableView().hideFilterItem();
                            sender.innerHTML = "Show Filter";
                            $telerik.findElement($find("<%= rgAdhQuryInvReceipts.ClientID %>").get_element(), "lnkQuryInvRecClearFilter").style.display = "none";
                            lnkQuryInvRecClearFilter();
                        }
                    }
                    return false;
                }

                function lnkQuryInvRecClearFilter_OnClientClick() {
                    lnkQuryInvRecClearFilter();
                    return false;
                }

                function lnkQuryInvRecClearFilter() {
                    var rgAdhQuryInvReceipts = $find("<%= rgAdhQuryInvReceipts.ClientID %>");
                    var filterRow = $telerik.$(rgAdhQuryInvReceipts.get_element()).find(".rgFilterRow");
                    var document_num = $telerik.findElement(filterRow[0], "document_num").value = "";
                    var batch_date = $telerik.findElement(filterRow[0], "batch_date").value = "";
                    var rcbPaymentType = $telerik.findControl(filterRow[0], "rcbPaymentType");
                    if (rcbPaymentType.get_value() != "ALL")
                        rcbPaymentType.findItemByText("ALL").select();
                    var applied_amount = $telerik.findElement(filterRow[0], "applied_amount").value = "";
                    var company_name = $telerik.findElement(filterRow[0], "company_name").value = "";
                    rgAdhQuryInvReceipts.get_masterTableView().get_filterExpressions().clear();
                    BindrgAdhQueryInvReceipts();
                    return false;
                }

                function imgQuryInvRecRefresh_OnClientClick() {
                    if ($find("<%= rgAdhQuryInvReceipts.ClientID %>").get_masterTableView().get_selectedItems().length != 0) {
                        BindrgAdhQueryInvReceipts();
                    }
                    else {
                        BindEmptyrgAdhQueryInvReceipts();
                    }
                    return false;
                }

                // Query Invoice - End

            </script>
        </telerik:RadScriptBlock>
        <UC:ucAdhocBatches ID="ucAdhocBatches" runat="server" />
        <UC:ucAdhocReceipts ID="ucAdhocReceipts" runat="server" />
        <UC:ucHotKeys ID="ucHotKeys" runat="server" />
        <UC:ucClientAttachments ID="ucClientAttachments" runat="server" />
        <div>
            <table id="tblAdhocInvReceipts" runat="server">
                <tr>
                    <td>
                        <telerik:RadTabStrip ID="rtsAdhocInvoiceReceiptBatch" runat="server" resolvedrendermode="Classic"
                            MultiPageID="rmpAdhocInvoiceReceiptBatch"
                            Width="100%" SelectedIndex="0" OnClientTabSelected="rtsAdhocInvoiceReceipts_OnClientTabSelected"
                            OnClientTabSelecting="rtsAdhocInvoiceReceiptBatch_OnClientTabSelecting">
                            <Tabs>
                                <telerik:RadTab Text="Receipt Batches" Value="Receipt Batches" Selected="True" PageViewID="rpvAdHocInvoiceReceiptBatch">
                                </telerik:RadTab>
                                <telerik:RadTab Text="Apply Receipt" Value="Apply Receipt" PageViewID="rpvApplyReceipt">
                                </telerik:RadTab>
                                <telerik:RadTab Text="Query Receipt" Value="Query Receipt" PageViewID="rpvQueryReceipt">
                                </telerik:RadTab>
                                <telerik:RadTab Text="Query Invoice" Value="Query Invoice" PageViewID="rpvQueryInvoice">
                                </telerik:RadTab>
                            </Tabs>
                        </telerik:RadTabStrip>
                    </td>
                </tr>
                <tr>
                    <td>
                        <telerik:RadMultiPage ID="rmpAdhocInvoiceReceiptBatch" runat="server" SelectedIndex="0">
                            <telerik:RadPageView ID="rpvAdHocInvoiceReceiptBatch" runat="server">
                                <table>
                                    <tr>
                                        <td valign="top">
                                            <asp:ImageButton ID="ibSearchAdhocInvoiceReceipts" runat="server" ImageUrl="~/Picture/FindImage.jpg" TabIndex="1"
                                                Width="18px" Height="18px" ToolTip="Search Receipt Batch" OnClientClick="return ibSearchAdhocInvoiceReceipts_OnClientClick(this);" />
                                        </td>
                                        <td valign="top">
                                            <asp:ImageButton ID="ibAddAdhocInvoiceReceipts" runat="server" ImageUrl="~/Picture/AddRecord.gif" TabIndex="2"
                                                CommandName="InitInsert" ToolTip="Add Receipt Batch" OnClientClick="return ibAddAdhocInvoiceReceipts_OnClientClick(this);" />
                                        </td>
                                        <td align="center">
                                            <asp:Label ID="lblAdhocDate" runat="server" Text="Date">
                                            </asp:Label>
                                        </td>
                                        <td valign="top" style="width: 120px">
                                            <telerik:RadDatePicker ID="rdpAdhocReceiptBatchDate" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey" Width="100px" TabIndex="3">
                                                <DateInput ID="diDate" runat="server" DateFormat="MM-dd-yyyy">
                                                </DateInput>
                                            </telerik:RadDatePicker>
                                            <asp:Label ID="lblAdhocBatchDate" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                        </td>
                                        <td align="center">
                                            <asp:Label ID="lblAdhocReceiptDescription" runat="server" Text="Description">
                                            </asp:Label>
                                        </td>
                                        <td valign="top">
                                            <telerik:RadTextBox ID="rtbAdhocReceiptBatchDescription" runat="server" Style="text-transform: uppercase"
                                                MaxLength="60" Width="270px" ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                                TabIndex="4">
                                            </telerik:RadTextBox>
                                            <asp:Label ID="lblAdhocDescStar" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                        </td>
                                        <td valign="top">
                                            <telerik:RadButton ID="rbAdhocSaveReceiptBatch" runat="server" Text="Save" CommandName="Update" ToolTip="save"
                                                BorderStyle="Solid" OnClientClicked="rbAdhocSaveReceiptBatch_OnClientClicked" AutoPostBack="false" TabIndex="5">
                                            </telerik:RadButton>
                                        </td>
                                        <td valign="top">
                                            <telerik:RadButton ID="rbAdhocCancelReceiptBatch" runat="server" Text="Cancel" CommandName="Cancel" ToolTip="Cancel"
                                                BorderStyle="Solid" OnClientClicked="rbAdhocCancelReceiptBatch_OnClientClicked" AutoPostBack="false" TabIndex="6">
                                            </telerik:RadButton>
                                        </td>
                                        <td valign="top">
                                            <telerik:RadButton ID="rbAdhocDelReceiptBatch" runat="server" Text="Delete" CommandName="Delete" ToolTip="Delete"
                                                BorderStyle="Solid" OnClientClicking="rbAdhocDelReceiptBatch_OnClientClicking" AutoPostBack="false" TabIndex="7">
                                            </telerik:RadButton>
                                        </td>
                                          <td valign="top">
                                        <telerik:RadButton ID="rbAdhocPrintReceiptBatch" runat="server"  Text="Print" CommandName="Print" ToolTip="Print"
                                        Borderstyle="Solid" OnClientClicking = "rbAdhocPrintReceiptBatch_OnClientClicking"  AutoPostBack="false" TabIndex="8"></telerik:RadButton>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td colspan="4" style="padding-left: 65px">
                                            <asp:RequiredFieldValidator ID="rfvAdhocDate" runat="server" ControlToValidate="rdpAdhocReceiptBatchDate"
                                                Display="Dynamic" ErrorMessage="Please enter Date" ForeColor="Red" ValidationGroup="vgInvoiceReceiptBatch"></asp:RequiredFieldValidator>
                                        </td>
                                        <td colspan="2" style="padding-left: 69px">
                                            <asp:RequiredFieldValidator ID="rfvAdhocDescription" runat="server" ControlToValidate="rtbAdhocReceiptBatchDescription"
                                                Display="Dynamic" ErrorMessage="Please enter Description" ForeColor="Red" ValidationGroup="vgInvoiceReceiptBatch"></asp:RequiredFieldValidator>
                                        </td>
                                    </tr>
                                </table>
                                <table id="tblAdhocInvoiceReceipts" runat="server" width="100%" style="table-layout: fixed;">
                                    <tr>
                                        <td>
                                            <telerik:RadGrid ID="rgAdhocInvoiceReceipts" runat="server" AutoGenerateColumns="false" Width="100%"
                                                AllowFilteringByColumn="true" AllowSorting="true" PageSize="100" onkeydown="rgAdhocInvoiceReceipts_onkeydown(this, event);">
                                                <ValidationSettings ValidationGroup="vgAdhocReceipts" />
                                                <ClientSettings>
                                                    <ClientEvents OnCommand="rgAdhocInvoiceReceipts_OnCommand" OnGridCreated="rgAdhocInvoiceReceipts_OnGridCreated"
                                                        OnRowSelected="rgAdhocInvoiceReceipts_OnRowSelected" OnBatchEditCellValueChanged="rgAdhocInvoiceReceipts_OnBatchEditCellValueChanged"
                                                        OnBatchEditOpening="rgAdhocInvoiceReceipts_OnBatchEditOpening" OnBatchEditOpened="rgAdhocInvoiceReceipts_OnBatchEditOpened"
                                                        OnBatchEditClosed="rgAdhocInvoiceReceipts_OnBatchEditClosed" OnRowDataBound="rgAdhocInvoiceReceipts_OnRowDataBound" />
                                                    <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                                    <Selecting AllowRowSelect="true" />
                                                </ClientSettings>
                                                <MasterTableView EditMode="Batch" CommandItemDisplay="Top" TableLayout="Fixed" Width="100%" AllowMultiColumnSorting="true" ClientDataKeyNames="adh_rec_bch_id, posted_recp_flag, adh_rec_id,grp_id,adh_inv_comp_id,amount,payment_type,document_num,memo">
                                                    <BatchEditingSettings EditType="Row" OpenEditingEvent="Click" />
                                                    <NoRecordsTemplate>
                                                        <center>
                                                            No Receipt records to display.</center>
                                                    </NoRecordsTemplate>
                                                    <CommandItemTemplate>
                                                        <table id="tblAdhocCommandReceipts" runat="server" width="100%">
                                                            <tr>
                                                                <td style="width: 20px">
                                                                    <asp:ImageButton ID="ibAdhocAddNewReceipts" runat="server" ImageUrl="~\Picture\AddRecord.gif"
                                                                        ToolTip="Add Receipt" OnClientClick="return ibAdhocAddNewReceipts_OnClientClick(this);" TabIndex="9" />
                                                                </td>
                                                                <td style="width: 70px">
                                                                    <asp:LinkButton ID="lbAddNewAdhocReceipts" runat="server" Text="Add Receipt"
                                                                        CommandName="InitInsert" OnClientClick="return ibAdhocAddNewReceipts_OnClientClick(this);" TabIndex="10"></asp:LinkButton>
                                                                </td>
                                                                <td style="width: 20px">
                                                                    <asp:ImageButton ID="ibAdhocSaveChanges" runat="server" ImageUrl="~\Picture\Save.gif" TabIndex="11"
                                                                        ToolTip="Save Changes" OnClientClick="return ibAdhocSaveChanges_OnClientClick(this);" />
                                                                </td>
                                                                <td style="width: 75px">
                                                                    <asp:LinkButton ID="lbAdhocSaveChanges" runat="server" Text="Save Changes" TabIndex="12" OnClientClick="return ibAdhocSaveChanges_OnClientClick(this);" />
                                                                </td>
                                                                <td style="width: 20px">
                                                                    <asp:ImageButton ID="ibAdhocCancelChanges" runat="server" ImageUrl="~\Picture\Cancel.gif" ToolTip="Cancel Changes"
                                                                        TabIndex="13" OnClientClick="return ibAdhocCancelChanges_OnClientClick(this);" />
                                                                </td>
                                                                <td style="white-space: nowrap;">
                                                                    <asp:LinkButton ID="lbAdhocCancelChanges" runat="server" Text="Cancel Changes" TabIndex="14" OnClientClick="return ibAdhocCancelChanges_OnClientClick(this);"></asp:LinkButton>
                                                                </td>
                                                                <td>
                                                                    <asp:LinkButton ID="lnkGetAdhocReceipts" runat="server" Text="Get Receipts (F8)" CommandName="Rebind"
                                                                        TabIndex="15" OnClientClick="return lnkGetAdhocReceipts_OnClientClicking(this);">
                                                                    </asp:LinkButton>
                                                                </td>
                                                                <td style="width: 70px" align="right">
                                                                    <asp:LinkButton ID="lnkAdhocRcptsClrFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                                        TabIndex="16" OnClientClick="return lnkAdhocRcptsClrFilter_OnClientClick(this);">
                                                                    </asp:LinkButton>
                                                                </td>
                                                                <td style="width: 63px" align="right">
                                                                    <asp:LinkButton ID="lnkAdhocRcptsShowFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"
                                                                        TabIndex="17" OnClientClick="return lnkAdhocRcptsShowFilter_OnClientClick(this);">
                                                                    </asp:LinkButton>
                                                                </td>
                                                                <td align="right" style="white-space: nowrap; width: 25px">
                                                                    <asp:ImageButton ID="imgHotKeys" runat="server" OnClientClick="return false" OnMouseOver="return imgHotKeys_OnMouseOver(this);"
                                                                        ImageUrl="~/Picture/HotKeys.png" Height="18px" Width="18px" />
                                                                </td>
                                                                <td style="width: 20px" align="right">
                                                                    <asp:ImageButton ID="imgAdhocRcptsRefresh" runat="server" ImageUrl="~/Picture/Refresh.png" TabIndex="18"
                                                                        Width="18px" Height="18px" ToolTip="Refresh" OnClientClick="return imgAdhocRcptsRefresh_OnClientClick(this);" />
                                                                </td>
                                                            </tr>
                                                        </table>
                                                    </CommandItemTemplate>
                                                    <Columns>
                                                        <telerik:GridBoundColumn HeaderText="" DataField="adh_rec_bch_id" Visible="false" CurrentFilterFunction="EqualTo" FilterControlWidth="70px" UniqueName="adh_rec_bch_id">
                                                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" Width="" />
                                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Right" Wrap="false" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridTemplateColumn HeaderText="" ItemStyle-VerticalAlign="Top" Display="true" AllowFiltering="false"
                                                            AllowSorting="false" UniqueName="ATTACHMENT">
                                                            <ItemTemplate>
                                                                <asp:ImageButton ID="imgAttach" runat="server" ToolTip="Attachment" ImageUrl="~/Picture/paper_clip.png"
                                                                    Width="18px" Height="18px" OnClientClick="return imgAttach_OnClientClick(this,'RecBatches');" />
                                                            </ItemTemplate>
                                                            <HeaderStyle Width="30px"></HeaderStyle>
                                                            <ItemStyle HorizontalAlign="Center" Width="30px" VerticalAlign="Top" />
                                                        </telerik:GridTemplateColumn>

                                                        <telerik:GridTemplateColumn HeaderText="Company Name" DataField="company_name" AutoPostBackOnFilter="true" UniqueName="company_name" SortExpression="company_name"
                                                            FilterControlWidth="70%" CurrentFilterFunction="StartsWith" FilterControlAltText="Filter company_name column">
                                                            <ClientItemTemplate>
                                                                #= company_name#
                                                            </ClientItemTemplate>
                                                            <EditItemTemplate>
                                                                <telerik:RadComboBox ID="rcbAdhocCompanyName" runat="server" Width="150px" DropDownWidth="450px"
                                                                    OnClientItemsRequesting="rcbAdhocCompanyName_OnClientItemsRequesting"
                                                                    OnClientItemsRequested="rcbAdhocCompanyName_OnClientItemsRequested" OnClientKeyPressing="OnClientKeyPressing"
                                                                    EnableLoadOnDemand="true" MarkFirstMatch="true" Filter="StartsWith" ChangeTextOnKeyBoardNavigation="true"
                                                                    AutoPostBack="false" HighlightTemplatedItems="true" TabIndex="19" OnClientDropDownClosed="rcbAdhocCompanyName_OnClientDropDownClosed"
                                                                    onkeydown="return rcbAdhocCompanyName_onkeyDown(this, event);">
                                                                    <WebServiceSettings Path="../wsAdhocInvoice.asmx" Method="AdhocActiveCompany"></WebServiceSettings>
                                                                    <HeaderTemplate>
                                                                        <table>
                                                                            <tr>
                                                                                <td align="left" style="width: 200px;">
                                                                                    <asp:Label ID="lblAdhocCompanyName" runat="server" Text="Company Name" />
                                                                                </td>
                                                                                <td align="left" style="width: 150px;">
                                                                                    <asp:Label ID="lblAdhocPayableTo" runat="server" Text="Payable To" />
                                                                                </td>
                                                                                <td>
                                                                                    <td align="left" style="width: 150px;">
                                                                                        <asp:Label ID="lblAdhocMailingAddress" runat="server" Text="Mailing Address " />
                                                                                    </td>
                                                                            </tr>
                                                                        </table>
                                                                    </HeaderTemplate>
                                                                    <ClientItemTemplate>
                                                                       <table>
                                                                           <tr>
                                                                             <td align="left" style="width: 200px;">
                                                                                #= Text #  
                                                                            </td>                                                                          
                                                                               <td align="left" style="width: 150px;">
                                                                            #= Attributes.payable_to #   
                                                                            </td>
                                                                                </td>
                                                                               <td align="left" style="width: 150px;">
                                                                            #= Attributes.mailing_address #   
                                                                            </td>                                                                               
                                                                           </tr>
                                                                       </table>
                                                                    </ClientItemTemplate>
                                                                </telerik:RadComboBox>
                                                                <asp:Label ID="lblCompanyStar" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                                <br />
                                                                <asp:CustomValidator ID="cvAdhocCompany" runat="server" ControlToValidate="rcbAdhocCompanyName" Display="Dynamic"
                                                                    ValidateEmptyText="true" ErrorMessage="Please Select Company" ClientValidationFunction="cvAdhocCompany_ClientValidationFunction"
                                                                    Font-Size="11px" ForeColor="Red"></asp:CustomValidator>
                                                            </EditItemTemplate>
                                                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" Width="200px" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="200px" Wrap="false" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="adh_inv_comp_id"
                                                            HeaderText="" UniqueName="adh_inv_comp_id" Visible="true">
                                                            <ClientItemTemplate>
                                                            #= adh_inv_comp_id  #
                                                            </ClientItemTemplate>
                                                            <EditItemTemplate>
                                                                <asp:Label ID="lblAdhInvCompId" runat="server">
                                                                </asp:Label>
                                                            </EditItemTemplate>
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="0px" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="0px" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn FilterControlAltText="Filter grp_num column" DataField="grp_num" UniqueName="grp_num" SortExpression="grp_num"
                                                            AutoPostBackOnFilter="true" HeaderText="Group #" FilterControlWidth="70%"
                                                            CurrentFilterFunction="StartsWith">
                                                            <EditItemTemplate>
                                                                <table cellpadding="0" cellspacing="0" style="border-style: none;">
                                                                    <tr>
                                                                        <td valign="top" style="border-style: none; padding-right: 0px">
                                                                            <UC:ucGroupForGrid ID="ucAdhocGrpforGrid" runat="server" />
                                                                        </td>
                                                                        <td valign="top">&nbsp;
                                                                            <asp:Label ID="lblGroupStar" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                                            <asp:TextBox ID="txtAdhocGrpIDHidden" runat="server" Height="0px" Width="0px" Style="display: none;"></asp:TextBox>
                                                                        </td>
                                                                    </tr>
                                                                    <tr>
                                                                        <td colspan="2">
                                                                            <asp:CustomValidator ID="cvAdhocGrp" runat="server" ControlToValidate="txtAdhocGrpIDHidden" Display="Dynamic"
                                                                                ValidateEmptyText="true" ErrorMessage="Please Select Group"
                                                                                Font-Size="11px" ForeColor="Red" ClientValidationFunction="cvAdhocGrp_ClientValidationFunction"></asp:CustomValidator>
                                                                        </td>
                                                                    </tr>
                                                                </table>
                                                            </EditItemTemplate>
                                                            <ClientItemTemplate>
                                                         #= grp_num #
                                                            </ClientItemTemplate>
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="190px" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="190px" Wrap="false" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn AutoPostBackOnFilter="true" DataField="grp_name" HeaderText="Group Name" FilterControlWidth="80%"
                                                            CurrentFilterFunction="StartsWith" UniqueName="grp_name" FilterControlAltText="Filter grp_name column" SortExpression="name">
                                                            <EditItemTemplate>
                                                                <asp:Label ID="lblAdhocEdGrpName" runat="server" SkinID="NoBold"></asp:Label>
                                                            </EditItemTemplate>
                                                            <ClientItemTemplate>
                                                        #=grp_name #
                                                            </ClientItemTemplate>
                                                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" Width="230px" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="230px" Wrap="true" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="grp_id" FilterControlAltText="Filter grp_id column"
                                                            HeaderText="" UniqueName="grp_id" Visible="true">
                                                            <ClientItemTemplate>
                                                            #= grp_id  #
                                                            </ClientItemTemplate>
                                                            <EditItemTemplate>
                                                                <asp:Label ID="lblAdhInvGrpId" runat="server">
                                                                </asp:Label>
                                                            </EditItemTemplate>
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="0px" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="0px" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn HeaderText="" DataField="posted_recp_flag"
                                                            UniqueName="posted_recp_flag" AllowSorting="false">
                                                            <EditItemTemplate>
                                                                <asp:Label ID="lblRecpFlag" runat="server"></asp:Label>
                                                            </EditItemTemplate>
                                                            <ClientItemTemplate>
                                                             #= posted_recp_flag #
                                                            </ClientItemTemplate>
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="0px" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="0px" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn HeaderText="Amount" DataField="amount" UniqueName="amount" AutoPostBackOnFilter="true" FilterControlWidth="80%"
                                                            CurrentFilterFunction="EqualTo" SortExpression="amount">
                                                            <EditItemTemplate>
                                                                <telerik:RadNumericTextBox ID="rntbAdhocAmount" NumberFormat-DecimalDigits="2" runat="server" MaxLength="12" ClientEvents-OnValueChanging="rntbAdhocAmount_OnValueChanging"
                                                                    EnabledStyle-HorizontalAlign="Right" Width="100px" TabIndex="20" ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="return rntbAdhocAmount_onkeyDown(this, event);">
                                                                </telerik:RadNumericTextBox>
                                                                <asp:Label ID="lblRfAdhocAmount" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                                <br>
                                                                <asp:RequiredFieldValidator ID="rfvAdhocAmount" runat="server" Display="Dynamic" ErrorMessage="Please enter Amount"
                                                                    Font-Size="11px" ValidationGroup="vgAdhocReceipts" ControlToValidate="rntbAdhocAmount"
                                                                    ForeColor="Red"></asp:RequiredFieldValidator>
                                                            </EditItemTemplate>
                                                            <ClientItemTemplate>
                                                        #= amount #
                                                            </ClientItemTemplate>
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Width="140px" />
                                                            <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="140px" Wrap="false" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn HeaderText="Payment Type" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith"
                                                            DataField="payment_type" UniqueName="payment_type" FilterControlWidth="70%" SortExpression="payment_type">
                                                            <FilterTemplate>
                                                                <telerik:RadComboBox ID="rcbAdhocPaymentType" runat="server" Width="100px" OnClientSelectedIndexChanged="rcbAdhocPaymentTypeSelectedIndexChanged"
                                                                    SelectedValue='<%# TryCast(Container, GridItem).OwnerTableView.GetColumn("payment_type").CurrentFilterValue %>'
                                                                    MarkFirstMatch="true" TabIndex="21" Filter="StartsWith" ChangeTextOnKeyBoardNavigation="true">
                                                                    <Items>
                                                                        <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                                        <telerik:RadComboBoxItem runat="server" Text="CHECK" Value="CHECK" />
                                                                        <telerik:RadComboBoxItem runat="server" Text="EFT" Value="EFT" />
                                                                    </Items>
                                                                </telerik:RadComboBox>
                                                                <telerik:RadScriptBlock ID="rsbDocumentType" runat="server">
                                                                    <script type="text/javascript">
                                                                        function rcbAdhocPaymentTypeSelectedIndexChanged(sender, args) {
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
                                                                <telerik:RadComboBox ID="rcbAdhocPaymentType" runat="server" Width="100px"
                                                                    MarkFirstMatch="true" Filter="StartsWith" ChangeTextOnKeyBoardNavigation="true" TabIndex="22"
                                                                    EnableLoadOnDemand="True" OnClientKeyPressing="OnClientKeyPressing" onkeydown="return rcbAdhocPaymentType_onkeyDown(this, event);">
                                                                    <Items>
                                                                        <telerik:RadComboBoxItem runat="server" Text="CHECK" Value="CHECK" />
                                                                        <telerik:RadComboBoxItem runat="server" Text="EFT" Value="EFT" />
                                                                    </Items>
                                                                </telerik:RadComboBox>
                                                                <asp:Label ID="lblRfAdhocPaymentType" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                                <br>
                                                                <asp:RequiredFieldValidator ID="rfvAdhocPaymentType" runat="server" Display="Dynamic"
                                                                    ValidationGroup="vgAdhocReceipts" ControlToValidate="rcbAdhocPaymentType" ErrorMessage="Please select Payment Type"
                                                                    ForeColor="Red"></asp:RequiredFieldValidator>
                                                            </EditItemTemplate>
                                                            <ClientItemTemplate>
                                                             #= payment_type  #
                                                            </ClientItemTemplate>
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Width="150px" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="150px" Wrap="false" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn HeaderText="Document #" DataField="document_num" FilterControlWidth="70%" CurrentFilterFunction="StartsWith"
                                                            UniqueName="document_num" AutoPostBackOnFilter="true" SortExpression="document_num" ItemStyle-HorizontalAlign="Left">
                                                            <EditItemTemplate>
                                                                <div id="divAdhocDocumentNumber" runat="server" style="table-layout: fixed;">
                                                                    <telerik:RadTextBox ID="rtbAdhocDocumentNumber" runat="server" Width="130px" MaxLength="20"
                                                                        TabIndex="23" ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="return rtbAdhocDocumentNumber_onkeyDown(this, event);">
                                                                    </telerik:RadTextBox>
                                                                    <asp:Label ID="lblRfAdhocDocumentNumber" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                                    <br>
                                                                    <asp:RequiredFieldValidator ID="rfvAdhocDocumentNumber" runat="server" Display="Dynamic"
                                                                        ValidationGroup="vgAdhocReceipts" ControlToValidate="rtbAdhocDocumentNumber" ErrorMessage="Please enter Document#"
                                                                        ForeColor="Red"></asp:RequiredFieldValidator>
                                                                </div>
                                                            </EditItemTemplate>
                                                            <ClientItemTemplate>
                                                            #= document_num  #
                                                            </ClientItemTemplate>
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="false"
                                                                Width="180px" />
                                                            <ItemStyle VerticalAlign="Top" Width="180px" Wrap="false" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn HeaderText="Memo" DataField="memo" AutoPostBackOnFilter="true" UniqueName="memo"
                                                            FilterControlWidth="70%" SortExpression="memo" CurrentFilterFunction="StartsWith">
                                                            <EditItemTemplate>
                                                                <telerik:RadTextBox ID="rtbAdhocmemo" MaxLength="4000" runat="server" Width="280px"
                                                                    ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="return rtbAdhocmemo_onkeyDown(this, event);" TabIndex="24">
                                                                </telerik:RadTextBox>
                                                            </EditItemTemplate>
                                                            <ClientItemTemplate>
                                                                 #= memo   #
                                                            </ClientItemTemplate>
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                                Width="300px" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="300px" Wrap="true" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" ConfirmTextFormatString="Are you sure you want to delete this Group - {0}?"
                                                            ConfirmTextFields="grp_num" UniqueName="DeleteReceipt">
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="40px" Wrap="True" />
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="40px" Wrap="True" />
                                                        </telerik:GridButtonColumn>
                                                    </Columns>
                                                </MasterTableView>
                                            </telerik:RadGrid>
                                            <asp:HiddenField ID="hfRecBatchId" runat="server" />
                                            <telerik:RadListBox ID="rlbAdhocReceipts" runat="server" Style="display: none;">
                                            </telerik:RadListBox>
                                        </td>
                                    </tr>
                                </table>
                                <table>
                                    <tr>
                                        <td>
                                            <asp:Label ID="lblAdhocDefault" runat="server" Text="Default">
                                            </asp:Label>
                                            <telerik:RadComboBox ID="rcbAdhocDefault" runat="server" MarkFirstMatch="true" Filter="StartsWith"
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
                            <telerik:RadPageView ID="rpvApplyReceipt" runat="server">
                                <table id="tblAdhocApplyReceipts" runat="server" width="100%" style="table-layout: fixed;">
                                    <tr>
                                        <td style="width: 55px;">
                                            <asp:Label ID="lblGrpNum" Text="Group #" runat="server"></asp:Label>
                                        </td>
                                        <td style="width: 170px;">
                                            <UC:ucGroupForGrid ID="ucGroupForGrid" runat="server" Visible="true" />
                                        </td>
                                        <td style="width: 80px;">
                                            <asp:Label ID="lblGroupName" Text="Group Name" runat="server" />
                                        </td>
                                        <td>
                                            <telerik:RadTextBox ID="rtbName" runat="server" ReadOnly="true" Width="300px"
                                                onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                                            </telerik:RadTextBox>
                                        </td>
                                    </tr>
                                </table>
                                <table>
                                    <tr>
                                        <td rowspan="2" valign="top">
                                            <asp:ImageButton ID="imgAdhocSearchInvoice" runat="server" ImageUrl="~/Picture/FindImage.jpg" ToolTip="Search Receipts" Width="20px"
                                                Height="20px" OnClientClick="return imgSearchAdhocInvoice_OnClientClick(this)" />
                                        </td>
                                        <td style="white-space: nowrap;">
                                            <asp:Label ID="lblAppDocNum" runat="server" Text="Document #"></asp:Label>
                                        </td>
                                        <td>
                                            <telerik:RadTextBox ID="rtbAppDocNum" runat="server" ReadOnly="true" Width="90px"
                                                onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                                            </telerik:RadTextBox>
                                        </td>
                                        <td>
                                            <asp:Label ID="lblAppDate" runat="server" Text="Date"></asp:Label>
                                        </td>
                                        <td>
                                            <telerik:RadTextBox ID="rtbAppDate" runat="server" ReadOnly="true" Width="75px"
                                                onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                                            </telerik:RadTextBox>
                                        </td>
                                        <td width="5px"></td>
                                        <td style="white-space: nowrap;">
                                            <asp:Label ID="lblAppDocType" runat="server" Text="Document Type"></asp:Label>
                                        </td>
                                        <td>
                                            <telerik:RadTextBox ID="rtbAppDocType" runat="server" ReadOnly="true" Width="90px"
                                                onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                                            </telerik:RadTextBox>
                                        </td>
                                        <td style="white-space: nowrap;">
                                            <asp:Label ID="lblAppAmount" runat="server" Text="Received ">
                                            </asp:Label>
                                        </td>
                                        <td>
                                            <telerik:RadTextBox ID="rtbAppAmount" runat="server" ReadOnly="true" Width="90px" EnabledStyle-HorizontalAlign="Right"
                                                onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                                            </telerik:RadTextBox>
                                        </td>
                                        <td style="white-space: nowrap;">
                                            <asp:Label ID="lblAppOpenAmount" runat="server" Text="Open">
                                            </asp:Label>
                                        </td>
                                        <td>
                                            <telerik:RadTextBox ID="rtbAppOpenAmount" runat="server" ReadOnly="true" Width="90px"
                                                EnabledStyle-HorizontalAlign="Right"
                                                ClientEvents-OnMouseOver="rtbOpenAmount_OnMouseOver" ClientEvents-OnMouseOut="rtbOpenAmount_OnMouseOut"
                                                onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                                            </telerik:RadTextBox>
                                        </td>
                                        <td style="white-space: nowrap;">
                                            <asp:Label ID="lblAdppAppliedAmount" runat="server" Text="Applied ">
                                            </asp:Label>
                                        </td>
                                        <td>
                                            <telerik:RadTextBox ID="rtbAppAppliedAmount" runat="server" ReadOnly="true" Width="90px"
                                                EnabledStyle-HorizontalAlign="Right" onkeydown="PreventBackSpaceTemp(this, event);"
                                                ClientEvents-OnMouseOver="rtbAppliedAmount_OnMouseOver" ClientEvents-OnMouseOut="rtbAppliedAmount_OnMouseOut"
                                                ClientEvents-OnKeyPress="RestrictEnterKey">
                                            </telerik:RadTextBox>
                                        </td>
                                    </tr>
                                </table>
                                <table id="tblAdhocInvoiceApply" runat="server" width="100%" style="table-layout: fixed">
                                    <tr>
                                        <td id="tdAdhocApplyInvoiceReceipt" runat="server" width="100%">
                                            <telerik:RadGrid ID="rgAdhocApply" runat="server" AllowFilteringByColumn="false" AllowSorting="false" Width="100%" PageSize="100" AutoGenerateColumns="false">
                                                <ClientSettings>
                                                    <Selecting AllowRowSelect="true"></Selecting>
                                                    <Scrolling AllowScroll="true" UseStaticHeaders="true"
                                                        FrozenColumnsCount="6" />
                                                    <ClientEvents OnGridCreated="rgAdhocApply_OnGridCreated" OnCommand="rgAdhocApply_OnCommand"
                                                        OnRowDataBound="rgAdhocApply_OnRowDataBound" />
                                                </ClientSettings>
                                                <MasterTableView AllowMultiColumnSorting="true" CommandItemDisplay="Top" TableLayout="Fixed" ClientDataKeyNames="adh_inv_hdr_id,adh_inv_det_id">
                                                    <NoRecordsTemplate>
                                                        No records to display.
                                                    </NoRecordsTemplate>
                                                    <CommandItemTemplate>
                                                        <table width="100%">
                                                            <tr>
                                                                <td style="width: 20px">
                                                                    <asp:ImageButton ID="ibSaveChanges" runat="server" TabIndex="1" ImageUrl="~\Picture\Save.gif" ToolTip="Save Changes"
                                                                        OnClientClick="return imgSaveChanges_OnClientClick(this)" />
                                                                </td>
                                                                <td style="width: 75px">
                                                                    <asp:LinkButton ID="lbSaveChanges" runat="server" TabIndex="2" Text="Save Changes"
                                                                        OnClientClick="return imgSaveChanges_OnClientClick(this)" ToolTip="Save Changes" />

                                                                </td>
                                                                <td style="width: 20px">
                                                                    <asp:ImageButton ID="imgCancelChanges" runat="server" ImageUrl="~\Picture\Cancel.gif" ToolTip="Cancel Changes"
                                                                        OnClientClick="return imgCancelChanges_OnClientClick(this)" TabIndex="3" />

                                                                </td>
                                                                <td style="white-space: nowrap;">
                                                                    <asp:LinkButton ID="lbCancelChanges" runat="server" Text="Cancel Changes" TabIndex="4"
                                                                        OnClientClick="return imgCancelChanges_OnClientClick(this)" ToolTip="Cancel Changes"></asp:LinkButton>

                                                                </td>
                                                                <td style="width: 20px" align="right">
                                                                    <asp:ImageButton ID="ibRefreshReceiptsHdr" runat="server" ToolTip="Refresh" ImageUrl="~\Picture\Refresh.png"
                                                                        OnClientClick=" return ibRefreshReceiptsHdr_OnClientClick(this)" />
                                                                </td>
                                                            </tr>
                                                        </table>
                                                    </CommandItemTemplate>
                                                    <Columns>
                                                        <telerik:GridBoundColumn HeaderText="Invoice #" DataField="adh_inv_hdr_id" CurrentFilterFunction="EqualTo" FilterControlWidth="100px" UniqueName="adh_inv_hdr_id">
                                                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" Width="120px" />
                                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Right" Wrap="false" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn HeaderText="Invoice Date" DataField="inv_date" CurrentFilterFunction="EqualTo" FilterControlWidth="100px" UniqueName="inv_date">
                                                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" Width="120px" />
                                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" Wrap="false" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn HeaderText="Description" DataField="description" CurrentFilterFunction="EqualTo" FilterControlWidth="100px" UniqueName="description">
                                                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" Width="180px" />
                                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" Wrap="true" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn HeaderText="Open Amount" DataField="open_amount" CurrentFilterFunction="EqualTo" FilterControlWidth="120px" UniqueName="open_amount">
                                                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" Width="140px" />
                                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Right" Wrap="false" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridTemplateColumn HeaderText="Applied Amount" DataField="applied_amount" AllowFiltering="false" UniqueName="applied_amount">
                                                            <ItemTemplate>
                                                                <telerik:RadNumericTextBox ID="rntbAdhocAppAmnt" runat="server" Width="140px"
                                                                    ClientEvents-OnValueChanging="rntbAdhocAppAmt_OnValueChanging" ClientEvents-OnValueChanged="rntbAdhocAppAmt_OnValueChanged" IncrementSettings-InterceptArrowKeys="false"
                                                                    IncrementSettings-InterceptMouseWheel="false" ClientEvents-OnKeyPress="RestrictEnterKey" MaxLength="14">
                                                                    <EnabledStyle CssClass="RightAlign" />
                                                                </telerik:RadNumericTextBox>
                                                                <asp:HiddenField ID="hfInvOpenAmt" runat="server" Value="0" />
                                                                <asp:HiddenField ID="hfInvAppAmt" runat="server" Value="0" />
                                                                <asp:HiddenField ID="hfwriteoffAmt" runat="server" Value="0" />
                                                                <asp:HiddenField ID="hfWriteoffMemo" runat="server" />
                                                            </ItemTemplate>
                                                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" Width="160px" />

                                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Right" Wrap="false" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn HeaderText="Writeoff Amount" DataField="writeoff_amount" AllowFiltering="false"
                                                            UniqueName="writeoff_amount">
                                                            <ItemTemplate>
                                                                <telerik:RadNumericTextBox ID="rntbAdhocWriteoffAmnt" runat="server" Width="140px" ClientEvents-OnValueChanged="rntbAdhocWriteoffAmt_OnValueChanged"
                                                                    ClientEvents-OnValueChanging="rntbAdhocWriteoffAmt_OnValueChanging" ClientEvents-OnKeyPress="RestrictEnterKey" IncrementSettings-InterceptArrowKeys="false"
                                                                    IncrementSettings-InterceptMouseWheel="false" MaxLength="14">
                                                                    <EnabledStyle CssClass="RightAlign" />
                                                                </telerik:RadNumericTextBox>
                                                            </ItemTemplate>
                                                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" Width="160px" />
                                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Right" Wrap="false" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn HeaderText="Memo" DataField="writeoff_memo" AllowFiltering="false" UniqueName="writeoff_memo">
                                                            <ItemTemplate>
                                                                <telerik:RadTextBox ID="rtbWriteoffMemo" runat="server" Width="300px" ClientEvents-OnKeyPress="RestrictEnterKey" MaxLength="250" ClientEvents-OnValueChanged="rtbWriteoffMemo_OnValueChanged" ClientEvents-OnBlur="rtbWriteoffMemo_OnBlur">                                                                    
                                                                </telerik:RadTextBox>
                                                            </ItemTemplate>
                                                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" Width="320px" />
                                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" Wrap="false" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridBoundColumn HeaderText="Balance Amount" DataField="balance_amount" CurrentFilterFunction="EqualTo" FilterControlWidth="100px" UniqueName="balance_amount">
                                                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" Width="120px" />
                                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Right" Wrap="false" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn HeaderText="Invoice Amount" DataField="amount" CurrentFilterFunction="EqualTo" FilterControlWidth="100px" UniqueName="amount">
                                                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" Width="120px" />
                                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Right" Wrap="false" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn HeaderText="Invoice Memo" DataField="memo" CurrentFilterFunction="EqualTo" FilterControlWidth="100px" UniqueName="memo">
                                                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" Width="220px" />
                                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" Wrap="true" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn HeaderText="Company Name" DataField="company_name" CurrentFilterFunction="EqualTo" FilterControlWidth="100px" UniqueName="company_name">
                                                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" Width="160px" />
                                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" Wrap="true" />
                                                        </telerik:GridBoundColumn>
                                                    </Columns>
                                                </MasterTableView>
                                            </telerik:RadGrid>
                                            <asp:HiddenField ID="hfRecOpenAmt" runat="server" Value="0" />
                                            <asp:HiddenField ID="hfRecAppAmt" runat="server" Value="0" />
                                            <asp:HiddenField ID="hfRecId" runat="server" Value="0" />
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
                                                        <UC:ucGroupForGrid ID="ucQuryRecGroupForGrid" runat="server" />
                                                    </td>
                                                    <td width="10px"></td>
                                                    <td style="white-space: nowrap;">
                                                        <asp:Label ID="lblActivename" Text="Group Name" runat="server" />
                                                    </td>
                                                    <td width="10px"></td>
                                                    <td>
                                                        <telerik:RadTextBox ID="rtbGrpName" runat="server" ReadOnly="true" Width="300px">
                                                        </telerik:RadTextBox>
                                                    </td>
                                                    <td align="center">
                                                        <asp:Label ID="lblBatDate" runat="server" Text="Batch Date">
                                                        </asp:Label>
                                                    </td>
                                                    <td valign="top" style="width: 100px">
                                                        <telerik:RadDatePicker ID="rdpBatDate" runat="server" Width="100px">
                                                            <DateInput ID="diBatDate" runat="server" DateFormat="MM-dd-yyyy">
                                                            </DateInput>
                                                        </telerik:RadDatePicker>
                                                        <asp:Label ID="lblAdhBatDate" runat="server" Text="" ForeColor="Red"></asp:Label>
                                                    </td>
                                                    <td style="width: 120px" align="center">
                                                        <telerik:RadButton ID="rbGetRec" runat="server" Text="Get Receipts" Style="text-align: center"
                                                            ToolTip="Get Receipts" AutoPostBack="false" OnClientClicking="rbGetRec_OnClientClicking">
                                                        </telerik:RadButton>
                                                    </td>
                                                </tr>
                                            </table>
                                            <table id="tblAdhInvQueryReceipt" width="100%" runat="server">
                                                <tr>
                                                    <td>
                                                        <telerik:RadGrid ID="rgAdhInvQueryReceipt" runat="server" AllowSorting="true" AllowMultiColumnSorting="true"
                                                            AllowFilteringByColumn="true" AllowPaging="true" PagerStyle-AlwaysVisible="true"
                                                            PageSize="50" OnKeyDown="rgAdhInvReceiptQuery_OnkeyDown(this, event);">
                                                            <ClientSettings Selecting-AllowRowSelect="true">
                                                                <ClientEvents OnGridCreated="rgAdhInvQueryReceipt_OnGridCreated" OnCommand="rgAdhInvQueryReceipt_OnCommand"
                                                                  OnRowDataBound="rgAdhInvQueryReceipt_OnRowDataBound" OnRowSelected="rgAdhInvQueryReceipt_OnRowSelected" />
                                                                <Scrolling AllowScroll="true" UseStaticHeaders="true"/>
                                                            </ClientSettings>
                                                            <MasterTableView AutoGenerateColumns="False" CommandItemDisplay="Top" AllowMultiColumnSorting="true"
                                                                ClientDataKeyNames="adh_rec_id, document_num">
                                                                <NoRecordsTemplate>
                                                                    <center>
                                                                        No Receipt records to display
                                                                    </center>
                                                                </NoRecordsTemplate>
                                                                <CommandItemTemplate>
                                                                    <table width="100%">
                                                                        <tr>
                                                                            <td style="white-space: nowrap; width: 50px;">
                                                                                <asp:Label ID="lblAdhInvReceipts" runat="server" Text="Receipts" />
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
                                                                    <telerik:GridTemplateColumn HeaderText="" ItemStyle-VerticalAlign="Top" Display="true" AllowFiltering="false"
                                                                        AllowSorting="false" UniqueName="ATTACHMENT">
                                                                        <ItemTemplate>
                                                                            <asp:ImageButton ID="imgAttach" runat="server" ToolTip="Attachment" ImageUrl="~/Picture/paper_clip.png"
                                                                                Width="18px" Height="18px" OnClientClick="return imgAttach_OnClientClick(this,'QueryReceipt');" />
                                                                        </ItemTemplate>
                                                                        <HeaderStyle Width="20px"></HeaderStyle>
                                                                        <ItemStyle HorizontalAlign="Center" Width="20px" VerticalAlign="Top" />
                                                                    </telerik:GridTemplateColumn>
                                                                    <telerik:GridBoundColumn HeaderText="Group #" DataField="grp_num" CurrentFilterFunction="StartsWith"
                                                                        FilterControlWidth="70px" UniqueName="grp_num" FilterControlAltText="Filter grp_num column" SortExpression="grp_num"
                                                                        AutoPostBackOnFilter="true">
                                                                        <HeaderStyle Font-Bold="true" VerticalAlign="Top" HorizontalAlign="Center" Width="40px" />
                                                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" Wrap="true" Width="40px" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn HeaderText="Group name" DataField="name" CurrentFilterFunction="StartsWith"
                                                                        FilterControlWidth="280px" UniqueName="name" FilterControlAltText="Filter name column" SortExpression="name"
                                                                        AutoPostBackOnFilter="true">
                                                                        <HeaderStyle Font-Bold="true" VerticalAlign="Top" HorizontalAlign="Center" Width="110px" />
                                                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" Wrap="true" Width="110px" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn HeaderText="ReceiptID" AutoPostBackOnFilter="true" DataField="adh_rec_id"
                                                                        SortExpression="adh_rec_id" UniqueName="adh_rec_id" FilterControlAltText="Filter ReceiptID column" Display="false">
                                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="False"
                                                                            Width="0px" />
                                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="0px" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn HeaderText="Document #" FilterControlWidth="80px" CurrentFilterFunction="StartsWith"
                                                                        AutoPostBackOnFilter="true" DataField="document_num" SortExpression="document_num" UniqueName="document_num"
                                                                        FilterControlAltText="Filter document_num column">
                                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="False"
                                                                            Width="45px" />
                                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="45px" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn HeaderText="Date" DataField="batch_date" SortExpression="batch_date" UniqueName="batch_date"
                                                                        AutoPostBackOnFilter="true" FilterControlWidth="240px" CurrentFilterFunction="EqualTo" FilterControlAltText="Filter batch_date column">
                                                                        <FilterTemplate>
                                                                            <telerik:RadDatePicker ID="rdpBatchDate" runat="server" Width="90px" MinDate="01-01-1990"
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
                                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="40px" />
                                                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" Wrap="false" Width="40px" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn HeaderText="Document Type" DataField="payment_type" SortExpression="payment_type"
                                                                        UniqueName="payment_type" AllowSorting="true" AutoPostBackOnFilter="false" FilterControlAltText="Filter payment_type column"
                                                                        FilterControlWidth="110px" CurrentFilterFunction="StartsWith">
                                                                        <FilterTemplate>
                                                                            <telerik:RadComboBox ID="rcbDocumentType" runat="server" Width="80px" TabIndex="3"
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
                                                                                        var tableView = $find("<%# TryCast(Container, GridItem).OwnerTableView.ClientID %>");
                                                                                        if (args.get_item().get_value() == "All")
                                                                                            tableView.filter("payment_type", args.get_item().get_value(), "NoFilter");
                                                                                        else
                                                                                            tableView.filter("payment_type", args.get_item().get_value(), "EqualTo");
                                                                                    }

                                                                                </script>
                                                                            </telerik:RadScriptBlock>
                                                                        </FilterTemplate>
                                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                                            Width="40px" />
                                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="40px" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn DataType="System.Decimal" HeaderText="Received Amount" DataField="amount"
                                                                        FilterControlAltText="Filter amount column" SortExpression="amount" UniqueName="amount" FilterControlWidth="80px"
                                                                        AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo">
                                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="True"
                                                                            Width="50px" />
                                                                        <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="50px" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn DataType="System.Decimal" HeaderText="Open Amount" DataField="open_amount"
                                                                        FilterControlAltText="Filter open_amount column" SortExpression="open_amount" UniqueName="open_amount"
                                                                        FilterControlWidth="80px" AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo">
                                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="True"
                                                                            Width="50px" />
                                                                        <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="50px" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn DataType="System.Decimal" HeaderText="Applied Amount" DataField="applied_amount"
                                                                        FilterControlAltText="Filter applied_amount column" SortExpression="applied_amount" UniqueName="applied_amount"
                                                                        FilterControlWidth="80px" AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo">
                                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="True"
                                                                            Width="50px" />
                                                                        <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="50px" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn HeaderText="Company Name" DataField="company_name" CurrentFilterFunction="StartsWith"
                                                                        FilterControlWidth="180px" UniqueName="company_name" FilterControlAltText="Filter company_name column"
                                                                        AutoPostBackOnFilter="true">
                                                                        <HeaderStyle Font-Bold="true" VerticalAlign="Top" HorizontalAlign="Center" Width="80px" />
                                                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" Wrap="true" Width="80px" />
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
                                            <table id="tblAdhAppliedInv" width="100%" runat="server">
                                                <tr>
                                                    <td>
                                                        <telerik:RadGrid ID="rgAdhAppiedInvQuery" runat="server" GridLines="None" AllowMultiColumnSorting="true" PageSize="50"
                                                            GroupPanelPosition="Top" AllowFilteringByColumn="true" AllowSorting="true" Width="100%" AllowPaging="true" PagerStyle-AlwaysVisible="true"
                                                            OnkeyDown="rgAdhAppiedInvQuery_OnkeyDown(this, event);">
                                                            <ClientSettings Selecting-AllowRowSelect="true">
                                                                <ClientEvents OnGridCreated="rgAdhAppiedInvQuery_OnGridCreated" OnCommand="rgAdhAppiedInvQuery_OnCommand" OnRowDataBound="rgAdhAppiedInvQuery_OnRowDataBound"/>
                                                                <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                                            </ClientSettings>
                                                            <MasterTableView AutoGenerateColumns="False" CommandItemDisplay="Top" AllowMultiColumnSorting="true" Width="100%"
                                                                ClientDataKeyNames="adh_rec_id, adh_inv_hdr_id">
                                                                <NoRecordsTemplate>
                                                                    <center>
                                                                        No Applied Invoice records to display.</center>
                                                                </NoRecordsTemplate>
                                                                <CommandItemTemplate>
                                                                    <table width="100%">
                                                                        <tr>
                                                                            <td style="white-space: nowrap; width: 10px;">
                                                                                <asp:Label ID="lblAdhAppliedInvoice" runat="server" Text="Applied Invoices" />
                                                                            </td>
                                                                            <td align="center" style="white-space: nowrap;">
                                                                                <asp:LinkButton ID="lnkGetAppliedInvoices" runat="server" Text="Get Applied Invoices (F8)" CommandName="Rebind"
                                                                                    OnClientClick="return lnkGetAdhAppliedInvoices_OnClientClicking(this);">
                                                                                </asp:LinkButton>
                                                                            </td>
                                                                            <td align="right" style="white-space: nowrap; width: 70px;">
                                                                                <asp:LinkButton ID="lnkAdhAppClearFilter" runat="server" Text="Clear Filter"
                                                                                    OnClientClick="return lnkAdhAppClearFilter_OnClientClick(this);">
                                                                                </asp:LinkButton>
                                                                            </td>
                                                                            <td align="right" style="white-space: nowrap; width: 63px;">
                                                                                <asp:LinkButton ID="lnkAdhAppShowHideFilter" runat="server" Text="Show Filter"
                                                                                    OnClientClick="return lnkAdhAppShowHideFilter_OnClientClick(this);">
                                                                                </asp:LinkButton>
                                                                            </td>
                                                                            <td align="right" width="20px" style="white-space: nowrap;">
                                                                                <asp:ImageButton ID="imgAdhRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                                    Width="18px" Height="18px" ToolTip="Refresh" OnClientClick="return imgAdhAppRefresh_OnClientClick(this);" />
                                                                            </td>
                                                                        </tr>
                                                                    </table>
                                                                </CommandItemTemplate>
                                                                <Columns>
                                                                    <telerik:GridTemplateColumn HeaderText="" ItemStyle-VerticalAlign="Top" Display="true" AllowFiltering="false"
                                                                        AllowSorting="false" UniqueName="ATTACHMENT">
                                                                        <ItemTemplate>
                                                                            <asp:ImageButton ID="imgInvoiceAttach" runat="server" ToolTip="Attachment" ImageUrl="~/Picture/paper_clip.png"
                                                                                Width="18px" Height="18px" OnClientClick="return imgGenInvoiceAttach_OnClientClick(this)" />
                                                                        </ItemTemplate>
                                                                        <HeaderStyle Width="7px"></HeaderStyle>
                                                                        <ItemStyle HorizontalAlign="Center" Width="7px" VerticalAlign="Top" />
                                                                    </telerik:GridTemplateColumn>
                                                                    <telerik:GridBoundColumn HeaderText="Invoice #" DataField="adh_inv_hdr_id" FilterControlWidth="65px"
                                                                        SortExpression="adh_inv_hdr_id" UniqueName="adh_inv_hdr_id" CurrentFilterFunction="EqualTo"
                                                                        AutoPostBackOnFilter="true" FilterControlAltText="Filter adh_inv_hdr_id column">
                                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="False"
                                                                            Width="20px" />
                                                                        <ItemStyle HorizontalAlign="right" VerticalAlign="Top" Width="20px" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn DataType="System.Decimal" HeaderText="Description" DataField="description"
                                                                        UniqueName="description" SortExpression="description" FilterControlWidth="215px"
                                                                        FilterControlAltText="Filter description column" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                                        <HeaderStyle Font-Bold="True" VerticalAlign="Top" HorizontalAlign="Center" Width="50px" />
                                                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" Width="50px" Wrap="true" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn HeaderText="Applied Date" DataField="last_update_date" UniqueName="last_update_date"
                                                                        SortExpression="last_update_date" FilterControlWidth="70px" CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true"
                                                                        FilterControlAltText="Filter last_update_date column">
                                                                        <FilterTemplate>
                                                                            <telerik:RadDatePicker ID="rdpAppliedDate" runat="server" Width="100px" MinDate="01-01-1990"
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
                                                                        <HeaderStyle Font-Bold="True" VerticalAlign="Top" HorizontalAlign="Center" Width="25px" />
                                                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" Wrap="false" Width="25px" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn DataType="System.Decimal" HeaderText="Invoice Amount" DataField="amount"
                                                                        SortExpression="amount" UniqueName="amount" FilterControlWidth="75px" AutoPostBackOnFilter="true"
                                                                        CurrentFilterFunction="EqualTo">
                                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="True"
                                                                            Width="25px" />
                                                                        <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="25px" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn DataType="System.Decimal" HeaderText="Applied Amount" DataField="applied_amount"
                                                                        FilterControlAltText="Filter applied_amount column" SortExpression="applied_amount" UniqueName="applied_amount"
                                                                        FilterControlWidth="75px" AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo">
                                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="True"
                                                                            Width="25px" />
                                                                        <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="25px" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn DataType="System.Decimal" HeaderText="Open Amount" DataField="open_amount"
                                                                        SortExpression="open_amount" UniqueName="open_amount" FilterControlAltText="Filter open_amount column"
                                                                        FilterControlWidth="75px" AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo">
                                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="True"
                                                                            Width="25px" />
                                                                        <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="25px" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn DataType="System.Decimal" HeaderText="Writeoff Amount" DataField="writeoff_amount"
                                                                        SortExpression="writeoff_amount" UniqueName="writeoff_amount" FilterControlAltText="Filter writeoff_amount column"
                                                                        FilterControlWidth="75px" AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo">
                                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="True"
                                                                            Width="25px" />
                                                                        <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="25px" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn DataType="System.Decimal" HeaderText="Memo" DataField="writeoff_memo"
                                                                        SortExpression="writeoff_memo" UniqueName="writeoff_memo" FilterControlAltText="Filter writeoff_memo column"
                                                                        FilterControlWidth="195px" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="False"
                                                                            Width="45px" />
                                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="45px" Wrap="true" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn HeaderText="Company Name" DataField="company_name" CurrentFilterFunction="StartsWith"
                                                                        FilterControlWidth="165px" UniqueName="company_name" FilterControlAltText="Filter company_name column"
                                                                        AutoPostBackOnFilter="true">
                                                                        <HeaderStyle Font-Bold="true" VerticalAlign="Top" HorizontalAlign="Center" Width="45px" />
                                                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" Wrap="true" Width="45px" />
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
                                                        <UC:ucGroupForGrid ID="ucAdhGroupForGrid" runat="server" />
                                                    </td>
                                                    <td width="10px"></td>
                                                    <td style="white-space: nowrap;">
                                                        <asp:Label ID="lblActName" Text="Group Name" runat="server" />
                                                    </td>
                                                    <td width="5px"></td>
                                                    <td width="150px">
                                                        <telerik:RadTextBox ID="rtbActGrpName" runat="server" ReadOnly="true" Width="300px">
                                                        </telerik:RadTextBox>
                                                    </td>
                                                    <td width="5px"></td>
                                                    <td align="center">
                                                        <asp:Label ID="lblInvDate" runat="server" Text="Invoice Date">
                                                        </asp:Label>
                                                    </td>
                                                    <td valign="top" style="width: 100px">
                                                        <telerik:RadDatePicker ID="rdpInvoiceDate" runat="server" Width="100px">
                                                            <DateInput ID="diInvDate" runat="server" DateFormat="MM-dd-yyyy">
                                                            </DateInput>
                                                        </telerik:RadDatePicker>
                                                        <asp:Label ID="lblAdhInvDate" runat="server" Text="" ForeColor="Red"></asp:Label>
                                                    </td>
                                                    <td style="width: 120px" align="center">
                                                        <telerik:RadButton ID="rbGetInv" runat="server" Text="Get Invoices" Style="text-align: center"
                                                            ToolTip="Get Invoices" AutoPostBack="false" OnClientClicking="rbGetInv_OnClientClicking">
                                                        </telerik:RadButton>
                                                    </td>
                                                </tr>
                                            </table>
                                            <table width="100%" runat="server" style="table-layout: fixed">
                                                <tr>
                                                    <td>
                                                        <telerik:RadGrid ID="rgAdhQuryInvAppliedHdr" runat="server" Width="100%" GroupPanelPosition="Top" 
                                                            AllowSorting="true" AllowMultiColumnSorting="true" AllowFilteringByColumn="true" GridLines="None"
                                                            PagerStyle-AlwaysVisible="true" AllowPaging="true" PageSize="50" AllowMultiRowSelection="false"
                                                            OnkeyDown="rgAdhQuryInvAppliedHdr_OnkeyDown(this, event);">
                                                            <ClientSettings Selecting-AllowRowSelect="true" EnablePostBackOnRowClick="false">
                                                                <ClientEvents OnGridCreated="rgAdhQuryInvAppliedHdr_OnGridCreated" OnCommand="rgAdhQuryInvAppliedHdr_OnCommand"
                                                                    OnRowSelected="rgAdhQuryInvAppliedHdr_OnRowSelected" />
                                                                <Scrolling AllowScroll="true" UseStaticHeaders="true" FrozenColumnsCount="6"/>
                                                            </ClientSettings>
                                                            <MasterTableView AutoGenerateColumns="False" CommandItemDisplay="Top" AllowMultiColumnSorting="true"
                                                                ClientDataKeyNames="adh_inv_hdr_id, inv_date">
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
                                                                                <asp:LinkButton ID="lnkGetQuryInvHdrRecord" runat="server" Text="Get Invoices (F8)"
                                                                                    AutoPostBack="true" ToolTip="Get Invoices (F8)"
                                                                                    OnClientClick="return lnkGetQuryInvHdrRecord_OnClientClick(this)">
                                                                                </asp:LinkButton>
                                                                            </td>
                                                                            <td align="right" width="10px" valign="top" style="white-space: nowrap; height: 12px">
                                                                                <asp:CheckBox ID="cbQuryInvShowAll" runat="server" AutoPostBack="false"
                                                                                    onclick="return cbQuryInvShowAll_onclick(this);" />
                                                                            </td>
                                                                            <td align="right" width="45px" style="white-space: nowrap;">
                                                                                <asp:Label ID="lblShowAll" runat="server" Text="Show Cancelled Invoices" SkinID="NoBold"></asp:Label>
                                                                            </td>
                                                                            <td align="right" style="white-space: nowrap; width: 80px;">
                                                                                <asp:LinkButton ID="lnkQryInvHdrClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                                                    OnClientClick="return lnkQryInvHdrClearFilter_OnClientClick(this);">                                                                                   
                                                                                </asp:LinkButton>
                                                                            </td>
                                                                            <td align="right" style="white-space: nowrap; width: 63px;">
                                                                                <asp:LinkButton ID="lnkQryInvHdrShowHideFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"
                                                                                    OnClientClick="return lnkQryInvHdrShowHideFilter_OnClientClick(this);">                                                                                   
                                                                                </asp:LinkButton>
                                                                            </td>
                                                                            <td align="right" width="25px" style="white-space: nowrap;">
                                                                                <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png" Width="18px" Height="18px"
                                                                                    ToolTip="Refresh" CommandName="RebindGrid" OnClientClick="return imgQryInvHdrRefresh_OnClientClick(this);" />
                                                                            </td>
                                                                        </tr>
                                                                    </table>
                                                                </CommandItemTemplate>
                                                                <Columns>
                                                                    <telerik:GridTemplateColumn HeaderText="" ItemStyle-VerticalAlign="Top" Display="true" AllowFiltering="false"
                                                                        AllowSorting="false" UniqueName="ATTACHMENT">
                                                                        <ItemTemplate>
                                                                            <asp:ImageButton ID="imgBtnAttach" runat="server" ToolTip="Attachment" ImageUrl="~/Picture/paper_clip.png"
                                                                                Width="18px" Height="18px" OnClientClick="return imgInvoiceAttach_OnClientClick(this)" />
                                                                        </ItemTemplate>
                                                                        <HeaderStyle Width="30px"></HeaderStyle>
                                                                        <ItemStyle HorizontalAlign="Center" Width="30px" VerticalAlign="Top" />
                                                                    </telerik:GridTemplateColumn>
                                                                    <telerik:GridTemplateColumn AllowFiltering="false">
                                                                        <ItemTemplate>
                                                                            <asp:LinkButton ID="lnkAdhView" runat="server" Text="View" ForeColor="Blue"
                                                                                OnClientClick="return lnkAdhView_OnClientClick(this)">
                                                                            </asp:LinkButton>
                                                                        </ItemTemplate>
                                                                        <HeaderStyle Width="40px" HorizontalAlign="Center" />
                                                                        <ItemStyle Width="40px" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" />
                                                                    </telerik:GridTemplateColumn>
                                                                    <telerik:GridTemplateColumn AllowFiltering="false" UniqueName="Export">
                                                                        <ItemTemplate>
                                                                            <asp:LinkButton ID="lnkAdhDetails" runat="server" Text="Details" ForeColor="Blue"
                                                                                OnClientClick="return lnkAdhDetails_OnClientClick(this)">
                                                                            </asp:LinkButton>
                                                                        </ItemTemplate>
                                                                        <HeaderStyle Width="50px" HorizontalAlign="Center" />
                                                                        <ItemStyle Width="50px" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" />
                                                                    </telerik:GridTemplateColumn>
                                                                    <telerik:GridBoundColumn HeaderText="Group #" DataField="grp_num" CurrentFilterFunction="StartsWith"
                                                                        FilterControlWidth="90px" UniqueName="grp_num" FilterControlAltText="Filter grp_num column" SortExpression="grp_num"
                                                                        AutoPostBackOnFilter="true">
                                                                        <HeaderStyle Font-Bold="true" VerticalAlign="Top" HorizontalAlign="Center" Width="150px" />
                                                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" Wrap="true" Width="150px" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn HeaderText="Group name" DataField="name" CurrentFilterFunction="StartsWith"
                                                                        FilterControlWidth="180px" UniqueName="name" FilterControlAltText="Filter name column" SortExpression="name"
                                                                        AutoPostBackOnFilter="true">
                                                                        <HeaderStyle Font-Bold="true" VerticalAlign="Top" HorizontalAlign="Center" Width="250px" />
                                                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" Wrap="true" Width="250px" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn HeaderText="Invoice #" DataField="adh_inv_hdr_id" UniqueName="adh_inv_hdr_id" SortExpression="adh_inv_hdr_id"
                                                                        AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo" FilterControlAltText="Filter adh_inv_hdr_id column"
                                                                        FilterControlWidth="70px">
                                                                        <HeaderStyle Font-Bold="True" VerticalAlign="Top" HorizontalAlign="Center" Width="120px" />
                                                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Right" Width="120px" Wrap="false" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn HeaderText="Invoice Date" DataField="inv_date" UniqueName="inv_date" SortExpression="inv_date"
                                                                        FilterControlWidth="240px" CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true" FilterControlAltText="Filter inv_date column">
                                                                        <FilterTemplate>
                                                                            <telerik:RadDatePicker ID="rdpInvDate" runat="server" Width="120px" MinDate="01-01-1990"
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
                                                                        <HeaderStyle Font-Bold="True" VerticalAlign="Top" HorizontalAlign="Center" Width="130px" />
                                                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" Wrap="false" Width="130px" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn DataType="System.Decimal" HeaderText="Invoice Amount" DataField="tot_amt"
                                                                        UniqueName="tot_amt" SortExpression="tot_amt" FilterControlWidth="70px"
                                                                        FilterControlAltText="Filter tot_amt column" CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true">
                                                                        <HeaderStyle Font-Bold="True" VerticalAlign="Top" HorizontalAlign="Center" Width="110px" />
                                                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Right" Width="110px" Wrap="false" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn DataType="System.Decimal" HeaderText="Open Amount" DataField="open_amount"
                                                                        UniqueName="open_amount" SortExpression="open_amount" FilterControlWidth="70px" FilterControlAltText="Filter open_amount column"
                                                                        AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo">
                                                                        <HeaderStyle Font-Bold="True" VerticalAlign="Top" HorizontalAlign="Center" Width="110px" />
                                                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Right" Width="110px" Wrap="false" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn HeaderText="Status" DataField="status" UniqueName="status" SortExpression="status"
                                                                        AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" FilterControlAltText="Filter status column"
                                                                        FilterControlWidth="110px">
                                                                        <FilterTemplate>
                                                                            <telerik:RadComboBox ID="rcbstatus" runat="server" Filter="StartsWith" AutoPostBack="false"
                                                                                MarkFirstMatch="true" OnClientSelectedIndexChanged="rcbstatus_OnClientSelectedIndexChanged"
                                                                                Width="130px" SelectedValue='<%# TryCast(Container, GridItem).OwnerTableView.GetColumn("status").CurrentFilterValue %>'>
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
                                                                                        var tableView = $find("<%# TryCast(Container, GridItem).OwnerTableView.ClientID %>");
                                                                                        if (args.get_item().get_value() == "ALL")
                                                                                            tableView.filter("status", args.get_item().get_value(), "NoFilter");
                                                                                        else
                                                                                            tableView.filter("status", args.get_item().get_value(), "EqualTo");
                                                                                    }
                                                                                </script>
                                                                            </telerik:RadScriptBlock>
                                                                        </FilterTemplate>
                                                                        <HeaderStyle Font-Bold="True" VerticalAlign="Top" HorizontalAlign="Center" Width="150px" />
                                                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" Width="150px" Wrap="false" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn HeaderText="Company Name" DataField="company_name" CurrentFilterFunction="StartsWith"
                                                                        FilterControlWidth="160px" UniqueName="company_name" FilterControlAltText="Filter company_name column"
                                                                        AutoPostBackOnFilter="true" SortExpression="company_name">
                                                                        <HeaderStyle Font-Bold="true" VerticalAlign="Top" HorizontalAlign="Center" Width="200px" />
                                                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" Wrap="true" Width="200px" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn HeaderText="Cancel Reason" DataField="cancel_reason" CurrentFilterFunction="StartsWith"
                                                                        FilterControlWidth="200px" UniqueName="cancel_reason" FilterControlAltText="Filter cancel_reason column"
                                                                        AutoPostBackOnFilter="true">
                                                                        <HeaderStyle Font-Bold="true" VerticalAlign="Top" HorizontalAlign="Center" Width="250px" />
                                                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" Wrap="true" Width="250px" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn HeaderText="Last Updated By" DataField="last_updated_by" CurrentFilterFunction="StartsWith"
                                                                        FilterControlWidth="150px" UniqueName="last_updated_by" FilterControlAltText="Filter last_updated_by column"
                                                                        AutoPostBackOnFilter="true">
                                                                        <HeaderStyle Font-Bold="true" VerticalAlign="Top" HorizontalAlign="Center" Width="190px" />
                                                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" Wrap="true" Width="190px" />
                                                                    </telerik:GridBoundColumn>
                                                                </Columns>
                                                            </MasterTableView>
                                                        </telerik:RadGrid>
                                                    </td>
                                                </tr>
                                                <tr>
                                                    <td>
                                                        <telerik:RadGrid ID="rgAdhQuryInvApplied" runat="server" Width="100%" GroupPanelPosition="Top"
                                                            AllowSorting="true" AllowMultiColumnSorting="true" AllowFilteringByColumn="true" GridLines="None"
                                                            PagerStyle-AlwaysVisible="true" AllowPaging="true" OnkeyDown="AdhQuryInvgridKeyDown(event);" PageSize="50" AllowMultiRowSelection="true">
                                                            <ClientSettings Selecting-AllowRowSelect="true" EnablePostBackOnRowClick="false">
                                                                <ClientEvents OnGridCreated="rgAdhQuryInvApplied_OnGridCreated" OnCommand="rgAdhQuryInvApplied_OnCommand"
                                                                    OnRowSelected="rgAdhQuryInvApplied_OnRowSelected" />
                                                                <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                                            </ClientSettings>
                                                            <MasterTableView AutoGenerateColumns="False" CommandItemDisplay="Top" AllowMultiColumnSorting="true"
                                                                ClientDataKeyNames="adh_inv_det_id, adh_inv_hdr_id">
                                                                <NoRecordsTemplate>
                                                                    <center>
                                                                        No Applied Invoice records to display.
                                                                    </center>
                                                                </NoRecordsTemplate>
                                                                <CommandItemTemplate>
                                                                    <table width="100%">
                                                                        <tr>
                                                                            <td style="white-space: nowrap; width: 205px;">
                                                                                <asp:Label ID="lblQueryInvoice" runat="server" Text="Invoice Details" />
                                                                            </td>
                                                                            <td style="padding-right: 168px; white-space: nowrap;" align="center">
                                                                                <asp:LinkButton ID="lnkGetQuryInvRecord" runat="server" Text="Get Invoice Details (F8)"
                                                                                    AutoPostBack="true" ToolTip="Get Invoice Details (F8)" OnClientClick="return lnkGetQuryInvRecord_OnClientClick(this)">
                                                                                </asp:LinkButton>
                                                                            </td>
                                                                            <td align="right" style="white-space: nowrap; width: 80px;">
                                                                                <asp:LinkButton ID="lnkQryInvClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                                                    OnClientClick="return lnkQryInvClearFilter_OnClientClick(this);">
                                                                                </asp:LinkButton>
                                                                            </td>
                                                                            <td align="right" style="white-space: nowrap; width: 63px;">
                                                                                <asp:LinkButton ID="lnkQryInvShowHideFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"
                                                                                    OnClientClick="return lnkQryInvShowHideFilter_OnClientClick(this);">
                                                                                </asp:LinkButton>
                                                                            </td>
                                                                            <td align="right" width="25px" style="white-space: nowrap;">
                                                                                <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png" Width="18px" Height="18px"
                                                                                    ToolTip="Refresh" CommandName="RebindGrid" OnClientClick="return imgQryInvRefresh_OnClientClick(this);" />
                                                                            </td>
                                                                        </tr>
                                                                    </table>
                                                                </CommandItemTemplate>
                                                                <Columns>
                                                                    <telerik:GridBoundColumn DataType="System.Decimal" HeaderText="Description" DataField="description"
                                                                        UniqueName="description" SortExpression="description" FilterControlWidth="210px"
                                                                        FilterControlAltText="Filter description column" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                                        <HeaderStyle Font-Bold="True" VerticalAlign="Top" HorizontalAlign="Center" Width="100px" />
                                                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" Width="100px" Wrap="true" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn DataType="System.Decimal" HeaderText="Invoice Amount" DataField="amount"
                                                                        UniqueName="amount" SortExpression="amount" FilterControlWidth="100px" FilterControlAltText="Filter amount column"
                                                                        AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo">
                                                                        <HeaderStyle Font-Bold="True" VerticalAlign="Top" HorizontalAlign="Center" Width="55px" />
                                                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Right" Width="55px" Wrap="false" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn DataType="System.Decimal" HeaderText="Open Amount" DataField="open_amount"
                                                                        UniqueName="open_amount" SortExpression="open_amount" FilterControlWidth="100px" FilterControlAltText="Filter open_amount column"
                                                                        AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo">
                                                                        <HeaderStyle Font-Bold="True" VerticalAlign="Top" HorizontalAlign="Center" Width="55px" />
                                                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Right" Width="55px" Wrap="false" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn DataType="System.Decimal" HeaderText="Applied Amount" DataField="applied_amount"
                                                                        UniqueName="applied_amount" SortExpression="applied_amount" FilterControlWidth="100px" FilterControlAltText="Filter applied_amount column"
                                                                        AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo">
                                                                        <HeaderStyle Font-Bold="True" VerticalAlign="Top" HorizontalAlign="Center" Width="55px" />
                                                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Right" Width="55px" Wrap="false" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn DataType="System.Decimal" HeaderText="Writeoff Amount" DataField="writeoff_amount"
                                                                        UniqueName="writeoff_amount" SortExpression="writeoff_amount" FilterControlWidth="100px" FilterControlAltText="Filter writeoff_amount column"
                                                                        CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true">
                                                                        <HeaderStyle Font-Bold="True" VerticalAlign="Top" HorizontalAlign="Center" Width="55px" />
                                                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Right" Width="55px" Wrap="false" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn DataType="System.Decimal" HeaderText="Memo" DataField="writeoff_memo"
                                                                        UniqueName="writeoff_memo" SortExpression="writeoff_memo" FilterControlWidth="100px" FilterControlAltText="Filter writeoff_memo column"
                                                                        CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                                        <HeaderStyle Font-Bold="True" VerticalAlign="Top" HorizontalAlign="Center" Width="55px" Wrap= "false"/>
                                                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" Width="55px" Wrap="true" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn HeaderText="Invoice Memo" DataField="memo" CurrentFilterFunction="StartsWith"
                                                                        FilterControlWidth="300px" UniqueName="memo" FilterControlAltText="Filter memo column"
                                                                        AutoPostBackOnFilter="true">
                                                                        <HeaderStyle Font-Bold="true" VerticalAlign="Top" HorizontalAlign="Center" Width="135px" />
                                                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" Wrap="true" Width="135px" />
                                                                    </telerik:GridBoundColumn>
                                                                </Columns>
                                                            </MasterTableView>
                                                        </telerik:RadGrid>
                                                    </td>
                                                </tr>
                                                <tr>
                                                    <td>
                                                        <telerik:RadGrid ID="rgAdhQuryInvReceipts" runat="server" Width="100%" GroupPanelPosition="Top" ResolvedRenderMode="classic"
                                                            AllowSorting="true" AllowMultiColumnSorting="true" AllowFilteringByColumn="true" AllowPaging="true" GridLines="None"
                                                            PagerStyle-AlwaysVisible="true" PageSize="50" OnkeyDown="RecgridKeyDown(event);">
                                                            <ClientSettings Selecting-AllowRowSelect="true" EnablePostBackOnRowClick="false">
                                                                <ClientEvents OnGridCreated="rgAdhQuryInvReceipts_OnGridCreated" OnCommand="rgAdhQuryInvReceipts_OnCommand" OnRowDataBound="rgAdhQuryInvReceipts_OnRowDataBound" />

                                                                <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                                            </ClientSettings>
                                                            <MasterTableView AutoGenerateColumns="False" CommandItemDisplay="Top" AllowMultiColumnSorting="true"
                                                                ClientDataKeyNames="adh_inv_det_id, document_num">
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
                                                                            <td style="padding-right: 30px; white-space: nowrap" align="center">
                                                                                <asp:LinkButton ID="lnkGetQuryInvRecRecord" runat="server" Text="Get Applied Receipts (F8)"
                                                                                    AutoPostBack="false" ToolTip="Get Applied Receipts (F8)"
                                                                                    OnClientClick="return lnkGetQuryInvRecRecord_OnClientClick(this);">
                                                                                </asp:LinkButton>
                                                                            </td>
                                                                            <td align="right" style="white-space: nowrap; width: 80px;">
                                                                                <asp:LinkButton ID="lnkQuryInvRecClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                                                    OnClientClick="return lnkQuryInvRecClearFilter_OnClientClick(this);">
                                                                                </asp:LinkButton>
                                                                            </td>
                                                                            <td align="right" style="white-space: nowrap; width: 63px;">
                                                                                <asp:LinkButton ID="lnkQuryInvRecShowHideFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"
                                                                                    OnClientClick="return lnkQuryInvRecShowHideFilter_OnClientClick(this);">
                                                                                </asp:LinkButton>
                                                                            </td>
                                                                            <td align="right" width="25px" style="white-space: nowrap;">
                                                                                <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png" Width="18px" Height="18px"
                                                                                    ToolTip="Refresh" CommandName="RebindGrid" OnClientClick="return imgQuryInvRecRefresh_OnClientClick(this);" />
                                                                            </td>
                                                                        </tr>
                                                                    </table>
                                                                </CommandItemTemplate>
                                                                <Columns>
                                                                    <telerik:GridTemplateColumn HeaderText="" ItemStyle-VerticalAlign="Top" Display="true" AllowFiltering="false"
                                                                        AllowSorting="false" UniqueName="ATTACHMENT">
                                                                        <ItemTemplate>
                                                                            <asp:ImageButton ID="imgAttach" runat="server" ToolTip="Attachment" ImageUrl="~/Picture/paper_clip.png"
                                                                                Width="18px" Height="18px" OnClientClick="return imgAttach_OnClientClick(this,'QueryInvoice');" />
                                                                        </ItemTemplate>
                                                                        <HeaderStyle Width="30px"></HeaderStyle>
                                                                        <ItemStyle HorizontalAlign="Center" Width="30px" VerticalAlign="Top" />
                                                                    </telerik:GridTemplateColumn>
                                                                    <telerik:GridBoundColumn HeaderText="Document #" DataField="document_num" SortExpression="document_num"
                                                                        UniqueName="document_num" FilterControlAltText="Filter document_num column"
                                                                        FilterControlWidth="300px" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="130px" />
                                                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" Width="130px" Wrap="false" />
                                                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" Width="130px" Wrap="false" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridDateTimeColumn HeaderText="Date" DataField="batch_date" SortExpression="batch_date"
                                                                        UniqueName="batch_date" FilterControlAltText="Filter batch_date column"
                                                                        FilterControlWidth="100px" AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo" DataFormatString="{0:MM-dd-yyyy}"
                                                                        FilterDateFormat="MM-dd-yyyy" DataType="System.DateTime" PickerType="None">
                                                                        <HeaderStyle Font-Bold="True" VerticalAlign="Top" HorizontalAlign="Center" Width="60px" />
                                                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" Width="60px" Wrap="false" />
                                                                    </telerik:GridDateTimeColumn>
                                                                    <telerik:GridBoundColumn HeaderText="Document Type" DataField="payment_type" SortExpression="payment_type"
                                                                        UniqueName="payment_type" FilterControlAltText="Filter payment_type column" FilterControlWidth="100px"
                                                                        AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo">
                                                                        <FilterTemplate>
                                                                            <telerik:RadComboBox ID="rcbPaymentType" runat="server" Filter="StartsWith" AutoPostBack="false"
                                                                                MarkFirstMatch="true" OnClientSelectedIndexChanged="rcbPaymentType_OnClientSelectedIndexChanged"
                                                                                Width="130px" SelectedValue='<%# TryCast(Container, GridItem).OwnerTableView.GetColumn("payment_type").CurrentFilterValue %>'>
                                                                                <Items>
                                                                                    <telerik:RadComboBoxItem runat="server" Text="ALL" Value="ALL" Selected="true" />
                                                                                    <telerik:RadComboBoxItem runat="server" Text="CHECK" Value="CHECK" />
                                                                                    <telerik:RadComboBoxItem runat="server" Text="EFT" Value="EFT" />
                                                                                </Items>
                                                                            </telerik:RadComboBox>
                                                                            <telerik:RadScriptBlock ID="rsbPaymentType" runat="server">
                                                                                <script type="text/javascript">
                                                                                    function rcbPaymentType_OnClientSelectedIndexChanged(sender, args) {
                                                                                        var tableView = $find("<%# TryCast(Container, GridItem).OwnerTableView.ClientID %>");
                                                                                        if (args.get_item().get_value() == "ALL")
                                                                                            tableView.filter("payment_type", args.get_item().get_value(), "NoFilter");
                                                                                        else
                                                                                            tableView.filter("payment_type", args.get_item().get_value(), "EqualTo");
                                                                                    }
                                                                                </script>
                                                                            </telerik:RadScriptBlock>
                                                                        </FilterTemplate>
                                                                        <HeaderStyle Font-Bold="True" VerticalAlign="Top" HorizontalAlign="Center" Width="60px" />
                                                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" Width="60px" Wrap="false" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn DataType="System.Decimal" HeaderText="Applied Amount" DataField="applied_amount"
                                                                        SortExpression="applied_amount" UniqueName="applied_amount" FilterControlWidth="140px"
                                                                        AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo" FilterControlAltText="Filter applied_amount column">
                                                                        <HeaderStyle Font-Bold="True" VerticalAlign="Top" HorizontalAlign="Center" Width="70px" />
                                                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Right" Width="70px" Wrap="false" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn HeaderText="Company Name" DataField="company_name" CurrentFilterFunction="StartsWith"
                                                                        FilterControlWidth="350px" UniqueName="company_name" FilterControlAltText="Filter company_name column"
                                                                        AutoPostBackOnFilter="true">
                                                                        <HeaderStyle Font-Bold="true" VerticalAlign="Top" HorizontalAlign="Center" Width="150px" />
                                                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" Wrap="true" Width="150px" />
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
                        <asp:HiddenField ID="hfAdhocApplyId" runat="server" Value="0" />
                        <asp:HiddenField ID="hfPreAppAmt" runat="server" Value="0" />
                        <asp:HiddenField ID="hfQueryReceiptHdrId" runat="server" />
                        <asp:HiddenField ID="hfQueryInvoiceHdrId" runat="server" />
                        <asp:HiddenField ID="hfQueryInvoiceDtlId" runat="server" />                        
                        <asp:HiddenField ID="hfComboGrpId" runat="server" />
                        <asp:HiddenField ID="hfView" runat="server" />                      
                    </td>
                </tr>
            </table>
            <asp:HiddenField ID="hfParam" runat="server" />
            <telerik:RadButton ID="rbFile" runat="server" Style="display: none;">
            </telerik:RadButton>
            <table id="tblList" runat="server" width="100%">
                <tr>
                    <td>
                        <telerik:RadListBox ID="rlbInvoice" runat="server" Style="display: none;">
                        </telerik:RadListBox>
                    </td>
                </tr>
            </table>
        </div>
    </form>
</body>
</html>
