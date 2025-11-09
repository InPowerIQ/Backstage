<%@ Page Language="VB" AutoEventWireup="false" CodeFile="CobraReceipts.aspx.vb" Inherits="Account_CobraReceipts" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
    <style type="text/css">
        #rgCobraReceipts .rgBatchCurrent
        {
            vertical-align: top !important;
        }
        .RightAlign
        {
            text-align: right;
        }
    </style>
</head>
<body>
    <form id="form1" runat="server">
    <div>
        <telerik:RadAjaxLoadingPanel ID="ralpCobraReceipts" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadScriptManager ID="rsmReceipts" runat="server" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
                </asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxManager ID="ramCobraReceipts" runat="server">
            <ClientEvents OnRequestStart="onRequestStart" />
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblCobraReceipts">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblCobraReceipts" LoadingPanelID="ralpCobraReceipts" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblCobraBatches">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblCobraReceipts" LoadingPanelID="ralpCobraReceipts" />
                        <telerik:AjaxUpdatedControl ControlID="tblCobraBatches" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbCobraReceipts" runat="server">
            <script type="text/javascript">
                var valProgFlag = "N", userChangedDateFlag = "Y";
                var populateRecFlag = "N";  // Flag to populate fields while pressing F4 key

                function pageLoad() {
                    $(document).ready(function () { $("input").attr("autocomplete", "off"); });
                    CobraRecEmptyGrid();
                    $telerik.findElement($find("<%= rgCobraReceipts.ClientID %>").get_element(), "lnkCBRcptsClrFilter").style.display = "none";
                    $find("<%= rgCobraReceipts.ClientID %>").get_masterTableView().hideFilterItem();
                }

                function CobraRecEmptyGrid() {
                    $find('<%= rgCobraReceipts.ClientID %>').get_masterTableView().set_dataSource(new Array());
                    $find('<%= rgCobraReceipts.ClientID %>').get_masterTableView().dataBind();
                    rgCobraReceipts_OnGridCreated($find("<%= rgCobraReceipts.ClientID %>"), '');
                }

                function rcbBankAcc_OnClientSelectedIndexChanged(sender, args) {
                    $find(sender.get_id().replace("rcbBankAcc", "rtbBankDesc")).set_value(args.get_item().get_element().getElementsByTagName("span")[2].innerHTML);
                }

                function imgSearchReceipts_OnClientClick() {
                    var grid = $find("<%= rgCobraReceipts.ClientID %>");
                    if (grid.get_batchEditingManager() != null) {
                        if (grid.get_batchEditingManager().hasChanges(grid.get_masterTableView())) {
                            var res = confirm("There are unsaved changes. Are you sure you want to continue?");
                            if (res == false)
                                return false;
                        }
                    }
                    $find('<%= rwCobraReceiptBatch.ClientID %>').set_title("COBRA Receipt Batches");
                    $find('<%= rdpBatchDate.ClientID %>').set_selectedDate(null);
                    $find('<%= rtbDesc.ClientID %>').set_value("");
                    $find('<%= rdpGLDate.ClientID %>').set_selectedDate(null);
                    $find('<%= rwCobraReceiptBatch.ClientID %>').show();
                    BindBatchGrid();
                    return false;
                }

                function rbFind_OnClientClicked() {
                    BindBatchGrid();
                }

                function BindBatchGrid() {
                    $find('<%= ralpCobraReceipts.ClientID %>').show('<%= rgCobraBatches.ClientID %>');
                    var filterCond = "";
                    var masterTableView = $find("<%= rgCobraBatches.ClientID %>").get_masterTableView();
                    if ($find("<%= rdpGLDate.ClientID %>").get_selectedDate() != null) {
                        filterCond = filterCond + " crb.gl_date = '" + $find("<%= rdpGLDate.ClientID %>").get_selectedDate().format("dd-MMM-yy") + "'";
                    }
                    if ($find("<%= rtbDesc.ClientID %>").get_value() != "") {
                        if (filterCond == "")
                            filterCond = filterCond + " crb.description like '" + $find("<%= rtbDesc.ClientID %>").get_value() + "%'";
                        else
                            filterCond = filterCond + " AND crb.description like '" + $find("<%= rtbDesc.ClientID %>").get_value() + "%'";
                    }
                    if ($find("<%= rdpBatchDate.ClientID %>").get_selectedDate() != null) {
                        if (filterCond == "")
                            filterCond = filterCond + " crb.cbr_rec_bch_date = '" + $find("<%= rdpBatchDate.ClientID %>").get_selectedDate().format("dd-MMM-yy") + "'";
                        else
                            filterCond = filterCond + " AND crb.cbr_rec_bch_date = '" + $find("<%= rdpBatchDate.ClientID %>").get_selectedDate().format("dd-MMM-yy") + "'";
                    }
                    PageMethods.GetCobraReceiptBatches(masterTableView.get_sortExpressions().toString(), filterCond, GetCobraReceiptBatchesSuccess, GetCobraReceiptBatchesFailure);
                }

                function GetCobraReceiptBatchesSuccess(ReceiptBatchList) {
                    var rgCobraBatches = $find('<%= rgCobraBatches.ClientID %>').get_masterTableView();
                    if (ReceiptBatchList.length > 0) {
                        if (ReceiptBatchList[0].ErrMsg == "SUCCESS") {
                            rgCobraBatches.set_dataSource(ReceiptBatchList);
                            rgCobraBatches.dataBind();
                            $find('<%= rgCobraBatches.ClientID %>').clearSelectedItems();
                        }
                        else {
                            alert(ReceiptBatchList[0].ErrMsg);
                        }
                    }
                    else {
                        EmptyGrid();
                    }
                    rgCobraBatches_OnGridCreated($find('<%= rgCobraBatches.ClientID %>'), '');
                    $find('<%= ralpCobraReceipts.ClientID %>').hide('<%= rgCobraBatches.ClientID %>');
                    $find("<%= rwCobraReceiptBatch.ClientID %>").set_height(document.getElementById("<%= tblCobraBatches.ClientID %>").clientHeight + 50);
                }

                function GetCobraReceiptBatchesFailure(result) {
                    alert(result.get_message());
                }

                function rgCobraBatches_OnGridCreated(sender, args) {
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
                    var decideHeight = 250;
                    if (decideHeight > dataHeight)
                        scrollArea.style.height = dataHeight + 17 + "px";
                    else
                        scrollArea.style.height = decideHeight + "px";
                }

                function EmptyGrid() {
                    $find('<%= rgCobraBatches.ClientID %>').get_masterTableView().set_dataSource(new Array());
                    $find('<%= rgCobraBatches.ClientID %>').get_masterTableView().dataBind();
                }

                function rgCobraBatches_OnCommand(sender, args) {
                    BindBatchGrid();
                    args.set_cancel(true);
                }

                function rgCobraBatches_OnRowSelected(sender, args) {
                    var masterTableView = sender.get_masterTableView()
                    document.getElementById("<%= hfCobraRecBatchID.ClientID %>").value = args.get_tableView().get_dataItems()[args.get_itemIndexHierarchical()].get_cell("RecBatID").innerHTML.trim();
                    $find('<%= rwCobraReceiptBatch.ClientID %>').close();
                    var row = masterTableView.get_dataItems()[args.get_itemIndexHierarchical()];
                    var batchDate = masterTableView.getCellByColumnUniqueName(row, "BatchDate").innerHTML;
                    var desc = masterTableView.getCellByColumnUniqueName(row, "description").innerHTML;
                    var glDate = masterTableView.getCellByColumnUniqueName(row, "glDate").innerHTML;
                    $find("<%= rtbRecDesc.ClientID %>").set_value(desc);
                    $find("<%= rdpRecBatchDate.ClientID %>").set_selectedDate(new Date(batchDate));
                    $find("<%= rdpBatGLDate.ClientID %>").set_selectedDate(new Date(glDate));
                    $find("<%= rcbBankAcc.ClientID %>").findItemByValue(masterTableView.getCellByColumnUniqueName(row, "BnkAccID").innerHTML.toString().trim()).select();
                    if ($find("<%= rgCobraReceipts.ClientID %>").get_masterTableView().get_filterExpressions().toString() != "")
                        ClearReceiptFilter();
                    else
                        BindReceiptsGrid();
                }

                function BindReceiptsGrid() {                  
                    var masterTableView = $find("<%= rgCobraReceipts.ClientID %>").get_masterTableView();
                    $find("<%= ralpCobraReceipts.ClientID %>").show("<%= rpvCobraReceipts.ClientID %>");
                    PageMethods.GetCobraReceipts(document.getElementById("<%= hfCobraRecBatchID.ClientID %>").value, masterTableView.get_sortExpressions().toString(), masterTableView.get_filterExpressions().toList(), GetCobraReceiptsSuccess, GetCobraReceiptsFailure);
                }

                function GetCobraReceiptsSuccess(RecList) {
                    var masterTableView = $find("<%= rgCobraReceipts.ClientID %>").get_masterTableView();
                    $find("<%= rgCobraReceipts.ClientID %>").clearSelectedItems();
                    if (RecList.length > 0) {
                        if (RecList[0].ErrMsg == "SUCCESS") {
                            masterTableView.set_dataSource(RecList);
                            masterTableView.dataBind();
                            rgCobraReceipts_OnGridCreated($find("<%= rgCobraReceipts.ClientID %>"), '');
                            AssignDefaultFilterFunction($find("<%= rgCobraReceipts.ClientID %>"));
                        }
                        else {
                            alert(RecList[0].ErrMsg);
                        }
                    }
                    else
                        CobraRecEmptyGrid();                    
                    $find("<%= ralpCobraReceipts.ClientID %>").hide("<%= rpvCobraReceipts.ClientID %>");
                }

                function GetCobraReceiptsFailure(result) {
                    alert(result.get_message());
                }

                function rgCobraReceipts_OnGridCreated(sender, args) {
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
                    var gridHt = browserWinHeight * 0.7;

                    if (scrollArea != null) {
                        if (gridHt > dataHeight)
                            scrollArea.style.height = dataHeight + 17 + "px";
                        else
                            scrollArea.style.height = gridHt + "px";
                    }
                }

                function RecInsert_Click() {                                      
                    if (document.getElementById("<%= hfCobraRecBatchID.ClientID %>").value == "") {
                        alert("Please select/add Receipt Batch.");
                        return false;
                    }
                    document.getElementById("<%= cbAdjustFlag.ClientID %>").checked = false;
                    $find("<%= rcbSSN.ClientID %>").clearSelection();
                    $find("<%= rcbSSN.ClientID %>").disable();
                    $find("<%= rcbSSN.ClientID %>").get_items().clear();
                    $find("<%= rntbAmount.ClientID %>").set_value("0");
                    $find("<%= rtbDocNum.ClientID %>").set_value("");
                    $find("<%= rcbPymType.ClientID %>").findItemByValue("CHECK").select();
                    $find("<%= rdpBillPeriod.ClientID %>").set_selectedDate("");
                    $find("<%= rtbComment.ClientID %>").set_value("");
                    $find("<%= rcbGroup.ClientID %>").clearSelection();
                    $find("<%= rcbGroup.ClientID %>").get_items().clear();
                    $find("<%= rcbRepLoc.ClientID %>").clearSelection();
                    $find("<%= rcbRepLoc.ClientID %>").disable();
                    $find("<%= rcbRepLoc.ClientID %>").get_items().clear();
                    $find("<%= rtbPartyName.ClientID %>").set_value("");
                    $find("<%= rtbGrpNum.ClientID %>").set_value("");
                    $find("<%= rtbMemberId.ClientID %>").set_value("");

                    $find("<%= rwReceiptSave.ClientID %>").set_title("Add Receipt");
                    $find("<%= rwReceiptSave.ClientID %>").show();
                    $find("<%= rcbGroup.ClientID %>").get_inputDomElement().focus();
                    return false;
                }

                function lnkCBRcptsClrFilter_OnClientClick(sender) {
                    ClearReceiptFilter();
                    return false;
                }

                function imgRefresh_OnClientClick(sender) {
                    if (document.getElementById("<%= hfCobraRecBatchID.ClientID %>").value != "")
                        BindReceiptsGrid();
                    return false;
                }

                function lnkCBRcptsShowFilter_OnClientClick(sender) {
                    rgCobraReceipts = $find('<%= rgCobraReceipts.ClientID %>');
                    if (sender.innerHTML == "Show Filter") {
                        rgCobraReceipts.get_masterTableView().showFilterItem();
                        sender.innerHTML = "Hide Filter";
                        $telerik.findElement(rgCobraReceipts.get_element(), "lnkCBRcptsClrFilter").style.display = "";
                    }
                    else {
                        rgCobraReceipts.get_masterTableView().hideFilterItem();
                        sender.innerHTML = "Show Filter";
                        $telerik.findElement(rgCobraReceipts.get_element(), "lnkCBRcptsClrFilter").style.display = "none";
                        ClearReceiptFilter();
                    }
                    return false;
                }

                function ClearReceiptFilter() {                    
                    var grid = $find("<%= rgCobraReceipts.ClientID %>");
                    var filterRow = $telerik.$(grid.get_element()).find(".rgFilterRow");
                    var rcbAdjFlag = $telerik.findControl(filterRow[0], "rcbAdjFlag");
                    var GroupName = $telerik.findElement(filterRow[0], "GroupName");
                    var RepLocCode = $telerik.findElement(filterRow[0], "RepLocCode");
                    var DocNum = $telerik.findElement(filterRow[0], "DocNum");
                    var Amount = $telerik.findElement(filterRow[0], "Amount");
                    var SSN = $telerik.findElement(filterRow[0], "SSN");
                    var PtyName = $telerik.findElement(filterRow[0], "PtyName");
                    var PymType = $telerik.findElement(filterRow[0], "PymType");
                    var GrpNum = $telerik.findElement(filterRow[0], "GrpNum");
                    var BillPeriod = $telerik.findElement(filterRow[0], "BillPeriod");
                    var Memo = $telerik.findElement(filterRow[0], "Memo");
                    var MemberID=$telerik.findElement(filterRow[0], "MemberID");

                    grid.get_masterTableView().get_filterExpressions().clear();

                    if (GroupName.value != "" || RepLocCode.value != "" || DocNum.value != "" || rcbAdjFlag.get_value() != "All" || Amount.value != "" || SSN.value != "" ||
                    PtyName.value != "" || PymType.value != "" || GrpNum.value != "" || BillPeriod.value != "" || Memo.value != "" || MemberID.value!="") {
                        if (document.getElementById("<%= hfCobraRecBatchID.ClientID %>").value != "")
                            BindReceiptsGrid();
                    }

                    GroupName.value = "";
                    RepLocCode.value = "";
                    DocNum.value = "";
                    if (rcbAdjFlag.get_value() != "All")
                        rcbAdjFlag.findItemByText("All").select();
                    Amount.value = "";
                    SSN.value = "";
                    PtyName.value = "";
                    PymType.value = "";
                    GrpNum.value = "";
                    BillPeriod.value = "";
                    Memo.value = "";
                    MemberID.value = "";

                }

                function AssignDefaultFilterFunction(sender) {
                    var filterRow = $telerik.$(sender.get_element()).find(".rgFilterRow");
                    var GroupName = $telerik.findElement(filterRow[0], "GroupName");
                    var RepLocCode = $telerik.findElement(filterRow[0], "RepLocCode");
                    var DocNum = $telerik.findElement(filterRow[0], "DocNum");
                    var Amount = $telerik.findElement(filterRow[0], "Amount");
                    var SSN = $telerik.findElement(filterRow[0], "SSN");
                    var PtyName = $telerik.findElement(filterRow[0], "PtyName");
                    var PymType = $telerik.findElement(filterRow[0], "PymType");
                    var GrpNum = $telerik.findElement(filterRow[0], "GrpNum");
                    var BillPeriod = $telerik.findElement(filterRow[0], "BillPeriod");
                    var Memo = $telerik.findElement(filterRow[0], "Memo");
                    var MemberID = $telerik.findElement(filterRow[0], "MemberID");

                    var masterTableView = sender.get_masterTableView();

                    if (GroupName.value == "")
                        masterTableView.getColumnByUniqueName("GroupName").set_filterFunction("StartsWith");
                    if (RepLocCode.value == "")
                        masterTableView.getColumnByUniqueName("RepLocCode").set_filterFunction("StartsWith");
                    if (DocNum.value == "")
                        masterTableView.getColumnByUniqueName("DocNum").set_filterFunction("StartsWith");
                    if (Amount.value == "")
                        masterTableView.getColumnByUniqueName("Amount").set_filterFunction("EqualTo");
                    if (SSN.value == "")
                        masterTableView.getColumnByUniqueName("SSN").set_filterFunction("StartsWith");
                    if (PtyName.value == "")
                        masterTableView.getColumnByUniqueName("PtyName").set_filterFunction("StartsWith");
                    if (PymType.value == "")
                        masterTableView.getColumnByUniqueName("PymType").set_filterFunction("StartsWith");
                    if (GrpNum.value == "")
                        masterTableView.getColumnByUniqueName("GrpNum").set_filterFunction("StartsWith");
                    if (BillPeriod.value == "")
                        masterTableView.getColumnByUniqueName("BillPeriod").set_filterFunction("EqualTo");
                    if (Memo.value == "")
                        masterTableView.getColumnByUniqueName("Memo").set_filterFunction("StartsWith");
                    if (MemberID.value == "")
                        masterTableView.getColumnByUniqueName("MemberID").set_filterFunction("StartsWith");
                }

                function rgCobraReceipts_OnRowDataBound(sender, args) {
                    var cbAdjFlag = args.get_item().findElement("cbAdjFlag");
                    if (args.get_dataItem()["AdjFlag"] == "Y")
                        cbAdjFlag.checked = true;
                    else
                        cbAdjFlag.checked = false;
                    if (document.getElementById("<%= hfCbrRecIDToSel.ClientID %>").value == args.get_item().get_dataItem().CbrRecID) {
                        sender.get_masterTableView().selectItem(args.get_item().get_element());
                        document.getElementById("<%= hfCbrRecIDToSel.ClientID %>").value = "";
                    }
                    if (args.get_item().get_itemIndexHierarchical() == sender.get_masterTableView().get_dataItems().length - 1 && sender.get_masterTableView().get_selectedItems().length == 0) {
                        sender.get_masterTableView().selectItem(sender.get_masterTableView().get_dataItems()[0].get_element());
                    }
                }

                function rgCobraReceipts_OnCommand(sender, args) {                  
                    args.set_cancel(true);
                    if (args.get_commandName() == "Edit") {
                        sender.get_masterTableView().selectItem(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].get_element());
                        ShowReceiptEditRecord();
                        return false;
                    }
                    else if (args.get_commandName() == "Delete") {
                        if (confirm("Are you sure you want to delete the Receipt - " + sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("GroupName") + "?") == false)
                            return false;
                        var cbr_rec_id = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("CbrRecID");
                        PageMethods.ManageReceipts(cbr_rec_id, '', '', '', '', '', '', '', '', '', '', 'DELETE', ManageReceiptsSuccess, ManageReceiptsFailure);
                    }
                    else if (args.get_commandName() == "Sort" || args.get_commandName() == "Filter") {
                        if (document.getElementById("<%= hfCobraRecBatchID.ClientID %>").value != "")
                            BindReceiptsGrid();
                    }
                }

                function ShowReceiptEditRecord(sender, args) {                               
                    var rcbGroup = $find("<%= rcbGroup.ClientID %>");
                    var rcbRepLoc = $find("<%= rcbRepLoc.ClientID %>");
                    var rcbSSN = $find("<%= rcbSSN.ClientID %>");
                    var masterTableView = $find("<%= rgCobraReceipts.ClientID %>").get_masterTableView();
                    var selectedItem = masterTableView.get_selectedItems()[0];

                    if ($telerik.findElement(masterTableView.getCellByColumnUniqueName(selectedItem, "AdjFlag"), "cbAdjFlag").checked)
                        document.getElementById("<%= cbAdjustFlag.ClientID %>").checked = true;
                    else
                        document.getElementById("<%= cbAdjustFlag.ClientID %>").checked = false;

                    rcbGroup.clearSelection();
                    rcbGroup.get_items().clear();
                    rcbGroup.set_text(masterTableView.getCellByColumnUniqueName(selectedItem, "GroupName").innerHTML);
                    rcbGroup.set_value(masterTableView.getCellByColumnUniqueName(selectedItem, "GrpID").innerHTML);
                    $find("<%= rtbGrpNum.ClientID %>").set_value(masterTableView.getCellByColumnUniqueName(selectedItem, "GrpNum").innerHTML);

                    rcbRepLoc.clearSelection();
                    rcbRepLoc.get_items().clear();
                    rcbRepLoc.set_text(masterTableView.getCellByColumnUniqueName(selectedItem, "RepLocCode").innerHTML);
                    rcbRepLoc.set_value(masterTableView.getCellByColumnUniqueName(selectedItem, "RepLocID").innerHTML);
                    rcbRepLoc.enable();

                    $find("<%= rtbDocNum.ClientID %>").set_value(masterTableView.getCellByColumnUniqueName(selectedItem, "DocNum").innerHTML);
                    $find("<%= rntbAmount.ClientID %>").set_value(masterTableView.getCellByColumnUniqueName(selectedItem, "Amount").innerHTML);

                    rcbSSN.clearSelection();
                    rcbSSN.get_items().clear();
                    rcbSSN.set_text(masterTableView.getCellByColumnUniqueName(selectedItem, "SSN").innerHTML);
                    rcbSSN.set_value(masterTableView.getCellByColumnUniqueName(selectedItem, "PtyID").innerHTML);
                    $find("<%= rtbPartyName.ClientID %>").set_value(masterTableView.getCellByColumnUniqueName(selectedItem, "PtyName").innerHTML);                    
                    if (masterTableView.getCellByColumnUniqueName(selectedItem, "MemberID").innerHTML == "&nbsp;")
                        $find("<%= rtbMemberId.ClientID %>").set_value("");
                    else
                       $find("<%= rtbMemberId.ClientID %>").set_value(masterTableView.getCellByColumnUniqueName(selectedItem, "MemberID").innerHTML);
                    rcbSSN.enable();

                    $find("<%= rcbPymType.ClientID %>").findItemByValue(masterTableView.getCellByColumnUniqueName(selectedItem, "PymType").innerHTML).select();

                    userChangedDateFlag = "N";
                    $find("<%= rdpBillPeriod.ClientID %>").set_selectedDate(new Date(masterTableView.getCellByColumnUniqueName(selectedItem, "BillPeriod").innerHTML));
                    userChangedDateFlag = "Y";

                    if (masterTableView.getCellByColumnUniqueName(selectedItem, "Memo").innerHTML == "&nbsp;")
                        $find("<%= rtbComment.ClientID %>").set_value("");
                    else
                        $find("<%= rtbComment.ClientID %>").set_value(masterTableView.getCellByColumnUniqueName(selectedItem, "Memo").innerHTML);

                    if (populateRecFlag == "Y") {
                        $find("<%= rwReceiptSave.ClientID %>").set_title("Add Receipt");
                    }
                    else {
                        $find("<%= rwReceiptSave.ClientID %>").set_title("Edit Receipt");
                    }
                    $find("<%= rwReceiptSave.ClientID %>").show();
                    Page_ClientValidate("vgCobraReceipts");
                }

                function rcbGroup_OnClientItemsRequesting(sender, args) {
                    args.get_context()["matchStr"] = sender.get_text();
                }

                function rcbGroup_OnClientSelectedIndexChanging(sender, args) {                                                           
                    var rtbGrpNum = $find("<%= rtbGrpNum.ClientID %>");
                    var rcbRepLoc = $find("<%= rcbRepLoc.ClientID %>");
                    var rcbSSN = $find("<%= rcbSSN.ClientID %>");
                    var rtbPartyName = $find("<%= rtbPartyName.ClientID %>");
                    var rtbMemberId = $find("<%= rtbMemberId.ClientID %>");

                    if (args.get_item() != null) {
                        if (args.get_item().get_attributes().getAttribute("grpnum") != undefined && sender.get_value() != args.get_item().get_value()) {
                            rcbRepLoc.clearSelection();
                            rcbRepLoc.get_items().clear();
                            rcbSSN.clearSelection();
                            rcbSSN.get_items().clear();
                            rcbSSN.enable();
                            rcbRepLoc.enable();
                            rtbGrpNum.set_value(args.get_item().get_attributes().getAttribute("grpnum"));
                            rtbPartyName.set_value("");
                            rtbMemberId.set_value("");
                        }
                    }
                    else {
                        rcbRepLoc.clearSelection();
                        rcbRepLoc.get_items().clear();
                        rcbSSN.clearSelection();
                        rcbSSN.get_items().clear();
                        rcbSSN.disable();
                        rcbRepLoc.disable();
                        rtbGrpNum.set_value("");
                        rtbPartyName.set_value("");
                        rtbMemberId.set_value("");
                    }
                }

                function rcbGroup_OnClientSelectedIndexChanged(sender, args) {
                    Page_ClientValidate("vgCobraReceipts");
                }

                function rcbGroup_OnClientDropDownClosed(sender, args) {                       
                    var rcbRepLoc = $find("<%= rcbRepLoc.ClientID %>");
                    var rcbSSN = $find("<%= rcbSSN.ClientID %>");
                    var rtbPartyName = $find("<%= rtbPartyName.ClientID %>");
                    var rtbGrpNum = $find("<%= rtbGrpNum.ClientID %>");
                    var rtbMemberId = $find("<%= rtbMemberId.ClientID %>");
                    if (sender.get_value() == "") {
                        rcbRepLoc.clearSelection();
                        rcbRepLoc.get_items().clear();
                        rcbSSN.clearSelection();
                        rcbSSN.get_items().clear();
                        rcbSSN.disable();
                        rcbRepLoc.disable();
                        rtbGrpNum.set_value("");
                        rtbPartyName.set_value("");
                        rtbMemberId.set_value("");
                    }                    
                }

                function rcbGroup_OnClientBlur(sender, args) {
                    if (sender.get_value() != "") {
                        var rcbRepLoc = $find("<%= rcbRepLoc.ClientID %>");
                        var rcbSSN = $find("<%= rcbSSN.ClientID %>");

                        rcbSSN.enable();
                        rcbRepLoc.enable();
                    }
                }

                function rcbGroup_OnClientItemsRequested(sender, args) {
                    if (sender.get_items().get_count() != 0) {
                        if (sender.get_items().getItem(0).get_text() != "Error" && sender.get_items().getItem(0).get_text() != "Session Expired") {
                            sender.commitChanges();
                        }
                        else if (sender.get_items().getItem(0).get_text() == "Session Expired") {
                            sender.get_items().clear();
                            sender.hideDropDown();
                            alert("Session Expired");
                        }
                        else {
                            if (sender.get_items().getItem(0).get_text() == "Error") {
                                sender.get_items().clear();
                                sender.hideDropDown();
                                alert("Problem in getting groups");
                            }
                        }
                    }
                }

                function cvGroup_ClientValidationFunction(sender, args) {
                    var rcbGroup = $find(sender.id.replace("cvGroup", "rcbGroup"));
                    if (rcbGroup.get_value() == "") {
                        args.IsValid = false;
                    }
                    else {
                        args.IsValid = true;
                    }
                }

                function cvRepLoc_ClientValidationFunction(sender, args) {
                    var rcbRepLoc = $find(sender.id.replace("cvRepLoc", "rcbRepLoc"));
                    if (rcbRepLoc.get_value() == "") {
                        args.IsValid = false;
                    }
                    else {
                        args.IsValid = true;
                    }
                }

                function cvSSN_ClientValidationFunction(sender, args) {              
                    var rcbSSN = $find(sender.id.replace("cvSSN", "rcbSSN"));
                    if (rcbSSN.get_value() == "") {
                        args.IsValid = false;
                    }
                    else {
                        args.IsValid = true;
                    }
                }

                function cvAmount_ClientValidationFunction(sender, args) {
                    var rntbAmount = $find(sender.id.replace("cvAmount", "rntbAmount"));
                    if (rntbAmount.get_value() == 0) {
                        args.IsValid = false;
                    }
                    else {
                        args.IsValid = true;
                    }
                }

                function rcbRepLoc_OnClientItemsRequesting(sender, args) {
                    args.get_context()["matchStr"] = sender.get_text();
                    args.get_context()["grpID"] = $find("<%= rcbGroup.ClientID %>").get_value();
                    args.get_context()["page_name"] = "COBRA_RECEIPTS";

                }

                function rcbRepLoc_OnClientSelectedIndexChanging(sender, args) {
                    if (args.get_item() != null) {
                        args.get_item().set_text(args.get_item().get_attributes().getAttribute("rep_loc_code"));
                    }

                    var rcbSSN = $find("<%= rcbSSN.ClientID %>");
                    if (args.get_item() != null) {
                        rcbSSN.enable();
                    }
                }

                function rcbRepLoc_OnClientSelectedIndexChanged(sender, args) {
                    Page_ClientValidate('vgCobraReceipts');
                }

                function rcbRepLoc_OnClientItemsRequested(sender, args) {

                    if (sender.get_items().get_count() != 0) {
                        if (sender.get_items().getItem(0).get_text() != "Error" && sender.get_items().getItem(0).get_text() != "Session Expired") {
                            sender.commitChanges();
                        }
                        else if (sender.get_items().getItem(0).get_text() == "Session Expired") {
                            sender.get_items().clear();
                            sender.hideDropDown();
                            alert("Session Expired");
                        }
                        else {
                            if (sender.get_items().getItem(0).get_text() == "Error") {
                                sender.get_items().clear();
                                sender.hideDropDown();
                                alert("Problem in getting reporting locations.");
                            }
                        }
                    }
                }

                function rcbSSN_OnClientItemsRequesting(sender, args) {                 
                    args.get_context()["matchStr"] = sender.get_text();
                    args.get_context()["grpID"] = $find("<%= rcbGroup.ClientID %>").get_value();
                }

                function rcbSSN_OnClientSelectedIndexChanged(sender, args) {                               
                    var rtbPartyName = $find("<%= rtbPartyName.ClientID %>");
                    var rtbMemberId = $find("<%= rtbMemberId.ClientID %>");
                    if (args.get_item() != null) {
                        if (args.get_item().get_attributes().getAttribute("fidSSN") != undefined)
                            args.get_item().set_text(args.get_item().get_attributes().getAttribute("fidSSN"));
                        if (args.get_item().get_attributes().getAttribute("ptyName") != undefined) {
                            rtbPartyName.set_value(args.get_item().get_attributes().getAttribute("ptyName"));
                        }
                        if (args.get_item().get_attributes().getAttribute("memberID") != undefined) {
                            rtbMemberId.set_value(args.get_item().get_attributes().getAttribute("memberID"));
                        }
                    }
                    if (sender.get_value() != "") {
                        var ptyID = sender.get_value();
                        var rdpBillPeriod = $find("<%= rdpBillPeriod.ClientID %>").get_selectedDate();

                        if (ptyID != "" && rdpBillPeriod != null) {
                            valProgFlag = "Y";
                            PageMethods.ValidateEmpActive(ptyID, rdpBillPeriod.format("MM-dd-yyyy"), ValidateEmpActiveSuccess, ValidateEmpActiveFailure);
                        }
                    }
                    Page_ClientValidate('vgCobraReceipts');
                }

                function rcbSSN_OnClientDropDownClosed(sender, args) {                              
                    if (sender.get_value() == "") {
                        $find("<%= rtbPartyName.ClientID %>").set_value("");
                        $find("<%= rtbMemberId.ClientID %>").set_value("");
                    }
                }

                function rcbSSN_OnClientItemsRequested(sender, args) {                  
                    if (sender.get_items().get_count() != 0) {
                        if (sender.get_items().getItem(0).get_text() != "Error" && sender.get_items().getItem(0).get_text() != "Session Expired") {
                            sender.commitChanges();
                        }
                        else if (sender.get_items().getItem(0).get_text() == "Session Expired") {
                            sender.get_items().clear();
                            sender.hideDropDown();
                            alert("Session Expired");
                        }
                        else {
                            if (sender.get_items().getItem(0).get_text() == "Error") {
                                sender.get_items().clear();
                                sender.hideDropDown();
                                alert("problem in getting parties.");
                            }
                        }
                    }
                }

                function rdpBillPeriod_OnValueChanged(sender, args) {
                    var ptyID = $find("<%= rcbSSN.ClientID %>").get_value();
                    var rdpBillPeriod = sender.get_selectedDate();

                    if (ptyID != "" && sender.get_selectedDate() != null && userChangedDateFlag == "Y") {
                        valProgFlag = "Y";
                        PageMethods.ValidateEmpActive(ptyID, sender.get_selectedDate().format("MM-dd-yyyy"), ValidateEmpActiveSuccess, ValidateEmpActiveFailure);
                    }
                    return false;
                }

                function ValidateEmpActiveSuccess(result) {
                    if (result.split("|")[0] == "ERROR") {
                        alert(result.split("|")[1]);
                    }
                    valProgFlag = "N";
                    return false;
                }

                function ValidateEmpActiveFailure(result) {
                    alert(result.get_message());
                }

                function CobraRecOnClientKeyPressing(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        if (args.get_domEvent().keyCode == "9") {
                            sender.get_highlightedItem().select();
                        }
                    }
                }

                function onRequestStart(sender, args) {
                    if (args.get_eventTarget().indexOf("rbFile") >= 0) {
                        args.set_enableAjax(false);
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

                function rbSave_OnClientClicking(sender, args) {
                    var recDate, recDesc, recGLDate, bnkAccId, recBchId, mode;
                    if (!Page_ClientValidate("vgCobraRecBatches")) {
                        Page_BlockSubmit = false;
                        return false;
                    }
                    recDesc = $find("<%= rtbRecDesc.ClientID %>").get_value();
                    recGLDate = $find("<%= rdpBatGLDate.ClientID %>").get_selectedDate().format("dd-MMM-yyyy");
                    recDate = $find("<%= rdpRecBatchDate.ClientID %>").get_selectedDate().format("dd-MMM-yyyy");
                    bnkAccId = $find("<%= rcbBankAcc.ClientID %>").get_value();
                    if (document.getElementById("<%= hfCobraRecBatchID.ClientID %>").value == "") {
                        mode = "INSERT";
                        recBchId = "";
                    }
                    else {
                        mode = "UPDATE";
                        recBchId = document.getElementById("<%= hfCobraRecBatchID.ClientID %>").value;
                    }
                    $find("<%= ralpCobraReceipts.ClientID %>").show("<%= rpvCobraReceipts.ClientID %>");
                    PageMethods.ManageReceiptBatches(recBchId, recDate, recDesc, recGLDate, bnkAccId, mode, ManageReceiptBatchesSuccess, ManageReceiptBatchesFailure);
                }

                function rbDelete_OnClientClicking(sender, args) {
                    if (document.getElementById("<%= hfCobraRecBatchID.ClientID %>").value == "")
                        return false;
                    if (confirm("Are you sure you want to delete this Batch?") == false) {
                        return false;
                    }
                    $find("<%= ralpCobraReceipts.ClientID %>").show("<%= rpvCobraReceipts.ClientID %>");
                    PageMethods.ManageReceiptBatches(document.getElementById("<%= hfCobraRecBatchID.ClientID %>").value, '', '', '', '', "DELETE", ManageReceiptBatchesSuccess, ManageReceiptBatchesFailure);
                }

                function ManageReceiptBatchesSuccess(result) {
                    if (result.split("|")[0] == "SUCCESS") {
                        if (result.split("|")[1] == "INSERT")
                            document.getElementById("<%= hfCobraRecBatchID.ClientID %>").value = result.split("|")[2];
                        else if (result.split("|")[1] == "DELETE") {
                            document.getElementById("<%= hfCobraRecBatchID.ClientID %>").value = "";
                            $find("<%= rdpRecBatchDate.ClientID %>").set_selectedDate("");
                            $find("<%= rtbRecDesc.ClientID %>").set_value("");
                            // Added by Vignesh Babu.S.S on 11-02-2016 To Get Server Current Date
                            wsBackStage.GetServerCurrentDate(function GetServerCurrentDateSuccess(retDate) {
                                $find("<%= rdpBatGLDate.ClientID %>").set_selectedDate(retDate);
                            }, function GetServerCurrentDateFailure(retVal) {
                                alert(retVal.get_message());
                            });  
                            $find("<%= rcbBankAcc.ClientID %>").clearSelection();
                            $find("<%= rtbBankDesc.ClientID %>").set_value("");
                        }
                    }
                    else
                        alert(result.split("|")[1]);
                    $find("<%= ralpCobraReceipts.ClientID %>").hide("<%= rpvCobraReceipts.ClientID %>");
                }

                function ManageReceiptBatchesFailure(result) {
                    alert(result.get_message());
                }

                function rbCancel_OnClientClicking(sender, args) {
                    if (document.getElementById("<%= hfCobraRecBatchID.ClientID %>").value != "") {
                        $find("<%= ralpCobraReceipts.ClientID %>").show("<%= rpvCobraReceipts.ClientID %>");
                        PageMethods.GetCobraReceiptBatch(document.getElementById("<%= hfCobraRecBatchID.ClientID %>").value, GetCobraReceiptBatchSuccess, GetCobraReceiptBatchFailure);
                    }
                    return false;
                }

                function GetCobraReceiptBatchSuccess(result) {
                    result = result.split("|");
                    if (result[0] == "SUCCESS") {
                        $find("<%= rtbRecDesc.ClientID %>").set_value(result[2]);
                        $find("<%= rdpRecBatchDate.ClientID %>").set_selectedDate(new Date(result[1]));
                        $find("<%= rdpBatGLDate.ClientID %>").set_selectedDate(new Date(result[3]));
                        $find("<%= rcbBankAcc.ClientID %>").findItemByValue(result[4]).select();
                    }
                    else
                        alert(result[1]);
                    $find("<%= ralpCobraReceipts.ClientID %>").hide("<%= rpvCobraReceipts.ClientID %>");
                }

                function GetCobraReceiptBatchFailure(result) {
                    alert(result.get_message());
                    $find("<%= ralpCobraReceipts.ClientID %>").hide("<%= rpvCobraReceipts.ClientID %>");
                }

                function rwReceiptSave_OnClientClose(sender, args) {

                }

                function rbReceiptSave_OnClientClicked(sender, args) {
                    if (!Page_ClientValidate("vgCobraReceipts")) {
                        Page_BlockSubmit = false;
                        return false;
                    }
                    if (valProgFlag == "N") {
                        $find('<%= ralpCobraReceipts.ClientID %>').show('<%= rwReceiptSave.ClientID %>_C');
                        var cbr_rec_id, cbr_rec_bch_id, pty_id, amount, doc_num, pym_type, bil_period, memo, grp_id, rep_loc_id, adj_flag, mode;
                        cbr_rec_bch_id = document.getElementById("<%= hfCobraRecBatchID.ClientID %>").value;
                        pty_id = $find("<%= rcbSSN.ClientID %>").get_value();
                        amount = $find("<%= rntbAmount.ClientID %>").get_value();
                        doc_num = $find("<%= rtbDocNum.ClientID %>").get_value();
                        pym_type = $find("<%= rcbPymType.ClientID %>").get_value();
                        bil_period = $find("<%= rdpBillPeriod.ClientID %>").get_selectedDate().format('dd-MMM-yy');
                        memo = $find("<%= rtbComment.ClientID %>").get_value();
                        grp_id = $find("<%= rcbGroup.ClientID %>").get_value();
                        rep_loc_id = $find("<%= rcbRepLoc.ClientID %>").get_value();
                        if (document.getElementById("<%= cbAdjustFlag.ClientID %>").checked)
                            adj_flag = "Y";
                        else
                            adj_flag = "N";
                        if ($find("<%= rwReceiptSave.ClientID %>").get_title() == "Edit Receipt") {
                            mode = "UPDATE";
                            cbr_rec_id = $find("<%= rgCobraReceipts.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("CbrRecID");
                        }
                        else {
                            mode = "INSERT";
                            cbr_rec_id = "";
                        }
                        document.getElementById("<%= hfCbrRecIDToSel.ClientID %>").value = cbr_rec_id;
                        PageMethods.ManageReceipts(cbr_rec_id, cbr_rec_bch_id, pty_id, amount, doc_num.toString().toUpperCase(), pym_type, bil_period, memo, grp_id, rep_loc_id, adj_flag, mode, ManageReceiptsSuccess, ManageReceiptsFailure);
                    }
                }

                function ManageReceiptsSuccess(result) {                    
                    result = result.split("|");
                    if (result[0] == "SUCCESS") {
                        if (result[1] == "INSERT" || result[1] == "UPDATE") {
                            if (result[1] == "INSERT") {
                                document.getElementById("<%= hfCbrRecIDToSel.ClientID %>").value = result[2];
                                if ($find("<%= rgCobraReceipts.ClientID %>").get_masterTableView().get_filterExpressions().toString() != "")
                                    ClearReceiptFilter();
                                else
                                    BindReceiptsGrid();
                            }
                            else
                                BindReceiptsGrid();
                            $find('<%= ralpCobraReceipts.ClientID %>').hide('<%= rwReceiptSave.ClientID %>_C');
                            $find("<%= rwReceiptSave.ClientID %>").close();
                        }
                        if (result[1] == "DELETE")
                            BindReceiptsGrid();
                    }
                    else {
                        $find('<%= ralpCobraReceipts.ClientID %>').hide('<%= rwReceiptSave.ClientID %>_C');
                        alert(result[1]);
                    }                    
                }

                function ManageReceiptsFailure(result) {
                    $find('<%= ralpCobraReceipts.ClientID %>').hide('<%= rwReceiptSave.ClientID %>_C');
                    alert(result.get_message());                    
                }

                function rbReceiptCancel_OnClientClicked(sender, args) {
                    $find("<%= rwReceiptSave.ClientID %>").close();
                }

                function imgAddReceipt_OnClientClick(sender) {
                    document.getElementById("<%= hfCobraRecBatchID.ClientID %>").value = "";
                    $find("<%= rdpRecBatchDate.ClientID %>").set_selectedDate("");
                    $find("<%= rtbRecDesc.ClientID %>").set_value("");
                    // Added by Vignesh Babu.S.S on 11-02-2016 To Get Server Current Date
                    wsBackStage.GetServerCurrentDate(function GetServerCurrentDateSuccess(retDate) {
                        $find("<%= rdpBatGLDate.ClientID %>").set_selectedDate(retDate);
                    }, function GetServerCurrentDateFailure(retVal) {
                        alert(retVal.get_message());
                    });      
                    $find("<%= rcbBankAcc.ClientID %>").clearSelection();
                    $find("<%= rtbBankDesc.ClientID %>").set_value("");
                    CobraRecEmptyGrid();
                    ClearReceiptFilter();
                    return false;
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

                // Santhi added for Query Receitps

                function rtsCobraReceipts_OnClientTabSelected(sender, args) {
                    var rtsCobraReceiptsSelIndex = $find("<%= rtsCobraReceipts.ClientID %>").get_selectedIndex();
                    if (rtsCobraReceiptsSelIndex == 1) {
                        CbrRecQueryEmptyGrid();
                        ClearQueryRecFilter();
                    }
                }

                function rgCobraRecQuery_OnGridCreated(sender, args) {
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
                    if (browserWinHeight - 240 > dataHeight)
                        scrollArea.style.height = dataHeight + 17 + "px";
                    else
                        scrollArea.style.height = browserWinHeight - 240 + "px";
                }

                function CbrRecQueryEmptyGrid() {
                    var rgCbrRecQuery = $find("<%= rgCobraRecQuery.ClientID%>").get_masterTableView();
                    rgCbrRecQuery.set_virtualItemCount(0);
                    rgCbrRecQuery.set_dataSource(new Array());
                    rgCbrRecQuery.dataBind();
                    rgCobraRecQuery_OnGridCreated($find("<%= rgCobraRecQuery.ClientID %>"), '');
                }

                function imgQueRefresh_OnClientClick(sender) {
                    CbrRecQueryBindGrid();
                    return false;
                }

                function lnkQueClearFilter_OnClientClick(sender, args) {
                    ClearQueryRecFilter();
                    return false;
                }

                function ClearQueryRecFilter() {
                    var grid = $find("<%= rgCobraRecQuery.ClientID %>");
                    var filterRow = $telerik.$(grid.get_element()).find(".rgFilterRow");
                    var SSN = $telerik.findElement(filterRow[0], "SSN");
                    var MemberID=$telerik.findElement(filterRow[0], "MemberID");
                    var LastName = $telerik.findElement(filterRow[0], "LastName");
                    var FirstName = $telerik.findElement(filterRow[0], "FirstName");
                    var DocNum = $telerik.findElement(filterRow[0], "DocNum");
                    var Amount = $telerik.findElement(filterRow[0], "Amount");
                    var AdminFee = $telerik.findElement(filterRow[0], "AdminFee");
                    var DisbursedAmt = $telerik.findElement(filterRow[0], "DisbursedAmt");
                    var BillDt = $telerik.findElement(filterRow[0], "BillDt");
                    var BatchDate = $telerik.findElement(filterRow[0], "BatchDate");
                    var GLDate = $telerik.findElement(filterRow[0], "GLDate");
                    var GrpNum = $telerik.findElement(filterRow[0], "GrpNum");
                    var Status = $telerik.findElement(filterRow[0], "Status");
                    var StatusChgMemo = $telerik.findElement(filterRow[0], "StatusChgMemo");
                    var Memo = $telerik.findElement(filterRow[0], "Memo");
                    var BatchDesc = $telerik.findElement(filterRow[0], "BatchDesc");
                    var GrpName = $telerik.findElement(filterRow[0], "GrpName");

                    grid.get_masterTableView().get_filterExpressions().clear();

                    CbrRecQueryEmptyGrid();

                    SSN.value = "";
                    LastName.value = "";
                    FirstName.value = "";
                    DocNum.value = "";
                    Amount.value = "";
                    AdminFee.value = "";
                    DisbursedAmt.value = "";
                    BillDt.control.set_selectedDate(null);
                    BatchDate.control.set_selectedDate(null);
                    GLDate.control.set_selectedDate(null);
                    GrpNum.value = "";
                    Status.value = "";
                    StatusChgMemo.value = "";
                    Memo.value = "";
                    BatchDesc.value = "";
                    GrpName.value = "";
                    MemberID.value = "";
                }

                function rgCobraRecQuery_OnCommand(sender, args) {
                    args.set_cancel(true);
                    if (args.get_commandName() == "Sort" || args.get_commandName() == "Page" || args.get_commandName() == "PageSize") {
                        CbrRecQueryBindGrid();
                    }
                }

                function CbrRecQueryBindGrid() {
                    var masterTableView = $find("<%= rgCobraRecQuery.ClientID %>").get_masterTableView();
                    var sortExpressions = $find("<%= rgCobraRecQuery.ClientID %>").get_masterTableView().get_sortExpressions();
                    var filterExpressions = $find("<%= rgCobraRecQuery.ClientID %>").get_masterTableView().get_filterExpressions();
                    var pageIndex = masterTableView.get_currentPageIndex();
                    $find("<%= ralpCobraReceipts.ClientID %>").show("<%= rgCobraRecQuery.ClientID %>");

                    var grid = $find("<%=rgCobraRecQuery.ClientID %>");
                    var filterRow = $telerik.$(grid.get_element()).find(".rgFilterRow");
                    var SSN = $telerik.findElement(filterRow[0], "SSN");
                    var LastName = $telerik.findElement(filterRow[0], "LastName");
                    var FirstName = $telerik.findElement(filterRow[0], "FirstName");
                    var DocNum = $telerik.findElement(filterRow[0], "DocNum");
                    var Amount = $telerik.findElement(filterRow[0], "Amount");
                    var AdminFee = $telerik.findElement(filterRow[0], "AdminFee");
                    var DisbursedAmt = $telerik.findElement(filterRow[0], "DisbursedAmt");
                    var BillDt = $telerik.findElement(filterRow[0], "BillDt");
                    var GLDate = $telerik.findElement(filterRow[0], "GLDate");
                    var BatchDate = $telerik.findElement(filterRow[0], "BatchDate");
                    var GrpNum = $telerik.findElement(filterRow[0], "GrpNum");
                    var Status = $telerik.findElement(filterRow[0], "Status");
                    var StatusChgMemo = $telerik.findElement(filterRow[0], "StatusChgMemo");
                    var Memo = $telerik.findElement(filterRow[0], "Memo");
                    var BatchDesc = $telerik.findElement(filterRow[0], "BatchDesc");
                    var GrpName = $telerik.findElement(filterRow[0], "GrpName");
                    var MemberID = $telerik.findElement(filterRow[0], "MemberID");

                    if (SSN.value == "" && LastName.value == "" && FirstName.value == "" && DocNum.value == "" && Amount.value == "" && AdminFee.value == "" && DisbursedAmt.value == "" && BillDt.value == "" && GLDate.value == "" && BatchDate.value == "" && GrpNum.value == "" && Status.value == "" && StatusChgMemo.value == "" && Memo.value == "" && BatchDesc.value == "" && GrpName.value == "" && MemberID.value == "") {
                        var rgCbrRecQuery = $find("<%= rgCobraRecQuery.ClientID%>").get_masterTableView();
                        rgCbrRecQuery.get_filterExpressions().clear();
                        rgCbrRecQuery.set_virtualItemCount(0);
                        rgCbrRecQuery.set_dataSource(new Array());
                        rgCbrRecQuery.dataBind();
                        rgCobraRecQuery_OnGridCreated($find("<%= rgCobraRecQuery.ClientID %>"), '');
                        $find("<%= ralpCobraReceipts.ClientID %>").hide("<%= rgCobraRecQuery.ClientID %>");
                    }
                    else {
                        wsAccount.GetCobraRecQuery(masterTableView.get_currentPageIndex(), masterTableView.get_pageSize(), sortExpressions.toString(), filterExpressions.toString(), filterExpressions.toList(), GetCobraRecQuerySuccess, GetCobraRecQueryFailure);
                    }
                }


                function GetCobraRecQuerySuccess(CbrQueryList) {
                    var rgCobraRecQuery = $find("<%= rgCobraRecQuery.ClientID %>").get_masterTableView();

                    if (CbrQueryList.length > 0) {
                        if (CbrQueryList[0].ErrMsg == "SUCCESS") {
                            rgCobraRecQuery.set_virtualItemCount(CbrQueryList[0].RowCount);
                            rgCobraRecQuery.set_dataSource(CbrQueryList);
                            rgCobraRecQuery.dataBind();
                            rgCobraRecQuery_OnGridCreated($find("<%= rgCobraRecQuery.ClientID %>"), '');
                        }
                        else {
                            alert(CbrQueryList[0].ErrMsg);
                        }
                    }
                    else {
                        CbrRecQueryEmptyGrid();
                    }
                    $find("<%= ralpCobraReceipts.ClientID %>").hide("<%= rgCobraRecQuery.ClientID %>");
                }

                function GetCobraRecQueryFailure(result) {
                    alert(result.get_message());
                }

                function Showalert() {
                    alert(document.getElementById("<%= hfExceptionMess.ClientID %>").value);
                }

                function rbRecBatPrint_OnClientClicking(sender, args) {                   
                    if (document.getElementById("<%= hfCobraRecBatchID.ClientID %>").value == "") {
                        alert("Please select/add receipt batch");
                        return false;
                    }
                    $find("<%= ralpCobraReceipts.ClientID %>").show("<%= rpvCobraReceipts.ClientID %>");
                    var p_cbr_rec_bch_id = document.getElementById("<%= hfCobraRecBatchID.ClientID %>").value;
                    var param = "+P_REC_BCH_ID= " + p_cbr_rec_bch_id;
                    //Report Conversion
                    // If Show_Report_Button="Y" and Default_to_trdx ="Y(or)N"
                    // If NewTechnolgy and rdf radio buttons are created
                    if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                        var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                        var i;
                        for (i = 0; i < radioLength; i++) {
                            if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                    PageMethods.RunCobraReceiptsReport(param, GetReportFileNameSuccess, GetReportFileNameFailure);
                                    break;
                                }
                                else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                    wsBackStage.GetReportFileName("cobra_receipts_list", "PDF", param, GetReportFileNameSuccess, GetReportFileNameFailure);
                                    break;
                                }
                            }
                        }
                    }
                    //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"
                    else {
                        if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                            wsBackStage.GetReportFileName("cobra_receipts_list", "PDF", param, GetReportFileNameSuccess, GetReportFileNameFailure);
                        }
                        else {
                            PageMethods.RunCobraReceiptsReport(param, GetReportFileNameSuccess, GetReportFileNameFailure);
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
                        alert(retVal[0]);
                    }
                    $find("<%= ralpCobraReceipts.ClientID %>").hide("<%= rpvCobraReceipts.ClientID %>");
                }

                function GetReportFileNameFailure(result) {
                    $find("<%= ralpCobraReceipts.ClientID %>").hide("<%= rpvCobraReceipts.ClientID %>");
                    alert(result.get_message());
                }

                //Added by Karthik on 12-07-2016  --- Start
                // For F4 key
                function rgCobraReceipts_onkeydown(sender, eve) {
                    if (eve.keyCode == '<%= Resources.ShortCutKeys.CopyAllField %>') {
                        eve.preventDefault();
                        if ($find("<%= rgCobraReceipts.ClientID %>").get_masterTableView().get_selectedItems().length == 0) {
                            alert("Please select a record to copy");
                            return false;
                        }
                        populateRecFlag = "Y";
                        ShowReceiptEditRecord();
                        populateRecFlag = "N";
                    }
                }

                // For F3 key
                function rcbGroup_onkeyDown(sender, eve) {
                    if (eve.keyCode == '<%= Resources.ShortCutKeys.CopyField %>') {
                        var masterTableView = $find("<%= rgCobraReceipts.ClientID %>").get_masterTableView();
                        var selectedItem = masterTableView.get_selectedItems()[0];

                        sender.control.clearSelection();
                        sender.control.get_items().clear();
                        sender.control.set_text(masterTableView.getCellByColumnUniqueName(selectedItem, "GroupName").innerHTML);
                        sender.control.set_value(masterTableView.getCellByColumnUniqueName(selectedItem, "GrpID").innerHTML);
                        $find("<%= rtbGrpNum.ClientID %>").set_value(masterTableView.getCellByColumnUniqueName(selectedItem, "GrpNum").innerHTML);
                        eve.preventDefault();
                        Page_ClientValidate("vgCobraReceipts");
                    }
                    PreventBackSpaceTemp(sender, eve);
                }

                function rcbRepLoc_onkeyDown(sender, eve) {
                    if (eve.keyCode == '<%= Resources.ShortCutKeys.CopyField %>') {
                        var masterTableView = $find("<%= rgCobraReceipts.ClientID %>").get_masterTableView();
                        var selectedItem = masterTableView.get_selectedItems()[0];

                        sender.control.clearSelection();
                        sender.control.get_items().clear();
                        sender.control.set_text(masterTableView.getCellByColumnUniqueName(selectedItem, "RepLocCode").innerHTML);
                        sender.control.set_value(masterTableView.getCellByColumnUniqueName(selectedItem, "RepLocID").innerHTML);
                        eve.preventDefault();
                        Page_ClientValidate("vgCobraReceipts");
                    }
                    PreventBackSpaceTemp(sender, eve);
                }

                function rtbDocNum_onkeyDown(sender, eve) {
                    if (eve.keyCode == '<%= Resources.ShortCutKeys.CopyField %>') {
                        var masterTableView = $find("<%= rgCobraReceipts.ClientID %>").get_masterTableView();
                        var selectedItem = masterTableView.get_selectedItems()[0];

                        sender.control.set_value(masterTableView.getCellByColumnUniqueName(selectedItem, "DocNum").innerHTML);
                        eve.preventDefault();
                        Page_ClientValidate("vgCobraReceipts");
                    }
                    PreventBackSpaceTemp(sender, eve);
                }

                function rntbAmount_onkeyDown(sender, eve) {
                    if (eve.keyCode == '<%= Resources.ShortCutKeys.CopyField %>') {
                        var masterTableView = $find("<%= rgCobraReceipts.ClientID %>").get_masterTableView();
                        var selectedItem = masterTableView.get_selectedItems()[0];

                        sender.control.set_value(masterTableView.getCellByColumnUniqueName(selectedItem, "Amount").innerHTML);
                        eve.preventDefault();
                        Page_ClientValidate("vgCobraReceipts");
                    }
                    PreventBackSpaceTemp(sender, eve);
                }

                function rcbSSN_onkeyDown(sender, eve) {                    
                    if (eve.keyCode == '<%= Resources.ShortCutKeys.CopyField %>') {
                        var masterTableView = $find("<%= rgCobraReceipts.ClientID %>").get_masterTableView();
                        var selectedItem = masterTableView.get_selectedItems()[0];

                        sender.control.clearSelection();
                        sender.control.get_items().clear();
                        sender.control.set_text(masterTableView.getCellByColumnUniqueName(selectedItem, "SSN").innerHTML);
                        sender.control.set_value(masterTableView.getCellByColumnUniqueName(selectedItem, "PtyID").innerHTML);
                        $find("<%= rtbPartyName.ClientID %>").set_value(masterTableView.getCellByColumnUniqueName(selectedItem, "PtyName").innerHTML);
                        if (masterTableView.getCellByColumnUniqueName(selectedItem, "MemberID").innerHTML == "&nbsp;")
                                $find("<%= rtbMemberId.ClientID %>").set_value("");
                        else
                            $find("<%= rtbMemberId.ClientID %>").set_value(masterTableView.getCellByColumnUniqueName(selectedItem, "MemberID").innerHTML);                        
                        eve.preventDefault();
                        Page_ClientValidate("vgCobraReceipts");
                    }
                    PreventBackSpaceTemp(sender, eve);
                }

                function rcbPymType_onkeyDown(sender, eve) {
                    if (eve.keyCode == '<%= Resources.ShortCutKeys.CopyField %>') {
                        var masterTableView = $find("<%= rgCobraReceipts.ClientID %>").get_masterTableView();
                        var selectedItem = masterTableView.get_selectedItems()[0];

                        $find("<%= rcbPymType.ClientID %>").findItemByValue(masterTableView.getCellByColumnUniqueName(selectedItem, "PymType").innerHTML).select();
                        eve.preventDefault();
                    }
                    PreventBackSpaceTemp(sender, eve);
                }

                function rdpBillPeriod_onkeyDown(sender, eve) {
                    if (eve.keyCode == '<%= Resources.ShortCutKeys.CopyField %>') {
                        var masterTableView = $find("<%= rgCobraReceipts.ClientID %>").get_masterTableView();
                        var selectedItem = masterTableView.get_selectedItems()[0];
                       
                        $find("<%= rdpBillPeriod.ClientID %>").set_selectedDate(new Date(masterTableView.getCellByColumnUniqueName(selectedItem, "BillPeriod").innerHTML));                       
                        eve.preventDefault();
                    }
                    PreventBackSpaceTemp(sender, eve);
                    Page_ClientValidate("vgCobraReceipts");
                }

                function rtbComment_onkeyDown(sender, eve) {
                    if (eve.keyCode == '<%= Resources.ShortCutKeys.CopyField %>') {
                        var masterTableView = $find("<%= rgCobraReceipts.ClientID %>").get_masterTableView();
                        var selectedItem = masterTableView.get_selectedItems()[0];

                        if (masterTableView.getCellByColumnUniqueName(selectedItem, "Memo").innerHTML == "&nbsp;")
                            $find("<%= rtbComment.ClientID %>").set_value("");
                        else
                            $find("<%= rtbComment.ClientID %>").set_value(masterTableView.getCellByColumnUniqueName(selectedItem, "Memo").innerHTML);
                        eve.preventDefault();
                    }
                    PreventBackSpaceTemp(sender, eve);
                }
                //Added by Karthik ------- End

                function rbGetRecord_OnClientClicking(sender, args) {       //Added by Karthk on 01-03-2017
                    if ($find("<%= rgCobraRecQuery.ClientID %>").get_masterTableView().get_filterExpressions().toString() == "")
                        alert("Please enter some criteria");
                    else
                        CbrRecQueryBindGrid();
                }

                function rgCobraRecQuery_onkeydown(event) {                //Added by Karthk on 01-03-2017 for F8 option.
                    if (event.keyCode == 119) {
                        event.preventDefault();

                        if (document.activeElement.className == "riTextBox riFocused riHover")
                            document.activeElement.control.get_element().blur();
                        if (document.activeElement.className == "rgFilterBox")
                            document.activeElement.blur();

                        setTimeout(function () {
                            if ($find("<%= rgCobraRecQuery.ClientID %>").get_masterTableView().get_filterExpressions().toString() == "")
                                alert("Please enter some criteria");
                            else
                                CbrRecQueryBindGrid();
                        }, 50);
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
            </script>
        </telerik:RadScriptBlock>
        <table id="tblCobraReceipts" runat="server" width="100%">
            <tr>
                <td>
                    <telerik:RadTabStrip ID="rtsCobraReceipts" runat="server" MultiPageID="rmpCobraReceipts"
                        SelectedIndex="0" OnClientTabSelected="rtsCobraReceipts_OnClientTabSelected">
                        <Tabs>
                            <telerik:RadTab Text="COBRA Receipts" Value="CobraReceipts" PageViewID="rpvCobraReceipts"
                                Selected="true" runat="server">
                            </telerik:RadTab>
                            <telerik:RadTab Text="Query" Value="QueryRec" PageViewID="rpvQueryReceipts" runat="server">
                            </telerik:RadTab>
                        </Tabs>
                    </telerik:RadTabStrip>
                    <telerik:RadMultiPage ID="rmpCobraReceipts" runat="server" Width="100%" SelectedIndex="0">
                        <telerik:RadPageView ID="rpvCobraReceipts" runat="server" Width="100%">
                            <table id="tblRecBatch" style="white-space: nowrap;">
                                <tr>
                                    <td style="vertical-align: top;">
                                    </td>
                                    <td style="vertical-align: top;">
                                    </td>
                                    <td style="vertical-align: top;">
                                        <asp:Label ID="lblDate" runat="server" Text="Date" Font-Bold="true"></asp:Label>
                                    </td>
                                    <td style="vertical-align: top;">
                                        <asp:Label ID="lblDesc" runat="server" Text="Description" Font-Bold="true"></asp:Label>
                                    </td>
                                    <td style="vertical-align: top;">
                                        <asp:Label ID="Label1" runat="server" Text="GL Date" Font-Bold="true"></asp:Label>
                                    </td>
                                    <td style="vertical-align: top;">
                                        <asp:Label ID="lblBankAcc" runat="server" Text="Bank Account" Font-Bold="true"></asp:Label>
                                    </td>
                                    <td style="vertical-align: top;">
                                        <asp:Label ID="lblBankDesc" runat="server" Text="Description" Font-Bold="true"></asp:Label>
                                    </td>
                                </tr>
                                <tr>
                                    <td style="vertical-align: top;">
                                        <asp:ImageButton ID="imgSearchReceipt" runat="server" ImageUrl="~/Picture/FindImage.jpg"
                                            ToolTip="Search Batch" Width="18px" Height="18px" OnClientClick="return imgSearchReceipts_OnClientClick(this);" />
                                    </td>
                                    <td style="vertical-align: top;">
                                        <asp:ImageButton ID="imgAddReceipt" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                            OnClientClick="return imgAddReceipt_OnClientClick(this)" CommandName="InitInsert"
                                            ToolTip="Add" />
                                    </td>
                                    <td style="vertical-align: top;">
                                        <telerik:RadDatePicker ID="rdpRecBatchDate" runat="server" Width="100px">
                                            <DateInput ID="diBatchDate" DateFormat="MM-dd-yyyy" runat="server" TabIndex="11">
                                                <ClientEvents OnKeyPress="RestrictEnterKey" />
                                            </DateInput>
                                        </telerik:RadDatePicker>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvBatchDate" runat="server" ControlToValidate="rdpRecBatchDate"
                                            Display="Dynamic" ForeColor="Red" ErrorMessage="Please select Date" ValidationGroup="vgCobraRecBatches"></asp:RequiredFieldValidator>
                                    </td>
                                    <td style="vertical-align: top;">
                                        <telerik:RadTextBox ID="rtbRecDesc" runat="server" MaxLength="60" Style="text-transform: uppercase;"
                                            TabIndex="12">
                                            <ClientEvents OnKeyPress="RestrictEnterKey" />
                                        </telerik:RadTextBox>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvDesc" runat="server" ControlToValidate="rtbRecDesc"
                                            Display="Dynamic" ForeColor="Red" ErrorMessage="Please enter Description" ValidationGroup="vgCobraRecBatches"></asp:RequiredFieldValidator>
                                    </td>
                                    <td style="vertical-align: top;">
                                        <telerik:RadDateInput ID="rdpBatGLDate" runat="server" Width="100px" DateFormat="MM-dd-yyyy"
                                            ReadOnly="true" onkeydown="PreventBackSpaceTemp(this,event);">
                                            <ClientEvents OnKeyPress="RestrictEnterKey" />
                                        </telerik:RadDateInput>
                                    </td>
                                    <td style="vertical-align: top;">
                                        <telerik:RadComboBox ID="rcbBankAcc" runat="server" DataTextField="BNK_ACC_CODE"
                                            HighlightTemplatedItems="true" MarkFirstMatch="true" OnClientKeyPressing="CobraRecOnClientKeyPressing"
                                            DropDownWidth="400px" OnClientSelectedIndexChanged="rcbBankAcc_OnClientSelectedIndexChanged"
                                            Filter="StartsWith" ChangeTextOnKeyBoardNavigation="true" EmptyMessage="Select"
                                            DataValueField="BNK_ACC_ID" DataSourceID="sdsBankAcc" TabIndex="13">
                                            <HeaderTemplate>
                                                <table>
                                                    <tr>
                                                        <td align="left" style="width: 110px;">
                                                            <asp:Label ID="lblBnkAcc" runat="server" Text="Bank Account" />
                                                        </td>
                                                        <td align="left" style="width: 110px;">
                                                            <asp:Label ID="lblAccNum" runat="server" Text="Account Num" />
                                                        </td>
                                                        <td>
                                                            <asp:Label ID="lblDesc" runat="server" Text="Description" />
                                                        </td>
                                                    </tr>
                                                </table>
                                            </HeaderTemplate>
                                            <ItemTemplate>
                                                <table>
                                                    <tr>
                                                        <td style="width: 110px;">
                                                            <asp:Label ID="lblBnkAccVal" runat="server" SkinID="NoBold" Text='<%# Eval("BNK_ACC_CODE")%>' />
                                                        </td>
                                                        <td align="left" style="width: 110px;">
                                                            <asp:Label ID="lblAccNumVal" runat="server" SkinID="NoBold" Text='<%# Eval("BNK_ACC_NUM")%>' />
                                                        </td>
                                                        <td>
                                                            <asp:Label ID="lblDescVal" runat="server" SkinID="NoBold" Text='<%# Eval("DESCRIPTION") %>' />
                                                        </td>
                                                    </tr>
                                                </table>
                                            </ItemTemplate>
                                        </telerik:RadComboBox>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvBankAcc" runat="server" ControlToValidate="rcbBankAcc"
                                            Display="Dynamic" ForeColor="Red" ErrorMessage="Please select Bank" ValidationGroup="vgCobraRecBatches"></asp:RequiredFieldValidator>
                                    </td>
                                    <td style="vertical-align: top;">
                                        <telerik:RadTextBox ID="rtbBankDesc" runat="server" ReadOnly="true" Width="200px"
                                            onkeydown="PreventBackSpaceTemp(this,event);">
                                            <ClientEvents OnKeyPress="RestrictEnterKey" />
                                        </telerik:RadTextBox>
                                    </td>
                                    <td style="vertical-align: top;">
                                        <telerik:RadButton ID="rbRecBatPrint" runat="server" Text="Print" CommandName="Print"
                                            AutoPostBack="false" TabIndex="14" ValidationGroup="vgCobraRecBatches" OnClientClicking="rbRecBatPrint_OnClientClicking">
                                        </telerik:RadButton>
                                    </td>
                                    <td style="padding-left: 10px; vertical-align: top;">
                                        <telerik:RadButton ID="rbSave" runat="server" Text="Save" CommandName="Save" AutoPostBack="false"
                                            TabIndex="15" ValidationGroup="vgCobraRecBatches" OnClientClicking="rbSave_OnClientClicking">
                                        </telerik:RadButton>
                                        <telerik:RadButton ID="rbCancel" runat="server" Text="Cancel" CommandName="Cancel"
                                            AutoPostBack="false" TabIndex="16" OnClientClicking="rbCancel_OnClientClicking">
                                        </telerik:RadButton>
                                        <telerik:RadButton ID="rbDelete" runat="server" Text="Delete" CommandName="Delete"
                                            AutoPostBack="false" TabIndex="17" OnClientClicking="rbDelete_OnClientClicking">
                                        </telerik:RadButton>
                                    </td>
                                </tr>
                            </table>
                            <asp:SqlDataSource ID="sdsBankAcc" runat="server" ProviderName="System.Data.OracleClient"
                                SelectCommand="SELECT 
                                                                bnk_acc_id
                                                                ,bnk_acc_code
                                                                ,bnk_acc_num
                                                                ,description
                                                            FROM
                                                                bank_accounts
                                                            WHERE
                                                                bnk_acc_code IN ('COBRA_MAIN','COBRACHASE')
                                                            ORDER BY bnk_acc_code"></asp:SqlDataSource>
                            <table id="tblCobraRec" runat="server" width="100%" style="table-layout: fixed;">
                                <tr>
                                    <td>
                                        <telerik:RadGrid ID="rgCobraReceipts" runat="server" Width="100%" AutoGenerateColumns="False"
                                            AllowSorting="True" AllowFilteringByColumn="true" AllowMultiColumnSorting="true"
                                            GroupPanelPosition="Top" ResolvedRenderMode="Classic" PageSize="100" onkeydown="rgCobraReceipts_onkeydown(this,event)">
                                            <ValidationSettings ValidationGroup="vgCobraReceipts" />
                                            <ClientSettings>
                                                <Scrolling AllowScroll="true" UseStaticHeaders="true" FrozenColumnsCount="4" />
                                                <ClientEvents OnGridCreated="rgCobraReceipts_OnGridCreated" OnCommand="rgCobraReceipts_OnCommand"
                                                    OnRowDataBound="rgCobraReceipts_OnRowDataBound" />
                                                <Selecting AllowRowSelect="true" />
                                            </ClientSettings>
                                            <MasterTableView ClientDataKeyNames="CbrRecID,GroupName" CommandItemDisplay="Top"
                                                CommandItemSettings-AddNewRecordText="Add Receipt" AllowMultiColumnSorting="true"
                                                PageSize="100">
                                                <CommandItemTemplate>
                                                    <table width="100%">
                                                        <tr>
                                                            <td style="width: 20px">
                                                                <asp:ImageButton ID="ibAddNewRecord" runat="server" ImageUrl="~\Picture\AddRecord.gif"
                                                                    ToolTip="Add Receipt" OnClientClick="return RecInsert_Click(this);" />
                                                            </td>
                                                            <td style="width: 65px" id="tdAddNewRec" runat="server">
                                                                <asp:LinkButton ID="lbAddNewRecord" runat="server" Text="Add Receipt" OnClientClick="return RecInsert_Click(this);"></asp:LinkButton>
                                                            </td>
                                                            <td align="center" id="tdCaption" runat="server">
                                                                <asp:Label ID="lblCaption" runat="server" Text="Press F4 to copy highlighted record" SkinID="NoBold"></asp:Label>
                                                            </td>
                                                            <td style="width: 70px" align="right">
                                                                <asp:LinkButton ID="lnkCBRcptsClrFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                                    OnClientClick="return lnkCBRcptsClrFilter_OnClientClick(this)">
                                                                </asp:LinkButton>
                                                            </td>
                                                            <td style="width: 63px" align="right">
                                                                <asp:LinkButton ID="lnkCBRcptsShowFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"
                                                                    OnClientClick="return lnkCBRcptsShowFilter_OnClientClick(this)">
                                                                </asp:LinkButton>
                                                            </td>
                                                            <td style="width: 20px" align="right">
                                                                <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                    OnClientClick="return imgRefresh_OnClientClick(this)" Width="18px" Height="18px"
                                                                    ToolTip="Refresh" CommandName="RebindGrid" />
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </CommandItemTemplate>
                                                <Columns>
                                                    <telerik:GridEditCommandColumn ButtonType="ImageButton" EditText="Edit" UpdateText="Update"
                                                        InsertText="Save" UniqueName="EditRecColumn">
                                                        <HeaderStyle Width="50px" HorizontalAlign="Center" VerticalAlign="Top" />
                                                        <ItemStyle Width="50px" Wrap="False" HorizontalAlign="Center" VerticalAlign="Top" />
                                                    </telerik:GridEditCommandColumn>
                                                    <telerik:GridTemplateColumn DataField="AdjFlag" FilterControlAltText="Filter AdjFlag column"
                                                        HeaderText="" SortExpression="AdjFlag" UniqueName="AdjFlag">
                                                        <ItemTemplate>
                                                            <asp:CheckBox ID="cbAdjFlag" runat="server" Enabled="false" />
                                                        </ItemTemplate>
                                                        <FilterTemplate>
                                                            <telerik:RadComboBox ID="rcbAdjFlag" runat="server" Width="50px" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("AdjFlag").CurrentFilterValue %>'
                                                                OnClientSelectedIndexChanged="rcbAdjFlag_OnClientSelectedIndexChanged">
                                                                <Items>
                                                                    <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                                    <telerik:RadComboBoxItem runat="server" Text="Yes " Value="Y" />
                                                                    <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                                                </Items>
                                                            </telerik:RadComboBox>
                                                            <telerik:RadScriptBlock ID="rsbAdjFlag" runat="server">
                                                                <script type="text/javascript">
                                                                    function rcbAdjFlag_OnClientSelectedIndexChanged(sender, args) {
                                                                        var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                        if (args.get_item().get_value() == "All")
                                                                            tableView.filter("AdjFlag", args.get_item().get_value(), "NoFilter");
                                                                        else
                                                                            tableView.filter("AdjFlag", args.get_item().get_value(), "EqualTo");
                                                                    }
                                                                </script>
                                                            </telerik:RadScriptBlock>
                                                        </FilterTemplate>
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="60px" />
                                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridBoundColumn DataField="GroupName" FilterControlAltText="Filter GroupNum  column"
                                                        HeaderText="Group" SortExpression="GroupName" UniqueName="GroupName" FilterControlWidth="190px"
                                                        AutoPostBackOnFilter="true">
                                                        <HeaderStyle Width="230px" Font-Bold="true" HorizontalAlign="Center" Wrap="False" />
                                                        <ItemStyle Width="230px" HorizontalAlign="Left" VerticalAlign="top" Wrap="False" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="GrpID" FilterControlAltText="Filter GrpID  column"
                                                        SortExpression="GrpID" UniqueName="GrpID" Display="false">
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="RepLocCode" FilterControlAltText="Filter RepLocCode  column"
                                                        HeaderText="Location" SortExpression="RepLocCode" UniqueName="RepLocCode" FilterControlWidth="90px"
                                                        AutoPostBackOnFilter="true">
                                                        <HeaderStyle Width="130px" Font-Bold="true" HorizontalAlign="Center" Wrap="false" />
                                                        <ItemStyle Width="130px" HorizontalAlign="Left" VerticalAlign="top" Wrap="false" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="RepLocID" FilterControlAltText="Filter RepLocID  column"
                                                        SortExpression="RepLocID" UniqueName="RepLocID" Display="false">
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="DocNum" FilterControlAltText="Filter DocNum  column"
                                                        HeaderText="Chk/Doc Num" SortExpression="DocNum" UniqueName="DocNum" FilterControlWidth="60px"
                                                        AutoPostBackOnFilter="true">
                                                        <HeaderStyle Width="100px" Font-Bold="true" HorizontalAlign="Center" Wrap="false" />
                                                        <ItemStyle Width="100px" HorizontalAlign="Left" VerticalAlign="top" Wrap="false" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="Amount" FilterControlAltText="Filter Amount  column"
                                                        HeaderText="Amount" SortExpression="Amount" UniqueName="Amount" DataFormatString="{0:n}"
                                                        FilterControlWidth="80px" AutoPostBackOnFilter="true">
                                                        <HeaderStyle Width="120px" Font-Bold="true" HorizontalAlign="Center" />
                                                        <ItemStyle Width="120px" HorizontalAlign="Right" VerticalAlign="top" Wrap="false" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="SSN" FilterControlAltText="Filter SSN  column"
                                                        HeaderText="SSN" SortExpression="SSN" UniqueName="SSN" FilterControlWidth="70px"
                                                        AutoPostBackOnFilter="true">
                                                        <HeaderStyle Width="110px" Font-Bold="true" HorizontalAlign="Center" Wrap="false" />
                                                        <ItemStyle Width="110px" HorizontalAlign="Left" VerticalAlign="top" Wrap="false" />
                                                    </telerik:GridBoundColumn>

                                                    <telerik:GridBoundColumn DataField="MemberID" FilterControlAltText="Filter MemberID column"
                                                        HeaderText="Member ID" SortExpression="MemberID" UniqueName="MemberID" FilterControlWidth="95px"
                                                        AutoPostBackOnFilter="true">
                                                        <HeaderStyle Width="135px" Font-Bold="true" HorizontalAlign="Center" Wrap="false" />
                                                        <ItemStyle Width="135px" HorizontalAlign="Left" VerticalAlign="top" Wrap="false" />
                                                    </telerik:GridBoundColumn>

                                                    <telerik:GridBoundColumn DataField="PtyID" FilterControlAltText="Filter PtyID  column"
                                                        SortExpression="PtyID" UniqueName="PtyID" Display="false">
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="PtyName" FilterControlAltText="Filter PtyName  column"
                                                        HeaderText="Name" SortExpression="PtyName" UniqueName="PtyName" FilterControlWidth="160px"
                                                        AutoPostBackOnFilter="true">
                                                        <HeaderStyle Width="200px" Font-Bold="true" HorizontalAlign="Center" Wrap="false" />
                                                        <ItemStyle Width="200px" HorizontalAlign="Left" VerticalAlign="top" Wrap="false" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="PymType" FilterControlAltText="Filter PymType  column"
                                                        HeaderText="Payment Type" SortExpression="PymType" UniqueName="PymType" FilterControlWidth="80px"
                                                        AutoPostBackOnFilter="true">
                                                        <HeaderStyle Width="120px" Font-Bold="true" HorizontalAlign="Center" />
                                                        <ItemStyle Width="120px" HorizontalAlign="Left" VerticalAlign="top" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="GrpNum" FilterControlAltText="Filter GrpNum  column"
                                                        HeaderText="Group Num" SortExpression="GrpNum" UniqueName="GrpNum" FilterControlWidth="60px"
                                                        AutoPostBackOnFilter="true">
                                                        <HeaderStyle Width="100px" Font-Bold="true" HorizontalAlign="Center" Wrap="false" />
                                                        <ItemStyle Width="100px" HorizontalAlign="Left" VerticalAlign="top" Wrap="false" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="BillPeriod" FilterControlAltText="Filter BillPeriod  column"
                                                        HeaderText="Bill Period" SortExpression="BillPeriod" UniqueName="BillPeriod"
                                                        FilterControlWidth="70px" AutoPostBackOnFilter="true" DataType="System.DateTime">
                                                        <HeaderStyle Width="110px" Font-Bold="true" HorizontalAlign="Center" Wrap="false" />
                                                        <ItemStyle Width="110px" HorizontalAlign="Center" VerticalAlign="top" Wrap="false" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="Memo" FilterControlAltText="Filter Memo  column"
                                                        HeaderText="Memo" SortExpression="Memo" UniqueName="Memo" FilterControlWidth="240px"
                                                        AutoPostBackOnFilter="true">
                                                        <HeaderStyle Width="280px" Font-Bold="true" HorizontalAlign="Center" Wrap="false" />
                                                        <ItemStyle Width="280px" HorizontalAlign="Left" VerticalAlign="top" Wrap="false" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" FilterControlAltText="Filter CbrRecDelete column"
                                                        UniqueName="CbrRecDelete">
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" />
                                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" />
                                                    </telerik:GridButtonColumn>
                                                </Columns>
                                            </MasterTableView>
                                        </telerik:RadGrid>
                                        <telerik:RadButton ID="rbFile" runat="server" Style="display: none;">
                                        </telerik:RadButton>
                                        <asp:HiddenField ID="hfReportName" runat="server" Value="" />
                                    </td>
                                </tr>
                            </table>
                        </telerik:RadPageView>
                        <telerik:RadPageView ID="rpvQueryReceipts" runat="server">
                            <table id="tblCobraRecQuery" runat="server" width="100%" style="table-layout: fixed;">
                                <tr>
                                    <td>
                                        <telerik:RadButton ID="rbGetRecord" runat="server" Text="Get Record (F8)" OnClientClicking="rbGetRecord_OnClientClicking"
                                         AutoPostBack="false"></telerik:RadButton>
                                    </td>
                                </tr>
                                <tr>
                                    <td>
                                        <telerik:RadGrid ID="rgCobraRecQuery" runat="server" HeaderStyle-Font-Bold="true"
                                            AllowSorting="True" AllowFilteringByColumn="True" GroupingSettings-CaseSensitive="false"
                                            Width="100%" EnableViewState="false" AllowPaging="true" PagerStyle-Mode="NextPrevAndNumeric"
                                            PagerStyle-Visible="true" PagerStyle-PageButtonCount="15" PageSize="100" PagerStyle-AlwaysVisible="true"
                                            onkeydown="return rgCobraRecQuery_onkeydown(event);">
                                            <GroupingSettings CaseSensitive="false" />
                                            <ClientSettings Selecting-AllowRowSelect="true">
                                                <Scrolling AllowScroll="true" UseStaticHeaders="true" FrozenColumnsCount="4" SaveScrollPosition="true" />
                                                <ClientEvents OnGridCreated="rgCobraRecQuery_OnGridCreated" OnCommand="rgCobraRecQuery_OnCommand" />
                                            </ClientSettings>
                                            <MasterTableView AutoGenerateColumns="False" ClientDataKeyNames="CbrRecID " CommandItemDisplay="Top"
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
                                                        No Cobra Receipts records to Display.
                                                    </center>
                                                </NoRecordsTemplate>
                                                <Columns>
                                                    <telerik:GridBoundColumn DataField="SSN" FilterControlAltText="Filter SSN  column"
                                                        AutoPostBackOnFilter="true" HeaderText="SSN" SortExpression="SSN" UniqueName="SSN"
                                                        CurrentFilterFunction="StartsWith" FilterControlWidth="70%">
                                                        <HeaderStyle Width="100px" Font-Bold="true" HorizontalAlign="Center" />
                                                        <ItemStyle Width="100px" HorizontalAlign="Left" VerticalAlign="top" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="MemberID" FilterControlAltText="Filter MemberID column"
                                                        AutoPostBackOnFilter="true" HeaderText="Member ID" SortExpression="MemberID" UniqueName="MemberID"
                                                        CurrentFilterFunction="StartsWith" FilterControlWidth="77%">
                                                        <HeaderStyle Width="140px" Font-Bold="true" HorizontalAlign="Center" />
                                                        <ItemStyle Width="140px" HorizontalAlign="Left" VerticalAlign="top" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="LastName" FilterControlAltText="Filter LastName  column"
                                                        AutoPostBackOnFilter="true" HeaderText="Last Name" SortExpression="LastName"
                                                        UniqueName="LastName" CurrentFilterFunction="StartsWith" FilterControlWidth="70%">
                                                        <HeaderStyle Width="200px" Font-Bold="true" HorizontalAlign="Center" />
                                                        <ItemStyle Width="200px" HorizontalAlign="Left" VerticalAlign="top" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="FirstName" FilterControlAltText="Filter FirstName  column"
                                                        AutoPostBackOnFilter="true" HeaderText="First Name" SortExpression="FirstName"
                                                        UniqueName="FirstName" CurrentFilterFunction="StartsWith" FilterControlWidth="70%">
                                                        <HeaderStyle Width="200px" Font-Bold="true" HorizontalAlign="Center" />
                                                        <ItemStyle Width="200px" HorizontalAlign="Left" VerticalAlign="top" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="DocNum" FilterControlAltText="Filter DocNum column"
                                                        AutoPostBackOnFilter="true" HeaderText="Document Num" SortExpression="DocNum"
                                                        UniqueName="DocNum" CurrentFilterFunction="StartsWith" FilterControlWidth="70%">
                                                        <HeaderStyle Width="150px" Font-Bold="true" HorizontalAlign="Center" />
                                                        <ItemStyle Width="150px" HorizontalAlign="Left" VerticalAlign="top" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="Amount" FilterControlAltText="Filter Amount column"
                                                        CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true" HeaderText="Amount"
                                                        FilterControlWidth="70%" SortExpression="Amount" UniqueName="Amount" DataFormatString="{0:n}">
                                                        <HeaderStyle Width="100px" Font-Bold="true" HorizontalAlign="Center" />
                                                        <ItemStyle Width="100px" HorizontalAlign="right" VerticalAlign="top" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="AdminFee" FilterControlAltText="Filter AdminFee  column"
                                                        CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true" HeaderText="Admin Fee"
                                                        FilterControlWidth="70%" SortExpression="AdminFee" UniqueName="AdminFee" DataFormatString="{0:n}">
                                                        <HeaderStyle Width="100px" Font-Bold="true" HorizontalAlign="Center" />
                                                        <ItemStyle Width="100px" HorizontalAlign="right" VerticalAlign="top" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="DisbursedAmt" FilterControlAltText="Filter DisbursedAmt column"
                                                        CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true" HeaderText="Disbursed Amt"
                                                        FilterControlWidth="70%" SortExpression="DisbursedAmt" UniqueName="DisbursedAmt"
                                                        DataFormatString="{0:n}">
                                                        <HeaderStyle Width="100px" Font-Bold="true" HorizontalAlign="Center" />
                                                        <ItemStyle Width="100px" HorizontalAlign="right" VerticalAlign="top" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridDateTimeColumn DataField="BillDt" HeaderText="Bill Dt" DataFormatString="{0:MM-dd-yyyy}"
                                                        FilterControlWidth="100px" HeaderStyle-Width="150px" DataType="System.DateTime"
                                                        PickerType="DatePicker" SortExpression="BillDt" FilterDateFormat="MM-dd-yyyy"
                                                        UniqueName="BillDt" ItemStyle-HorizontalAlign="Center" ItemStyle-VerticalAlign="Top"
                                                        ItemStyle-Width="150px" HeaderStyle-HorizontalAlign="Center" HeaderStyle-VerticalAlign="Top"
                                                        HeaderStyle-Font-Bold="true" CurrentFilterFunction="EqualTo" AndCurrentFilterFunction="EqualTo"
                                                        AutoPostBackOnFilter="true">
                                                    </telerik:GridDateTimeColumn>
                                                    <telerik:GridDateTimeColumn DataField="GLDate" HeaderText="GL Date" DataFormatString="{0:MM-dd-yyyy}"
                                                        FilterControlWidth="100px" HeaderStyle-Width="150px" DataType="System.DateTime"
                                                        PickerType="DatePicker" SortExpression="GLDate" FilterDateFormat="MM-dd-yyyy"
                                                        UniqueName="GLDate" ItemStyle-HorizontalAlign="Center" ItemStyle-VerticalAlign="Top"
                                                        ItemStyle-Width="150px" HeaderStyle-HorizontalAlign="Center" HeaderStyle-VerticalAlign="Top"
                                                        HeaderStyle-Font-Bold="true" CurrentFilterFunction="EqualTo" AndCurrentFilterFunction="EqualTo"
                                                        AutoPostBackOnFilter="true">
                                                    </telerik:GridDateTimeColumn>
                                                    <telerik:GridDateTimeColumn DataField="BatchDate" HeaderText="Batch Dt" DataFormatString="{0:MM-dd-yyyy}"
                                                        FilterControlWidth="100px" HeaderStyle-Width="150px" DataType="System.DateTime"
                                                        PickerType="DatePicker" SortExpression="BatchDate" FilterDateFormat="MM-dd-yyyy"
                                                        UniqueName="BatchDate" ItemStyle-HorizontalAlign="Center" ItemStyle-VerticalAlign="Top"
                                                        ItemStyle-Width="150px" HeaderStyle-HorizontalAlign="Center" HeaderStyle-VerticalAlign="Top"
                                                        HeaderStyle-Font-Bold="true" CurrentFilterFunction="EqualTo" AndCurrentFilterFunction="EqualTo"
                                                        AutoPostBackOnFilter="true">
                                                    </telerik:GridDateTimeColumn>
                                                    <telerik:GridBoundColumn DataField="GrpNum" FilterControlAltText="Filter GrpNum column"
                                                        AutoPostBackOnFilter="true" HeaderText="Grp Num" SortExpression="GrpNum" UniqueName="GrpNum"
                                                        CurrentFilterFunction="StartsWith" FilterControlWidth="70%">
                                                        <HeaderStyle Width="100px" Font-Bold="true" HorizontalAlign="Center" />
                                                        <ItemStyle Width="100px" HorizontalAlign="Left" VerticalAlign="top" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="Status" FilterControlAltText="Filter Status column"
                                                        AutoPostBackOnFilter="true" HeaderText="Status" SortExpression="Status" UniqueName="Status"
                                                        CurrentFilterFunction="StartsWith" FilterControlWidth="70%">
                                                        <HeaderStyle Width="150px" Font-Bold="true" HorizontalAlign="Center" />
                                                        <ItemStyle Width="150px" HorizontalAlign="Left" VerticalAlign="top" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="StatusChgMemo" FilterControlAltText="Filter StatusChgMemo column"
                                                        AutoPostBackOnFilter="true" HeaderText="Status Change Memo" SortExpression="StatusChgMemo"
                                                        UniqueName="StatusChgMemo" CurrentFilterFunction="StartsWith" FilterControlWidth="70%">
                                                        <HeaderStyle Width="200px" Font-Bold="true" HorizontalAlign="Center" />
                                                        <ItemStyle Width="200px" HorizontalAlign="Left" VerticalAlign="top" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="Memo" FilterControlAltText="Filter Memo column"
                                                        AutoPostBackOnFilter="true" HeaderText="Memo" SortExpression="Memo" UniqueName="Memo"
                                                        CurrentFilterFunction="StartsWith" FilterControlWidth="70%">
                                                        <HeaderStyle Width="200px" Font-Bold="true" HorizontalAlign="Center" />
                                                        <ItemStyle Width="200px" HorizontalAlign="Left" VerticalAlign="top" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="BatchDesc" FilterControlAltText="Filter BatchDesc column"
                                                        AutoPostBackOnFilter="true" HeaderText="Batch Desc" SortExpression="BatchDesc"
                                                        UniqueName="BatchDesc" CurrentFilterFunction="StartsWith" FilterControlWidth="70%">
                                                        <HeaderStyle Width="200px" Font-Bold="true" HorizontalAlign="Center" />
                                                        <ItemStyle Width="200px" HorizontalAlign="Left" VerticalAlign="top" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="GrpName" FilterControlAltText="Filter GrpName column"
                                                        AutoPostBackOnFilter="true" HeaderText="Grp Name" SortExpression="GrpName" UniqueName="GrpName"
                                                        CurrentFilterFunction="StartsWith" FilterControlWidth="70%">
                                                        <HeaderStyle Width="300px" Font-Bold="true" HorizontalAlign="Center" />
                                                        <ItemStyle Width="300px" HorizontalAlign="Left" VerticalAlign="top" />
                                                    </telerik:GridBoundColumn>
                                                </Columns>
                                            </MasterTableView>
                                            <HeaderStyle Font-Bold="True" />
                                        </telerik:RadGrid>
                                    </td>
                                </tr>
                            </table>
                        </telerik:RadPageView>
                    </telerik:RadMultiPage>
                </td>
            </tr>
        </table>
        <telerik:RadWindow ID="rwCobraReceiptBatch" runat="server" Behaviors="Close,Move"
            EnableShadow="true" Modal="true" VisibleStatusbar="false" Opacity="100" Width="530px">
            <ContentTemplate>
                <table id="tblCobraBatches" runat="server" width="100%" style="table-layout: fixed;">
                    <tr>
                        <td style="width: 60px; padding-left: 20px;">
                            <asp:Label ID="lblBatchDate" runat="server" Text="Batch Date"></asp:Label>
                        </td>
                        <td style="width: 110px;">
                            <telerik:RadDatePicker ID="rdpBatchDate" runat="server" Width="100px">
                                <DateInput ID="rdiBatchDate" runat="server" DateFormat="MM-dd-yyyy" TabIndex="1">
                                </DateInput>
                            </telerik:RadDatePicker>
                        </td>
                        <td style="width: 65px;">
                            <asp:Label ID="lblDescription" runat="server" Text="Description"></asp:Label>
                        </td>
                        <td style="width: 210px;">
                            <telerik:RadTextBox ID="rtbDesc" runat="server" Width="200px" TabIndex="2">
                            </telerik:RadTextBox>
                        </td>
                    </tr>
                    <tr>
                        <td style="width: 60px; padding-left: 20px;">
                            <asp:Label ID="lblGLDate" runat="server" Text="GL Date"></asp:Label>
                        </td>
                        <td style="width: 110px;">
                            <telerik:RadDatePicker ID="rdpGLDate" runat="server" Width="100px">
                                <DateInput ID="rdiGLDate" runat="server" DateFormat="MM-dd-yyyy" TabIndex="3">
                                </DateInput>
                            </telerik:RadDatePicker>
                        </td>
                    </tr>
                    <tr align="center">
                        <td colspan="4">
                            <telerik:RadButton ID="rbFind" runat="server" Text="Find" AutoPostBack="false" OnClientClicked="rbFind_OnClientClicked"
                                TabIndex="4">
                            </telerik:RadButton>
                        </td>
                    </tr>
                    <tr>
                        <td colspan="4">
                            <telerik:RadGrid ID="rgCobraBatches" runat="server" AutoGenerateColumns="false" Width="100%"
                                AllowSorting="true">
                                <ClientSettings EnablePostBackOnRowClick="false">
                                    <Selecting AllowRowSelect="true" />
                                    <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                    <ClientEvents OnCommand="rgCobraBatches_OnCommand" OnRowSelected="rgCobraBatches_OnRowSelected"
                                        OnGridCreated="rgCobraBatches_OnGridCreated" />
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
                                        <telerik:GridBoundColumn DataField="BnkAccID" FilterControlAltText="Filter column column"
                                            HeaderText="Bank Acc ID" UniqueName="BnkAccID" SortExpression="crb.bnk_acc_id">
                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="0px" />
                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" Width="0px" />
                                        </telerik:GridBoundColumn>
                                        <telerik:GridBoundColumn DataField="RecBatID" FilterControlAltText="Filter column column"
                                            HeaderText="Batch ID" UniqueName="RecBatID" SortExpression="crb.cbr_rec_bch_id">
                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="0px" />
                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" Width="0px" />
                                        </telerik:GridBoundColumn>
                                        <telerik:GridBoundColumn DataField="BatchDate" FilterControlAltText="Filter column column"
                                            HeaderText="Date" UniqueName="BatchDate" SortExpression="crb.cbr_rec_bch_date desc">
                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="120px" />
                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" Width="120px" />
                                        </telerik:GridBoundColumn>
                                        <telerik:GridBoundColumn DataField="description" FilterControlAltText="Filter column column"
                                            HeaderText="Description" UniqueName="description" SortExpression="crb.description">
                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" />
                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" />
                                        </telerik:GridBoundColumn>
                                        <telerik:GridBoundColumn DataField="glDate" FilterControlAltText="Filter column column"
                                            HeaderText="GL Date" SortExpression="crb.gl_date" UniqueName="glDate">
                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="100px" />
                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" Width="100px" />
                                        </telerik:GridBoundColumn>
                                    </Columns>
                                </MasterTableView>
                            </telerik:RadGrid>
                            <asp:HiddenField ID="hfCobraRecBatchID" runat="server" Value="" />
                            <asp:HiddenField ID="hfExceptionMess" runat="server" />
                            <asp:HiddenField ID="hfBillPeriod" runat="server" />
                            <asp:HiddenField ID="hfCbrRecIDToSel" runat="server" Value="" />
                        </td>
                    </tr>
                </table>
            </ContentTemplate>
        </telerik:RadWindow>
        <telerik:RadWindow ID="rwReceiptSave" runat="server" Modal="true" VisibleStatusbar="false"
            Title="Add Receipt" Behaviors="move" Width="730px" Height="260px" OnClientClose="rwReceiptSave_OnClientClose">
            <ContentTemplate>
                <table style="table-layout: fixed; width: 100%;">
                    <tr>
                        <td valign="top" style="width: 65px;">
                            <asp:Label ID="lblGroup" runat="server" Text="Group"></asp:Label>
                        </td>
                        <td valign="top" style="width: 260px;">
                            <telerik:RadComboBox ID="rcbGroup" runat="server" AppendDataBoundItems="true" DataValueField="grp_id"
                                Width="250px" DropDownWidth="550px" EnableLoadOnDemand="true" TabIndex="71" MarkFirstMatch="true"
                                DataTextField="name" OnClientItemsRequesting="rcbGroup_OnClientItemsRequesting"
                                OnClientSelectedIndexChanging="rcbGroup_OnClientSelectedIndexChanging" OnClientItemsRequested="rcbGroup_OnClientItemsRequested"
                                ChangeTextOnKeyBoardNavigation="true" OnClientKeyPressing="CobraRecOnClientKeyPressing"
                                AutoPostBack="false" HighlightTemplatedItems="true" OnClientDropDownClosed="rcbGroup_OnClientDropDownClosed"
                                OnClientSelectedIndexChanged="rcbGroup_OnClientSelectedIndexChanged" onkeydown="return rcbGroup_onkeyDown(this, event);"
                                OnClientBlur="rcbGroup_OnClientBlur">
                                <HeaderTemplate>
                                    <table>
                                        <tr>
                                            <td align="left" style="width: 280px;">
                                                <asp:Label ID="lblGroupName" runat="server" Text="Name"></asp:Label>
                                            </td>
                                            <td align="left" style="width: 90px;">
                                                <asp:Label ID="lblGroupNum" runat="server" Text="Group Num"></asp:Label>
                                            </td>
                                        </tr>
                                    </table>
                                </HeaderTemplate>
                                <ClientItemTemplate> 
                                    <table>
                                        <tr>
                                        <td align="left" style="width: 270px;">
                                            #= Attributes.name #   
                                            </td>     
                                            <td align="left" style="width: 80px;">
                                                #= Attributes.grpnum #  
                                            </td>                                                                                                                                                                                  
                                        </tr>
                                    </table>
                                </ClientItemTemplate>
                                <WebServiceSettings Path="../wsAccount.asmx" Method="GetGroups">
                                </WebServiceSettings>
                            </telerik:RadComboBox>
                            <asp:Label ID="lblGroupReq" runat="server" Text="*" ForeColor="Red"></asp:Label>
                            <br />
                            <asp:CustomValidator ID="cvGroup" runat="server" ControlToValidate="rcbGroup" Display="Dynamic"
                                ValidateEmptyText="true" ErrorMessage="Please select Group" ValidationGroup="vgCobraReceipts"
                                Font-Size="11px" ForeColor="Red" ClientValidationFunction="cvGroup_ClientValidationFunction"></asp:CustomValidator>
                        </td>
                        <td valign="top" style="width: 80px;">
                            <asp:Label ID="lblGrpNumTitle" runat="server" Text="Group Num"></asp:Label>
                        </td>
                        <td valign="top" style="width: 110px;">
                            <telerik:RadTextBox ID="rtbGrpNum" runat="server" Width="100px" ReadOnly="true" onkeydown="PreventBackSpaceTemp(this,event);">
                                <ClientEvents OnKeyPress="RestrictEnterKey" />
                            </telerik:RadTextBox>
                        </td>
                        <td valign="top" style="width: 47px;">
                        </td>
                        <td>
                        </td>
                    </tr>
                    <tr>
                        <td valign="top">
                            <asp:Label ID="lblLocation" runat="server" Text="Location"></asp:Label>
                        </td>
                        <td valign="top">
                            <telerik:RadComboBox ID="rcbRepLoc" runat="server" AppendDataBoundItems="true" DataValueField="rep_loc_id"
                                Width="250px" DropDownWidth="300px" EnableLoadOnDemand="true" TabIndex="72" MarkFirstMatch="true"
                                DataTextField="name" OnClientItemsRequesting="rcbRepLoc_OnClientItemsRequesting"
                                OnClientSelectedIndexChanging="rcbRepLoc_OnClientSelectedIndexChanging" OnClientItemsRequested="rcbRepLoc_OnClientItemsRequested"
                                ChangeTextOnKeyBoardNavigation="true" OnClientKeyPressing="CobraRecOnClientKeyPressing"
                                Enabled="false" AutoPostBack="false" HighlightTemplatedItems="true" OnClientSelectedIndexChanged="rcbRepLoc_OnClientSelectedIndexChanged"
                                onkeydown="return rcbRepLoc_onkeyDown(this, event);">
                                <HeaderTemplate>
                                    <table>
                                        <tr>
                                            <td align="left" style="width: 110px;">
                                                <asp:Label ID="lblRepLocCode" runat="server" Text="Location"></asp:Label>
                                            </td>
                                            <td align="left" style="width: 130px;">
                                                <asp:Label ID="lblDesc" runat="server" Text="Description"></asp:Label>
                                            </td>
                                        </tr>
                                    </table>
                                </HeaderTemplate>
                                <ClientItemTemplate> 
                                    <table>
                                        <tr>                                                                                           
                                            <td align="left" style="width: 100px;">
                                            #= Attributes.rep_loc_code #   
                                            </td>
                                            <td align="left" style="width: 120px;">
                                            #= Attributes.description #   
                                            </td>
                                        </tr>
                                    </table>
                                </ClientItemTemplate>
                                <WebServiceSettings Path="../wsAccount.asmx" Method="GetReportingLoc">
                                </WebServiceSettings>
                            </telerik:RadComboBox>
                            <asp:Label ID="lblLocReq" runat="server" Text="*" ForeColor="Red"></asp:Label>
                            <br />
                            <asp:CustomValidator ID="cvRepLoc" runat="server" ControlToValidate="rcbRepLoc" Display="Dynamic"
                                ValidateEmptyText="true" ErrorMessage="Please select Location" ValidationGroup="vgCobraReceipts"
                                Font-Size="11px" ForeColor="Red" ClientValidationFunction="cvRepLoc_ClientValidationFunction"></asp:CustomValidator>
                        </td>
                        <td valign="top">
                            <asp:Label ID="lblDocNumTitle" runat="server" Text="Chk/Doc Num"></asp:Label>
                        </td>
                        <td valign="top">
                            <telerik:RadTextBox ID="rtbDocNum" runat="server" Style="text-transform: uppercase;"
                                Width="100px" TabIndex="73" MaxLength="20" onkeydown="return rtbDocNum_onkeyDown(this, event);">
                                <ClientEvents OnKeyPress="RestrictEnterKey" />
                            </telerik:RadTextBox>
                            <asp:Label ID="lblDocNumReq" runat="server" Text="*" ForeColor="Red"></asp:Label>
                            <br />
                            <asp:RequiredFieldValidator ID="rfvDocNum" runat="server" ControlToValidate="rtbDocNum"
                                Display="Dynamic" ForeColor="Red" ValidationGroup="vgCobraReceipts">Please enter Doc#</asp:RequiredFieldValidator>
                        </td>
                        <td valign="top">
                            <asp:Label ID="lblAmountTitle" runat="server" Text="Amount"></asp:Label>
                        </td>
                        <td valign="top" colspan="3">
                            <telerik:RadNumericTextBox ID="rntbAmount" runat="server" DbValue='<%# Bind("AMOUNT") %>'
                                Width="100px" TabIndex="74" MaxLength="12" onkeydown="return rntbAmount_onkeyDown(this, event);">
                                <ClientEvents OnKeyPress="RestrictEnterKey" />
                                <EnabledStyle HorizontalAlign="Right" />
                            </telerik:RadNumericTextBox>
                         <asp:Label ID="lblAmountReq" runat="server" Text="*" ForeColor="Red"></asp:Label><br />                    
                            <asp:CustomValidator ID="cvAmount" runat="server" ControlToValidate="rntbAmount"
                                Display="Dynamic" ValidateEmptyText="true" ErrorMessage="Please enter a valid amt"
                                ValidationGroup="vgCobraReceipts" Font-Size="11px" ForeColor="Red" ClientValidationFunction="cvAmount_ClientValidationFunction"></asp:CustomValidator>
                  </td>
                    </tr>
                    <tr>
                        <td valign="top">
                            <asp:Label ID="lblSSNTitle" runat="server" Text="SSN"></asp:Label>
                        </td>
                        <td valign="top">
                            <telerik:RadComboBox ID="rcbSSN" runat="server" AppendDataBoundItems="true" DataValueField="pty_id"
                                Width="250px" DropDownWidth="550px" EnableLoadOnDemand="true" TabIndex="75" MarkFirstMatch="true"
                                DataTextField="name" OnClientItemsRequesting="rcbSSN_OnClientItemsRequesting"
                                OnClientSelectedIndexChanged="rcbSSN_OnClientSelectedIndexChanged" OnClientItemsRequested="rcbSSN_OnClientItemsRequested"
                                ChangeTextOnKeyBoardNavigation="true" OnClientKeyPressing="CobraRecOnClientKeyPressing"
                                Enabled="false" AutoPostBack="false" HighlightTemplatedItems="true" OnClientDropDownClosed="rcbSSN_OnClientDropDownClosed"
                                onkeydown="return rcbSSN_onkeyDown(this, event);">
                                <HeaderTemplate>                                 
                                    <table width="100%" style="table-layout: fixed;">
                                        <tr>
                                            <td align="left" style="width: 10%;">
                                                <asp:Label ID="lblPtySSN" runat="server" Text="SSN"></asp:Label>
                                            </td>
                                            <td align="left" style="width: 10%;">
                                                <asp:Label ID="lblMemberID" runat="server" Text="Member ID"></asp:Label>
                                            </td>
                                            <td align="left" style="width: 30%;">
                                                <asp:Label ID="lblPtyName" runat="server" Text="Name"></asp:Label>
                                            </td>
                                        </tr>
                                    </table>
                                </HeaderTemplate>
                                <ClientItemTemplate>
                                    <table width="100%" style="table-layout: fixed;">
                                        <tr>
                                        <td align="left" style="width: 10%;">
                                        #= Attributes.fidSSN #                                                 
                                            </td>  
                                            <td align="left" style="width: 10%;">
                                            #= Attributes.memberID # 
                                            </td>  
                                            <td align="left" style="width: 30%;">
                                                #= Attributes.ptyName #  
                                            </td>                                                                                                                                                                                  
                                        </tr>
                                    </table>  
                                </ClientItemTemplate>
                                <WebServiceSettings Path="../wsAccount.asmx" Method="GetPartyNames">
                                </WebServiceSettings>
                            </telerik:RadComboBox>
                            <asp:Label ID="lblSSNReq" runat="server" Text="*" ForeColor="Red"></asp:Label>
                            <br />
                            <asp:CustomValidator ID="cvSSN" runat="server" ControlToValidate="rcbSSN" Display="Dynamic"
                                ValidateEmptyText="true" ErrorMessage="Please select Party" ValidationGroup="vgCobraReceipts"
                                Font-Size="11px" ForeColor="Red" ClientValidationFunction="cvSSN_ClientValidationFunction"></asp:CustomValidator>
                        </td>
                        <td valign="top">
                            <asp:Label ID="lblPtyNameTitle" runat="server" Text="Name"></asp:Label>
                        </td>
                        <td valign="top" colspan="3">
                            <telerik:RadTextBox ID="rtbPartyName" runat="server" Width="266px" ReadOnly="true"
                                onkeydown="PreventBackSpaceTemp(this,event);">
                                <ClientEvents OnKeyPress="RestrictEnterKey" />
                            </telerik:RadTextBox>
                        </td>
                    </tr>                   
                    <tr>
                       <td valign="top">
                            <asp:Label ID="lblMemberId" runat="server" Text="Member ID"></asp:Label>
                        </td>
                       <td valign="top">
                            <telerik:RadTextBox ID="rtbMemberId" runat="server" Width="100px" ReadOnly="true"
                                onkeydown="PreventBackSpaceTemp(this,event);">
                                <ClientEvents OnKeyPress="RestrictEnterKey" />
                            </telerik:RadTextBox>
                        </td>
                        <td valign="top">
                            <asp:Label ID="lblPymTypeTitle" runat="server" Text="Pymt Type"></asp:Label>
                        </td>
                        <td valign="top">
                            <telerik:RadComboBox ID="rcbPymType" runat="server" EmptyMessage="Select" Width="100px"
                                Filter="StartsWith" MarkFirstMatch="true" TabIndex="76" OnClientKeyPressing="CobraRecOnClientKeyPressing"
                                ChangeTextOnKeyBoardNavigation="true" onkeydown="return rcbPymType_onkeyDown(this, event);">
                                <Items>
                                    <telerik:RadComboBoxItem Text="CASH" Value="CASH" runat="server" />
                                    <telerik:RadComboBoxItem Text="TRANSFER" Value="TRANSFER" runat="server" />
                                    <telerik:RadComboBoxItem Text="EFT" Value="EFT" runat="server" />
                                    <telerik:RadComboBoxItem Text="CHECK" Value="CHECK" runat="server" Selected="true" />
                                </Items>
                            </telerik:RadComboBox>
                            <asp:Label ID="lblPymTypeReq" runat="server" Text="*" ForeColor="Red"></asp:Label>
                            <asp:RequiredFieldValidator ID="rfvPymType" runat="server" ControlToValidate="rcbPymType"
                                Display="Dynamic" ForeColor="Red" ValidationGroup="vgCobraReceipts">Please select Pym Type</asp:RequiredFieldValidator>
                        </td>
                        <td valign="top">
                            <asp:Label ID="lblBilPerTitle" runat="server" Text="Bill Period"></asp:Label>
                        </td>
                        <td valign="top" colspan="3">
                            <telerik:RadDatePicker ID="rdpBillPeriod" runat="server" Width="100px">
                                <DateInput ID="rdiBillPeriod" DateFormat="MM-dd-yyyy" runat="server" ClientEvents-OnValueChanged="rdpBillPeriod_OnValueChanged"
                                    TabIndex="77" onkeydown="return rdpBillPeriod_onkeyDown(this, event);">
                                    <ClientEvents OnKeyPress="RestrictEnterKey" />
                                </DateInput>
                            </telerik:RadDatePicker>
                            <asp:Label ID="lblBilPerReq" runat="server" Text="*" ForeColor="Red"></asp:Label><br />
                            <asp:RequiredFieldValidator ID="rfvBillPeriod" runat="server" ControlToValidate="rdpBillPeriod"
                                Display="Dynamic" ForeColor="Red" ValidationGroup="vgCobraReceipts">Please enter Bill Period</asp:RequiredFieldValidator>
                        </td>
                    </tr>
                    <tr>
                        <td valign="top">
                            <asp:Label ID="lblMemoTitle" runat="server" Text="Memo"></asp:Label>
                        </td>
                        <td valign="top" colspan="3">
                            <telerik:RadTextBox ID="rtbComment" runat="server" Width="448px" TabIndex="78" MaxLength="80" onkeydown="return rtbComment_onkeyDown(this, event);">
                                <ClientEvents OnKeyPress="RestrictEnterKey" />
                            </telerik:RadTextBox>
                        </td>
                        <td colspan="2" valign="top">
                            <asp:CheckBox ID="cbAdjustFlag" runat="server" Text="Adj?" TabIndex="79" />
                        </td>
                    </tr>
                    <tr>
                        <td colspan="8" align="center" valign="top">
                            <telerik:RadButton ID="rbReceiptSave" runat="server" Text="Save" AutoPostBack="false"
                                OnClientClicked="rbReceiptSave_OnClientClicked" TabIndex="710" ValidationGroup="vgCobraReceipts"
                                Width="100px" CausesValidation="true">
                            </telerik:RadButton>
                            <telerik:RadButton ID="rbReceiptCancel" runat="server" Text="Cancel" OnClientClicked="rbReceiptCancel_OnClientClicked"
                                AutoPostBack="false" Width="100px" TabIndex="711" CausesValidation="false">
                            </telerik:RadButton>                                                
                        </td>                      
                    </tr>
                </table>
            </ContentTemplate>
        </telerik:RadWindow>
        <asp:HiddenField ID="hfDefaultToTrdx" runat="server" />
    </div>
    </form>
</body>
</html>
