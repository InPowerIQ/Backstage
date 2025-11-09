<%@ Page Language="VB" AutoEventWireup="false" CodeFile="CarrierCheckReissue.aspx.vb"
    Inherits="Reconciliation_CarrierCheckReissue" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmCarrierCheckReissue" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmCarrierCheck" runat="server" EnablePageMethods="true"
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
        <telerik:RadScriptBlock ID="rsbCarrierCheck" runat="server">
            <script language="javascript" type="text/javascript">

                var alertFlag = "YES";
                var CarrierCheckXML = "";

                function pageLoad() {
                    $(document).ready(function () { $("input").attr("autocomplete", "off"); });
                    BindCarrierCheckEmptyGrid();
                }

                // Restrict Right Click to open browser properties
                document.oncontextmenu = function () {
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

                function RestrictEnterKey(sender, args) {
                    if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13)) {
                        args.set_cancel(true);
                    }
                }

                function OnClientKeyPressing(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        if (args.get_domEvent().keyCode == "9" || (args.get_domEvent().keyCode == "13")) {
                            sender.set_value(sender.get_highlightedItem().get_value());
                        }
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

                // Check Batch Drop down part Begin
                function rcbChkBatch_OnClientItemsRequesting(sender, args) {
                    sender.trackChanges();
                    args.get_context()["matchStr"] = sender.get_text();
                }

                function rcbChkBatch_OnClientItemsRequested(sender, args) {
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
                                    alert(sender.get_items().getItem(0).get_attributes().getAttribute("err_msg"));
                                    sender.get_items().clear();
                                    return false;
                                }
                            }
                        }
                    }
                }

                function rcbChkBatch_OnClientSelectedIndexChanged(sender, args) {
                    if (sender.get_selectedItem() != null) {
                        $find("<%= rtbBatchName.ClientID %>").set_value(args.get_item().get_attributes().getAttribute("batch_name"));
                    }
                }

                function rcbChkBatch_OnClientDropDownClosed(sender, args) {
                    if (sender.get_value() == "") {
                        $find("<%= rtbBatchName.ClientID %>").set_value("");
                    }
                }

                function rcbChkBatch_OnClientDropDownOpening(sender, args) {
                    if ($find("<%= rgCarrierCheck.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgCarrierCheck.ClientID %>").get_masterTableView())) {
                        alert("Please save or cancel the changes");
                        args.set_cancel(true);
                    }
                }
                // Check Batch Drop down part End

                function rgCarrierCheck_OnGridCreated(sender, args) {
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
                    browserWinHeight = (browserWinHeight - 75);

                    var scrollArea = sender.GridDataDiv;
                    var provdecidedHt = browserWinHeight * 0.56;

                    if (provdecidedHt < 50)
                        provdecidedHt = 50;

                    if (scrollArea != null) {
                        var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                        if (provdecidedHt > dataHeight) {
                            scrollArea.style.height = dataHeight + 17 + "px";
                        }
                        else {
                            scrollArea.style.height = provdecidedHt + "px";
                        }
                    }

                    if (sender != undefined) {

                        var frozenScroll = $get(sender.get_id() + "_Frozen");
                        var allColumns = sender.get_masterTableView().get_columns();
                        var scrollLeftOffset = 0;
                        var allColumnsWidth = new Array;

                        for (var i = 0; i < allColumns.length; i++) {
                            allColumnsWidth[i] = allColumns[i].get_element().offsetWidth;
                        }

                        $get(sender.get_id() + "_GridData").onscroll = function (e) {
                            for (var i = 0; i < allColumns.length; i++) {
                                if (!allColumns[i].get_visible()) {
                                    scrollLeftOffset += allColumnsWidth[i];
                                }
                            }
                            var thisScrollLeft = this.scrollLeft;
                            this.scrollLeft = 0;
                            if (thisScrollLeft > 0) {
                                if ($find("<%= rgCarrierCheck.ClientID %>").GridDataDiv.clientWidth > 1000) {
                                    frozenScroll.scrollLeft = scrollLeftOffset + 600;
                                }
                                else {
                                    frozenScroll.scrollLeft = scrollLeftOffset + 500;
                                }
                            }
                            scrollLeftOffset = 0;
                        }
                    }
                }

                function rgCarrierCheck_OnRowSelecting(sender, args) {
                    if ($find("<%= rgCarrierCheck.ClientID %>").get_masterTableView().get_dataItems()[args.get_itemIndexHierarchical()].getDataKeyValue("chk_void_date") != null) {
                        alert("This Check has already been voided.");
                        args.set_cancel(true);
                    }
                }

                function rgCarrierCheck_OnCommand(sender, args) {
                    args.set_cancel(true);
                    if (args.get_commandName() == "Filter") {
                        if ($find("<%= rgCarrierCheck.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgCarrierCheck.ClientID %>").get_masterTableView())) {
                            alert("Please save or cancel the changes");
                            args.set_cancel(true);
                        }
                        else {
                            BindCarrierCheckGrid();
                        }
                    }
                    else if (args.get_commandName() == "Sort" || args.get_commandName() == "PageSize" || args.get_commandName() == "Page") {
                        if ($find("<%= rgCarrierCheck.ClientID %>").get_masterTableView().get_dataItems().length > 0) {
                            if ($find("<%= rgCarrierCheck.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgCarrierCheck.ClientID %>").get_masterTableView())) {
                                alert("Please save or cancel the changes");
                                args.set_cancel(true);
                            }
                            else {
                                BindCarrierCheckGrid();
                            }
                        }
                    }
                }

                function rgCarrierCheck_OnRowDataBound(sender, args) {
                    var lblMemo = args.get_item().findElement("lblMemo");

                    if (args.get_dataItem()["memo"] != null)
                        lblMemo.innerHTML = args.get_dataItem()["memo"];
                    else
                        lblMemo.innerHTML = "";
                }

                function rgCarrierCheck_OnBatchEditCellValueChanged(sender, args) {
                    if (args.get_columnUniqueName() == "memo") {
                        var dataItem = sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1];
                        var chk_reg_id = dataItem.getDataKeyValue("chk_reg_id");
                        var OldMemo = dataItem.getDataKeyValue("memo");
                        var NewMemo = args.get_editorValue().toUpperCase();

                        var rlbCarrierCheck = $find("<%= rlbCarrierCheck.ClientID %>");
                        var matchItem = rlbCarrierCheck.findItemByValue(chk_reg_id);

                        if (matchItem == null) {
                            var item = new Telerik.Web.UI.RadListBoxItem();
                            item.set_text(NewMemo);
                            item.set_value(chk_reg_id);
                            rlbCarrierCheck.trackChanges();
                            rlbCarrierCheck.get_items().add(item);
                            rlbCarrierCheck.commitChanges();
                        }
                        else {
                            if (NewMemo != OldMemo) {
                                matchItem.set_text(NewMemo);
                            }
                            else {
                                rlbCarrierCheck.trackChanges();
                                rlbCarrierCheck.get_items().remove(matchItem);
                                rlbCarrierCheck.commitChanges();
                            }
                        }
                    }
                }

                function lbSaveChanges_OnClientClick(sender) {
                    var rgCarrierCheck = $find("<%= rgCarrierCheck.ClientID %>");
                    if (!rgCarrierCheck.get_batchEditingManager().hasChanges(rgCarrierCheck.get_masterTableView())) {
                        alert("No Changes to save.");
                    }
                    else {
                        var result;
                        if (rgCarrierCheck.get_batchEditingManager().hasChanges(rgCarrierCheck.get_masterTableView())) {
                            result = FormCarrierCheckXML();
                            if (result == false) {
                                return false;
                            }
                            $find("<%= ralpCarrierCheck.ClientID %>").show("<%= tblCarrierCheck.ClientID %>");
                            PageMethods.CarrierCheckUpdate("<CARR_CHK_DTLS>" + CarrierCheckXML + "</CARR_CHK_DTLS>", CarrierCheckUpdateSuccess, CarrierCheckUpdateFailure);
                        }
                    }
                    return false;
                }

                function CarrierCheckUpdateSuccess(result) {
                    if (result == "SUCCESS") {
                        ClearBatchEditingChanges($find("<%= rgCarrierCheck.ClientID %>"));
                        BindCarrierCheckGrid();
                    }
                    else {
                        alert(result);
                    }
                    $find("<%= ralpCarrierCheck.ClientID %>").hide("<%= tblCarrierCheck.ClientID %>");
                }

                function CarrierCheckUpdateFailure(result) {
                    $find("<%= ralpCarrierCheck.ClientID %>").hide("<%= tblCarrierCheck.ClientID %>");
                    alert(result.get_message());
                }

                function lbCancelChanges_OnClientClick(sender) {
                    var rgCarrierCheck = $find("<%= rgCarrierCheck.ClientID %>");
                    if (rgCarrierCheck.get_masterTableView().get_dataItems().length == 0) {
                        return false;
                    }
                    if (rgCarrierCheck.get_batchEditingManager().hasChanges(rgCarrierCheck.get_masterTableView())) {
                        if (!confirm("There are unsaved changes. Are you sure you want to continue?")) {
                            return false;
                        }
                    }
                    ClearBatchEditingChanges(rgCarrierCheck);
                    BindCarrierCheckGrid();
                    return false;
                }

                function ClearBatchEditingChanges(sender) {
                    $find("<%= rlbCarrierCheck.ClientID %>").get_items().clear();
                    sender.get_batchEditingManager()._changes = {};
                    $('#' + sender.get_id() + ' td.rgBatchChanged').removeClass('rgBatchChanged')
                    sender.repaint();
                    return false;
                }

                function FormCarrierCheckXML() {
                    CarrierCheckXML = "";
                    var ReplaceSpecialChars = { "<": "~CHR(60)~", ">": "~CHR(62)~", "&": "~CHR(38)~", '"': "~CHR(34)~", "'": "~CHR(39)~" };
                    var rlbCarrierCheck = $find("<%= rlbCarrierCheck.ClientID %>");
                    var listBoxItemCount = rlbCarrierCheck.get_items().get_count();

                    for (var listItemIndex = 0; listItemIndex < listBoxItemCount; listItemIndex++) {
                        var item = rlbCarrierCheck.getItem(listItemIndex);
                        var FormatMemo = item.get_text().split("|")[0].replace(/<|>|&|"|'/g, function (match) { return ReplaceSpecialChars[match] });
                        AppendCarrierCheckXML(FormatMemo, item.get_value());
                    }
                }

                function AppendCarrierCheckXML(Memo, ChkRegID) {
                    CarrierCheckXML = CarrierCheckXML + "<CHK_DTLS><MEMO>" + Memo + "</MEMO>";
                    CarrierCheckXML = CarrierCheckXML + "<CHK_REG_ID>" + ChkRegID + "</CHK_REG_ID></CHK_DTLS>";
                }

                function imgRefresh_OnClientClick(sender) {
                    var rgCarrierCheck = $find("<%= rgCarrierCheck.ClientID %>");
                    if (rgCarrierCheck.get_batchEditingManager().hasChanges(rgCarrierCheck.get_masterTableView())) {
                        alert("Please save or cancel the changes");
                    }
                    else {
                        if (rgCarrierCheck.get_masterTableView().get_dataItems().length > 0) {
                            BindCarrierCheckGrid();
                        }
                    }
                    return false;
                }

                // ---- Process Button part Begin ----
                function rbProcess_OnClientClicking(sender, args) {
                    var rgCarrierCheck = $find("<%= rgCarrierCheck.ClientID %>");
                    if (rgCarrierCheck.get_masterTableView().get_selectedItems().length == 0) {
                        alert("Please select a item and try again");
                        args.set_cancel(true);
                    }
                    else if (rgCarrierCheck.get_batchEditingManager().hasChanges(rgCarrierCheck.get_masterTableView())) {
                        alert("Please save or cancel the changes");
                        args.set_cancel(true);
                    }
                    else {
                        $find("<%= ralpCarrierCheck.ClientID %>").show("<%= tblCarrierCheck.ClientID %>");
                        var selRecCount = rgCarrierCheck.get_masterTableView().get_selectedItems().length;
                        var chk_reg_id = "";
                        for (var index = 0; index < selRecCount; index++) {
                            if (chk_reg_id == "") {
                                chk_reg_id = rgCarrierCheck.get_masterTableView().get_selectedItems()[index].getDataKeyValue("chk_reg_id");
                            }
                            else {
                                chk_reg_id = chk_reg_id + "," + rgCarrierCheck.get_masterTableView().get_selectedItems()[index].getDataKeyValue("chk_reg_id");
                            }
                        }
                        PageMethods.CheckProcess(chk_reg_id, CheckProcessSuccess, CheckProcessFailure);
                    }
                }

                function CheckProcessSuccess(result) {
                    if (result == "") {
                        alert("Check Operation Completed");
                        BindCarrierCheckGrid();
                    }
                    else {
                        alert(result);
                    }
                    $find("<%= ralpCarrierCheck.ClientID %>").hide("<%= tblCarrierCheck.ClientID %>");
                }

                function CheckProcessFailure(result) {
                    $find("<%= ralpCarrierCheck.ClientID %>").hide("<%= tblCarrierCheck.ClientID %>");
                    alert(result.get_message());
                }
                // ---- Process Button part End ----

                // ---- Details Link Button part Begin ----
                function lnkDetails_OnClientClick(sender) {
                    var rgCarrierCheck = $find("<%= rgCarrierCheck.ClientID %>");
                    if (rgCarrierCheck.get_batchEditingManager().hasChanges(rgCarrierCheck.get_masterTableView())) {
                        alert("Please save or cancel the changes");
                        return false;
                    }
                    else {
                        $find("<%= ralpCarrierCheck.ClientID %>").show("<%= tblCarrierCheck.ClientID %>");
                        var GridRowIndex = sender.parentElement.parentElement.rowIndex - 1;
                        rgCarrierCheck.clearSelectedItems();
                        rgCarrierCheck.get_masterTableView().get_dataItems()[GridRowIndex].set_selected(true);
                        var chk_status_id = rgCarrierCheck.get_masterTableView().get_dataItems()[GridRowIndex].getDataKeyValue("chk_status_id");
                        var chk_reg_id = rgCarrierCheck.get_masterTableView().get_dataItems()[GridRowIndex].getDataKeyValue("chk_reg_id");
                        PageMethods.GetDetails(chk_status_id, chk_reg_id, GetDetailsSuccess, GetDetailsFailure);
                        return false;
                    }
                }

                function GetDetailsSuccess(result) {
                    if (result.split("|")[0] == "SUCCESS") {
                        if (result.split("|")[3] != "") {
                            if (result.split("|")[3] == result.split("|")[1] || result.split("|")[3] == result.split("|")[2]) {
                                $find("<%= ralpCarrierCheck.ClientID %>").hide("<%= tblCarrierCheck.ClientID %>");
                                alert("Warning: This Check has not been issued yet. No details available.");
                            }
                            else {
                                PageMethods.BindDetailsPart(result.split("|")[4], GetBindDetailsSuccess, GetBindDetailsFailure);
                            }
                        }
                        else {
                            $find("<%= ralpCarrierCheck.ClientID %>").hide("<%= tblCarrierCheck.ClientID %>");
                        }
                    }
                    else {
                        $find("<%= ralpCarrierCheck.ClientID %>").hide("<%= tblCarrierCheck.ClientID %>");
                        alert(result.split("|")[0]);
                    }
                }

                function GetDetailsFailure(result) {
                    $find("<%= ralpCarrierCheck.ClientID %>").hide("<%= tblCarrierCheck.ClientID %>");
                    alert(result.get_message());
                }

                function GetBindDetailsSuccess(result) {
                    if (result.length > 0) {
                        if (result[0].ErrMsg == "SUCCESS") {
                            $find("<%= rwCheckDetails.ClientID %>").show();
                            $find("<%= rtbBankCode.ClientID %>").set_value(result[0].bnk_acc_code);
                            $find("<%= rtbDescription.ClientID %>").set_value(result[0].description);
                            $find("<%= rtbChkNum.ClientID %>").set_value(result[0].chk_number);
                            $find("<%= rtbChkStatus.ClientID %>").set_value(result[0].chk_status);
                            $find("<%= rntbAmount.ClientID %>").set_value(result[0].amount_chk);
                            $find("<%= rtbVoidDate.ClientID %>").set_value(result[0].chk_void_date);
                            $find("<%= rtbChkDate.ClientID %>").set_value(result[0].chk_date);
                            $find("<%= rtbBatchID.ClientID %>").set_value(result[0].chk_bat_id);
                            $find("<%= rtbGroup.ClientID %>").set_value(result[0].grp_num);
                            $find("<%= rtbGrpName.ClientID %>").set_value(result[0].name);
                            $find("<%= rtbSSNTIN.ClientID %>").set_value(result[0].fid_ssn);
                            $find("<%= rtbInvoice.ClientID %>").set_value(result[0].carrier_bill_num);
                            $find("<%= rtbCarrier.ClientID %>").set_value(result[0].carrierName);
                            $find("<%= rtbBillDate.ClientID %>").set_value(result[0].carrier_bill_date);
                            $find("<%= rtbplcyNo.ClientID %>").set_value(result[0].carrier_policy_num);
                            $find("<%= rtbrwMemo.ClientID %>").set_value(result[0].memo);
                        }
                        else {
                            alert(result[0].ErrMsg);
                        }
                    }
                    else {
                        $find("<%= rwCheckDetails.ClientID %>").show();
                        $find("<%= rtbBankCode.ClientID %>").set_value("");
                        $find("<%= rtbDescription.ClientID %>").set_value("");
                        $find("<%= rtbChkNum.ClientID %>").set_value("");
                        $find("<%= rtbChkStatus.ClientID %>").set_value("");
                        $find("<%= rntbAmount.ClientID %>").set_value("0.00");
                        $find("<%= rtbVoidDate.ClientID %>").set_value("");
                        $find("<%= rtbChkDate.ClientID %>").set_value("");
                        $find("<%= rtbBatchID.ClientID %>").set_value("");
                        $find("<%= rtbGroup.ClientID %>").set_value("");
                        $find("<%= rtbGrpName.ClientID %>").set_value("");
                        $find("<%= rtbSSNTIN.ClientID %>").set_value("");
                        $find("<%= rtbInvoice.ClientID %>").set_value("");
                        $find("<%= rtbCarrier.ClientID %>").set_value("");
                        $find("<%= rtbBillDate.ClientID %>").set_value("");
                        $find("<%= rtbplcyNo.ClientID %>").set_value("");
                        $find("<%= rtbrwMemo.ClientID %>").set_value("");
                    }
                    $find("<%= ralpCarrierCheck.ClientID %>").hide("<%= tblCarrierCheck.ClientID %>");
                }

                function GetBindDetailsFailure(result) {
                    $find("<%= ralpCarrierCheck.ClientID %>").hide("<%= tblCarrierCheck.ClientID %>");
                    alert(result.get_message());
                }

                // ---- Details Link Button part End ----

                // ---- Get Checks Button Event ----
                function rbGetChecks_OnClientClicking(sender, args) {
                    if (!Page_ClientValidate("vgChecks")) {
                        args.set_cancel(true);
                    }
                    else if ($find("<%= rgCarrierCheck.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgCarrierCheck.ClientID %>").get_masterTableView())) {
                        alert("Please save or cancel the changes");
                        args.set_cancel(true);
                    }
                    else {
                        BindCarrierCheckGrid();
                    }
                }

                // Clear Filter Button Event
                function rbClear_OnClientClicking(sender, args) {
                    if ($find("<%= rgCarrierCheck.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgCarrierCheck.ClientID %>").get_masterTableView())) {
                        alert("Please save or cancel the changes");
                        args.set_cancel(true);
                    }
                    else {
                        $find("<%= rcbChkBatch.ClientID %>").set_value("");
                        $find("<%= rcbChkBatch.ClientID %>").get_items().clear();
                        $find("<%= rcbChkBatch.ClientID %>").clearSelection();
                        $find("<%= rtbBatchName.ClientID %>").set_value("");
                        $find("<%= rtbChkNo.ClientID %>").set_value("");
                        $find("<%= rdpFromDate.ClientID %>").set_selectedDate("");
                        $find("<%= rdpToDate.ClientID %>").set_selectedDate("");
                        var rgCarrierCheck = $find("<%= rgCarrierCheck.ClientID %>");
                        var filterRow = $telerik.$(rgCarrierCheck.get_element()).find(".rgFilterRow");
                        rgCarrierCheck.get_masterTableView().get_filterExpressions().clear();

                        $telerik.findElement(filterRow[0], "fid_ssn").value = "";
                        $telerik.findElement(filterRow[0], "recipientName").value = "";
                        $telerik.findElement(filterRow[0], "chk_date").value = "";
                        $telerik.findElement(filterRow[0], "chk_number").value = "";
                        $telerik.findElement(filterRow[0], "chk_void_date").value = "";
                        $telerik.findElement(filterRow[0], "amount_chk").value = "";
                        $telerik.findElement(filterRow[0], "amount_dep").value = "";
                        $telerik.findElement(filterRow[0], "amount_void").value = "";
                        $telerik.findElement(filterRow[0], "chk_reg_type").value = "";
                        $telerik.findElement(filterRow[0], "chk_status").value = "";
                        $telerik.findElement(filterRow[0], "chk_bat_id").value = "";
                        $telerik.findElement(filterRow[0], "memo").value = "";

                        BindCarrierCheckEmptyGrid();
                    }
                }

                // Bind Carrier Check Rad Grid
                function BindCarrierCheckGrid() {
                    $find("<%= ralpCarrierCheck.ClientID %>").show("<%= tblCarrierCheck.ClientID %>");
                    var whereCond = "";
                    var rcbChkBatch = $find("<%= rcbChkBatch.ClientID %>").get_value();
                    var rtbChkNo = $find("<%= rtbChkNo.ClientID %>").get_value();
                    var rdpFromDate = $find("<%= rdpFromDate.ClientID %>").get_selectedDate();
                    var rdpToDate = $find("<%= rdpToDate.ClientID %>").get_selectedDate();
                    var rgCarrierCheck = $find("<%= rgCarrierCheck.ClientID %>");

                    if (rcbChkBatch != "") {
                        whereCond = " AND cr.chk_bat_id = '" + rcbChkBatch + "'";
                    }
                    if (rtbChkNo != "") {
                        whereCond = whereCond + " AND cr.chk_number = '" + rtbChkNo + "'";
                    }
                    if (rdpFromDate != null) {
                        whereCond = whereCond + " AND cr.chk_date >= '" + rdpFromDate.format("dd-MMM-yyyy") + "'";
                    }
                    if (rdpToDate != null) {
                        whereCond = whereCond + " AND cr.chk_date <= '" + rdpToDate.format("dd-MMM-yyyy") + "'";
                    }
                    var filterExpressions = rgCarrierCheck.get_masterTableView().get_filterExpressions();

                    PageMethods.BindCarrierCheck(rgCarrierCheck.get_masterTableView().get_currentPageIndex(), rgCarrierCheck.get_masterTableView().get_pageSize(), whereCond, rgCarrierCheck.get_masterTableView().get_sortExpressions().toString(), filterExpressions.toList(), GetBindCarrierCheckSuccess, GetBindCarrierCheckFailure);

                }

                function GetBindCarrierCheckSuccess(result) {
                    var rgCarrierCheck = $find("<%= rgCarrierCheck.ClientID %>");
                    if (result.length > 0) {
                        if (result[0].ErrMsg == "SUCCESS") {
                            rgCarrierCheck.get_masterTableView().set_virtualItemCount(result[0].RowCount);
                            rgCarrierCheck.get_masterTableView().set_dataSource(result);
                            rgCarrierCheck.get_masterTableView().dataBind();
                            rgCarrierCheck_OnGridCreated(rgCarrierCheck, '');
                            rgCarrierCheck.clearSelectedItems();
                        }
                        else {
                            alert(result[0].ErrMsg);
                        }
                    }
                    else {
                        BindCarrierCheckEmptyGrid();
                    }
                    $find("<%= ralpCarrierCheck.ClientID %>").hide("<%= tblCarrierCheck.ClientID %>");
                }

                function GetBindCarrierCheckFailure(result) {
                    $find("<%= ralpCarrierCheck.ClientID %>").hide("<%= tblCarrierCheck.ClientID %>");
                    alert(result.get_message());
                }

                // Bind Empty Rad Grid Carrier Check
                function BindCarrierCheckEmptyGrid() {
                    var rgCarrierCheck = $find("<%= rgCarrierCheck.ClientID %>").get_masterTableView();
                    rgCarrierCheck.clearSelectedItems();
                    rgCarrierCheck.set_virtualItemCount(0);
                    rgCarrierCheck.set_dataSource(new Array());
                    rgCarrierCheck.dataBind();
                    rgCarrierCheck_OnGridCreated($find("<%= rgCarrierCheck.ClientID %>"), '');
                }

            </script>
        </telerik:RadScriptBlock>
        <telerik:RadAjaxLoadingPanel ID="ralpCarrierCheck" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <table id="tblCarrierCheck" runat="server" style="table-layout: fixed;">
            <tr>
                <td>
                    <table>
                        <tr>
                            <td width="90px" valign="top">
                                <asp:Label ID="lblChkBatch" runat="server" Text="Check Batch"></asp:Label>
                            </td>
                            <td valign="top">
                                <telerik:RadComboBox ID="rcbChkBatch" runat="server" MarkFirstMatch="true" Filter="StartsWith"
                                    EmptyMessage="" EnableLoadOnDemand="true" AutoPostBack="false" OnClientKeyPressing="OnClientKeyPressing"
                                    ChangeTextOnKeyBoardNavigation="true" HighlightTemplatedItems="true" Width="130px"
                                    AppendDataBoundItems="true" EnableVirtualScrolling="true" DataValueField="CHK_BAT_ID"
                                    TabIndex="1" DropDownWidth="700px" DataTextField="description" OnClientItemsRequesting="rcbChkBatch_OnClientItemsRequesting"
                                    OnClientItemsRequested="rcbChkBatch_OnClientItemsRequested" OnClientSelectedIndexChanged="rcbChkBatch_OnClientSelectedIndexChanged"
                                    OnClientDropDownClosed="rcbChkBatch_OnClientDropDownClosed" OnClientDropDownOpening="rcbChkBatch_OnClientDropDownOpening"
                                    Height="200px">
                                    <HeaderTemplate>
                                        <table>
                                            <tr>
                                                <td align="left" style="width: 120px; vertical-align: top">
                                                    <asp:Label ID="lblHdrBchId" runat="server" Text="Batch ID"></asp:Label>
                                                </td>
                                                <td align="left" style="width: 250px; vertical-align: top">
                                                    <asp:Label ID="lblHdrBchName" runat="server" Text="Batch Name"></asp:Label>
                                                </td>
                                                <td align="left" style="width: 80px; vertical-align: top">
                                                    <asp:Label ID="lblHdrBchDate" runat="server" Text="Batch Date"></asp:Label>
                                                </td>
                                                <td align="left" style="width: 80px; vertical-align: top">
                                                    <asp:Label ID="lblHdrPrcsDate" runat="server" Text="Process Date"></asp:Label>
                                                </td>
                                                <td align="left" style="width: 100px; vertical-align: top">
                                                    <asp:Label ID="lblRecipntTyp" runat="server" Text="Recipient Type"></asp:Label>
                                                </td>
                                            </tr>
                                        </table>
                                    </HeaderTemplate>
                                    <ClientItemTemplate>
                                            <table>
                                                <tr>
                                                    <td align="left" style="width: 120px; vertical-align:top">
                                                        #= Attributes.chk_bat_id #
                                                    </td>
                                                    <td align="left" style="width: 250px; vertical-align:top">
                                                        #= Attributes.batch_name #
                                                    </td>
                                                    <td align="left" style="width: 80px; vertical-align:top">
                                                        #= Attributes.batch_date #
                                                    </td>
                                                    <td align="left" style="width: 80px; vertical-align:top">
                                                        #= Attributes.process_through_date #
                                                    </td>
                                                    <td align="left" style="width: 100px; vertical-align:top">
                                                        #= Attributes.recipient_type #
                                                    </td>
                                                </tr>
                                            </table>
                                    </ClientItemTemplate>
                                    <WebServiceSettings Path="CarrierCheckReissue.aspx" Method="BindCheckBatch">
                                    </WebServiceSettings>
                                </telerik:RadComboBox>
                            </td>
                            <td valign="top">
                                <telerik:RadTextBox ID="rtbBatchName" runat="server" ReadOnly="true" Width="330px"
                                    ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                </telerik:RadTextBox>
                            </td>
                        </tr>
                    </table>
                    <table>
                        <tr>
                            <td width="90px" valign="top">
                                <asp:Label ID="lblChkNo" runat="server" Text="Check No."></asp:Label>
                            </td>
                            <td valign="top">
                                <telerik:RadTextBox ID="rtbChkNo" runat="server" Width="130px" TabIndex="2" ClientEvents-OnKeyPress="RestrictEnterKey">
                                </telerik:RadTextBox>
                            </td>
                            <td valign="top">
                                <asp:Label ID="lblFromDate" runat="server" Text="From Date"></asp:Label>
                            </td>
                            <td valign="top">
                                <telerik:RadDatePicker ID="rdpFromDate" runat="server" Width="110px" MinDate="01-01-1900"
                                    MaxDate="01-01-3000">
                                    <DateInput ID="diStartDate" DateFormat="MM-dd-yyyy" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                        TabIndex="3">
                                    </DateInput>
                                </telerik:RadDatePicker>
                            </td>
                            <td valign="top">
                                <asp:Label ID="lblToDate" runat="server" Text="To Date"></asp:Label>
                            </td>
                            <td valign="top">
                                <telerik:RadDatePicker ID="rdpToDate" runat="server" Width="110px" MinDate="01-01-1900"
                                    MaxDate="01-01-3000">
                                    <DateInput ID="diToDate" DateFormat="MM-dd-yyyy" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                        TabIndex="4">
                                    </DateInput>
                                </telerik:RadDatePicker>
                                <asp:CompareValidator ID="cvDate" runat="server" ControlToValidate="rdpToDate" ForeColor="Red"
                                    Display="Dynamic" Type="Date" Operator="GreaterThanEqual" ControlToCompare="rdpFromDate"
                                    ErrorMessage="<br/>Please check date range" ValidationGroup="vgChecks"></asp:CompareValidator>
                            </td>
                            <td valign="top">
                                <telerik:RadButton ID="rbGetChecks" runat="server" Text="Get Checks" TabIndex="5"
                                    AutoPostBack="false" OnClientClicking="rbGetChecks_OnClientClicking" ValidationGroup="vgChecks">
                                </telerik:RadButton>
                                <telerik:RadButton ID="rbClear" runat="server" Text="Clear Filter" TabIndex="6" AutoPostBack="false"
                                    OnClientClicking="rbClear_OnClientClicking">
                                </telerik:RadButton>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
            <tr>
                <td>
                    <table runat="server" width="100%" style="table-layout: fixed">
                        <tr>
                            <td>
                                <telerik:RadGrid ID="rgCarrierCheck" runat="server" AutoGenerateColumns="false" AllowAutomaticUpdates="True"
                                    AllowMultiRowSelection="true" AllowPaging="true" AllowFilteringByColumn="true"
                                    PageSize="100" PagerStyle-AlwaysVisible="true" AllowSorting="true">
                                    <GroupingSettings CaseSensitive="false" />
                                    <ClientSettings>
                                        <ClientEvents OnGridCreated="rgCarrierCheck_OnGridCreated" OnCommand="rgCarrierCheck_OnCommand"
                                            OnRowSelecting="rgCarrierCheck_OnRowSelecting" OnRowDataBound="rgCarrierCheck_OnRowDataBound"
                                            OnBatchEditCellValueChanged="rgCarrierCheck_OnBatchEditCellValueChanged" />
                                        <Selecting AllowRowSelect="true" />
                                        <Scrolling AllowScroll="true" UseStaticHeaders="true" FrozenColumnsCount="4" />
                                    </ClientSettings>
                                    <MasterTableView CommandItemDisplay="Top" EditMode="Batch" TableLayout="Fixed" AllowMultiColumnSorting="true"
                                        ClientDataKeyNames="chk_reg_id,chk_void_date,chk_status_id" DataKeyNames="chk_reg_id">
                                        <BatchEditingSettings EditType="Row" OpenEditingEvent="Click" />
                                        <CommandItemTemplate>
                                            <table id="tblCarrier" runat="server" width="100%">
                                                <tr>
                                                    <td style="width: 20px; white-space: nowrap;">
                                                        <asp:ImageButton ID="ibSaveChanges" runat="server" ImageUrl="~/Picture/Save.gif"
                                                            ToolTip="Save changes" OnClientClick="return lbSaveChanges_OnClientClick(this)" />
                                                    </td>
                                                    <td style="width: 75px; white-space: nowrap;">
                                                        <asp:LinkButton ID="lbSaveChanges" runat="server" Text="Save changes" OnClientClick="return lbSaveChanges_OnClientClick(this)"></asp:LinkButton>
                                                    </td>
                                                    <td style="width: 20px; white-space: nowrap;">
                                                        <asp:ImageButton ID="ibCancelChanges" runat="server" ImageUrl="~/Picture/Cancel.gif"
                                                            ToolTip="Cancel changes" OnClientClick="return lbCancelChanges_OnClientClick(this)" />
                                                    </td>
                                                    <td style="white-space: nowrap;">
                                                        <asp:LinkButton ID="lbCancelChanges" runat="server" Text="Cancel changes" OnClientClick="return lbCancelChanges_OnClientClick(this)"></asp:LinkButton>
                                                    </td>
                                                    <td align="right" width="20px" style="white-space: nowrap;">
                                                        <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                            Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" OnClientClick="return imgRefresh_OnClientClick(this)" />
                                                    </td>
                                                </tr>
                                            </table>
                                        </CommandItemTemplate>
                                        <NoRecordsTemplate>
                                            <div style="text-align: center">
                                                No records to display
                                            </div>
                                        </NoRecordsTemplate>
                                        <Columns>
                                            <telerik:GridClientSelectColumn UniqueName="Sel?" HeaderText="Sel?">
                                                <HeaderStyle Width="40px" HorizontalAlign="Center" VerticalAlign="Top" />
                                                <ItemStyle Width="40px" HorizontalAlign="Center" VerticalAlign="Top" />
                                            </telerik:GridClientSelectColumn>
                                            <telerik:GridTemplateColumn AllowFiltering="false">
                                                <ItemTemplate>
                                                    <asp:LinkButton ID="lnkDetails" runat="server" Text="Details" OnClientClick="return lnkDetails_OnClientClick(this);"
                                                        ToolTip="Check Details" ForeColor="Blue"></asp:LinkButton>
                                                </ItemTemplate>
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" />
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridBoundColumn DataField="fid_ssn" HeaderText="TIN/SSN" FilterControlAltText="Filter fid_ssn column"
                                                CurrentFilterFunction="StartsWith" FilterControlWidth="75%" SortExpression="fid_ssn"
                                                DataType="System.String" UniqueName="fid_ssn" AutoPostBackOnFilter="true" ReadOnly="true">
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="120px" Font-Bold="true"
                                                    Wrap="false" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="120px" Wrap="false" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="recipientName" HeaderText="Recipient Name" FilterControlAltText="Filter recipientName column"
                                                CurrentFilterFunction="StartsWith" FilterControlWidth="80%" SortExpression="recipientName"
                                                DataType="System.String" UniqueName="recipientName" AutoPostBackOnFilter="true"
                                                ReadOnly="true">
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="270px" Font-Bold="true"
                                                    Wrap="false" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="270px" Wrap="false" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridDateTimeColumn DataField="chk_date" HeaderText="Check Date" PickerType="None"
                                                AutoPostBackOnFilter="true" ReadOnly="true" FilterControlWidth="75%" DataType="System.DateTime"
                                                SortExpression="chk_date" FilterDateFormat="MM-dd-yyyy" UniqueName="chk_date"
                                                CurrentFilterFunction="EqualTo" DataFormatString="{0:MM-dd-yyyy}">
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="120px" Font-Bold="true"
                                                    Wrap="false" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="120px" Wrap="false" />
                                            </telerik:GridDateTimeColumn>
                                            <telerik:GridBoundColumn DataField="chk_number" HeaderText="Check No" FilterControlAltText="Filter chk_number column"
                                                CurrentFilterFunction="EqualTo" FilterControlWidth="75%" SortExpression="chk_number"
                                                DataType="System.String" UniqueName="chk_number" AutoPostBackOnFilter="true"
                                                ReadOnly="true">
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="160px" Font-Bold="true"
                                                    Wrap="false" />
                                                <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="160px" Wrap="false" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridDateTimeColumn DataField="chk_void_date" HeaderText="Void Date" PickerType="None"
                                                AutoPostBackOnFilter="true" ReadOnly="true" FilterControlWidth="75%" DataType="System.DateTime"
                                                SortExpression="chk_void_date" FilterDateFormat="MM-dd-yyyy" UniqueName="chk_void_date"
                                                CurrentFilterFunction="EqualTo" DataFormatString="{0:MM-dd-yyyy}">
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="120px" Font-Bold="true"
                                                    Wrap="false" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="120px" Wrap="false" />
                                            </telerik:GridDateTimeColumn>
                                            <telerik:GridBoundColumn DataField="amount_chk" HeaderText="Check Amount" FilterControlAltText="Filter amount_chk column"
                                                CurrentFilterFunction="EqualTo" FilterControlWidth="75%" SortExpression="amount_chk"
                                                UniqueName="amount_chk" AutoPostBackOnFilter="true" ReadOnly="true">
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="110px" Font-Bold="true"
                                                    Wrap="false" />
                                                <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="110px" Wrap="false" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="amount_dep" HeaderText="Deposit Amount" FilterControlAltText="Filter amount_dep column"
                                                CurrentFilterFunction="EqualTo" FilterControlWidth="80%" SortExpression="amount_dep"
                                                UniqueName="amount_dep" AutoPostBackOnFilter="true" ReadOnly="true">
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="120px" Font-Bold="true"
                                                    Wrap="false" />
                                                <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="120px" Wrap="false" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="amount_void" HeaderText="Amount Voided" FilterControlAltText="Filter amount_void column"
                                                CurrentFilterFunction="EqualTo" FilterControlWidth="80%" SortExpression="amount_void"
                                                UniqueName="amount_void" AutoPostBackOnFilter="true" ReadOnly="true">
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="120px" Font-Bold="true"
                                                    Wrap="false" />
                                                <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="120px" Wrap="false" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="chk_reg_type" HeaderText="Check Type" FilterControlAltText="Filter chk_reg_type column"
                                                CurrentFilterFunction="StartsWith" FilterControlWidth="80%" SortExpression="chk_reg_type"
                                                UniqueName="chk_reg_type" AutoPostBackOnFilter="true" ReadOnly="true">
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="130px" Font-Bold="true"
                                                    Wrap="false" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="130px" Wrap="false" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="chk_status" HeaderText="Status" FilterControlAltText="Filter chk_status column"
                                                CurrentFilterFunction="StartsWith" FilterControlWidth="75%" SortExpression="chk_status"
                                                UniqueName="chk_status" AutoPostBackOnFilter="true" ReadOnly="true">
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="110px" Font-Bold="true"
                                                    Wrap="false" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="110px" Wrap="false" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="chk_bat_id" HeaderText="Check Batch" FilterControlAltText="Filter chk_bat_id column"
                                                CurrentFilterFunction="EqualTo" FilterControlWidth="75%" SortExpression="chk_bat_id"
                                                UniqueName="chk_bat_id" AutoPostBackOnFilter="true" ReadOnly="true">
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" Font-Bold="true"
                                                    Wrap="false" />
                                                <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="100px" Wrap="false" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridTemplateColumn DataField="memo" FilterControlAltText="Filter memo column"
                                                HeaderText="Memo" SortExpression="memo" UniqueName="memo" DataType="System.String"
                                                CurrentFilterFunction="StartsWith" FilterControlWidth="80%" AutoPostBackOnFilter="true">
                                                <EditItemTemplate>
                                                    <telerik:RadTextBox ID="rtbMemo" runat="server" MaxLength="80" Style="text-transform: uppercase"
                                                        Width="100%" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                    </telerik:RadTextBox>
                                                </EditItemTemplate>
                                                <ItemTemplate>
                                                    <asp:Label ID="lblMemo" runat="server" SkinID="custom" Style="text-transform: uppercase">
                                                    </asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="300px"
                                                    Wrap="false" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="300px" Wrap="false" />
                                            </telerik:GridTemplateColumn>
                                        </Columns>
                                    </MasterTableView>
                                </telerik:RadGrid>
                                <telerik:RadListBox ID="rlbCarrierCheck" runat="server" Style="display: none;">
                                </telerik:RadListBox>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
            <tr>
                <td>
                    <table>
                        <tr>
                            <td>
                                <asp:Label ID="lblAction" runat="server" Text="Action : ">
                                </asp:Label>
                            </td>
                            <td>
                                <telerik:RadComboBox ID="rcbAction" runat="server" MarkFirstMatch="true" Filter="StartsWith"
                                    EnableLoadOnDemand="true" AutoPostBack="false" OnClientKeyPressing="OnClientKeyPressing"
                                    ChangeTextOnKeyBoardNavigation="true" HighlightTemplatedItems="true" Width="400px"
                                    Enabled="false">
                                    <Items>
                                        <telerik:RadComboBoxItem Text="Void current check and issue a new check number" Value="Void-Replace"
                                            Selected="true" Font-Bold="true" />
                                    </Items>
                                </telerik:RadComboBox>
                            </td>
                            <td>
                                <telerik:RadButton ID="rbProcess" runat="server" Text="Process" OnClientClicking="rbProcess_OnClientClicking"
                                    ToolTip="Enter value for Process" AutoPostBack="false" TabIndex="7">
                                </telerik:RadButton>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
            <tr>
                <td>
                    <telerik:RadWindow ID="rwCheckDetails" runat="server" Modal="true" VisibleStatusbar="false"
                        Title="Check Details" KeepInScreenBounds="true" Behaviors="Move, Close" Width="850px"
                        Height="300px">
                        <ContentTemplate>
                            <fieldset>
                                <table>
                                    <tr>
                                        <td valign="top">
                                            <asp:Label ID="lblBnkCode" runat="server" Text="Bank Code">
                                            </asp:Label>
                                        </td>
                                        <td valign="top">
                                            <telerik:RadTextBox ID="rtbBankCode" runat="server" Width="200px" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                onkeydown="PreventBackSpaceTemp(this, event);" ReadOnly="true">
                                            </telerik:RadTextBox>
                                        </td>
                                        <td valign="top">
                                            <asp:Label ID="lblDescription" runat="server" Text="Description">
                                            </asp:Label>
                                        </td>
                                        <td valign="top">
                                            <telerik:RadTextBox ID="rtbDescription" runat="server" Width="300px" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                onkeydown="PreventBackSpaceTemp(this, event);" ReadOnly="true">
                                            </telerik:RadTextBox>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td valign="top">
                                            <asp:Label ID="lblChkNum" runat="server" Text="Chk Num">
                                            </asp:Label>
                                        </td>
                                        <td valign="top">
                                            <telerik:RadTextBox ID="rtbChkNum" runat="server" Width="200px" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                onkeydown="PreventBackSpaceTemp(this, event);" ReadOnly="true" Style="text-align: right">
                                            </telerik:RadTextBox>
                                        </td>
                                        <td valign="top">
                                            <asp:Label ID="lblChkStatus" runat="server" Text="Check Status">
                                            </asp:Label>
                                        </td>
                                        <td valign="top">
                                            <telerik:RadTextBox ID="rtbChkStatus" runat="server" Width="200px" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                onkeydown="PreventBackSpaceTemp(this, event);" ReadOnly="true">
                                            </telerik:RadTextBox>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td valign="top">
                                            <asp:Label ID="lblAmount" runat="server" Text="$ Amount">
                                            </asp:Label>
                                        </td>
                                        <td valign="top">
                                            <telerik:RadNumericTextBox ID="rntbAmount" runat="server" Width="200px" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                onkeydown="PreventBackSpaceTemp(this, event);" ReadOnly="true" NumberFormat-DecimalDigits="2"
                                                Style="text-align: right">
                                            </telerik:RadNumericTextBox>
                                        </td>
                                        <td valign="top">
                                            <asp:Label ID="lblVoidDte" runat="server" Text="Void Date">
                                            </asp:Label>
                                        </td>
                                        <td valign="top">
                                            <telerik:RadTextBox ID="rtbVoidDate" runat="server" Width="200px" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                onkeydown="PreventBackSpaceTemp(this, event);" ReadOnly="true">
                                            </telerik:RadTextBox>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td valign="top">
                                            <asp:Label ID="lblChkDate" runat="server" Text="Chk Date">
                                            </asp:Label>
                                        </td>
                                        <td valign="top">
                                            <telerik:RadTextBox ID="rtbChkDate" runat="server" Width="200px" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                onkeydown="PreventBackSpaceTemp(this, event);" ReadOnly="true">
                                            </telerik:RadTextBox>
                                        </td>
                                        <td valign="top">
                                            <asp:Label ID="lblBatchID" runat="server" Text="Batch ID">
                                            </asp:Label>
                                        </td>
                                        <td valign="top">
                                            <telerik:RadTextBox ID="rtbBatchID" runat="server" Width="200px" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                onkeydown="PreventBackSpaceTemp(this, event);" ReadOnly="true">
                                            </telerik:RadTextBox>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td valign="top">
                                            <asp:Label ID="lblGroup" runat="server" Text="Group">
                                            </asp:Label>
                                        </td>
                                        <td valign="top">
                                            <telerik:RadTextBox ID="rtbGroup" runat="server" Width="200px" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                onkeydown="PreventBackSpaceTemp(this, event);" ReadOnly="true">
                                            </telerik:RadTextBox>
                                        </td>
                                        <td valign="top">
                                            <asp:Label ID="lblGrpName" runat="server" Text="Group Name">
                                            </asp:Label>
                                        </td>
                                        <td valign="top">
                                            <telerik:RadTextBox ID="rtbGrpName" runat="server" Width="300px" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                onkeydown="PreventBackSpaceTemp(this, event);" ReadOnly="true">
                                            </telerik:RadTextBox>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td valign="top">
                                            <asp:Label ID="lblSSNTIN" runat="server" Text="SSN/TIN">
                                            </asp:Label>
                                        </td>
                                        <td valign="top">
                                            <telerik:RadTextBox ID="rtbSSNTIN" runat="server" Width="200px" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                onkeydown="PreventBackSpaceTemp(this, event);" ReadOnly="true">
                                            </telerik:RadTextBox>
                                        </td>
                                        <td valign="top">
                                            <asp:Label ID="lblInvoice" runat="server" Text="Invoice"></asp:Label>
                                        </td>
                                        <td valign="top">
                                            <telerik:RadTextBox ID="rtbInvoice" runat="server" Width="200px" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                onkeydown="PreventBackSpaceTemp(this, event);" ReadOnly="true">
                                            </telerik:RadTextBox>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td valign="top">
                                            <asp:Label ID="lblCarrier" runat="server" Text="Carrier">
                                            </asp:Label>
                                        </td>
                                        <td valign="top">
                                            <telerik:RadTextBox ID="rtbCarrier" runat="server" Width="300px" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                onkeydown="PreventBackSpaceTemp(this, event);" ReadOnly="true">
                                            </telerik:RadTextBox>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td valign="top">
                                            <asp:Label ID="lblBillDate" runat="server" Text="Bill Date">
                                            </asp:Label>
                                        </td>
                                        <td valign="top">
                                            <telerik:RadTextBox ID="rtbBillDate" runat="server" Width="200px" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                onkeydown="PreventBackSpaceTemp(this, event);" ReadOnly="true">
                                            </telerik:RadTextBox>
                                        </td>
                                        <td valign="top">
                                            <asp:Label ID="lblPlcyNo" runat="server" Text="Policy Number">
                                            </asp:Label>
                                        </td>
                                        <td valign="top">
                                            <telerik:RadTextBox ID="rtbplcyNo" runat="server" Width="200px" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                onkeydown="PreventBackSpaceTemp(this, event);" ReadOnly="true">
                                            </telerik:RadTextBox>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td valign="top">
                                            <asp:Label ID="lblMemo" runat="server" Text="Memo">                                    
                                            </asp:Label>
                                        </td>
                                        <td valign="top">
                                            <telerik:RadTextBox ID="rtbrwMemo" runat="server" Width="300px" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                onkeydown="PreventBackSpaceTemp(this, event);" ReadOnly="true">
                                            </telerik:RadTextBox>
                                        </td>
                                    </tr>
                                </table>
                            </fieldset>
                        </ContentTemplate>
                    </telerik:RadWindow>
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
