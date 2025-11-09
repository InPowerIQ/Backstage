<%@ Page Language="VB" AutoEventWireup="false" CodeFile="FlexReceiptsClientSide.aspx.vb"
    Inherits="Account_FlexReceiptsClientSide" %>

<%@ Register Src="~/Tools/ucHotKeys.ascx" TagName="ucHotKeys" TagPrefix="uc" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
    <style type="text/css">
        .RadGrid .rgBatchChanged
        {
            text-transform: uppercase !important;
        }
    </style>
</head>
<body>
    <form id="frmFlexReceipts" runat="server">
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
    <telerik:RadAjaxLoadingPanel ID="ralpFlexReceipts" runat="server">
    </telerik:RadAjaxLoadingPanel>
    <telerik:RadScriptBlock ID="rsbReceipts" runat="server">
        <script type="text/javascript">
            var browserWinHeight;
            var alertFlag = "YES";
            var docNumValProgFlag = "N", currEditRow;
            var FlexReceiptsXML = "";

            function pageLoad() {
                FlxRecQueryEmptyGrid();
                EmptyReceiptBatches();
                FlexReceiptsEmpty();

                var rgFlexReceipts = $find("<%= rgFlexReceipts.ClientID %>");
                rgFlexReceipts.get_masterTableView().hideFilterItem();
                $telerik.findElement(rgFlexReceipts.get_element(), "lnkClearFilter").style.display = "none";
                BindFlexReceipts();

                document.getElementById("<%= ibAddReceipt.ClientID %>").style.display = "none";
                document.getElementById("<%= rbDeleteReceipt.ClientID %>").style.display = "none";
                wsBackStage.GetServerCurrentDate(function GetServerCurrentDateSuccess(retDate) {
                    $find("<%= rdpDate.ClientID %>").set_selectedDate(retDate);
                    $find("<%= rdiGLDate.ClientID %>").set_selectedDate(retDate);
                }, function GetServerCurrentDateFailure(retVal) {
                    alert(retVal.get_message());
                });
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

            function rtsFlexReceipts_OnClientTabSelecting(sender, args) {
                var SelTab = sender.get_selectedTab().get_value();
                if ($find("rgFlexReceipts").get_masterTableView().get_dataItems() != 0) {
                    if (($find("rgFlexReceipts").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) || ($find("<%= rgFlexReceipts.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgFlexReceipts.ClientID %>").get_masterTableView())) == true) {
                        alert("Please save or cancel changes");
                        args.set_cancel(true);
                        return false;
                    }
                } if (SelTab == "Query") {
                    FlxRecQueryEmptyGrid();
                    ClearFilter();
                    return false;
                }
            }

            function ibSearchReceipt_OnClientClick(sender) {
                if (($find("<%= rgFlexReceipts.ClientID %>").get_masterTableView().get_dataItems().length != 0)) {
                    if (($find("<%= rgFlexReceipts.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) || $find("<%= rgFlexReceipts.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgFlexReceipts.ClientID %>").get_masterTableView()) == true) {
                        alert("Please save or cancel changes");
                        return false;
                    }
                }
                $find("<%= rdpRecpDate.ClientID%>").set_selectedDate(null);
                $find("<%= rtbRwDescription.ClientID%>").set_value("");
                $find("<%= rdpGlDate.ClientID%>").set_selectedDate(null);
                $find("<%= rwReceipts.ClientID %>").show();
                $find("<%= rgReceiptBatch.ClientID%>").clearSelectedItems();
                EmptyReceiptBatches();
                return false;


            }

            function rbFind_OnClientClicked(sender, args) {
                $find("<%= ralpFlexReceipts.ClientID %>").show("<%= rgReceiptBatch.ClientID %>");
                BindReceiptBatches();
            }

            function BindReceiptBatches() {
                $find("<%=ralpFlexReceipts.ClientID %>").show("<%=rgReceiptBatch.ClientID %>");
                var filterCond = "";
                var masterTableView = $find("<%= rgReceiptBatch.ClientID%>").get_masterTableView();
                if ($find("<%= rdpRecpDate.ClientID%>").get_selectedDate() != null) {
                    filterCond = filterCond + " AND rec_bch_date  = '" + $find("<%= rdpRecpDate.ClientID %>").get_selectedDate().format("dd-MMM-yyyy") + " ' ";
                }

                if ($find("<%= rtbRwDescription.ClientID%>").get_value() != "") {
                    filterCond = filterCond + " AND Description like '" + $find("<%= rtbRwDescription.ClientID %>").get_value().replace(/("|')/g, "") + "%'";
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
                $find("<%= ralpFlexReceipts.ClientID %>").hide("<%= rgReceiptBatch.ClientID %>");
                alert(result.get_message());
                return false;
            }

            function rgReceiptBatch_OnCommand(sender, args) {
                args.set_cancel(true);
                if (args.get_commandName() == "Sort") {
                    BindReceiptBatches();
                }
                return false;
            }

            function rgReceiptBatch_OnGridCreated(sender, args) {
                ResizeWindow();
                browserWinHeight = (browserWinHeight - 150);

                var scrollArea = sender.GridDataDiv;
                var provdecidedHt = browserWinHeight * 0.35;

                if (provdecidedHt < 50)
                    provdecidedHt = 50;

                if (scrollArea != null) {
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                    if (provdecidedHt > dataHeight) {
                        scrollArea.style.height = dataHeight + 12 + "px";
                        sender.GridHeaderDiv.style.marginRight = "0px";
                        sender.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                    }
                    else {
                        scrollArea.style.height = provdecidedHt + "px";
                        sender.GridHeaderDiv.style.marginRight = "17px";
                        sender.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                    }
                }
            }

            function rgReceiptBatch_OnRowSelected(sender, args) {
                document.getElementById("<%= hfRecBchID.ClientID %>").value = sender.get_masterTableView().get_selectedItems()[0].getDataKeyValue("FlxRecBchID");
                $find("<%=rwReceipts.ClientID %>").close();
                if (document.getElementById("<%= hfReqContext.ClientID %>").value != "View") {
                    document.getElementById("<%= ibAddReceipt.ClientID %>").style.display = "";
                    document.getElementById("<%= rbDeleteReceipt.ClientID %>").style.display = "";
                }
                $find("<%= rbSaveReceipt.ClientID %>").set_text("Update");
                $find("<%= rcbBank.ClientID %>").disable();
                BindReceiptsBatches();
            }

            function BindReceiptsBatches() {
                $find("<%= ralpFlexReceipts.ClientID %>").show("<%= tblFlexReceipts.ClientID %>");
                if (document.getElementById("<%= hfRecBchID.ClientID %>").value != "") {
                    $find('<%= ralpFlexReceipts.ClientID %>').show('<%= rgReceiptBatch.ClientID %>');
                    PageMethods.GetReceiptBatches(document.getElementById("<%= hfRecBchID.ClientID %>").value, BindBatchReceiptsSuccess, BindBatchReceiptsFailure);
                }
                return false;
            }

            function BindBatchReceiptsSuccess(retList) {
                if (retList.split("|")[0] == "SUCCESS") {
                    $find("<%= rdpDate.ClientID %>").set_selectedDate(new Date(retList.split("|")[1]));
                    $find("<%= rtbDescription.ClientID %>").set_value(retList.split("|")[2]);
                    $find("<%= rdiGLDate.ClientID %>").set_selectedDate(new Date(retList.split("|")[3]));
                    $find("<%= rcbBank.ClientID %>").get_items().clear();
                    $find("<%= rcbBank.ClientID %>").clearSelection();
                    $find("<%= rcbBank.ClientID %>").set_text(retList.split("|")[5]);
                    $find("<%= rcbBank.ClientID %>").set_value(retList.split("|")[4]);
                    $find("<%= rtbBankName.ClientID %>").set_value(retList.split("|")[6]);
                }
                else {
                    alert(retList.split("|")[1]);
                }
                BindFlexReceipts();
                $find('<%= ralpFlexReceipts.ClientID %>').hide('<%= tblFlexReceipts.ClientID %>');
                return false;
            }

            function BindBatchReceiptsFailure(result) {
                $find('<%= ralpFlexReceipts.ClientID %>').hide('<%= tblFlexReceipts.ClientID %>');
                alert(result.get_message());
            }

            function rcbBank_OnClientSelectedIndexChanged(sender, args) {
                $find("<%= rtbBankName.ClientID %>").set_value(sender.get_highlightedItem().get_attributes().getAttribute("description"));
            }

            function rcbBank_OnClientItemsRequested(sender, args) {
                if (sender.get_items().get_count() != 0) {
                    if (sender.get_items().getItem(0).get_text() != "Error" && sender.get_items().getItem(0).get_text() != "Session Expired") {
                        sender.commitChanges();
                    }
                    else if (sender.get_items().getItem(0).get_text() == "Session Expired") {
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
                                alert(sender.get_items().getItems(0).get_attributes().getAttribute("ErrMsg"));
                                sender.get_items().clear();
                                return false;
                            }
                        }
                    }
                }
            }

            function rcbBank_OnClientDropDownOpening(sender, args) {
                sender.requestItems(sender.get_text());
            }

            function rcbBank_OnClientItemsRequesting(sender, args) {
                args.get_context()["match"] = sender.get_text();
            }

            function rcbBank_OnClientDropDownClosed(sender, args) {
                if (sender.get_value() == "") {
                    $find(sender.get_id().replace("rcbBank", "rtbBankName")).set_value("");
                }
            }

            function defaultreceipt() {
                if (document.getElementById("<%= hfRecBchID.ClientID %>").value == "") {
                    $find("<%= ralpFlexReceipts.ClientID %>").show("<%= tblFlexReceipts.ClientID %>");
                    $find("<%= rdpDate.ClientID %>").set_selectedDate(null);
                    $find("<%= rtbDescription.ClientID %>").set_value("");
                    wsBackStage.GetServerCurrentDate(function GetServerCurrentDateSuccess(retDate) {
                        $find("<%= rdpDate.ClientID %>").set_selectedDate(retDate);
                        $find("<%= rdiGLDate.ClientID %>").set_selectedDate(retDate);
                    }, function GetServerCurrentDateFailure(retVal) {
                        alert(retVal.get_message());
                    });
                    $find("<%= rcbBank.ClientID %>").clearSelection();
                    $find("<%= rcbBank.ClientID %>").clearItems();
                    $find("<%= rtbBankName.ClientID %>").set_value("");
                    $find("<%= ralpFlexReceipts.ClientID %>").hide("<%= tblFlexReceipts.ClientID %>");
                }
            }


            function ibAddReceipt_OnClientClick(sender) {
                if ($find("<%= rgFlexReceipts.ClientID %>").get_masterTableView().get_dataItems().length != 0) {
                    if (($find("rgFlexReceipts").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) || ($find("<%= rgFlexReceipts.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgFlexReceipts.ClientID %>").get_masterTableView())) == true) {
                        alert("Please save or cancel changes.");
                        return false;
                    }
                }
                document.getElementById("<%= hfRecBchID.ClientID %>").value = "";
                document.getElementById("<%= ibAddReceipt.ClientID %>").style.display = "none";
                document.getElementById("<%= rbDeleteReceipt.ClientID %>").style.display = "none";
                $find("<%= rbSaveReceipt.ClientID %>").set_text("Save");
                defaultreceipt();
                BindFlexReceipts();
                $find("<%= rcbBank.ClientID %>").enable();
                return false;
            }

            function imgHotKeys_OnMouseOver(sender, args) {
                var grid = sender.id.split("_")[0];
                var radToolTip = $find("<%= ucHotKeys.ClientID %>" + "_rtHotKey");
                radToolTip.show();
                $telerik.findControl(document, "rtHotKey").set_targetControlID(sender.id);
                if (grid == "rgFlexReceipts") {
                    ShowHideHotKeys('N', 'Y', 'N', 'Y', 'N', 'N', 'N', 'N', 'N', 'N', 'N');
                }
            }

            //--------------------------------------------------- F3 Option Begin--------------------------------------------------------------------------//

            function GetSelectedItem() {
                var masterTableView = $find("<%= rgFlexReceipts.ClientID %>").get_masterTableView();
                var currentRecIndex = $find("<%= rgFlexReceipts.ClientID %>").get_batchEditingManager().get_currentlyEditedRow().id.split("__")[1];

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
                var totItemCount = $find("<%= rgFlexReceipts.ClientID %>").get_masterTableView().get_dataItems().length;
                for (itemIndex = 0; itemIndex < totItemCount; itemIndex++) {
                    if ($find("<%= rgFlexReceipts.ClientID %>").get_masterTableView().get_dataItems()[itemIndex].get_itemIndexHierarchical() < 0)
                        count++;
                    else
                        break;
                }
                return count;
            }

            function rcbFlxGroup_OnKeyDown(sender, eve) {
                if (eve.keyCode == '<%= Resources.ShortCutKeys.CopyField %>') {
                    eve.preventDefault();
                    var masterTableView = $find("<%= rgFlexReceipts.ClientID %>").get_masterTableView();
                    var lblGrpNum = "";
                    var lblLocation = "";
                    var rtbRepLocID = "";
                    if (GetSelectedItem() == false)
                        return false;

                    lblGrpNum = masterTableView.getCellByColumnUniqueName(selectedItem, "GRP_NUM").children[0].innerText.trim();
                    lblLocation = masterTableView.getCellByColumnUniqueName(selectedItem, "REP_LOC_CODE").children[0].innerText.trim();
                    rtbRepLocID = masterTableView.getCellByColumnUniqueName(selectedItem, "REP_LOC_ID").children[0].innerText.trim();
                    sender.control.get_items().clear();
                    sender.control.clearSelection();
                    sender.control.set_text(masterTableView.getCellByColumnUniqueName(selectedItem, "name").children[0].innerHTML.trim());
                    sender.control.set_value(rtbRepLocID.trim());
                    document.getElementById(sender.control.get_id().replace("name_rcbFlxGroup", "GRP_NUM_lblGrpNum")).innerHTML = lblGrpNum.trim();
                    document.getElementById(sender.control.get_id().replace("name_rcbFlxGroup", "REP_LOC_CODE_lblLocation")).innerHTML = lblLocation.trim();
                    $find(sender.control.get_id().replace("name_rcbFlxGroup", "REP_LOC_ID_rtbRepLocID")).set_value(rtbRepLocID.trim());
                }

            }

            function rtbDocumentNumber_OnKeyDown(sender, eve) {
                if (eve.keyCode == '<%= Resources.ShortCutKeys.CopyField %>') {
                    eve.preventDefault();
                    var DOCUMENT_NUM = "";

                    if (GetSelectedItem() == false)
                        return false;

                    DOCUMENT_NUM = $find("<%= rgFlexReceipts.ClientID %>").get_masterTableView().getCellByColumnUniqueName(selectedItem, "DOCUMENT_NUM").children[0].innerHTML;
                    sender.control.set_value(DOCUMENT_NUM.trim());
                }
            }

            function rcbReceiptType_OnKeyDown(sender, eve) {
                if (eve.keyCode == '<%= Resources.ShortCutKeys.CopyField %>') {
                    eve.preventDefault();
                    var RECEIPT_TYPE = "";

                    if (GetSelectedItem() == false)
                        return false;

                    RECEIPT_TYPE = $find("<%= rgFlexReceipts.ClientID %>").get_masterTableView().getCellByColumnUniqueName(selectedItem, "RECEIPT_TYPE").children[0].innerHTML;
                    sender.control.findItemByValue(RECEIPT_TYPE.trim()).select();
                }
            }

            function rntbAmount_OnKeyDown(sender, eve) {
                if (eve.keyCode == '<%= Resources.ShortCutKeys.CopyField %>') {
                    eve.preventDefault();
                    var AMOUNT = "";

                    if (GetSelectedItem() == false)
                        return false;

                    AMOUNT = $find("<%= rgFlexReceipts.ClientID %>").get_masterTableView().getCellByColumnUniqueName(selectedItem, "AMOUNT").children[0].innerHTML;
                    sender.control.set_value(AMOUNT.trim());
                }
            }

            function rtbMEMO_OnKeyDown(sender, eve) {
                if (eve.keyCode == '<%= Resources.ShortCutKeys.CopyField %>') {
                    eve.preventDefault();
                    var MEMO = "";

                    if (GetSelectedItem() == false)
                        return false;

                    MEMO = $find("<%= rgFlexReceipts.ClientID %>").get_masterTableView().getCellByColumnUniqueName(selectedItem, "MEMO").children[0].innerText.trim();
                    sender.control.set_value(MEMO.trim());
                }
            }

            //--------------------------------------------------- F3 Option End--------------------------------------------------------------------------//

            //--------------------------------------------------- F6 Option Begin--------------------------------------------------------------------------//

            function rgFlexReceipts_OnKeyDown(sender, evt) {
                // F6 Shortcut
                if (evt.keyCode == '<%= Resources.ShortCutKeys.AddNewRecord %>') {
                    evt.preventDefault();
                    if (document.getElementById("<%= hfRecBchID.ClientID %>").value == "") {
                        alert("Please select/create a Receipt Batch");
                        return false;
                    }
                    else {
                        if (docNumValProgFlag == "N" && document.getElementById("<%= hfRecBchID.ClientID %>").value != "") {
                            var rgFlexReceipts = $find("<%= rgFlexReceipts.ClientID %>");
                            rgFlexReceipts.clearSelectedItems();
                            rgFlexReceipts.ClientSettings.AllowRowSelect = false;
                            rgFlexReceipts.get_batchEditingManager().addNewRecord(rgFlexReceipts.get_masterTableView());
                            rgFlexReceipts_OnGridCreated((rgFlexReceipts), '');
                        }
                    }
                }
            }

            //---------------------------------------------------  F6 Option End--------------------------------------------------------------------------//

            //---------------------------------------------------Flex Receipts Tab--------------------------------------------------------------------------//

            function rgFlexReceipts_OnGridCreated(sender, args) {
                ResizeWindow();
                var otherCtrlHt = 200;
                var decideHeight = (browserWinHeight - otherCtrlHt) * 0.70;
                var scrollArea = sender.GridDataDiv;
                var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                if (decideHeight > dataHeight) {
                    scrollArea.style.height = dataHeight + 17 + "px";
                    sender.GridHeaderDiv.style.marginRight = "0px";
                    sender.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                }
                else {
                    scrollArea.style.height = decideHeight + "px";
                    sender.GridHeaderDiv.style.marginRight = "17px";
                    sender.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                }
            }

            function imgRefresh_OnClientClick(sender) {
                if (document.getElementById("<%= hfRecBchID.ClientID %>").value == "") {
                    alert("Please select/create a Receipt Batch");
                    return false;
                }
                var GridHasChanges = $find("<%=rgFlexReceipts.ClientID %>").get_batchEditingManager().hasChanges($find("<%=rgFlexReceipts.ClientID %>").get_masterTableView());
                if (GridHasChanges == false) {
                    BindFlexReceipts();
                }
                else {
                    alert("Please save or cancel changes");
                }
                return false;
            }

            function lnkShowHideFilter_OnClientClick(sender) {
                if (document.getElementById("<%= hfRecBchID.ClientID %>").value == "") {
                    alert("Please select/create a Receipt Batch");
                    return false;
                }
                if ($find("<%= rgFlexReceipts.ClientID %>").get_masterTableView().get_dataItems().length != 0) {
                    if (($find("rgFlexReceipts").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) || ($find("<%= rgFlexReceipts.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgFlexReceipts.ClientID %>").get_masterTableView())) == true) {
                        alert("Please save or cancel changes.");
                        return false;
                    }
                }
                if (sender.innerHTML == "Show Filter") {
                    $find("<%= rgFlexReceipts.ClientID %>").get_masterTableView().showFilterItem();
                    sender.innerHTML = "Hide Filter";
                    $telerik.findElement($find("<%= rgFlexReceipts.ClientID %>").get_element(), "lnkClearFilter").style.display = "";
                }
                else {
                    $find("<%= rgFlexReceipts.ClientID %>").get_masterTableView().hideFilterItem();
                    sender.innerHTML = "Show Filter";
                    $telerik.findElement($find("<%= rgFlexReceipts.ClientID %>").get_element(), "lnkClearFilter").style.display = "none";
                    clearFilterFlexReceipts();

                }
                rgFlexReceipts_OnGridCreated($find("<%= rgFlexReceipts.ClientID %>"), "");
                return false;
            }

            function lnkClearFilter_OnClientClick(sender) {
                if ($find("<%= rgFlexReceipts.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgFlexReceipts.ClientID %>").get_masterTableView()) == true) {
                    alert("Please save or cancel changes");
                    return false;
                }
                clearFilterFlexReceipts();
                return false;
            }

            function clearFilterFlexReceipts() {
                var rgFlexReceipts = $find("<%= rgFlexReceipts.ClientID %>");
                var filterRow = $telerik.$(rgFlexReceipts.get_element()).find(".rgFilterRow");

                rgFlexReceipts.get_masterTableView().get_filterExpressions().clear();
                $telerik.findElement(filterRow[0], "name").value = "";
                $telerik.findElement(filterRow[0], "GRP_NUM").value = "";
                $telerik.findElement(filterRow[0], "DOCUMENT_NUM").value = "";
                var rcbFilterReceiptType = $telerik.findControl(filterRow[0], "rcbFilterReceiptType");
                if (rcbFilterReceiptType.get_value() != "All")
                    rcbFilterReceiptType.findItemByText("All").select();
                $telerik.findElement(filterRow[0], "AMOUNT").value = "";
                $telerik.findElement(filterRow[0], "REP_LOC_CODE").value = "";
                $telerik.findElement(filterRow[0], "MEMO").value = "";
                BindFlexReceipts();
                return false;
            }

            function AddNewRecord_OnClientClick(sender) {

                var rgFlexReceipts = $find("<%= rgFlexReceipts.ClientID %>");
                var lnkShowHideFilter = $telerik.findElement($find("<%= rgFlexReceipts.ClientID %>").get_element(), "lnkShowHideFilter");
                if (lnkShowHideFilter.innerHTML == "Hide Filter") {
                    alert("Please Hide Filter");
                    return false;
                }
                else if (document.getElementById("<%= hfRecBchID.ClientID %>").value == "") {
                    alert("Please select/create a Receipt Batch");
                }
                else {
                    rgFlexReceipts.get_batchEditingManager().addNewRecord(rgFlexReceipts.get_masterTableView());
                }
                rgFlexReceipts_OnGridCreated($find("<%= rgFlexReceipts.ClientID%>"), '');
                return false;
            }

            function BindFlexReceipts() {
                $find("<%= ralpFlexReceipts.ClientID %>").show("<%= tblFlexReceipts.ClientID %>");
                if ($find("<%= rgFlexReceipts.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgFlexReceipts.ClientID %>").get_masterTableView()) == true) {
                    ClearBatchEditingChanges($find("<%= rgFlexReceipts.ClientID%>"));
                }
                DeleteNegativeIndexItem($find("<%= rgFlexReceipts.ClientID%>"));
                PageMethods.GetReceipts(document.getElementById("<%= hfRecBchID.ClientID %>").value, $find("<%= rgFlexReceipts.ClientID %>").get_masterTableView().get_sortExpressions().toString(), $find("<%= rgFlexReceipts.ClientID %>").get_masterTableView().get_filterExpressions().toList(), GetReceiptsSuccess, GetReceiptsFailure);
                return false;
            }

            function GetReceiptsSuccess(ReceiptList) {
                var masterTableView = $find("<%= rgFlexReceipts.ClientID %>").get_masterTableView();
                if (ReceiptList.length > 0) {
                    if (ReceiptList[0].ErrMsg == "SUCCESS") {
                        masterTableView.set_dataSource(ReceiptList);
                        masterTableView.clearSelectedItems();
                        masterTableView.dataBind();
                        rgFlexReceipts_OnGridCreated($find("<%= rgFlexReceipts.ClientID %>"), '');
                        if (masterTableView.get_selectedItems().length == 0)
                            masterTableView.selectItem(masterTableView.get_dataItems()[0].get_element());
                    }
                    else {
                        alert(ReceiptList[0].ErrMsg);
                    }
                }
                else {
                    FlexReceiptsEmpty();
                }
                rgFlexReceipts_OnGridCreated($find("<%= rgFlexReceipts.ClientID %>"), '');
                $find("<%= ralpFlexReceipts.ClientID %>").hide("<%= tblFlexReceipts.ClientID %>");
                return false;
            }

            function GetReceiptsFailure(result) {
                $find("<%= ralpFlexReceipts.ClientID %>").hide("<%= tblFlexReceipts.ClientID %>");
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

            function ClearBatchEditingChanges(sender) {
                $find("<%= rlbFlexrecep.ClientID %>").get_items().clear();
                $find("<%= rlbDocNumValClient.ClientID %>").get_items().clear();
                sender.get_batchEditingManager()._changes = {};
                $('#' + sender.get_id() + ' td.rgBatchChanged').removeClass('rgBatchChanged');
                sender.repaint();
                return false;
            }

            function EmptyReceiptBatches() {
                $find("<%= rgReceiptBatch.ClientID %>").get_masterTableView().clearSelectedItems();
                $find("<%= rgReceiptBatch.ClientID %>").get_masterTableView().set_dataSource(new Array());
                $find("<%= rgReceiptBatch.ClientID %>").get_masterTableView().dataBind();
                $find("<%= rwReceipts.ClientID %>").set_height(210);
                $find("<%= rgReceiptBatch.ClientID %>").GridDataDiv.style.height = "25px"
                $find("<%= rdpRecpDate.ClientID%>").get_dateInput().focus();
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
            }

            function FlexReceiptsEmpty(sender, args) {
                $find("<%= rgFlexReceipts.ClientID%>").get_masterTableView().set_dataSource(new Array());
                $find("<%= rgFlexReceipts.ClientID%>").get_masterTableView().dataBind();
                rgFlexReceipts_OnGridCreated($find("<%= rgFlexReceipts.ClientID %>"), '');
            }

            function rcbFlxGroup_OnClientItemsRequesting(sender, args) {
                sender.trackChanges();
                args.get_context()["matchStr"] = sender.get_text();
                args.get_context()["billable_flag"] = "Y";
                args.get_context()["page_name"] = "FLEX_RECEIPTS";
            }

            function rcbFlxGroup_OnClientKeyPressing(sender, args) {
                if (sender.get_highlightedItem() != null) {
                    if ((args.get_domEvent().keyCode == "13") || (args.get_domEvent().keyCode == "9")) {
                        sender.set_value(sender.get_highlightedItem().get_value());
                    }
                }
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

            function rcbFlxGroup_OnClientDropDownClosed(sender, args) {
                var lblEGroupNum = document.getElementById(sender.get_id().replace("name_rcbFlxGroup", "GRP_NUM_lblGrpNum"));
                var lblELocation = document.getElementById(sender.get_id().replace("name_rcbFlxGroup", "REP_LOC_CODE_lblLocation"));
                var rtbRepLocID = $find(sender.get_id().replace("name_rcbFlxGroup", "REP_LOC_ID_rtbRepLocID"));
                if (sender.get_value() != "") {
                    if (sender.get_value() == sender.get_highlightedItem().get_value()) {
                        if (sender.get_value() != rtbRepLocID.get_value()) {
                            var group_num = sender.get_highlightedItem().get_attributes().getAttribute("grpnum");
                            lblEGroupNum.innerHTML = group_num;
                            var rep_loc_code = sender.get_highlightedItem().get_attributes().getAttribute("rep_loc_code");
                            lblELocation.innerHTML = rep_loc_code;
                            rtbRepLocID.set_value(sender.get_value());
                        }
                    }
                }
                else {
                    sender.set_text("");
                    lblEGroupNum.innerHTML = "";
                    lblELocation.innerHTML = "";
                    rtbRepLocID.set_value("");
                    sender.get_items().clear();
                }
                if (rtbRepLocID.get_value() == "") {
                    var masterTableView = $find("<%= rgFlexReceipts.ClientID %>").get_masterTableView();
                    if (GetSelectedItem() == false)
                        return false;
                    if (sender.get_text() != "") {
                        REP_LOC_ID = masterTableView.getCellByColumnUniqueName(selectedItem, "REP_LOC_ID").children[0].innerHTML;
                        rtbRepLocID.set_value(REP_LOC_ID.trim());
                        lblEGroupNum.innerHTML = masterTableView.getCellByColumnUniqueName(selectedItem, "GRP_NUM").children[0].innerHTML;
                        lblELocation.innerHTML = masterTableView.getCellByColumnUniqueName(selectedItem, "REP_LOC_CODE").children[0].innerHTML;
                    }
                }

                var rep_loc_id = rtbRepLocID.get_value();
                var doc_num = $telerik.findControl($find("rgFlexReceipts").get_batchEditingManager().get_currentlyEditedRow(), "rtbDocumentNumber").get_value();
                if (doc_num != "" && rep_loc_id != "") {
                    docNumValProgFlag = "Y";
                    var flx_rec_id = "";
                    if ($find("rgFlexReceipts").get_batchEditingManager().get_currentlyEditedRow().id.toString().indexOf("-") == -1) {
                        flx_rec_id = $find("rgFlexReceipts").get_masterTableView().get_dataItems()[sender.get_element().parentNode.parentNode.parentNode.rowIndex - 1].getDataKeyValue("flx_rec_id");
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

            function rntbAmount_OnBlur(sender, args) {
                if (sender.get_value() == "0") {
                    sender.set_value("");
                    alert("Please enter Amount");
                    sender.focus();
                    return false;
                }
            }


            function rbSaveUpdateDel_OnClientClicking(sender, args) {
                if ($find("<%= rgFlexReceipts.ClientID %>").get_masterTableView().get_dataItems().length != 0) {
                    if (($find("rgFlexReceipts").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) || ($find("<%= rgFlexReceipts.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgFlexReceipts.ClientID %>").get_masterTableView())) == true) {
                        alert("Please save or cancel changes.");
                        return false;
                    }
                }
                if ($telerik.findControl(document, "rdpDate").get_selectedDate() == null) {
                    alert("Please select Date");
                    args.set_cancel(true);
                }

                else if ($telerik.findControl(document, "rtbDescription").get_value() == "") {
                    alert("Please enter Description");
                    args.set_cancel(true);

                }

                else if ($telerik.findControl(document, "rdiGLDate").get_value() == "") {
                    alert("Please select GLDate");
                    args.set_cancel(true);

                }

                else if ($telerik.findControl(document, "rcbBank").get_value() == "") {
                    alert("Please select BankAccount");
                    args.set_cancel(true);

                }

                else if ($telerik.findControl(document, "rtbBankName").get_value() == "") {
                    alert("Please select BanK Name");
                    args.set_cancel(true);

                }
                else {
                    if (sender.get_text() == "Save" || sender.get_text() == "Update") {
                        $find("<%= ralpFlexReceipts.ClientID %>").show("<%= tblFlexReceipts.ClientID %>");
                        if (sender.get_text() == "Save") {
                            mode = "INSERT";
                            $find("<%= rcbBank.ClientID %>").disable();
                        }
                        else { mode = "UPDATE"; }
                        PageMethods.BatchOperation(mode, document.getElementById("<%= hfRecBchID.ClientID %>").value, $find("<%= rdpDate.ClientID %>").get_selectedDate().format("dd-MMM-yy"),
                        $find("<%= rtbDescription.ClientID %>").get_value(), $find("<%= rdiGLDate.ClientID %>").get_selectedDate().format("dd-MMM-yy"), $find("<%= rcbBank.ClientID %>").get_value(),
                         BatchSuccess, BatchFailure);
                    }
                    else {
                        var batchID = document.getElementById("<%= hfRecBchID.ClientID %>").value;
                        $find("<%= rcbBank.ClientID %>").enable();
                        var delConfirm = confirm("Are you sure you want to delete this Batch - " + $find("<%= rdpDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy") + " ?");
                        if (batchID != "" && delConfirm) {
                            $find("<%= ralpFlexReceipts.ClientID %>").show("<%= tblFlexReceipts.ClientID %>");
                            PageMethods.BatchOperation("DELETE", batchID, "", "", "", "", BatchSuccess, BatchFailure);
                        }
                    }
                }
            }

            function BatchSuccess(result) {
                if (result.split("|")[0] == "SUCCESS") {
                    if (result.split("|")[2] == "INSERT" || result.split("|")[2] == "UPDATE") {
                        document.getElementById("<%= hfRecBchID.ClientID %>").value = result.split("|")[1];
                        document.getElementById("<%= ibAddReceipt.ClientID %>").style.display = "";
                        document.getElementById("<%= rbDeleteReceipt.ClientID %>").style.display = "";
                        $find("<%= rbSaveReceipt.ClientID %>").set_text("Update");
                        $find("<%= rcbBank.ClientID %>").disable();
                    }
                    else {
                        document.getElementById("<%= hfRecBchID.ClientID %>").value = "";
                        defaultreceipt();
                        document.getElementById("<%= ibAddReceipt.ClientID %>").style.display = "none";
                        document.getElementById("<%= rbDeleteReceipt.ClientID %>").style.display = "none";
                        $find("<%= rbSaveReceipt.ClientID %>").set_text("Save");
                        $find("<%= rcbBank.ClientID %>").enable();
                    }
                }
                else {
                    alert(result.split("|")[1]);
                }
                BindFlexReceipts();
                $find("<%= ralpFlexReceipts.ClientID %>").hide("<%= tblFlexReceipts.ClientID %>");
            }

            function BatchFailure(result) {
                $find("<%= ralpFlexReceipts.ClientID %>").hide("<%= tblFlexReceipts.ClientID %>");
                alert(result.get_message());
            }


            function rbCancel_OnClientClicking(sender, args) {
                if ($find("rgFlexReceipts").get_masterTableView().get_dataItems().length != 0) {
                    if (($find("rgFlexReceipts").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) || ($find("rgFlexReceipts").get_batchEditingManager().hasChanges($find("rgFlexReceipts").get_masterTableView())) == true) {
                        alert("Please save or cancel changes.");
                        return false;
                    }
                }
                if (document.getElementById("<%= hfRecBchID.ClientID %>").value == "") {
                    defaultreceipt();
                }
                else {
                    ClearBatchEditingChanges($find("<%= rgFlexReceipts.ClientID %>"));
                    BindReceiptsBatches();
                }
                return false;

            }

            function rbRecBchPrint_OnClientClicking(sender, args) {

                if ($find("rgFlexReceipts").get_masterTableView().get_dataItems().length != 0) {
                    if (($find("rgFlexReceipts").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) || $find("<%= rgFlexReceipts.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgFlexReceipts.ClientID %>").get_masterTableView())) {
                        alert("Please save or cancel changes.");
                        return false;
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
                  // If Show_Report_Button="Y" and Default_to_trdx ="Y(or)N"
                 // If NewTechnology and rdf radio buttons are created
                if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                    var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                    var i;
                    for (i = 0; i < radioLength; i++) {
                        if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                            if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                PageMethods.RunFlexReceiptsListReport(param, RunReportSuccess, RunReportFailure);
                                break;
                            }
                            else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                wsBackStage.GetReportFileName("flex_receipts_list", "PDF", param, RunReportSuccess, RunReportFailure);
                                break;
                            }
                        }
                    }
                }
                //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"
                else {
                    if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                        wsBackStage.GetReportFileName("flex_receipts_list", "PDF", param, RunReportSuccess, RunReportFailure);
                    }
                    else {
                        PageMethods.RunFlexReceiptsListReport(param, RunReportSuccess, RunReportFailure);
                    }
                }
            }

            function RunReportSuccess(retVal) {
                if (retVal.split("|")[0] == "SUCCESS") {
                    document.getElementById("<%= hfReportName.ClientID %>").value = retVal.split("|")[1];
                    $find("<%= rbFile.ClientID %>").click();
                }
                else {
                    alert(retVal.split("|")[1]);
                }
                $find("<%= ralpFlexReceipts.ClientID %>").hide("<%= tblFlexReceipts.ClientID %>");
            }

            function RunReportFailure(result) {
                $find("<%= ralpFlexReceipts.ClientID %>").hide("<%= tblFlexReceipts.ClientID %>");
                alert(result.get_message());
            }

            function rgFlexReceipts_OnCommand(sender, args) {
                args.set_cancel(true);
                if (args.get_commandName() == "Sort" || args.get_commandName() == "Filter") {
                    if ($find("rgFlexReceipts").get_masterTableView().get_dataItems() != 0) {
                        if (($find("rgFlexReceipts").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) || ($find("<%= rgFlexReceipts.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgFlexReceipts.ClientID %>").get_masterTableView())) == true) {
                            alert("Please save or cancel changes");
                            args.set_cancel(true);
                            return false;
                        }
                    }
                    BindFlexReceipts();
                }
            }

            function ibSaveChanges_OnClientClick(sender) {
                FlexReceiptsXML = "";
                if (!Page_ClientValidate("vgFlxReceipts")) {
                    args.set_cancel(true);
                    return false;
                }
                if (docNumValProgFlag == "N") {
                    var rgFlexReceipts = $find("<%= rgFlexReceipts.ClientID %>");
                    var masterTableView = $find("<%= rgFlexReceipts.ClientID %>").get_masterTableView();
                    var GridHasChanges = rgFlexReceipts.get_batchEditingManager().hasChanges(masterTableView);
                    if (GridHasChanges == true) {
                        FormFlexReceiptsXML();
                        $find("<%= ralpFlexReceipts.ClientID %>").show("<%= tblFlexReceipts.ClientID %>");
                        PageMethods.ManageFlexReceiptsXML("<flex_recpts>" + FlexReceiptsXML + "</flex_recpts>", ManageFlexReceiptsXMLSuccess, ManageFlexReceiptsXMLFailure);
                    }
                    else {
                        alert("No changes to save");
                    }
                }
                return false;
            }

            function ManageFlexReceiptsXMLSuccess(result) {
                if (result.split("|")[0] == "ERROR") {
                    alert(result.split("|")[1]);
                }
                else {
                    BindFlexReceipts();
                }
                $find("<%= ralpFlexReceipts.ClientID %>").hide("<%= tblFlexReceipts.ClientID %>");
            }

            function ManageFlexReceiptsXMLFailure(result) {
                $find("<%= ralpFlexReceipts.ClientID %>").hide("<%= tblFlexReceipts.ClientID %>");
                alert(result.get_message());
            }

            function FormFlexReceiptsXML() {
                var result;
                var dataItem;
                var ReplaceSpecialChars = { "<": "~CHR(60)~", ">": "~CHR(62)~", "&": "~CHR(38)~", '"': "~CHR(34)~", "'": "~CHR(39)~" };
                FlexReceiptsXML = "";

                //Inserting
                var masterTableView = $find("<%= rgFlexReceipts.ClientID %>").get_masterTableView();
                var rgFlexReceipts = $find("<%= rgFlexReceipts.ClientID %>");
                var dataItemCount = masterTableView.get_dataItems().length;
                var flx_rec_id, receipt_type, doc_num, rep_loc_id, amount, memo;
                for (itemIndex = 0; itemIndex < dataItemCount; itemIndex++) {
                    dataItem = masterTableView.get_dataItems()[itemIndex];
                    if (dataItem.get_itemIndexHierarchical() < 0) {
                        receipt_type = rgFlexReceipts.get_batchEditingManager().getCellValue(dataItem.get_cell("RECEIPT_TYPE"));
                        doc_num = rgFlexReceipts.get_batchEditingManager().getCellValue(dataItem.get_cell("DOCUMENT_NUM"));
                        rep_loc_id = rgFlexReceipts.get_batchEditingManager().getCellValue(dataItem.get_cell("REP_LOC_ID"));
                        amount = rgFlexReceipts.get_batchEditingManager().getCellValue(dataItem.get_cell("AMOUNT")).replace(/,/g, '');
                        memo = rgFlexReceipts.get_batchEditingManager().getCellValue(dataItem.get_cell("MEMO"));
                        if (memo != null) {
                            memo = memo.replace(/<|>|&|"|'/g, function (match) { return ReplaceSpecialChars[match] });
                        }
                        else {
                            memo = "";
                        }
                        FlexReceipts_XMLForm("", receipt_type, doc_num, rep_loc_id, amount, memo, "INSERT");
                    }
                    else
                        break;
                }

                //Updating
                var rlbFlexrecep = $find("<%= rlbFlexrecep.ClientID %>");
                var listBoxItemCount = rlbFlexrecep.get_items().get_count();
                var item;
                for (listItemIndex = 0; listItemIndex < listBoxItemCount; listItemIndex++) {
                    item = rlbFlexrecep.getItem(listItemIndex);
                    var memo = item.get_text().split("|")[4].replace(/<|>|&|"|'/g, function (match) { return ReplaceSpecialChars[match] });
                    FlexReceipts_XMLForm(item.get_value(), item.get_text().split("|")[2], item.get_text().split("|")[1], item.get_text().split("|")[0], item.get_text().split("|")[3].replace(/,/g, ''), memo, "UPDATE");
                }
            }

            function FlexReceipts_XMLForm(flx_rec_id, receipt_type, doc_num, rep_loc_id, amount, memo, Mode) {
                FlexReceiptsXML = FlexReceiptsXML + "<flx_rcp><flx_rec_id>" + flx_rec_id + "</flx_rec_id>";
                FlexReceiptsXML = FlexReceiptsXML + "<receipt_type>" + receipt_type + "</receipt_type>";
                FlexReceiptsXML = FlexReceiptsXML + "<doc_num>" + doc_num + "</doc_num>";
                FlexReceiptsXML = FlexReceiptsXML + "<rep_loc_id>" + rep_loc_id + "</rep_loc_id>";
                FlexReceiptsXML = FlexReceiptsXML + "<flx_rec_bch_id>" + document.getElementById("<%= hfRecBchID.ClientID %>").value + "</flx_rec_bch_id>";
                FlexReceiptsXML = FlexReceiptsXML + "<amount>" + amount + "</amount>";
                FlexReceiptsXML = FlexReceiptsXML + "<memo>" + memo + "</memo>";
                FlexReceiptsXML = FlexReceiptsXML + "<opmode>" + Mode + "</opmode></flx_rcp>";
            }

            function ibCancelChanges_OnClientClick(sender) {
                var rgFlexReceipts = $find("<%= rgFlexReceipts.ClientID %>");
                if (docNumValProgFlag == "N") {
                    if (document.getElementById("<%= hfRecBchID.ClientID %>").value == "") {
                        alert("Please select Group");
                        return false;
                    }
                    else if (rgFlexReceipts.get_batchEditingManager().hasChanges(rgFlexReceipts.get_masterTableView())) {
                        if (!confirm("There are unsaved changes. Are you sure you want to continue?")) {
                            return false;
                        }
                    }
                }
                ClearBatchEditingChanges(rgFlexReceipts);
                DeleteNegativeIndexItem(rgFlexReceipts);
                BindFlexReceipts();
                return false;
            }

            function rtbDocumentNumber_OnBlur(sender, args) {
                if ($find("rgFlexReceipts").get_batchEditingManager().get_currentlyEditedRow() != null) {
                    var doc_num = $telerik.findControl($find("rgFlexReceipts").get_batchEditingManager().get_currentlyEditedRow(), "rtbDocumentNumber").get_value();
                    var rep_loc_id = $telerik.findControl($find("rgFlexReceipts").get_batchEditingManager().get_currentlyEditedRow(), "rtbRepLocID").get_value();
                    if (doc_num != "" && rep_loc_id != "") {
                        docNumValProgFlag = "Y";
                        var flx_rec_id = "";
                        if ($find("rgFlexReceipts").get_batchEditingManager().get_currentlyEditedRow().id.toString().indexOf("-") == -1) {
                            flx_rec_id = $find("rgFlexReceipts").get_masterTableView().get_dataItems()[sender.get_element().parentNode.parentNode.parentNode.parentNode.rowIndex - 1].getDataKeyValue("flx_rec_id");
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

            function validateDocNumSuccess(retVal) {
                var firstItemIndex;
                var itemIndex;
                docNumValProgFlag = "N";
                if (retVal != "SUCCESS") {
                    retVal = retVal.split("|");
                    firstItemIndex = $find("rgFlexReceipts").get_masterTableView().get_dataItems()[0].get_itemIndex();
                    alert(retVal[0]);
                    itemIndex = retVal[1];
                    $find("<%= rgFlexReceipts.ClientID%>").get_batchEditingManager().openRowForEdit($find("rgFlexReceipts").get_masterTableView().get_dataItems()[itemIndex - firstItemIndex].get_element());
                    $telerik.findControl($find("rgFlexReceipts").get_batchEditingManager().get_currentlyEditedRow(), "rtbDocumentNumber").set_value("");
                }
            }

            function validateDocNumFailure(retval) {
                alert(retval.get_message());
                docNumValProgFlag = "N";
                $find("<%= rgFlexReceipts.ClientID%>").get_batchEditingManager().openRowForEdit(currEditRow);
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

            function cvGroup_ClientValidationFunction(sender, args) {
                var rtbRepLocID = $find(sender.id.replace("name_cvGroup", "REP_LOC_ID_rtbRepLocID"));
                if (rtbRepLocID.get_value() == "") {
                    args.IsValid = false;
                }
                else {
                    args.IsValid = true;
                }
            }

            function rgFlexReceipts_OnBatchEditOpened(sender, args) {
                if (args.get_columnUniqueName() == "AMOUNT") {
                    var AMOUNT = $telerik.findControl(args.get_cell(), "rntbAmount");
                    if (AMOUNT.get_value() == "")
                        AMOUNT.set_value("");
                }

                if (args.get_columnUniqueName() == "RECEIPT_TYPE") {
                    var rcbReceiptType = $telerik.findControl(args.get_cell(), "rcbReceiptType");
                    if (rcbReceiptType.get_text() == "") {
                        rcbReceiptType.findItemByValue("CHECK").select();
                    }
                }
                if (args.get_columnUniqueName() == "name") {
                    if ($telerik.findControl(args.get_cell(), "rcbFlxGroup") != null) {
                        $telerik.findControl(args.get_cell(), "rcbFlxGroup").clearItems();
                    }
                }

            }

            function rgFlexReceipts_OnBatchEditClosed(sender, args) {
                if (args.get_columnUniqueName() == "AMOUNT") {
                    rgFlexReceipts_OnGridCreated($find("<%= rgFlexReceipts.ClientID %>"), '');
                }
            }

            function rgFlexReceipts_OnRowDataBound(sender, args) {
                var lblMEMO = args.get_item().findElement("lblMEMO");
                if (lblMEMO != null) {
                    if (args.get_dataItem()["MEMO"] != null)
                        lblMEMO.innerHTML = args.get_dataItem()["MEMO"];
                    else
                        lblMEMO.innerHTML = "";
                }

                if (args.get_item().findElement("FlxrecpDelCmdClmn") != null) {
                    document.getElementById(args.get_item().findElement("FlxrecpDelCmdClmn").id).setAttribute("flx_rec_id", args.get_dataItem()["flx_rec_id"]);
                    document.getElementById(args.get_item().findElement("FlxrecpDelCmdClmn").id).setAttribute("name", args.get_dataItem()["name"]);
                    document.getElementById(args.get_item().findElement("FlxrecpDelCmdClmn").id).setAttribute("INDEX", args.get_item().get_itemIndexHierarchical());
                    document.getElementById(args.get_item().findElement("FlxrecpDelCmdClmn").id).setAttribute("onclick", "javascript:return DeleteFlexReceipt(this);");
                }
            }

            function DeleteFlexReceipt(sender) {
                if ($find("<%= rgFlexReceipts.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgFlexReceipts.ClientID %>").get_masterTableView()) == true) {
                    alert("Please save or cancel changes");
                    return false;
                }
                var masterTableView = $find("<%=rgFlexReceipts.ClientID %>").get_masterTableView();
                var flx_rec_id = sender.getAttribute("flx_rec_id");
                var name = sender.getAttribute("name");
                var rgFlexReceipts = $find("<%= rgFlexReceipts.ClientID%>");
                masterTableView.selectItem(masterTableView.get_dataItems()[sender.getAttribute("INDEX")].get_element());
                if (confirm("Are you sure you want to delete " + name + "?")) {
                    if (rgFlexReceipts.get_batchEditingManager().hasChanges(rgFlexReceipts.get_masterTableView()) == false) {
                        FlexReceiptsXML = "";
                        FlexReceipts_XMLForm(flx_rec_id, '', '', '', '', '', 'DELETE');
                        $find("<%= ralpFlexReceipts.ClientID %>").show("<%= tblFlexReceipts.ClientID %>");
                        PageMethods.ManageFlexReceiptsXML("<flex_recpts>" + FlexReceiptsXML + "</flex_recpts>", ManageFlexReceiptsXMLSuccess, ManageFlexReceiptsXMLFailure);
                    }
                    else {
                        alert("Please save or cancel changes");
                    }
                }
                return false;
            }

            function rgFlexReceipts_OnBatchEditCellValueChanged(sender, args) {
                if (args.get_row().id.toString().indexOf("-") == -1) {
                    if (args.get_columnUniqueName() == "RECEIPT_TYPE" || args.get_columnUniqueName() == "DOCUMENT_NUM" || args.get_columnUniqueName() == "REP_LOC_ID" || args.get_columnUniqueName() == "AMOUNT" || args.get_columnUniqueName() == "MEMO") {
                        var dataItem = args.get_row().control;
                        var rep_loc_id, recep_type, doc_num, amt, memo;
                        var flx_rec_id = dataItem.getDataKeyValue("flx_rec_id");
                        var old_recep_type = dataItem.getDataKeyValue("RECEIPT_TYPE");
                        var old_doc_num = dataItem.getDataKeyValue("DOCUMENT_NUM");
                        var old_rep_loc_id = dataItem.getDataKeyValue("REP_LOC_ID");
                        var old_amt = dataItem.getDataKeyValue("AMOUNT");
                        var old_memo = dataItem.getDataKeyValue("MEMO");

                        if (args.get_columnUniqueName() == "REP_LOC_ID") {
                            rep_loc_id = args.get_editorValue();
                            recep_type = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "RECEIPT_TYPE"));
                            doc_num = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "DOCUMENT_NUM"));
                            amt = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "AMOUNT"));
                            memo = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "MEMO"));
                        }

                        else if (args.get_columnUniqueName() == "RECEIPT_TYPE") {
                            recep_type = args.get_editorValue();
                            rep_loc_id = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "REP_LOC_ID"));
                            doc_num = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "DOCUMENT_NUM"));
                            amt = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "AMOUNT"));
                            memo = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "MEMO"));
                        }

                        else if (args.get_columnUniqueName() == "DOCUMENT_NUM") {
                            doc_num = args.get_editorValue();
                            rep_loc_id = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "REP_LOC_ID"));
                            recep_type = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "RECEIPT_TYPE"));
                            amt = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "AMOUNT"));
                            memo = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "MEMO"));
                        }

                        else if (args.get_columnUniqueName() == "AMOUNT") {
                            amt = args.get_editorValue();
                            rep_loc_id = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "REP_LOC_ID"));
                            recep_type = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "RECEIPT_TYPE"));
                            doc_num = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "DOCUMENT_NUM"));
                            memo = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "MEMO"));
                        }

                        else if (args.get_columnUniqueName() == "MEMO") {
                            memo = args.get_editorValue();
                            rep_loc_id = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "REP_LOC_ID"));
                            recep_type = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "RECEIPT_TYPE"));
                            doc_num = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "DOCUMENT_NUM"));
                            amt = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "AMOUNT"));
                        }

                        else {
                            return false;
                        }
                        var rlbFlexrecep = $find("<%= rlbFlexrecep.ClientID %>");
                        var matchItem = rlbFlexrecep.findItemByValue(flx_rec_id);
                        if (matchItem == null) {
                            var item = new Telerik.Web.UI.RadListBoxItem(); ;
                            item.set_text(rep_loc_id + "|" + doc_num + "|" + recep_type + "|" + amt + "|" + memo);
                            item.set_value(flx_rec_id);
                            rlbFlexrecep.trackChanges();
                            rlbFlexrecep.get_items().add(item);
                            rlbFlexrecep.commitChanges();
                        }
                        else {
                            if (old_rep_loc_id != rep_loc_id || old_recep_type != recep_type || old_doc_num != doc_num || old_amt != amt || old_memo != memo) {
                                matchItem.set_text(rep_loc_id + "|" + doc_num + "|" + recep_type + "|" + amt + "|" + memo);
                            }
                            else {
                                rlbFlexrecep.trackChanges();
                                rlbFlexrecep.get_items().remove(matchItem);
                                rlbFlexrecep.commitChanges();
                            }
                        }
                    }
                }
            }

            function getRadWindow() {
                var oWindow = null;
                if (window.radWindow)
                    oWindow = window.radWindow;
                else if (window.frameElement.radWindow)
                    oWindow = window.frameElement.radWindow;
                return oWindow;
            }

            //---------------------------------------------------Flex Receipts Tab End --------------------------------------------------------------------------//

            //------------------------------------------------------Query Tab--------------------------------------------------------------------------//
            function rgFlxRecQuery_OnCommand(sender, args) {
                args.set_cancel(true);
                if (args.get_commandName() == "Sort" || args.get_commandName() == "PageSize" || args.get_commandName() == "Page") {
                    BindFlxRecQuery();
                }
            }

            function rgFlxRecQuery_OnGridCreated(sender, args) {
                ResizeWindow();
                var otherCtrlHt = 200;
                var decideHeight = (browserWinHeight - otherCtrlHt) * 1.00;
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
                return false;
            }

            function BindFlxRecQuery() {
                $find("<%= ralpFlexReceipts.ClientID %>").show("<%= tblFlxRecQuery.ClientID %>");
                var masterTableView = $find("<%= rgFlxRecQuery.ClientID %>").get_masterTableView();
                var sortExpressions = $find("<%= rgFlxRecQuery.ClientID %>").get_masterTableView().get_sortExpressions();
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
                    PageMethods.GetFlxRecQuery($find("<%= rgFlxRecQuery.ClientID %>").get_masterTableView().get_currentPageIndex(), $find("<%= rgFlxRecQuery.ClientID %>").get_masterTableView().get_pageSize(), $find("<%= rgFlxRecQuery.ClientID %>").get_masterTableView().get_sortExpressions().toString(), masterTableView.get_filterExpressions().toList(), GetFlxRecQuerySuccess, GetFlxRecQueryFailure);
                    return false;
                }
            }

            function GetFlxRecQuerySuccess(Result) {
                var rgFlxRecQuery = $find("<%= rgFlxRecQuery.ClientID %>").get_masterTableView();
                if (Result.length > 0) {
                    if (Result[0].ErrMsg == "SUCCESS") {
                        rgFlxRecQuery.set_virtualItemCount(Result[0].RowCount);
                        rgFlxRecQuery.set_dataSource(Result);
                        rgFlxRecQuery.clearSelectedItems();
                        rgFlxRecQuery.dataBind();
                        rgFlxRecQuery_OnGridCreated($find("<%= rgFlxRecQuery.ClientID %>"), '');

                        if (rgFlxRecQuery.get_selectedItems().length == 0)
                            rgFlxRecQuery.selectItem(rgFlxRecQuery.get_dataItems()[0].get_element());
                    }
                    else {
                        alert(Result[0].ErrMsg);
                    }
                }
                else {
                    FlxRecQueryEmptyGrid();
                }
                $find("<%= ralpFlexReceipts.ClientID %>").hide("<%= tblFlxRecQuery.ClientID %>");
                return false;
            }

            function GetFlxRecQueryFailure(result) {
                $find("<%= ralpFlexReceipts.ClientID %>").hide("<%= tblFlxRecQuery.ClientID %>");
                alert(result.get_message());
                return false;
            }



            function lnkQueClearFilter_OnClientClick(sender) {
                ClearFilter();
                return false;
            }

            function imgQueRefresh_OnClientClick(sender) {
                BindFlxRecQuery();
                return false;
            }
            function ClearFilter() {
                var grid = $find("<%= rgFlxRecQuery.ClientID %>");
                var filterRow = $telerik.$(grid.get_element()).find(".rgFilterRow");
                $telerik.findElement(filterRow[0], "GrpName").value = "";
                $telerik.findElement(filterRow[0], "GrpNum").value = "";
                $telerik.findElement(filterRow[0], "DocNum").value = "";
                $telerik.findElement(filterRow[0], "Amount").value = "";
                var rcbFilReceiptType = $telerik.findControl(filterRow[0], "rcbFilReceiptType");
                if (rcbFilReceiptType.get_value() != "All") {
                    rcbFilReceiptType.set_text("All");
                }
                $telerik.findElement(filterRow[0], "Memo").value = "";
                $telerik.findElement(filterRow[0], "RecBchDate").value = "";
                $telerik.findControl(filterRow[0], "RecBchDate").clear();
                $telerik.findElement(filterRow[0], "Description").value = "";
                grid.get_masterTableView().get_filterExpressions().clear();
                FlxRecQueryEmptyGrid();
            }

            function rcb_OnClientKeyPressing(sender, args) {
                if (sender.get_highlightedItem() != null) {
                    if (args.get_domEvent().keyCode == "9" || args.get_domEvent().keyCode == "13") {
                        sender.set_value(sender.get_highlightedItem().get_value());
                    }
                }
            }

            function lnkGetFlexReceipts_OnClientClicking(sender, args) {

                if ($find("<%= rgFlxRecQuery.ClientID %>").get_masterTableView().get_filterExpressions().toString() == "") {
                    alert("Please enter some filter criteria");
                }
                else {
                    BindFlxRecQuery();
                }
                return false;
            }

            function FlxRecQuery_OnKeyDown(sender, event) {
                // F8 Shortcut

                var masterTableView = $find("<%=rgFlxRecQuery.ClientID %>").get_masterTableView();
                if (event.keyCode == 119) {
                    event.preventDefault();
                    document.activeElement.blur();

                    setTimeout(function () {
                        if ($find("<%= rgFlxRecQuery.ClientID %>").get_masterTableView().get_filterExpressions().toString() == "")
                            alert("Please enter some filter criteria");

                        else {
                            BindFlxRecQuery();

                        }

                    }, 50);
                }
            }

            function FilterRestrictEnterKey(sender, args) {
                if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13)) {
                    if (document.activeElement.className == "riTextBox riFocused riHover")
                        document.activeElement.blur();
                    if (document.activeElement.className == "riTextBox riFocused")
                        document.activeElement.blur();
                    if (document.activeElement.className == "rgFilterBox")
                        document.activeElement.control.get_element().blur();
                    args.set_cancel(true);
                }
            }

            //------------------------------------------------------Query Tab End--------------------------------------------------------------------------//

            //------------------------------------------------------TabSelecting Start--------------------------------------------------------------------//

        </script>
    </telerik:RadScriptBlock>
    <uc:ucHotKeys ID="ucHotKeys" runat="server" />
    <div>
        <table id="tblFlexReceipts" runat="server" width="100%">
            <tr>
                <td>
                    <telerik:RadTabStrip ID="rtsFlexReceipts" runat="server" SelectedIndex="0" MultiPageID="rmpFlexReceipts"
                        Width="100%" OnClientTabSelecting="rtsFlexReceipts_OnClientTabSelecting">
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
                                        <table id="tblflxrecep" runat="server">
                                            <tr>
                                                <td valign="top">
                                                </td>
                                                <td valign="top">
                                                </td>
                                                <td valign="top">
                                                    <asp:Label ID="lblDate" runat="server" Text="Date"></asp:Label>
                                                </td>
                                                <td valign="top">
                                                    <asp:Label ID="lblDescription" runat="server" Text="Description">
                                                    </asp:Label>
                                                </td>
                                                <td valign="top">
                                                    <asp:Label ID="lblGLDate" runat="server" Text="Gl Date"></asp:Label>
                                                </td>
                                                <td>
                                                    <asp:Label ID="lblBank" runat="server" Text="Bank"></asp:Label>
                                                </td>
                                                <td>
                                                    <asp:Label ID="lblBankName" runat="server" Text="Bank Name"></asp:Label>
                                                </td>
                                            </tr>
                                            <tr style="white-space: nowrap">
                                                <td>
                                                    <asp:ImageButton ID="ibSearchReceipt" runat="server" ImageUrl="~/Picture/FindImage.jpg"
                                                        TabIndex="1" OnClientClick="return ibSearchReceipt_OnClientClick(this);" Width="18px"
                                                        Height="18px" ClientEvents-OnKeyPress="RestrictEnterKey" ToolTip="Search Receipt batches" />
                                                </td>
                                                <td style="vertical-align: top;">
                                                    <asp:ImageButton ID="ibAddReceipt" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                        Style="display: none;" ToolTip="Add" OnClientClick="return ibAddReceipt_OnClientClick(this);" />
                                                </td>
                                                <td valign="top" width="120px">
                                                    <telerik:RadDatePicker ID="rdpDate" runat="server" Width="150px">
                                                        <DateInput ID="diInsDate" runat="server" DateFormat="MM-dd-yyyy" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                            onkeydown="PreventBackSpaceTemp(this, event);" TabIndex="2">
                                                        </DateInput>
                                                    </telerik:RadDatePicker>
                                                </td>
                                                <td valign="top" width="220px">
                                                    <telerik:RadTextBox ID="rtbDescription" runat="server" Width="100%" Style="text-transform: uppercase"
                                                        MaxLength="60" ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                                        TabIndex="3">
                                                    </telerik:RadTextBox>
                                                </td>
                                                <td valign="top" width="120px">
                                                    <telerik:RadDateInput ID="rdiGLDate" runat="server" Width="100%" DateFormat="MM-dd-yyyy"
                                                        ReadOnly="true" ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                                    </telerik:RadDateInput>
                                                </td>
                                                <td valign="top" width="170px">
                                                    <telerik:RadComboBox ID="rcbBank" runat="server" Width="100%" DropDownWidth="450px"
                                                        DataValueField="bnk_acc_id" DataTextField="bnk_acc_code" TabIndex="4" EmptyMessage="Select"
                                                        MarkFirstMatch="true" Filter="StartsWith" HighlightTemplatedItems="true" ChangeTextOnKeyBoardNavigation="true"
                                                        AppendDataBoundItems="true" OnClientSelectedIndexChanged="rcbBank_OnClientSelectedIndexChanged"
                                                        OnClientItemsRequested="rcbBank_OnClientItemsRequested" OnClientItemsRequesting="rcbBank_OnClientItemsRequesting"
                                                        OnClientDropDownOpening="rcbBank_OnClientDropDownOpening" AutoPostBack="false"
                                                        OnClientDropDownClosed="rcbBank_OnClientDropDownClosed">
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
                                                        <ClientItemTemplate>
                                                            <table>
                                                                <tr>
                                                                    <td align="left" valign="top" style="width: 100px;">
                                                                        #= Text #
                                                                    </td>
                                                                    <td align="left" valign="top" style="width: 100px;">
                                                                        #= Attributes.bnk_acc_num #     
                                                                    </td>                                                           
                                                                    <td align="left" valign="top" >
                                                                        #= Attributes.description #     
                                                                    </td>
                                                                </tr>
                                                            </table>
                                                        </ClientItemTemplate>
                                                        <WebServiceSettings Path="FlexReceiptsClientSide.aspx" Method="GetBankAccount">
                                                        </WebServiceSettings>
                                                    </telerik:RadComboBox>
                                                </td>
                                                <td valign="top" width="180px">
                                                    <telerik:RadTextBox ID="rtbBankName" runat="server" Width="100%" ReadOnly="true"
                                                        ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                                    </telerik:RadTextBox>
                                                </td>
                                                <td valign="top">
                                                    <telerik:RadButton ID="rbSaveReceipt" runat="server" Text="Save" ValidationGroup="ValidateBatch"
                                                        AutoPostBack="false" TabIndex="5" ToolTip="Save" OnClientClicking="rbSaveUpdateDel_OnClientClicking"
                                                        Width="80px">
                                                    </telerik:RadButton>
                                                </td>
                                                <td valign="top">
                                                    <telerik:RadButton ID="rbCancelReceipt" runat="server" Text="Cancel" AutoPostBack="false"
                                                        Width="80px" TabIndex="6" ToolTip="Cancel" OnClientClicking="rbCancel_OnClientClicking">
                                                    </telerik:RadButton>
                                                </td>
                                                <td valign="top">
                                                    <telerik:RadButton ID="rbRecBchPrint" runat="server" Text="Print" OnClientClicking="rbRecBchPrint_OnClientClicking"
                                                        TabIndex="7" Width="80px" ToolTip="Print" ValidationGroup="ValidateBatch" AutoPostBack="false">
                                                    </telerik:RadButton>
                                                </td>
                                                <td valign="top">
                                                    <telerik:RadButton ID="rbDeleteReceipt" runat="server" Text="Delete" Style="display: none;"
                                                        AutoPostBack="false" ToolTip="Delete" TabIndex="8" Width="80px" OnClientClicking="rbSaveUpdateDel_OnClientClicking">
                                                    </telerik:RadButton>
                                                </td>
                                            </tr>
                                        </table>
                                    </td>
                                </tr>
                            </table>
                            <table id="tblFlxRec" runat="server" width="100%" style="table-layout: fixed;">
                                <tr>
                                    <td>
                                        <telerik:RadGrid ID="rgFlexReceipts" runat="server" CellSpacing="0" AllowFilteringByColumn="true"
                                            AllowSorting="true" Width="100%" AllowMultiColumnSorting="true" AutoGenerateColumns="false"
                                            OnkeyDown="return rgFlexReceipts_OnKeyDown(this,event);">
                                            <ValidationSettings ValidationGroup="vgFlxReceipts" />
                                            <ClientSettings Selecting-AllowRowSelect="true">
                                                <ClientEvents OnGridCreated="rgFlexReceipts_OnGridCreated" OnCommand="rgFlexReceipts_OnCommand"
                                                    OnBatchEditOpened="rgFlexReceipts_OnBatchEditOpened" OnBatchEditClosed="rgFlexReceipts_OnBatchEditClosed"
                                                    OnRowDataBound="rgFlexReceipts_OnRowDataBound" OnRowDeleted="rgFlexReceipts_OnRowDeleted"
                                                    OnBatchEditCellValueChanged="rgFlexReceipts_OnBatchEditCellValueChanged" />
                                                <Scrolling AllowScroll="true" UseStaticHeaders="true" FrozenColumnsCount="4" />
                                            </ClientSettings>
                                            <MasterTableView ClientDataKeyNames="flx_rec_id, REP_LOC_ID, FLX_REC_BCH_ID, DOCUMENT_NUM, GRP_NUM, RECEIPT_TYPE, AMOUNT, MEMO, REP_LOC_CODE, name"
                                                EditMode="Batch" CommandItemDisplay="Top" AllowMultiColumnSorting="true">
                                                <BatchEditingSettings EditType="Row" />
                                                <CommandItemTemplate>
                                                    <table width="100%">
                                                        <tr>
                                                            <td style="width: 20px">
                                                                <asp:ImageButton ID="ibAddNewRecord" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                                    ToolTip="Add Receipt" OnClientClick="return AddNewRecord_OnClientClick(this);" />
                                                            </td>
                                                            <td style="width: 70px">
                                                                <asp:LinkButton ID="lbAddNewRecord" runat="server" Text="Add Receipt" ToolTip="Add Receipt"
                                                                    OnClientClick="return AddNewRecord_OnClientClick(this);"></asp:LinkButton>
                                                            </td>
                                                            <td style="width: 20px">
                                                                <asp:ImageButton ID="ibSaveChanges" runat="server" ImageUrl="~/Picture/Save.gif"
                                                                    ToolTip="Save Changes" OnClientClick="return ibSaveChanges_OnClientClick(this)" />
                                                            </td>
                                                            <td style="width: 75px">
                                                                <asp:LinkButton ID="lbSaveChanges" runat="server" Text="Save changes" ToolTip="Save Changes"
                                                                    OnClientClick="return ibSaveChanges_OnClientClick(this)"></asp:LinkButton>
                                                            </td>
                                                            <td style="width: 20px">
                                                                <asp:ImageButton ID="ibCancelChanges" runat="server" ImageUrl="~/Picture/Cancel.gif"
                                                                    ToolTip="Cancel Changes" OnClientClick="return ibCancelChanges_OnClientClick(this)" />
                                                            </td>
                                                            <td style="white-space: nowrap;">
                                                                <asp:LinkButton ID="lbCancelChanges" runat="server" Text="Cancel changes" ToolTip="Cancel Changes"
                                                                    OnClientClick="return ibCancelChanges_OnClientClick(this)"></asp:LinkButton>
                                                            </td>
                                                            <td style="width: 70px" align="right">
                                                                <asp:LinkButton ID="lnkClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                                    OnClientClick="return lnkClearFilter_OnClientClick(this)">
                                                                </asp:LinkButton>
                                                            </td>
                                                            <td style="width: 63px" align="right">
                                                                <asp:LinkButton ID="lnkShowHideFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"
                                                                    OnClientClick="return lnkShowHideFilter_OnClientClick(this)">
                                                                </asp:LinkButton>
                                                            </td>
                                                            <td align="right" style="white-space: nowrap; width: 25px">
                                                                <asp:ImageButton ID="imgHotKeys" runat="server" OnClientClick="return false" OnMouseOver="return imgHotKeys_OnMouseOver(this);"
                                                                    ImageUrl="~/Picture/HotKeys.png" Height="18px" Width="18px" />
                                                            </td>
                                                            <td style="width: 20px" align="right">
                                                                <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                    Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" OnClientClick="return imgRefresh_OnClientClick(this)" />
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
                                                    <telerik:GridTemplateColumn DataField="name" FilterControlAltText="Filter name column"
                                                        DataType="System.String" HeaderText="Group" SortExpression="name" UniqueName="name"
                                                        AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" FilterControlWidth="70%"
                                                        AllowFiltering="True">
                                                        <EditItemTemplate>
                                                            <telerik:RadComboBox ID="rcbFlxGroup" runat="server" AppendDataBoundItems="true"
                                                                EnableVirtualScrolling="true" EmptyMessage="" Width="200px" DropDownWidth="600px"
                                                                EnableLoadOnDemand="true" Filter="StartsWith" DataValueField="REP_LOC_ID" TabIndex="9"
                                                                MarkFirstMatch="true" DataTextField="name" ChangeTextOnKeyBoardNavigation="true"
                                                                AutoPostBack="false" HighlightTemplatedItems="true" OnClientItemsRequesting="rcbFlxGroup_OnClientItemsRequesting"
                                                                OnClientItemsRequested="rcbFlxGroup_OnClientItemsRequested" OnClientKeyPressing="rcbFlxGroup_OnClientKeyPressing"
                                                                OnClientDropDownClosed="rcbFlxGroup_OnClientDropDownClosed" OnKeyDown="return rcbFlxGroup_OnKeyDown(this,event);">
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
                                                        <ClientItemTemplate>
                                                            #= name #
                                                        </ClientItemTemplate>
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="false"
                                                            Width="300px" />
                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="300px" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="GRP_NUM" FilterControlAltText="Filter GRP_NUM column"
                                                        HeaderText="Grp Num" SortExpression="GRP_NUM" UniqueName="GRP_NUM" FilterControlWidth="70%"
                                                        CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" AllowFiltering="True">
                                                        <EditItemTemplate>
                                                            <asp:Label ID="lblGrpNum" runat="server" SkinID="NoBold"></asp:Label>
                                                        </EditItemTemplate>
                                                        <ClientItemTemplate>
                                                            #= GRP_NUM #
                                                        </ClientItemTemplate>
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="False"
                                                            Width="100px" />
                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="100px" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="DOCUMENT_NUM" FilterControlAltText="Filter DOCUMENT_NUM column"
                                                        HeaderText="Doc" SortExpression="DOCUMENT_NUM" UniqueName="DOCUMENT_NUM" FilterControlWidth="70%"
                                                        CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true" AllowFiltering="True">
                                                        <EditItemTemplate>
                                                            <telerik:RadTextBox ID="rtbDocumentNumber" runat="server" Width="100px" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                                MaxLength="20" TabIndex="10" OnKeyDown="return rtbDocumentNumber_OnKeyDown(this,event);"
                                                                ClientEvents-OnBlur="rtbDocumentNumber_OnBlur" Style="text-transform: uppercase">
                                                            </telerik:RadTextBox>
                                                            <br>
                                                            <asp:RequiredFieldValidator ID="rfvDocumentNumber" runat="server" ControlToValidate="rtbDocumentNumber"
                                                                ValidationGroup="vgFlxReceipts" Display="Dynamic" ErrorMessage="Please enter <br> Document#"
                                                                ForeColor="Red"></asp:RequiredFieldValidator>
                                                        </EditItemTemplate>
                                                        <ClientItemTemplate>
                                                            #= DOCUMENT_NUM #
                                                        </ClientItemTemplate>
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="false"
                                                            Width="130px" />
                                                        <ItemStyle VerticalAlign="Top" Width="130px" Wrap="false" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="RECEIPT_TYPE" FilterControlAltText="Filter RECEIPT_TYPE column"
                                                        HeaderText="Receipt Type" SortExpression="RECEIPT_TYPE" UniqueName="RECEIPT_TYPE"
                                                        AllowFiltering="true" AutoPostBackOnFilter="true" FilterControlWidth="70%">
                                                        <EditItemTemplate>
                                                            <telerik:RadComboBox ID="rcbReceiptType" runat="server" Width="85%" TabIndex="11"
                                                                Filter="StartsWith" ChangeTextOnKeyBoardNavigation="true" OnKeyDown="return rcbReceiptType_OnKeyDown(this,event);">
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
                                                        <ClientItemTemplate>
                                                            #= RECEIPT_TYPE #
                                                        </ClientItemTemplate>
                                                        <FilterTemplate>
                                                            <telerik:RadComboBox ID="rcbFilterReceiptType" runat="server" Width="100px" MarkFirstMatch="true"
                                                                Filter="StartsWith" OnClientKeyPressing="rcb_OnClientKeyPressing" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("RECEIPT_TYPE").CurrentFilterValue %>'
                                                                ChangeTextOnKeyBoardNavigation="true" OnClientSelectedIndexChanged="rcbFilterReceiptType_OnClientSelectedIndexChanged">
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
                                                                        if (sender.get_value() != "All") {
                                                                            tableView.filter("RECEIPT_TYPE", args.get_item().get_value(), "EqualTo");
                                                                        }
                                                                        else {
                                                                            tableView.filter("RECEIPT_TYPE", args.get_item().get_value(), "NoFilter");
                                                                        }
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
                                                        AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo" AllowFiltering="True">
                                                        <EditItemTemplate>
                                                            <telerik:RadNumericTextBox ID="rntbAmount" NumberFormat-DecimalDigits="2" runat="server"
                                                                TabIndex="12" MaxLength="10" EnabledStyle-HorizontalAlign="Right" Width="80%"
                                                                ClientEvents-OnKeyPress="RestrictEnterKey" OnKeyDown="return rntbAmount_OnKeyDown(this,event);"
                                                                ClientEvents-OnBlur="rntbAmount_OnBlur" NumberFormat-GroupSeparator="" Type="Number">
                                                            </telerik:RadNumericTextBox>
                                                            <br>
                                                            <asp:RequiredFieldValidator ID="rfvAmount" runat="server" ControlToValidate="rntbAmount"
                                                                ValidationGroup="vgFlxReceipts" Display="Dynamic" ErrorMessage="Please enter <br> Amount"
                                                                ForeColor="Red"></asp:RequiredFieldValidator>
                                                        </EditItemTemplate>
                                                        <ClientItemTemplate>
                                                            #= AMOUNT #
                                                        </ClientItemTemplate>
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                            Width="100px" />
                                                        <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="100px" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="REP_LOC_CODE" FilterControlAltText="Filter REP_LOC_CODE column"
                                                        HeaderText="Location" SortExpression="REP_LOC_CODE" UniqueName="REP_LOC_CODE"
                                                        AutoPostBackOnFilter="true" FilterControlWidth="70%" CurrentFilterFunction="StartsWith"
                                                        AllowFiltering="True">
                                                        <EditItemTemplate>
                                                            <asp:Label ID="lblLocation" runat="server" SkinID="NoBold">
                                                            </asp:Label>
                                                        </EditItemTemplate>
                                                        <ClientItemTemplate>
                                                            #= REP_LOC_CODE #
                                                        </ClientItemTemplate>
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                            Width="130px" />
                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="130px" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="REP_LOC_ID" FilterControlAltText="Filter REP_LOC_ID column"
                                                        HeaderText="Location" UniqueName="REP_LOC_ID">
                                                        <EditItemTemplate>
                                                            <telerik:RadTextBox ID="rtbRepLocID" runat="server">
                                                            </telerik:RadTextBox>
                                                        </EditItemTemplate>
                                                        <ClientItemTemplate>
                                                            #= REP_LOC_ID #
                                                        </ClientItemTemplate>
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="0px" />
                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="MEMO" FilterControlAltText="Filter MEMO column"
                                                        HeaderText="Memo" SortExpression="MEMO" UniqueName="MEMO" FilterControlWidth="70%"
                                                        CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" AllowFiltering="True">
                                                        <EditItemTemplate>
                                                            <telerik:RadTextBox ID="rtbMEMO" runat="server" Width="95%" MaxLength="80" TabIndex="13"
                                                                ClientEvents-OnKeyPress="RestrictEnterKey" OnKeyDown="return rtbMEMO_OnKeyDown(this,event);">
                                                            </telerik:RadTextBox>
                                                        </EditItemTemplate>
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblMEMO" runat="server" SkinID="NoBold"></asp:Label>
                                                        </ItemTemplate>
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                            Width="260px" />
                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="260px" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="FLX_REC_BCH_ID" UniqueName="FLX_REC_BCH_ID">
                                                        <EditItemTemplate>
                                                            <telerik:RadTextBox ID="rtbFlxRecBchID" runat="server" Width="0px">
                                                            </telerik:RadTextBox>
                                                        </EditItemTemplate>
                                                        <ClientItemTemplate>
                                                         #= FLX_REC_BCH_ID #
                                                        </ClientItemTemplate>
                                                        <HeaderStyle HorizontalAlign="Center" Width="0px" />
                                                        <ItemStyle VerticalAlign="Top" Width="0px" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="flx_rec_id" UniqueName="flx_rec_id">
                                                        <EditItemTemplate>
                                                            <telerik:RadTextBox ID="rtbflxrecid" runat="server" Width="0px" Enabled="false">
                                                            </telerik:RadTextBox>
                                                        </EditItemTemplate>
                                                        <ClientItemTemplate>
                                                         #= flx_rec_id #
                                                        </ClientItemTemplate>
                                                        <HeaderStyle HorizontalAlign="Center" Width="0px" />
                                                        <ItemStyle VerticalAlign="Top" Width="0px" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" UniqueName="FlxrecpDelCmdClmn">
                                                        <HeaderStyle VerticalAlign="Top" Width="35px" Wrap="True" />
                                                        <ItemStyle VerticalAlign="Top" Width="35px" Wrap="True" />
                                                    </telerik:GridButtonColumn>
                                                </Columns>
                                            </MasterTableView>
                                        </telerik:RadGrid>
                                        <telerik:RadListBox ID="rlbFlexrecep" runat="server" Style="display: none;">
                                        </telerik:RadListBox>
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
                                        <telerik:RadGrid ID="rgFlxRecQuery" runat="server" AllowMultiColumnSorting="true"
                                            AllowSorting="True" AllowFilteringByColumn="true" Width="100%" AllowPaging="true"
                                            GroupPanelPosition="Top" PageSize="100" PagerStyle-AlwaysVisible="true" OnKeyDown="return FlxRecQuery_OnKeyDown(this, event);">
                                            <ClientSettings Selecting-AllowRowSelect="true">
                                                <Scrolling AllowScroll="true" UseStaticHeaders="true" FrozenColumnsCount="3" />
                                                <ClientEvents OnGridCreated="rgFlxRecQuery_OnGridCreated" OnCommand="rgFlxRecQuery_OnCommand" />
                                            </ClientSettings>
                                            <MasterTableView AutoGenerateColumns="False" ClientDataKeyNames="FlxRecID" CommandItemDisplay="Top"
                                                AllowMultiColumnSorting="true">
                                                <CommandItemTemplate>
                                                    <table id="tblQueCmdItmTmplate" runat="server" width="100%">
                                                        <tr>
                                                            <td style="white-space: nowrap;">
                                                                <asp:Label ID="lblQueryFlxReceipts" runat="server" Text="Query" Width="18%"></asp:Label>
                                                            </td>
                                                            <td align="left" style="text-align: center; white-space: nowrap; width: 70%;">
                                                                <asp:LinkButton ID="lnkGetFlexReceipts" runat="server" Text="Get Flex Receipts (F8)"
                                                                    CommandName="Rebind" OnClientClick="return lnkGetFlexReceipts_OnClientClicking(this);">
                                                                </asp:LinkButton>
                                                            </td>
                                                            <td align="right" style="white-space: nowrap; width: 10%;">
                                                                <asp:LinkButton ID="lnkQueClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                                    OnClientClick="return lnkQueClearFilter_OnClientClick(this)">
                                                                </asp:LinkButton>
                                                            </td>
                                                            <td align="right" width="2%" style="white-space: nowrap;">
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
                                                    <telerik:GridBoundColumn HeaderText="Amount" DataField="Amount" SortExpression="Amount"
                                                        FilterControlWidth="70%" AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo"
                                                        UniqueName="Amount" FilterControlAltText="Filter Amount column" HeaderStyle-HorizontalAlign="Center"
                                                        HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top" ItemStyle-HorizontalAlign="Center"
                                                        ItemStyle-Wrap="false" HeaderStyle-Width="100px" ItemStyle-Width="100px">
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="ReceiptType" FilterControlAltText="Filter ReceiptType column"
                                                        AutoPostBackOnFilter="true" HeaderText="Receipt Type" SortExpression="ReceiptType"
                                                        UniqueName="ReceiptType" FilterControlWidth="70%">
                                                        <FilterTemplate>
                                                            <telerik:RadComboBox ID="rcbFilReceiptType" runat="server" Width="100%" MarkFirstMatch="true"
                                                                EmptyMessage="Select" Filter="StartsWith" ChangeTextOnKeyBoardNavigation="true"
                                                                AutoPostBackOnFilter="true" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("ReceiptType").CurrentFilterValue %>'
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
                                                                        if (sender.get_value() != "All") {
                                                                            tableView.filter("ReceiptType", args.get_item().get_value(), "EqualTo");
                                                                        }
                                                                        else {
                                                                            tableView.filter("ReceiptType", args.get_item().get_value(), "NoFilter");
                                                                        }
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
                                                    <telerik:GridDateTimeColumn DataField="RecBchDate" FilterControlAltText="Filter RecBchDate column"
                                                        FilterDateFormat="MM-dd-yyyy" HeaderText="Rec Bch Date" SortExpression="RecBchDate"
                                                        UniqueName="RecBchDate" AutoPostBackOnFilter="true" FilterControlWidth="70%"
                                                        CurrentFilterFunction="EqualTo" PickerType="None" DataFormatString="{0:MM-dd-yyyy}"
                                                        DataType="System.DateTime" AndCurrentFilterFunction="EqualTo">
                                                        <FilterTemplate>
                                                            <telerik:RadDatePicker ID="rdpRecBchDate" runat="server" Width="85px" DatePopupButton-Visible="false"
                                                                MinDate="01-01-1990" MaxDate="01-01-3000">
                                                                <DateInput ID="dirdpRecBchDate" runat="server" ClientEvents-OnKeyPress="FilterRestrictEnterKey"
                                                                    ClientEvents-OnBlur="rdpRecBchDate_OnBlur" DateFormat="MM-dd-yyyy" DateInput-DateFormat="MM-dd-yyyy">
                                                                </DateInput>
                                                            </telerik:RadDatePicker>
                                                            <telerik:RadScriptBlock ID="rsbRecBchDate" runat="server">
                                                                <script type="text/javascript">
                                                                    function rdpRecBchDate_OnBlur(sender, args) {
                                                                        if (sender.get_value() != "") {
                                                                            var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                            var date = sender.get_selectedDate().format("MM-dd-yyyy");
                                                                            tableView.filter("RecBchDate", date, "EqualTo");
                                                                        }
                                                                        else {
                                                                            var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                            var date = sender.get_selectedDate();
                                                                            tableView.filter("RecBchDate", date, "NoFilter");
                                                                        }
                                                                    }
                                                                </script>
                                                            </telerik:RadScriptBlock>
                                                        </FilterTemplate>
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                            Width="100px" />
                                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                                    </telerik:GridDateTimeColumn>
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
        </table>
    </div>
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
                                    <asp:Label ID="lblGlDate1" runat="server" Text="Gl Date">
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
                                        <ClientSettings Selecting-AllowRowSelect="true" EnablePostBackOnRowClick="false">
                                            <ClientEvents OnGridCreated="rgReceiptBatch_OnGridCreated" OnCommand="rgReceiptBatch_OnCommand"
                                                OnRowSelected="rgReceiptBatch_OnRowSelected" />
                                            <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                        </ClientSettings>
                                        <MasterTableView AutoGenerateColumns="False" ClientDataKeyNames="FlxRecBchID, BankAccID, RecBchDate, Description, GlDate"
                                            AllowMultiColumnSorting="true">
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
                                                <telerik:GridBoundColumn DataField="BankAccID" FilterControlAltText="Filter BankAccID column"
                                                    SortExpression="BankAccID" UniqueName="BankAccID" Display="false">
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
                                </td>
                            </tr>
                        </table>
                        <asp:HiddenField ID="hfRecBchID" runat="server" />
                        <asp:HiddenField ID="hfReqContext" runat="server" />
                        <asp:HiddenField ID="hfDefaultToTrdx" runat="server" Value="" />
                    </td>
                </tr>
            </table>
        </ContentTemplate>
    </telerik:RadWindow>
    </form>
</body>
</html>
