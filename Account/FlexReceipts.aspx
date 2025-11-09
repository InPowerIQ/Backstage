<%@ Page Language="VB" AutoEventWireup="false" CodeFile="FlexReceipts.aspx.vb" Inherits="Account_FlexReceipts" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<%@ Register Src="~/Tools/ucHotKeys.ascx" TagName="ucHotKeys" TagPrefix="uc" %>
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmFlexReceipts" runat="server">
    <telerik:RadAjaxLoadingPanel ID="ralpFlexReceipts" runat="server">
    </telerik:RadAjaxLoadingPanel>
    <telerik:RadScriptManager ID="rsmFlexReceipts" runat="server" EnablePageMethods="true">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
            </asp:ScriptReference>
        </Scripts>
    </telerik:RadScriptManager>
    <telerik:RadAjaxManager ID="ramFlexReceipts" runat="server">
        <ClientEvents OnRequestStart="onRequestStart" />
        <AjaxSettings>
            <telerik:AjaxSetting AjaxControlID="tblFlexReceipts">
                <UpdatedControls>
                    <telerik:AjaxUpdatedControl ControlID="tblFlexReceipts" LoadingPanelID="ralpFlexReceipts" />
                </UpdatedControls>
            </telerik:AjaxSetting>
        </AjaxSettings>
    </telerik:RadAjaxManager>
    <telerik:RadScriptBlock ID="rsbReceipts" runat="server">
        <script type="text/javascript">
            var docNumValProgFlag = "N";
            var currEditRow, browserWinHeight;
            var alertFlag = "YES";

            function pageLoad() {
                $(document).ready(function () { $("input").attr("autocomplete", "off"); });
            }

            function ResizeWindow() {
                browserWinHeight = document.body.clientHeight;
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
            }

            function rgReceiptBatch_OnGridCreated(sender, args) {
                ResizeWindow();
                var otherCtrlHt = 200;
                var decideHeight = (browserWinHeight - otherCtrlHt) * 0.67;
                var scrollArea = sender.GridDataDiv;
                var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                if (decideHeight > dataHeight)
                    scrollArea.style.height = dataHeight + 17 + "px";
                else
                    scrollArea.style.height = decideHeight + "px";

            }

            function rgFlexReceipts_OnGridCreated(sender, args) {
                ResizeWindow();
                var decideHeight = browserWinHeight - 230;
                var scrollArea = sender.GridDataDiv;
                var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                if (decideHeight > dataHeight)
                    scrollArea.style.height = dataHeight + 17 + "px";
                else
                    scrollArea.style.height = decideHeight + "px";
            }

            function ibAddReceipt_OnClientClick(sender) {
                var grid = $find("<%= rgFlexReceipts.ClientID %>");
                if (grid.get_batchEditingManager() != null) {
                    if (grid.get_batchEditingManager().hasChanges(grid.get_masterTableView())) {
                        var res = confirm("There are Unsaved Changes. Are you sure you want to continue?");
                        if (res == false)
                            return false;
                    }
                }
            }

            function ibSearchReceipt_OnClientClick(sender) {
                var grid = $find("<%= rgFlexReceipts.ClientID %>");
                if (grid.get_batchEditingManager() != null) {
                    if (grid.get_batchEditingManager().hasChanges(grid.get_masterTableView())) {
                        var res = confirm("There are Unsaved Changes. Are you sure you want to continue?");
                        if (res == false)
                            return false;
                    }
                }
                $find("<%= rdpRecpDate.ClientID%>").set_selectedDate("");
                $find("<%= rtbRwDescription.ClientID%>").set_value("");
                $find("<%= rdpGlDate.ClientID%>").set_selectedDate("");
                $find("<%=rwReceipts.ClientID %>").show();
                $find("<%= rgReceiptBatch.ClientID%>").clearSelectedItems();
                EmptyReceiptBatches();
                return false;
            }

            function rgReceiptBatch_OnCommand(sender, args) {
                BindReceiptBatches();
                args.set_cancel(true);
            }

            function EmptyReceiptBatches() {
                $find("<%= rgReceiptBatch.ClientID %>").get_masterTableView().set_virtualItemCount(0);
                $find("<%=rgReceiptBatch.ClientID %>").get_masterTableView().set_dataSource(new Array());
                $find("<%=rgReceiptBatch.ClientID %>").get_masterTableView().dataBind();
                $find("<%= rwReceipts.ClientID %>").set_height(230);
                $find("<%= rgReceiptBatch.ClientID %>").GridDataDiv.style.height = "50px"
                $find("<%= rdpRecpDate.ClientID%>").get_dateInput().focus();
            }

            function BindReceiptBatches() {
                $find("<%=ralpFlexReceipts.ClientID %>").show("<%=rgReceiptBatch.ClientID %>");
                var filterCond = "";
                var masterTableView = $find("<%= rgReceiptBatch.ClientID%>").get_masterTableView();
                if ($find("<%= rdpRecpDate.ClientID%>").get_selectedDate() != null) {
                    filterCond = filterCond + " AND rec_bch_date  = '" + $find("<%= rdpRecpDate.ClientID %>").get_selectedDate().format("dd-MMM-yyyy") + " ' ";
                }

                if ($find("<%= rtbRwDescription.ClientID%>").get_value() != "") {
                    filterCond = filterCond + " AND Description like '" + $find("<%= rtbRwDescription.ClientID %>").get_value() + "%'";
                }

                if ($find("<%= rdpGlDate.ClientID%>").get_selectedDate() != null) {
                    filterCond = filterCond + " AND gl_date  = '" + $find("<%= rdpGlDate.ClientID %>").get_selectedDate().format("dd-MMM-yyyy") + " ' ";
                }
                PageMethods.GetFlexReceipts(masterTableView.get_sortExpressions().toString(), filterCond, GetFlexReceiptsSuccess, GetFlexReceiptFailure);
            }

            function GetFlexReceiptsSuccess(FlexReceipts) {
                var rgReceiptBatch = $find("<%= rgReceiptBatch.ClientID %>").get_masterTableView();

                if (FlexReceipts.length > 0) {
                    if (FlexReceipts[0].ErrMsg == "SUCCESS") {
                        rgReceiptBatch.set_dataSource(FlexReceipts)
                        rgReceiptBatch.dataBind();
                        $find("<%= ralpFlexReceipts.ClientID %>").hide("<%= rgReceiptBatch.ClientID %>");
                    }
                    else {
                        alert(FlexReceipts[0].ErrMsg);
                    }
                }
                else {
                    EmptyReceiptBatches();
                    $find("<%= ralpFlexReceipts.ClientID %>").hide("<%= rgReceiptBatch.ClientID %>");
                }

                rgReceiptBatch_OnGridCreated($find("<%= rgReceiptBatch.ClientID %>"), '');
                $find("<%= ralpFlexReceipts.ClientID %>").hide("<%= rgReceiptBatch.ClientID %>");
                $find("<%=rwReceipts.ClientID %>").show();
            }

            function GetFlexReceiptFailure(result) {
                alert(result.get_message());
            }

            function rbRecBchPrint_OnClientClicking(sender, args) {
                var grid = $find("<%= rgFlexReceipts.ClientID %>");
                if (grid.get_batchEditingManager() != null) {
                    if (grid.get_batchEditingManager().hasChanges(grid.get_masterTableView())) {
                        var res = confirm("There are Unsaved Changes. Are you sure you want to continue?");
                        if (res == false) {
                            args.set_cancel(true);
                            return false;
                        }
                    }
                }

                if (document.getElementById("<%= hfRecBchID.ClientID  %>").value == "") {
                    alert("Please select Flex Receipt Batch");
                    args.set_cancel(true);
                    return false;
                }

                $find("<%= ralpFlexReceipts.ClientID %>").show("<%= tblFlexReceipts.ClientID %>");
                var p_rec_bch_id = document.getElementById("<%= hfRecBchID.ClientID %>").value;
                var param = "+P_REC_BCH_ID= " + p_rec_bch_id;
                wsBackStage.GetReportFileName("flex_receipts_list", "PDF", param, GetReportFileNameSuccess, GetReportFileNameFailure);
            }

            function GetReportFileNameSuccess(retVal) {
                retVal = retVal.split("|");
                if (retVal[0] == "SUCCESS") {
                    document.getElementById("<%= hfReportName.ClientID %>").value = retVal[1];
                    $find("<%= rbFile.ClientID %>").click();
                }
                else {
                    alert(retVal[0]);
                }
                $find("<%= ralpFlexReceipts.ClientID %>").hide("<%= tblFlexReceipts.ClientID %>");
            }

            function GetReportFileNameFailure(result) {
                $find("<%= ralpFlexReceipts.ClientID %>").hide("<%= tblFlexReceipts.ClientID %>");
                alert(result.get_message());
            }

            function rb_OnClientClicking(sender, args) {
                var grid = $find("<%= rgFlexReceipts.ClientID %>");
                if (grid.get_batchEditingManager() != null) {
                    if (grid.get_batchEditingManager().hasChanges(grid.get_masterTableView())) {
                        var res = confirm("There are Unsaved Changes. Are you sure you want to continue?");
                        if (res == false) {
                            args.set_cancel(true);
                            return false;
                        }
                    }
                }
                if (sender.get_id().indexOf("rbDeleteReceipt") != -1) {
                    if (confirm("Are you sure you want to delete this Batch?") == false) {
                        args.set_cancel(true);
                    }
                }
            }

            function rgReceiptBatch_OnRowSelected(sender, args) {
                var grid = sender;
                var MasterTable = sender.get_masterTableView();
                document.getElementById("<%= hfRecBchID.ClientID  %>").value = MasterTable.get_selectedItems()[0].getDataKeyValue("FlxRecBchID");
                $find("<%=rwReceipts.ClientID %>").close();
                document.getElementById("<%=btnClick.ClientID %>").click();
            }

            function rbFind_OnClientClicked(sender, args) {
                $find("<%= ralpFlexReceipts.ClientID %>").show("<%= rgReceiptBatch.ClientID %>");
                BindReceiptBatches();
            }

            function RestrictEnterKey(sender, args) {
                if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13) || (args.get_keyCode() == 8)) {
                    args.set_cancel(true);
                }
            }

            function rbSaveReceipt_OnClientClicking(sender, args) {
                var grid = $find("<%= rgFlexReceipts.ClientID %>");
                if (grid.get_batchEditingManager() != null) {
                    if (grid.get_batchEditingManager().hasChanges(grid.get_masterTableView())) {
                        var res = confirm("There are Unsaved Changes. Are you sure you want to continue?");
                        if (res == false) {
                            args.set_cancel(true);
                            return false;
                        }
                    }
                }

                if (($telerik.findControl(document, "rtbDescription").get_value() == "")) {
                    alert("Please enter Description");
                    args.set_cancel(true);

                }

                else if (($telerik.findControl(document, "rcbBank").get_value() == "")) {
                    alert("Please select Bank");
                    args.set_cancel(true);

                }
            }

            function rcbBank_OnClientSelectedIndexChanged(sender, eventArgs) {
                var Description = eventArgs.get_item().get_element().getElementsByTagName("span")[2].innerHTML;
                $telerik.findControl(document, "rtbBankName").set_value(Description);
            }

            function cvGroup_ClientValidationFunction(sender, args) {
                var rtbRepLocID = $find(sender.id.replace("GRP_ID_cvGroup", "REP_LOC_ID_rtbRepLocID"));
                if (rtbRepLocID.get_value() == "") {
                    args.IsValid = false;
                }
                else {
                    args.IsValid = true;
                }
            }

            function rntbAmount_OnBlur(sender, args) {
                if (sender.get_value() == "0") {
                    sender.set_value("");
                    alert("Please enter Amount");
                    sender.focus();
                    return false;
                }
            }

            function rgFlexReceipts_OnCommand(sender, args) {
                if (sender.get_batchEditingManager() != null && (args.get_commandName() != "BatchEdit" && args.get_commandName() != "RebindGrid" && args.get_commandName() != "InitInsert" && args.get_commandName() != "Delete")) {
                    if (sender.get_batchEditingManager().hasChanges(sender.get_masterTableView())) {
                        var res = confirm("There are Unsaved Changes. Are you sure you want to continue?");
                        if (res == false)
                            args.set_cancel(true);
                    }
                }
            }

            function rgFlexReceipts_OnBatchEditOpening(sender, args) {
                if (document.getElementById("<%=hfRecBchID.ClientID %>").value == 0) {
                    if (args.get_columnUniqueName() == "HIDDEN_FLX_REC_BCH_ID") {
                        alert("Please select/create a Flex Receipt Batch");
                    }
                    args.set_cancel(true);
                }

            }

            function rgFlexReceipts_OnBatchEditOpened(Sender, args) {
                if (args.get_columnUniqueName() == "GRP_ID") {
                    rgFlexReceipts_OnGridCreated($find("<%= rgFlexReceipts.ClientID %>"), '');
                    var rcbFlxGroup = $telerik.findControl(args.get_cell(), "rcbFlxGroup");
                    rcbFlxGroup.get_inputDomElement().focus();
                }

                if (args.get_columnUniqueName() == "RECEIPT_TYPE") {
                    var rcbReceiptType = $telerik.findControl(args.get_cell(), "rcbReceiptType");
                    if (rcbReceiptType.get_text() == "") {
                        rcbReceiptType.findItemByValue("CHECK").select();
                    }
                }
            }

            function rgFlexReceipts_OnBatchEditClosing(sender, args) {
                if (args.get_columnUniqueName() == "RECEIPT_TYPE") {
                    var rcbReceiptType = $telerik.findControl(args.get_cell(), "rcbReceiptType");
                    if (rcbReceiptType.get_text() == "") {
                        rcbReceiptType.findItemByValue("CHECK").select();
                    }
                }

            }

            function rgFlexReceipts_OnBatchEditClosed(sender, args) {
                if (args.get_columnUniqueName() == "REP_LOC_ID") {
                    var flx_rec_id = "";
                    var id = args.get_row().id.split("_");
                    if (args.get_row().id.toString().indexOf("-") == -1) {
                        flx_rec_id = args.get_tableView().get_dataItems()[parseInt(id[3]) - args.get_tableView().get_dataItems()[0].get_itemIndexHierarchical()].getDataKeyValue("FLX_REC_ID");
                    }
                    currEditRow = $find("<%= rgFlexReceipts.ClientID%>").get_batchEditingManager().get_currentlyEditedRow();
                }
            }

            function rgFlexReceipts_OnRowDeleting(sender, args) {
                if ($find("rgFlexReceipts").get_batchEditingManager().get_currentlyEditedRow() != null) {
                    currEditRow = $find("<%= rgFlexReceipts.ClientID%>").get_batchEditingManager().get_currentlyEditedRow();
                }
            }

            function rgFlexReceipts_OnRowDeleted(sender, args) {
                var rlbDocNumVal = $find("<%= rlbDocNumValClient.ClientID %>");
                var matchItem = rlbDocNumVal.findItemByText(args.get_itemIndexHierarchical());
                if (currEditRow != null) {
                    if (currEditRow.id != args.get_id())
                        $find("<%= rgFlexReceipts.ClientID%>").get_batchEditingManager().openRowForEdit(currEditRow);
                }

                if (matchItem != null) {
                    rlbDocNumVal.trackChanges();
                    rlbDocNumVal.get_items().remove(matchItem);
                    rlbDocNumVal.commitChanges();
                }
            }

            function validateDocNumClient(rep_loc_id, doc_num, rowIndex) {
                var rlbDocNumVal = $find("<%= rlbDocNumValClient.ClientID %>");
                var matchItem = rlbDocNumVal.findItemByValue(rep_loc_id + "|" + doc_num);
                if (matchItem == null) {
                    var matchItemRowIndex = rlbDocNumVal.findItemByText(rowIndex);
                    var item = new Telerik.Web.UI.RadListBoxItem();
                    item.set_text(rowIndex);
                    item.set_value(rep_loc_id + "|" + doc_num);
                    rlbDocNumVal.trackChanges();
                    if (matchItemRowIndex != null)
                        rlbDocNumVal.get_items().remove(matchItemRowIndex);
                    rlbDocNumVal.get_items().add(item);
                    rlbDocNumVal.commitChanges();
                }
                else {
                    if (rowIndex == matchItem.get_text()) {
                        var item = new Telerik.Web.UI.RadListBoxItem();
                        item.set_text(rowIndex);
                        item.set_value(rep_loc_id + "|" + doc_num);
                        rlbDocNumVal.trackChanges();
                        rlbDocNumVal.get_items().add(item);
                        rlbDocNumVal.get_items().remove(matchItem);
                        rlbDocNumVal.commitChanges();
                    }
                    else {
                        return "ERROR";

                    }
                }
                return "SUCCESS";
            }

            function rtbDocumentNumber_OnBlur(sender, args) {
                if ($find("rgFlexReceipts").get_batchEditingManager().get_currentlyEditedRow() == null)
                    $find("<%= rgFlexReceipts.ClientID%>").get_batchEditingManager().openRowForEdit(currEditRow);
                var rep_loc_id = $telerik.findControl($find("rgFlexReceipts").get_batchEditingManager().get_currentlyEditedRow(), "rtbRepLocID").get_value();
                if (sender.get_value() != "" && rep_loc_id != "") {
                    docNumValProgFlag = "Y";
                    var flx_rec_id = "";
                    if ($find("rgFlexReceipts").get_batchEditingManager().get_currentlyEditedRow().id.toString().indexOf("-") == -1) {
                        flx_rec_id = $find("rgFlexReceipts").get_masterTableView().get_dataItems()[sender.get_element().parentNode.parentNode.parentNode.parentNode.rowIndex - 1].getDataKeyValue("FLX_REC_ID");
                    }
                    var itemIndex = $find("rgFlexReceipts").get_masterTableView().get_dataItems()[sender.get_element().parentNode.parentNode.parentNode.parentNode.rowIndex - 1].get_itemIndexHierarchical();
                    var valRet = validateDocNumClient(rep_loc_id, sender.get_value(), itemIndex);
                    if (valRet != "SUCCESS") {
                        alert("The check number can not be duplicated for this Location. Please suffix the number with MM-DD-YYYY");
                        $telerik.findControl($find("rgFlexReceipts").get_batchEditingManager().get_currentlyEditedRow(), "rtbDocumentNumber").set_value("");
                        docNumValProgFlag = "N";
                    }
                    else
                        PageMethods.validateDocNum(flx_rec_id, rep_loc_id, sender.get_value(), itemIndex, validateDocNumSuccess, validateDocNumFailure);
                }
            }

            function validateDocNumSuccess(retVal) {
                var firstItemIndex;
                var itemIndex;
                docNumValProgFlag = "N";
                if (retVal != "SUCCESS") {
                    retVal = retVal.split("|");
                    alert(retVal[0]);
                    // Find deleted items
                    var itemIndex = retVal[1];
                    var firstItemIndex = $find("<%= rgFlexReceipts.ClientID%>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical();

                    var itemCount = $find("rgFlexReceipts").get_masterTableView().get_dataItems().length;
                    var itemIndexHier, lastItemIndex = firstItemIndex;
                    var deletedItemIndexList = "";
                    for (itemInd = 0; itemInd < itemCount; itemInd++) {
                        itemIndexHier = $find("rgFlexReceipts").get_masterTableView().get_dataItems()[itemInd].get_itemIndexHierarchical();
                        if (itemIndexHier > 0)
                            break;
                        if (itemIndexHier <= 0 && itemIndexHier != firstItemIndex) {
                            if (itemIndexHier - 1 != lastItemIndex) {
                                for (deletedItem = parseInt(lastItemIndex) + 1; deletedItem < itemIndexHier; deletedItem++) {
                                    if (deletedItemIndexList == "")
                                        deletedItemIndexList = deletedItem;
                                    else
                                        deletedItemIndexList = deletedItemIndexList + "|" + deletedItem;
                                }
                            }
                            lastItemIndex = itemIndexHier;
                        }
                    }

                    // Open the corresponding row. Consider the deleted items also.
                    var deletedItemsCount = 0, changedItemIndex = 0;
                    if (deletedItemIndexList == "")
                        deletedItemsCount = 0;
                    else
                        deletedItemsCount = deletedItemIndexList.toString().split("|").length;

                    if (deletedItemIndexList != "" && firstItemIndex != 0) {
                        var deletedItems = deletedItemIndexList.toString().split("|");
                        if (itemIndex < 0) {
                            for (itemInd = 0; itemInd < deletedItemsCount; itemInd++) {
                                if (parseInt(deletedItems[itemInd]) < itemIndex)
                                    changedItemIndex++;
                            }
                            $find("<%= rgFlexReceipts.ClientID%>").get_batchEditingManager().openRowForEdit($find("<%= rgFlexReceipts.ClientID%>").get_masterTableView().get_dataItems()[itemIndex - firstItemIndex - changedItemIndex].get_element());
                        }
                        else {
                            $find("<%= rgFlexReceipts.ClientID%>").get_batchEditingManager().openRowForEdit($find("<%= rgFlexReceipts.ClientID%>").get_masterTableView().get_dataItems()[itemIndex - firstItemIndex - deletedItemsCount].get_element());
                        }
                    }
                    else
                        $find("<%= rgFlexReceipts.ClientID%>").get_batchEditingManager().openRowForEdit($find("<%= rgFlexReceipts.ClientID%>").get_masterTableView().get_dataItems()[itemIndex - firstItemIndex].get_element());
                    $telerik.findControl($find("rgFlexReceipts").get_batchEditingManager().get_currentlyEditedRow(), "rtbDocumentNumber").set_value("");
                }
            }

            function validateDocNumFailure(retval) {
                alert(retval.get_message());
                docNumValProgFlag = "N";
                $find("<%= rgFlexReceipts.ClientID%>").get_batchEditingManager().openRowForEdit(currEditRow);
            }

            function RecInsert_Click(sender) {
                if (docNumValProgFlag == "N" && document.getElementById("<%= hfRecBchID.ClientID %>").value != "") {
                    var rgFlexReceipts = $find("<%= rgFlexReceipts.ClientID %>");
                    var lnkShowFilter = $telerik.findElement($find("<%= rgFlexReceipts.ClientID %>").get_element(), "lnkShowFilter");
                    if (lnkShowFilter.innerHTML == "Hide Filter") {
                        alert("Please hide filter");
                        return false;
                    }
                    rgFlexReceipts.get_masterTableView().fireCommand("InitInsert", "");
                }

                if (document.getElementById("<%=hfRecBchID.ClientID %>").value == "") {
                    alert("Please select/create a Flex Receipt Batch");
                }
                return false;
            }

            function ibSaveChanges_OnClientClick() {
                if (docNumValProgFlag == "N") {
                    var grid = $find("<%= rgFlexReceipts.ClientID %>");
                    if ($find("rgFlexReceipts").get_batchEditingManager().get_currentlyEditedRow() == null) {
                        if (!grid.get_batchEditingManager().hasChanges(grid.get_masterTableView())) {
                            alert("No Changes to save.");
                            return false;
                        }
                        grid.get_batchEditingManager().saveChanges(grid.get_masterTableView());
                    }
                }
                return false;
            }

            function ibCancelChanges_OnClientClick() {
                if (docNumValProgFlag == "N") {
                    var grid = $find("<%= rgFlexReceipts.ClientID %>");
                    if (grid.get_batchEditingManager().hasChanges(grid.get_masterTableView())) {
                        var res = confirm("There are Unsaved Changes. Are you sure you want to continue?");
                        if (res == false)
                            return false;
                    }
                    grid.get_batchEditingManager().cancelChanges(grid.get_masterTableView());
                }
                return false;
            }

            function rcbFlxGroup_OnClientItemsRequesting(sender, args) {
                args.get_context()["matchStr"] = sender.get_text();
                args.get_context()["billable_flag"] = "Y";
                args.get_context()["page_name"] = "FLEX_RECEIPTS";
            }

            function rcbFlxGroup_OnClientItemsRequested(sender, args) {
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
                            sender.get_items().clear();
                            sender.hideDropDown();
                            if (alertFlag == "YES") {
                                alertFlag = "NO";
                                alert(sender.get_items().getItem(0).get_attributes().getAttribute("ErrorMsg"));
                                sender.get_items().clear();
                                sender.hideDropDown();
                                return false;
                            }
                        }
                    }
                }
            }

            function rcbFlxGroup_OnClientDropDownClosed(sender, args) {
                var lblEGroupNum = document.getElementById(sender.get_id().replace("GRP_ID_rcbFlxGroup", "GRP_NUM_lblGrpNum"));
                var lblELocation = document.getElementById(sender.get_id().replace("GRP_ID_rcbFlxGroup", "REP_LOC_CODE_lblLocation"));
                var rtbRepLocID = $find(sender.get_id().replace("GRP_ID_rcbFlxGroup", "REP_LOC_ID_rtbRepLocID"));
                if (sender.get_value() != "") {
                    lblEGroupNum.innerHTML = sender.get_highlightedItem().get_attributes().getAttribute("grpnum");
                    lblELocation.innerHTML = sender.get_highlightedItem().get_attributes().getAttribute("rep_loc_code");
                    rtbRepLocID.set_value(sender.get_highlightedItem().get_value());
                }
                else {
                    lblEGroupNum.innerHTML = "";
                    lblELocation.innerHTML = "";
                    rtbRepLocID.set_value("");
                }
                var rep_loc_id = rtbRepLocID.get_value();
                var doc_num = $telerik.findControl($find("rgFlexReceipts").get_batchEditingManager().get_currentlyEditedRow(), "rtbDocumentNumber").get_value();
                if (doc_num != "" && rep_loc_id != "") {
                    docNumValProgFlag = "Y";
                    var flx_rec_id = "";
                    if ($find("rgFlexReceipts").get_batchEditingManager().get_currentlyEditedRow().id.toString().indexOf("-") == -1) {
                        flx_rec_id = $find("rgFlexReceipts").get_masterTableView().get_dataItems()[sender.get_element().parentNode.parentNode.parentNode.rowIndex - 1].getDataKeyValue("FLX_REC_ID");
                    }
                    var itemIndex = $find("rgFlexReceipts").get_masterTableView().get_dataItems()[sender.get_element().parentNode.parentNode.parentNode.rowIndex - 1].get_itemIndexHierarchical();
                    var valRet = validateDocNumClient(rep_loc_id, doc_num, itemIndex);
                    if (valRet != "SUCCESS") {
                        alert("The check number cannot be duplicated for this Location. Please suffix the number with '-MM-DD-YYYY'");
                        $telerik.findControl($find("rgFlexReceipts").get_batchEditingManager().get_currentlyEditedRow(), "rtbDocumentNumber").set_value("");
                        docNumValProgFlag = "N";
                    }
                    else {
                        PageMethods.validateDocNum(flx_rec_id, rep_loc_id, doc_num, itemIndex, validateDocNumSuccess, validateDocNumFailure);
                    }
                }
            }

            function onRequestStart(sender, args) {
                if (args.get_eventTarget().indexOf("rbFile") >= 0) {
                    args.set_enableAjax(false);
                }
            }

            function rgFlxRecQuery_OnGridCreated(sender, args) {
                ResizeWindow();
                var otherCtrlHt = 200;
                var decideHeight = (browserWinHeight - otherCtrlHt) * 0.67;
                var scrollArea = sender.GridDataDiv;
                var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                if (decideHeight > dataHeight)
                    scrollArea.style.height = dataHeight + 17 + "px";
                else
                    scrollArea.style.height = decideHeight + "px";
            }

            function FlxRecQueryEmptyGrid() {
                var rgFlxRecQuery = $find("<%= rgFlxRecQuery.ClientID%>").get_masterTableView();
                rgFlxRecQuery.set_virtualItemCount(0);
                rgFlxRecQuery.set_dataSource(new Array());
                rgFlxRecQuery.dataBind();
                rgFlxRecQuery_OnGridCreated($find("<%= rgFlxRecQuery.ClientID %>"), '');
            }

            //  Added By Vignesh Babu.S.S on 01-09-2017 
            function rbGetRecordFlxRecQuery_OnClientClicking(sender, args) {
                if ($find("<%= rgFlxRecQuery.ClientID %>").get_masterTableView().get_filterExpressions().toString() == "") {
                    alert("Please enter some filter criteria");
                }
                else
                    FlxRecQueryBindGrid();
            }

            function lnkQueClearFilter_OnClientClick(sender) {
                ClearFilter();
                return false;
            }

            function FlxRecQuery_OnKeyDown(event) {
                if (event.keyCode == 119) {
                    event.preventDefault();

                    if (document.activeElement.className == "rgFilterBox")
                        document.activeElement.blur();

                    setTimeout(function () {
                        if ($find("<%= rgFlxRecQuery.ClientID %>").get_masterTableView().get_filterExpressions().toString() == "")
                            alert("Please enter some criteria");
                        else
                            FlxRecQueryBindGrid();
                    }, 50);
                }
            }

            function imgQueRefresh_OnClientClick(sender) {
                FlxRecQueryBindGrid();
                return false;
            }

            // Modfied By Vignesh Babu.S.S on 01-09-2017
            function rgCobraRecQuery_OnCommand(sender, args) {
                args.set_cancel(true);
                if (args.get_commandName() == "Sort" || args.get_commandName() == "Page" || args.get_commandName() == "PageSize") {
                    FlxRecQueryBindGrid();
                }
            }

            // Modfied By Vignesh Babu.S.S on 01-09-2017
            function FlxRecQueryBindGrid() {

                $find("<%= ralpFlexReceipts.ClientID %>").show("<%= tblFlxRecQuery.ClientID %>");
                var masterTableView = $find("<%= rgFlxRecQuery.ClientID %>").get_masterTableView();
                var sortExpressions = $find("<%= rgFlxRecQuery.ClientID %>").get_masterTableView().get_sortExpressions();
                var filterExpressions = $find("<%= rgFlxRecQuery.ClientID %>").get_masterTableView().get_filterExpressions();
                var pageIndex = masterTableView.get_currentPageIndex();

                var grid = $find("<%=rgFlxRecQuery.ClientID %>");
                var filterRow = $telerik.$(grid.get_element()).find(".rgFilterRow");
                var GrpName = $telerik.findElement(filterRow[0], "GrpName");
                var GrpNum = $telerik.findElement(filterRow[0], "GrpNum");
                var DocNum = $telerik.findElement(filterRow[0], "DocNum");
                var Amount = $telerik.findElement(filterRow[0], "Amount");
                var ReceiptType = $telerik.findElement(filterRow[0], "rcbFilReceiptType").value;
                var Memo = $telerik.findElement(filterRow[0], "Memo");
                var RecBchDate = $telerik.findElement(filterRow[0], "RecBchDate");
                var Description = $telerik.findElement(filterRow[0], "Description");
                ReceiptType = ReceiptType == "All" ? "" : ReceiptType;
                if (GrpName.value == "" && GrpNum.value == "" && DocNum.value == "" && Amount.value == "" && ReceiptType == "" && Memo.value == "" && RecBchDate.value == "" && Description.value == "") {
                    var rgFlxRecQuery = $find("rgFlxRecQuery").get_masterTableView();
                    rgFlxRecQuery.get_filterExpressions().clear();
                    rgFlxRecQuery.set_virtualItemCount(0);
                    rgFlxRecQuery.set_dataSource(new Array());
                    rgFlxRecQuery.dataBind();
                    rgFlxRecQuery_OnGridCreated($find("<%= rgFlxRecQuery.ClientID %>"), '');
                    $find("<%= ralpFlexReceipts.ClientID %>").hide("<%= tblFlxRecQuery.ClientID %>");
                }
                else {
                    wsAccount.GetFlxRecQuery(masterTableView.get_currentPageIndex(), masterTableView.get_pageSize(), sortExpressions.toString(), filterExpressions.toString(), filterExpressions.toList(), GetFlxRecQuerySuccess, GetFlxRecQueryFailure);
                }
            }

            // Modfied By Vignesh Babu.S.S on 01-09-2017
            function GetFlxRecQuerySuccess(FlxQueryList) {
                var rgFlxRecQuery = $find("<%= rgFlxRecQuery.ClientID %>").get_masterTableView();
                if (FlxQueryList.length > 0) {
                    if (FlxQueryList[0].ErrMsg == "SUCCESS") {
                        rgFlxRecQuery.set_virtualItemCount(FlxQueryList[0].RowCount);
                        rgFlxRecQuery.set_dataSource(FlxQueryList);
                        rgFlxRecQuery.dataBind();
                        rgFlxRecQuery_OnGridCreated($find("<%= rgFlxRecQuery.ClientID %>"), '');
                    }
                    else {
                        alert(FlxQueryList[0].ErrMsg);
                    }
                }
                else {
                    FlxRecQueryEmptyGrid();
                }
                $find("<%= ralpFlexReceipts.ClientID %>").hide("<%= tblFlxRecQuery.ClientID %>");
            }

            // Modfied By Vignesh Babu.S.S on 01-09-2017
            function GetFlxRecQueryFailure(result) {
                $find("<%= ralpFlexReceipts.ClientID %>").hide("<%= tblFlxRecQuery.ClientID %>");
                alert(result.get_message());
            }

            function ClearFilter() {
                var grid = $find("<%=rgFlxRecQuery.ClientID %>");
                var filterRow = $telerik.$(grid.get_element()).find(".rgFilterRow");
                $telerik.findElement(filterRow[0], "GrpName").value = "";
                $telerik.findElement(filterRow[0], "GrpNum").value = "";
                $telerik.findElement(filterRow[0], "DocNum").value = "";
                $telerik.findElement(filterRow[0], "Amount").value = "";
                var rcbReceipt_type = $telerik.findControl(filterRow[0], "rcbFilReceiptType");
                if (rcbReceipt_type.get_value() != "All") {
                    rcbReceipt_type.findItemByValue("All").select();
                }
                $telerik.findElement(filterRow[0], "Memo").value = "";
                $telerik.findElement(filterRow[0], "RecBchDate").value = "";
                $telerik.findElement(filterRow[0], "Description").value = "";
                grid.get_masterTableView().get_filterExpressions().clear();
                FlxRecQueryEmptyGrid();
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
                    if (args.get_domEvent().keyCode == "9" || args.get_domEvent().keyCode == "13") {
                        sender.set_value(sender.get_highlightedItem().get_value());
                    }
                }
            }

            function imgHotKeys_OnMouseOver(sender, args) {
                var grid = sender.id.split("_")[0];
                var radToolTip = $find("<%= ucHotKeys.ClientID %>" + "_rtHotKey");
                radToolTip.show();
                $telerik.findControl(document, "rtHotKey").set_targetControlID(sender.id);
                ShowHideHotKeys('N', 'Y', 'N', 'Y');
            }

            function showHideClearFilter_OnClientClick(sender) {
                var grid = $find("<%= rgFlexReceipts.ClientID %>");
                if (grid.get_batchEditingManager().hasChanges(grid.get_masterTableView())) {
                    var res = confirm("There are unsaved changes. Are you sure you want to continue?");
                    if (res == false)
                        return false;
                }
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

            // Added by Karthik on 12-26-2016 for F3 option.
            function rcbFlxGroup_onkeyDown(sender, eve) {
                if (eve.keyCode == '<%= Resources.ShortCutKeys.CopyField %>') {
                    var masterTableView = $find("<%= rgFlexReceipts.ClientID %>").get_masterTableView();
                    var selectedRecIndex = $find("<%= rgFlexReceipts.ClientID %>").get_batchEditingManager().get_currentlyEditedRow().id.split("__")[1];

                    if (masterTableView.get_selectedItems().length == 0) {
                        alert("Please select a record");
                        return false;
                    }

                    var grp_name;
                    var selectedItem = masterTableView.get_selectedItems()[0];

                    if (selectedRecIndex == selectedItem.get_itemIndexHierarchical())
                        return false;

                    sender.control.clearSelection();
                    sender.control.get_items().clear();

                    if (selectedItem.get_itemIndexHierarchical() < 0)
                        grp_name = masterTableView.getCellByColumnUniqueName(selectedItem, "GRP_ID").children[0].innerHTML;
                    else
                        grp_name = masterTableView.getCellByColumnUniqueName(selectedItem, "GRP_ID").children[0].children[0].innerHTML;

                    sender.control.set_text(grp_name);
                    sender.control.requestItems();
                    eve.preventDefault();
                }
            }

            function rtbDocumentNumber_onkeyDown(sender, eve) {
                if (eve.keyCode == '<%= Resources.ShortCutKeys.CopyField %>') {
                    var masterTableView = $find("<%= rgFlexReceipts.ClientID %>").get_masterTableView();
                    var selectedRecIndex = $find("<%= rgFlexReceipts.ClientID %>").get_batchEditingManager().get_currentlyEditedRow().id.split("__")[1];

                    if (masterTableView.get_selectedItems().length == 0) {
                        alert("Please select a record");
                        return false;
                    }

                    var doc_num;
                    var selectedItem = masterTableView.get_selectedItems()[0];

                    if (selectedRecIndex == selectedItem.get_itemIndexHierarchical())
                        return false;

                    if (selectedItem.get_itemIndexHierarchical() < 0)
                        doc_num = masterTableView.getCellByColumnUniqueName(selectedItem, "DOCUMENT_NUM").children[0].innerHTML;
                    else
                        doc_num = masterTableView.getCellByColumnUniqueName(selectedItem, "DOCUMENT_NUM").children[0].children[0].innerHTML;
                    sender.control.set_value(doc_num);
                    eve.preventDefault();
                }
            }

            function rcbReceiptType_onkeyDown(sender, eve) {
                if (eve.keyCode == '<%= Resources.ShortCutKeys.CopyField %>') {
                    var masterTableView = $find("<%= rgFlexReceipts.ClientID %>").get_masterTableView();
                    var selectedRecIndex = $find("<%= rgFlexReceipts.ClientID %>").get_batchEditingManager().get_currentlyEditedRow().id.split("__")[1];

                    if (masterTableView.get_selectedItems().length == 0) {
                        alert("Please select a record");
                        return false;
                    }

                    var rec_type;
                    var selectedItem = masterTableView.get_selectedItems()[0];

                    if (selectedRecIndex == selectedItem.get_itemIndexHierarchical())
                        return false;

                    if (selectedItem.get_itemIndexHierarchical() < 0)
                        rec_type = masterTableView.getCellByColumnUniqueName(selectedItem, "RECEIPT_TYPE").children[0].innerHTML;
                    else
                        rec_type = masterTableView.getCellByColumnUniqueName(selectedItem, "RECEIPT_TYPE").children[0].children[0].innerHTML;

                    sender.control.findItemByValue(rec_type).select();
                    eve.preventDefault();
                }
            }

            function rntbAmount_onkeyDown(sender, eve) {
                if (eve.keyCode == '<%= Resources.ShortCutKeys.CopyField %>') {
                    var masterTableView = $find("<%= rgFlexReceipts.ClientID %>").get_masterTableView();
                    var selectedRecIndex = $find("<%= rgFlexReceipts.ClientID %>").get_batchEditingManager().get_currentlyEditedRow().id.split("__")[1];

                    if (masterTableView.get_selectedItems().length == 0) {
                        alert("Please select a record");
                        return false;
                    }

                    var amount;
                    var selectedItem = masterTableView.get_selectedItems()[0];

                    if (selectedRecIndex == selectedItem.get_itemIndexHierarchical())
                        return false;

                    if (selectedItem.get_itemIndexHierarchical() < 0)
                        amount = masterTableView.getCellByColumnUniqueName(selectedItem, "AMOUNT").children[0].innerHTML;
                    else
                        amount = masterTableView.getCellByColumnUniqueName(selectedItem, "AMOUNT").children[0].children[0].innerHTML;
                    sender.control.set_value(amount);
                    eve.preventDefault();
                }
            }

            function rtbMEMO_onkeyDown(sender, eve) {
                if (eve.keyCode == '<%= Resources.ShortCutKeys.CopyField %>') {
                    var masterTableView = $find("<%= rgFlexReceipts.ClientID %>").get_masterTableView();
                    var selectedRecIndex = $find("<%= rgFlexReceipts.ClientID %>").get_batchEditingManager().get_currentlyEditedRow().id.split("__")[1];

                    if (masterTableView.get_selectedItems().length == 0) {
                        alert("Please select a record");
                        return false;
                    }

                    var memo;
                    var selectedItem = masterTableView.get_selectedItems()[0];

                    if (selectedRecIndex == selectedItem.get_itemIndexHierarchical())
                        return false;

                    if (selectedItem.get_itemIndexHierarchical() < 0)
                        memo = masterTableView.getCellByColumnUniqueName(selectedItem, "MEMO").children[0].innerHTML;
                    else
                        memo = masterTableView.getCellByColumnUniqueName(selectedItem, "MEMO").children[0].children[0].innerHTML;
                    if (memo == "&nbsp;")
                        memo = "";
                    sender.control.set_value(memo);
                    eve.preventDefault();
                }
            }

            function rgFlexReceipts_onkeydown(sender, args) {
                if (args.keyCode == '<%= Resources.ShortCutKeys.AddNewRecord %>') {
                    RecInsert_Click();
                    args.preventDefault();
                }
            }
        </script>
    </telerik:RadScriptBlock>
    <table id="tblFlexReceipts" runat="server" width="100%">
        <tr>
            <td>
                <telerik:RadTabStrip ID="rtsFlexReceipts" runat="server" SelectedIndex="0" MultiPageID="rmpFlexReceipts"
                    Width="100%">
                    <Tabs>
                        <telerik:RadTab Text="Flex Receipts" Value="FlexReceipts" PageViewID="rpvFlexReceipts"
                            runat="server" Selected="true">
                        </telerik:RadTab>
                        <telerik:RadTab Text="Query" Value="Query" PageViewID="rpvQuery" runat="server">
                        </telerik:RadTab>
                    </Tabs>
                </telerik:RadTabStrip>
                <telerik:RadMultiPage ID="rmpFlexReceipts" runat="server" SelectedIndex="0" Width="100%">
                    <telerik:RadPageView ID="rpvFlexReceipts" runat="server" Width="100%">
                        <table id="tblFlexReceiptsBatches" runat="server" width="100%" style="table-layout: fixed;">
                            <tr>
                                <td>
                                    <telerik:RadDataForm ID="rdfFlexReceipts" runat="server" DataSourceID="edsFlexReceiptBatches"
                                        RenderMode="Classic" DataSourceCount="0" DataKeyNames="FLX_REC_BCH_ID">
                                        <ValidationSettings ValidationGroup="vgFlexReceipts" />
                                        <ItemTemplate>
                                        </ItemTemplate>
                                        <InsertItemTemplate>
                                            <table width="100%">
                                                <tr>
                                                    <td>
                                                    </td>
                                                    <td style="width: 10%">
                                                        <asp:Label ID="lblDate" runat="server" Text="Date" Width="100%"></asp:Label>
                                                    </td>
                                                    <td width="20%">
                                                        <asp:Label ID="lblDescription" runat="server" Text="Description" Width="100%">
                                                        </asp:Label>
                                                    </td>
                                                    <td width="10%">
                                                        <asp:Label ID="lblGLDate" runat="server" Text="Gl Date" Width="100%"></asp:Label>
                                                    </td>
                                                    <td width="10%">
                                                        <asp:Label ID="lblBank" runat="server" Text="Bank" Width="100%"></asp:Label>
                                                    </td>
                                                    <td width="20%">
                                                        <asp:Label ID="lblBankName" runat="server" Text="Bank Name" Width="100%"></asp:Label>
                                                    </td>
                                                </tr>
                                                <tr style="white-space: nowrap">
                                                    <td>
                                                        <asp:ImageButton ID="ibSearchReceipt" runat="server" ImageUrl="~/Picture/FindImage.jpg"
                                                            TabIndex="1" OnClientClick="return ibSearchReceipt_OnClientClick(this);" Width="18px"
                                                            Height="18px" ClientEvents-OnKeyPress="RestrictEnterKey" />
                                                    </td>
                                                    <td width="12%">
                                                        <telerik:RadDatePicker ID="rdpDate" runat="server" DbSelectedDate='<%# Bind("REC_BCH_DATE") %>'
                                                            Width="100%">
                                                            <DateInput ID="diInsDate" runat="server" DateFormat="MM-dd-yyyy" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                                onkeydown="PreventBackSpaceTemp(this, event);" TabIndex="2">
                                                            </DateInput>
                                                        </telerik:RadDatePicker>
                                                    </td>
                                                    <td width="25%">
                                                        <telerik:RadTextBox ID="rtbDescription" runat="server" Width="100%" Style="text-transform: uppercase"
                                                            MaxLength="60" Text='<%# Bind("DESCRIPTION") %>' ClientEvents-OnKeyPress="RestrictEnterKey"
                                                            onkeydown="PreventBackSpaceTemp(this, event);" TabIndex="3">
                                                        </telerik:RadTextBox>
                                                    </td>
                                                    <td width="9%">
                                                        <telerik:RadDateInput ID="rdiGLDate" runat="server" Width="100%" SelectedDate='<%# Bind("GL_DATE") %>'
                                                            DateFormat="MM-dd-yyyy" ReadOnly="true" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                            onkeydown="PreventBackSpaceTemp(this, event);">
                                                        </telerik:RadDateInput>
                                                    </td>
                                                    <td width="10%">
                                                        <telerik:RadComboBox ID="rcbBank" runat="server" Width="100%" DataSourceID="edsBankAccounts"
                                                            DropDownWidth="450px" DataValueField="BNK_ACC_ID" DataTextField="BNK_ACC_CODE"
                                                            TabIndex="4" EmptyMessage="Select" OnClientKeyPressing="OnClientKeyPressing"
                                                            MarkFirstMatch="true" Filter="StartsWith" HighlightTemplatedItems="true" ChangeTextOnKeyBoardNavigation="true"
                                                            AppendDataBoundItems="true" OnClientSelectedIndexChanged="rcbBank_OnClientSelectedIndexChanged"
                                                            SelectedValue='<%#Bind("BNK_ACC_ID") %>'>
                                                            <HeaderTemplate>
                                                                <table>
                                                                    <tr>
                                                                        <td align="left" style="width: 100px;">
                                                                            <asp:Label ID="lblBnkAcc" runat="server" Text="Bank Account"></asp:Label>
                                                                        </td>
                                                                        <td align="left" style="width: 120px;">
                                                                            <asp:Label ID="lblAccNum" runat="server" Text="Account Num"></asp:Label>
                                                                        </td>
                                                                        <td align="left" style="width: 180px;">
                                                                            <asp:Label ID="lblDesc" runat="server" Text="Description"></asp:Label>
                                                                        </td>
                                                                    </tr>
                                                                </table>
                                                            </HeaderTemplate>
                                                            <ItemTemplate>
                                                                <table>
                                                                    <tr>
                                                                        <td style="width: 100px;">
                                                                            <asp:Label ID="lblItBnkAcc" runat="server" SkinID="NoBold" Text='<%#Eval("BNK_ACC_CODE") %>'></asp:Label>
                                                                        </td>
                                                                        <td style="width: 120px;">
                                                                            <asp:Label ID="lblItAccNum" runat="server" SkinID="NoBold" Text='<%#Eval("BNK_ACC_NUM") %>'></asp:Label>
                                                                        </td>
                                                                        <td style="width: 180px;">
                                                                            <asp:Label ID="lblItDesc" runat="server" SkinID="NoBold" Text='<%#Eval("DESCRIPTION") %>'></asp:Label>
                                                                        </td>
                                                                    </tr>
                                                                </table>
                                                            </ItemTemplate>
                                                        </telerik:RadComboBox>
                                                    </td>
                                                    <td width="18%">
                                                        <telerik:RadTextBox ID="rtbBankName" runat="server" Width="100%" ReadOnly="true"
                                                            ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                                        </telerik:RadTextBox>
                                                    </td>
                                                    <td width="30%">
                                                        <telerik:RadButton ID="rbSaveReceipt" runat="server" Text="Save" CommandName="PerformInsert"
                                                            TabIndex="5" ToolTip="Save" OnClientClicking="rbSaveReceipt_OnClientClicking"
                                                            Width="30%">
                                                        </telerik:RadButton>
                                                        <telerik:RadButton ID="rbCancelReceipt" runat="server" Text="Cancel" CommandName="Cancel"
                                                            Width="30%" TabIndex="6" ToolTip="Cancel" OnClientClicking="rb_OnClientClicking">
                                                        </telerik:RadButton>
                                                        <telerik:RadButton ID="rbRecBchPrint" runat="server" Text="Print" OnClientClicking="rbRecBchPrint_OnClientClicking"
                                                            TabIndex="7" Width="30%" ToolTip="Print" AutoPostBack="false">
                                                        </telerik:RadButton>
                                                    </td>
                                                </tr>
                                            </table>
                                        </InsertItemTemplate>
                                        <EditItemTemplate>
                                            <table width="100%">
                                                <tr>
                                                    <td>
                                                    </td>
                                                    <td>
                                                    </td>
                                                    <td width="10%">
                                                        <asp:Label ID="lblDate" runat="server" Text="Date"></asp:Label>
                                                    </td>
                                                    <td width="20%">
                                                        <asp:Label ID="lblDescription" runat="server" Text="Description">
                                                        </asp:Label>
                                                    </td>
                                                    <td width="10%">
                                                        <asp:Label ID="lblGLDate" runat="server" Text="Gl Date"></asp:Label>
                                                    </td>
                                                    <td width="10%">
                                                        <asp:Label ID="lblBank" runat="server" Text="Bank"></asp:Label>
                                                    </td>
                                                    <td width="20%">
                                                        <asp:Label ID="lblBankName" runat="server" Text="Bank Name"></asp:Label>
                                                    </td>
                                                </tr>
                                                <tr>
                                                    <td>
                                                        <asp:ImageButton ID="ibSearchReceipt" runat="server" ImageUrl="~/Picture/FindImage.jpg"
                                                            TabIndex="1" OnClientClick="return ibSearchReceipt_OnClientClick(this);" Width="18px"
                                                            Height="18px" />
                                                    </td>
                                                    <td>
                                                        <asp:ImageButton ID="ibAddReceipt" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                            CommandName="InitInsert" ToolTip="Insert" OnClientClick="return ibAddReceipt_OnClientClick(this);" />
                                                    </td>
                                                    <td width="12%">
                                                        <telerik:RadDatePicker ID="rdpDate" runat="server" DbSelectedDate='<%# Bind("REC_BCH_DATE") %>'
                                                            Width="100%">
                                                            <DateInput ID="diInsDate" runat="server" DateFormat="MM-dd-yyyy" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                                onkeydown="PreventBackSpaceTemp(this, event);" TabIndex="2">
                                                            </DateInput>
                                                        </telerik:RadDatePicker>
                                                    </td>
                                                    <td width="20%">
                                                        <telerik:RadTextBox ID="rtbDescription" runat="server" Width="100%" Style="text-transform: uppercase"
                                                            MaxLength="60" Text='<%# Bind("DESCRIPTION") %>' ClientEvents-OnKeyPress="RestrictEnterKey"
                                                            onkeydown="PreventBackSpaceTemp(this, event);" TabIndex="3">
                                                        </telerik:RadTextBox>
                                                    </td>
                                                    <td width="9%">
                                                        <telerik:RadDateInput ID="rdiGLDate" runat="server" Width="100%" SelectedDate='<%# Bind("GL_DATE") %>'
                                                            DateFormat="MM-dd-yyyy" ReadOnly="true" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                            onkeydown="PreventBackSpaceTemp(this, event);">
                                                        </telerik:RadDateInput>
                                                    </td>
                                                    <td width="10%">
                                                        <telerik:RadComboBox ID="rcbBank" runat="server" Width="100%" DataSourceID="edsBankAccounts"
                                                            OnClientSelectedIndexChanged="rcbBank_OnClientSelectedIndexChanged" DataValueField="BNK_ACC_ID"
                                                            DataTextField="BNK_ACC_CODE" AppendDataBoundItems="true" DropDownWidth="450px"
                                                            TabIndex="4" HighlightTemplatedItems="true" EmptyMessage="Select" OnClientKeyPressing="OnClientKeyPressing"
                                                            MarkFirstMatch="true" Filter="StartsWith" ChangeTextOnKeyBoardNavigation="true"
                                                            SelectedValue='<%#Bind("BNK_ACC_ID") %>'>
                                                            <HeaderTemplate>
                                                                <table>
                                                                    <tr>
                                                                        <td align="left" style="width: 100px;">
                                                                            <asp:Label ID="lblBnkAcc" runat="server" Text="Bank Account"></asp:Label>
                                                                        </td>
                                                                        <td align="left" style="width: 120px;">
                                                                            <asp:Label ID="lblAccNum" runat="server" Text="Account Num"></asp:Label>
                                                                        </td>
                                                                        <td align="left" style="width: 180px;">
                                                                            <asp:Label ID="lblDesc" runat="server" Text="Description"></asp:Label>
                                                                        </td>
                                                                    </tr>
                                                                </table>
                                                            </HeaderTemplate>
                                                            <ItemTemplate>
                                                                <table>
                                                                    <tr>
                                                                        <td style="width: 100px;">
                                                                            <asp:Label ID="lblItBnkAcc" runat="server" SkinID="NoBold" Text='<%#Eval("BNK_ACC_CODE") %>'></asp:Label>
                                                                        </td>
                                                                        <td style="width: 120px;">
                                                                            <asp:Label ID="lblItAccNum" runat="server" SkinID="NoBold" Text='<%#Eval("BNK_ACC_NUM") %>'></asp:Label>
                                                                        </td>
                                                                        <td style="width: 180px;">
                                                                            <asp:Label ID="lblItDesc" runat="server" SkinID="NoBold" Text='<%#Eval("DESCRIPTION") %>'></asp:Label>
                                                                        </td>
                                                                    </tr>
                                                                </table>
                                                            </ItemTemplate>
                                                        </telerik:RadComboBox>
                                                    </td>
                                                    <td width="18%">
                                                        <telerik:RadTextBox ID="rtbBankName" runat="server" Text='<%#Eval("BANK_ACCOUNTS.DESCRIPTION") %>'
                                                            Width="100%" ReadOnly="true" ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                                        </telerik:RadTextBox>
                                                    </td>
                                                    <td width="30%">
                                                        <telerik:RadButton ID="rbRecBchPrint" runat="server" Text="Print" CommandName="Print"
                                                            ToolTip="Print" OnClientClicking="rbRecBchPrint_OnClientClicking" TabIndex="5"
                                                            AutoPostBack="false" Width="20%">
                                                        </telerik:RadButton>
                                                        <telerik:RadButton ID="rbSaveReceipt" runat="server" Text="Update" CommandName="Update"
                                                            ToolTip="Update" TabIndex="6" Width="20%" OnClientClicking="rbSaveReceipt_OnClientClicking">
                                                        </telerik:RadButton>
                                                        <telerik:RadButton ID="rbCancelReceipt" runat="server" Text="Cancel" CommandName="Cancel"
                                                            ToolTip="Cancel" TabIndex="7" Width="20%" OnClientClicking="rb_OnClientClicking">
                                                        </telerik:RadButton>
                                                        <telerik:RadButton ID="rbDeleteReceipt" runat="server" Text="Delete" CommandName="Delete"
                                                            ToolTip="Delete" TabIndex="8" Width="20%" OnClientClicking="rb_OnClientClicking">
                                                        </telerik:RadButton>
                                                    </td>
                                                </tr>
                                            </table>
                                        </EditItemTemplate>
                                    </telerik:RadDataForm>
                                </td>
                            </tr>
                        </table>
                        <table id="tblFlxRec" runat="server" width="100%" style="table-layout: fixed;">
                            <tr>
                                <td>
                                    <telerik:RadGrid ID="rgFlexReceipts" runat="server" CellSpacing="0" DataSourceID="edsFlexReceipts"
                                        GridLines="None" AllowFilteringByColumn="false" AllowSorting="true" Width="100%"
                                        ResolvedRenderMode="Classic" AllowAutomaticInserts="true" AllowAutomaticUpdates="true"
                                        AllowAutomaticDeletes="true" AllowMultiColumnSorting="true" AutoGenerateColumns="false"
                                        onkeydown="rgFlexReceipts_onkeydown(this, event);">
                                        <ValidationSettings ValidationGroup="vgFlxReceipts" />
                                        <ClientSettings Selecting-AllowRowSelect="true">
                                            <ClientEvents OnGridCreated="rgFlexReceipts_OnGridCreated" OnBatchEditOpening="rgFlexReceipts_OnBatchEditOpening"
                                                OnBatchEditOpened="rgFlexReceipts_OnBatchEditOpened" OnBatchEditClosed="rgFlexReceipts_OnBatchEditClosed"
                                                OnBatchEditClosing="rgFlexReceipts_OnBatchEditClosing" OnRowDeleting="rgFlexReceipts_OnRowDeleting"
                                                OnRowDeleted="rgFlexReceipts_OnRowDeleted" OnCommand="rgFlexReceipts_OnCommand" />
                                            <Scrolling AllowScroll="true" UseStaticHeaders="true" FrozenColumnsCount="4" />
                                        </ClientSettings>
                                        <MasterTableView DataKeyNames="FLX_REC_ID" DataSourceID="edsFlexReceipts" ClientDataKeyNames="FLX_REC_ID"
                                            EditMode="Batch" CommandItemDisplay="Top" AllowMultiColumnSorting="true">
                                            <BatchEditingSettings EditType="Row" />
                                            <CommandItemTemplate>
                                                <table width="100%">
                                                    <tr>
                                                        <td style="width: 20px">
                                                            <asp:ImageButton ID="ibAddNewRecord" runat="server" ImageUrl="~\Picture\AddRecord.gif"
                                                                ToolTip="Add Receipt" OnClientClick="return RecInsert_Click(this);" />
                                                        </td>
                                                        <td style="width: 70px">
                                                            <asp:LinkButton ID="lbAddNewRecord" runat="server" Text="Add Receipt" ToolTip="Add Receipt"
                                                                OnClientClick="return RecInsert_Click(this);"></asp:LinkButton>
                                                        </td>
                                                        <td style="width: 20px">
                                                            <asp:ImageButton ID="ibSaveChanges" runat="server" ImageUrl="~\Picture\Save.gif"
                                                                ToolTip="Save Changes" OnClientClick="return ibSaveChanges_OnClientClick(this)" />
                                                        </td>
                                                        <td style="width: 75px">
                                                            <asp:LinkButton ID="lbSaveChanges" runat="server" Text="Save changes" ToolTip="Save Changes"
                                                                OnClientClick="return ibSaveChanges_OnClientClick(this)"></asp:LinkButton>
                                                        </td>
                                                        <td style="width: 20px">
                                                            <asp:ImageButton ID="ibCancelChanges" runat="server" ImageUrl="~\Picture\Cancel.gif"
                                                                ToolTip="Cancel Changes" OnClientClick="return ibCancelChanges_OnClientClick(this)" />
                                                        </td>
                                                        <td style="white-space: nowrap;">
                                                            <asp:LinkButton ID="lbCancelChanges" runat="server" Text="Cancel changes" ToolTip="Cancel Changes"
                                                                OnClientClick="return ibCancelChanges_OnClientClick(this)"></asp:LinkButton>
                                                        </td>
                                                        <td style="width: 70px" align="right">
                                                            <asp:LinkButton ID="lnkClrFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                                OnClientClick="return showHideClearFilter_OnClientClick(this)">
                                                            </asp:LinkButton>
                                                        </td>
                                                        <td style="width: 63px" align="right">
                                                            <asp:LinkButton ID="lnkShowFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"
                                                                OnClientClick="return showHideClearFilter_OnClientClick(this)">
                                                            </asp:LinkButton>
                                                        </td>
                                                        <td align="right" style="white-space: nowrap; width: 25px">
                                                            <asp:ImageButton ID="imgHotKeys" runat="server" OnClientClick="return false" OnMouseOver="return imgHotKeys_OnMouseOver(this);"
                                                                ImageUrl="~/Picture/HotKeys.png" Height="18px" Width="18px" />
                                                        </td>
                                                        <td style="width: 20px" align="right">
                                                            <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" OnClientClick="return showHideClearFilter_OnClientClick(this)" />
                                                        </td>
                                                    </tr>
                                                </table>
                                            </CommandItemTemplate>
                                            <NoRecordsTemplate>
                                                <center>
                                                    No Flex Receipt records to display.
                                                </center>
                                            </NoRecordsTemplate>
                                            <Columns>
                                                <telerik:GridTemplateColumn DataField="FLX_REC_BCH_ID" UniqueName="HIDDEN_FLX_REC_BCH_ID"
                                                    DataType="System.Int32">
                                                    <EditItemTemplate>
                                                        <telerik:RadTextBox ID="rtbFlxRecBchID" runat="server" Text='<%#Bind("FLX_REC_BCH_ID") %>'
                                                            Enabled="false" Width="0px">
                                                        </telerik:RadTextBox>
                                                    </EditItemTemplate>
                                                    <ItemTemplate>
                                                        <asp:Label ID="lblFlxRecBchID" runat="server" Text='<%#Eval("FLX_REC_BCH_ID") %>'></asp:Label>
                                                    </ItemTemplate>
                                                    <HeaderStyle HorizontalAlign="Center" Width="0px" Wrap="false" />
                                                    <ItemStyle VerticalAlign="Top" Width="0px" Wrap="false" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridTemplateColumn DataField="REPORTING_LOCATIONS.GROUPS.NAME" FilterControlAltText="Filter REPORTING_LOCATIONS.GROUPS.NAME column"
                                                    DataType="System.String" HeaderText="Group" SortExpression="REPORTING_LOCATIONS.GROUPS.NAME"
                                                    UniqueName="GRP_ID" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith"
                                                    FilterControlWidth="70%">
                                                    <EditItemTemplate>
                                                        <telerik:RadComboBox ID="rcbFlxGroup" runat="server" AppendDataBoundItems="true"
                                                            EmptyMessage="Select" Width="200px" DropDownWidth="600px" EnableLoadOnDemand="true"
                                                            DataValueField="rep_loc_id" TabIndex="9" MarkFirstMatch="true" DataTextField="name"
                                                            ChangeTextOnKeyBoardNavigation="true" AutoPostBack="false" HighlightTemplatedItems="true"
                                                            OnClientItemsRequesting="rcbFlxGroup_OnClientItemsRequesting" OnClientItemsRequested="rcbFlxGroup_OnClientItemsRequested"
                                                            OnClientDropDownClosed="rcbFlxGroup_OnClientDropDownClosed" OnClientKeyPressing="OnClientKeyPressing"
                                                            onkeydown="return rcbFlxGroup_onkeyDown(this, event);">
                                                            <HeaderTemplate>
                                                                <table>
                                                                    <tr>
                                                                        <td align="left" style="width: 300px;">
                                                                            <asp:Label ID="lblGroupName" runat="server" Text="Group Name"></asp:Label>
                                                                        </td>
                                                                        <td align="left" style="width: 100px;">
                                                                            <asp:Label ID="lblGroupNum" runat="server" Text="Group Num"></asp:Label>
                                                                        </td>
                                                                        <td align="center" style="width: 100px;">
                                                                            <asp:Label ID="lblLoc" runat="server" Text="Location">
                                                                            </asp:Label>
                                                                        </td>
                                                                        <td align="center" style="width: 200px;">
                                                                            <asp:Label ID="lblRcbDesc" runat="server" Text="Description"></asp:Label>
                                                                        </td>
                                                                    </tr>
                                                                </table>
                                                            </HeaderTemplate>
                                                            <ClientItemTemplate>
                                                                        <table>
                                                                            <tr>
                                                                                <td align="left" style="width:270px;">
                                                                                    #= Attributes.name #
                                                                                </td>
                                                                                  <td align="left" style="width:80px;">
                                                                                    #= Attributes.grpnum #   
                                                                                </td>
                                                                                 <td align="left" style="width:120px;">
                                                                                    #= Attributes.rep_loc_code #
                                                                                </td>
                                                                                <td align="left" style="width:120px;">
                                                                                    #= Attributes.description #
                                                                                </td>
                                                                            </tr>
                                                                        </table>
                                                            </ClientItemTemplate>
                                                            <WebServiceSettings Path="../wsAccount.asmx" Method="GetReportingLoc">
                                                            </WebServiceSettings>
                                                        </telerik:RadComboBox>
                                                        <br />
                                                        <asp:CustomValidator ID="cvGroup" runat="server" ControlToValidate="rcbFlxGroup"
                                                            Display="Dynamic" ValidateEmptyText="true" ErrorMessage="Please select Group"
                                                            ValidationGroup="vgFlxReceipts" Font-Size="11px" ForeColor="Red" ClientValidationFunction="cvGroup_ClientValidationFunction"></asp:CustomValidator>
                                                    </EditItemTemplate>
                                                    <ItemTemplate>
                                                        <asp:Label ID="lblGrpName" runat="server" SkinID="NoBold" Text='<%# Eval("REPORTING_LOCATIONS.GROUPS.NAME")%>'></asp:Label>
                                                    </ItemTemplate>
                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="false"
                                                        Width="300px" />
                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="300px" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridTemplateColumn DataField="REPORTING_LOCATIONS.GROUPS.GRP_NUM" FilterControlAltText="Filter REPORTING_LOCATIONS.GROUPS.GRP_NUM column"
                                                    HeaderText="Grp Num" SortExpression="REPORTING_LOCATIONS.GROUPS.GRP_NUM" UniqueName="GRP_NUM"
                                                    FilterControlWidth="70%" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                    <EditItemTemplate>
                                                        <asp:Label ID="lblGrpNum" runat="server" SkinID="NoBold"></asp:Label>
                                                    </EditItemTemplate>
                                                    <ItemTemplate>
                                                        <asp:Label ID="lblGrpNum" runat="server" SkinID="NoBold" Text='<%# Eval("REPORTING_LOCATIONS.GROUPS.GRP_NUM") %>'></asp:Label>
                                                    </ItemTemplate>
                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="False"
                                                        Width="100px" />
                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="100px" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridTemplateColumn DataField="DOCUMENT_NUM" FilterControlAltText="Filter DOCUMENT_NUM column"
                                                    HeaderText="Doc" SortExpression="DOCUMENT_NUM" UniqueName="DOCUMENT_NUM" FilterControlWidth="70%"
                                                    CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                    <EditItemTemplate>
                                                        <telerik:RadTextBox ID="rtbDocumentNumber" runat="server" Width="100px" Text='<%# Bind("DOCUMENT_NUM") %>'
                                                            ClientEvents-OnKeyPress="RestrictEnterKey" MaxLength="20" TabIndex="10" onkeydown="return rtbDocumentNumber_onkeyDown(this, event);">
                                                            <ClientEvents OnBlur="rtbDocumentNumber_OnBlur" />
                                                        </telerik:RadTextBox>
                                                        <br />
                                                        <asp:RequiredFieldValidator ID="rfvDocumentNumber" runat="server" ControlToValidate="rtbDocumentNumber"
                                                            ValidationGroup="vgFlxReceipts" Display="Dynamic" ErrorMessage="Please enter <br> Document#"
                                                            ForeColor="Red"></asp:RequiredFieldValidator>
                                                    </EditItemTemplate>
                                                    <ItemTemplate>
                                                        <asp:Label ID="lblDocNum" runat="server" SkinID="NoBold" Text='<%# Eval("DOCUMENT_NUM") %>'></asp:Label>
                                                    </ItemTemplate>
                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="false"
                                                        Width="130px" />
                                                    <ItemStyle VerticalAlign="Top" Width="130px" Wrap="false" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridTemplateColumn DataField="RECEIPT_TYPE" FilterControlAltText="Filter RECEIPT_TYPE column"
                                                    HeaderText="Receipt Type" SortExpression="RECEIPT_TYPE" UniqueName="RECEIPT_TYPE"
                                                    AllowFiltering="true" AutoPostBackOnFilter="true" FilterControlWidth="70%">
                                                    <EditItemTemplate>
                                                        <telerik:RadComboBox ID="rcbReceiptType" runat="server" Width="85%" TabIndex="11"
                                                            OnClientKeyPressing="OnClientKeyPressing" Filter="StartsWith" ChangeTextOnKeyBoardNavigation="true"
                                                            SelectedValue='<%# Bind("RECEIPT_TYPE") %>' onkeydown="return rcbReceiptType_onkeyDown(this, event);">
                                                            <Items>
                                                                <telerik:RadComboBoxItem runat="server" Text="CHECK" Value="CHECK" />
                                                                <telerik:RadComboBoxItem runat="server" Text="TRANSFER" Value="TRANSFER" />
                                                                <telerik:RadComboBoxItem runat="server" Text="EFT" Value="EFT" />
                                                                <telerik:RadComboBoxItem runat="server" Text="CASH" Value="CASH" />
                                                            </Items>
                                                        </telerik:RadComboBox>
                                                        <asp:RequiredFieldValidator ID="rfvRecTyp" runat="server" ControlToValidate="rcbReceiptType"
                                                            ValidationGroup="vgFlxReceipts" Display="Dynamic" ErrorMessage="Please select <br> Receipt Type"
                                                            ForeColor="Red"></asp:RequiredFieldValidator>
                                                    </EditItemTemplate>
                                                    <ItemTemplate>
                                                        <asp:Label ID="lblReceiptType" runat="server" SkinID="NoBold" Text='<%# Eval("RECEIPT_TYPE") %>'></asp:Label>
                                                    </ItemTemplate>
                                                    <FilterTemplate>
                                                        <telerik:RadComboBox ID="rcbFilterReceiptType" runat="server" Width="100px" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("RECEIPT_TYPE").CurrentFilterValue %>'
                                                            MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true" Filter="StartsWith"
                                                            OnClientSelectedIndexChanged="rcbFilterReceiptType_OnClientSelectedIndexChanged">
                                                            <Items>
                                                                <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                                <telerik:RadComboBoxItem runat="server" Text="CHECK" Value="CHECK" />
                                                                <telerik:RadComboBoxItem runat="server" Text="TRANSFER" Value="TRANSFER" />
                                                                <telerik:RadComboBoxItem runat="server" Text="EFT" Value="EFT" />
                                                                <telerik:RadComboBoxItem runat="server" Text="CASH" Value="CASH" />
                                                            </Items>
                                                        </telerik:RadComboBox>
                                                        <telerik:RadScriptBlock ID="rsbReceiptType" runat="server">
                                                            <script type="text/javascript">
                                                                function rcbFilterReceiptType_OnClientSelectedIndexChanged(sender, args) {
                                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                    if (args.get_item().get_value() == "All")
                                                                        tableView.filter("RECEIPT_TYPE", args.get_item().get_value(), "NoFilter");
                                                                    else
                                                                        tableView.filter("RECEIPT_TYPE", args.get_item().get_value(), "EqualTo");

                                                                }
                                                            </script>
                                                        </telerik:RadScriptBlock>
                                                    </FilterTemplate>
                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                        Width="130px" />
                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="130px" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridTemplateColumn DataField="AMOUNT" DataType="System.Decimal" FilterControlAltText="Filter AMOUNT column"
                                                    HeaderText="Amount" SortExpression="AMOUNT" UniqueName="AMOUNT" FilterControlWidth="70%"
                                                    AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo">
                                                    <EditItemTemplate>
                                                        <telerik:RadNumericTextBox ID="rntbAmount" NumberFormat-DecimalDigits="2" runat="server"
                                                            TabIndex="12" MaxLength="10" EnabledStyle-HorizontalAlign="Right" Width="80%"
                                                            ClientEvents-OnKeyPress="RestrictEnterKey" Text='<%# Bind("AMOUNT") %>' ClientEvents-OnBlur="rntbAmount_OnBlur"
                                                            onkeydown="return rntbAmount_onkeyDown(this, event);">
                                                        </telerik:RadNumericTextBox>
                                                        <br />
                                                        <asp:RequiredFieldValidator ID="rfvAmount" runat="server" ControlToValidate="rntbAmount"
                                                            ValidationGroup="vgFlxReceipts" Display="Dynamic" ErrorMessage="Please enter <br> Amount"
                                                            ForeColor="Red"></asp:RequiredFieldValidator>
                                                    </EditItemTemplate>
                                                    <ItemTemplate>
                                                        <asp:Label ID="lblAmount" runat="server" SkinID="NoBold" Text='<%# String.Format("{0:n2}",Eval("AMOUNT")) %>'></asp:Label>
                                                    </ItemTemplate>
                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                        Width="100px" />
                                                    <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="100px" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridTemplateColumn DataField="REPORTING_LOCATIONS.REP_LOC_CODE" FilterControlAltText="Filter REPORTING_LOCATIONS.REP_LOC_CODE column"
                                                    HeaderText="Location" SortExpression="REPORTING_LOCATIONS.REP_LOC_CODE" UniqueName="REP_LOC_CODE"
                                                    AutoPostBackOnFilter="true" FilterControlWidth="70%" CurrentFilterFunction="StartsWith">
                                                    <EditItemTemplate>
                                                        <asp:Label ID="lblLocation" runat="server" SkinID="NoBold" Text='<%# Eval("REPORTING_LOCATIONS.REP_LOC_CODE") %>'>
                                                        </asp:Label>
                                                    </EditItemTemplate>
                                                    <ItemTemplate>
                                                        <asp:Label ID="lblLocation" runat="server" SkinID="NoBold" Text='<%# Eval("REPORTING_LOCATIONS.REP_LOC_CODE") %>'></asp:Label>
                                                    </ItemTemplate>
                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                        Width="130px" />
                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="130px" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridTemplateColumn DataField="REP_LOC_ID" FilterControlAltText="Filter TemplateColumn5 column"
                                                    HeaderText="Location" UniqueName="REP_LOC_ID">
                                                    <EditItemTemplate>
                                                        <telerik:RadTextBox ID="rtbRepLocID" runat="server" Text='<%# Bind("REP_LOC_ID") %>'>
                                                        </telerik:RadTextBox>
                                                    </EditItemTemplate>
                                                    <ItemTemplate>
                                                        <asp:Label ID="lblRepLocCodeID" runat="server" Text='<%# Eval("REP_LOC_ID") %>' SkinID="NoBold"></asp:Label>
                                                    </ItemTemplate>
                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="0px" />
                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridTemplateColumn DataField="MEMO" FilterControlAltText="Filter MEMO column"
                                                    HeaderText="Memo" SortExpression="MEMO" UniqueName="MEMO" FilterControlWidth="70%"
                                                    CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                    <EditItemTemplate>
                                                        <telerik:RadTextBox ID="rtbMEMO" runat="server" Width="95%" Text='<%# Bind("MEMO") %>'
                                                            MaxLength="80" TabIndex="13" ClientEvents-OnKeyPress="RestrictEnterKey" Style="text-transform: uppercase;"
                                                            onkeydown="return rtbMEMO_onkeyDown(this, event);">
                                                        </telerik:RadTextBox>
                                                    </EditItemTemplate>
                                                    <ItemTemplate>
                                                        <asp:Label ID="lblMEMO" runat="server" SkinID="NoBold" Text='<%# Eval("MEMO") %>'></asp:Label>
                                                    </ItemTemplate>
                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                        Width="260px" />
                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="260px" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" UniqueName="Delete"
                                                    ConfirmTextFormatString="Are you sure you want to delete - {0}?" ConfirmTextFields="REPORTING_LOCATIONS.GROUPS.NAME">
                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="35px" Wrap="True" />
                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="35px" Wrap="True" />
                                                </telerik:GridButtonColumn>
                                            </Columns>
                                            <HeaderStyle Wrap="false" />
                                            <ItemStyle Wrap="false" />
                                        </MasterTableView>
                                    </telerik:RadGrid>
                                    <asp:EntityDataSource ID="edsFlexReceiptBatches" runat="server" DefaultContainerName="AccFlexReceipts"
                                        EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                                        EntitySetName="FLEX_RECEIPT_BATCHES" Where="it.FLX_REC_BCH_ID=@FLX_REC_BCH_ID"
                                        Include="BANK_ACCOUNTS">
                                        <WhereParameters>
                                            <asp:ControlParameter ControlID="hfRecBchID" Name="FLX_REC_BCH_ID" PropertyName="Value"
                                                DbType="Int32" />
                                        </WhereParameters>
                                    </asp:EntityDataSource>
                                    <asp:HiddenField ID="hfRecBchID" runat="server" />
                                    <asp:EntityDataSource ID="edsBankAccounts" runat="server" DefaultContainerName="AccFlexReceipts"
                                        EnableDelete="True" EnableFlattening="False" Where="it.BNK_ACC_CODE = 'FLEX_CITI' OR it.BNK_ACC_CODE = 'FLEX_MAIN'"
                                        EnableInsert="True" EnableUpdate="True" EntitySetName="BANK_ACCOUNTS" OrderBy="it.BNK_ACC_CODE">
                                    </asp:EntityDataSource>
                                    <asp:EntityDataSource ID="edsFlexReceipts" runat="server" DefaultContainerName="AccFlexReceipts"
                                        EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                                        EntitySetName="FLEX_RECEIPTS" Include="REPORTING_LOCATIONS,REPORTING_LOCATIONS.GROUPS"
                                        Where="it.FLX_REC_BCH_ID=@FLX_REC_BCH_ID">
                                        <WhereParameters>
                                            <asp:ControlParameter ControlID="hfRecBchID" Name="FLX_REC_BCH_ID" PropertyName="Value"
                                                DbType="Int32" />
                                        </WhereParameters>
                                        <InsertParameters>
                                            <asp:ControlParameter ControlID="hfRecBchID" Name="FLX_REC_BCH_ID" PropertyName="Value"
                                                DbType="Int32" />
                                        </InsertParameters>
                                    </asp:EntityDataSource>
                                    <telerik:RadListBox ID="rlbDocNumValClient" runat="server" Style="display: none;">
                                    </telerik:RadListBox>
                                </td>
                            </tr>
                            <tr align="center">
                                <td>
                                    <telerik:RadButton ID="rbFile" runat="server" Style="display: none;">
                                    </telerik:RadButton>
                                    <asp:HiddenField ID="hfReportName" runat="server" Value="" />
                                </td>
                            </tr>
                        </table>
                    </telerik:RadPageView>
                    <telerik:RadPageView ID="rpvQuery" runat="server">
                        <table id="tblFlxRecQuery" runat="server" width="100%" style="table-layout: fixed;">
                            <tr>
                                <td>
                                    <telerik:RadButton ID="rbGetRecordFlxRecQuery" runat="server" Text="Get Record (F8)"
                                        OnClientClicking="rbGetRecordFlxRecQuery_OnClientClicking" ToolTip="Get Record (F8)"
                                        AutoPostBack="false" />
                                </td>
                            </tr>
                            <tr>
                                <td>
                                    <telerik:RadGrid ID="rgFlxRecQuery" runat="server" HeaderStyle-Font-Bold="true" AllowSorting="True"
                                        AllowFilteringByColumn="true" Width="100%" EnableViewState="false" AllowPaging="true"
                                        PagerStyle-Mode="NextPrevAndNumeric" PagerStyle-Visible="true" PageSize="10"
                                        PagerStyle-AlwaysVisible="true" PagerStyle-PageButtonCount="15" OnKeyDown="return FlxRecQuery_OnKeyDown(event);">
                                        <GroupingSettings CaseSensitive="false" />
                                        <ClientSettings Selecting-AllowRowSelect="true">
                                            <Scrolling AllowScroll="true" UseStaticHeaders="true" FrozenColumnsCount="3" />
                                            <ClientEvents OnGridCreated="rgFlxRecQuery_OnGridCreated" OnCommand="rgCobraRecQuery_OnCommand" />
                                        </ClientSettings>
                                        <MasterTableView AutoGenerateColumns="False" ClientDataKeyNames="FlxRecID" CommandItemDisplay="Top"
                                            AllowMultiColumnSorting="true">
                                            <CommandItemSettings ShowAddNewRecordButton="false" />
                                            <CommandItemTemplate>
                                                <table id="tblQueCmdItmTmplate" runat="server" width="100%">
                                                    <tr>
                                                        <td style="white-space: nowrap;">
                                                            <asp:Label ID="lblQueryFlxReceipts" runat="server" Text="Query"></asp:Label>
                                                        </td>
                                                        <td align="right" style="white-space: nowrap; width: 70px;">
                                                            <asp:LinkButton ID="lnkQueClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                                OnClientClick="return lnkQueClearFilter_OnClientClick(this)">
                                                            </asp:LinkButton>
                                                        </td>
                                                        <td align="right" width="20px" style="white-space: nowrap;">
                                                            <asp:ImageButton ID="imgQueRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                Width="18px" Height="18px" ToolTip="Refresh" OnClientClick="return imgQueRefresh_OnClientClick(this)" />
                                                        </td>
                                                    </tr>
                                                </table>
                                            </CommandItemTemplate>
                                            <NoRecordsTemplate>
                                                <center>
                                                    No Flex Receipts records to Display.
                                                </center>
                                            </NoRecordsTemplate>
                                            <Columns>
                                                <telerik:GridBoundColumn DataField="GrpName" FilterControlAltText="Filter GrpName column"
                                                    AutoPostBackOnFilter="true" HeaderText="Grp Name" SortExpression="GrpName" UniqueName="GrpName"
                                                    CurrentFilterFunction="StartsWith" FilterControlWidth="70%">
                                                    <HeaderStyle Width="300px" Font-Bold="true" HorizontalAlign="Center" />
                                                    <ItemStyle Width="300px" HorizontalAlign="Left" VerticalAlign="top" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn DataField="GrpNum" FilterControlAltText="Filter GrpNum column"
                                                    AutoPostBackOnFilter="true" HeaderText="Grp Num" SortExpression="GrpNum" UniqueName="GrpNum"
                                                    CurrentFilterFunction="StartsWith" FilterControlWidth="70%">
                                                    <HeaderStyle Width="120px" Font-Bold="true" HorizontalAlign="Center" />
                                                    <ItemStyle Width="120px" HorizontalAlign="Left" VerticalAlign="top" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn DataField="DocNum" FilterControlAltText="Filter DocNum column"
                                                    AutoPostBackOnFilter="true" HeaderText="Document Num" SortExpression="DocNum"
                                                    UniqueName="DocNum" CurrentFilterFunction="StartsWith" FilterControlWidth="70%">
                                                    <HeaderStyle Width="120px" Font-Bold="true" HorizontalAlign="Center" Wrap="false" />
                                                    <ItemStyle Width="120px" HorizontalAlign="Left" VerticalAlign="top" Wrap="false" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridTemplateColumn HeaderText="Amount" DataField="Amount" SortExpression="Amount"
                                                    FilterControlWidth="70%" AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo"
                                                    UniqueName="Amount" FilterControlAltText="Filter Amount column" HeaderStyle-HorizontalAlign="Center"
                                                    HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top" ItemStyle-HorizontalAlign="Center"
                                                    ItemStyle-Wrap="false" HeaderStyle-Width="100px" ItemStyle-Width="100px">
                                                    <ClientItemTemplate>
                                                    <div Style="text-align: right;" >
                                                           #= Amount #        
                                                    </div>           
                                                    </ClientItemTemplate>
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridBoundColumn DataField="ReceiptType" FilterControlAltText="Filter ReceiptType column"
                                                    AutoPostBackOnFilter="true" HeaderText="Receipt Type" SortExpression="ReceiptType"
                                                    UniqueName="ReceiptType" FilterControlWidth="70%">
                                                    <FilterTemplate>
                                                        <telerik:RadComboBox ID="rcbFilReceiptType" runat="server" Width="100%" MarkFirstMatch="true"
                                                            EmptyMessage="Select" OnClientKeyPressing="OnClientKeyPressing" Filter="StartsWith"
                                                            ChangeTextOnKeyBoardNavigation="true" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("ReceiptType").CurrentFilterValue %>'
                                                            OnClientSelectedIndexChanged="rcbFilReceiptType_OnClientSelectedIndexChanged">
                                                            <Items>
                                                                <telerik:RadComboBoxItem runat="server" Text="All" Value="All" />
                                                                <telerik:RadComboBoxItem runat="server" Text="CHECK" Value="CHECK" />
                                                                <telerik:RadComboBoxItem runat="server" Text="TRANSFER" Value="TRANSFER" />
                                                                <telerik:RadComboBoxItem runat="server" Text="EFT" Value="EFT" />
                                                                <telerik:RadComboBoxItem runat="server" Text="CASH" Value="CASH" />
                                                            </Items>
                                                        </telerik:RadComboBox>
                                                        <telerik:RadScriptBlock ID="rsbReceiptType" runat="server">
                                                            <script type="text/javascript">
                                                                function rcbFilReceiptType_OnClientSelectedIndexChanged(sender, args) {
                                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                    if (args.get_item().get_value() == "All")
                                                                        tableView.filter("ReceiptType", args.get_item().get_value(), "NoFilter");
                                                                    else
                                                                        tableView.filter("ReceiptType", args.get_item().get_value(), "EqualTo");

                                                                }
                                                            </script>
                                                        </telerik:RadScriptBlock>
                                                    </FilterTemplate>
                                                    <HeaderStyle Width="100px" Font-Bold="true" HorizontalAlign="Center" />
                                                    <ItemStyle Width="100px" HorizontalAlign="Left" VerticalAlign="top" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn DataField="Memo" FilterControlAltText="Filter Memo column"
                                                    AutoPostBackOnFilter="true" HeaderText="Memo" SortExpression="Memo" UniqueName="Memo"
                                                    CurrentFilterFunction="StartsWith" FilterControlWidth="70%">
                                                    <HeaderStyle Width="200px" Font-Bold="true" HorizontalAlign="Center" />
                                                    <ItemStyle Width="200px" HorizontalAlign="Left" VerticalAlign="top" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridTemplateColumn DataField="RecBchDate" FilterControlAltText="Filter RecBchDate column"
                                                    HeaderText="Rec Bch Date" SortExpression="RecBchDate" UniqueName="RecBchDate"
                                                    CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true" FilterControlWidth="70%"
                                                    DataType="System.DateTime">
                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                        Width="100px" />
                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                                    <ClientItemTemplate>
                                                    <div Style="text-align: center;" >
                                                           #= RecBchDate #        
                                                    </div>           
                                                    </ClientItemTemplate>
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridBoundColumn DataField="Description" FilterControlAltText="Filter Description column"
                                                    CurrentFilterFunction="StartsWith" HeaderText="Description" SortExpression="Description"
                                                    UniqueName="Description" AutoPostBackOnFilter="true" FilterControlWidth="70%">
                                                    <HeaderStyle Width="250px" Font-Bold="true" HorizontalAlign="Center" />
                                                    <ItemStyle Width="250px" HorizontalAlign="Left" VerticalAlign="top" />
                                                </telerik:GridBoundColumn>
                                            </Columns>
                                        </MasterTableView>
                                    </telerik:RadGrid>
                                </td>
                            </tr>
                        </table>
                    </telerik:RadPageView>
                </telerik:RadMultiPage>
            </td>
        </tr>
        <tr>
            <td>
                <asp:Button ID="btnClick" runat="server" Style="display: none;" />
            </td>
        </tr>
    </table>
    <telerik:RadWindow runat="server" ID="rwReceipts" Title="Flex Receipt Batches" VisibleStatusbar="false"
        AutoSize="true" Modal="true" EnableShadow="true" Opacity="100" Behaviors="Move,Close, Resize"
        KeepInScreenBounds="true">
        <ContentTemplate>
            <table id="tblReceipts" runat="server">
                <tr>
                    <td>
                        <table>
                            <tr>
                                <td>
                                    <asp:Label ID="lblRecpDate" runat="server" Text="Date">
                                    </asp:Label>
                                </td>
                                <td>
                                    <telerik:RadDatePicker ID="rdpRecpDate" runat="server" Width="100px">
                                        <DateInput ID="diRecpDate" runat="server" DateFormat="MM-dd-yyyy" TabIndex="1">
                                        </DateInput>
                                    </telerik:RadDatePicker>
                                </td>
                                <td>
                                    <asp:Label ID="lblRwDescription" runat="server" Text="Description">
                                    </asp:Label>
                                </td>
                                <td>
                                    <telerik:RadTextBox ID="rtbRwDescription" runat="server" Width="170px" TabIndex="2">
                                    </telerik:RadTextBox>
                                </td>
                                <td>
                                    <asp:Label ID="lblGlDate" runat="server" Text="Gl Date">
                                    </asp:Label>
                                </td>
                                <td>
                                    <telerik:RadDatePicker ID="rdpGlDate" runat="server" Width="100px">
                                        <DateInput ID="diGlDate" runat="server" DateFormat="MM-dd-yyyy" TabIndex="3">
                                        </DateInput>
                                    </telerik:RadDatePicker>
                                </td>
                            </tr>
                        </table>
                        <table>
                            <tr>
                                <td align="center" colspan="6">
                                    <telerik:RadButton ID="rbFind" runat="server" AutoPostBack="false" Text="Find" TabIndex="4"
                                        ToolTip="Find" OnClientClicked="rbFind_OnClientClicked">
                                    </telerik:RadButton>
                                </td>
                            </tr>
                            <tr>
                                <td colspan="4">
                                    <telerik:RadGrid ID="rgReceiptBatch" runat="server" Width="600px" AllowSorting="true">
                                        <ClientSettings Selecting-AllowRowSelect="true">
                                            <ClientEvents OnGridCreated="rgReceiptBatch_OnGridCreated" OnCommand="rgReceiptBatch_OnCommand"
                                                OnRowSelected="rgReceiptBatch_OnRowSelected" />
                                            <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                        </ClientSettings>
                                        <MasterTableView AutoGenerateColumns="False" ClientDataKeyNames="FlxRecBchID" AllowMultiColumnSorting="true">
                                            <NoRecordsTemplate>
                                                <center>
                                                    No Flex Receipt records to display.</center>
                                            </NoRecordsTemplate>
                                            <Columns>
                                                <telerik:GridClientSelectColumn>
                                                    <HeaderStyle HorizontalAlign="center" Width="30px" />
                                                    <ItemStyle HorizontalAlign="Center" Width="30px" />
                                                </telerik:GridClientSelectColumn>
                                                <telerik:GridBoundColumn DataField="FlxRecBchID" FilterControlAltText="Filter FlxRecBchID column"
                                                    SortExpression="FlxRecBchID" UniqueName="FlxRecBchID" Display="false">
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn DataField="RecBchDate" FilterControlAltText="Filter RecBchDate column"
                                                    HeaderText="Date" SortExpression="RecBchDate" UniqueName="RecBchDate" DataFormatString="{0:dd-MMM-yyyy}">
                                                    <HeaderStyle Width="100px" Font-Bold="true" HorizontalAlign="Center" />
                                                    <ItemStyle Width="100px" HorizontalAlign="Center" VerticalAlign="top" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn DataField="Description" FilterControlAltText="Filter Description column"
                                                    HeaderText="Description" SortExpression="Description" UniqueName="Description">
                                                    <HeaderStyle Width="200px" Font-Bold="true" HorizontalAlign="Center" />
                                                    <ItemStyle Width="200px" HorizontalAlign="Left" VerticalAlign="top" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn DataField="GlDate" FilterControlAltText="Filter  GlDate column"
                                                    HeaderText="GL Date" SortExpression="GlDate" UniqueName="GlDate" DataFormatString="{0:dd-MMM-yyyy}">
                                                    <HeaderStyle Width="80px" Font-Bold="true" HorizontalAlign="Center" />
                                                    <ItemStyle Width="80px" HorizontalAlign="center" VerticalAlign="top" />
                                                </telerik:GridBoundColumn>
                                            </Columns>
                                        </MasterTableView>
                                    </telerik:RadGrid>
                                    <uc:ucHotKeys ID="ucHotKeys" runat="server" />
                                </td>
                            </tr>
                        </table>
                    </td>
                </tr>
            </table>
        </ContentTemplate>
    </telerik:RadWindow>
    </form>
</body>
</html>
