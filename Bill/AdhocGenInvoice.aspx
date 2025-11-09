<%@ Page Language="VB" AutoEventWireup="false" CodeFile="AdhocGenInvoice.aspx.vb" Inherits="Account_AdhocGenInvoice" %>

<%@ Register Src="~/Tools/ucGroupForGrid.ascx" TagName="ucGroupForGrid" TagPrefix="UC" %>
<%@ Register Src="~/Tools/ucHotKeys.ascx" TagName="ucHotKeys" TagPrefix="uc" %>
<%@ Register Src="~/Tools/ucGenInvoice.ascx" TagName="ucGenInvoice" TagPrefix="uc" %>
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
    </style>
</head>
<body>
    <form id="form1" runat="server">
        <div>
            <telerik:RadScriptManager ID="rsmAdhocGenInvoice" runat="server" EnablePageMethods="true">
                <Scripts>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js"></asp:ScriptReference>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js"></asp:ScriptReference>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js"></asp:ScriptReference>
                </Scripts>
            </telerik:RadScriptManager>
            <telerik:RadAjaxLoadingPanel ID="ralpAdhocGenInvoice" runat="server">
            </telerik:RadAjaxLoadingPanel>
            <telerik:RadAjaxManager ID="ramAdhocGenInvoice" runat="server">
                <AjaxSettings>
                    <telerik:AjaxSetting AjaxControlID="tblAdhocGenInvoice">
                        <UpdatedControls>
                            <telerik:AjaxUpdatedControl ControlID="tblAdhocGenInvoice" LoadingPanelID="ralpAdhocGenInvoice" />
                            <telerik:AjaxUpdatedControl ControlID="hfParam" />
                        </UpdatedControls>
                    </telerik:AjaxSetting>
                </AjaxSettings>
                <AjaxSettings>
                    <telerik:AjaxSetting AjaxControlID="tblAttachmtDetails">
                        <UpdatedControls>
                            <telerik:AjaxUpdatedControl ControlID="tblAttachmtDetails" LoadingPanelID="ralpAdhocGenInvoice" />
                            <telerik:AjaxUpdatedControl ControlID="tblAttachmtDtl" />
                            <telerik:AjaxUpdatedControl ControlID="ucHotKeys" />
                        </UpdatedControls>
                    </telerik:AjaxSetting>
                </AjaxSettings>
            </telerik:RadAjaxManager>
            <telerik:RadScriptBlock ID="rsbAdhocGenInvoice" runat="server">
                <script type="text/javascript" language="javascript">
                    var browserWinHeight;
                    var browserWinWidth;
                    var mode;
                    var ApproveInvFlag = "N";
                    var populateRecFlag = "N";
                    var CopyConfirmInv;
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
                        $(document).ready(function () { $("input").attr("autocomplete", "off"); });
                        //To set the current server date as Default
                        wsBackStage.GetServerCurrentDate(function GetServerCurrentDateSuccess(retDate) {
                            $find("<%= rdpInvoiceDate.ClientID %>").set_selectedDate(retDate);
                        }, function GetServerCurrentDateFailure(retVal) {
                            alert(retVal.get_message());
                        });
                        if ($find("<%= rtbstatus.ClientID%>").get_value() == "NEW" || $find("<%= rtbstatus.ClientID%>").get_value() == "APPROVED" || $find("<%= rtbstatus.ClientID%>").get_value() == "CANCELLED") {
                            BindrgAdhocDtls();
                        }
                        else {
                            $find("<%= rtbstatus.ClientID%>").set_value("NEW");
                            BindrgAdhocDtls();
                        }
                        var rgAdhoc = $find("<%= rgAdhoc.ClientID %>");
                        rgAdhoc.get_masterTableView().hideFilterItem();
                        $telerik.findElement(document, "lblTotalAmt").innerHTML = "0.00";
                        $telerik.findElement(rgAdhoc.get_element(), "lnkInvoiceClrFilter").style.display = "none";
                        document.getElementById("<%= rbDelete.ClientID%>").style.display = "none";
                        document.getElementById("<%= ibAddInvoice.ClientID%>").style.display = "none";                        
                        if (document.getElementById("<%= hfAdhocInvHdrID.ClientID %>").value != "") {
                            document.getElementById("<%= ImgAttachment.ClientID%>").style.display = "";
                            document.getElementById("<%= ibAddInvoice.ClientID%>").style.display = "";                           
                            if ($find("<%= rtbstatus.ClientID%>").get_value() == "APPROVED" || $find("<%= rtbstatus.ClientID%>").get_value() == "CANCELLED") {
                                document.getElementById("<%= rbDelete.ClientID%>").style.display = "none";
                            }
                            else {
                                document.getElementById("<%= rbDelete.ClientID%>").style.display = "";
                            }
                        }
                        else {
                            document.getElementById("<%= ImgAttachment.ClientID%>").style.display = "none";
                        }
                        document.getElementById("<%= tdLblCancelReason.ClientID%>").style.display = "none";
                        document.getElementById("<%= tdRtbCancelReasonHdr.ClientID%>").style.display = "none";
                    }

                    function imgHotKeys_OnMouseOver(sender, args) {
                        var grid = sender.id.split("_")[0];
                        var radToolTip = $find("<%= ucHotKeys.ClientID %>" + "_rtHotKey");
                        radToolTip.show();
                        $telerik.findControl(document, "rtHotKey").set_targetControlID(sender.id);
                        ShowHideHotKeys('N', 'Y', 'Y', 'Y', 'N', 'N', 'N', 'N', 'N', 'N', 'N');
                    }

                    function imgAdhocRefresh_OnClientClick(sender) {
                        if ($find("<%= rgAdhoc.ClientID%>").get_masterTableView().get_dataItems().length != 0) {
                            if (($find("<%= rgAdhoc.ClientID%>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) || ($find("<%= rgAdhoc.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgAdhoc.ClientID %>").get_masterTableView())) == true) {
                                alert("Please save or cancel changes.");
                                return false;
                            }
                            else {
                                BindrgAdhocDtls();
                            }
                        }
                        return false;
                    }

                    // Invoice ClearFilter
                    function lnkInvoiceClrFilter_OnClientClick(sender) {
                        if ($find("<%= rgAdhoc.ClientID%>").get_masterTableView().get_dataItems().length != 0) {
                            if (($find("<%= rgAdhoc.ClientID%>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) || ($find("<%= rgAdhoc.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgAdhoc.ClientID %>").get_masterTableView())) == true) {
                                alert("Please save or cancel changes.");
                                return false;
                            }
                        }
                        clearInvoice();
                        return false;
                    }

                    // Invoice - ShowFilter
                    function lnkInvoiceShowFilter_OnClientClick(sender) {
                        if ($find("<%= rgAdhoc.ClientID%>").get_masterTableView().get_dataItems().length != 0) {
                            if (($find("<%= rgAdhoc.ClientID%>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) || ($find("<%= rgAdhoc.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgAdhoc.ClientID %>").get_masterTableView())) == true) {
                                alert("Please save or cancel changes.");
                                return false;
                            }
                        }
                        if (sender.innerHTML == "Show Filter") {
                            $find("<%= rgAdhoc.ClientID%>").get_masterTableView().showFilterItem();
                            sender.innerHTML = "Hide Filter";
                            $telerik.findElement($find("<%= rgAdhoc.ClientID%>").get_element(), "lnkInvoiceClrFilter").style.display = "";
                            rgAdhoc_OnGridCreated($find("<%= rgAdhoc.ClientID%>"), '');
                        }
                        else {
                            $find("<%= rgAdhoc.ClientID%>").get_masterTableView().hideFilterItem();
                            sender.innerHTML = "Show Filter";
                            $telerik.findElement($find("<%= rgAdhoc.ClientID%>").get_element(), "lnkInvoiceClrFilter").style.display = "none";
                            clearInvoice();
                        }
                        return false;
                    }

                    function lnkGetInvoice_OnClientClicking(sender, args) {

                        if ($find("<%= rgAdhoc.ClientID%>").get_masterTableView().get_dataItems().length != 0) {
                            if (($find("<%= rgAdhoc.ClientID%>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) || ($find("<%= rgAdhoc.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgAdhoc.ClientID %>").get_masterTableView())) == true) {
                                alert("Please save or cancel changes.");
                                return false;
                            }
                        }
                        if ($find("<%= rgAdhoc.ClientID %>").get_masterTableView().get_filterExpressions().toString() == "") {
                            alert("Please enter some filter criteria");
                            return false;
                        }
                        BindrgAdhocDtls();
                        return false;
                    }


                    //-------------------------------------------------------f3,f4,f6,f8 Begin----------------------------------------------------------------------//
                    function GetSelectedItem() {
                        var masterTableView = $find("<%= rgAdhoc.ClientID %>").get_masterTableView();
                        var currentRecIndex = $find("<%= rgAdhoc.ClientID %>").get_batchEditingManager().get_currentlyEditedRow().id.split("__")[1];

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
                        var totItemCount = $find("<%= rgAdhoc.ClientID %>").get_masterTableView().get_dataItems().length;
                        for (itemIndex = 0; itemIndex < totItemCount; itemIndex++) {
                            if ($find("<%= rgAdhoc.ClientID %>").get_masterTableView().get_dataItems()[itemIndex].get_itemIndexHierarchical() < 0)
                                count++;
                            else
                                break;
                        }
                        return count;
                    }

                    function rcbTypeCode_onkeyDown(sender, eve) {
                        if (eve.keyCode == '<%= Resources.ShortCutKeys.CopyField %>') {
                            var masterTableView = $find("<%= rgAdhoc.ClientID %>").get_masterTableView();
                            var adh_inv_det_typ_code, adh_inv_det_typ_id;
                            if (GetSelectedItem() == false)
                                return false;
                            sender.control.clearSelection();
                            sender.control.get_items().clear();
                            adh_inv_det_typ_code = masterTableView.getCellByColumnUniqueName(selectedItem, "adh_inv_det_typ_code").children[0].innerHTML.trim();
                            adh_inv_det_typ_id = masterTableView.getCellByColumnUniqueName(selectedItem, "adh_inv_det_typ_id").children[0].innerHTML.trim();
                            sender.control.showDropDown();
                            setTimeout(function () {
                                sender.control.set_text(adh_inv_det_typ_code);
                                sender.control.set_value(adh_inv_det_typ_id);
                                document.getElementById(sender.id.replace("adh_inv_det_typ_code_rcbTypeCode", "adh_inv_det_typ_id_lblDetTypId")).innerHTML = adh_inv_det_typ_id;
                                eve.preventDefault();
                            }, 50);
                        }
                    }

                    function rgAdhoc_OnkeyDown(sender, eve) {

                        //F8 option
                        if (eve.keyCode == 119) {
                            eve.preventDefault();

                            if (document.activeElement.className == "rgFilterBox")
                                document.activeElement.blur();

                            setTimeout(function () {
                                var rgAdhoc = $find("<%= rgAdhoc.ClientID %>");
                                if (rgAdhoc.get_masterTableView().get_dataItems().length > 0) {
                                    if (rgAdhoc.get_batchEditingManager().hasChanges(rgAdhoc.get_masterTableView()) || (rgAdhoc.get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0)) {
                                        alert("Please save or cancel changes.")
                                        return false;
                                    }
                                }
                                if ($find("<%= rgAdhoc.ClientID %>").get_masterTableView().get_filterExpressions().toString() == "") {
                                    alert("Please enter some filter criteria");
                                    return false;
                                }
                                else {
                                    BindrgAdhocDtls();
                                    return false;
                                }
                            }, 50);
                        }
                        if ($find("<%= rtbstatus.ClientID%>").get_value() == "NEW") {

                            //F4 option
                            if (eve.keyCode == '<%= Resources.ShortCutKeys.CopyAllField %>') {
                                eve.preventDefault();
                                var masterTableView = $find("<%= rgAdhoc.ClientID %>").get_masterTableView();
                                if (masterTableView.get_selectedItems().length == 0) {
                                    alert("Please Select/Create a Invoice");
                                    return false;
                                }
                                populateRecFlag = "Y";
                                RecInsert_Click();
                                populateRecFlag = "N";
                            }
                            //F6 option
                            if (eve.keyCode == '<%= Resources.ShortCutKeys.AddNewRecord %>') {
                                RecInsert_Click();
                                eve.preventDefault();
                            }
                        }
                    }

                    function RecInsert_Click() {
                        if (document.getElementById("<%= hfAdhocInvHdrID.ClientID %>").value != "") {
                            var grid = $find("<%= rgAdhoc.ClientID %>");
                            if ($telerik.findElement(grid.get_element(), "lnkInvoiceClrFilter").innerHTML.trim() == "Hide Filter") {
                                alert("Please hide filter");
                                return false;
                            }
                            grid.get_masterTableView().fireCommand("InitInsert", "");
                        }
                        else if (document.getElementById("<%= hfAdhocInvHdrID.ClientID %>").value == "") {
                            alert("Please Select/Create a Invoice");
                        }
                        return false;
                    }

                    function rntbAmount_onkeydown(sender, eve) {
                        if (eve.keyCode == '<%= Resources.ShortCutKeys.CopyField %>') {
                            var masterTableView = $find("<%= rgAdhoc.ClientID %>").get_masterTableView();
                            var amount;

                            if (GetSelectedItem() == false)
                                return false;

                            amount = masterTableView.getCellByColumnUniqueName(selectedItem, "amount").children[0].innerHTML.trim();
                            sender.control.set_value(amount);
                            eve.preventDefault();
                        }
                    }

                    function rtbMemo_onkeydown(sender, eve) {
                        if (eve.keyCode == '<%= Resources.ShortCutKeys.CopyField %>') {
                            var masterTableView = $find("<%= rgAdhoc.ClientID %>").get_masterTableView();
                            var memo;

                            if (GetSelectedItem() == false)
                                return false;

                            memo = masterTableView.getCellByColumnUniqueName(selectedItem, "memo").children[0].innerHTML.trim();
                            if (memo == "&nbsp;")
                                memo = "";
                            sender.control.set_value(memo);
                            eve.preventDefault();
                        }

                    }

                    function diFromDate_onkeydown(sender, eve) {
                        if (eve.keyCode == '<%= Resources.ShortCutKeys.CopyField %>') {
                            var masterTableView = $find("<%= rgAdhoc.ClientID %>").get_masterTableView();
                            var FromDate = "";

                            if (GetSelectedItem() == false)
                                return false;

                            FromDate = masterTableView.getCellByColumnUniqueName(selectedItem, "from_date").children[0].innerText.trim();
                            if (FromDate == null)
                                FromDate = null;
                            sender.control.set_value(FromDate);
                            eve.preventDefault();
                        }

                    }

                    function diToDate_onkeydown(sender, eve) {
                        if (eve.keyCode == '<%= Resources.ShortCutKeys.CopyField %>') {
                            var masterTableView = $find("<%= rgAdhoc.ClientID %>").get_masterTableView();
                            var ToDate = "";
                            if (GetSelectedItem() == false)
                                return false;


                            ToDate = masterTableView.getCellByColumnUniqueName(selectedItem, "to_date").children[0].innerText.trim();
                            if (ToDate == null)
                                ToDate = null;
                            sender.control.set_value(ToDate);
                            eve.preventDefault();
                        }
                        else if (eve.keyCode == '<%= Resources.ShortCutKeys.NextField %>') {
                            setTimeout(function () {
                                RecInsert_Click();
                            }, 40);
                        }
                    }

                    function clearInvoice() {
                        var rgAdhoc = $find("<%= rgAdhoc.ClientID %>");
                        var filterRow = $telerik.$(rgAdhoc.get_element()).find(".rgFilterRow");
                        rgAdhoc.get_masterTableView().get_filterExpressions().clear();
                        $telerik.findElement(filterRow[0], "adh_inv_det_typ_code").value = "";
                        $telerik.findElement(filterRow[0], "description").value = "";
                        $telerik.findElement(filterRow[0], "amount").value = "";
                        $telerik.findElement(filterRow[0], "memo").value = "";
                        $telerik.findElement(filterRow[0], "from_date").value = "";
                        $telerik.findElement(filterRow[0], "to_date").value = "";
                        BindrgAdhocDtls();
                        return false;
                    }

                    function rgAdhoc_OnBatchEditOpening(sender, args) {
                        if (($find("<%= rtbstatus.ClientID%>").get_value() == "CANCELLED") || ($find("<%= rtbstatus.ClientID%>").get_value() == "APPROVED")) {
                            args.set_cancel(true);
                        }
                    }

                    function rgAdhoc_OnBatchEditOpened(sender, args) {
                        if (populateRecFlag == "Y") {
                            var selectedItemToCopy = sender.get_masterTableView().get_selectedItems()[0];
                            var masterTableView = sender.get_masterTableView();

                            if (args.get_columnUniqueName() == "adh_inv_det_typ_code") {
                                var adh_inv_det_typ_code, adh_inv_det_typ_id;
                                var rcbTypeCode = $telerik.findControl(args.get_cell(), "rcbTypeCode");
                                adh_inv_det_typ_code = masterTableView.getCellByColumnUniqueName(selectedItemToCopy, "adh_inv_det_typ_code").children[0].innerHTML.trim();
                                adh_inv_det_typ_id = masterTableView.getCellByColumnUniqueName(selectedItemToCopy, "adh_inv_det_typ_id").children[0].innerHTML.trim();
                                rcbTypeCode.clearSelection();
                                rcbTypeCode.get_items().clear();
                                rcbTypeCode.set_text(adh_inv_det_typ_code);
                                rcbTypeCode.set_value(adh_inv_det_typ_id);
                            }

                            if (args.get_columnUniqueName() == "adh_inv_det_typ_id") {
                                var adh_inv_det_typ_id;
                                adh_inv_det_typ_id = masterTableView.getCellByColumnUniqueName(selectedItemToCopy, "adh_inv_det_typ_id").children[0].innerHTML.trim();
                                $telerik.findControl(args.get_row(), "rcbTypeCode").set_value(adh_inv_det_typ_id);
                                $telerik.findElement(args.get_cell(), "lblDetTypId").innerHTML = adh_inv_det_typ_id;
                            }

                            if (args.get_columnUniqueName() == "description") {
                                var description;
                                if (selectedItemToCopy.get_itemIndexHierarchical() > 0)
                                    description = masterTableView.getCellByColumnUniqueName(selectedItemToCopy, "description").children[0].innerText; //Update
                                else
                                    description = masterTableView.getCellByColumnUniqueName(selectedItemToCopy, "description").children[0].innerText;  //Insert
                                $telerik.findElement(args.get_cell(), "lblEdDesc").innerHTML = description.trim();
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
                                $telerik.findControl(args.get_cell(), "rtbMemo").set_value(memo);
                            }
                            if (args.get_columnUniqueName() == "from_date") {
                                var FromDate;
                                if (selectedItemToCopy.get_itemIndexHierarchical() > 0)
                                    FromDate = masterTableView.getCellByColumnUniqueName(selectedItemToCopy, "from_date").children[0].children[0].innerText.trim();
                                else
                                    FromDate = masterTableView.getCellByColumnUniqueName(selectedItemToCopy, "from_date").children[0].innerText.trim();
                                if (FromDate != "")
                                    $telerik.findControl(args.get_cell(), "rdpFromDate").set_selectedDate(new Date(FromDate));
                                else
                                    $telerik.findControl(args.get_cell(), "rdpFromDate").set_selectedDate(null);
                            }
                            if (args.get_columnUniqueName() == "to_date") {
                                var ToDate;
                                if (selectedItemToCopy.get_itemIndexHierarchical() > 0)
                                    ToDate = masterTableView.getCellByColumnUniqueName(selectedItemToCopy, "to_date").children[0].children[0].innerText.trim();
                                else
                                    ToDate = masterTableView.getCellByColumnUniqueName(selectedItemToCopy, "to_date").children[0].innerText.trim();
                                if (ToDate != "")
                                    $telerik.findControl(args.get_cell(), "rdpToDate").set_selectedDate(new Date(ToDate));
                                else
                                    $telerik.findControl(args.get_cell(), "rdpToDate").set_selectedDate(null);
                            }
                        }
                        rgAdhoc_OnGridCreated($find("<%= rgAdhoc.ClientID%>"), '');
                        return false;
                    }


                    function rgAdhoc_OnBatchEditCellValueChanged(sender, args) {
                        if (args.get_row().id.toString().indexOf("-") == -1) {
                            if (args.get_columnUniqueName() == "adh_inv_det_typ_id" ||
                                args.get_columnUniqueName() == "amount" || args.get_columnUniqueName() == "memo" || args.get_columnUniqueName() == "from_date" || args.get_columnUniqueName() == "to_date") {
                                var dataItem = args.get_row().control;
                                var adh_inv_det_id = dataItem.getDataKeyValue("adh_inv_det_id");
                                var oldadh_inv_det_typ_id = dataItem.getDataKeyValue("adh_inv_det_typ_id");
                                var oldamount = dataItem.getDataKeyValue("amount");
                                var oldmemo = dataItem.getDataKeyValue("memo");
                                var oldfrom_date = dataItem.getDataKeyValue("from_date");
                                var oldto_date = dataItem.getDataKeyValue("to_date");
                                var newadh_inv_det_typ_id, newamount, newmemo, newfrom_date, newto_date;

                                if (args.get_columnUniqueName() == "adh_inv_det_typ_id") {
                                    newadh_inv_det_typ_id = args.get_editorValue();
                                    newamount = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "amount"));
                                    newmemo = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "memo"));
                                    newfrom_date = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "from_date"));
                                    newto_date = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "to_date"));
                                }

                                if (args.get_columnUniqueName() == "amount") {
                                    newamount = args.get_editorValue();
                                    newadh_inv_det_typ_id = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "adh_inv_det_typ_id"));
                                    newmemo = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "memo"));
                                    newfrom_date = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "from_date"));
                                    newto_date = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "to_date"));
                                }
                                if (args.get_columnUniqueName() == "memo") {
                                    newmemo = args.get_editorValue();
                                    newadh_inv_det_typ_id = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "adh_inv_det_typ_id"));
                                    newamount = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "amount"));
                                    newfrom_date = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "from_date"));
                                    newto_date = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "to_date"));
                                }
                                if (args.get_columnUniqueName() == "from_date") {
                                    newfrom_date = args.get_editorValue();
                                    newadh_inv_det_typ_id = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "adh_inv_det_typ_id"));
                                    newamount = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "amount"));
                                    newmemo = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "memo"));
                                    newto_date = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "to_date"));
                                }
                                if (args.get_columnUniqueName() == "to_date") {
                                    newto_date = args.get_editorValue();
                                    newadh_inv_det_typ_id = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "adh_inv_det_typ_id"));
                                    newamount = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "amount"));
                                    newmemo = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "memo"));
                                    newfrom_date = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "from_date"));
                                }
                                var rlbAdhocInv = $find("<%= rlbAdhocInv.ClientID%>");
                                var matchItem = rlbAdhocInv.findItemByValue(adh_inv_det_id);
                                if (matchItem == null) {
                                    var item = new Telerik.Web.UI.RadListBoxItem();
                                    item.set_text(newadh_inv_det_typ_id + "|" + newamount + "|" + newmemo + "|" + newfrom_date + "|" + newto_date);
                                    item.set_value(adh_inv_det_id);
                                    rlbAdhocInv.trackChanges();
                                    rlbAdhocInv.get_items().add(item);
                                    rlbAdhocInv.commitChanges();
                                }
                                else {
                                    if (newadh_inv_det_typ_id != oldadh_inv_det_typ_id || newamount != oldamount || newmemo != oldmemo || newfrom_date != oldfrom_date || newto_date != oldto_date) {

                                        matchItem.set_text(newadh_inv_det_typ_id + "|" + newamount + "|" + newmemo + "|" + newfrom_date + "|" + newto_date)
                                    }

                                    else {
                                        rlbAdhocInv.trackChanges();
                                        rlbAdhocInv.get_items().remove(matchItem);
                                        rlbAdhocInv.commitChanges();
                                    }
                                }
                            }
                        }
                    }

                    function ibGenInvoice_OnClientClick(sender) {
                        if ($find("<%= rgAdhoc.ClientID%>").get_masterTableView().get_dataItems().length != 0) {
                            if (($find("<%= rgAdhoc.ClientID%>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) || ($find("<%= rgAdhoc.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgAdhoc.ClientID %>").get_masterTableView())) == true) {
                                alert("Please save or cancel changes.");
                                return false;
                            }
                            if ($find("<%= rgAdhoc.ClientID %>").get_batchEditingManager().get_currentlyEditedRow() != null) {
                                alert("Please save or cancel changes.");
                                return false;
                            }
                        }                        
                        ucSearchGenInvoice();
                        return false;
                    }

                    function rbSave_OnClientClicking(sender, args) {
                        ValidatorEnable(document.getElementById("<%= rfvComName.ClientID %>"), true);
                        ValidatorEnable(document.getElementById("<%= rfvAdhoc.ClientID %>"), true);
                        ValidatorEnable(document.getElementById("<%= rfvInvDate.ClientID %>"), true);
                        if ($find("<%=rgAdhoc.ClientID %>").get_masterTableView().get_dataItems().length != 0) {
                            if ($find("<%=rgAdhoc.ClientID %>").get_batchEditingManager().hasChanges($find("<%=rgAdhoc.ClientID %>").get_masterTableView()) == true || ($find("<%=rgAdhoc.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0)) {
                                alert("Please save or cancel the changes");
                                return false;
                            }
                            if ($find("<%= rgAdhoc.ClientID %>").get_batchEditingManager().get_currentlyEditedRow() != null) {
                                args.set_cancel(true);
                                return false;
                            }
                        }                      
                        if (!Page_ClientValidate("vgAdhoc")) {
                                args.set_cancel(true);
                                return false
                        }
                        else {
                            var adh_inv_hdr_id = document.getElementById("<%= hfAdhocInvHdrID.ClientID%>").value;
                            var adh_inv_comp_id = $find("<%= rcbCompanyInvoice.ClientID%>").get_value();
                            var grp_id = $find("<%=ucAdhocGrpForGrid.ClientID%>_rcbGroup").get_value();
                            var attention_to = $find("<%= rtbAttention.ClientID%>").get_value();
                            var status = $find("<%= rtbstatus.ClientID%>").get_value();
                            var inv_date = $find("<%= rdpInvoiceDate.ClientID %>").get_selectedDate();
                            var mode = "";
                            if ($find("<%= rtbInvoice.ClientID%>").get_value() == "") {
                                mode = "INSERT";
                            }
                            else {
                                mode = "UPDATE";
                            }
                            if (inv_date != null) {
                               inv_date = inv_date.format("dd-MMM-yyyy");
                            }
                            var mailing_address = $find("<%= rtbAddr1.ClientID%>").get_value();
                            $find("<%=ralpAdhocGenInvoice.ClientID %>").show("<%=tblAdhocGenInvoice.ClientID %>");
                            PageMethods.SaveInvoiceHdrRecords(mode, adh_inv_hdr_id, adh_inv_comp_id, grp_id, attention_to, status, inv_date, mailing_address,
                                SaveInvoiceHdrRecordsSuccess, SaveInvoiceHdrRecordsFailure);
                        }
                    }


                    function SaveInvoiceHdrRecordsSuccess(result) {
                        if (result.split("|")[0] == 'SUCCESS') {
                            if (result.split("|")[2] == 'INSERT') {
                                document.getElementById("<%= ibAddInvoice.ClientID %>").style.display = "";
                                document.getElementById("<%= ImgAttachment.ClientID %>").style.display = "";
                                $find("<%= ralpAdhocGenInvoice.ClientID %>").hide("<%=tblAdhocGenInvoice.ClientID %>");
                                document.getElementById("<%= hfAdhocInvHdrID.ClientID%>").value = result.split("|")[1];
                                $find("<%= rtbInvoice.ClientID%>").set_value(result.split("|")[1]);
                                $find("<%= rtbstatus.ClientID%>").set_value("NEW");
                                Page_ClientValidate("vgAdhoc");
                                document.getElementById("<%= rbDelete.ClientID %>").style.display = '';                                
                                $find("<%= ucAdhocGrpForGrid.ClientID%>_rcbGroup").disable();
                                $find("<%= rcbCompanyInvoice.ClientID%>").disable();
                            }
                            else if (result.split("|")[2] == 'DELETE') {
                                document.getElementById("<%= ibAddInvoice.ClientID %>").style.display = "none";
                                document.getElementById("<%= ImgAttachment.ClientID %>").style.display = "none";
                                $find("<%= rcbCompanyInvoice.ClientID%>").clearSelection();
                                $find("<%= rcbCompanyInvoice.ClientID%>").clearItems();
                                $find("<%= ucAdhocGrpForGrid.ClientID%>_rcbGroup").clearSelection();
                                $find("<%= ucAdhocGrpForGrid.ClientID%>_rcbGroup").clearItems();
                                $find("<%= ucAdhocGrpForGrid.ClientID%>_rcbGroup").enable();
                                $find("<%= rcbCompanyInvoice.ClientID%>").enable();
                                $find("<%= rtbGrpName.ClientID%>").set_value("");
                                $find("<%= rtbGrpName.ClientID %>").enable();
                                $find("<%= rtbInvoice.ClientID%>").set_value("");
                                $find("<%= rtbInvoice.ClientID %>").enable();
                                $find("<%= rtbstatus.ClientID %>").enable();
                                $find("<%= rtbstatus.ClientID%>").set_value("NEW");
                                $find("<%= rtbAccountManager.ClientID%>").set_value("");
                                $find("<%= rtbAccountManager.ClientID%>").enable();
                                $find("<%= rtbAddr1.ClientID %>").enable();
                                $find("<%= rtbAddr1.ClientID%>").set_value("");
                                $find("<%= rtbAttention.ClientID %>").enable();
                                $find("<%= rtbAttention.ClientID%>").set_value("");
                                wsBackStage.GetServerCurrentDate(function GetServerCurrentDateSuccess(retDate) {
                                    $find("<%= rdpInvoiceDate.ClientID %>").set_selectedDate(retDate);
                                }, function GetServerCurrentDateFailure(retVal) {
                                    alert(retVal.get_message());
                                });
                                $find("<%= rdpInvoiceDate.ClientID %>").set_enabled(true);
                                document.getElementById("<%= rbSave.ClientID %>").style.display = '';
                                document.getElementById("<%= rbApproveInvoice.ClientID %>").style.display = '';
                                document.getElementById("<%= rbCancelInvoice.ClientID %>").style.display = '';
                                document.getElementById("<%= rbCancel.ClientID %>").style.display = '';
                                document.getElementById("<%= rbDelete.ClientID %>").style.display = 'none';
                                $telerik.findElement(document, "ibCancelChanges").style.display = '';
                                $telerik.findElement(document, "ibAddNewInvoice").style.display = '';
                                $telerik.findElement(document, "lnkAddNewInvoice").style.display = '';
                                $telerik.findElement(document, "ibSaveChanges").style.display = '';
                                $telerik.findElement(document, "lnkSaveChanges").style.display = '';
                                $telerik.findElement(document, "lnkCancelChanges").style.display = '';
                                $telerik.findElement(document, "imgHotKeys").style.display = '';
                                $telerik.findElement(document, "lblTotalAmt").innerHTML = "0.00";                                
                            }
                        }
                        else {
                            $find("<%=ralpAdhocGenInvoice.ClientID %>").hide("<%=tblAdhocGenInvoice.ClientID %>");
                            alert(result);
                            return false;
                        }
                        $find("<%=ralpAdhocGenInvoice.ClientID %>").hide("<%=tblAdhocGenInvoice.ClientID %>");
                        return false;
                    }

                    function SaveInvoiceHdrRecordsFailure(result) {
                        alert(result.get_message());
                        return false;
                    }


                    function rbDelete_OnClientClicking(sender, args) {
                        if ($find("<%=rgAdhoc.ClientID %>").get_masterTableView().get_dataItems().length != 0) {
                            if ($find("<%=rgAdhoc.ClientID %>").get_batchEditingManager().hasChanges($find("<%=rgAdhoc.ClientID %>").get_masterTableView()) == true || ($find("<%=rgAdhoc.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0)) {
                                alert("Please save or cancel the changes");
                                return false;
                            }
                            if ($find("<%= rgAdhoc.ClientID %>").get_batchEditingManager().get_currentlyEditedRow() != null) {
                                args.set_cancel(true);
                                return false;
                            }
                        }                        
                        var AdhInvHdrId = document.getElementById("<%=hfAdhocInvHdrID.ClientID%>").value;
                        var delConfirmInv = confirm("Are you sure you want to delete the Invoice # - " + AdhInvHdrId + "?");
                        if (AdhInvHdrId != "" && delConfirmInv) {
                            $find("<%=ralpAdhocGenInvoice.ClientID %>").show("<%=tblAdhocGenInvoice.ClientID %>");
                            PageMethods.SaveInvoiceHdrRecords("DELETE", AdhInvHdrId, "", "", "", "", "", "", SaveInvoiceHdrRecordsSuccess, SaveInvoiceHdrRecordsFailure);
                        }
                        return false;
                    }

                    function rbCancel_OnClientClicking(sender, args) {                      
                        ValidatorEnable(document.getElementById("<%= rfvComName.ClientID %>"), false);
                        ValidatorEnable(document.getElementById("<%= rfvAdhoc.ClientID %>"), false);
                        ValidatorEnable(document.getElementById("<%= rfvInvDate.ClientID %>"), false);
                        if ($find("<%=rgAdhoc.ClientID %>").get_masterTableView().get_dataItems().length != 0) {
                            if ($find("<%=rgAdhoc.ClientID %>").get_batchEditingManager().hasChanges($find("<%=rgAdhoc.ClientID %>").get_masterTableView()) == true || ($find("<%=rgAdhoc.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0)) {
                                alert("Please save or cancel the changes");
                                return false;
                            }
                            if ($find("<%= rgAdhoc.ClientID %>").get_batchEditingManager().get_currentlyEditedRow() != null) {
                                args.set_cancel(true);
                                return false;
                            }
                        }                       
                        if (document.getElementById("<%= hfAdhocInvHdrID.ClientID %>").value == "") {
                                $find("<%= rcbCompanyInvoice.ClientID%>").clearSelection();
                                $find("<%= rcbCompanyInvoice.ClientID%>").clearItems();
                                $find("<%=ucAdhocGrpForGrid.ClientID%>_rcbGroup").clearSelection();
                                $find("<%=ucAdhocGrpForGrid.ClientID%>_rcbGroup").clearItems();
                                $find("<%=rtbGrpName.ClientID%>").set_value("");
                                $find("<%=rtbInvoice.ClientID%>").set_value("");
                                $find("<%=rdpInvoiceDate.ClientID%>").set_selectedDate(null);
                                $find("<%=rtbstatus.ClientID%>").set_value("NEW");
                                $find("<%=rtbAccountManager.ClientID%>").set_value("");
                                wsBackStage.GetServerCurrentDate(function GetServerCurrentDateSuccess(retDate) {
                                    $find("<%= rdpInvoiceDate.ClientID %>").set_selectedDate(retDate);
                                }, function GetServerCurrentDateFailure(retVal) {
                                    alert(retVal.get_message());
                                });
                                $find("<%=rtbAddr1.ClientID%>").set_value("");
                                $find("<%=rtbAttention.ClientID%>").set_value("");
                                document.getElementById("<%= rbDelete.ClientID%>").style.display = "none";
                        }
                        else if (document.getElementById("<%= hfAdhocInvHdrID.ClientID %>").value != 0) {
                                PageMethods.BindAdhocHdrs(document.getElementById("<%= hfAdhocInvHdrID.ClientID%>").value, BindAdhocHdrsSuccess, ManageInvoiceDtlsFailure);
                                return false;
                        }
                        
                    }

                    function AdhocInvoiceViewReturn(invoiceNumber, companyName, grpName, invoiceDate, status, grpID, grpnum, CompID, attentionTo, mailingAddress, accountManager, cancelReason, AppAmtCnt) {
                        mode = "UPDATE";
                        document.getElementById("<%= ibAddInvoice.ClientID%>").style.display = "";
                        document.getElementById("<%= ImgAttachment.ClientID %>").style.display = "";
                        document.getElementById("<%= hfAdhocInvHdrID.ClientID %>").value = invoiceNumber;
                        document.getElementById("<%= hfAppAmtCnt.ClientID %>").value = AppAmtCnt;
                        if (document.getElementById("<%= hfAppAmtCnt.ClientID %>").value > 0) {
                            document.getElementById("<%= rbCancelInvoice.ClientID %>").style.display = 'none';
                        }
                        else {
                            document.getElementById("<%= rbCancelInvoice.ClientID %>").style.display = '';
                        }
                        $find("<%= rtbGrpName.ClientID %>").set_value(grpName);
                        $find("<%=ucAdhocGrpForGrid.ClientID%>_rcbGroup").set_text(grpnum);
                        $find("<%= rtbInvoice.ClientID %>").set_value(invoiceNumber);
                        $find("<%= rtbstatus.ClientID %>").set_value(status);
                        if (status == "CANCELLED") {
                            $find("<%= rtbCancelReasonHdr.ClientID %>").set_value(cancelReason);
                            document.getElementById("<%= tdLblCancelReason.ClientID%>").style.display = "";
                            document.getElementById("<%= tdRtbCancelReasonHdr.ClientID%>").style.display = "";
                        }
                        else {
                            $find("<%= rtbCancelReasonHdr.ClientID %>").set_value(cancelReason);
                            document.getElementById("<%= tdLblCancelReason.ClientID%>").style.display = "none";
                            document.getElementById("<%= tdRtbCancelReasonHdr.ClientID%>").style.display = "none";
                        }
                        $find("<%=ucAdhocGrpForGrid.ClientID%>_rcbGroup").set_value(grpID);
                        $find("<%= rcbCompanyInvoice.ClientID %>").set_text(companyName);
                        $find("<%= rcbCompanyInvoice.ClientID%>").set_value(CompID);
                        $find("<%= rdpInvoiceDate.ClientID%>").set_selectedDate(new Date(invoiceDate));
                        $find("<%= rtbAddr1.ClientID%>").set_value(mailingAddress);
                        $find("<%= rtbAttention.ClientID%>").set_value(attentionTo);
                        $find("<%= rtbAccountManager.ClientID%>").set_value(accountManager);
                        BindrgAdhocDtls();
                        Page_ClientValidate("vgAdhoc");
                    }

                    // RestrictEnterKey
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

                    function ibInvoice_OnClientClick(sender) {
                        if ($find("<%= rgAdhoc.ClientID%>").get_masterTableView().get_dataItems().length != 0) {
                            if (($find("<%= rgAdhoc.ClientID%>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) || ($find("<%= rgAdhoc.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgAdhoc.ClientID %>").get_masterTableView())) == true) {
                                alert("Please save or cancel changes.");
                                return false;
                            }
                            if ($find("<%= rgAdhoc.ClientID %>").get_batchEditingManager().get_currentlyEditedRow() != null) {
                                alert("Please save or cancel changes.");
                                return false;
                            }
                        }                        
                        ValidatorEnable(document.getElementById("<%= rfvComName.ClientID %>"), false);
                        ValidatorEnable(document.getElementById("<%= rfvAdhoc.ClientID %>"), false);
                        ValidatorEnable(document.getElementById("<%= rfvInvDate.ClientID %>"), false);
                        BindrgAdhocDtlsEmpGrid();
                        document.getElementById("<%= ibAddInvoice.ClientID%>").style.display = "none";
                        document.getElementById("<%= ImgAttachment.ClientID %>").style.display = "none";
                        document.getElementById("<%= rbApproveInvoice.ClientID %>").style.display = '';
                        document.getElementById("<%= rbCancelInvoice.ClientID %>").style.display = '';
                        document.getElementById("<%= rbSave.ClientID %>").style.display = '';
                        document.getElementById("<%= rbCancel.ClientID %>").style.display = '';
                        document.getElementById("<%= rbDelete.ClientID %>").style.display = '';
                        $telerik.findElement(document, "ibAddNewInvoice").style.display = '';
                        $telerik.findElement(document, "lnkAddNewInvoice").style.display = '';
                        $telerik.findElement(document, "ibSaveChanges").style.display = '';
                        $telerik.findElement(document, "ibCancelChanges").style.display = '';
                        $telerik.findElement(document, "lnkSaveChanges").style.display = '';
                        $telerik.findElement(document, "lnkCancelChanges").style.display = '';
                        $telerik.findElement(document, "imgHotKeys").style.display = '';
                        $find("<%= rcbCompanyInvoice.ClientID%>").clearSelection();
                        $find("<%= rcbCompanyInvoice.ClientID%>").clearItems();
                        $find("<%=ucAdhocGrpForGrid.ClientID%>_rcbGroup").clearSelection();
                        $find("<%=ucAdhocGrpForGrid.ClientID%>_rcbGroup").clearItems();
                        $find("<%= rtbGrpName.ClientID%>").set_value("");
                        $find("<%= rtbInvoice.ClientID%>").set_value("");
                        $find("<%= rdpInvoiceDate.ClientID%>").clear();
                        $find("<%= rtbstatus.ClientID%>").set_value("");
                        $find("<%= rtbAddr1.ClientID%>").set_value("");
                        $find("<%= rtbAttention.ClientID%>").set_value("");
                        $find("<%= rtbstatus.ClientID%>").set_value("NEW");
                        $find("<%= rtbAccountManager.ClientID%>").set_value("");
                        $find("<%= rtbCancelReasonHdr.ClientID%>").set_value("");
                        document.getElementById("<%= tdLblCancelReason.ClientID%>").style.display = "none";
                        document.getElementById("<%= tdRtbCancelReasonHdr.ClientID%>").style.display = "none";
                        $telerik.findElement(document, "lblTotalAmt").innerHTML = "0.00";
                        $find("<%= rtbInvoice.ClientID %>").enable();
                        $find("<%= rtbGrpName.ClientID %>").enable();
                        $find("<%= rtbstatus.ClientID %>").enable();
                        $find("<%= rtbAddr1.ClientID %>").enable();
                        $find("<%= rtbAttention.ClientID %>").enable();
                        $find("<%= rtbAccountManager.ClientID %>").enable();
                        $find("<%= rdpInvoiceDate.ClientID %>").set_enabled(true);
                        $find("<%= ucAdhocGrpForGrid.ClientID%>_rcbGroup").enable();
                        $find("<%= rcbCompanyInvoice.ClientID%>").enable();
                        var table = $find("<%=rgAdhoc.ClientID%>").get_masterTableView();
                        table.showColumn(table.getColumnByUniqueName("DeleteCommandColumn").get_element().cellIndex);
                        wsBackStage.GetServerCurrentDate(function GetServerCurrentDateSuccess(retDate) {
                            $find("<%= rdpInvoiceDate.ClientID %>").set_selectedDate(retDate);
                        }, function GetServerCurrentDateFailure(retVal) {
                            alert(retVal.get_message());
                        });
                        mode = "INSERT";
                        document.getElementById("<%= hfAdhocInvHdrID.ClientID%>").value = "";
                        document.getElementById("<%= tdSaveCancel.ClientID%>").style.display = "";
                        document.getElementById("<%= rbDelete.ClientID%>").style.display = "none";                        
                        return false;
                    }

                    //rcbAdhocGrp Functions
                    function rcbAdhocGrp_SelectedIndexChanged(sender, args) {
                        if (sender.get_value() != "") {
                            $find("<%= rtbGrpName.ClientID %>").set_value(sender.get_selectedItem().get_attributes().getAttribute("name"));
                            PageMethods.GetAccountManager(sender.get_value(), GetAccountManagerSuccess, GetAccountManagerFailure);
                        }
                    }
                    function GetAccountManagerSuccess(result) {
                        $find("<%= rtbAccountManager.ClientID%>").set_value(result);
                        return false;
                    }
                    function GetAccountManagerFailure(result) {
                        alert(result.get_message());
                    }

                    function rcbAdhocGrp_OnDropDownClosed(sender, args) {                        
                        if (sender.get_value() == "") {
                            sender.clearSelection();
                            sender.clearItems();
                            $find("<%= rtbGrpName.ClientID %>").set_value("");
                            $find("<%= rtbAccountManager.ClientID%>").set_value("");
                            BindrgAdhocDtlsEmpGrid();
                        }
                    }

                    //rcbAdhocCompany Functions

                    function rcbCompanyInvoice_OnClientItemsRequesting(sender, args) {

                        args.get_context()["matchStr"] = sender.get_text();
                    }

                    function rcbCompanyInvoice_OnClientKeyPressing(sender, args) {
                        if (sender.get_highlightedItem() != null) {
                            if ((args.get_domEvent().keyCode == "9") || (args.get_domEvent().keyCode == "10") || (args.get_domEvent().keyCode == "13")) {
                                sender.set_text(sender.get_highlightedItem().get_text());
                            }
                        }
                    }


                    function rcbCompanyInvoice_OnClientSelectedIndexChanged(sender, args) {
                        if (sender.get_value() != "") {
                            Page_ClientValidate("vgAdhoc");

                        }
                    }

                    function rcbCompanyInvoice_OnClientDropDownClosed(sender, args) {
                        if (sender.get_value() == "") {
                            $find("<%=ucAdhocGrpForGrid.ClientID%>_rcbGroup").clearSelection();
                            $find("<%=ucAdhocGrpForGrid.ClientID%>_rcbGroup").clearItems();
                            $find("<%= rtbGrpName.ClientID%>").set_value("");
                            $find("<%= rtbAttention.ClientID%>").set_value("");
                            $find("<%= rtbAddr1.ClientID%>").set_value("");
                            $find("<%= rtbAccountManager.ClientID%>").set_value("");
                        }
                    }

                    function rcbCompanyInvoice_OnClientItemsRequested(sender, args) {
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

                    function rgAdhoc_OnGridCreated(sender, args) {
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
                        if ($find("<%= rgAdhoc.ClientID %>") != null) {
                            var rgAdhoc = $find("<%= rgAdhoc.ClientID %>");
                            var scrollArea = rgAdhoc.GridDataDiv;
                            var provdecidedHt = browserWinHeight - 240;
                            if (scrollArea != null) {
                                var dataHeight = rgAdhoc.get_masterTableView().get_element().clientHeight;
                                if (provdecidedHt > dataHeight) {
                                    scrollArea.style.height = dataHeight + 17 + "px";
                                    rgAdhoc.GridHeaderDiv.style.marginRight = "0px";
                                    rgAdhoc.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                                }
                                else {
                                    scrollArea.style.height = provdecidedHt + "px";
                                    rgAdhoc.GridHeaderDiv.style.marginRight = "17px";
                                    rgAdhoc.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                                }
                            }
                        }
                    }


                    function rgAdhoc_OnCommand(sender, args) {
                        args.set_cancel(true);
                        var rgAdhoc = $find("<%=rgAdhoc.ClientID %>");
                        var masterTableView = $find("<%= rgAdhoc.ClientID %>").get_masterTableView();
                        if (args.get_commandName() == "Sort" || args.get_commandName() == "Page" || args.get_commandName() == "PageSize") {
                            if (($find("<%= rgAdhoc.ClientID %>").get_masterTableView().get_dataItems().length != 0)) {
                                if (($find("<%= rgAdhoc.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) || ($find("<%= rgAdhoc.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgAdhoc.ClientID %>").get_masterTableView()) == true)) {
                                    alert("Please save or cancel the changes");
                                    return false;
                                }
                            }
                            BindrgAdhocDtls();
                        }
                    }


                    function rgAdhoc_OnRowDataBound(sender, args) {
                        var lblTotalAmt = $telerik.findElement(document, "lblTotalAmt");
                        if (lblTotalAmt != null) {
                            lblTotalAmt.innerHTML = args.get_dataItem()["total"];
                        }

                        if (args.get_item().findElement("DeleteCommandColumn") != null) {
                            document.getElementById(args.get_item().findElement("DeleteCommandColumn").id).setAttribute("adh_inv_det_id", args.get_dataItem()["adh_inv_det_id"]);
                            document.getElementById(args.get_item().findElement("DeleteCommandColumn").id).setAttribute("onclick", "javascript:return DeleteAdhocDtls(this);");
                        }
                    }

                    function DeleteAdhocDtls(sender) {
                        if ($find("<%= rgAdhoc.ClientID%>").get_masterTableView().get_dataItems().length != 0) {
                            if (($find("<%= rgAdhoc.ClientID%>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) || $find("<%= rgAdhoc.ClientID%>").get_batchEditingManager().hasChanges($find("<%= rgAdhoc.ClientID%>").get_masterTableView()) == true) {
                                alert("Please save or cancel the changes");
                                return false;
                            }
                        }
                        var adh_inv_det_id = sender.getAttribute("adh_inv_det_id");
                        var rgAdhoc = $find("<%= rgAdhoc.ClientID%>");
                        if (confirm("Are you sure you want to delete this invoice detail?")) {
                            if (rgAdhoc.get_batchEditingManager().hasChanges(rgAdhoc.get_masterTableView()) == false) {
                                AdhocInvXml = "";
                                AdhocInv_XMLForm(adh_inv_det_id, "", "", "", "", "", "", "DELETE");
                                $find("<%= ralpAdhocGenInvoice.ClientID%>").show("<%= tblAdhocGenInvoice.ClientID%>");
                                PageMethods.ManageInvoiceDtls("", "<appr>" + AdhocInvXml + "</appr>", ApproveInvSuccess, ManageInvoiceDtlsFailure);
                            }
                        }
                        return false;
                    }

                    function BindrgAdhocDtls() {                        
                        if ($find("<%= rtbstatus.ClientID%>").get_value() == "NEW") {
                            BindAdhocDtls();
                        }
                        else {
                            var table = $find("<%=rgAdhoc.ClientID%>").get_masterTableView();
                            var DeleteColumn = table.getColumnByUniqueName("DeleteCommandColumn");
                            $find("<%= rtbInvoice.ClientID %>").disable();
                            $find("<%= rtbGrpName.ClientID %>").disable();
                            $find("<%= rtbstatus.ClientID %>").disable();
                            $find("<%= rtbAddr1.ClientID %>").disable();
                            $find("<%= rtbAttention.ClientID %>").disable();
                            $find("<%= rtbAccountManager.ClientID %>").disable();
                            $find("<%= rtbCancelReasonHdr.ClientID%>").disable();
                            $find("<%= rdpInvoiceDate.ClientID %>").set_enabled(false);
                            $find("<%= ucAdhocGrpForGrid.ClientID%>_rcbGroup").disable();
                            $find("<%= rcbCompanyInvoice.ClientID%>").disable();
                            table.hideColumn(DeleteColumn.get_element().cellIndex);
                            document.getElementById("<%= rbApproveInvoice.ClientID %>").style.display = 'none';
                            document.getElementById("<%= rbCancelInvoice.ClientID%>").style.display = 'none';
                            if ($find("<%= rtbstatus.ClientID%>").get_value() == "CANCELLED") {
                                document.getElementById("<%= rbCancelInvoice.ClientID %>").style.display = 'none'
                            }
                            document.getElementById("<%= rbSave.ClientID %>").style.display = 'none';
                            document.getElementById("<%= rbCancel.ClientID %>").style.display = 'none';
                            document.getElementById("<%= rbDelete.ClientID %>").style.display = 'none';
                            $telerik.findElement(document, "ibCancelChanges").style.display = 'none';
                            $telerik.findElement(document, "ibAddNewInvoice").style.display = 'none';
                            $telerik.findElement(document, "lnkAddNewInvoice").style.display = 'none';
                            $telerik.findElement(document, "ibSaveChanges").style.display = 'none';
                            $telerik.findElement(document, "lnkSaveChanges").style.display = 'none';
                            $telerik.findElement(document, "lnkCancelChanges").style.display = 'none';
                            $telerik.findElement(document, "imgHotKeys").style.display = 'none';                            
                        }
                        if (document.getElementById("<%= hfAdhocInvHdrID.ClientID%>").value != "") {
                            $find("<%=ralpAdhocGenInvoice.ClientID %>").show("<%=tblAdhocGenInvoice.ClientID %>");
                            PageMethods.GetAdhocInvoiceDtls(document.getElementById("<%=hfAdhocInvHdrID.ClientID %>").value,
                                $find("<%=rgAdhoc.ClientID%>").get_masterTableView().get_currentPageIndex(),
                                $find("<%=rgAdhoc.ClientID%>").get_masterTableView().get_pageSize(),
                                $find("<%=rgAdhoc.ClientID%>").get_masterTableView().get_sortExpressions().toString(),
                                $find("<%=rgAdhoc.ClientID%>").get_masterTableView().get_filterExpressions().toList(),
                                GetAdhocInvoiceDtlsSuccess, GetAdhocInvoiceDtlsFailure);
                        }
                        else {
                            BindrgAdhocDtlsEmpGrid();
                        }
                        return false;
                    }

                    function GetAdhocInvoiceDtlsSuccess(AdhocDtlsList) {
                        var rgAdhoc = $find("<%= rgAdhoc.ClientID%>").get_masterTableView();
                        ClearBatchEditingChanges($find("<%= rgAdhoc.ClientID%>"));
                        DeleteNegativeIndexItem($find("<%= rgAdhoc.ClientID%>"));
                        if (AdhocDtlsList.length > 0) {
                            if (AdhocDtlsList[0].ErrMsg == "SUCCESS") {
                                rgAdhoc.set_virtualItemCount(AdhocDtlsList[0].row_count);
                                rgAdhoc.set_dataSource(AdhocDtlsList);
                                rgAdhoc.clearSelectedItems();
                                rgAdhoc.dataBind();
                                rgAdhoc_OnGridCreated($find("<%= rgAdhoc.ClientID%>"), '');
                                if (rgAdhoc.get_selectedItems().length == 0) {
                                    rgAdhoc.selectItem(rgAdhoc.get_dataItems()[0].get_element());
                                }
                            }
                            else {
                                alert(AdhocDtlsList[0].ErrMsg);
                            }
                        }
                        else {
                            BindrgAdhocDtlsEmpGrid();
                        }
                        $find("<%=ralpAdhocGenInvoice.ClientID %>").hide("<%= tblAdhocGenInvoice.ClientID %>");
                    }

                    function GetAdhocInvoiceDtlsFailure(result) {
                        alert(result.get_message());
                        $find("<%=ralpAdhocGenInvoice.ClientID %>").hide("<%= tblAdhocGenInvoice.ClientID %>");
                    }

                    function BindrgAdhocDtlsEmpGrid() {
                        var rgAdhoc = $find("<%= rgAdhoc.ClientID %>").get_masterTableView();
                        DeleteNegativeIndexItem($find("<%= rgAdhoc.ClientID%>"));
                        rgAdhoc.clearSelectedItems();
                        rgAdhoc.set_virtualItemCount(0);
                        rgAdhoc.set_dataSource(new Array());
                        rgAdhoc.dataBind();
                        rgAdhoc_OnGridCreated($find("<%= rgAdhoc.ClientID %>"), '');
                        $telerik.findElement(document, "lblTotalAmt").innerHTML = "0.00";
                        return false;
                    }

                    function AddAdhocInvoiceDtls_OnClientClick(sender, args) {
                        if (document.getElementById("<%= hfAdhocInvHdrID.ClientID %>").value == "") {
                            alert("Please add or select the Invoice");
                            return false;
                        }
                        var rgAdhoc = $find("<%= rgAdhoc.ClientID %>");
                        var lnkInvoiceShowFilter = $telerik.findElement($find("<%= rgAdhoc.ClientID %>").get_element(), "lnkInvoiceShowFilter");
                        if (lnkInvoiceShowFilter.innerHTML == "Hide Filter") {
                            alert("Please Hide Filter");
                            return false;
                        }
                        else if ($find("<%= rgAdhoc.ClientID %>").get_masterTableView().get_dataItems().length > 0 || $find("<%= rgAdhoc.ClientID %>").get_masterTableView().get_dataItems().length == 0) {
                            rgAdhoc.clearSelectedItems();
                            $find("<%= rgAdhoc.ClientID%>").get_batchEditingManager().addNewRecord($find("<%= rgAdhoc.ClientID%>").get_masterTableView());

                            rgAdhoc_OnGridCreated($find("<%= rgAdhoc.ClientID%>"), '');
                        }
                        return false;

                    }

                    function ibSaveChanges_OnClientClick(sender, args) {
                        if ($find("<%= rgAdhoc.ClientID %>").get_batchEditingManager().get_currentlyEditedRow() != null) {
                            return false;
                        }
                        var rgAdhoc = $find("<%= rgAdhoc.ClientID %>");
                        var masterTableView = $find("<%= rgAdhoc.ClientID %>").get_masterTableView();
                        var GridHasChanges = rgAdhoc.get_batchEditingManager().hasChanges(masterTableView);
                        if (GridHasChanges == true) {
                            result = FormAdhocInvXml();
                            PageMethods.ManageInvoiceDtls("", "<appr>" + AdhocInvXml + "</appr>", ApproveInvSuccess, ManageInvoiceDtlsFailure);
                            $find("<%= ralpAdhocGenInvoice.ClientID%>").show("<%= tblAdhocGenInvoice.ClientID%>");
                        }
                        else {
                            alert("No changes to save");
                        }
                        return false;
                    }

                    function DeleteNegativeIndexItem(sender) {
                        var masterTableView = $find("<%= rgAdhoc.ClientID %>").get_masterTableView();
                        var itemCount = $find("<%= rgAdhoc.ClientID %>").get_masterTableView().get_dataItems().length;
                        if (itemCount > 0) {
                            for (var itemIndex = 0; itemIndex < itemCount; itemIndex++) {
                                if ($find("<%= rgAdhoc.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) {
                                    $find("<%= rgAdhoc.ClientID %>").get_batchEditingManager().deleteRecord($find("<%= rgAdhoc.ClientID %>").get_masterTableView(), $find("<%= rgAdhoc.ClientID %>").get_masterTableView().get_dataItems()[0].get_element());
                                }
                                else
                                    break;
                            }
                        }
                    }

                    function ClearBatchEditingChanges(sender) {
                        $find("<%=rlbAdhocInv.ClientID %>").get_items().clear();
                        sender.get_batchEditingManager()._changes = {};
                        $('#' + sender.get_id() + ' td.rgBatchChanged').removeClass('rgBatchChanged');
                        sender.repaint();
                        return false;
                    }



                    function ManageInvoiceDtlsFailure(result) {
                        alert(result.get_message());
                        ApproveInvFlag = "N";
                    }

                    function FormAdhocInvXml() {
                        AdhocInvXml = "";
                        //Updating
                        var rlbAdhocInv = $find("<%= rlbAdhocInv.ClientID %>");
                        var listBoxItemCount = rlbAdhocInv.get_items().get_count();
                        for (listItemIndex = 0; listItemIndex < listBoxItemCount; listItemIndex++) {
                            var item = rlbAdhocInv.getItem(listItemIndex);
                            mode = "UPDATE";
                            var adh_inv_hdr_id = document.getElementById("<%= hfAdhocInvHdrID.ClientID %>").value;
                            AdhocInv_XMLForm(item.get_value(), adh_inv_hdr_id, item.get_text().split("|")[0], item.get_text().split("|")[1].replace(/,/g, ''),
                                item.get_text().split("|")[2], item.get_text().split("|")[3], item.get_text().split("|")[4], mode);

                        }

                        //Inserting
                        var rgAdhoc = $find("<%= rgAdhoc.ClientID %>");
                        var masterTableView = $find("<%= rgAdhoc.ClientID %>").get_masterTableView();
                        var dataItemCount = masterTableView.get_dataItems().length;
                        for (var itemIndex = 0; itemIndex < dataItemCount; itemIndex++) {
                            var dataItem = masterTableView.get_dataItems()[itemIndex];
                            if (dataItem.get_itemIndexHierarchical() < 0) {

                                mode = "INSERT";
                                var adh_inv_det_id = "";
                                var adh_inv_hdr_id = document.getElementById("<%= hfAdhocInvHdrID.ClientID %>").value;
                                var adh_inv_det_typ_id = rgAdhoc.get_batchEditingManager().getCellValue(dataItem.get_cell("adh_inv_det_typ_id"));
                                var amount = rgAdhoc.get_batchEditingManager().getCellValue(dataItem.get_cell("amount"));
                                var memo = rgAdhoc.get_batchEditingManager().getCellValue(dataItem.get_cell("memo"));
                                var from_date = rgAdhoc.get_batchEditingManager().getCellValue(dataItem.get_cell("from_date"));
                                var to_date = rgAdhoc.get_batchEditingManager().getCellValue(dataItem.get_cell("to_date"));
                                AdhocInv_XMLForm(adh_inv_det_id, adh_inv_hdr_id, adh_inv_det_typ_id, amount, memo, from_date, to_date, mode)

                            }
                            else {
                                break;
                            }
                        }
                    }

                    function AdhocInv_XMLForm(adh_inv_det_id, adh_inv_hdr_id, adh_inv_det_typ_id, amount, memo, from_date, to_date, mode) {                         
                        if (from_date != "") {
                            from_date = new Date(from_date).format("dd-MMM-yyyy");
                        }
                        if (to_date != "") {
                            to_date = new Date(to_date).format("dd-MMM-yyyy");
                        }
                        AdhocInvXml = AdhocInvXml + "<dtls><adh_inv_det_id>" + adh_inv_det_id + "</adh_inv_det_id>"
                        AdhocInvXml = AdhocInvXml + "<adh_inv_hdr_id>" + adh_inv_hdr_id + "</adh_inv_hdr_id>"
                        AdhocInvXml = AdhocInvXml + "<adh_inv_det_typ_id>" + adh_inv_det_typ_id + "</adh_inv_det_typ_id>"
                        AdhocInvXml = AdhocInvXml + "<amount>" + amount + "</amount>"
                        AdhocInvXml = AdhocInvXml + "<memo>" + memo + "</memo>"
                        AdhocInvXml = AdhocInvXml + "<from_date>" + from_date + "</from_date>"
                        AdhocInvXml = AdhocInvXml + "<to_date>" + to_date + "</to_date>"
                        AdhocInvXml = AdhocInvXml + "<trans_mode>" + mode + "</trans_mode></dtls>";
                    }

                    function ibCancelChanges_OnClientClick(sender) {
                        var rgAdhoc = $find("<%= rgAdhoc.ClientID %>");
                        if (rgAdhoc.get_batchEditingManager().hasChanges(rgAdhoc.get_masterTableView()) == true) {
                            if (!confirm("There are unsaved changes. Are you sure you want to continue?")) {
                                return false;
                            }
                        }
                        DeleteNegativeIndexItem(rgAdhoc);
                        BindrgAdhocDtls();
                        return false;
                    }

                    // Drop Down for TypeCode
                    function rcbTypeCode_OnClientItemsRequesting(sender, args) {
                        sender.trackChanges();
                        sender.trackChanges();
                        args.get_context()["match"] = sender.get_text();
                    }

                    function rcbTypeCode_OnClientItemsRequested(sender, args) {
                        if (sender.get_items().get_count() != 0) {
                            if (sender.get_items().getItem(0).get_text() != "ERROR" && sender.get_items().getItem(0).get_text() != "Session Expired") {
                                var item = sender.findItemByValue(sender.get_value());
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
                                if (sender.get_items.getItem(0).get_text() == "Error") {
                                    sender.hideDropDown();
                                    if (alertFlag == "YES") {
                                        alertFlag = "NO";
                                        alert(sender.get_items().getItems(0).get_attributes().getAttribute("ErrMsg"))
                                        sender.get_items().clear();
                                        return false;
                                    }
                                }
                            }
                        }
                    }

                    function rcbTypeCode_OnClientDropDownClosed(sender, args) {
                        if (sender.get_value() != "") {
                            if (sender.findItemByValue(sender.get_value()) != null) {
                                document.getElementById(sender.get_id().replace("adh_inv_det_typ_code_rcbTypeCode", "description_lblEdDesc")).innerHTML = sender.get_selectedItem().get_attributes().getAttribute("description");
                                document.getElementById(sender.get_id().replace("adh_inv_det_typ_code_rcbTypeCode", "adh_inv_det_typ_id_lblDetTypId")).innerHTML = sender.get_value();
                            }
                            else {
                                sender.set_text("");
                                sender.set_value("");
                                document.getElementById(sender.get_id().replace("adh_inv_det_typ_code_rcbTypeCode", "description_lblEdDesc")).innerHTML = "";
                                document.getElementById(sender.get_id().replace("adh_inv_det_typ_code_rcbTypeCode", "adh_inv_det_typ_id_lblDetTypId")).innerHTML = "";
                            }
                        }
                        else {
                            document.getElementById(sender.get_id().replace("adh_inv_det_typ_code_rcbTypeCode", "description_lblEdDesc")).innerHTML = "";
                            document.getElementById(sender.get_id().replace("adh_inv_det_typ_code_rcbTypeCode", "adh_inv_det_typ_id_lblDetTypId")).innerHTML = "";
                        }
                    }

                    function rcbTypeCode_OnClientKeyPressing(sender, args) {
                        if (sender.get_highlightedItem() != null) {
                            if ((args.get_domEvent().keyCode == "9") || (args.get_domEvent().keyCode == "13")) {
                                sender.findItemByValue(sender.get_highlightedItem().get_value()).select();
                            }
                        }
                    }


                    function rbApproveInvoice_OnClientClicked(sender, args) {
                        var adh_inv_hdr_id = document.getElementById("<%= hfAdhocInvHdrID.ClientID %>").value;                        
                        if ($find("<%= rgAdhoc.ClientID%>").get_masterTableView().get_dataItems().length != 0) {
                            if (($find("<%= rgAdhoc.ClientID%>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) || ($find("<%= rgAdhoc.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgAdhoc.ClientID %>").get_masterTableView())) == true) {
                                alert("Please save or cancel changes.");
                                return false;
                            }
                            if ($find("<%= rgAdhoc.ClientID %>").get_batchEditingManager().get_currentlyEditedRow() != null) {
                                    alert("Please save or cancel changes.");
                                    return false;
                            }
                            else {
                                if (confirm("Are you sure you want to approve the Invoice # - " + adh_inv_hdr_id + "?")) {
                                    AdhocInvXml = "";
                                    ApproveInvFlag = "Y"
                                    AdhocInv_XMLForm("", adh_inv_hdr_id, "", "", "", "", "", "APPROVE");
                                    PageMethods.ManageInvoiceDtls("", "<appr>" + AdhocInvXml + "</appr>", ApproveInvSuccess, ManageInvoiceDtlsFailure);

                                }
                                else {
                                    return false;
                                }
                            }
                        }
                        else {
                            alert("Please add atleast one invoice detail to approve");
                        }
                        return false;
                    }

                    function ApproveInvSuccess(result) {
                        $find("<%= ralpAdhocGenInvoice.ClientID%>").hide("<%= tblAdhocGenInvoice.ClientID%>");
                        if (result.split("|")[0] == "SUCCESS") {
                            if (ApproveInvFlag == "Y") {
                                PageMethods.BindAdhocHdrs(document.getElementById("<%= hfAdhocInvHdrID.ClientID%>").value, BindAdhocHdrsSuccess, ManageInvoiceDtlsFailure);
                                return false;
                            }
                        }
                        else {
                            alert(result.split("|")[0]);
                        }
                        BindrgAdhocDtls();
                        ApproveInvFlag = "N";
                        return false;
                    }

                    function BindAdhocHdrsSuccess(result) {                         
                        if (result.split("|")[0] == "SUCCESS") {
                            if (result.split("|")[7] == "CANCELLED") {
                                document.getElementById("<%= rbCancelInvoice.ClientID %>").style.display = 'none';
                                document.getElementById("<%= tdLblCancelReason.ClientID%>").style.display = "";
                                document.getElementById("<%= tdRtbCancelReasonHdr.ClientID%>").style.display = "";
                                $find("<%= rtbCancelReasonHdr.ClientID%>").set_value(result.split("|")[13]);
                            }
                            if (result.split("|")[10] > 0)
                                document.getElementById("<%= rbCancelInvoice.ClientID %>").style.display = 'none';
                            else
                                document.getElementById("<%= rbCancelInvoice.ClientID %>").style.display = '';
                            var table = $find("<%=rgAdhoc.ClientID%>").get_masterTableView();
                            var DeleteColumn = table.getColumnByUniqueName("DeleteCommandColumn");
                            document.getElementById("<%= hfAdhocInvCompID.ClientID %>").value = result.split("|")[11];
                            document.getElementById("<%= hfAdhocGrpID.ClientID %>").value = result.split("|")[2];
                            $find("<%= rcbCompanyInvoice.ClientID%>").set_text(result.split("|")[1]);
                            $find("<%= rcbCompanyInvoice.ClientID%>").set_value(result.split("|")[11]);
                            $find("<%=ucAdhocGrpForGrid.ClientID%>_rcbGroup").clearSelection();
                            $find("<%=ucAdhocGrpForGrid.ClientID%>_rcbGroup").clearItems();
                            $find("<%=ucAdhocGrpForGrid.ClientID%>_rcbGroup").set_text(result.split("|")[3]);
                            $find("<%=ucAdhocGrpForGrid.ClientID%>_rcbGroup").set_value(result.split("|")[2]);
                            $find("<%= rtbGrpName.ClientID%>").set_value(result.split("|")[4]);
                            $find("<%= rtbInvoice.ClientID%>").set_value(result.split("|")[5]);
                            $find("<%= rdpInvoiceDate.ClientID%>").set_selectedDate(new Date(result.split("|")[6]));
                            $find("<%= rtbstatus.ClientID%>").set_value(result.split("|")[7]);
                            $find("<%= rtbAddr1.ClientID%>").set_value(result.split("|")[8]);
                            $find("<%= rtbAttention.ClientID%>").set_value(result.split("|")[9]);
                            $find("<%= rtbAccountManager.ClientID%>").set_value(result.split("|")[12]);
                            document.getElementById("<%= rbSave.ClientID %>").style.display = 'none';
                            document.getElementById("<%= rbCancel.ClientID %>").style.display = 'none';
                            document.getElementById("<%= rbDelete.ClientID %>").style.display = 'none';
                            document.getElementById("<%= rbApproveInvoice.ClientID %>").style.display = 'none';
                            $telerik.findElement(document, "imgHotKeys").style.display = 'none';
                            $telerik.findElement(document, "ibAddNewInvoice").style.display = 'none';
                            $telerik.findElement(document, "lnkAddNewInvoice").style.display = 'none';
                            $telerik.findElement(document, "ibSaveChanges").style.display = 'none';
                            $telerik.findElement(document, "lnkSaveChanges").style.display = 'none';
                            $telerik.findElement(document, "lnkCancelChanges").style.display = 'none';
                            $telerik.findElement(document, "ibCancelChanges").style.display = 'none';
                            table.hideColumn(DeleteColumn.get_element().cellIndex);
                            ClearBatchEditingChanges($find("<%= rgAdhoc.ClientID%>"));
                            DeleteNegativeIndexItem($find("<%= rgAdhoc.ClientID%>"));
                            $find("<%= rtbInvoice.ClientID %>").disable();
                            $find("<%= rtbGrpName.ClientID %>").disable();
                            $find("<%= rtbstatus.ClientID %>").disable();
                            $find("<%= rtbAddr1.ClientID %>").disable();
                            $find("<%= rtbAttention.ClientID %>").disable();
                            $find("<%= rtbAccountManager.ClientID%>").disable();
                            $find("<%= rdpInvoiceDate.ClientID %>").set_enabled(false);
                            $find("<%= ucAdhocGrpForGrid.ClientID%>_rcbGroup").disable();
                            $find("<%= rcbCompanyInvoice.ClientID%>").disable();
                            $find("<%= rwCancelInvoice.ClientID%>").close();
                            ApproveInvFlag = "N";
                            BindrgAdhocDtls();
                        }
                    }

                    function rbCancelInvoice_OnClientClicked(sender, args) {
                        if ($find("<%= rgAdhoc.ClientID%>").get_masterTableView().get_dataItems().length != 0) {
                            if (($find("<%= rgAdhoc.ClientID%>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) || ($find("<%= rgAdhoc.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgAdhoc.ClientID %>").get_masterTableView())) == true) {
                                alert("Please save or cancel changes.");
                                return false;
                            }
                            if ($find("<%= rgAdhoc.ClientID %>").get_batchEditingManager().get_currentlyEditedRow() != null) {
                               alert("Please save or cancel changes.");
                               return false;
                            }
                            else {
                                $find("<%= rwCancelInvoice.ClientID %>").show();
                            }
                        }
                        else {
                            alert("Please add atleast one invoice detail to Cancel");
                        }
                        return false;
                    }

                    function rntbAmount_OnValueChanged(sender, args) {
                        var rowIndex = sender.get_element().parentNode.parentNode.parentNode.rowIndex - 1;
                        var masterTableView = $find("<%= rgAdhoc.ClientID %>").get_masterTableView();
                    }

                    function imgAttachment_OnClientClick(sender, args) {
                        if ($find("<%=rgAdhoc.ClientID %>").get_masterTableView().get_dataItems().length != 0) {
                            if ($find("<%=rgAdhoc.ClientID %>").get_batchEditingManager().hasChanges($find("<%=rgAdhoc.ClientID %>").get_masterTableView()) == true || ($find("<%=rgAdhoc.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0)) {
                                alert("Please save or cancel the changes");
                                return false;
                            }
                            if ($find("<%= rgAdhoc.ClientID %>").get_batchEditingManager().get_currentlyEditedRow() != null) {
                                alert("Please save or cancel the changes");
                                return false;
                            }
                        }                        
                        document.getElementById("<%= ucClientAttachments.ClientID %>" + "_hfCurrentContextAttchmtId").value = "ADH_INV_HDR_ID";
                        document.getElementById("<%= ucClientAttachments.ClientID %>" + "_hfPmAdhocInvHdrId").value = document.getElementById("<%= hfAdhocInvHdrID.ClientID %>").value;
                        document.getElementById("<%= ucClientAttachments.ClientID %>" + "_hfShowHierarchy").value = "N";
                        document.getElementById("<%= ucClientAttachments.ClientID %>" + "_rwAttachment_C_hfAttWndTitle").value = "Attachments for Adhoc Invoice Number - " + document.getElementById("<%= hfAdhocInvHdrID.ClientID %>").value;
                        $find("<%= ucClientAttachments.ClientID %>_rwAttachment").show();
                        GetBindAttachments();
                        return false;
                    }

                    function rbPrintInvoice_OnClientClicked(sender, args) {
                        if ($find("<%= rgAdhoc.ClientID%>").get_masterTableView().get_dataItems().length != 0) {
                            if (($find("<%= rgAdhoc.ClientID%>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) || ($find("<%= rgAdhoc.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgAdhoc.ClientID %>").get_masterTableView())) == true) {
                                alert("Please save or cancel changes.");
                                return false;
                            }
                            if ($find("<%= rgAdhoc.ClientID %>").get_batchEditingManager().get_currentlyEditedRow() != null) {
                                alert("Please save or cancel changes.");
                                return false;
                            }
                            PageMethods.GetAttachmentsCount(document.getElementById("<%= hfAdhocInvHdrID.ClientID%>").value, GetAttachmentsCountSuccess, GetAttachmentsCountFailure);
                            return false;
                        }
                        else {
                            alert("Please add atleast one invoice detail to Print");
                        }
                        return false;
                    }

                    function GetAttachmentsCountSuccess(result) {
                        if (result.split("|")[0] == "SUCCESS") {
                            if (result.split("|")[1] != "0") {
                                ReportAttachment();
                            }
                            else {
                                if ($find("<%= rgAdhoc.ClientID%>").get_masterTableView().get_dataItems().length != 0) {
                                    var rgAdhoc = $find("<%= rgAdhoc.ClientID %>").get_masterTableView();
                                    $find("<%= ralpAdhocGenInvoice.ClientID%>").show("<%= tblAdhocGenInvoice.ClientID%>");
                                    var AdhInvHdrId = $find("<%= rtbInvoice.ClientID%>").get_value("adh_inv_hdr_id");
                                    var Paramlist = "+P_ADH_INV_HDR_ID=" + AdhInvHdrId;
                                    PageMethods.RunAdhocGenReport(Paramlist, RunAdhocGenReportSuccess, RunAdhocGenReportFailure)
                                    return false;
                                }
                                else {
                                    alert("Please add atleast one invoice detail to print");
                                }
                            }
                        }
                        else {
                            alert(result.split("|")[1]);
                        }
                    }

                    function GetAttachmentsCountFailure(result) {
                        alert(result.get_message());
                    }

                    function RunAdhocGenReportSuccess(retVal) {
                        if (retVal.split("|")[0] == "SUCCESS") {
                            document.getElementById("<%= hfParam.ClientID %>").value = retVal.split("|")[1];
                            $find("<%=rbFile.ClientID %>").click();
                        }
                        else {
                            alert(retVal.split("|")[0]);
                            return false;
                        }
                        $find("<%= ralpAdhocGenInvoice.ClientID%>").hide("<%= tblAdhocGenInvoice.ClientID%>");
                    }

                    function RunAdhocGenReportFailure(retVal) {
                        $find("<%= ralpAdhocGenInvoice.ClientID%>").hide("<%= tblAdhocGenInvoice.ClientID%>");
                        alert(retVal.get_message());
                    }

                    function ReportAttachment() {
                        if ($find("<%= rgAdhoc.ClientID%>").get_masterTableView().get_dataItems().length != 0) {
                            var rgAdhoc = $find("<%= rgAdhoc.ClientID %>").get_masterTableView();
                            $find("<%= ralpAdhocGenInvoice.ClientID%>").show("<%= tblAdhocGenInvoice.ClientID%>");
                            var AdhInvHdrId = $find("<%= rtbInvoice.ClientID%>").get_value("adh_inv_hdr_id");
                            var Paramlist = "+P_ADH_INV_HDR_ID=" + AdhInvHdrId;
                            PageMethods.RunAdhocGenReport(Paramlist, ReportAttachmentSuccess, ReportAttachmentFailure)
                            return false;
                        }
                        else {
                            alert("Please add atleast one invoice detail to print");
                        }
                    }

                    function ReportAttachmentSuccess(result) {
                        if (result.split("|")[0] == "SUCCESS") {
                            document.getElementById("<%= hfParam.ClientID %>").value = result.split("|")[1];
                            $find("<%= rbPrintInv.ClientID%>").click();
                        }
                        else {
                            alert(result.split("|")[0]);
                            return false;
                        }
                        $find("<%= ralpAdhocGenInvoice.ClientID%>").hide("<%= tblAdhocGenInvoice.ClientID%>");
                    }

                    function ReportAttachmentFailure(result) {
                        alert(result.get_message());
                    }

                    function rgDownloadFile_OnGridCreated(sender, args) {
                        var scrollArea = sender.GridDataDiv;
                        var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                        var decidedHt = 250;

                        if (decidedHt > dataHeight) {
                            scrollArea.style.height = dataHeight + 17 + "px";
                            sender.GridHeaderDiv.style.marginRight = "0px";
                            sender.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }
                        else {
                            scrollArea.style.height = decidedHt + "px";
                            sender.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }
                        $find("<%= rwDownloadFile.ClientID %>").set_height(document.getElementById("<%= tblDownloadFile.ClientID %>").clientHeight + 50);
                        document.getElementsByClassName("TelerikModalOverlay")[0].style.height = document.getElementsByClassName("TelerikModalOverlay")[0].style.height.split("p")[0] - 100 + "px";
                        document.getElementsByClassName("TelerikModalOverlay")[0].style.width = parseInt(document.getElementsByClassName("TelerikModalOverlay")[0].style.width.split("p")[0]) + 10 + "px";
                    }

                    function rwDownloadFile_OnClientShow(sender, args) {
                        $find("<%= rwDownloadFile.ClientID%>").set_title("Invoice# - " + document.getElementById("<%= hfAdhocInvHdrID.ClientID%>").value)
                        rgDownloadFile_OnGridCreated($find("<%= rgDownloadFile.ClientID %>"), '');
                    }
                    function rbSaveReason_OnClientClicking(sender, args) {
                        ValidatorEnable(document.getElementById("<%= rfvCancelReason.ClientID %>"), true);
                        if (!Page_ClientValidate("vgCancelInvoiceValidation")) {
                            args.set_cancel(true);
                            return false;
                        }
                        else {
                            var Cancelreason = $find("<%= rtbCancelReason.ClientID%>").get_value();
                            var adh_inv_hdr_id = document.getElementById("<%= hfAdhocInvHdrID.ClientID %>").value;
                            AdhocInvXml = "";
                            ApproveInvFlag = "Y";
                            AdhocInv_XMLForm("", adh_inv_hdr_id, "", "", "", "", "", "CANCEL");
                            PageMethods.ManageInvoiceDtls(Cancelreason, "<appr>" + AdhocInvXml + "</appr>", ApproveInvSuccess, ManageInvoiceDtlsFailure);
                        }
                    }
                    function rbCancelReason_OnClientClicking(sender, args) {
                        ValidatorEnable(document.getElementById("<%= rfvCancelReason.ClientID %>"), false);
                        $find("<%= rtbCancelReason.ClientID %>").set_value("");
                        $find("<%= rwCancelInvoice.ClientID%>").close();
                        return false;
                    }
                    function rwCancelInvoice_OnClientClose(sender, args) {
                        ValidatorEnable(document.getElementById("<%= rfvCancelReason.ClientID %>"), false);
                        $find("<%= rtbCancelReason.ClientID %>").set_value("");
                        $find("<%= rwCancelInvoice.ClientID%>").close();
                        return false;
                    }
                    function cvToDate_ClientValidationFunction(sender, args) {
                        var FromDate = $find(sender.id.replace("to_date_cvToDate", "from_date_rdpFromDate")).get_selectedDate();
                        var ToDate = $find(sender.id.replace("to_date_cvToDate", "to_date_rdpToDate")).get_selectedDate();
                        if (FromDate <= ToDate) {
                            args.IsValid = true;
                        }
                        else {
                            args.IsValid = false;
                        }
                        return false;
                    }

                    function rwCancelInvoice_OnClientShow(sender) {
                        $find("<%= rtbCancelReason.ClientID%>").focus();
                    }

                    function rbCopyInvoice_OnClientClicking(sender, args) {                 
                        if (document.getElementById("<%= hfAdhocInvHdrID.ClientID%>").value != "") {
                            if ($find("<%= rgAdhoc.ClientID%>").get_masterTableView().get_dataItems().length != 0) {
                                if (($find("<%= rgAdhoc.ClientID%>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) || $find("<%= rgAdhoc.ClientID%>").get_batchEditingManager().hasChanges($find("<%= rgAdhoc.ClientID%>").get_masterTableView()) == true) {
                                    alert("Please save or cancel the changes");
                                    args.set_cancel(true);
                                    return false;
                                }
                                if ($find("<%= rgAdhoc.ClientID %>").get_batchEditingManager().get_currentlyEditedRow() != null) {
                                    alert("Please save or cancel the changes");
                                    args.set_cancel(true);
                                    return false;
                                }
                            }                            
                            if (!Page_ClientValidate("vgAdhoc")) {
                            args.set_cancel(true);
                            return false
                            }                   
                            var AdhInvHdrId = document.getElementById("<%= hfAdhocInvHdrID.ClientID%>").value;
                            CopyConfirmInv = confirm("Are you sure you want to copy the Invoice # - " + AdhInvHdrId + "?");
                            if (AdhInvHdrId != "" && CopyConfirmInv) {
                                rbCancel_OnClientClicking();
                            }
                        }   
                        else {
                            alert("Please select invoice");
                            args.set_cancel(true);
                            return false
                        }
                    }

                    function rbCopyInvoice_OnClientClicked(sender, args) {                         
                            var AdhInvHdrId = document.getElementById("<%= hfAdhocInvHdrID.ClientID%>").value;
                            if (AdhInvHdrId != "" && CopyConfirmInv) {
                                $find("<%= ralpAdhocGenInvoice.ClientID%>").show("<%= tblAdhocGenInvoice.ClientID%>");
                                wsBackStage.GetServerCurrentDate(function GetServerCurrentDateSuccess(retDate) {
                                    $find("<%= rdpInvoiceDate.ClientID %>").set_selectedDate(retDate);
                                    document.getElementById("<%= hfAdhocInvHdrID.ClientID%>").value = "";
                                    var adh_inv_comp_id = $find("rcbCompanyInvoice").get_value();
                                    var grp_id = $find("<%=ucAdhocGrpForGrid.ClientID%>_rcbGroup").get_value();
                                    var attention_to = $find("<%= rtbAttention.ClientID%>").get_value();
                                    var inv_date = $find("<%= rdpInvoiceDate.ClientID %>").get_selectedDate().format("dd-MMM-yyyy");
                                    var mailing_address = $find("<%= rtbAddr1.ClientID%>").get_value();
                                    PageMethods.SaveInvoiceHdrRecords("INSERT", "", adh_inv_comp_id, grp_id, attention_to, "NEW", inv_date, mailing_address,
                                        SaveCopyInvoiceHdrRecordsSuccess, SaveInvoiceHdrRecordsFailure);
                                }, function GetServerCurrentDateFailure(retVal) {
                                    alert(retVal.get_message());
                                });
                            }
                            return false;                                                
                    }

                    function SaveCopyInvoiceHdrRecordsSuccess(result) {                        
                        if (result.split("|")[0] == 'SUCCESS') {
                            if (result.split("|")[2] == 'INSERT') {
                                document.getElementById("<%= hfAdhocInvHdrID.ClientID%>").value = result.split("|")[1];
                                $find("<%= rtbInvoice.ClientID%>").set_value(result.split("|")[1]);
                                $find("<%= rtbstatus.ClientID%>").set_value("NEW");                                                             
                                if ($find("<%= rgAdhoc.ClientID%>").get_masterTableView().get_dataItems().length != 0) {
                                    formXml();
                                    PageMethods.ManageInvoiceDtls("", "<appr>" + AdhocInvXml + "</appr>", ApproveInvSuccess, ManageInvoiceDtlsFailure);                                    
                                }
                                else {
                                    BindAdhocDtls();   
                                }
                                alert("Invoice Copied Successfully");
                                $find("<%= ralpAdhocGenInvoice.ClientID%>").hide("<%= tblAdhocGenInvoice.ClientID%>");
                            }
                        }
                    }

                    function formXml() {                         
                        AdhocInvXml = "";
                        var rgAdhoc = $find("<%= rgAdhoc.ClientID %>");
                        var masterTableView = $find("<%= rgAdhoc.ClientID %>").get_masterTableView();
                        var dataItemCount = masterTableView.get_dataItems().length;
                        for (var itemIndex = 0; itemIndex < dataItemCount; itemIndex++) {
                            var dataItem = masterTableView.get_dataItems()[itemIndex];
                            mode = "INSERT";
                            var adh_inv_det_id = "";
                            var adh_inv_hdr_id = document.getElementById("<%= hfAdhocInvHdrID.ClientID %>").value;
                            var adh_inv_det_typ_id = dataItem.get_dataItem()["adh_inv_det_typ_id"];
                            var amount = dataItem.get_dataItem()["amount"].replace(/,/g, "");
                            var memo = dataItem.get_dataItem()["memo"];
                            var from_date = dataItem.get_dataItem()["from_date"].trim();
                            var to_date = dataItem.get_dataItem()["to_date"].trim();
                            AdhocInv_XMLForm(adh_inv_det_id, adh_inv_hdr_id, adh_inv_det_typ_id, amount, memo, from_date, to_date, mode);
                        }
                    }

                    function BindAdhocDtls() {
                        var table = $find("<%=rgAdhoc.ClientID%>").get_masterTableView();
                        var DeleteColumn = table.getColumnByUniqueName("DeleteCommandColumn");
                        $telerik.findElement(document, "lblTotalAmt").innerHTML = "0.00";
                        $find("<%= rtbInvoice.ClientID %>").enable();
                        $find("<%= rtbGrpName.ClientID %>").enable();
                        $find("<%= rtbstatus.ClientID %>").enable();
                        $find("<%= rtbAddr1.ClientID %>").enable();
                        $find("<%= rtbAttention.ClientID %>").enable();
                        $find("<%= rtbAccountManager.ClientID%>").enable();
                        $find("<%= rdpInvoiceDate.ClientID %>").set_enabled(true);
                        document.getElementById("<%= rbApproveInvoice.ClientID %>").style.display = '';
                        document.getElementById("<%= rbCancelInvoice.ClientID %>").style.display = '';
                        document.getElementById("<%= rbSave.ClientID %>").style.display = '';
                        document.getElementById("<%= rbCancel.ClientID %>").style.display = '';
                        document.getElementById("<%= rbDelete.ClientID %>").style.display = '';
                        $telerik.findElement(document, "ibCancelChanges").style.display = '';
                        $telerik.findElement(document, "ibAddNewInvoice").style.display = '';
                        $telerik.findElement(document, "lnkAddNewInvoice").style.display = '';
                        $telerik.findElement(document, "ibSaveChanges").style.display = '';
                        $telerik.findElement(document, "lnkSaveChanges").style.display = '';
                        $telerik.findElement(document, "lnkCancelChanges").style.display = '';
                        $telerik.findElement(document, "imgHotKeys").style.display = '';
                        table.showColumn(DeleteColumn.get_element().cellIndex);
                        document.getElementById("<%= tdLblCancelReason.ClientID%>").style.display = "none";
                        document.getElementById("<%= tdRtbCancelReasonHdr.ClientID%>").style.display = "none";                        
                        if (document.getElementById("<%= hfAdhocInvHdrID.ClientID %>").value != "") {
                            $find("<%= ucAdhocGrpForGrid.ClientID%>_rcbGroup").disable();
                            $find("<%= rcbCompanyInvoice.ClientID%>").disable();
                        }
                        else {
                            $find("<%= ucAdhocGrpForGrid.ClientID%>_rcbGroup").enable();
                            $find("<%= rcbCompanyInvoice.ClientID%>").enable();
                        }
                    }
                </script>
            </telerik:RadScriptBlock>
            <uc:ucHotKeys ID="ucHotKeys" runat="server" />
            <asp:HiddenField ID="hfAdhocInvHdrID" runat="server" />
            <asp:HiddenField ID="hfParam" runat="server" />
            <telerik:RadButton ID="rbFile" runat="server" Style="display: none;">
            </telerik:RadButton>
            <asp:HiddenField ID="hfAdhocInvCompID" runat="server" />
            <asp:HiddenField ID="hfAdhocGrpID" runat="server" />
            <asp:HiddenField ID="hfAppAmtCnt" runat="server" />
            <uc:ucGenInvoice ID="ucGenInvoice" runat="server" />
            <uc:ucClientAttachments ID="ucClientAttachments" runat="server" />
            <table id="tblAdhocGenInvoice" runat="server" width="100%" style="table-layout: fixed;">
                <tr valign="middle" style="width: 300px;">
                    <td style="width: 20px;">
                        <asp:ImageButton ID="ibGenInvoice" runat="server" ImageUrl="~/Picture/FindImage.jpg"
                            ToolTip="Search Invoice" Width="18px" Height="18px" OnClientClick="return ibGenInvoice_OnClientClick(this);" />
                    </td>
                    <td valign="middle" style="width: 100px;">
                        <asp:Label ID="lblCompanyInvoice" runat="server" Text="From Company"></asp:Label>
                    </td>
                    <td valign="middle" style="width: 210px;">
                        <telerik:RadComboBox ID="rcbCompanyInvoice" runat="server" OnClientItemsRequesting="rcbCompanyInvoice_OnClientItemsRequesting"
                            AutoPostBack="false" EnableLoadOnDemand="true" ChangeTextOnKeyBoardNavigation="true" DataValueField="adh_inv_comp_id" DataTextField="company_name"
                            HighlightTemplatedItems="true" OnClientItemsRequested="rcbCompanyInvoice_OnClientItemsRequested"
                            Filter="StartsWith" MarkFirstMatch="true" AppendDataBoundItems="true" Width="190px" Wrap="false"
                            DropDownWidth="300px" EmptyMessage="Select" OnClientKeyPressing="rcbCompanyInvoice_OnClientKeyPressing"
                            TabIndex="1" OnClientSelectedIndexChanged="rcbCompanyInvoice_OnClientSelectedIndexChanged"
                            OnClientDropDownClosed="rcbCompanyInvoice_OnClientDropDownClosed">
                            <WebServiceSettings Path="../wsAdhocInvoice.asmx" Method="AdhocCompany"></WebServiceSettings>
                            <ClientItemTemplate>
                              <table>
                                     <tr>
                                 <td align="left" style="width: 100px;">
                                     #= Text #
                                 </td>
                                    </tr>
                                    </table>
                            </ClientItemTemplate>
                        </telerik:RadComboBox>
                        <asp:Label ID="lblCom" runat="server" Text="*" ForeColor="Red"></asp:Label>
                    </td>
                    <td valign="middle" style="width: 80px;">
                        <asp:Label ID="lblGroupname" runat="server" Text="To Group #"></asp:Label>
                    </td>
                    <td valign="middle" style="width: 150px; vertical-align: top">
                        <uc:ucGroupForGrid ID="ucAdhocGrpForGrid" runat="server" />
                    </td>
                    <td style="vertical-align: top; width: 15px">
                        <asp:Label ID="lblGrp" runat="server" Text="*" ForeColor="Red"></asp:Label>
                    </td>
                    <td valign="middle" style="width: 400px;">
                        <telerik:RadTextBox ID="rtbGrpName" runat="server" Width="283px" TabIndex="2" ClientEvents-OnKeyPress="RestrictEnterKey" ReadOnly="true" onkeydown="PreventBackSpaceTemp(this, event);">
                        </telerik:RadTextBox>
                    </td>
                </tr>
                <tr>
                    <td valign="top" colspan="1"></td>
                    <td valign="top"></td>
                    <td valign="top">
                        <asp:RequiredFieldValidator ID="rfvComName" runat="server" Display="Dynamic" ControlToValidate="rcbCompanyInvoice"
                            ErrorMessage="Please select Company Name" ForeColor="Red" ValidationGroup="vgAdhoc"></asp:RequiredFieldValidator>
                    </td>
                    <td valign="top"></td>
                    <td valign="top">
                        <asp:RequiredFieldValidator ID="rfvAdhoc" runat="server" Display="Dynamic" ControlToValidate="rtbGrpName"
                            ErrorMessage="Please select the Group" ForeColor="Red" ValidationGroup="vgAdhoc"></asp:RequiredFieldValidator>
                    </td>
                    <td valign="top"></td>
                    <td valign="top"></td>
                </tr>
                <tr valign="middle" style="padding-left: 25px;">
                    <td valign="middle">
                        <asp:ImageButton ID="ibAddInvoice" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                            CommandName="InitInsert" ToolTip="Add New Invoice" OnClientClick="return ibInvoice_OnClientClick(this)" />
                    </td>
                    <td valign="middle" style="width: 50px;">
                        <asp:Label ID="lblInvoice" runat="server" Text="Invoice #"></asp:Label>

                    </td>
                    <td valign="middle">
                        <telerik:RadTextBox ID="rtbInvoice" runat="server" Width="190px" TabIndex="3" ClientEvents-OnKeyPress="RestrictEnterKey" ReadOnly="true" onkeydown="PreventBackSpaceTemp(this, event);">
                        </telerik:RadTextBox>
                    </td>
                    <td valign="middle">
                        <asp:Label ID="lblInvoiceDate" runat="server" Text="Invoice Date"></asp:Label>
                    </td>
                    <td valign="middle" colspan="2">
                        <telerik:RadDatePicker ID="rdpInvoiceDate" ClientEvents-OnKeyPress="RestrictEnterKey" runat="server" Width="120px" DateInput-DateFormat="MM-dd-yyyy">
                            <DateInput ID="" runat="server" TabIndex="4" ClientEvents-OnKeyPress="RestrictEnterKey" DateFormat="MM-dd-yyyy">
                            </DateInput>
                        </telerik:RadDatePicker>
                        <asp:Label ID="lblInvDate" runat="server" Text="*" ForeColor="Red"></asp:Label>
                    </td>
                    <td valign="middle" style="width: 50px;" colspan="2">
                        <asp:Label ID="lblAccountManager" runat="server" Text="Account Manager"></asp:Label>
                        <telerik:RadTextBox ID="rtbAccountManager" runat="server" Width="178px" TabIndex="5" ReadOnly="true" ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                        </telerik:RadTextBox>
                        <telerik:RadButton ID="rbCopyInvoice" runat="server" Text="Copy Invoice" OnClientClicked="rbCopyInvoice_OnClientClicked"
                            AutoPostBack="false" OnClientClicking="rbCopyInvoice_OnClientClicking" ValidationGroup="vgAdhoc">
                        </telerik:RadButton>
                    </td>
                </tr>
                <tr>
                    <td valign="top" colspan="3"></td>
                    <td valign="top"></td>
                    <td valign="top">
                        <asp:RequiredFieldValidator ID="rfvInvDate" runat="server" Display="Dynamic" ControlToValidate="rdpInvoiceDate"
                            ErrorMessage="Please enter the Invoice Date" ForeColor="Red" ValidationGroup="vgAdhoc"></asp:RequiredFieldValidator>
                    </td>
                    <td valign="top"></td>
                </tr>
                <tr valign="middle" style="padding-left: 30px;">
                    <td>
                        <asp:ImageButton ID="ImgAttachment" Width="20px" Height="18px" runat="server" OnClientClick="return imgAttachment_OnClientClick(this);"
                            ImageUrl="~/Picture/paper_clip.png" ToolTip="Attachments" />
                    </td>
                    <td valign="middle" style="width: 50px;">
                        <asp:Label ID="lblAttention" runat="server" Text=" Attention  "></asp:Label>
                    </td>
                    <td valign="middle">
                        <telerik:RadTextBox ID="rtbAttention" MaxLength="60" runat="server" Width="190px" TabIndex="6" ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                        </telerik:RadTextBox>
                    </td>
                    <td valign="middle">
                        <asp:Label ID="lblAddress1" runat="server" Text="Address" Width="60px"></asp:Label>
                    </td>
                    <td valign="middle">
                        <telerik:RadTextBox ID="rtbAddr1" MaxLength="225" runat="server" TextMode="MultiLine" Width="393px" TabIndex="7" onkeydown="PreventBackSpaceTemp(this, event);">
                        </telerik:RadTextBox>
                    </td>
                    <td></td>
                    <td></td>
                </tr>
                <tr style="vertical-align: middle; padding-left: 60px">
                    <td valign="top"></td>
                    <td style="vertical-align: middle">
                        <asp:Label ID="lblStatus" runat="server" Text="Status"></asp:Label>
                    </td>
                    <td valign="middle">
                        <telerik:RadTextBox ID="rtbstatus" runat="server" Width="190px" TabIndex="8" ReadOnly="true" ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                        </telerik:RadTextBox>
                    </td>
                    <td id="tdLblCancelReason" valign="middle">
                        <asp:Label ID="lblCancelReason" runat="server" Text="Cancel Reason" Width="60px"></asp:Label>
                    </td>
                    <td id="tdRtbCancelReasonHdr" valign="middle">
                        <telerik:RadTextBox ID="rtbCancelReasonHdr" MaxLength="4000" runat="server" TextMode="MultiLine" Width="393px" TabIndex="9" onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey" ReadOnly="true">
                        </telerik:RadTextBox>
                    </td>
                </tr>
                <tr>
                    <td id="tdSaveCancel" runat="server" align="center" colspan="5" style="padding-left: 250px; padding-top: 8px;">
                        <telerik:RadButton ID="rbSave" TabIndex="10" runat="server" Text="Save" Width="50px" AutoPostBack="false"
                            OnClientClicking="rbSave_OnClientClicking">
                        </telerik:RadButton>
                        <telerik:RadButton ID="rbCancel" TabIndex="11" runat="server" Text="Cancel" Width="50px" AutoPostBack="false"
                            OnClientClicking="rbCancel_OnClientClicking">
                        </telerik:RadButton>
                        <telerik:RadButton ID="rbDelete" runat="server" Text="Delete" Width="50px" AutoPostBack="false"
                            OnClientClicking="rbDelete_OnClientClicking">
                        </telerik:RadButton>
                        <telerik:RadButton ID="rbPrintInv" runat="server" Style="display: none"></telerik:RadButton>
                    </td>
                </tr>
                <tr>
                    <td colspan="9">
                        <table id="tblAdhocInvoice" runat="server" style="table-layout: fixed;">
                            <tr>
                                <td>
                                    <telerik:RadGrid ID="rgAdhoc" runat="server" HeaderStyle-Font-Bold="true" AutoGenerateColumns="false" AllowFilteringByColumn="true" ShowFooter="true"
                                        AllowSorting="true" PageSize="100" Width="100%" OnkeyDown="rgAdhoc_OnkeyDown(this, event);" PagerStyle-AlwaysVisible="true">
                                        <ClientSettings>
                                            <Selecting AllowRowSelect="true" />
                                            <Scrolling AllowScroll="true" UseStaticHeaders="true" SaveScrollPosition="false" />
                                            <ClientEvents OnCommand="rgAdhoc_OnCommand" OnGridCreated="rgAdhoc_OnGridCreated" OnBatchEditOpened="rgAdhoc_OnBatchEditOpened"
                                                OnRowDataBound="rgAdhoc_OnRowDataBound" OnBatchEditOpening="rgAdhoc_OnBatchEditOpening" OnBatchEditCellValueChanged="rgAdhoc_OnBatchEditCellValueChanged" />
                                            <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                            <Selecting AllowRowSelect="true" />
                                        </ClientSettings>
                                        <ValidationSettings ValidationGroup="vgAdhocTypes" />
                                        <MasterTableView EditMode="Batch" CommandItemDisplay="Top" AllowMultiColumnSorting="true" AutoGenerateColumns="false"
                                            ClientDataKeyNames="adh_inv_hdr_id, adh_inv_det_id, adh_inv_det_typ_id, amount, memo, from_date, to_date">
                                            <BatchEditingSettings EditType="Row" OpenEditingEvent="Click" />
                                            <CommandItemSettings AddNewRecordText="Add Invoice Detail" />
                                            <NoRecordsTemplate>
                                                <center>
                                                    No Invoice records to display.
                                                </center>
                                            </NoRecordsTemplate>
                                            <CommandItemTemplate>
                                                <table id="tblInvoice" runat="server" width="100%">
                                                    <tr>
                                                        <td style="width: 20px;">
                                                            <asp:ImageButton ID="ibAddNewInvoice" runat="server" ImageUrl="~\Picture\AddRecord.gif" CommandName="InitInsert"
                                                                OnClientClick="return AddAdhocInvoiceDtls_OnClientClick(this);" ToolTip="Add Invoice Detail" TabIndex="10" />
                                                        </td>
                                                        <td style="width: 100px;">
                                                            <asp:LinkButton ID="lnkAddNewInvoice" runat="server" Text="Add Invoice Detail" OnClientClick="return AddAdhocInvoiceDtls_OnClientClick(this);"
                                                                CommandName="InitInsert"></asp:LinkButton>
                                                        </td>
                                                        <td style="width: 20px;">
                                                            <asp:ImageButton ID="ibSaveChanges" runat="server" ImageUrl="~\Picture\Save.gif"
                                                                OnClientClick="return ibSaveChanges_OnClientClick (this);" ToolTip="Save Changes" TabIndex="11" />
                                                        </td>
                                                        <td style="width: 75px;">
                                                            <asp:LinkButton ID="lnkSaveChanges" runat="server" Text="Save Changes"
                                                                OnClientClick="return ibSaveChanges_OnClientClick (this);"></asp:LinkButton>
                                                        </td>
                                                        <td style="width: 20px;">
                                                            <asp:ImageButton ID="ibCancelChanges" runat="server" ImageUrl="~\Picture\Cancel.gif" ToolTip="Cancel Changes"
                                                                OnClientClick="return ibCancelChanges_OnClientClick(this);" TabIndex="12" />
                                                        </td>
                                                        <td style="white-space: nowrap; width: 75px;">
                                                            <asp:LinkButton ID="lnkCancelChanges" runat="server" Text="Cancel Changes"
                                                                OnClientClick="return ibCancelChanges_OnClientClick(this);"></asp:LinkButton>
                                                        </td>
                                                        <td align="center">
                                                            <asp:LinkButton ID="lnkGetInvoice" runat="server" Text="Get Invoice Details (F8)" CommandName="Rebind"
                                                                OnClientClick="return lnkGetInvoice_OnClientClicking(this);">
                                                            </asp:LinkButton>
                                                        </td>
                                                        <td style="width: 70px;" align="right">
                                                            <asp:LinkButton ID="lnkInvoiceClrFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                                OnClientClick="return lnkInvoiceClrFilter_OnClientClick(this);">
                                                            </asp:LinkButton>
                                                        </td>
                                                        <td style="width: 63px;" align="right">
                                                            <asp:LinkButton ID="lnkInvoiceShowFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"
                                                                OnClientClick="return lnkInvoiceShowFilter_OnClientClick(this);">
                                                            </asp:LinkButton>
                                                        </td>
                                                        <td align="right" style="white-space: nowrap; width: 25px;">
                                                            <asp:ImageButton ID="imgHotKeys" runat="server" OnClientClick="return false" OnMouseOver="return imgHotKeys_OnMouseOver(this);"
                                                                ImageUrl="~/Picture/HotKeys.png" Height="18px" Width="18px" />
                                                        </td>
                                                        <td style="width: 20px;" align="right">
                                                            <asp:ImageButton ID="imgAdhocRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                Width="18px" Height="18px" ToolTip="Refresh" OnClientClick="return imgAdhocRefresh_OnClientClick(this);" />
                                                        </td>
                                                    </tr>
                                                </table>
                                            </CommandItemTemplate>
                                            <Columns>
                                                <telerik:GridTemplateColumn DataField="adh_inv_det_typ_code" HeaderText="Adhoc Type Code" FilterControlWidth="85%"
                                                    CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" UniqueName="adh_inv_det_typ_code"
                                                    FilterControlAltText="Filter adh_inv_det_typ_code  column" SortExpression="adh_inv_det_typ_code">
                                                    <EditItemTemplate>
                                                        <telerik:RadComboBox ID="rcbTypeCode" runat="server" EnableLoadOnDemand="true"
                                                            AppendDataBoundItems="true" DropDownWidth="450px" EmptyMessage="Select" Width="190px"
                                                            AutoPostBack="false" OnClientItemsRequesting="rcbTypeCode_OnClientItemsRequesting"
                                                            onkeyDown="return rcbTypeCode_onkeyDown(this, event);" OnClientItemsRequested="rcbTypeCode_OnClientItemsRequested"
                                                            TabIndex="13" DataTextField="adh_inv_det_typ_code" DataValueField="adh_inv_det_typ_id" MarkFirstMatch="true"
                                                            HighlightTemplatedItems="true" Filter="StartsWith" OnClientDropDownClosed="rcbTypeCode_OnClientDropDownClosed"
                                                            ChangeTextOnKeyBoardNavigation="true" OnClientKeyPressing="rcbTypeCode_OnClientKeyPressing">
                                                            <HeaderTemplate>
                                                                <table>
                                                                    <tr>
                                                                        <td style="width: 200px; vertical-align: top" align="left">
                                                                            <asp:Label ID="lblHdrCode" runat="server" Text="Type Code">
                                                                            </asp:Label>
                                                                        </td>
                                                                        <td style="width: 200px; vertical-align: top" align="left">
                                                                            <asp:Label ID="lblHdrDescription" runat="server" Text="Description">
                                                                            </asp:Label>
                                                                        </td>
                                                                    </tr>
                                                                </table>
                                                            </HeaderTemplate>
                                                            <ClientItemTemplate>
                                                    <table>
                                                        <tr>
                                                            <td align="left" style="width: 200px; vertical-align:top" >
                                                                 #= Text #
                                                            </td>                                                          
                                                           <td>
                                                               #= Attributes.description #
                                                           </td>
                                                        </tr>
                                                    </table>
                                                            </ClientItemTemplate>
                                                            <WebServiceSettings Path="AdhocGenInvoice.aspx" Method="GetAdhocTypeCode">
                                                            </WebServiceSettings>
                                                        </telerik:RadComboBox>
                                                        <asp:Label ID="lblDescriptionstar" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                        <asp:RequiredFieldValidator ID="rfvDescription" runat="server" ControlToValidate="rcbTypeCode"
                                                            Display="Dynamic" ErrorMessage="<br/>Please select Adhoc Type Code" ForeColor="Red"
                                                            ValidationGroup="vgAdhocTypes">
                                                        </asp:RequiredFieldValidator>
                                                    </EditItemTemplate>
                                                    <ClientItemTemplate>
                                                        #= adh_inv_det_typ_code #
                                                    </ClientItemTemplate>
                                                    <ItemTemplate>
                                                        <asp:Label ID="lblDescription" runat="server" SkinID="NoBold">
                                                        </asp:Label>
                                                    </ItemTemplate>
                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="65px" Font-Bold="true"
                                                        Wrap="false" />
                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="65px" Wrap="false" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridTemplateColumn DataField="adh_inv_det_typ_id" UniqueName="adh_inv_det_typ_id" DataType="System.Int32"
                                                    HeaderText="">
                                                    <EditItemTemplate>
                                                        <asp:Label ID="lblDetTypId" runat="server"></asp:Label>
                                                    </EditItemTemplate>
                                                    <ClientItemTemplate>
                                                         #= adh_inv_det_typ_id#
                                                    </ClientItemTemplate>
                                                    <HeaderStyle HorizontalAlign="Center" Width="0px" Wrap="false" />
                                                    <ItemStyle VerticalAlign="Top" Width="0px" Wrap="false" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridTemplateColumn DataField="description" FilterControlAltText="Filter description column" FilterControlWidth="85%"
                                                    SortExpression="description" AutoPostBackOnFilter="true" HeaderText="Description" UniqueName="description" CurrentFilterFunction="StartsWith">
                                                    <EditItemTemplate>
                                                        <asp:Label ID="lblEdDesc" runat="server" SkinID="NoBold">
                                                        </asp:Label>
                                                    </EditItemTemplate>
                                                    <ClientItemTemplate>
                                                             #= description #
                                                    </ClientItemTemplate>
                                                    <HeaderStyle Width="95px" Font-Bold="true" HorizontalAlign="Center" />
                                                    <ItemStyle Width="95px" HorizontalAlign="left" VerticalAlign="top" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridTemplateColumn DataField="amount" FilterControlAltText="Filter  amount  column" FilterControlWidth="55%"
                                                    SortExpression="amount" AutoPostBackOnFilter="true" HeaderText="Invoice Amount" UniqueName="amount" CurrentFilterFunction="EqualTo">
                                                    <EditItemTemplate>
                                                        <telerik:RadNumericTextBox ID="rntbAmount" TabIndex="14" runat="server" NumberFormat-GroupSeparator=""
                                                            ClientEvents-OnValueChanged="rntbAmount_OnValueChanged" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                            NumberFormat-DecimalDigits="2" Width="100px" onkeydown="return rntbAmount_onkeydown(this, event);"
                                                            IncrementSettings-InterceptArrowKeys="false" IncrementSettings-InterceptMouseWheel="false">
                                                            <EnabledStyle CssClass="RightAlign" />
                                                        </telerik:RadNumericTextBox>
                                                        <asp:Label ID="lblAmount" runat="server" ForeColor="Red" Text="*">
                                                        </asp:Label>
                                                        <asp:RequiredFieldValidator ID="rfvAmount" runat="server" ControlToValidate="rntbAmount"
                                                            Display="Dynamic" ErrorMessage="<br/>Please enter Invoice Amount " ForeColor="Red"
                                                            ValidationGroup="vgAdhocTypes">
                                                        </asp:RequiredFieldValidator>
                                                    </EditItemTemplate>
                                                    <ClientItemTemplate>
                                                            #= amount #
                                                    </ClientItemTemplate>
                                                    <FooterTemplate>
                                                        <asp:Label ID="lblTotalAmt" runat="server"></asp:Label>
                                                    </FooterTemplate>
                                                    <HeaderStyle Width="40px" Font-Bold="true" HorizontalAlign="Center" />
                                                    <ItemStyle Width="40px" HorizontalAlign="right" VerticalAlign="top" />
                                                    <FooterStyle HorizontalAlign="right" Font-Bold="true" Width="70px" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridTemplateColumn DataField="memo" FilterControlAltText="Filter  memo  column" FilterControlWidth="85%"
                                                    SortExpression="memo" HeaderText="Memo" AutoPostBackOnFilter="true" UniqueName="memo" CurrentFilterFunction="StartsWith">
                                                    <ClientItemTemplate>
                                                             #= memo #
                                                    </ClientItemTemplate>
                                                    <EditItemTemplate>
                                                        <telerik:RadTextBox ID="rtbMemo" TabIndex="15" runat="server" TextMode="MultiLine" Rows="3"
                                                            Width="420px" MaxLength="250" AutoPostBack="false" onkeydown="return rtbMemo_onkeydown(this,event);">
                                                        </telerik:RadTextBox>
                                                        <asp:Label ID="lblMemo" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                        <asp:RequiredFieldValidator ID="rfvMemo" runat="server" ControlToValidate="rtbMemo" ForeColor="Red"
                                                            ValidationGroup="vgAdhocTypes" Display="Dynamic" ErrorMessage="<br/> Please enter Memo">
                                                        </asp:RequiredFieldValidator>
                                                    </EditItemTemplate>
                                                    <HeaderStyle Width="140px" Font-Bold="true" HorizontalAlign="Center" />
                                                    <ItemStyle Width="140px" HorizontalAlign="left" VerticalAlign="top" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridTemplateColumn HeaderText="From Date" DataField="from_date" FilterControlWidth="75%" AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo"
                                                    FilterControlAltText="Filter from_date column" SortExpression="from_date" UniqueName="from_date" DataType="System.DateTime">
                                                    <EditItemTemplate>
                                                        <telerik:RadDatePicker ID="rdpFromDate" runat="server" AutoPostBack="false" Width="100px">
                                                            <DateInput ID="diFromDate" runat="server" DateFormat="MM-dd-yyyy" IncrementSettings-InterceptArrowKeys="false" TabIndex="16"
                                                                IncrementSettings-InterceptMouseWheel="false" onkeydown="return diFromDate_onkeydown(this,event);">
                                                                <ClientEvents OnKeyPress="RestrictEnterKey" />
                                                            </DateInput>
                                                        </telerik:RadDatePicker>
                                                    </EditItemTemplate>
                                                    <ClientItemTemplate>
                                                        #= from_date #
                                                    </ClientItemTemplate>
                                                    <HeaderStyle Width="30px" Font-Bold="true" HorizontalAlign="Center" />
                                                    <ItemStyle Width="30px" HorizontalAlign="Center" VerticalAlign="top" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridTemplateColumn HeaderText="To Date" DataField="to_date" DataType="System.DateTime" AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo"
                                                    FilterControlAltText="Filter to_date column" SortExpression="to_date" UniqueName="to_date" FilterControlWidth="75%">
                                                    <EditItemTemplate>
                                                        <telerik:RadDatePicker ID="rdpToDate" runat="server" AutoPostBack="false" Width="100px">
                                                            <DateInput ID="diToDate" runat="server" DateFormat="MM-dd-yyyy" IncrementSettings-InterceptArrowKeys="false" TabIndex="17"
                                                                IncrementSettings-InterceptMouseWheel="false" onkeydown="return diToDate_onkeydown(this,event)">
                                                                <ClientEvents OnKeyPress="RestrictEnterKey" />
                                                            </DateInput>
                                                        </telerik:RadDatePicker>
                                                        <asp:CustomValidator ID="cvToDate" runat="server" Type="Date" ValidationGroup="vgAdhocTypes" ControlToValidate="rdpToDate"
                                                            ErrorMessage="<br/>To Date should be greater</br>than From Date" Display="Dynamic" Font-Bold="false" ForeColor="Red" ClientValidationFunction="cvToDate_ClientValidationFunction">
                                                        </asp:CustomValidator>
                                                    </EditItemTemplate>
                                                    <ClientItemTemplate>
                                                        #= to_date #
                                                    </ClientItemTemplate>
                                                    <HeaderStyle Width="30px" Font-Bold="true" HorizontalAlign="Center" />
                                                    <ItemStyle Width="30px" HorizontalAlign="Center" VerticalAlign="top" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" UniqueName="DeleteCommandColumn"
                                                    ConfirmTextFormatString="Are you sure you want to delete this Invoice  Dtl - {0}?"
                                                    ConfirmText="Are you sure you want to delete?">
                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="15px" />
                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="15px" />
                                                </telerik:GridButtonColumn>
                                            </Columns>
                                        </MasterTableView>
                                    </telerik:RadGrid>
                                </td>
                            </tr>
                            <tr>
                                <td>
                                    <telerik:RadListBox ID="rlbAdhocValidate" runat="server" AutoPostBackOnTransfer="true"
                                        Style="display: none;">
                                    </telerik:RadListBox>
                                </td>
                            </tr>
                            <tr>
                                <td>
                                    <telerik:RadListBox ID="rlbAdhocInv" runat="server" Style="display: none;">
                                    </telerik:RadListBox>
                                </td>
                            </tr>
                            <tr>
                                <td align="center">
                                    <telerik:RadButton ID="rbApproveInvoice" runat="server" Width="120px" Text="Approve Invoice" OnClientClicked="rbApproveInvoice_OnClientClicked" TabIndex="18" AutoPostBack="false">
                                    </telerik:RadButton>
                                    <telerik:RadButton ID="rbCancelInvoice" runat="server" Width="120px" Text="Cancel Invoice" OnClientClicked="rbCancelInvoice_OnClientClicked" TabIndex="19" AutoPostBack="false">
                                    </telerik:RadButton>
                                    <telerik:RadButton ID="rbPrintInvoice" runat="server" UseSubmitBehavior="false" Width="120px" Text="Print Invoice"
                                        OnClientClicked="rbPrintInvoice_OnClientClicked" TabIndex="20" AutoPostBack="false">
                                    </telerik:RadButton>
                                </td>
                            </tr>
                        </table>
                    </td>
                </tr>
                <tr>
                    <td>
                        <telerik:RadWindow ID="rwDownloadFile" runat="server" Modal="true" VisibleStatusbar="false"
                            Width="325px" Behaviors="Move,Close" OnClientShow="rwDownloadFile_OnClientShow" KeepInScreenBounds="true">
                            <ContentTemplate>
                                <table id="tblDownloadFile" runat="server" width="100%">
                                    <tr>
                                        <td>
                                            <telerik:RadGrid ID="rgDownloadFile" runat="server" AutoGenerateColumns="false" Width="100%">
                                                <HeaderStyle Font-Bold="true" HorizontalAlign="Center" />
                                                <ClientSettings>
                                                    <ClientEvents />
                                                    <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                                </ClientSettings>
                                                <MasterTableView DataKeyNames="FileNames">
                                                    <Columns>
                                                        <telerik:GridTemplateColumn HeaderText="File Name">
                                                            <ItemTemplate>
                                                                <asp:LinkButton ID="lnkFileName" runat="server" ForeColor="Blue" Text='<%# Eval("Description") %>' CommandName="ViewAttach"></asp:LinkButton>
                                                            </ItemTemplate>
                                                            <ItemStyle Width="300px" />
                                                            <HeaderStyle Width="300px" />
                                                        </telerik:GridTemplateColumn>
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
                        <telerik:RadWindow ID="rwCancelInvoice" runat="server" Width="450px" VisibleStatusbar="false"
                            Height="220px" Title="Cancel Invoice" Behaviors="Close,Move" KeepInScreenBounds="true"
                            Modal="true" OnClientClose="rwCancelInvoice_OnClientClose" OnClientShow="rwCancelInvoice_OnClientShow">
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
                                                 ErrorMessage="Please enter cancelling reason" ValidationGroup="vgCancelInvoiceValidation" ForeColor="Red"></asp:RequiredFieldValidator>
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
            </table>
        </div>
    </form>
</body>
</html>
