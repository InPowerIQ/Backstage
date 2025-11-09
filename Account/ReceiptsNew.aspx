<%@ Page Language="VB" AutoEventWireup="false" CodeFile="ReceiptsNew.aspx.vb" Inherits="Account_ReceiptsNew" %>

<%@ Register Src="~/Tools/ucBillHeadersView.ascx" TagName="ucBillHeadersView" TagPrefix="UC" %>
<%@ Register Src="~/Tools/ucHotKeys.ascx" TagName="ucHotKeys" TagPrefix="uc" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
    <title></title>
    <style type="text/css">
        .RightAlign {
            text-align: right;
        }
        .SmallCheckbox input {
            width: 18px;
            height: 12px;
        }
    </style>
</head>
<body>
    <form id="fmReceipts" runat="server">
        <div>
            <telerik:RadAjaxLoadingPanel ID="ralpReceipts" runat="server">
            </telerik:RadAjaxLoadingPanel>
            <telerik:RadScriptManager ID="rsmReceipts" runat="server" EnablePageMethods="true">
                <Scripts>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js"></asp:ScriptReference>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js"></asp:ScriptReference>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js"></asp:ScriptReference>
                </Scripts>
            </telerik:RadScriptManager>
            <telerik:RadAjaxManager ID="ramReceipts" runat="server">
                <ClientEvents OnRequestStart="onRequestStart" />
                <AjaxSettings>
                    <telerik:AjaxSetting AjaxControlID="tblReceipts">
                        <UpdatedControls>
                            <telerik:AjaxUpdatedControl ControlID="tblReceipts" LoadingPanelID="ralpReceipts" />
                            <telerik:AjaxUpdatedControl ControlID="tblListBox" />
                        </UpdatedControls>
                    </telerik:AjaxSetting>
                </AjaxSettings>
            </telerik:RadAjaxManager>
            <telerik:RadScriptBlock ID="rsbReceiptsBatches" runat="server">
                <script type="text/javascript">
                    var mode, currEditRow;
                    var docNumValProgFlag = "N";
                    var ReceiptsBatchHdrXML;
                    var clearFilterVar = "NO";
                    var populateRecFlag = "N"; // To populate record for F4 option.
                    var alertFlag = "YES";
                    var isCancelled = false;
                    var restrictEnterKeyFlag = "N", restrictEnterKeyApplyFlag = "N", restrictEnterKeyBatchFlag = "N"; // To resolve enterkey problem in radwindows                  


                    $(document).ready(function () { $("input").attr("autocomplete", "off"); });

                    function pageLoad() {

                        wsBackStage.GetServerCurrentDate(function GetServerCurrentDateSuccess(retDate) {
                            $find("<%= rdpBatchDate.ClientID %>").set_selectedDate(retDate);
                            $find("<%= rdiGLDate.ClientID %>").set_selectedDate(retDate);
                        }, function GetServerCurrentDateFailure(retVal) {
                            alert(retVal.get_message());
                        });
                        if (document.getElementById("<%= hfReqContext.ClientID %>").value != "View") {
                            document.getElementById("<%= ibAddReceipt.ClientID %>").style.display = "none";
                            document.getElementById("<%= rbRecBatPrint.ClientID %>").style.display = "none";
                            document.getElementById("<%= rbUpdate.ClientID %>").style.display = "none";
                            document.getElementById("<%= rbDelete.ClientID %>").style.display = "none";
                        }
                        if (document.getElementById("<%= hfReqContext.ClientID %>").value == "View") {
                            document.getElementById("<%= rbRecBatPrint.ClientID %>").style.display = "none";
                        }
                        BindEmptyBatchHdrs();
                        var rgReceipts = $find("<%= rgReceipts.ClientID %>");
                        rgReceipts.get_masterTableView().hideFilterItem();
                        $telerik.findElement(rgReceipts.get_element(), "lbRecClearFilter").style.display = "none";

                        var rgAppliedBills = $find("<%= rgAppliedBills.ClientID %>");
                        rgAppliedBills.get_masterTableView().hideFilterItem();
                        $telerik.findElement(rgAppliedBills.get_element(), "lbClearFilterAppBills").style.display = "none";

                        var rgAppliedReceipts = $find("<%= rgAppliedReceipts.ClientID %>");
                        rgAppliedReceipts.get_masterTableView().hideFilterItem();
                        $telerik.findElement(rgAppliedReceipts.get_element(), "lbClearFilterAppRec").style.display = "none";

                        var rgExpBillApp = $find("<%= rgExpBillApp.ClientID %>");
                        rgExpBillApp.get_masterTableView().hideFilterItem();
                        $telerik.findElement(rgExpBillApp.get_element(), "lbClearFilterRevRec").style.display = "none";

                        var rgBillsToUnapp = $find("<%= rgBillsToUnapp.ClientID %>");
                        rgBillsToUnapp.get_masterTableView().hideFilterItem();
                        $telerik.findElement(rgBillsToUnapp.get_element(), "lbClearFilterUnappBil").style.display = "none";

                        var rgOpenBills = $find("<%= rgOpenBills.ClientID %>");
                        rgOpenBills.get_masterTableView().hideFilterItem();
                        $telerik.findElement(rgOpenBills.get_element(), "lbClearFilterOpenBills").style.display = "none";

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

                    function rtsReceipts_OnClientTabSelecting(sender, args) {
                        if (document.getElementById("<%= hfReqContext.ClientID %>").value != "View") {
                            if (($find("<%= rgReceipts.ClientID %>").get_masterTableView().get_dataItems().length > 0)) {

                                if ($find("<%= rgReceipts.ClientID%>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) {
                                    alert("Please save or cancel changes.");
                                    args.set_cancel(true);
                                }
                                else if (($find("<%= rgReceipts.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgReceipts.ClientID %>").get_masterTableView()) == true)) {
                                    alert("Please save or cancel changes.");
                                    args.set_cancel(true);
                                }
                            }
                            if ($find("<%= rlbBills.ClientID %>").get_items().get_count() != 0 || $find("<%= rlbBillDet.ClientID %>").get_items().get_count() != 0) {
                                alert("Please save or cancel changes.");
                                args.set_cancel(true);
                            }
                        }
                    }

                    function rtsReceipts_OnClientTabSelected(sender, args) {
                        var SelTab = sender.get_selectedTab().get_value();
                        if (SelTab == "APP") {
                            if (document.getElementById("<%= hfRepLocID.ClientID %>").value != "0") {
                                BindOpenReceipts();
                                BindOpenBills();
                            }
                            else {
                                BindEmptyOpenReceipts();
                            }
                            PageMethods.GetBillID(document.getElementById("<%= hfBillStatID.ClientID %>").value, document.getElementById("<%= hfBillTypID.ClientID %>").value, GetBillIDSuccess, GetBillIDFailure);
                            return false;
                        }

                        if (SelTab == "QueRec") {
                            if (document.getElementById("<%= hfQryRecHdrID.ClientID %>").value != "0") {
                                BindRecordQueryReceipts();
                                BindRecordAppliedBills();
                            }
                            else {
                                BindEmptyQryReceiptsList();
                                BindEmptyQueryReceipts();
                            }
                            return false;
                        }

                        if (SelTab == "QueBill") {
                            if (document.getElementById("<%= hfQryBilHdrID.ClientID %>").value != "0") {
                                BindRecordAppliedReceipts();
                            }
                            else {
                                BindEmptyBills();
                                BindEmptyAppliedReceipts();
                            }
                            return false;
                        }

                        if (SelTab == "RevRec") {
                            if (document.getElementById("<%= hfRevRecHdrID.ClientID %>").value != "0") {
                                BindRecordReverseReceipts();
                                BindRecordBillsReverse();
                            }
                            else {
                                BindEmptyQryReceiptsList();
                                BindEmptyReverseReceipt();
                            }
                            return false;
                        }
                        if (SelTab == "UnapRec") {
                            if (document.getElementById("<%= hfUnappRecHdrID.ClientID %>").value != "0") {
                                BindRecordUnappReceipts();
                                BindRecordUnappBills();
                            }
                            else {
                                BindEmptyQryReceiptsList();
                                BindEmptyUnapplyReceipts();
                            }
                            return false;
                        }
                    }

                    function GetBillIDSuccess(result) {
                        if (result.split("|")[0] == "SUCCESS") {
                            document.getElementById("<%= hfBillStatID.ClientID %>").value = result.split("|")[1];
                            document.getElementById("<%= hfBillTypID.ClientID %>").value = result.split("|")[2];
                            return false;
                        }
                        else {
                            alert(result.get_message());
                            return false;
                        }
                    }

                    function GetBillIDFailure(result) {
                        alert(result.get_message());
                        return false;
                    }

                    function imgHotKeys_OnMouseOver(sender, args) {
                        var grid = sender.id.split("_")[0];
                        var radToolTip = $find("<%= ucHotKeys.ClientID %>" + "_rtHotKey");
                        radToolTip.show();
                        $telerik.findControl(document, "rtHotKey").set_targetControlID(sender.id);
                        ShowHideHotKeys('N', 'Y', 'Y', 'Y', 'N', 'N', 'N', 'N', 'N', 'N', 'N');
                    }


                    function keyPressQueryTabs(sender, args) {
                        if ((args.get_keyCode() == 13)) {
                            setTimeout(function () {
                                if (restrictEnterKeyFlag == "N") {
                                    document.getElementById("<%= rbFindQryRec.ClientID %>").click();
                                }
                            }, 300);
                        }
                    }

                    function keyPressEventApply(sender, args) {
                        if ((args.get_keyCode() == 13)) {
                            setTimeout(function () {
                                if (restrictEnterKeyApplyFlag == "N") {
                                    document.getElementById("<%= rbFindRepLoc.ClientID %>").click();
                                }
                            }, 300);
                        }
                    }


                    function keyPressEventBatches(sender, args) {
                        if ((args.get_keyCode() == 13)) {
                            setTimeout(function () {
                                if (restrictEnterKeyBatchFlag == "N") {
                                    document.getElementById("<%= rbFind.ClientID %>").click();
                                }
                            }, 300);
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

                    function OnClientKeyPressing(sender, args) {
                        if (sender.get_highlightedItem() != null) {
                            if (args.get_domEvent().keyCode == "9" || args.get_domEvent().keyCode == "13") {
                                sender.get_highlightedItem().select();
                            }
                        }
                    }

                    function rgBatches_OnGridCreated(sender, args) {
                        var scrollArea = sender.GridDataDiv;
                        var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                        var decideHeight = 250;
                        if (decideHeight > dataHeight)
                            scrollArea.style.height = dataHeight + 17 + "px";
                        else
                            scrollArea.style.height = decideHeight + "px";
                    }

                    function rgBatches_OnCommand(sender, args) {
                        args.set_cancel(true);
                        if (args.get_commandName() == "Sort" || args.get_commandName() == "Page" || args.get_commandName() == "PageSize") {
                            BindBatchGrid();
                            return false;
                        }
                    }

                    function rgBatches_OnRowSelected(sender, args) {
                        document.getElementById("<%= hfReceiptBatchID.ClientID %>").value = args.get_tableView().get_dataItems()[args.get_itemIndexHierarchical()].get_cell("RecBatID").innerHTML.trim();
                        $find("<%= rwReceiptBatch.ClientID %>").close();
                        if (document.getElementById("<%= hfReqContext.ClientID %>").value != "View") {
                            document.getElementById("<%= ibAddReceipt.ClientID %>").style.display = "";
                            document.getElementById("<%= rbRecBatPrint.ClientID %>").style.display = "";
                            document.getElementById("<%= rbUpdate.ClientID %>").style.display = "";
                            document.getElementById("<%= rbInsert.ClientID %>").style.display = "none";
                            document.getElementById("<%= rbDelete.ClientID %>").style.display = "";
                        }
                        if (document.getElementById("<%= hfReqContext.ClientID %>").value == "View") {
                            document.getElementById("<%= rbRecBatPrint.ClientID %>").style.display = "";
                        }

                        BindReceiptsBatches();
                    }

                    function BindReceiptsBatches() {
                        if (document.getElementById("<%= hfReceiptBatchID.ClientID %>").value != "") {
                            $find("<%= ralpReceipts.ClientID %>").show("<%= tblReceiptsBatches.ClientID %>");
                            PageMethods.GetReceiptBatches(document.getElementById("<%= hfReceiptBatchID.ClientID %>").value, BindBatchReceiptsSuccess, BindBatchReceiptsFailure);
                        }
                        return false;
                    }

                    function BindBatchReceiptsSuccess(retList) {
                        if (retList.split("|")[0] == "SUCCESS") {
                            $find("<%= rdpBatchDate.ClientID %>").set_selectedDate(new Date(retList.split("|")[1]));
                            $find("<%= rtbDescReceiptBatch.ClientID %>").set_value(retList.split("|")[2]);
                            $find("<%= rdiGLDate.ClientID %>").set_selectedDate(new Date(retList.split("|")[3]));
                            $find("<%= rcbBankAcc.ClientID %>").get_items().clear();
                            $find("<%= rcbBankAcc.ClientID %>").clearSelection();
                            $find("<%= rcbBankAcc.ClientID %>").set_text(retList.split("|")[4]);
                            $find("<%= rcbBankAcc.ClientID %>").set_value(retList.split("|")[6]);
                            $find("<%= rtbBankDesc.ClientID %>").set_value(retList.split("|")[5]);
                            document.getElementById("<%= hfValKey.ClientID %>").value = retList.split("|")[7];
                            BindReceiptsBatchHdr();
                        }
                        else {
                            alert(retList.split("|")[1]);
                        }
                        //BindBatchHdrs();
                        $find("<%= ralpReceipts.ClientID %>").hide("<%= tblReceiptsBatches.ClientID %>");
                        return false;
                    }

                    function BindBatchReceiptsFailure(result) {
                        $find("<%= ralpReceipts.ClientID %>").hide("<%= tblReceiptsBatches.ClientID %>");
                        alert(result.get_message());
                    }

                    function ibSearchReceipts_OnClientClick(sender) {
                        if ($find("<%= rgReceipts.ClientID %>").get_masterTableView().get_dataItems().length != 0) {
                            if (($find("<%= rgReceipts.ClientID%>").get_batchEditingManager().hasChanges($find("<%= rgReceipts.ClientID%>").get_masterTableView()) == true) || ($find("<%= rgReceipts.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0)) {
                                alert("Please save or cancel changes.");
                                return false;
                            }
                        }
                        $find("<%= rdpGLDte.ClientID %>").set_selectedDate("");
                        $find("<%= rtbDesc.ClientID %>").set_value("");
                        $find("<%= rdpBatchDte.ClientID %>").set_selectedDate("");
                        $find("<%= rwReceiptBatch.ClientID %>").set_title("Receipt Batches");
                        $find("<%= rwReceiptBatch.ClientID %>").show();
                        BindEmptyBatchGrid();
                        return false;
                    }

                    function BindEmptyBatchGrid() {
                        $find("<%= rgBatches.ClientID %>").get_masterTableView().set_virtualItemCount(0);
                        $find("<%= rgBatches.ClientID %>").get_masterTableView().set_dataSource(new Array());
                        $find("<%= rgBatches.ClientID %>").get_masterTableView().dataBind();
                        rgBatches_OnGridCreated($find("<%= rgBatches.ClientID %>"), '');
                        $find("<%= rwReceiptBatch.ClientID %>").set_height(document.getElementById("<%= tblBatches.ClientID %>").clientHeight + 50);
                        return false;
                    }

                    function ibAddReceipt_OnClientClick() {
                        var grid = $find("<%= rgReceipts.ClientID %>");
                        if (grid.get_batchEditingManager() != null) {
                            if (grid.get_batchEditingManager().hasChanges(grid.get_masterTableView())) {
                                alert("Please save or cancel changes.")
                                return false;
                            }
                        }
                        document.getElementById("<%= rbRecBatPrint.ClientID %>").style.display = "none";
                        document.getElementById("<%= rbUpdate.ClientID %>").style.display = "none";
                        document.getElementById("<%= rbInsert.ClientID %>").style.display = "";
                        document.getElementById("<%= rbDelete.ClientID %>").style.display = "none";
                        document.getElementById("<%= rbCancel.ClientID %>").style.display = "";
                        document.getElementById("<%= ibAddReceipt.ClientID %>").style.display = "none";
                        defaultReceiptBatch();
                        return false;
                    }

                    function defaultReceiptBatch() {
                        $find("<%= ralpReceipts.ClientID %>").show("<%= rgBatches.ClientID %>");
                        wsBackStage.GetServerCurrentDate(function GetServerCurrentDateSuccess(retDate) {
                            $find("<%= rdpBatchDate.ClientID %>").set_selectedDate(retDate);
                            $find("<%= rdiGLDate.ClientID %>").set_selectedDate(retDate);
                        }, function GetServerCurrentDateFailure(retVal) {
                            alert(retVal.get_message());
                        });
                        $find("<%= rtbDescReceiptBatch.ClientID %>").set_value("");
                        //                    $find("<%= rcbBankAcc.ClientID %>").get_items().clear();
                        $find("<%= rcbBankAcc.ClientID %>").clearSelection();
                        $find("<%= rtbBankDesc.ClientID %>").set_value("");
                        document.getElementById("<%= hfReceiptBatchID.ClientID %>").value = "";
                        BindEmptyBatchHdrs();
                        $find("<%= ralpReceipts.ClientID %>").hide("<%= rgBatches.ClientID %>");
                    }

                    function rcbBankAcc_OnClientSelectedIndexChanged(sender, args) {
                        if (sender.get_value() != "") {
                            $find(sender.get_id().replace("rcbBankAcc", "rtbBankDesc")).set_value(args.get_item().get_attributes().getAttribute("description"));
                        }
                    }

                    function rcbBankAcc_OnClientItemsRequesting(sender, args) {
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

                    function rcbBankAcc_OnClientDropDownOpening(sender, args) {
                        sender.requestItems(sender.get_text());
                    }

                    function rcbBankAcc_OnClientDropDownClosed(sender, args) {
                        if (sender.get_value() == "") {
                            $find(sender.get_id().replace("rcbBankAcc", "rtbBankDesc")).set_value("");
                        }
                    }


                    function onRequestStart(sender, args) {
                        if (args.get_eventTarget().indexOf("rbFile") >= 0) {
                            args.set_enableAjax(false);
                        }
                    }

                    function rbRecBatPrint_OnClientClicking(sender, args) {
                        if ($find("<%= rgReceipts.ClientID %>").get_masterTableView().get_dataItems().length != 0) {
                            if (($find("<%= rgReceipts.ClientID%>").get_batchEditingManager().hasChanges($find("<%= rgReceipts.ClientID%>").get_masterTableView()) == true) || ($find("<%= rgReceipts.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0)) {
                                alert("Please save or cancel changes.");
                                return false;
                            }
                        }
                        $find("<%= ralpReceipts.ClientID %>").show("<%= tblReceiptsBatches.ClientID %>");
                        var p_rec_bch_id = document.getElementById("<%= hfReceiptBatchID.ClientID %>").value;
                        var param = "+P_REC_BCH_ID=" + p_rec_bch_id;
                        // If Show_Report_Button="Y" and Default_to_trdx ="Y(or)N"
                        // If NewTechnolgy and rdf radio buttons are created
                        if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                            var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                            var i;
                            for (i = 0; i < radioLength; i++) {
                                if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                    if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                        PageMethods.RunReceiptsReport(param, GetReportFileNameSuccess, GetReportFileNameFailure);
                                        break;
                                    }
                                    else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                        wsBackStage.GetReportFileName("receipts_list", "PDF", param, GetReportFileNameSuccess, GetReportFileNameFailure);
                                        break;
                                    }
                                }

                            }
                        }
                        //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"
                        else {
                            if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                                wsBackStage.GetReportFileName("receipts_list", "PDF", param, GetReportFileNameSuccess, GetReportFileNameFailure);
                            }
                            else {
                                PageMethods.RunReceiptsReport(param, GetReportFileNameSuccess, GetReportFileNameFailure);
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
                        $find("<%= ralpReceipts.ClientID %>").hide("<%= tblReceiptsBatches.ClientID %>");
                    }

                    function GetReportFileNameFailure(result) {
                        $find("<%= ralpReceipts.ClientID %>").hide("<%= tblReceiptsBatches.ClientID %>");
                        alert(result.get_message());
                    }

                    function rbInsertUpdDel_OnClientClicking(sender, args) {
                        if (!Page_ClientValidate("vgReceiptBatches")) {
                            args.set_cancel(true);
                        }
                        else {
                            if ($find("<%= rgReceipts.ClientID %>").get_masterTableView().get_dataItems().length != 0) {
                                if (($find("<%= rgReceipts.ClientID%>").get_batchEditingManager().hasChanges($find("<%= rgReceipts.ClientID%>").get_masterTableView()) == true) || ($find("<%= rgReceipts.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0)) {
                                    alert("Please save or cancel changes.");
                                    return false;
                                }
                            }
                            if (sender.get_text() == "Save" || sender.get_text() == "Update") {
                                if (sender.get_text() == "Save") {
                                    mode = "INSERT";
                                    document.getElementById("<%= hfReceiptBatchID.ClientID %>").value = "";
                                    $find("<%= ralpReceipts.ClientID %>").show("<%= tblReceiptsBatches.ClientID %>");
                                    PageMethods.InsReceiptsBatch(mode, document.getElementById("<%= hfReceiptBatchID.ClientID %>").value, $find("<%= rdpBatchDate.ClientID%>").get_selectedDate().format("MM-dd-yyyy"), $find("<%= rtbDescReceiptBatch.ClientID %>").get_value(), $find("<%= rdiGLDate.ClientID%>").get_selectedDate().format("MM-dd-yyyy"), $find("<%= rcbBankAcc.ClientID %>").get_value(), "NEW", InsReceiptsBatchSuccess, InsReceiptsBatchFailure);
                                }
                                else {
                                    mode = "UPDATE";
                                    if (document.getElementById("<%= hfValKey.ClientID %>").value == "M") {
                                        alert("The receipt month has passed. Can not alter batch");
                                        return false;
                                    }
                                    else if (document.getElementById("<%= hfValKey.ClientID %>").value == "E") {
                                        alert("The receipt batch has receipts that are exported to Accounting System. Can not alter batch");
                                        return false;
                                    }

                                    else {
                                        $find("<%= ralpReceipts.ClientID %>").show("<%= tblReceiptsBatches.ClientID %>");
                                        PageMethods.InsReceiptsBatch(mode, document.getElementById("<%= hfReceiptBatchID.ClientID %>").value, $find("<%= rdpBatchDate.ClientID%>").get_selectedDate().format("MM-dd-yyyy"), $find("<%= rtbDescReceiptBatch.ClientID %>").get_value(), $find("<%= rdiGLDate.ClientID%>").get_selectedDate().format("MM-dd-yyyy"), $find("<%= rcbBankAcc.ClientID %>").get_value(), "NEW", InsReceiptsBatchSuccess, InsReceiptsBatchFailure);
                                    }
                                }
                            }
                            else {
                                var batchID = document.getElementById("<%= hfReceiptBatchID.ClientID %>").value;
                                var delConfirm = confirm("Are you sure you want to delete this Batch?");
                                if (batchID != "" && delConfirm) {
                                    $find("<%= ralpReceipts.ClientID %>").show("<%= tblReceiptsBatches.ClientID %>");
                                    PageMethods.InsReceiptsBatch("DELETE", batchID, "", "", "", "", "", InsReceiptsBatchSuccess, InsReceiptsBatchFailure);
                                }
                            }
                        }
                        return false;
                    }


                    function InsReceiptsBatchSuccess(result) {
                        if (result.split("|")[0] == "SUCCESS") {
                            if (result.split("|")[2] == "INSERT" || result.split("|")[2] == "UPDATE") {
                                document.getElementById("<%= hfReceiptBatchID.ClientID %>").value = result.split("|")[1];
                                document.getElementById("<%= ibAddReceipt.ClientID %>").style.display = "";
                                document.getElementById("<%= rbDelete.ClientID %>").style.display = "";
                                document.getElementById("<%= rbUpdate.ClientID %>").style.display = "";
                                document.getElementById("<%= rbRecBatPrint.ClientID %>").style.display = "";
                                document.getElementById("<%= rbInsert.ClientID %>").style.display = "none";
                            }
                            else {
                                document.getElementById("<%= hfReceiptBatchID.ClientID %>").value = "";
                                defaultReceiptBatch();
                                document.getElementById("<%= ibAddReceipt.ClientID %>").style.display = "none";
                                document.getElementById("<%= rbDelete.ClientID %>").style.display = "none";
                                document.getElementById("<%= rbUpdate.ClientID %>").style.display = "none";
                                document.getElementById("<%= rbRecBatPrint.ClientID %>").style.display = "none";
                                document.getElementById("<%= rbInsert.ClientID %>").style.display = "";
                            }
                        }
                        else {
                            alert(result);
                        }
                        document.getElementById("<%= hfValKey.ClientID %>").value = "";
                        BindReceiptsBatchHdr();
                        $find("<%= ralpReceipts.ClientID %>").hide("<%= tblReceiptsBatches.ClientID %>");
                        return false;
                    }

                    function InsReceiptsBatchFailure(result) {
                        $find("<%= ralpReceipts.ClientID %>").hide("<%= tblReceiptsBatches.ClientID %>");
                        alert(result.get_message());
                    }

                    function EmptyGrid(sender) {
                        sender.get_masterTableView().set_dataSource(new Array());
                        sender.get_masterTableView().dataBind();
                    }

                    function rbFind_OnClientClicked() {
                        restrictEnterKeyBatchFlag = "Y";
                        var rdpGLDte = $find("<%= rdpGLDte.ClientID %>").get_selectedDate();
                        var rtbDesc = $find("<%= rtbDesc.ClientID %>").get_value();
                        var rdpBatchDte = $find("<%= rdpBatchDte.ClientID %>").get_selectedDate();
                        if (rdpGLDte == null && rtbDesc == "" && rdpBatchDte == null) {
                            alert("Please enter search condition");
                            return false;
                        }
                        else {
                            BindBatchGrid();
                        }
                    }

                    function BindBatchGrid() {
                        var glDate = $find("<%= rdpGLDte.ClientID %>").get_selectedDate();
                        var bchDate = $find("<%= rdpBatchDte.ClientID %>").get_selectedDate();
                        $find("<%= ralpReceipts.ClientID %>").show("<%= rgBatches.ClientID %>");
                        var filterCond = "";
                        var masterTableView = $find("<%= rgBatches.ClientID %>").get_masterTableView();

                        if ($find("<%= rdpGLDte.ClientID %>").get_selectedDate() != null) {
                            if (filterCond == "")
                                filterCond = filterCond + " gl_date = '" + $find("<%= rdpGLDte.ClientID %>").get_selectedDate().format("dd-MMM-yy") + "'";
                            else
                                filterCond = filterCond + " AND gl_date = '" + $find("<%= rdpGLDte.ClientID %>").get_selectedDate().format("dd-MMM-yy") + "'";
                        }

                        if ($find("<%= rtbDesc.ClientID %>").get_value() != "") {
                            if (filterCond == "")
                                filterCond = filterCond + " description like '" + $find("<%= rtbDesc.ClientID %>").get_value() + "%'";
                            else
                                filterCond = filterCond + " AND description like '" + $find("<%= rtbDesc.ClientID %>").get_value() + "%'";
                        }

                        if ($find("<%= rdpBatchDte.ClientID %>").get_selectedDate() != null) {
                            if (filterCond == "")
                                filterCond = filterCond + " rec_bch_date = '" + $find("<%= rdpBatchDte.ClientID %>").get_selectedDate().format("dd-MMM-yy") + "'";
                            else
                                filterCond = filterCond + " AND rec_bch_date = '" + $find("<%= rdpBatchDte.ClientID %>").get_selectedDate().format("dd-MMM-yy") + "'";
                        }
                        PageMethods.GetFindReceiptBatches(masterTableView.get_sortExpressions().toString(), filterCond, masterTableView.get_currentPageIndex(), masterTableView.get_pageSize(), GetReceiptBatchesSuccess, GetReceiptBatchesFailure);
                    }

                    function GetReceiptBatchesSuccess(ReceiptBatchList) {
                        var rgBatches = $find("<%= rgBatches.ClientID %>").get_masterTableView();
                        if (ReceiptBatchList.length > 0) {
                            if (ReceiptBatchList[0].ErrMsg == "SUCCESS") {
                                rgBatches.set_virtualItemCount(ReceiptBatchList[0].RowCount);
                                rgBatches.set_dataSource(ReceiptBatchList);
                                rgBatches.dataBind();
                                $find("<%= rgBatches.ClientID %>").clearSelectedItems();
                            }
                            else {
                                alert(ReceiptBatchList[1].ErrMsg);
                            }
                        }
                        else {

                            BindEmptyBatchGrid();
                        }
                        restrictEnterKeyBatchFlag = "N";
                        rgBatches_OnGridCreated($find("<%= rgBatches.ClientID %>"), '');
                        $find("<%= ralpReceipts.ClientID %>").hide("<%= rgBatches.ClientID %>");
                        $find("<%= rwReceiptBatch.ClientID %>").set_height(document.getElementById("<%= tblBatches.ClientID %>").clientHeight + 50);
                    }

                    function GetReceiptBatchesFailure(result) {
                        $find("<%= ralpReceipts.ClientID %>").hide("<%= rgBatches.ClientID %>");
                        restrictEnterKeyBatchFlag = "N";
                        alert(result.get_message());
                    }

                    function rbCancel_OnClientClicking(sender, args) {
                        var grid = $find("<%= rgReceipts.ClientID %>");
                        if (grid.get_batchEditingManager().hasChanges(grid.get_masterTableView())) {
                            alert("Please save or cancel changes.");
                            return false;
                        }
                        if (document.getElementById("<%= hfReceiptBatchID.ClientID %>").value == "") {
                            defaultReceiptBatch();
                        }
                        else {
                            ClearBatchEditingChanges($find("<%= rgReceipts.ClientID %>"));
                            BindReceiptsBatches();
                        }
                        return false;

                    }
                    // -----------------Receipt grid - begin------------------- //

                    function rgReceipts_OnGridCreated(sender, args) {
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
                        if ($telerik.findElement(sender.get_element(), "lbShowRecFilter").innerHTML == "Show Filter") {
                            var decideHt = browserWinHeight - 200;
                        }
                        else {
                            var decideHt = browserWinHeight - 300;
                        }
                        if (decideHt > dataHeight) {
                            scrollArea.style.height = dataHeight + 17 + "px";

                        }
                        else {
                            scrollArea.style.height = decideHt + "px";
                        }
                    }

                    function ibRefreshReceiptsHdr_OnClientClick(sender) {
                        if (document.getElementById("<%= hfReqContext.ClientID %>").value != "View") {
                            if ($find("<%= rgReceipts.ClientID%>").get_masterTableView().get_dataItems().length != 0) {
                                if (($find("<%= rgReceipts.ClientID%>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) || ($find("<%= rgReceipts.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgReceipts.ClientID %>").get_masterTableView())) == true) {
                                    alert("Please save or cancel changes.");
                                    return false;
                                }
                            }
                        }
                        BindReceiptsBatchHdr();
                        return false;
                    }

                    function lbRecClearFilter_OnClientClick(sender) {
                        if (document.getElementById("<%= hfReqContext.ClientID %>").value != "View") {
                            if ($find("<%= rgReceipts.ClientID%>").get_masterTableView().get_dataItems().length != 0) {
                                if (($find("<%= rgReceipts.ClientID%>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) || ($find("<%= rgReceipts.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgReceipts.ClientID %>").get_masterTableView())) == true) {
                                    alert("Please save or cancel changes.");
                                    return false;
                                }
                            }
                        }
                        clearReceiptsHdr();
                        return false;
                    }

                    function clearReceiptsHdr() {
                        var rgReceipts = $find("<%= rgReceipts.ClientID%>");
                        var FilterRow = $telerik.$(rgReceipts.get_element()).find(".rgFilterRow");
                        $telerik.findElement(FilterRow[0], "GRP_ID").value = "";
                        $telerik.findElement(FilterRow[0], "GRP_NUM").value = "";
                        $telerik.findElement(FilterRow[0], "DOCUMENT_NUM").value = "";
                        $telerik.findElement(FilterRow[0], "PAYMENT_TYPE").value = "";
                        $telerik.findElement(FilterRow[0], "AMOUNT").value = "";
                        $telerik.findElement(FilterRow[0], "MEMO").value = "";
                        $telerik.findElement(FilterRow[0], "REP_LOC_CODE").value = "";
                        var rcbAdvPay = $telerik.findControl(FilterRow[0], "rcbAdvPay");
                        rgReceipts.get_masterTableView().get_filterExpressions().clear();
                        if (rcbAdvPay.get_value() != "All") {
                            clearFilterVar = "YES";
                            rcbAdvPay.findItemByText("All").select();
                            clearFilterVar = "NO";
                        }
                        BindReceiptsBatchHdr();
                    }

                    function lbShowRecFilter_OnClientClick(sender) {

                        if ($find("<%= rgReceipts.ClientID%>").get_masterTableView().get_dataItems().length != 0) {
                            if (document.getElementById("<%= hfReqContext.ClientID %>").value != "View") {
                                if (($find("<%= rgReceipts.ClientID%>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) || ($find("<%= rgReceipts.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgReceipts.ClientID %>").get_masterTableView())) == true) {
                                    alert("Please save or cancel changes.");
                                    return false;
                                }
                            }
                        }
                        if (sender.innerHTML == "Show Filter") {
                            $find("<%= rgReceipts.ClientID%>").get_masterTableView().showFilterItem();
                            sender.innerHTML = "Hide Filter";
                            $telerik.findElement($find("<%= rgReceipts.ClientID%>").get_element(), "lbRecClearFilter").style.display = "";
                            rgReceipts_OnGridCreated($find("<%= rgReceipts.ClientID%>"), '');
                        }
                        else {
                            $find("<%= rgReceipts.ClientID%>").get_masterTableView().hideFilterItem();
                            sender.innerHTML = "Show Filter";
                            $telerik.findElement($find("<%= rgReceipts.ClientID%>").get_element(), "lbRecClearFilter").style.display = "none";
                            clearReceiptsHdr();
                        }
                        return false;
                    }


                    function rgReceipts_OnRowDataBound(sender, args) {
                        var cbAdvPay = args.get_item().findElement("cbAdvPay");
                        if (cbAdvPay != null) {
                            if (args.get_dataItem()["ADVANCE_PAYMENT"] == "Y") {
                                cbAdvPay.checked = true;
                            }
                            else {
                                cbAdvPay.checked = false;
                            }
                        }
                        if (args.get_item().findElement("DeleteReceiptHdr") != null) {
                            document.getElementById(args.get_item().findElement("DeleteReceiptHdr").id).setAttribute("REC_HDR_ID", args.get_dataItem()["REC_HDR_ID"]);
                            document.getElementById(args.get_item().findElement("DeleteReceiptHdr").id).setAttribute("NAME", args.get_dataItem()["NAME"]);
                            document.getElementById(args.get_item().findElement("DeleteReceiptHdr").id).setAttribute("DOCUMENT_NUM", args.get_dataItem()["DOCUMENT_NUM"]);
                            document.getElementById(args.get_item().findElement("DeleteReceiptHdr").id).setAttribute("VAL_KEY", args.get_dataItem()["VAL_KEY"]);
                            document.getElementById(args.get_item().findElement("DeleteReceiptHdr").id).setAttribute("onclick", "javascript:return DeleteReceiptsHeader(this);");
                        }
                    }

                    function rgReceipts_OnCommand(sender, args) {
                        args.set_cancel(true);
                        if (clearFilterVar == "NO") {
                            if (args.get_commandName() == "Sort" || args.get_commandName() == "Page" || args.get_commandName() == "PageSize") {
                                if ($find("<%= rgReceipts.ClientID%>").get_masterTableView().get_dataItems().length != 0) {
                                    if (($find("<%= rgReceipts.ClientID%>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) || ($find("<%= rgReceipts.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgReceipts.ClientID %>").get_masterTableView())) == true) {
                                        alert("Please save or cancel changes.");
                                        return false;
                                    }
                                }
                                BindReceiptsBatchHdr();
                                return false;
                            }
                        }
                    }

                    function BindReceiptsBatchHdr() {

                        if (document.getElementById("<%= hfReceiptBatchID.ClientID %>").value != "") {
                            var masterTableView = $find("<%= rgReceipts.ClientID%>").get_masterTableView();
                            $find("<%= ralpReceipts.ClientID %>").show("<%= tblReceiptsBatches.ClientID %>");
                            PageMethods.GetReceiptHdrs(document.getElementById("<%= hfReceiptBatchID.ClientID %>").value, masterTableView.get_currentPageIndex(), masterTableView.get_pageSize(), masterTableView.get_sortExpressions().toString(),
                                masterTableView.get_filterExpressions().toList(), BindCommReceiptHdrsSuccess, BindCommReceiptHdrsFailure);
                        }
                        else {
                            BindEmptyBatchHdrs();
                        }
                        return false;
                    }

                    function BindCommReceiptHdrsSuccess(Result) {
                        var rgReceipts = $find("<%= rgReceipts.ClientID%>").get_masterTableView();
                        if (document.getElementById("<%= hfReqContext.ClientID %>").value != "View") {
                            ClearBatchEditingChanges($find("<%= rgReceipts.ClientID%>"));
                            DeleteNegativeIndexItem($find("<%= rgReceipts.ClientID%>"));
                        }
                        if (Result.length > 0) {
                            if (Result[0].ErrMsg == "SUCCESS") {
                                rgReceipts.set_virtualItemCount(Result[0].RecRowCount);
                                rgReceipts.clearSelectedItems();
                                rgReceipts.set_dataSource(Result);
                                rgReceipts.dataBind();
                                rgReceipts.selectItem(rgReceipts.get_dataItems()[0].get_element());
                                rgReceipts_OnGridCreated($find("<%= rgReceipts.ClientID%>"), '');
                            }
                            else {
                                alert(Result[0].ErrMsg);
                            }
                        }
                        else {
                            BindEmptyBatchHdrs();
                        }
                        $find("<%= rlbDocNumValClient.ClientID %>").get_items().clear();
                        $find("<%= rlbReceiptHeader.ClientID %>").get_items().clear();
                        $find("<%= ralpReceipts.ClientID %>").hide("<%= tblReceiptsBatches.ClientID %>");
                        return false;
                    }

                    function BindCommReceiptHdrsFailure(Result) {
                        $find("<%= ralpReceipts.ClientID %>").hide("<%= tblReceiptsBatches.ClientID %>");
                        $find("<%= rlbDocNumValClient.ClientID %>").get_items().clear();
                        $find("<%= rlbReceiptHeader.ClientID %>").get_items().clear();
                        alert(Result.get_messgae());
                        return false;
                    }

                    function BindEmptyBatchHdrs() {
                        var rgReceipts = $find("<%= rgReceipts.ClientID%>").get_masterTableView();
                        DeleteNegativeIndexItem($find("<%= rgReceipts.ClientID%>"));
                        rgReceipts.clearSelectedItems();
                        rgReceipts.set_virtualItemCount(0);
                        rgReceipts.set_dataSource(new Array());
                        rgReceipts.dataBind();
                        rgReceipts_OnGridCreated($find("<%= rgReceipts.ClientID %>"), '');
                    }


                    function rcbGroup_OnClientItemsRequesting(sender, args) {
                        args.get_context()["matchStr"] = sender.get_text();
                        args.get_context()["billable_flag"] = "Y";
                        args.get_context()["page_name"] = "RECEIPTS";
                    }

                    function rcbGroup_OnClientDropDownClosed(sender, args) {

                        var lblEGroupNum = document.getElementById(sender.get_id().replace("GRP_ID_rcbGroup", "GRP_NUM_lblEdGrpNum"));
                        var rtbRepLocID = $find(sender.get_id().replace("GRP_ID_rcbGroup", "REP_LOC_ID_rtbRepLocID"));
                        var rtbRepLoc = $find(sender.get_id().replace("GRP_ID_rcbGroup", "REP_LOC_CODE_rtbRepLoc"));
                        var rtbInterfacePtyNum = $find(sender.get_id().replace("GRP_ID_rcbGroup", "INTERFACE_PTY_NUM_rtbInterfacePtyNum"));

                        if (sender.get_value() != "") {
                            lblEGroupNum.innerHTML = sender.get_selectedItem().get_attributes().getAttribute("grpnum");
                            rtbRepLoc.set_value(sender.get_selectedItem().get_attributes().getAttribute("rep_loc_code"));
                            rtbRepLocID.set_value(sender.get_selectedItem().get_value());
                            rtbInterfacePtyNum.set_value(sender.get_selectedItem().get_attributes().getAttribute("interface_pty_num"));
                        }
                        var doc_num = $telerik.findControl($find("<%= rgReceipts.ClientID %>").get_batchEditingManager().get_currentlyEditedRow().cells[3], "rtbDocNum").get_value().trim();
                        if (doc_num != "" && sender.get_value() != "") {
                            docNumValProgFlag = "Y";
                            var rec_hdr_id = "";
                            if ($find("<%= rgReceipts.ClientID %>").get_batchEditingManager().get_currentlyEditedRow().id.toString().indexOf("-") == -1) {
                    //rec_hdr_id = $find("<%= rgReceipts.ClientID %>").get_masterTableView().get_dataItems()[sender.get_element().parentNode.parentNode.parentNode.rowIndex - 1].getDataKeyValue("REC_HDR_ID");                    
                                rec_hdr_id = $find("<%= rgReceipts.ClientID %>").get_masterTableView().get_dataItems()[sender.get_element().parentNode.parentNode.parentNode.control.get_itemIndexHierarchical()].getDataKeyValue("REC_HDR_ID");
                            }
                            //var itemIndex = $find("<%= rgReceipts.ClientID %>").get_masterTableView().get_dataItems()[sender.get_element().parentNode.parentNode.parentNode.rowIndex - 1].get_itemIndexHierarchical();
                            var itemIndex = sender.get_element().parentNode.parentNode.parentNode.control.get_itemIndexHierarchical();
                            var valRet = validateDocNumClient(rtbInterfacePtyNum.get_value(), doc_num, itemIndex);
                            if (valRet != "SUCCESS") {
                                alert("The check number cannot be duplicated for this Location. Please suffix the number with '-MM-DD-YYYY'");
                                $telerik.findControl($find("<%= rgReceipts.ClientID %>").get_batchEditingManager().get_currentlyEditedRow().cells[3], "rtbDocNum").set_value("");
                                docNumValProgFlag = "N";
                            }
                            else
                                PageMethods.validateDocNum(rec_hdr_id, sender.get_value(), doc_num, itemIndex, validateDocNumSuccess, validateDocNumFailure);
                        }
                        if (sender.get_text() == "") {
                            document.getElementById(sender.get_id().replace("GRP_ID_rcbGroup", "GRP_NUM_lblEdGrpNum")).innerHTML = "";
                            document.getElementById(sender.get_id().replace("rcbGroup", "cvGroup")).innerHTML = "Please select Group"
                            sender.set_text("");
                            $find(sender.get_id().replace("GRP_ID_rcbGroup", "REP_LOC_ID_rtbRepLocID")).set_value("");
                            $find(sender.get_id().replace("GRP_ID_rcbGroup", "REP_LOC_CODE_rtbRepLoc")).set_value("");
                            $find(sender.get_id().replace("GRP_ID_rcbGroup", "INTERFACE_PTY_NUM_rtbInterfacePtyNum")).set_value("");
                        }
                    }

                    function rtbDocNum_OnBlur(sender, args) {
                        if ($find("<%= rgReceipts.ClientID %>").get_batchEditingManager().get_currentlyEditedRow() == null)
                            $find("<%= rgReceipts.ClientID%>").get_batchEditingManager().openRowForEdit(currEditRow);
                        var rep_loc_id = $telerik.findControl($find("<%= rgReceipts.ClientID %>").get_batchEditingManager().get_currentlyEditedRow().cells[7], "rtbRepLocID").get_value();
                        var interfacePtyNum = $telerik.findControl($find("<%= rgReceipts.ClientID %>").get_batchEditingManager().get_currentlyEditedRow().cells[11], "rtbInterfacePtyNum").get_value();

                        if (sender.get_value() != "" && rep_loc_id != "") {
                            docNumValProgFlag = "Y";
                            var rec_hdr_id = "";
                            if ($find("<%= rgReceipts.ClientID %>").get_batchEditingManager().get_currentlyEditedRow().id.toString().indexOf("-") == -1) {
                                //rec_hdr_id = $find("<%= rgReceipts.ClientID %>").get_masterTableView().get_dataItems()[sender.get_element().parentNode.parentNode.parentNode.parentNode.rowIndex - 1].getDataKeyValue("REC_HDR_ID");
                                rec_hdr_id = $find("<%= rgReceipts.ClientID %>").get_masterTableView().get_dataItems()[sender.get_element().parentNode.parentNode.parentNode.parentNode.control.get_itemIndexHierarchical()].getDataKeyValue("REC_HDR_ID");
                            }
                            //var itemIndex = $find("<%= rgReceipts.ClientID %>").get_masterTableView().get_dataItems()[sender.get_element().parentNode.parentNode.parentNode.parentNode.rowIndex - 1].get_itemIndexHierarchical();
                            var itemIndex = sender.get_element().parentNode.parentNode.parentNode.parentNode.control.get_itemIndexHierarchical();
                            var valRet = validateDocNumClient(interfacePtyNum, sender.get_value().trim(), itemIndex);
                            if (valRet != "SUCCESS") {
                                alert("The check number cannot be duplicated for this Location. Please suffix the number with '-MM-DD-YYYY'");
                                $telerik.findControl($find("<%= rgReceipts.ClientID %>").get_batchEditingManager().get_currentlyEditedRow().cells[3], "rtbDocNum").set_value("");
                                docNumValProgFlag = "N";
                                populateRecFlag = "N";
                            }
                            else
                                PageMethods.validateDocNum(rec_hdr_id, rep_loc_id, sender.get_value().trim(), itemIndex, validateDocNumSuccess, validateDocNumFailure);
                        }
                    }

                    function validateDocNumClient(interfacePtyNum, doc_num, rowIndex) {
                        var rlbDocNumVal = $find("<%= rlbDocNumValClient.ClientID %>");
                        var matchItem = rlbDocNumVal.findItemByValue(interfacePtyNum + "|" + doc_num);
                        if (matchItem == null) {
                            var matchItemRowIndex = rlbDocNumVal.findItemByText(rowIndex);
                            var item = new Telerik.Web.UI.RadListBoxItem();
                            item.set_text(rowIndex);
                            item.set_value(interfacePtyNum + "|" + doc_num);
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
                                item.set_value(interfacePtyNum + "|" + doc_num);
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

                    function validateDocNumSuccess(retVal) {
                        docNumValProgFlag = "N";
                        retVal = retVal.split("|");
                        if (retVal[0] != "SUCCESS") {
                            alert(retVal[0]);
                            // Find deleted items
                            var itemIndex = retVal[1];
                            var firstItemIndex = $find("<%= rgReceipts.ClientID%>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical();

                            var itemCount = $find("<%= rgReceipts.ClientID %>").get_masterTableView().get_dataItems().length;
                            var itemIndexHier, lastItemIndex = firstItemIndex;
                            var deletedItemIndexList = "";
                            for (itemInd = 0; itemInd < itemCount; itemInd++) {
                                itemIndexHier = $find("<%= rgReceipts.ClientID %>").get_masterTableView().get_dataItems()[itemInd].get_itemIndexHierarchical();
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
                                    $find("<%= rgReceipts.ClientID%>").get_batchEditingManager().openRowForEdit($find("<%= rgReceipts.ClientID%>").get_masterTableView().get_dataItems()[itemIndex - firstItemIndex - changedItemIndex].get_element());
                                }
                                else {
                                    $find("<%= rgReceipts.ClientID%>").get_batchEditingManager().openRowForEdit($find("<%= rgReceipts.ClientID%>").get_masterTableView().get_dataItems()[itemIndex - firstItemIndex - deletedItemsCount].get_element());
                                }
                            }
                            else
                                $find("<%= rgReceipts.ClientID%>").get_batchEditingManager().openRowForEdit($find("<%= rgReceipts.ClientID%>").get_masterTableView().get_dataItems()[itemIndex - firstItemIndex].get_element());
                            $telerik.findControl($find("<%= rgReceipts.ClientID %>").get_batchEditingManager().get_currentlyEditedRow().cells[3], "rtbDocNum").set_value("");
                            if (populateRecFlag == "Y")
                                populateRecFlag = "N";
                        }
                        else {
                            if (populateRecFlag == "Y")
                                RecInsert_Click();
                            populateRecFlag = "N";
                        }
                    }

                    function validateDocNumFailure(result) {
                        alert(result.get_message());
                        docNumValProgFlag = "N";
                        $find("<%= rgReceipts.ClientID%>").get_batchEditingManager().openRowForEdit(currEditRow);
                    }

                    function AddNewRecord_OnClientClick(sender) {
                        var grid = $find("<%= rgReceipts.ClientID %>");
                        if (document.getElementById("<%= hfReceiptBatchID.ClientID %>").value == "") {
                            alert("Please select/add a Receipt Batch");
                            return false;
                        }
                        if (document.getElementById("<%= hfValKey.ClientID %>").value == "M") {
                            alert("The receipt month has passed. Can not alter batch");
                            return false;
                        }
                        else if (document.getElementById("<%= hfValKey.ClientID %>").value == "E") {
                            alert("The receipt batch has receipts that are exported to Accounting System. Can not alter batch");
                            return false;
                        }
                        else if ($telerik.findElement(grid.get_element(), "lbShowRecFilter").innerHTML.trim() == "Hide Filter") {
                            alert("Please hide filter");
                            return false;
                        }
                        else if (docNumValProgFlag == "N") {
                            var rgReceipts = $find("<%= rgReceipts.ClientID%>");
                            rgReceipts.clearSelectedItems();
                            rgReceipts.ClientSettings.AllowRowSelect = false;
                            $get($find("<%= rgReceipts.ClientID %>").get_id() + "_Frozen").scrollLeft = 0;
                            rgReceipts.get_batchEditingManager().addNewRecord(rgReceipts.get_masterTableView());
                        }
                        return false;
                    }

                    function DeleteReceiptsHeader(sender) {
                        var recHdrId = sender.getAttribute("REC_HDR_ID");
                        var name = sender.getAttribute("NAME");
                        var documentNum = sender.getAttribute("DOCUMENT_NUM");
                        var val_key = sender.getAttribute("VAL_KEY");

                        if (val_key == "M") {
                            alert("The receipt month has passed. Can not alter batch");
                            return false;
                        }
                        else if (val_key == "R") {
                            alert("This is a reversal receipt. Can not alter the record");
                            return false;
                        }
                        else if (val_key == "E") {
                            alert("The receipt is exported to Accounting System. Can not alter the record");
                            return false;
                        }
                        else if (val_key == "A") {

                            alert("The receipt is applied to bills.  Can not alter the record");
                            return false;
                        }
                        else {
                            if (confirm("Are you sure you want to delete - '" + name + "' with Chk/Doc Num '" + documentNum + "'?")) {
                                if ($find("<%= rgReceipts.ClientID%>").get_batchEditingManager().hasChanges($find("<%= rgReceipts.ClientID%>").get_masterTableView()) == false) {
                                    ReceiptsBatchHdrXML = "";
                                    AppendReceiptsBatchHdrXML(recHdrId, '', '', '', '', '', '', 'DELETE');
                                    $find("<%= ralpReceipts.ClientID %>").show("<%= tblReceiptsBatches.ClientID %>");
                                    PageMethods.InsReceiptBatchHdr("<REC_BCH>" + ReceiptsBatchHdrXML + "</REC_BCH>", InsReceiptBatchHdrSuccess, InsReceiptBatchHdrFailure);
                                }
                                else {
                                    alert("Please save or cancel changes.");
                                }
                            }
                            return false;
                        }
                    }

                    function rgReceipts_OnRowClick(sender, args) {
                        isCancelled = false;
                    }

                    function rgReceipts_OnBatchEditOpening(sender, args) {

                        if (args.get_row().id.indexOf("-") == -1) {
                            if (isCancelled == false) {
                                var validationkey = sender.get_masterTableView().get_selectedItems()[0].getDataKeyValue("VAL_KEY");
                                if (validationkey == "M") {
                                    isCancelled = true;
                                    alert("The receipt month has passed. Can not alter batch");
                                    args.set_cancel(true);
                                }
                                else if (validationkey == "R") {
                                    isCancelled = true;
                                    alert("This is a reversal receipt. Can not alter the record");
                                    args.set_cancel(true);
                                }
                                else if (validationkey == "E") {
                                    isCancelled = true;
                                    alert("The receipt is exported to Accounting System. Can not alter the record");
                                    args.set_cancel(true);
                                }
                                else if (validationkey == "A") {
                                    isCancelled = true;
                                    alert("The receipt is applied to bills.  Can not alter the record");
                                    args.set_cancel(true);
                                }
                            }
                            else {
                                args.set_cancel(true);
                                return false;
                            }
                        }
                    }

                    function rgReceipts_OnBatchEditOpened(sender, args) {
                        if (args.get_columnUniqueName() == "ADVANCE_PAYMENT") {
                            if (args.get_cell().getElementsByTagName("div")[0].childNodes[1] == undefined) {
                                var element = document.createElement("input");
                                element.setAttribute("type", "checkbox");
                                element.setAttribute("disabled", "true");
                                element.style.textAlign = "center";
                                args.get_cell().getElementsByTagName("div")[0].appendChild(element);
                                args.get_cell().getElementsByTagName("div")[0].style.textAlign = "center";
                            }
                            rgReceipts_OnGridCreated($find("<%= rgReceipts.ClientID%>"), '');
                        }
                        if (args.get_columnUniqueName() == "GRP_ID") {
                            var rcbGroup = $telerik.findControl(args.get_cell(), "rcbGroup");
                            if (rcbGroup != null) {
                                rcbGroup.clearItems();
                            }
                        }
                        if (args.get_row().id.split("__")[1] < 0) {
                            if (args.get_columnUniqueName() == "AMOUNT") {
                                var rntbAmount = $telerik.findControl(args.get_cell(), "rntbAmount");
                                if (rntbAmount.get_value() == "") {
                                    rntbAmount.set_value("0");
                                }
                            }
                            if (args.get_columnUniqueName() == "PAYMENT_TYPE") {
                                var rcbPymType = $telerik.findControl(args.get_cell(), "rcbPymType");
                                if (rcbPymType.get_value() == "") {
                                    rcbPymType.set_value("0");
                                    rcbPymType.set_text("CHECK");
                                }
                            }
                        }
                        if (populateRecFlag == "Y") {
                            var selectedItemToCopy = sender.get_masterTableView().get_selectedItems()[0];
                            var masterTableView = sender.get_masterTableView();

                            if (args.get_columnUniqueName() == "ADVANCE_PAYMENT") {
                                if (selectedItemToCopy.getDataKeyValue("ADVANCE_PAYMENT") == "Y") {
                                    $telerik.findElement(document, "cbAdvPay").checked = true;
                                }
                                else {
                                    $telerik.findElement(document, "cbAdvPay").checked = false;
                                }
                            }
                            if (args.get_columnUniqueName() == "GRP_ID") {
                                var rcbGroup = $telerik.findControl(args.get_cell(), "rcbGroup");
                                var grp_name;
                                grp_name = masterTableView.getCellByColumnUniqueName(selectedItemToCopy, "GRP_ID").children[0].innerHTML.trim();
                                rcbGroup.clearSelection();
                                rcbGroup.get_items().clear();
                                rcbGroup.set_text(grp_name);
                            }
                            if (args.get_columnUniqueName() == "GRP_NUM") {
                                var grp_num;
                                grp_num = masterTableView.getCellByColumnUniqueName(selectedItemToCopy, "GRP_NUM").children[0].innerHTML.trim();
                                $telerik.findElement(args.get_cell(), "lblEdGrpNum").innerHTML = grp_num;
                            }
                            if (args.get_columnUniqueName() == "DOCUMENT_NUM") {
                                var doc_num;
                                doc_num = masterTableView.getCellByColumnUniqueName(selectedItemToCopy, "DOCUMENT_NUM").children[0].innerHTML.trim();
                                setTimeout(function () {
                                    $telerik.findControl(args.get_cell(), "rtbDocNum").focus();
                                    $telerik.findControl(args.get_cell(), "rtbDocNum").set_value(doc_num);
                                }, 300);
                            }
                            if (args.get_columnUniqueName() == "PAYMENT_TYPE") {
                                var pym_type;
                                pym_type = masterTableView.getCellByColumnUniqueName(selectedItemToCopy, "PAYMENT_TYPE").children[0].innerHTML.trim();
                                $telerik.findControl(args.get_cell(), "rcbPymType").findItemByValue(pym_type).select();
                            }
                            if (args.get_columnUniqueName() == "AMOUNT") {
                                var amount;
                                amount = masterTableView.getCellByColumnUniqueName(selectedItemToCopy, "AMOUNT").children[0].innerHTML.trim();
                                $telerik.findControl(args.get_cell(), "rntbAmount").set_value(amount);
                            }
                            if (args.get_columnUniqueName() == "REP_LOC_CODE") {
                                var rep_loc_code;
                                rep_loc_code = masterTableView.getCellByColumnUniqueName(selectedItemToCopy, "REP_LOC_CODE").children[0].innerHTML.trim();
                                $telerik.findControl(args.get_cell(), "rtbRepLoc").set_value(rep_loc_code);
                            }
                            if (args.get_columnUniqueName() == "REP_LOC_ID") {
                                var rep_loc_id;
                                rep_loc_id = masterTableView.getCellByColumnUniqueName(selectedItemToCopy, "REP_LOC_ID").children[0].innerHTML.trim();
                                $telerik.findControl(args.get_cell(), "rtbRepLocID").set_value(rep_loc_id);
                                $telerik.findControl(args.get_row(), "rcbGroup").set_value(rep_loc_id);
                            }
                            if (args.get_columnUniqueName() == "MEMO") {
                                var memo;
                                memo = masterTableView.getCellByColumnUniqueName(selectedItemToCopy, "MEMO").children[0].innerHTML.trim();
                                if (memo == "&nbsp;")
                                    memo = "";
                                $telerik.findControl(args.get_cell(), "rtbComment").set_value(memo);
                            }

                            if (args.get_columnUniqueName() == "INTERFACE_PTY_NUM") {
                                var interface_pty_num;
                                interface_pty_num = masterTableView.getCellByColumnUniqueName(selectedItemToCopy, "INTERFACE_PTY_NUM").children[0].innerHTML;
                                $telerik.findControl(args.get_cell(), "rtbInterfacePtyNum").set_value(interface_pty_num);
                            }
                        }
                        return false;
                    }

                    function rgReceipts_OnBatchEditClosed(sender, args) {
                        if (args.get_columnUniqueName() == "ADVANCE_PAYMENT") {
                            rgReceipts_OnGridCreated($find("<%= rgReceipts.ClientID %>"), '');
                        }
                        if (args.get_columnUniqueName() == "REP_LOC_ID") {
                            currEditRow = $find("<%= rgReceipts.ClientID%>").get_batchEditingManager().get_currentlyEditedRow();
                        }
                        return false;
                    }

                    function rgReceipts_OnBatchEditCellValueChanged(sender, args) {
                        if (args.get_row().id.toString().indexOf("-") == -1) {
                            if (args.get_columnUniqueName() == "AMOUNT" || args.get_columnUniqueName() == "DOCUMENT_NUM" || args.get_columnUniqueName() == "PAYMENT_TYPE" || args.get_columnUniqueName() == "ADVANCE_PAYMENT" || args.get_columnUniqueName() == "MEMO" || args.get_columnUniqueName() == "REP_LOC_ID" || args.get_columnUniqueName() == "REC_BCH_ID") {
                                var dataItem = args.get_row().control;
                                var rec_Hdr_Id = dataItem.getDataKeyValue("REC_HDR_ID");
                                var oldAmount = dataItem.getDataKeyValue("AMOUNT");
                                var oldDocument_Num = dataItem.getDataKeyValue("DOCUMENT_NUM");
                                var oldPayment_Type = dataItem.getDataKeyValue("PAYMENT_TYPE");
                                var oldAdvance_Payment = dataItem.getDataKeyValue("ADVANCE_PAYMENT");
                                var oldMemo = dataItem.getDataKeyValue("MEMO");
                                var oldRep_Loc_Id = dataItem.getDataKeyValue("REP_LOC_ID");
                                var oldRec_Bch_Id = dataItem.getDataKeyValue("REC_BCH_ID");
                                var newAmount, newDocument_Num, newPayment_Type, newAdvance_Payment, newMemo, newRep_Loc_Id;

                                if (args.get_columnUniqueName() == "AMOUNT") {
                                    newAmount = args.get_editorValue().toUpperCase();
                                    newDocument_Num = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "DOCUMENT_NUM"));
                                    newPayment_Type = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "PAYMENT_TYPE"));
                                    newAdvance_Payment = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "ADVANCE_PAYMENT"));
                                    newMemo = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "MEMO"));
                                    newRep_Loc_Id = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "REP_LOC_ID"));
                                }
                                if (args.get_columnUniqueName() == "DOCUMENT_NUM") {
                                    newDocument_Num = args.get_editorValue().toUpperCase();
                                    newAmount = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "AMOUNT"));
                                    newPayment_Type = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "PAYMENT_TYPE"));
                                    newAdvance_Payment = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "ADVANCE_PAYMENT"));
                                    newMemo = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "MEMO"));
                                    newRep_Loc_Id = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "REP_LOC_ID"));
                                }
                                if (args.get_columnUniqueName() == "PAYMENT_TYPE") {
                                    newPayment_Type = args.get_editorValue().toUpperCase();
                                    newAmount = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "AMOUNT"));
                                    newDocument_Num = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "DOCUMENT_NUM"));
                                    newAdvance_Payment = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "ADVANCE_PAYMENT"));
                                    newMemo = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "MEMO"));
                                    newRep_Loc_Id = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "REP_LOC_ID"));
                                }
                                if (args.get_columnUniqueName() == "ADVANCE_PAYMENT") {
                                    newAdvance_Payment = args.get_editorValue();
                                    newAmount = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "AMOUNT"));
                                    newDocument_Num = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "DOCUMENT_NUM"));
                                    newPayment_Type = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "PAYMENT_TYPE"));
                                    newMemo = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "MEMO"));
                                    newRep_Loc_Id = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "REP_LOC_ID"));
                                }
                                if (args.get_columnUniqueName() == "MEMO") {
                                    newMemo = args.get_editorValue().toUpperCase();
                                    newAmount = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "AMOUNT"));
                                    newDocument_Num = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "DOCUMENT_NUM"));
                                    newPayment_Type = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "PAYMENT_TYPE"));
                                    newAdvance_Payment = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "ADVANCE_PAYMENT"));
                                    newRep_Loc_Id = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "REP_LOC_ID"));
                                }
                                if (args.get_columnUniqueName() == "REP_LOC_ID") {
                                    newRep_Loc_Id = args.get_editorValue().toUpperCase();
                                    newAmount = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "AMOUNT"));
                                    newDocument_Num = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "DOCUMENT_NUM"));
                                    newPayment_Type = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "PAYMENT_TYPE"));
                                    newAdvance_Payment = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "ADVANCE_PAYMENT"));
                                    newMemo = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "MEMO"));
                                }
                                if (newAdvance_Payment == true)
                                    newAdvance_Payment = "Y";
                                else
                                    newAdvance_Payment = "N";
                                if (newMemo == "null") {
                                    newMemo = "";
                                }

                                var rlbReceiptHeader = $find("<%= rlbReceiptHeader.ClientID%>");
                                var matchItem = rlbReceiptHeader.findItemByValue(rec_Hdr_Id);
                                if (matchItem == null) {
                                    var item = new Telerik.Web.UI.RadListBoxItem();
                                    item.set_text(newAmount + "|" + newDocument_Num + "|" + newPayment_Type + "|" + newAdvance_Payment + "|" + newMemo + "|" + newRep_Loc_Id);
                                    item.set_value(rec_Hdr_Id);
                                    rlbReceiptHeader.trackChanges();
                                    rlbReceiptHeader.get_items().add(item);
                                    rlbReceiptHeader.commitChanges();
                                }
                                else {
                                    if (newAmount != oldAmount || newDocument_Num != oldDocument_Num || newPayment_Type != oldPayment_Type || newAdvance_Payment != oldAdvance_Payment || newMemo != oldMemo || newRep_Loc_Id != oldRep_Loc_Id) {
                                        matchItem.set_text(newAmount + "|" + newDocument_Num + "|" + newPayment_Type + "|" + newAdvance_Payment + "|" + newMemo + "|" + newRep_Loc_Id);
                                    }
                                    else {
                                        rlbReceiptHeader.trackChanges();
                                        rlbReceiptHeader.get_items().remove(matchItem);
                                        rlbReceiptHeader.commitChanges();
                                    }
                                }
                            }
                        }
                    }

                    function FormReceiptsBatchHdrXML() {
                        ReceiptsBatchHdrXML = "";
                        var ReplaceSpecialChars = { "<": "~CHR(60)~", ">": "~CHR(62)~", "&": "~CHR(38)~", '"': "~CHR(34)~", "'": "~CHR(39)~" };
                        // Update Items
                        var rlbReceiptHeader = $find("<%= rlbReceiptHeader.ClientID %>");
                        var listBoxItemCount = rlbReceiptHeader.get_items().get_count();
                        for (var listItemIndex = 0; listItemIndex < listBoxItemCount; listItemIndex++) {
                            var item = rlbReceiptHeader.getItem(listItemIndex);
                            AppendReceiptsBatchHdrXML(item.get_value(), item.get_text().split("|")[0].replace(/,/g, ''), item.get_text().split("|")[1], item.get_text().split("|")[2], item.get_text().split("|")[3], item.get_text().split("|")[4], item.get_text().split("|")[5], 'UPDATE');
                        }

                        // Insert Items
                        var masterTableView = $find("<%= rgReceipts.ClientID%>").get_masterTableView();
                        var rgReceipts = $find("<%= rgReceipts.ClientID%>");
                        var dataItemCount = masterTableView.get_dataItems().length;
                        for (var ItemIndex = 0; ItemIndex < dataItemCount; ItemIndex++) {
                            var dataItem = masterTableView.get_dataItems()[ItemIndex];
                            if (dataItem.get_itemIndexHierarchical() < 0) {
                                var rec_Hdr_Id, amount, document_Num, payment_Type, advance_Payment, memo, rep_Loc_Id, rec_Bch_Id, pty_Id;
                                var rec_Hdr_Id_Cell, amount_Cell, document_Num_Cell, payment_Type_Cell, advance_Payment_Cell, memo_Cell, rep_Loc_Id_Cell, rec_Bch_Id_Cell, pty_Id_Cell;
                                amount_Cell = dataItem.get_cell("AMOUNT");
                                amount = rgReceipts.get_batchEditingManager().getCellValue(amount_Cell).replace(/,/g, '');
                                document_Num_Cell = dataItem.get_cell("DOCUMENT_NUM");
                                document_Num = rgReceipts.get_batchEditingManager().getCellValue(document_Num_Cell);
                                payment_Type_Cell = dataItem.get_cell("PAYMENT_TYPE");
                                payment_Type = rgReceipts.get_batchEditingManager().getCellValue(payment_Type_Cell);
                                advance_Payment_Cell = dataItem.get_cell("ADVANCE_PAYMENT");
                                advance_Payment = rgReceipts.get_batchEditingManager().getCellValue(advance_Payment_Cell);
                                if (advance_Payment == true) {
                                    advance_Payment = "Y";
                                }
                                else {
                                    advance_Payment = "N";
                                }
                                memo_Cell = dataItem.get_cell("MEMO");
                                memo = rgReceipts.get_batchEditingManager().getCellValue(memo_Cell).replace(/<|>|&|"|'/g, function (match) { return ReplaceSpecialChars[match] });
                                if (memo == "null") {
                                    memo = "";
                                }
                                rep_Loc_Id_Cell = dataItem.get_cell("REP_LOC_ID");
                                rep_Loc_Id = rgReceipts.get_batchEditingManager().getCellValue(rep_Loc_Id_Cell);
                                AppendReceiptsBatchHdrXML("", amount, document_Num, payment_Type, advance_Payment, memo, rep_Loc_Id, 'INSERT');
                            }
                            else
                                break;
                        }
                    }

                    function AppendReceiptsBatchHdrXML(rec_Hdr_Id, amount, document_Num, payment_Type, advance_Payment, memo, rep_Loc_Id, mode) {
                        ReceiptsBatchHdrXML = ReceiptsBatchHdrXML + "<REC_HDR>";
                        ReceiptsBatchHdrXML = ReceiptsBatchHdrXML + "<REC_HDR_ID>" + rec_Hdr_Id + "</REC_HDR_ID>";
                        ReceiptsBatchHdrXML = ReceiptsBatchHdrXML + "<AMOUNT>" + amount + "</AMOUNT>";
                        ReceiptsBatchHdrXML = ReceiptsBatchHdrXML + "<DOCUMENT_NUM>" + document_Num + "</DOCUMENT_NUM>";
                        ReceiptsBatchHdrXML = ReceiptsBatchHdrXML + "<PAYMENT_TYPE>" + payment_Type + "</PAYMENT_TYPE>";
                        ReceiptsBatchHdrXML = ReceiptsBatchHdrXML + "<ADVANCE_PAYMENT>" + advance_Payment + "</ADVANCE_PAYMENT>";
                        ReceiptsBatchHdrXML = ReceiptsBatchHdrXML + "<MEMO>" + memo + "</MEMO>";
                        ReceiptsBatchHdrXML = ReceiptsBatchHdrXML + "<REP_LOC_ID>" + rep_Loc_Id + "</REP_LOC_ID>";
                        ReceiptsBatchHdrXML = ReceiptsBatchHdrXML + "<REC_BCH_ID>" + document.getElementById("<%= hfReceiptBatchID.ClientID %>").value + "</REC_BCH_ID>";
                        ReceiptsBatchHdrXML = ReceiptsBatchHdrXML + "<MODE>" + mode + "</MODE>"
                        ReceiptsBatchHdrXML = ReceiptsBatchHdrXML + "</REC_HDR>";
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

                    function ibRecSaveChanges_OnClientClick(sender) {
                        if (docNumValProgFlag == "N") {
                            if ($find("<%= rgReceipts.ClientID %>").get_batchEditingManager().get_currentlyEditedRow() != null) {
                                return false;
                            }
                            var rgReceipts = $find("<%= rgReceipts.ClientID%>");
                            if (!rgReceipts.get_batchEditingManager().hasChanges(rgReceipts.get_masterTableView())) {
                                alert("No Changes to save.");
                                return false;
                            }
                            else {
                                FormReceiptsBatchHdrXML();
                                $find("<%= ralpReceipts.ClientID%>").show("<%= tblReceiptsBatches.ClientID%>");
                                PageMethods.InsReceiptBatchHdr("<REC_BCH>" + ReceiptsBatchHdrXML + "</REC_BCH>", InsReceiptBatchHdrSuccess, InsReceiptBatchHdrFailure);
                            }
                        }
                        return false;
                    }


                    function InsReceiptBatchHdrSuccess(result) {
                        if (result.split("|")[0] == "SUCCESS") {
                            ClearBatchEditingChanges($find("<%= rgReceipts.ClientID %>"));
                            BindReceiptsBatchHdr();
                        }
                        else {
                            alert(result.split("|")[1]);
                        }
                        $find("<%= ralpReceipts.ClientID%>").hide("<%= tblReceiptsBatches.ClientID%>");
                        return false;
                    }

                    function InsReceiptBatchHdrFailure(result) {
                        $find("<%= ralpReceipts.ClientID %>").hide("<%= tblReceiptsBatches.ClientID %>");
                        alert(result.get_message());
                    }

                    function ibRecCancelChanges_OnClientClick(sender, args) {
                        if (docNumValProgFlag == "N") {
                            var rgReceipts = $find("<%= rgReceipts.ClientID%>");
                            if (rgReceipts.get_batchEditingManager().hasChanges(rgReceipts.get_masterTableView()) == true) {
                                if (!confirm("There are unsaved changes. Are you sure you want to continue?")) {
                                    return false;
                                }
                                ClearBatchEditingChanges(rgReceipts);
                                DeleteNegativeIndexItem(rgReceipts);
                            }
                            BindReceiptsBatchHdr();
                            return false;
                        }
                    }

                    function ClearBatchEditingChanges(sender) {
                        sender.get_batchEditingManager()._changes = {};
                        $('#' + sender.get_id() + ' td.rgBatchChanged').removeClass('rgBatchChanged')
                        sender.repaint();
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



                    // ------------------------F3 Option -begin ---------------------

                    function rcbGroup_onkeyDown(sender, eve) {
                        if (eve.keyCode == '<%= Resources.ShortCutKeys.CopyField %>') {
                            var masterTableView = $find("<%= rgReceipts.ClientID %>").get_masterTableView();
                            var grp_name, rep_loc_id, rep_loc_code, grp_num, interface_pty_num;

                            if (GetSelectedItem() == false)
                                return false;

                            sender.control.clearSelection();
                            sender.control.get_items().clear();

                            grp_name = masterTableView.getCellByColumnUniqueName(selectedItem, "GRP_ID").children[0].innerHTML.trim();
                            rep_loc_id = masterTableView.getCellByColumnUniqueName(selectedItem, "REP_LOC_ID").children[0].innerHTML.trim();
                            rep_loc_code = masterTableView.getCellByColumnUniqueName(selectedItem, "REP_LOC_CODE").children[0].innerHTML.trim();
                            grp_num = masterTableView.getCellByColumnUniqueName(selectedItem, "GRP_NUM").children[0].innerHTML.trim();
                            interface_pty_num = masterTableView.getCellByColumnUniqueName(selectedItem, "INTERFACE_PTY_NUM").children[0].innerHTML;


                            sender.control.set_text(grp_name);
                            $find(sender.control.get_id().replace("GRP_ID_rcbGroup", "REP_LOC_ID_rtbRepLocID")).set_value(rep_loc_id);
                            $find(sender.control.get_id().replace("GRP_ID_rcbGroup", "REP_LOC_CODE_rtbRepLoc")).set_value(rep_loc_code);
                            $find(sender.control.get_id().replace("GRP_ID_rcbGroup", "INTERFACE_PTY_NUM_rtbInterfacePtyNum")).set_value(interface_pty_num);
                            document.getElementById(sender.control.get_id().replace("GRP_ID_rcbGroup", "GRP_NUM_lblEdGrpNum")).innerHTML = grp_num;
                            eve.preventDefault();
                        }
                    }

                    function GetAddedRecordCount() {
                        var count = 0;
                        var totItemCount = $find("<%= rgReceipts.ClientID %>").get_masterTableView().get_dataItems().length;
                        for (itemIndex = 0; itemIndex < totItemCount; itemIndex++) {
                            if ($find("<%= rgReceipts.ClientID %>").get_masterTableView().get_dataItems()[itemIndex].get_itemIndexHierarchical() < 0)
                                count++;
                            else
                                break;
                        }
                        return count;
                    }

                    function GetSelectedItem() {
                        var masterTableView = $find("<%= rgReceipts.ClientID %>").get_masterTableView();
                        var currentRecIndex = $find("<%= rgReceipts.ClientID %>").get_batchEditingManager().get_currentlyEditedRow().id.split("__")[1];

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

                    function rtbDocNum_onkeyDown(sender, eve) {
                        if (eve.keyCode == '<%= Resources.ShortCutKeys.CopyField %>') {
                            var masterTableView = $find("<%= rgReceipts.ClientID %>").get_masterTableView();
                            var doc_num;

                            if (GetSelectedItem() == false)
                                return false;

                            doc_num = masterTableView.getCellByColumnUniqueName(selectedItem, "DOCUMENT_NUM").children[0].innerHTML.trim();
                            sender.control.set_value(doc_num);
                            eve.preventDefault();
                        }
                    }

                    function rcbPymType_onkeyDown(sender, eve) {
                        if (eve.keyCode == '<%= Resources.ShortCutKeys.CopyField %>') {
                            var masterTableView = $find("<%= rgReceipts.ClientID %>").get_masterTableView();
                            var pay_type;

                            if (GetSelectedItem() == false)
                                return false;

                            pay_type = masterTableView.getCellByColumnUniqueName(selectedItem, "PAYMENT_TYPE").children[0].innerHTML.trim();

                            sender.control.findItemByValue(pay_type).select();
                            eve.preventDefault();
                        }
                    }

                    function rntbAmount_onkeyDown(sender, eve) {
                        if (eve.keyCode == '<%= Resources.ShortCutKeys.CopyField %>') {
                            var masterTableView = $find("<%= rgReceipts.ClientID %>").get_masterTableView();
                            var amount;

                            if (GetSelectedItem() == false)
                                return false;

                            amount = masterTableView.getCellByColumnUniqueName(selectedItem, "AMOUNT").children[0].innerHTML.trim();
                            sender.control.set_value(amount);
                            eve.preventDefault();
                        }
                        else if (eve.keyCode == '<%= Resources.ShortCutKeys.NextField %>') {
                            RecInsert_Click();
                        }
                    }

                    function rtbComment_onkeyDown(sender, eve) {
                        if (eve.keyCode == '<%= Resources.ShortCutKeys.CopyField %>') {
                            var masterTableView = $find("<%= rgReceipts.ClientID %>").get_masterTableView();
                            var memo;

                            if (GetSelectedItem() == false)
                                return false;

                            memo = masterTableView.getCellByColumnUniqueName(selectedItem, "MEMO").children[0].innerHTML.trim();
                            if (memo == "&nbsp;")
                                memo = "";
                            sender.control.set_value(memo);
                            eve.preventDefault();
                        }
                    }

                    function rgReceipts_onkeydown(sender, eve) {
                        if (eve.keyCode == 119) {
                            eve.preventDefault();
                            if (($find("<%= rgReceipts.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgReceipts.ClientID %>").get_masterTableView()) == true)) {
                                alert("Please save or cancel changes.");
                                return false;
                            }
                            if (document.activeElement.className == "rgFilterBox")
                                document.activeElement.blur();

                            setTimeout(function () {
                                BindReceiptsBatchHdr();
                            }, 50);
                        }
                        if (document.getElementById("<%= hfReqContext.ClientID %>").value != "View") {
                            if (eve.keyCode == '<%= Resources.ShortCutKeys.CopyAllField %>') {
                                eve.preventDefault();
                                var masterTableView = $find("<%= rgReceipts.ClientID %>").get_masterTableView();
                                if (masterTableView.get_selectedItems().length == 0) {
                                    alert("Please select a record to copy");
                                    return false;
                                }
                                if (document.activeElement.id.indexOf("rtbDocNum") != -1) {
                                    populateRecFlag = "Y";
                                    document.activeElement.control.blur();
                                    return false;
                                }
                                populateRecFlag = "Y";
                                RecInsert_Click();
                                populateRecFlag = "N";
                            }
                            else if (eve.keyCode == '<%= Resources.ShortCutKeys.AddNewRecord %>') {
                                RecInsert_Click();
                                eve.preventDefault();
                            }
                        }
                    }

                    function RecInsert_Click() {

                        if (document.getElementById("<%= hfValKey.ClientID %>").value == "M") {
                            alert("The receipt month has passed. Can not alter batch");
                            return false;
                        }
                        else if (document.getElementById("<%= hfValKey.ClientID %>").value == "E") {
                            alert("The receipt batch has receipts that are exported to Accounting System. Can not alter batch");
                            return false;
                        }
                        else {
                            if (docNumValProgFlag == "N" && document.getElementById("<%= hfReceiptBatchID.ClientID %>").value != "") {
                                var grid = $find("<%= rgReceipts.ClientID %>");
                                if ($telerik.findElement(grid.get_element(), "lbShowRecFilter").innerHTML.trim() == "Hide Filter") {
                                    alert("Please hide filter");
                                    return false;
                                }
                                grid.get_masterTableView().fireCommand("InitInsert", "");
                            }
                            else if (document.getElementById("<%= hfReceiptBatchID.ClientID %>").value == "") {
                                alert("Please select/add a Receipt Batch");
                            }
                        }
                        return false;
                    }

                    function rbGetRecordReceiptsHeader_OnClientClicking(sender, args) {
                        if (($find("<%= rgReceipts.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgReceipts.ClientID %>").get_masterTableView()) == true)) {
                            alert("Please save or cancel changes.");
                            return false;
                        }
                        if ($find("<%= rgReceipts.ClientID %>").get_masterTableView().get_filterExpressions().toString() == "") {
                            alert("Please enter some filter criteria");
                        }
                        else {
                            BindReceiptsBatchHdr();
                        }
                        return false;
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
            <telerik:RadScriptBlock ID="rsbQueryReceipts" runat="server">
                <script type="text/javascript">

                    //======================= Query receipts Tab Begin====================//

                    function rgQueryReceipts_OnGridCreated(sender, args) {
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
                        var otherCtrlHt = 200;
                        var usableHt = browserWinHeight - otherCtrlHt;

                        if ($find("<%= rgQryReceipts.ClientID %>") != null) {
                            var rgQryReceipts = $find("<%= rgQryReceipts.ClientID %>").GridDataDiv;
                            var dhReceipts = $find("<%= rgQryReceipts.ClientID %>").get_masterTableView().get_element().clientHeight;
                            var ImagesDecidedHt = usableHt * 0.40;

                            if (ImagesDecidedHt > dhReceipts) {
                                rgQryReceipts.style.height = dhReceipts + 17 + "px";
                            }
                            else {
                                rgQryReceipts.style.height = ImagesDecidedHt + "px";
                            }
                        }

                        if ($find("<%= rgAppliedBills.ClientID %>") != null) {
                            var rgAppliedBills = $find("<%= rgAppliedBills.ClientID %>").GridDataDiv;
                            var dhApplied = $find("<%= rgAppliedBills.ClientID %>").get_masterTableView().get_element().clientHeight;
                            var ImagesDecidedHt = usableHt * 0.40;

                            if (ImagesDecidedHt > dhApplied) {
                                rgAppliedBills.style.height = dhApplied + 17 + "px";
                                $find("<%= rgAppliedBills.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                                $find("<%= rgAppliedBills.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                            }
                            else {
                                rgAppliedBills.style.height = ImagesDecidedHt + "px";
                                $find("<%= rgAppliedBills.ClientID %>").GridHeaderDiv.style.marginRight = "17px";
                                $find("<%= rgAppliedBills.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                            }
                        }

                        if ($find("<%= rgQryRecBillDet.ClientID %>") != null) {
                            var rgQryRecBillDet = $find("<%= rgQryRecBillDet.ClientID %>").GridDataDiv;
                            var dhRecBill = $find("<%= rgQryRecBillDet.ClientID %>").get_masterTableView().get_element().clientHeight;
                            var ImagesDecidedHt = usableHt * 0.40;

                            if (ImagesDecidedHt > dhRecBill) {
                                rgQryRecBillDet.style.height = dhRecBill + 17 + "px";
                            }
                            else {
                                rgQryRecBillDet.style.height = ImagesDecidedHt + "px";
                            }
                        }

                        if ($find("<%= rgQryReceiptsList.ClientID %>") != null) {
                            var rgQryReceiptsList = $find("<%= rgQryReceiptsList.ClientID %>").GridDataDiv;
                            var dhRecList = $find("<%= rgQryReceiptsList.ClientID %>").get_masterTableView().get_element().clientHeight;
                            var ImagesDecidedHt = usableHt * 0.40;

                            if (ImagesDecidedHt > dhRecList) {
                                rgQryReceiptsList.style.height = dhRecList + 17 + "px";
                            }
                            else {
                                rgQryReceiptsList.style.height = ImagesDecidedHt + "px";
                            }
                        }
                    }

                    function rgQryReceipts_OnCommand(sender, args) {
                        args.set_cancel(true);
                    }

                    function rgAppliedBills_OnCommand(sender, args) {
                        args.set_cancel(true);
                        if (args.get_commandName() == "Sort" || args.get_commandName() == "Page" || args.get_commandName() == "PageSize") {
                            $find("<%= ralpReceipts.ClientID %>").show("<%= tblQryReceipts.ClientID %>");
                            BindRecordAppliedBills();
                        }
                        return false;
                    }

                    function rgQryRecBillDet_OnCommand(sender, args) {
                        args.set_cancel(true);
                    }

                    function rgQryReceiptsList_OnCommand(sender, args) {
                        args.set_cancel(true);
                        if (args.get_commandName() == "Sort") {
                            if ($find("<%= rwQryReceiptsList.ClientID %>").get_title() == "Reverse Receipts")
                                BindQryRecListGrid("reverse");
                            else if ($find("<%= rwQryReceiptsList.ClientID %>").get_title() == "Unapply Receipts")
                                BindQryRecListGrid("unapply");
                            else
                                BindQryRecListGrid("query");
                        }
                    }

                    function BindRecordQueryReceipts() {
                        $find("<%= ralpReceipts.ClientID %>").show("<%= tblQryReceipts.ClientID %>");
                        var masterTableView = $find("<%=rgQryReceipts.ClientID %>").get_masterTableView();
                        if (document.getElementById("<%= hfQryRecHdrID.ClientID %>").value != "") {
                            PageMethods.GetQueryReceipts(document.getElementById("<%= hfQryRecHdrID.ClientID %>").value, BindQueryReceiptsSuccess, BindQueryReceiptsFailure);
                        }
                        return false;
                    }

                    function BindQueryReceiptsSuccess(result) {
                        var masterTableView = $find("<%= rgQryReceipts.ClientID %>").get_masterTableView();
                        if (result.length > 0) {
                            if (result[0].ErrMsg == "SUCCESS") {
                                masterTableView.set_dataSource(result);
                                masterTableView.clearSelectedItems();
                                masterTableView.dataBind();
                                rgQueryReceipts_OnGridCreated($find("<%= rgQryReceipts.ClientID %>"), '');
                                if (masterTableView.get_selectedItems().length == 0)
                                    masterTableView.selectItem(masterTableView.get_dataItems()[0].get_element());
                            }
                            else {
                                alert(result[0].ErrMsg);
                            }
                        }
                        else {
                            BindEmptyQueryReceipts();
                        }
                        return false;
                    }

                    function BindQueryReceiptsFailure(result) {
                        $find("<%= ralpReceipts.ClientID %>").hide("<%= tblQryReceipts.ClientID %>");
                        alert(result.get_message());
                        return false;
                    }


                    //=====================Bind Applied Bills=============//

                    function BindRecordAppliedBills() {
                        var masterTableView = $find("<%=rgAppliedBills.ClientID %>").get_masterTableView();
                        if (document.getElementById("<%= hfQryRecHdrID.ClientID %>").value != "") {
                            PageMethods.GetAppliedBills(document.getElementById("<%= hfQryRecHdrID.ClientID %>").value, masterTableView.get_currentPageIndex(), masterTableView.get_pageSize(), masterTableView.get_sortExpressions().toString(), masterTableView.get_filterExpressions().toList(), BindAppliedBillsSuccess, BindAppliedBillsFailure);
                        }
                        return false;
                    }

                    function BindAppliedBillsSuccess(result) {
                        var masterTableView = $find("<%= rgAppliedBills.ClientID %>").get_masterTableView();
                        if (result.length > 0) {
                            if (result[0].ErrMsg == "SUCCESS") {
                                masterTableView.set_virtualItemCount(result[0].AppRowCount);
                                masterTableView.set_dataSource(result);
                                masterTableView.clearSelectedItems();
                                masterTableView.dataBind();
                                rgQueryReceipts_OnGridCreated($find("<%= rgAppliedBills.ClientID %>"), '');
                                if (masterTableView.get_selectedItems().length == 0)
                                    masterTableView.selectItem(masterTableView.get_dataItems()[0].get_element());
                            }
                            else {
                                alert(result[0].ErrMsg);
                            }
                        }
                        else {
                            BindEmptyAppliedBills();
                        }
                        $find("<%= ralpReceipts.ClientID %>").hide("<%= tblQryReceipts.ClientID %>");
                        return false;
                    }

                    function BindAppliedBillsFailure(result) {
                        $find("<%= ralpReceipts.ClientID %>").hide("<%= tblQryReceipts.ClientID %>");
                        alert(result.get_message());
                        return false;
                    }

                    function clearFilterAppliedBills() {
                        $find("<%= ralpReceipts.ClientID %>").show("<%= tblQryReceipts.ClientID %>");
                        var rgAppliedBills = $find("<%= rgAppliedBills.ClientID %>");
                        var filterRow = $telerik.$(rgAppliedBills.get_element()).find(".rgFilterRow");

                        rgAppliedBills.get_masterTableView().get_filterExpressions().clear();
                        $telerik.findElement(filterRow[0], "BILL_NUM").value = "";
                        $telerik.findElement(filterRow[0], "BIL_TYP_CODE").value = "";
                        $telerik.findControl(filterRow[0], "BILL_DATE").clear();
                        $telerik.findElement(filterRow[0], "BILL_AMOUNT").value = "";
                        $telerik.findElement(filterRow[0], "APPLIED_AMOUNT").value = "";
                        $telerik.findControl(filterRow[0], "BIL_PERIOD_START_DATE").clear();
                        $telerik.findControl(filterRow[0], "BIL_PERIOD_END_DATE").clear();
                        $telerik.findControl(filterRow[0], "GL_DATE").clear();
                        BindRecordAppliedBills();
                        return false;
                    }

                    function rgAppliedBills_OnRowSelected(sender, args) {
                        BindRecordBillReceipts();
                        return false;
                    }

                    //=====================Bind Bill Application===========//

                    function BindRecordBillReceipts() {
                        $find("<%= ralpReceipts.ClientID %>").show("<%= tblQryReceipts.ClientID %>");
                        var masterTableView = $find("<%=rgQryRecBillDet.ClientID %>").get_masterTableView();
                        if (document.getElementById("<%= hfQryRecHdrID.ClientID %>").value != "") {
                            var BIL_HDR_ID = $find("<%=rgAppliedBills.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("BIL_HDR_ID");
                            if (BIL_HDR_ID == null) {
                                BindEmptyQryRecBillDet();
                            }
                            PageMethods.GetBillReceipts(BIL_HDR_ID, document.getElementById("<%= hfQryRecHdrID.ClientID %>").value, BindBillReceiptsSuccess, BindBillReceiptsFailure);
                        }
                        return false;
                    }

                    function BindBillReceiptsSuccess(result) {
                        var masterTableView = $find("<%= rgQryRecBillDet.ClientID %>").get_masterTableView();
                        if (result.length > 0) {
                            if (result[0].ErrMsg == "SUCCESS") {
                                masterTableView.set_dataSource(result);
                                masterTableView.clearSelectedItems();
                                masterTableView.dataBind();
                                rgQueryReceipts_OnGridCreated($find("<%= rgQryRecBillDet.ClientID %>"), '');
                                if (masterTableView.get_selectedItems().length == 0)
                                    masterTableView.selectItem(masterTableView.get_dataItems()[0].get_element());
                            }
                            else {
                                alert(result[0].ErrMsg);
                            }
                        }
                        else {
                            BindEmptyQryRecBillDet();
                        }
                        $find("<%= ralpReceipts.ClientID %>").hide("<%= tblQryReceipts.ClientID %>");
                        return false;
                    }

                    function BindBillReceiptsFailure(result) {
                        $find("<%= ralpReceipts.ClientID %>").hide("<%= tblQryReceipts.ClientID %>");
                        alert(result.get_message());
                        return false;
                    }
                    //=====================Bind Empty Grids===============//

                    function BindEmptyAppliedBills() {
                        var masterTableView = $find("<%= rgAppliedBills.ClientID %>").get_masterTableView();
                        masterTableView.clearSelectedItems();
                        masterTableView.set_virtualItemCount(0);
                        masterTableView.set_dataSource(new Array());
                        masterTableView.dataBind();
                        rgQueryReceipts_OnGridCreated($find("<%= rgAppliedBills.ClientID %>"), '');
                        BindEmptyQryRecBillDet();
                        return false;
                    }

                    function BindEmptyQryRecBillDet() {
                        var masterTableView = $find("<%= rgQryRecBillDet.ClientID %>").get_masterTableView();
                        masterTableView.clearSelectedItems();
                        masterTableView.set_virtualItemCount(0);
                        masterTableView.set_dataSource(new Array());
                        masterTableView.dataBind();
                        rgQueryReceipts_OnGridCreated($find("<%= rgQryRecBillDet.ClientID %>"), '');
                        return false;
                    }

                    function BindEmptyQueryReceipts() {
                        var masterTableView = $find("<%= rgQryReceipts.ClientID %>").get_masterTableView();
                        masterTableView.clearSelectedItems();
                        masterTableView.set_virtualItemCount(0);
                        masterTableView.set_dataSource(new Array());
                        masterTableView.dataBind();
                        rgQueryReceipts_OnGridCreated($find("<%= rgQryReceipts.ClientID %>"), '');
                        BindEmptyAppliedBills();
                        return false;
                    }


                    function BindEmptyQryReceiptsList() {
                        var masterTableView = $find("<%= rgQryReceiptsList.ClientID %>").get_masterTableView();
                        masterTableView.clearSelectedItems();
                        masterTableView.set_virtualItemCount(0);
                        masterTableView.set_dataSource(new Array());
                        masterTableView.dataBind();
                        rgQueryReceipts_OnGridCreated($find("<%= rgQryReceiptsList.ClientID %>"), '');
                        return false;
                    }

                    //========Search Button Click==============//


                    function ibSearchQryRec_OnClientClick(sender, args) {

                        $find("<%= rtbGrpNumQry.ClientID %>").set_value("");
                        $find("<%= rtbRepLocCodeQry.ClientID %>").set_value("");
                        $find("<%= rtbDocNumQry.ClientID %>").set_value("");
                        $find("<%= rdpRecBchDateQry.ClientID %>").set_selectedDate("");
                        $find("<%= rtbAmountQry.ClientID %>").set_value("");
                        $find("<%= rwQryReceiptsList.ClientID %>").set_title("Query Receipts");
                        $find("<%= rwQryReceiptsList.ClientID %>").show();
                        BindQryRecListGrid("query");
                        $find("<%= rtbGrpNumQry.ClientID %>").focus();
                        return false;
                    }


                    //========Find Button Click==============//

                    function rbFindQryRec_OnClientClicked() {
                        restrictEnterKeyFlag = "Y";
                        if ($find("<%= rwQryReceiptsList.ClientID %>").get_title() == "Reverse Receipts")
                            BindQryRecListGrid("reverse");
                        else if ($find("<%= rwQryReceiptsList.ClientID %>").get_title() == "Unapply Receipts")
                            BindQryRecListGrid("unapply");
                        else
                            BindQryRecListGrid("query");
                    }

                    function rgQryReceiptsList_OnRowSelected(sender, args) {
                        if ($find("<%= rwQryReceiptsList.ClientID %>").get_title() == "Reverse Receipts") {
                            document.getElementById("<%= hfRevRecHdrID.ClientID %>").value = args.get_tableView().get_dataItems()[args.get_itemIndexHierarchical()].get_cell("RecHdrId").innerHTML.trim();
                            $find('rwQryReceiptsList').close();
                            BindRecordReverseReceipts();
                            BindRecordBillsReverse();
                        }

                        else if ($find("<%= rwQryReceiptsList.ClientID %>").get_title() == "Unapply Receipts") {
                            document.getElementById("<%= hfUnappRecHdrID.ClientID %>").value = args.get_tableView().get_dataItems()[args.get_itemIndexHierarchical()].get_cell("RecHdrId").innerHTML.trim();
                            $find('<%= rwQryReceiptsList.ClientID %>').close();
                            $find("<%= rgBillsToUnapp.ClientID %>").clearSelectedItems();
                            BindRecordUnappReceipts();
                            BindRecordUnappBills();
                        }

                        else {
                            document.getElementById("<%= hfQryRecHdrID.ClientID %>").value = args.get_tableView().get_dataItems()[args.get_itemIndexHierarchical()].get_cell("RecHdrId").innerHTML.trim();
                            $find("<%= rwQryReceiptsList.ClientID %>").close();
                            BindRecordQueryReceipts();
                            BindRecordAppliedBills();
                        }
                        Bindemptygrid();
                        return false;
                    }

                    function Bindemptygrid(sender) {
                        var masterTableView = $find("<%= rgQryReceiptsList.ClientID %>").get_masterTableView();
                        masterTableView.set_dataSource(new Array());
                        masterTableView.dataBind();
                    }
                    function rwQryReceiptsList_OnClientClose(sender, args) {
                        Bindemptygrid();
                        return false;
                    }

                    function lbAppBillsFilter_OnClientClick(sender) {
                        if (sender.innerHTML == "Show Filter") {
                            $find("<%= rgAppliedBills.ClientID %>").get_masterTableView().showFilterItem();
                            sender.innerHTML = "Hide Filter";
                            $telerik.findElement($find("<%= rgAppliedBills.ClientID %>").get_element(), "lbClearFilterAppBills").style.display = "";
                        }
                        else {
                            $find("<%= rgAppliedBills.ClientID %>").get_masterTableView().hideFilterItem();
                            sender.innerHTML = "Show Filter";
                            $telerik.findElement($find("<%= rgAppliedBills.ClientID %>").get_element(), "lbClearFilterAppBills").style.display = "none";
                            clearFilterAppliedBills();
                        }
                        return false;
                    }

                    function lbClearFilterAppBills_OnClientClick(sender) {
                        clearFilterAppliedBills();
                        return false;
                    }

                    function ibRefreshButton_OnClientClick(sender) {
                        if ($find("<%= rgAppliedBills.ClientID %>").get_masterTableView().get_dataItems().length > 0) {
                            $find("<%= ralpReceipts.ClientID %>").show("<%= tblQryReceipts.ClientID %>");
                            BindRecordAppliedBills();
                        }
                        else {
                            BindEmptyAppliedBills();
                        }
                        return false;
                    }
                    //==========================Bind Query receipts==============//


                    function BindQryRecListGrid(sender) {
                        var filterCond = "";
                        var masterTableView = $find("<%= rgQryReceiptsList.ClientID %>").get_masterTableView();
                        if ($find("<%= rtbGrpNumQry.ClientID %>").get_value() != "") {
                            filterCond = filterCond + " grp_num like '" + $find("<%= rtbGrpNumQry.ClientID %>").get_value() + "%'";
                        }
                        if ($find("<%= rtbRepLocCodeQry.ClientID %>").get_value() != "") {
                            if (filterCond == "")
                                filterCond = filterCond + " rep_loc_code like '" + $find("<%= rtbRepLocCodeQry.ClientID %>").get_value() + "%'";
                            else
                                filterCond = filterCond + " AND rep_loc_code like '" + $find("<%= rtbRepLocCodeQry.ClientID %>").get_value() + "%'";
                        }
                        if ($find("<%= rtbDocNumQry.ClientID %>").get_value() != "") {
                            if (filterCond == "")
                                filterCond = filterCond + " document_num like '" + $find("<%= rtbDocNumQry.ClientID %>").get_value() + "%'";
                            else
                                filterCond = filterCond + " AND document_num like '" + $find("<%= rtbDocNumQry.ClientID %>").get_value() + "%'";
                        }
                        if ($find("<%= rdpRecBchDateQry.ClientID %>").get_selectedDate() != null) {
                            if (filterCond == "")
                                filterCond = filterCond + " rec_bch_date = '" + $find("<%= rdpRecBchDateQry.ClientID %>").get_selectedDate().format("dd-MMM-yy") + "'";
                            else
                                filterCond = filterCond + " AND rec_bch_date = '" + $find("<%= rdpRecBchDateQry.ClientID %>").get_selectedDate().format("dd-MMM-yy") + "'";
                        }
                        if ($find("<%=rtbAmountQry.ClientID %>").get_value() != "") {
                            if (filterCond == "")
                                filterCond = filterCond + "AMOUNT ='" + $find("<%= rtbAmountQry.ClientID %>").get_value() + "'";
                            else
                                filterCond = filterCond + "AND AMOUNT = '" + $find("<%= rtbAmountQry.ClientID %>").get_value() + "'";
                        }

                        if (filterCond != "") {
                            $find("<%= ralpReceipts.ClientID %>").show("<%= rgQryReceiptsList.ClientID %>");
                            if (sender == "reverse")
                                PageMethods.GetReverseRec(masterTableView.get_sortExpressions().toString(), filterCond, "reverse", GetQryReceiptsSuccess, GetQryReceiptsFailure);
                            else if (sender == "unapply")
                                PageMethods.GetReverseRec(masterTableView.get_sortExpressions().toString(), filterCond, "unapply", GetQryReceiptsSuccess, GetQryReceiptsFailure);
                            else
                                PageMethods.GetQryReceipts(masterTableView.get_sortExpressions().toString(), filterCond, GetQryReceiptsSuccess, GetQryReceiptsFailure);
                        }
                        else {
                            $find("<%= ralpReceipts.ClientID %>").hide("<%= rgQryReceiptsList.ClientID %>");
                            BindlistEmptyGrid();
                        }
                        return false;
                    }

                    function BindlistEmptyGrid() {
                        var masterTableView = $find("<%= rgQryReceiptsList.ClientID %>").get_masterTableView();
                        masterTableView.set_virtualItemCount(0);
                        masterTableView.set_dataSource(new Array());
                        masterTableView.dataBind();
                        return false;
                    }

                    function GetQryReceiptsSuccess(QryRecList) {

                        var rgQryReceiptsList = $find("<%= rgQryReceiptsList.ClientID %>").get_masterTableView();
                        if (QryRecList.length > 0) {
                            if (QryRecList[0].ErrMsg == "SUCCESS") {
                                rgQryReceiptsList.set_dataSource(QryRecList);
                                rgQryReceiptsList.dataBind();
                                rgQryReceiptsList.clearSelectedItems();
                            }
                            else {
                                alert(QryRecList[0].ErrMsg);
                            }
                        }
                        else {
                            BindlistEmptyGrid();
                        }
                        restrictEnterKeyFlag = "N";
                        rgQueryReceipts_OnGridCreated($find("<%= rgQryReceiptsList.ClientID %>"), '');
                        $find("<%= ralpReceipts.ClientID %>").hide("<%= rgQryReceiptsList.ClientID %>");
                        $find("<%= rwQryReceiptsList.ClientID %>").set_height(document.getElementById("<%= tblQryReceiptsList.ClientID %>").clientHeight + 50);
                        return false;
                    }

                    function GetQryReceiptsFailure(result) {
                        $find("<%= ralpReceipts.ClientID %>").hide("<%= rgQryReceiptsList.ClientID %>");
                        restrictEnterKeyFlag = "N";
                        alert(result.get_message());
                    }



                    function lnkGetRecord_OnClientClicking(sender, args) {
                        if ($find("<%= rgAppliedBills.ClientID %>").get_masterTableView().get_filterExpressions().toString() == "") {
                            alert("Please enter some filter criteria");
                        }
                        else {
                            $find("<%= ralpReceipts.ClientID %>").show("<%= tblQryReceipts.ClientID %>");
                            BindRecordAppliedBills();
                        }
                        return false;
                    }

                    function rgAppliedBills_OnKeyDown(sender, event) {
                        if (event.keyCode == 119) {
                            event.preventDefault();
                            if (document.activeElement.className == "riTextBox riFocused riHover")
                                document.activeElement.control.get_element().blur();
                            if (document.activeElement.className == "rgFilterBox")
                                document.activeElement.blur();

                            setTimeout(function () { $telerik.findElement($find("<%= rgAppliedBills.ClientID %>").get_element(), "lnkGetRecord").click(); }, 200);
                        }
                        return false;
                    }

                </script>
            </telerik:RadScriptBlock>
            <telerik:RadScriptBlock ID="rsbQueryBIlls" runat="server">
                <script type="text/javascript">

                    function rgBillReciepts_OnGridCreated(sender, args) {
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
                        var otherCtrlHt = 200;
                        var usableHt = browserWinHeight - otherCtrlHt;
                        if ($find("<%= rgAppliedReceipts.ClientID %>") != null) {
                            var rgAppliedReceipts = $find("<%= rgAppliedReceipts.ClientID %>").GridDataDiv;
                            var dhReceipt = $find("<%= rgAppliedReceipts.ClientID %>").get_masterTableView().get_element().clientHeight;
                            var ImagesDecidedHt = usableHt * 0.40;

                            if (ImagesDecidedHt > dhReceipt) {
                                rgAppliedReceipts.style.height = dhReceipt + 17 + "px";
                                $find("<%= rgAppliedReceipts.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                                $find("<%= rgAppliedReceipts.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                            }
                            else {
                                rgAppliedReceipts.style.height = ImagesDecidedHt + "px";
                                $find("<%= rgAppliedReceipts.ClientID %>").GridHeaderDiv.style.marginRight = "17px";
                                $find("<%= rgAppliedReceipts.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                            }
                        }
                        if ($find("<%= rgQryBilRecDet.ClientID %>") != null) {
                            var rgQryBilRecDet = $find("<%= rgQryBilRecDet.ClientID %>").GridDataDiv;
                            var dhApp = $find("<%= rgQryBilRecDet.ClientID %>").get_masterTableView().get_element().clientHeight;
                            var ImagesDecidedHt = usableHt * 0.40;

                            if (ImagesDecidedHt > dhApp) {
                                rgQryBilRecDet.style.height = dhApp + 17 + "px";
                            }
                            else {
                                rgQryBilRecDet.style.height = ImagesDecidedHt + "px";
                            }
                        }
                    }

                    function rgAppliedReceipts_OnCommand(sender, args) {
                        args.set_cancel(true);
                        if (args.get_commandName() == "Sort") {
                            BindRecordAppliedReceipts();
                        }
                        return false;
                    }

                    function rgQryBilRecDet_OnCommand(sender, args) {
                        args.set_cancel(true);
                    }

                    function BindEmptyQryBilRecDet() {
                        var masterTableView = $find("<%= rgQryBilRecDet.ClientID %>").get_masterTableView();
                        masterTableView.clearSelectedItems();
                        masterTableView.set_virtualItemCount(0);
                        masterTableView.set_dataSource(new Array());
                        masterTableView.dataBind();
                        rgBillReciepts_OnGridCreated($find("<%= rgQryBilRecDet.ClientID %>"), '');
                        return false;
                    }

                    function BindEmptyAppliedReceipts() {
                        var masterTableView = $find("<%= rgAppliedReceipts.ClientID %>").get_masterTableView();
                        masterTableView.clearSelectedItems();
                        masterTableView.set_virtualItemCount(0);
                        masterTableView.set_dataSource(new Array());
                        masterTableView.dataBind();
                        rgBillReciepts_OnGridCreated($find("<%= rgAppliedReceipts.ClientID %>"), '');
                        BindEmptyQryBilRecDet();
                        return false;
                    }


                    //=======================bind Applied Receipts==================//

                    function BindRecordAppliedReceipts() {
                        var masterTableView = $find("<%=rgAppliedReceipts.ClientID %>").get_masterTableView();
                        if (document.getElementById("<%= hfQryBilHdrID.ClientID %>").value != "") {
                            $find("<%= ralpReceipts.ClientID %>").show("<%= tblQryBills.ClientID %>");
                            PageMethods.GetAppliedReceipts(document.getElementById("<%= hfQryBilHdrID.ClientID %>").value, masterTableView.get_currentPageIndex(), masterTableView.get_pageSize(), masterTableView.get_sortExpressions().toString(), masterTableView.get_filterExpressions().toList(), BindAppliedReceiptsSuccess, BindAppliedReceiptsFailure);
                        }
                        return false;
                    }

                    function BindAppliedReceiptsSuccess(result) {
                        var masterTableView = $find("<%= rgAppliedReceipts.ClientID %>").get_masterTableView();
                        if (result.length > 0) {
                            if (result[0].ErrMsg == "SUCCESS") {

                                masterTableView.set_dataSource(result);
                                masterTableView.clearSelectedItems();
                                masterTableView.dataBind();
                                rgBillReciepts_OnGridCreated($find("<%= rgAppliedReceipts.ClientID %>"), '');
                                if (masterTableView.get_selectedItems().length == 0)
                                    masterTableView.selectItem(masterTableView.get_dataItems()[0].get_element());
                            }
                            else {
                                alert(result[0].ErrMsg);
                            }

                        }
                        else {
                            BindEmptyAppliedReceipts();
                        }
                        $find("<%= ralpReceipts.ClientID %>").hide("<%= tblQryBills.ClientID %>");
                        return false;
                    }

                    function BindAppliedReceiptsFailure(result) {
                        $find("<%= ralpReceipts.ClientID %>").hide("<%= tblQryBills.ClientID %>");
                        alert(result.get_message());
                        return false;
                    }

                    function clearFilterAppReceipts() {
                        var rgAppliedReceipts = $find("<%= rgAppliedReceipts.ClientID %>");
                        var filterRow = $telerik.$(rgAppliedReceipts.get_element()).find(".rgFilterRow");
                        rgAppliedReceipts.get_masterTableView().get_filterExpressions().clear();
                        $telerik.findElement(filterRow[0], "DOCUMENT_NUM").value = "";
                        $telerik.findControl(filterRow[0], "REC_BCH_DATE").clear();
                        $telerik.findControl(filterRow[0], "GL_DATE").clear();
                        $telerik.findElement(filterRow[0], "AMOUNT").value = "";
                        $telerik.findElement(filterRow[0], "APPLIED_AMOUNT").value = "";
                        $telerik.findElement(filterRow[0], "PAYMENT_TYPE").value = "";
                        BindRecordAppliedReceipts();
                        return false;
                    }

                    function lbClearFilterAppRec_OnClientClick(sender) {
                        clearFilterAppReceipts();
                        return false;
                    }

                    function rgAppliedReceipts_OnRowSelected(sender, args) {
                        BindRecordBillByDate();
                        return false;
                    }

                    function lnkGetRec_OnClientClicking(sender, args) {
                        if ($find("<%= rgAppliedReceipts.ClientID %>").get_masterTableView().get_filterExpressions().toString() == "") {
                            alert("Please enter some filter criteria");
                        }
                        else {
                            BindRecordAppliedReceipts();
                        }
                        return false;
                    }

                    function rgAppliedReceipts_OnKeyDown(sender, event) {
                        if (event.keyCode == 119) {
                            event.preventDefault();
                            if (document.activeElement.className == "riTextBox riFocused riHover")
                                document.activeElement.control.get_element().blur();
                            if (document.activeElement.className == "rgFilterBox")
                                document.activeElement.blur();

                            setTimeout(function () { $telerik.findElement($find("<%= rgAppliedReceipts.ClientID %>").get_element(), "lnkGetRec").click(); }, 200);
                        }
                        return false;
                    }

                    //=================bind bill By Date=================//

                    function BindRecordBillByDate() {
                        var masterTableView = $find("<%=rgQryBilRecDet.ClientID %>").get_masterTableView();
                        if (document.getElementById("<%= hfQryBilHdrID.ClientID %>").value != "") {
                            var REC_HDR_ID = $find("<%=rgAppliedReceipts.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("REC_HDR_ID");
                            if (REC_HDR_ID == null) {
                                BindEmptyQryBilRecDet();
                                $find("<%= ralpReceipts.ClientID %>").hide("<%= tblQryBills.ClientID %>");
                            }
                            $find("<%= ralpReceipts.ClientID %>").show("<%= tblQryBills.ClientID %>");
                            PageMethods.GetBillByDate(document.getElementById("<%= hfQryBilHdrID.ClientID %>").value, REC_HDR_ID, BindBillByDateSuccess, BindBillByDateFailure);
                        }
                        return false;
                    }

                    function BindBillByDateSuccess(result) {
                        var masterTableView = $find("<%= rgQryBilRecDet.ClientID %>").get_masterTableView();
                        if (result.length > 0) {
                            if (result[0].ErrMsg == "SUCCESS") {
                                masterTableView.set_dataSource(result);
                                masterTableView.clearSelectedItems();
                                masterTableView.dataBind();
                                rgBillReciepts_OnGridCreated($find("<%= rgQryBilRecDet.ClientID %>"), '');
                                if (masterTableView.get_selectedItems().length == 0)
                                    masterTableView.selectItem(masterTableView.get_dataItems()[0].get_element());
                            }
                            else {
                                alert(result[0].ErrMsg);
                            }
                        }
                        else {
                            BindEmptyQryBilRecDet();
                        }
                        rgBillReciepts_OnGridCreated($find("<%= rgQryBilRecDet.ClientID %>"), '');
                        $find("<%= ralpReceipts.ClientID %>").hide("<%= tblQryBills.ClientID %>");
                        return false;
                    }

                    function BindBillByDateFailure(result) {
                        $find("<%= ralpReceipts.ClientID %>").hide("<%= tblQryBills.ClientID %>");
                        alert(result.get_message());
                        return false;
                    }

                    function lbAppRecFilter_OnClientClick(sender) {
                        if (sender.innerHTML == "Show Filter") {
                            $find("<%= rgAppliedReceipts.ClientID %>").get_masterTableView().showFilterItem();
                            sender.innerHTML = "Hide Filter";
                            $telerik.findElement($find("<%= rgAppliedReceipts.ClientID %>").get_element(), "lbClearFilterAppRec").style.display = "";
                        }
                        else {
                            $find("<%= rgAppliedReceipts.ClientID %>").get_masterTableView().hideFilterItem();
                            sender.innerHTML = "Show Filter";
                            $telerik.findElement($find("<%= rgAppliedReceipts.ClientID %>").get_element(), "lbClearFilterAppRec").style.display = "none";
                            clearFilterAppReceipts();
                        }
                        return false;
                    }

                    function BillHdrsViewReturn(bil_hdr_id) {
                        document.getElementById("<%= hfQryBilHdrID.ClientID %>").value = bil_hdr_id;
                        BindQryBillsGrid();
                        BindRecordAppliedReceipts();
                        return false;
                    }

                    function ibRefreshBut_OnClientClick(sender) {
                        if ($find("<%= rgAppliedReceipts.ClientID %>").get_masterTableView().get_dataItems().length > 0) {
                            BindRecordAppliedReceipts();
                        }
                        else {
                            BindEmptyAppliedReceipts();
                        }
                        return false;
                    }
                </script>
            </telerik:RadScriptBlock>
            <telerik:RadScriptBlock ID="rsbunapplyreceipt" runat="server">
                <script type="text/javascript">

                    //==============================unapply receipts code starts================//

                    function rgUnappRec_OnGridCreated(sender, args) {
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
                        var otherCtrlHt = 200;
                        var usableHt = browserWinHeight - otherCtrlHt;
                        if ($find("<%= rgUnappRec.ClientID %>") != null) {
                            var rgUnappRec = $find("<%= rgUnappRec.ClientID %>").GridDataDiv;
                            var dhunapply = $find("<%= rgUnappRec.ClientID %>").get_masterTableView().get_element().clientHeight;
                            var ImagesDecidedHt = usableHt * 0.40;

                            if (ImagesDecidedHt > dhunapply) {
                                rgUnappRec.style.height = dhunapply + 17 + "px";
                            }
                            else {
                                rgUnappRec.style.height = ImagesDecidedHt + "px";
                            }
                        }

                        if ($find("<%= rgBillsToUnapp.ClientID %>") != null) {
                            var rgBillsToUnapp = $find("<%= rgBillsToUnapp.ClientID %>").GridDataDiv;
                            var dhunappbill = $find("<%= rgBillsToUnapp.ClientID %>").get_masterTableView().get_element().clientHeight;
                            var ImagesDecidedHt = usableHt * 0.60;

                            if (ImagesDecidedHt > dhunappbill) {
                                rgBillsToUnapp.style.height = dhunappbill + 17 + "px";
                                $find("<%= rgBillsToUnapp.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                                $find("<%= rgBillsToUnapp.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";

                            }
                            else {
                                rgBillsToUnapp.style.height = ImagesDecidedHt + "px";
                                $find("<%= rgBillsToUnapp.ClientID %>").GridHeaderDiv.style.marginRight = "17px";
                                $find("<%= rgBillsToUnapp.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                            }
                        }
                    }

                    function rgUnappRec_OnCommand(sender, args) {
                        args.set_cancel(true);
                        return false;
                    }


                    function rgBillsToUnapp_OnCommand(sender, args) {
                        args.set_cancel(true);
                        if (args.get_commandName() == "Sort" || args.get_commandName() == "Page" || args.get_commandName() == "PageSize") {
                            BindRecordUnappBills();
                        }
                        return false;
                    }

                    function rbUnappBill_OnClientClicking(sender, args) {


                        var masterTableView = $find("<%= rgBillsToUnapp.ClientID %>").get_masterTableView();
                        var SelectCount = $find("<%= rgBillsToUnapp.ClientID %>").get_masterTableView().get_selectedItems().length;
                        var selBilHdrID = "";

                        if ($find("<%= rgUnappRec.ClientID %>").get_masterTableView().get_dataItems().length == 0) {
                            alert("Please select a Receipt");
                            args.set_cancel(true);
                        }
                        else {
                            if ($find("<%= rgUnappRec.ClientID %>").get_masterTableView().get_dataItems().length == 0) {
                                alert("There is no Applied bill for the selected Receipt");
                                args.set_cancel(true);
                            }
                            else {
                                if (SelectCount == 0) {
                                    alert("Please select a Bill to Unapply");
                                    args.set_cancel(true);
                                }
                                else {
                                    if (confirm("Are you sure you want to Unapply this Bill?") == true) {
                                        $find("<%= ralpReceipts.ClientID %>").show("<%= tblUnappRec.ClientID %>");
                                        // For getting all the bills or the selected bills
                                        if ($telerik.findElement($find("<%= rgBillsToUnapp.ClientID %>").get_element(), "SelSelectCheckBox").checked) {
                                            selBilHdrID = "ALL";
                                        }
                                        else {
                                            for (i = 0; i < SelectCount; i++) {
                                                selBilHdrID = selBilHdrID + "<rec><bil_hdr_id>" + masterTableView.get_selectedItems()[i].getDataKeyValue("BIL_HDR_ID") + "</bil_hdr_id></rec>";
                                            }
                                            if (selBilHdrID != "") {
                                                selBilHdrID = "<bill>" + selBilHdrID + "</bill>"
                                            }
                                        }
                                        PageMethods.RbUnApplyClick(document.getElementById("<%= hfUnappRecHdrID.ClientID %>").value, selBilHdrID, "N", BindRbUnapplyClickSuccess, BindRbUnapplyClickFailure);
                                        args.set_cancel(true);
                                    }
                                }
                            }
                        }

                    }

                    function BindRbUnapplyClickSuccess(result) {
                        $find("<%= ralpReceipts.ClientID %>").hide("<%= tblUnappRec.ClientID %>");
                        if (result == "SUCCESS") {
                            alert("Successfully Unapplied");
                            $find("<%= rgBillsToUnapp.ClientID %>").clearSelectedItems();
                            BindRecordUnappBills();
                        }
                        else if (result == "ALL_BILLS_UNAPPLIED") {
                            alert("Selected bill(s) are already Unapplied");
                            $find("<%= rgBillsToUnapp.ClientID %>").clearSelectedItems();
                            return false;
                        }
                        else if (result == "UNAPPLIED_BILL_EXISTS") {
                            if (!confirm("Some of the selected bills are Unapplied, Are you sure to continue?")) {
                                return false;
                            }
                            else {
                                PageMethods.RbUnApplyClick(document.getElementById("<%= hfUnappRecHdrID.ClientID %>").value, "ALL", "Y", BindRbUnapplyClickSuccess, BindRbUnapplyClickFailure);
                            }
                        }
                        else {
                            alert(result);
                            $find("<%= rgBillsToUnapp.ClientID %>").clearSelectedItems();
                        }
                        return false;
                    }

                    function BindRbUnapplyClickFailure(result) {
                        $find("<%= ralpReceipts.ClientID %>").hide("<%= tblUnappRec.ClientID %>");
                        alert(result.get_message());
                        return false;
                    }


                    function ibUnappRec_OnClientClick(sender, args) {
                        $find("<%= rtbGrpNumQry.ClientID %>").set_value("");
                        $find("<%= rtbRepLocCodeQry.ClientID %>").set_value("");
                        $find("<%= rtbDocNumQry.ClientID %>").set_value("");
                        $find("<%= rdpRecBchDateQry.ClientID %>").set_selectedDate("");
                        $find("<%= rtbAmountQry.ClientID %>").set_value("");
                        $find("<%= rwQryReceiptsList.ClientID %>").set_title("Unapply Receipts");
                        $find("<%= rwQryReceiptsList.ClientID %>").show();
                        BindQryRecListGrid("unapply");
                        $find("<%= rtbGrpNumQry.ClientID %>").focus();
                        return false;
                    }

                    function RestrictEnterKey(sender, args) {
                        if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13)) {
                            args.set_cancel(true);
                        }
                    }

                    //===========empty Grids Unapply Receipts============//

                    function BindEmptyUnapplyReceipts() {
                        var masterTableView = $find("<%= rgUnappRec.ClientID %>").get_masterTableView();
                        masterTableView.clearSelectedItems();
                        masterTableView.set_virtualItemCount(0);
                        masterTableView.set_dataSource(new Array());
                        masterTableView.dataBind();
                        rgUnappRec_OnGridCreated($find("<%= rgUnappRec.ClientID %>"), '');
                        BindEmptyBillsToUnApp();
                        return false;
                    }

                    function BindEmptyBillsToUnApp() {
                        var masterTableView = $find("<%= rgBillsToUnapp.ClientID %>").get_masterTableView();
                        masterTableView.clearSelectedItems();
                        masterTableView.set_virtualItemCount(0);
                        masterTableView.set_dataSource(new Array());
                        masterTableView.dataBind();
                        rgUnappRec_OnGridCreated($find("<%= rgBillsToUnapp.ClientID %>"), '');
                        return false;
                    }


                    //=============================bind  UnApplyReceipts===================//

                    function BindRecordUnappReceipts() {
                        var masterTableView = $find("<%=rgUnappRec.ClientID %>").get_masterTableView();
                        if (document.getElementById("<%= hfUnappRecHdrID.ClientID %>").value != "") {
                            PageMethods.GetUnapplyReceipts(document.getElementById("<%= hfUnappRecHdrID.ClientID %>").value, BindUnappReceiptsSuccess, BindunappReceiptsFailure);
                        }
                        return false;
                    }

                    function BindUnappReceiptsSuccess(result) {
                        var masterTableView = $find("<%= rgUnappRec.ClientID %>").get_masterTableView();
                        if (result.length > 0) {
                            if (result[0].ErrMsg == "SUCCESS") {
                                masterTableView.set_dataSource(result);
                                masterTableView.clearSelectedItems();
                                masterTableView.dataBind();
                                rgUnappRec_OnGridCreated($find("<%= rgUnappRec.ClientID %>"), '');
                                if (masterTableView.get_selectedItems().length == 0)
                                    masterTableView.selectItem(masterTableView.get_dataItems()[0].get_element());
                            }
                            else {
                                alert(result[0].ErrMsg);
                            }

                        }
                        else {
                            BindEmptyUnapplyReceipts();
                        }
                        return false;
                    }

                    function BindunappReceiptsFailure(result) {
                        $find("<%= ralpReceipts.ClientID %>").hide("<%= tblUnappRec.ClientID %>");
                        alert(result.get_message());
                        return false;
                    }


                    //==================Bind UnApp Bills===============//

                    function BindRecordUnappBills() {
                        $find("<%= ralpReceipts.ClientID %>").show("<%= tblUnappRec.ClientID %>");
                        var masterTableView = $find("<%=rgBillsToUnapp.ClientID %>").get_masterTableView();
                        if (document.getElementById("<%= hfUnappRecHdrID.ClientID %>").value != "") {
                            PageMethods.GetUnappBills(document.getElementById("<%= hfUnappRecHdrID.ClientID %>").value, masterTableView.get_currentPageIndex(), masterTableView.get_pageSize(), masterTableView.get_sortExpressions().toString(), masterTableView.get_filterExpressions().toList(), BindUnappBillsSuccess, BindUnappBillsFailure);
                        }
                        return false;
                    }

                    function BindUnappBillsSuccess(result) {
                        var masterTableView = $find("<%= rgBillsToUnapp.ClientID %>").get_masterTableView();
                        if (result.length > 0) {
                            if (result[0].ErrMsg == "SUCCESS") {
                                masterTableView.set_virtualItemCount(result[0].UnAppCnt);
                                masterTableView.set_dataSource(result);
                                masterTableView.dataBind();
                                rgUnappRec_OnGridCreated($find("<%= rgBillsToUnapp.ClientID %>"), '');
                            }
                            else {
                                alert(result[0].ErrMsg);
                            }
                        }
                        else {
                            BindEmptyBillsToUnApp();
                        }
                        $find("<%= ralpReceipts.ClientID %>").hide("<%= tblUnappRec.ClientID %>");
                        return false;
                    }

                    function BindUnappBillsFailure(result) {
                        $find("<%= ralpReceipts.ClientID %>").hide("<%= tblUnappRec.ClientID %>");
                        alert(result.get_message());
                        return false;
                    }


                    function clearFilterUnappBills() {
                        var rgBillsToUnapp = $find("<%= rgBillsToUnapp.ClientID %>");
                        var filterRow = $telerik.$(rgBillsToUnapp.get_element()).find(".rgFilterRow");

                        rgBillsToUnapp.get_masterTableView().get_filterExpressions().clear();
                        $telerik.findElement(filterRow[0], "BILL_NUM").value = "";
                        $telerik.findElement(filterRow[0], "BIL_TYP_CODE").value = "";
                        $telerik.findControl(filterRow[0], "BILL_DATE").clear();
                        $telerik.findElement(filterRow[0], "BILL_AMOUNT").value = "";
                        $telerik.findElement(filterRow[0], "APPLIED_AMT").value = "";
                        $telerik.findControl(filterRow[0], "BIL_PERIOD_START_DATE").clear();
                        $telerik.findControl(filterRow[0], "BILL_PERIOD_END_DATE").clear();
                        $telerik.findControl(filterRow[0], "GL_DATE").clear();
                        BindRecordUnappBills();
                        return false;
                    }

                    function lbUnappBilFilter_OnClientClick(sender) {
                        if (sender.innerHTML == "Show Filter") {
                            $find("<%= rgBillsToUnapp.ClientID %>").get_masterTableView().showFilterItem();
                            sender.innerHTML = "Hide Filter";
                            $telerik.findElement($find("<%= rgBillsToUnapp.ClientID %>").get_element(), "lbClearFilterUnappBil").style.display = "";
                        }
                        else {
                            $find("<%= rgBillsToUnapp.ClientID %>").get_masterTableView().hideFilterItem();
                            sender.innerHTML = "Show Filter";
                            $telerik.findElement($find("<%= rgBillsToUnapp.ClientID %>").get_element(), "lbClearFilterUnappBil").style.display = "none";
                            clearFilterUnappBills();
                        }
                        return false;
                    }

                    function lbClearFilterUnappBil_OnClientClick(sender) {
                        clearFilterUnappBills();
                        return false;
                    }

                    function ibRefButton_OnClientClick(sender) {
                        if ($find("<%= rgBillsToUnapp.ClientID %>").get_masterTableView().get_dataItems().length > 0) {
                            BindRecordUnappBills();
                        }
                        else {
                            BindEmptyBillsToUnApp();
                        }
                        return false;
                    }

                    function lnkGetRecrd_OnClientClicking(sender, args) {
                        if ($find("<%= rgBillsToUnapp.ClientID %>").get_masterTableView().get_filterExpressions().toString() == "") {
                            alert("Please enter some filter criteria");
                        }
                        else {

                            BindRecordUnappBills();
                        }
                        return false;
                    }

                    function rgBillsToUnapp_OnKeyDown(evt) {
                        if (evt.keyCode == 119) {
                            evt.preventDefault();
                            if (document.activeElement.className == "riTextBox riFocused riHover")
                                document.activeElement.control.get_element().blur();
                            if (document.activeElement.className == "rgFilterBox")
                                document.activeElement.blur();
                            setTimeout(function () { $telerik.findElement($find("<%= rgBillsToUnapp.ClientID %>").get_element(), "lnkGetRecrd").click(); }, 200);
                        }
                        return false;
                    }

                    //==============================unapply receipts code ends================//


                </script>
            </telerik:RadScriptBlock>
            <telerik:RadScriptBlock ID="rsbReverseReceipt" runat="server">
                <script type="text/javascript">

                    //------------------------------Reverse receipts code starts--------------//

                    function rgReverseRec_OnGridCreated(sender, args) {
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
                        var otherCtrlHt = 200;
                        var usableHt = browserWinHeight - otherCtrlHt;
                        if ($find("<%= rgReverseRec.ClientID %>") != null) {
                            var rgReverseRec = $find("<%= rgReverseRec.ClientID %>").GridDataDiv;
                            var dhReverse = $find("<%= rgReverseRec.ClientID %>").get_masterTableView().get_element().clientHeight;
                            var ImagesDecidedHt = usableHt * 0.40;

                            if (ImagesDecidedHt > dhReverse) {
                                rgReverseRec.style.height = dhReverse + 17 + "px";
                            }
                            else {
                                rgReverseRec.style.height = ImagesDecidedHt + "px";
                            }
                        }

                        if ($find("<%= rgExpBillApp.ClientID %>") != null) {
                            var rgExpBillApp = $find("<%= rgExpBillApp.ClientID %>").GridDataDiv;
                            var dhExpbill = $find("<%= rgExpBillApp.ClientID %>").get_masterTableView().get_element().clientHeight;
                            var ImagesDecidedHt = usableHt * 0.70;

                            if (ImagesDecidedHt > dhExpbill) {
                                rgExpBillApp.style.height = dhExpbill + 17 + "px";
                                $find("<%= rgExpBillApp.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                                $find("<%= rgExpBillApp.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                            }
                            else {
                                rgExpBillApp.style.height = ImagesDecidedHt + "px";
                                $find("<%= rgExpBillApp.ClientID %>").GridHeaderDiv.style.marginRight = "17px";
                                $find("<%= rgExpBillApp.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                            }
                        }
                    }

                    function rgReverseRec_OnCommand(sender, args) {
                        args.set_cancel(true);
                        return false;
                    }

                    function rgExpBillApp_OnCommand(sender, args) {
                        args.set_cancel(true);
                        if (args.get_commandName() == "Sort" || args.get_commandName() == "Page" || args.get_commandName() == "PageSize") {
                            BindRecordBillsReverse()
                        }
                        return false;
                    }

                    function BindEmptyReverseReceipt() {
                        var masterTableView = $find("<%= rgReverseRec.ClientID %>").get_masterTableView();
                        masterTableView.clearSelectedItems();
                        masterTableView.set_virtualItemCount(0);
                        masterTableView.set_dataSource(new Array());
                        masterTableView.dataBind();
                        rgReverseRec_OnGridCreated($find("<%= rgReverseRec.ClientID %>"), '');
                        BindEmptyBillsReverse();
                        return false;
                    }

                    function BindEmptyBillsReverse() {
                        var masterTableView = $find("<%= rgExpBillApp.ClientID %>").get_masterTableView();
                        masterTableView.clearSelectedItems();
                        masterTableView.set_virtualItemCount(0);
                        masterTableView.set_dataSource(new Array());
                        masterTableView.dataBind();
                        rgReverseRec_OnGridCreated($find("<%= rgExpBillApp.ClientID %>"), '');
                        return false;
                    }

                    function rbReverseRec_OnClientClicking(sender, args) {
                        if (document.getElementById("<%= hfRevRecHdrID.ClientID %>").value != 0) {
                            if (confirm("Are you sure you want to Reverse this receipt?.  Can not undo this operation.") == true) {
                                $find("<%= ralpReceipts.ClientID %>").show("<%= tblReverseRec.ClientID %>");
                                PageMethods.RbReverseClick(document.getElementById("<%= hfRevRecHdrID.ClientID %>").value, BindRbReverseClickSuccess, BindRbReverseClickFailure);
                            }
                            else {
                                args.set_cancel(true);
                            }
                        }
                        else {
                            alert("Please select a Receipt to reverse");
                            args.set_cancel(true);
                        }
                    }

                    function BindRbReverseClickSuccess(result) {
                        $find("<%= ralpReceipts.ClientID %>").hide("<%= tblReverseRec.ClientID %>");
                        alert(result);
                        return false;
                    }

                    function BindRbReverseClickFailure(result) {
                        $find("<%= ralpReceipts.ClientID %>").hide("<%= tblReverseRec.ClientID %>");
                        alert(result.get_message());
                        return false;
                    }

                    function ibReverseRec_OnClientClick(sender, args) {
                        $find("<%= rtbGrpNumQry.ClientID %>").set_value("");
                        $find("<%= rtbRepLocCodeQry.ClientID %>").set_value("");
                        $find("<%= rtbDocNumQry.ClientID %>").set_value("");
                        $find("<%= rdpRecBchDateQry.ClientID %>").set_selectedDate("");
                        $find("<%= rtbAmountQry.ClientID %>").set_value("");
                        $find("<%= rwQryReceiptsList.ClientID %>").set_title("Reverse Receipts");
                        $find("<%= rwQryReceiptsList.ClientID %>").show();
                        BindQryRecListGrid("reverse");
                        $find("<%= rtbGrpNumQry.ClientID %>").focus();
                        return false;
                    }

                    //==========bind reverse receipt==========//

                    function BindRecordReverseReceipts() {

                        var masterTableView = $find("<%=rgReverseRec.ClientID %>").get_masterTableView();
                        if (document.getElementById("<%= hfRevRecHdrID.ClientID %>").value != "") {
                            PageMethods.GetReverseReceipt(document.getElementById("<%= hfRevRecHdrID.ClientID %>").value, BindReverseReceiptSuccess, BindReverseReceiptFailure);
                        }
                        return false;
                    }

                    function BindReverseReceiptSuccess(result) {
                        var masterTableView = $find("<%= rgReverseRec.ClientID %>").get_masterTableView();
                        if (result.length > 0) {
                            if (result[0].ErrMsg == "SUCCESS") {
                                masterTableView.set_dataSource(result);
                                masterTableView.clearSelectedItems();
                                masterTableView.dataBind();
                                rgReverseRec_OnGridCreated($find("<%= rgReverseRec.ClientID %>"), '');
                                if (masterTableView.get_selectedItems().length == 0)
                                    masterTableView.selectItem(masterTableView.get_dataItems()[0].get_element());
                            }
                            else {
                                alert(result[0].ErrMsg);
                            }
                        }
                        else {
                            BindEmptyBillsReverse();
                        }
                        return false;
                    }

                    function BindReverseReceiptFailure(result) {
                        $find("<%= ralpReceipts.ClientID %>").hide("<%= tblReverseRec.ClientID %>");
                        alert(result.get_message());
                        return false;
                    }

                    function BindRecordBillsReverse() {
                        $find("<%= ralpReceipts.ClientID %>").show("<%= tblReverseRec.ClientID %>");
                        var masterTableView = $find("<%=rgExpBillApp.ClientID %>").get_masterTableView();
                        if (document.getElementById("<%= hfRevRecHdrID.ClientID %>").value != "") {

                            PageMethods.GetBillsReverse(document.getElementById("<%= hfRevRecHdrID.ClientID %>").value, masterTableView.get_currentPageIndex(), masterTableView.get_pageSize(), masterTableView.get_sortExpressions().toString(), masterTableView.get_filterExpressions().toList(), BindBillsReverseSuccess, BindBillsReverseFailure);
                        }
                        return false;
                    }

                    function BindBillsReverseSuccess(result) {
                        var masterTableView = $find("<%= rgExpBillApp.ClientID %>").get_masterTableView();
                        if (result.length > 0) {
                            if (result[0].ErrMsg == "SUCCESS") {
                                masterTableView.set_virtualItemCount(result[0].RevRowCount);
                                masterTableView.set_dataSource(result);
                                masterTableView.clearSelectedItems();
                                masterTableView.dataBind();
                                rgReverseRec_OnGridCreated($find("<%= rgExpBillApp.ClientID %>"), '');
                                if (masterTableView.get_selectedItems().length == 0)
                                    masterTableView.selectItem(masterTableView.get_dataItems()[0].get_element());
                            }
                            else {
                                alert(result[0].ErrMsg);
                            }
                        }
                        else {
                            BindEmptyReverseReceipt();
                        }
                        $find("<%= ralpReceipts.ClientID %>").hide("<%= tblReverseRec.ClientID %>");
                        return false;
                    }

                    function BindBillsReverseFailure(result) {
                        $find("<%= ralpReceipts.ClientID %>").hide("<%= tblReverseRec.ClientID %>");
                        alert(result.get_message());
                        return false;
                    }

                    function lbRevRecFilter_OnClientClick(sender) {
                        if (sender.innerHTML == "Show Filter") {
                            $find("<%= rgExpBillApp.ClientID %>").get_masterTableView().showFilterItem();
                            sender.innerHTML = "Hide Filter";
                            $telerik.findElement($find("<%= rgExpBillApp.ClientID %>").get_element(), "lbClearFilterRevRec").style.display = "";
                        }
                        else {

                            $find("<%= rgExpBillApp.ClientID %>").get_masterTableView().hideFilterItem();
                            sender.innerHTML = "Show Filter";
                            $telerik.findElement($find("<%= rgExpBillApp.ClientID %>").get_element(), "lbClearFilterRevRec").style.display = "none";
                            clearFilterBillsReverse();
                        }
                        return false;
                    }

                    function clearFilterBillsReverse() {
                        var rgExpBillApp = $find("<%= rgExpBillApp.ClientID %>");
                        var filterRow = $telerik.$(rgExpBillApp.get_element()).find(".rgFilterRow");

                        rgExpBillApp.get_masterTableView().get_filterExpressions().clear();
                        $telerik.findElement(filterRow[0], "BILL_NUM").value = "";
                        $telerik.findElement(filterRow[0], "BIL_TYP_CODE").value = "";
                        $telerik.findControl(filterRow[0], "BILL_DATE").clear();
                        $telerik.findElement(filterRow[0], "BILL_AMOUNT").value = "";
                        $telerik.findElement(filterRow[0], "APPLIED_AMT").value = "";
                        $telerik.findControl(filterRow[0], "BIL_PERIOD_START_DATE").clear();
                        $telerik.findControl(filterRow[0], "BIL_PERIOD_END_DATE").clear();
                        $telerik.findControl(filterRow[0], "GL_DATE").clear();
                        BindRecordBillsReverse();
                        return false;
                    }

                    function lbClearFilterRevRec_OnClientClick(sender) {
                        clearFilterBillsReverse();
                        return false;
                    }

                    function ibRefrshButton_OnClientClick(sender) {
                        if ($find("<%= rgExpBillApp.ClientID %>").get_masterTableView().get_dataItems().length > 0) {
                            BindRecordBillsReverse();
                        }
                        else {
                            BindEmptyBillsReverse();
                        }
                        return false;
                    }

                    function lnkGetRecd_OnClientClicking(sender, args) {
                        if ($find("<%= rgExpBillApp.ClientID %>").get_masterTableView().get_filterExpressions().toString() == "") {
                            alert("Please enter some filter criteria");
                        }
                        else {
                            BindRecordBillsReverse();
                        }
                        return false;
                    }

                    function rgExpBillApp_OnKeyDown(evt) {
                        if (evt.keyCode == 119) {
                            evt.preventDefault();
                            if (document.activeElement.className == "riTextBox riFocused riHover")
                                document.activeElement.control.get_element().blur();
                            if (document.activeElement.className == "rgFilterBox")
                                document.activeElement.blur();
                            setTimeout(function () { $telerik.findElement($find("<%= rgExpBillApp.ClientID %>").get_element(), "lnkGetRecd").click(); }, 200);
                        }
                        return false;
                    }
                    //------------------------------Reverse receipts code ends--------------//


                </script>
            </telerik:RadScriptBlock>
            <telerik:RadScriptBlock ID="rsbApply" runat="server">
                <script type="text/javascript">
                    var openBilItemIndex;
                    var recOpenAmtBillDet = 0, bilAmt = 0, bilOpenAmt = 0, bilAppAmt = 0;
                    var restrictBillAppAmtValueChangedFlag = "N", restrictRowSelect = "N", restrictOpenBillRowSelect = "N", userSelectedRowFlag = "N", AllowRowSelectFlag = "N";
                    var restrictAppliedAmtValidation = "N"; // Flag to fix validation issue when back button pressed. (It was restricting app amt more than open amt before)
                    var totAppAmt = 0, restrictOpenBillRowDeSelect = "N"//To Restrict rowdeselect clearselecteditems;

                    function rgOpenBills_OnGridCreated(sender, args) {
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
                        var lbOpenBillsFilter = $telerik.findElement($find("<% =rgOpenBills.ClientID %>").get_element(), "lbOpenBillsFilter")

                        var scrollArea = sender.GridDataDiv;
                        var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                        var decideHeight = 360;
                        if (browserWinHeight - decideHeight > dataHeight)
                            scrollArea.style.height = dataHeight + 17 + "px";
                        else {
                            if (lbOpenBillsFilter.innerHTML == "Hide Filter") {
                                scrollArea.style.height = (browserWinHeight - decideHeight - 34) + "px";
                            }
                            else {
                                scrollArea.style.height = browserWinHeight - decideHeight + "px";
                            }
                        }
                    }

                    //============================================= Location ============================================//
                    function rcbAppGroup_OnClientSelectedIndexChanging(sender, args) {
                        if (args.get_item() != null) {
                            args.get_item().set_text(args.get_item().get_attributes().getAttribute("grpnum"));
                        }
                    }

                    function rcbAppGroup_OnClientSelectedIndexChanged(sender, args) {

                        if ($find("<%= rlbBills.ClientID %>").get_items().get_count() != 0 || $find("<%= rlbBillDet.ClientID %>").get_items().get_count() != 0) {
                            alert("Please save or cancel changes.");
                            return false;
                        }
                        if (sender.get_value() != "") {
                            $find("<%= rtbAppName.ClientID %>").set_value(sender.get_selectedItem().get_attributes().getAttribute("name"));
                            $find("<%= rtbAppLocation.ClientID %>").set_value(sender.get_selectedItem().get_attributes().getAttribute("rep_loc_code"));
                            $find("<%= rtbAppDesc.ClientID %>").set_value(sender.get_selectedItem().get_attributes().getAttribute("description"));
                            document.getElementById("<%= hfRepLocID.ClientID %>").value = sender.get_value();
                            document.getElementById("<%= hfRecHdrID.ClientID %>").value = 0;
                            BindOpenReceiptsData();
                            BindOpenBills();
                        }
                    }

                    function rcbAppGroup_OnClientDropDownOpening(sender, args) {
                        if ($find("<%= rlbBills.ClientID %>").get_items().get_count() != 0 || $find("<%= rlbBillDet.ClientID %>").get_items().get_count() != 0) {
                            alert("Please save or cancel changes.");
                            args.set_cancel(true);
                            return false;
                        }
                    }

                    function rcbAppGroup_OnClientDropDownClosed(sender, args) {

                        if (sender.get_value() == "" && document.getElementById("<%= hfRepLocID.ClientID %>").value != "0" && sender.get_text() == "") {
                            $find("<%= rtbAppName.ClientID %>").set_value("");
                            $find("<%= rtbAppLocation.ClientID %>").set_value("");
                            $find("<%= rtbAppDesc.ClientID %>").set_value("");
                            document.getElementById("<%= hfRepLocID.ClientID %>").value = "0";
                            document.getElementById("<%= hfRecHdrID.ClientID %>").value = 0;
                            BindEmptyOpenReceipts();
                            BindEmptyOpenReceiptsData();
                            BindEmptyOpenBills();
                        }
                    }

                    function rgRepLoc_OnCommand(sender, args) {
                        args.set_cancel(true);
                        if (args.get_commandName() == "Sort") {
                            BindRepLocGrid();
                        }
                    }

                    function BindRepLocGrid() {
                        $find("<%= ralpReceipts.ClientID %>").show("<%= rgRepLoc.ClientID %>");
                        var filterCond = "";
                        var masterTableView = $find("<%= rgRepLoc.ClientID %>").get_masterTableView();
                        if ($find("<%= rtbGrpNum.ClientID %>").get_value() != "") {
                            filterCond = filterCond + " AND g.grp_num like '" + $find("<%= rtbGrpNum.ClientID %>").get_value() + "%'";
                        }
                        if ($find("<%= rtbName.ClientID %>").get_value() != "") {
                            filterCond = filterCond + " AND g.name like '" + $find("<%= rtbName.ClientID %>").get_value() + "%'";
                        }
                        if ($find("<%= rtbLocation.ClientID %>").get_value() != "") {
                            filterCond = filterCond + " AND rl.rep_loc_code like '" + $find("<%= rtbLocation.ClientID %>").get_value() + "%'";
                        }
                        if ($find("<%= rtbDescription.ClientID %>").get_value() != "") {
                            filterCond = filterCond + " AND rl.description like '" + $find("<%= rtbDescription.ClientID %>").get_value() + "%'";
                        }
                        PageMethods.GetReportingLocations(masterTableView.get_sortExpressions().toString(), filterCond, GetReportingLocationsSuccess, GetReportingLocationsFailure);
                    }

                    function GetReportingLocationsSuccess(RepLocList) {
                        var rgRepLoc = $find("<%= rgRepLoc.ClientID %>").get_masterTableView();
                        if (RepLocList.length > 0) {
                            if (RepLocList[0].ErrMsg == "SUCCESS") {
                                rgRepLoc.set_dataSource(RepLocList);
                                rgRepLoc.dataBind();
                                $find("<%= rgRepLoc.ClientID %>").clearSelectedItems();
                            }
                            else {
                                alert(RepLocList[0].ErrMsg);
                            }
                        }
                        else {
                            BindEmptyRepLocGrid();
                        }
                        restrictEnterKeyApplyFlag = "N";
                        rgBatches_OnGridCreated($find("<%= rgRepLoc.ClientID %>"), '');
                        $find("<%= ralpReceipts.ClientID %>").hide("<%= rgRepLoc.ClientID %>");
                        $find("<%= rwRepLoc.ClientID %>").set_height(document.getElementById("<%= tblRepLoc.ClientID %>").clientHeight + 50);
                    }

                    function GetReportingLocationsFailure(result) {
                        restrictEnterKeyApplyFlag = "N";
                        alert(result.get_message());
                    }

                    function BindEmptyRepLocGrid() {
                        var rgRepLoc = $find("<%= rgRepLoc.ClientID %>").get_masterTableView();
                        rgRepLoc.clearSelectedItems();
                        rgRepLoc.set_virtualItemCount(0);
                        rgRepLoc.set_dataSource(new Array());
                        rgRepLoc.dataBind();
                        rgBatches_OnGridCreated($find("<%= rgRepLoc.ClientID %>"), '');
                        $find("<%= rwRepLoc.ClientID %>").set_height(document.getElementById("<%= tblRepLoc.ClientID %>").clientHeight + 50);
                    }

                    function rbFindRepLoc_OnClientClicked(sender, args) {
                        restrictEnterKeyApplyFlag = "Y";
                        var rtbGrpNum = $find("<%= rtbGrpNum.ClientID %>").get_value();
                        var rtbName = $find("<%= rtbName.ClientID %>").get_value();
                        var rtbLocation = $find("<%= rtbLocation.ClientID %>").get_value();
                        var rtbDescription = $find("<%= rtbDescription.ClientID %>").get_value();
                        if (rtbGrpNum == "" && rtbName == "" && rtbLocation == "" && rtbDescription == "") {
                            alert("Please enter search condition");
                        }
                        else
                            BindRepLocGrid();
                    }

                    function ibSearchRepLoc_OnClientClick(sender, args) {

                        if ($find("<%= rlbBills.ClientID %>").get_items().get_count() != 0 || $find("<%= rlbBillDet.ClientID %>").get_items().get_count() != 0) {
                            alert("Please save or cancel changes.");
                            return false;
                        }
                        else {
                            $find("<%= rtbGrpNum.ClientID %>").set_value("");
                            $find("<%= rtbName.ClientID %>").set_value("");
                            $find("<%= rtbLocation.ClientID %>").set_value("");
                            $find("<%= rtbDescription.ClientID %>").set_value("");
                            $find("<%= rwRepLoc.ClientID %>").set_title("Reporting Locations");
                            $find("<%= rwRepLoc.ClientID %>").show();
                            BindEmptyRepLocGrid();
                            $find("<%= rtbGrpNum.ClientID %>").focus();
                            return false;
                        }
                        return false;
                    }

                    function rgRepLoc_OnRowSelected(sender, args) {
                        document.getElementById("<%= hfRepLocID.ClientID %>").value = args.get_tableView().get_dataItems()[args.get_itemIndexHierarchical()].get_cell("RepLocID").innerHTML.trim();
                        document.getElementById("<%= hfRecHdrID.ClientID %>").value = 0;
                        $find("<%= rcbAppGroup.ClientID %>").set_text(args.get_tableView().get_dataItems()[args.get_itemIndexHierarchical()].get_cell("GrpNum").innerHTML.trim());
                        $find("<%= rtbAppName.ClientID %>").set_value(args.get_tableView().get_dataItems()[args.get_itemIndexHierarchical()].get_cell("GrpName").innerHTML.trim());
                        $find("<%= rtbAppLocation.ClientID %>").set_value(args.get_tableView().get_dataItems()[args.get_itemIndexHierarchical()].get_cell("RepLocCode").innerHTML.trim());
                        $find("<%= rtbAppDesc.ClientID %>").set_value(args.get_tableView().get_dataItems()[args.get_itemIndexHierarchical()].get_cell("description").innerHTML.trim());
                        $find("<%= rwRepLoc.ClientID %>").close();
                        BindOpenReceiptsData();
                        BindOpenBills();
                    }

                    //====================================================Location End =================================================//

                    //==================================================== Receipts RW=====================================================//

                    function rgOpenReceiptsList_OnCommand(sender, args) {
                        args.set_cancel(true);
                        if (args.get_commandName() == "Sort") {
                            BindOpenReceipts();
                        }
                    }

                    function ibSearchRecHdrs_OnClientClick(sender, args) {

                        if ($find("<%= rlbBills.ClientID %>").get_items().get_count() != 0 || $find("<%= rlbBillDet.ClientID %>").get_items().get_count() != 0) {
                            alert("Please save or cancel changes.");
                            return false;
                        }
                        else {
                            if (document.getElementById("<%= hfRepLocID.ClientID %>").value != "" && document.getElementById("hfRepLocID").value != 0) {
                                var masterTableView = $find("<%= rgOpenReceiptsList.ClientID %>").get_masterTableView();
                                $find("<%= rwOpenReceiptsList.ClientID %>").set_title("Open Receipts");
                                $find("<%= rwOpenReceiptsList.ClientID %>").show();
                                BindOpenReceipts();
                                BindOpenBills();
                            }
                            else
                                alert("Please select a group");
                            return false;
                        }
                    }

                    function BindOpenReceipts() {
                        $find("<%= ralpReceipts.ClientID %>").show("<%= rgOpenReceiptsList.ClientID %>");
                        var rgOpenReceiptsList = $find("<%= rgOpenReceiptsList.ClientID %>").get_masterTableView();
                        if (rgOpenReceiptsList != null) {
                            PageMethods.GetOpenReceipts(document.getElementById("<%= hfRepLocID.ClientID %>").value, rgOpenReceiptsList.get_sortExpressions().toString(), GetOpenReceiptsSuccess, GetOpenReceiptsFailure);
                        }
                    }

                    function GetOpenReceiptsSuccess(OpenRecList) {
                        var rgOpenReceiptsList = $find("<%= rgOpenReceiptsList.ClientID %>").get_masterTableView();
                        if (OpenRecList.length > 0) {
                            if (OpenRecList[0].ErrMsg == "SUCCESS") {
                                rgOpenReceiptsList.set_dataSource(OpenRecList);
                                rgOpenReceiptsList.dataBind();
                                $find("<%= rgOpenReceiptsList.ClientID %>").clearSelectedItems();
                            }
                            else {
                                alert(OpenRecList[0].ErrMsg);
                            }
                        }
                        else {
                            BindEmptyOpenReceipts();
                        }
                        rgBatches_OnGridCreated($find("<%= rgOpenReceiptsList.ClientID %>"), '');
                        $find("<%= ralpReceipts.ClientID %>").hide("<%= rgOpenReceiptsList.ClientID %>");
                        $find("<%= rwOpenReceiptsList.ClientID %>").set_height(document.getElementById("<%= tblOpenReceiptsList.ClientID %>").clientHeight + 50);
                    }

                    function GetOpenReceiptsFailure(result) {
                        $find("<%= ralpReceipts.ClientID %>").hide("<%= rgOpenReceiptsList.ClientID %>");
                        alert(result.get_message());
                    }

                    function BindEmptyOpenReceipts() {
                        var masterTableView = $find("<%= rgOpenReceiptsList.ClientID %>").get_masterTableView();
                        masterTableView.clearSelectedItems();
                        masterTableView.set_virtualItemCount(0);
                        masterTableView.set_dataSource(new Array());
                        masterTableView.dataBind();
                        rgBatches_OnGridCreated($find("<%= rgOpenReceiptsList.ClientID %>"), '');
                        BindEmptyOpenBills();
                        BindEmptyOpenReceiptsData();
                        return false;
                    }

                    function rgOpenReceipts_OnCommand(sender, args) {
                        args.set_cancel(true);
                    }

                    function rgOpenReceiptsList_OnRowSelected(sender, args) {
                        document.getElementById("<%= hfRecHdrID.ClientID %>").value = args.get_tableView().get_dataItems()[args.get_itemIndexHierarchical()].get_cell("RecHdrID").innerHTML.trim();
                        $find("<%= rwOpenReceiptsList.ClientID %>").close();
                        BindOpenReceiptsData();
                    }


                    //============================================= Open Receipts==============================================================//
                    function BindOpenReceiptsData() {
                        $find("<%= ralpReceipts.ClientID %>").show("<%= rpvApply.ClientID %>");
                        var rgOpenReceipts = $find("<%= rgOpenReceipts.ClientID %>").get_masterTableView();
                        if (rgOpenReceipts != null) {
                            PageMethods.GetOpenReceiptsData(document.getElementById("<%= hfRecHdrID.ClientID %>").value, document.getElementById("<%= hfRepLocID.ClientID %>").value, GetOpenReceiptsDataSuccess, GetOpenReceiptsDataFailure);
                        }
                    }

                    function GetOpenReceiptsDataSuccess(OpenRecListData) {
                        var rgOpenReceipts = $find("<%= rgOpenReceipts.ClientID %>").get_masterTableView();
                        if (OpenRecListData.length > 0) {
                            if (OpenRecListData[0].ErrMsg.split("|")[0] == "SUCCESS") {
                                document.getElementById("<%= hfRecHdrID.ClientID %>").value = OpenRecListData[0].ErrMsg.split("|")[1];
                                BindOpenBills();
                                document.getElementById("<%= hfRecOpenAmt.ClientID %>").value = OpenRecListData[0].open_amount; // hfRecOpenAmt - Receipt Open Amount
                                document.getElementById("<%= hfRecAppAmt.ClientID %>").value = OpenRecListData[0].applied_amount; // hfRecAppAmt - Receipt Applied Ammount
                                rgOpenReceipts.set_dataSource(OpenRecListData);
                                rgOpenReceipts.dataBind();
                                $find("<%= rgOpenReceipts.ClientID %>").clearSelectedItems();
                            }
                            else {
                                alert(OpenRecListData[0].ErrMsg);
                            }
                        }
                        else {
                            BindEmptyOpenReceiptsData();
                        }
                        rgBatches_OnGridCreated($find("<%= rgOpenReceipts.ClientID %>"), '');
                        $find("<%= ralpReceipts.ClientID %>").hide("<%= rpvApply.ClientID %>");
                    }

                    function GetOpenReceiptsDataFailure(result) {
                        $find("<%= ralpReceipts.ClientID %>").hide("<%= rpvApply.ClientID %>");
                        alert(result.get_message());
                    }

                    function BindEmptyOpenReceiptsData() {
                        var masterTableView = $find("<%= rgOpenReceipts.ClientID %>").get_masterTableView();
                        masterTableView.clearSelectedItems();
                        masterTableView.set_virtualItemCount(0);
                        masterTableView.set_dataSource(new Array());
                        masterTableView.dataBind();
                        BindEmptyOpenBills();
                        rgBatches_OnGridCreated($find("<%= rgOpenReceipts.ClientID %>"), '');
                        return false;
                    }

                    //======================================================Open Receipts End ====================================================//
                    //======================================================Open Bills ===========================================================//


                    function rgOpenBills_OnRowDataBound(sender, args) {
                        var rgOpenBills = $find("<%= rgOpenBills.ClientID%>");
                        var masterTableView = $find("<%= rgOpenBills.ClientID%>").get_masterTableView();
                        var rowIndex = args.get_item().get_itemIndexHierarchical();
                        if (document.getElementById("<%= hfReqContext.ClientID %>").value == "View") {
                            args.get_item().findControl("rntbAppAmt").disable();
                        }

                        var lblBillNum = args.get_item().findElement("lblBillNum");
                        if (args.get_dataItem()["bill_num"] == null) {
                            lblBillNum.innerHTML = ""
                        }
                        else {
                            lblBillNum.innerHTML = args.get_dataItem()["bill_num"];
                        }

                        var cbflag = args.get_item().findElement("cbflag");
                        if (cbflag != null) {
                            var cons_flag = args.get_dataItem()["cons_flag"];
                            if (cons_flag == "Y")
                                cbflag.checked = true;
                            else
                                cbflag.checked = false;
                        }

                        var hfOpenAmt = args.get_item().findElement("hfOpenAmt");
                        hfOpenAmt.value = args.get_dataItem()["open_amount"];
                        restrictRowSelect = "Y"; // Restrict the OnValuChanged Function
                        var rntbAppAmt = masterTableView.get_dataItems()[rowIndex].findControl("rntbAppAmt");
                        var hfAppAmt = args.get_dataItem()["hfAppAmt"];
                        if (hfAppAmt == 0) {
                            rntbAppAmt.set_value("");
                        }
                        else {
                            rntbAppAmt.set_value(hfAppAmt);
                            restrictOpenBillRowSelect = "Y";  // Restrict open Bills Row Select and Deselect
                            AllowRowSelectFlag = "Y";  // Restrict open Bills Row Deselect in OnRowSelecting for Already Applied Bills                            
                            totAppAmt = parseFloat(totAppAmt) + parseFloat(hfAppAmt);
                            document.getElementById("hfPreAppAmt").value = totAppAmt;
                            masterTableView.selectItem(rowIndex);

                        }
                        restrictOpenBillRowSelect = "N";
                        restrictRowSelect = "N";
                        AllowRowSelectFlag = "N";

                        if (args.get_item().findElement("columnSelectCheckBox") != null) {
                            document.getElementById(args.get_item().findElement("columnSelectCheckBox").id).setAttribute("INDEX", args.get_item().get_itemIndexHierarchical());
                            document.getElementById(args.get_item().findElement("columnSelectCheckBox").id).setAttribute("onclick", "javascript:return columnSelectCheckBox_OnClientClick(this);");
                        }

                        if (args.get_item().findElement("ibSearchBilDet") != null) {
                            document.getElementById(args.get_item().findElement("ibSearchBilDet").id).setAttribute("INDEX", args.get_item().get_itemIndexHierarchical());
                            document.getElementById(args.get_item().findElement("ibSearchBilDet").id).setAttribute("onclick", "javascript:return ibSearchBilDet_OnClientClick(this);");
                        }
                    }

                    function BindOpenBills() {
                        $find("<%= ralpReceipts.ClientID %>").show("<%= tblApply.ClientID %>");
                        totAppAmt = 0;
                        document.getElementById("<%= hfPreAppAmt.ClientID %>").value = 0;
                        var rgOpenBills = $find("<%= rgOpenBills.ClientID %>").get_masterTableView();
                        if (rgOpenBills != null) {
                            PageMethods.GetOpenBills(document.getElementById("<%= hfBillStatID.ClientID %>").value, document.getElementById("<%= hfBillTypID.ClientID %>").value, document.getElementById("<%= hfRecHdrID.ClientID %>").value, document.getElementById("<%= hfRepLocID.ClientID %>").value, rgOpenBills.get_currentPageIndex(), rgOpenBills.get_pageSize(), rgOpenBills.get_sortExpressions().toString(), rgOpenBills.get_filterExpressions().toList(), GetOpenBillsSuccess, GetOpenBillsFailure);
                        }
                    }

                    function GetOpenBillsSuccess(OpenBill) {

                        var rgOpenBills = $find("<%= rgOpenBills.ClientID %>").get_masterTableView();
                        if (OpenBill.length > 0) {
                            if (OpenBill[0].ErrMsg == "SUCCESS") {
                                rgOpenBills.set_virtualItemCount(OpenBill[0].RowCount);
                                restrictOpenBillRowDeSelect = "N";
                                rgOpenBills.clearSelectedItems();
                                restrictOpenBillRowDeSelect = "Y";
                                rgOpenBills.set_dataSource(OpenBill);
                                rgOpenBills.dataBind();
                                rgOpenBills_OnGridCreated($find("<%= rgOpenBills.ClientID %>"), '');
                            }
                            else {
                                alert(OpenBill[0].ErrMsg);
                            }
                        }
                        else {
                            BindEmptyOpenBills();
                        }
                        rgOpenBills_OnGridCreated($find("<%= rgOpenBills.ClientID %>"), '');
                        $find("<%= ralpReceipts.ClientID %>").hide("<%= rpvApply.ClientID %>");
                        $find("<%= ralpReceipts.ClientID %>").hide("<%= tblApply.ClientID %>");
                    }

                    function GetOpenBillsFailure(result) {
                        $find("<%= ralpReceipts.ClientID %>").hide("<%= rpvApply.ClientID %>");
                        $find("<%= ralpReceipts.ClientID %>").hide("<%= tblApply.ClientID %>");
                        alert(result.get_message());
                    }

                    function BindEmptyOpenBills() {

                        var masterTableView = $find("<%= rgOpenBills.ClientID %>").get_masterTableView();
                        restrictOpenBillRowDeSelect = "N";
                        masterTableView.clearSelectedItems();
                        restrictOpenBillRowDeSelect = "Y";
                        masterTableView.set_virtualItemCount(0);
                        masterTableView.set_dataSource(new Array());
                        masterTableView.dataBind();
                        masterTableView.clearSelectedItems();
                        rgOpenBills_OnGridCreated($find("<%= rgOpenBills.ClientID %>"), '');
                        return false;
                    }

                    function rgOpenBills_OnCommand(sender, args) {

                        args.set_cancel(true);
                        if (args.get_commandName() == "Sort" || args.get_commandName() == "Page" || args.get_commandName() == "PageSize") {
                            if ($find("<%= rlbBills.ClientID %>").get_items().get_count() != 0 || $find("<%= rlbBillDet.ClientID %>").get_items().get_count() != 0) {
                                alert("Please save or cancel changes.");
                                return false;
                            }
                            else {
                                BindOpenBills();
                            }
                        }
                    }

                    function lbOpenBillsFilter_OnClientClick(sender) {

                        if (document.getElementById("<%= hfRepLocID.ClientID %>").value == 0) {
                            alert("Please select a group");
                            return false;
                        }

                        if ($find("<%= rlbBills.ClientID %>").get_items().get_count() != 0 || $find("<%= rlbBillDet.ClientID %>").get_items().get_count() != 0) {
                            alert("Please save or cancel changes.");
                            return false;
                        }
                        else {

                            if (sender.innerHTML == "Show Filter") {
                                $find("<%= rgOpenBills.ClientID %>").get_masterTableView().showFilterItem();
                                sender.innerHTML = "Hide Filter";
                                $telerik.findElement($find("<%= rgOpenBills.ClientID %>").get_element(), "lbClearFilterOpenBills").style.display = "";
                            }
                            else {
                                $find("<%= rgOpenBills.ClientID %>").get_masterTableView().hideFilterItem();
                                sender.innerHTML = "Show Filter";
                                $telerik.findElement($find("<%= rgOpenBills.ClientID %>").get_element(), "lbClearFilterOpenBills").style.display = "none";
                                clearFilter();
                            }
                            rgOpenBills_OnGridCreated($find("<%= rgOpenBills.ClientID %>"), '');
                            return false;
                        }
                    }

                    function clearFilter() {
                        var rgOpenBills = $find("<%= rgOpenBills.ClientID %>");
                        var filterRow = $telerik.$(rgOpenBills.get_element()).find(".rgFilterRow");
                        rgOpenBills.get_masterTableView().get_filterExpressions().clear();
                        $telerik.findControl(filterRow[0], "rdpBillDate").value = "";
                        $telerik.findControl(filterRow[0], "rdpBillDate").clear();
                        $telerik.findElement(filterRow[0], "bill_num").value = "";
                        $telerik.findElement(filterRow[0], "amount").value = "";
                        $telerik.findElement(filterRow[0], "rdpGlDate").value = "";
                        $telerik.findControl(filterRow[0], "rdpGlDate").clear();
                        $telerik.findElement(filterRow[0], "open_amount").value = "";
                        $telerik.findElement(filterRow[0], "rdpStartDate").value = "";
                        $telerik.findControl(filterRow[0], "rdpStartDate").clear();
                        $telerik.findElement(filterRow[0], "rdpEndDate").value = "";
                        $telerik.findControl(filterRow[0], "rdpEndDate").clear();
                        $telerik.findElement(filterRow[0], "bil_typ_code").value = "";
                        $telerik.findElement(filterRow[0], "cr_bill_num").value = "";
                        rgOpenBills.get_masterTableView().get_filterExpressions().clear();
                        BindOpenBills();
                        return false;
                    }

                    function lnkGetRecordBills_OnClientClicking(sender, args) {

                        if (document.getElementById("<%= hfRepLocID.ClientID %>").value == 0) {
                            alert("Please select a group.");
                            return false;
                        }
                        if ($find("<%= rlbBills.ClientID %>").get_items().get_count() != 0 || $find("<%= rlbBillDet.ClientID %>").get_items().get_count() != 0) {
                            alert("Please save or cancel changes.");
                            return false;
                        }
                        if ($find("<%= rgOpenBills.ClientID %>").get_masterTableView().get_filterExpressions().toString() == "") {
                            alert("Please enter some filter criteria");
                            return false;
                        }
                        else {
                            BindOpenBills();
                        }
                        return false;
                    }

                    function rgOpenBills_OnkeyDown(sender, event) {

                        if (event.keyCode == 119) {
                            event.preventDefault();

                            if (document.getElementById("<%= hfRepLocID.ClientID %>").value == 0) {
                                alert("Please select a group.");
                                return false;
                            }

                            if (document.activeElement.className == "riTextBox riFocused riHover")
                                document.activeElement.control.get_element().blur();
                            if (document.activeElement.className == "rgFilterBox")
                                document.activeElement.blur();

                            if ($find("<%= rlbBills.ClientID %>").get_items().get_count() != 0 || $find("<%= rlbBillDet.ClientID %>").get_items().get_count() != 0) {
                                alert("Please save or cancel changes.");
                                return false;
                            }
                            setTimeout(function () {
                                if ($find("<%= rgOpenBills.ClientID %>").get_masterTableView().get_filterExpressions().toString() == "") {
                                    alert("Please enter some filter criteria");
                                }
                                else {
                                    BindOpenBills();
                                }

                            }, 50);
                        }
                    }

                    function lbClearFilterOpenBills_OnClientClick(sender) {

                        if ($find("<%= rlbBills.ClientID %>").get_items().get_count() != 0 || $find("<%= rlbBillDet.ClientID %>").get_items().get_count() != 0) {
                            alert("Please save or cancel changes.");
                            return false;
                        }
                        else {
                            clearFilter();
                            return false;
                        }
                    }

                    function imgRefresh_OnClientClick(sender) {
                        if (document.getElementById("<%= hfRepLocID.ClientID %>").value == 0) {
                            alert("Please select a group");
                            return false;
                        }
                        if ($find("<%= rlbBills.ClientID %>").get_items().get_count() != 0 || $find("<%= rlbBillDet.ClientID %>").get_items().get_count() != 0) {
                            alert("Please save or cancel changes.");
                            return false;
                        }
                        else {
                            BindOpenBills();
                            return false;
                        }
                    }


                    function rntbAppAmt_OnValueChanged(sender, args) {
                        if (restrictRowSelect == "N") {
                            //var rowIndex = sender.get_element().parentNode.parentNode.parentNode.rowIndex - 1;
                            var rowIndex = sender.get_element().parentNode.parentNode.parentNode.control.get_itemIndexHierarchical();
                            var masterTableView = $find("<%= rgOpenBills.ClientID %>").get_masterTableView();
                            var bil_hdr_id = masterTableView.get_dataItems()[rowIndex].getDataKeyValue("bil_hdr_id");
                            var rec_hdr_id = document.getElementById("<%= hfRecHdrID.ClientID %>").value;
                            var max_app_amt = parseFloat(masterTableView.getCellByColumnUniqueName(masterTableView.get_dataItems()[rowIndex], "hfMaxAppAmt").innerHTML.replace(/,/g, '')); //hfMaxAppAmt-(Open_amount+applied_amount-reversal_amount)
                            var open_amount = parseFloat(masterTableView.getCellByColumnUniqueName(masterTableView.get_dataItems()[rowIndex], "open_amount").innerHTML.replace(/,/g, '')); //OpenBills - Open_amount
                            var applied_amount = sender.get_value(); //Applied Amount 
                            if (applied_amount == "")
                                applied_amount = 0;
                            applied_amount = parseFloat(applied_amount);
                            if (bil_hdr_id != "" && rec_hdr_id != "") {
                                if (((open_amount > 0 && applied_amount > open_amount) || (open_amount < 0 && applied_amount < open_amount) || (max_app_amt > 0 && (applied_amount > max_app_amt || applied_amount < 0)) || (max_app_amt < 0 && (applied_amount < max_app_amt || applied_amount > 0)) || (max_app_amt == 0 && applied_amount != 0)) && restrictAppliedAmtValidation == "N") {
                                    alert("Please choose an appropriate amount");
                                    masterTableView.deselectItem(rowIndex);
                                    sender.set_value("");
                                }
                                else {
                                    if (applied_amount != 0) {
                                        if (restrictBillAppAmtValueChangedFlag == "N") { // restrict to add applied amt from Bill Details in the Open Bill Details(listBox)
                                            StoreBills(open_amount + "|" + applied_amount, bil_hdr_id);
                                            var rlbBillDet = $find("<%= rlbBillDet.ClientID %>");
                                            var itemCount = rlbBillDet.get_items().get_count();
                                            for (count = 0; count < itemCount; count++) {
                                                var item = rlbBillDet.get_items()._array[0];
                                                if (item.get_text().split("|")[0] == bil_hdr_id) {
                                                    rlbBillDet.trackChanges();
                                                    rlbBillDet.get_items().remove(item);
                                                    rlbBillDet.commitChanges();
                                                }
                                            }
                                        }
                                        userSelectedRowFlag = "Y";
                                        masterTableView.selectItem(rowIndex);
                                        var hfOpenAmt = masterTableView.get_dataItems()[rowIndex].findElement("hfOpenAmt").value;
                                        hfOpenAmt = hfOpenAmt.replace(/,/g, '');
                                        var hfAppAmt = parseFloat(masterTableView.getCellByColumnUniqueName(masterTableView.get_dataItems()[rowIndex], "hfAppAmt").innerHTML.replace(/,/g, ''));
                                        if (hfAppAmt == "")
                                            hfAppAmt = 0;
                                        masterTableView.getCellByColumnUniqueName(masterTableView.get_dataItems()[rowIndex], "open_amount").innerHTML = (RoundNum(parseFloat(hfOpenAmt) + parseFloat(hfAppAmt) - parseFloat(applied_amount), 2)).toString().replace(/\B(?=(\d{3})+(?!\d))/g, ",");
                                    }
                                    else {
                                        masterTableView.deselectItem(rowIndex);
                                        var rlbBillDet = $find("<%= rlbBillDet.ClientID %>");
                                        var itemCount = rlbBillDet.get_items().get_count();
                                        for (count = 0; count < itemCount; count++) {
                                            var item = rlbBillDet.get_items()._array[0];
                                            if (item.get_text().split("|")[0] == bil_hdr_id) {
                                                rlbBillDet.trackChanges();
                                                rlbBillDet.get_items().remove(item);
                                                rlbBillDet.commitChanges();
                                            }
                                        }
                                    }
                                }
                            }
                            else {
                                alert("Please select a Receipt and a Bill");
                            }
                            calculateTotBillAppAmt();
                            restrictBillAppAmtValueChangedFlag = "N";
                            restrictAppliedAmtValidation = "N";
                        }
                    }

                    function calculateTotBillAppAmt() { // Open Bill Applied Amt Calculation

                        var masterTableView = $find("<%= rgOpenBills.ClientID %>").get_masterTableView();
                        var recMasterTableView = $find("<%= rgOpenReceipts.ClientID %>").get_masterTableView();
                        var openAmt = recMasterTableView.getCellByColumnUniqueName(recMasterTableView.get_dataItems()[0], "open_amount");
                        var itemCount = masterTableView.get_dataItems().length;
                        var sumAppAmt = 0;
                        for (itemIndex = 0; itemIndex < itemCount; itemIndex++) {
                            if (masterTableView.get_dataItems()[itemIndex].get_selected() == true) {    // if the row selected in open bills
                                var rntbAppAmt = masterTableView.get_dataItems()[itemIndex].findControl("rntbAppAmt").get_value();  // Calculate the Applied amount of open receipts based on row selected in the open bills.
                                if (rntbAppAmt == "")
                                    rntbAppAmt = 0;
                                sumAppAmt = RoundNum(parseFloat(sumAppAmt) + parseFloat(rntbAppAmt), 2);
                            }
                        }
                        var hfRecOpenAmt = RoundNum(document.getElementById("<%= hfRecOpenAmt.ClientID %>").value.replace(/,/g, ''), 2); // Receipt - OpenAmount
                        var hfPreAppAmt = RoundNum(document.getElementById("<%= hfPreAppAmt.ClientID %>").value.replace(/,/g, ''), 2); // Previously Applied Amount for the receipt
                        var hfRecAppAmt = RoundNum(document.getElementById("<%= hfRecAppAmt.ClientID %>").value.replace(/,/g, ''), 2);
                        sumAppAmt = RoundNum(sumAppAmt, 2);
                        recMasterTableView.getCellByColumnUniqueName(recMasterTableView.get_dataItems()[0], "applied_amount").innerHTML = RoundNum(parseFloat(hfRecAppAmt) + parseFloat(sumAppAmt) - parseFloat(hfPreAppAmt), 2).toString().replace(/\B(?=(\d{3})+(?!\d))/g, ","); // Calculate and assign the Open Receipts Applied amount based on the amount applied in the open bills.                    
                        openAmt.innerHTML = RoundNum(parseFloat(hfRecOpenAmt) - parseFloat(sumAppAmt) + parseFloat(hfPreAppAmt), 2).toString().replace(/\B(?=(\d{3})+(?!\d))/g, ","); // Calculate and assign the Open Receipts Open amount based on the amount applied in the open bills.
                    }

                    function columnSelectCheckBox_OnClientClick(sender, args) {
                        userSelectedRowFlag = "Y";
                    }

                    function rgOpenBills_OnRowSelecting(sender, args) {
                        var masterTableView = $find("<%= rgOpenReceipts.ClientID %>").get_masterTableView();
                        var billsMasterTableView = sender.get_masterTableView();
                        if (masterTableView.length > 0) {
                            var openAmount = masterTableView.getCellByColumnUniqueName(masterTableView.get_dataItems()[0], "open_amount").innerHTML;
                        }
                        var bil_open_amount = (billsMasterTableView.getCellByColumnUniqueName(billsMasterTableView.get_dataItems()[args.get_itemIndexHierarchical()], "open_amount").innerHTML).replace(/,/g, '');
                        if ((parseFloat(openAmount) == "0" && userSelectedRowFlag == "N") || (parseFloat(bil_open_amount) == "0" && userSelectedRowFlag == "N" && AllowRowSelectFlag == "N"))
                            args.set_cancel(true);
                        else
                            userSelectedRowFlag = "N";
                    }

                    function rgOpenBills_OnRowSelected(sender, args) {

                        userSelectedRowFlag = "N";
                        if (restrictOpenBillRowSelect == "N") {              // Restrict Row Deselect for already applied bill.
                            var masterTableView = sender.get_masterTableView();
                            var open_amount = (masterTableView.getCellByColumnUniqueName(masterTableView.get_dataItems()[args.get_itemIndexHierarchical()], "open_amount").innerHTML).replace(/,/g, ''); // OpenBills - Open_amount
                            var applied_amount = masterTableView.get_dataItems()[args.get_itemIndexHierarchical()].findControl("rntbAppAmt").get_value();
                            var bil_hdr_id = sender.get_masterTableView().get_dataItems()[args.get_itemIndexHierarchical()].getDataKeyValue("bil_hdr_id");
                            var rec_hdr_id = document.getElementById("<%= hfRecHdrID.ClientID %>").value;

                            if (open_amount == "")
                                open_amount = 0;
                            if (applied_amount == "")
                                applied_amount = 0;

                            if (bil_hdr_id == "" || bil_hdr_id == "0" || rec_hdr_id == "" || rec_hdr_id == "0") {
                                alert("Please select a receipt and a bill");
                                sender.get_masterTableView().deselectItem(args.get_itemIndexHierarchical());
                                return false;
                            }
                            else {
                                if (open_amount != 0 && applied_amount == 0) {
                                    masterTableView.get_dataItems()[args.get_itemIndexHierarchical()].findControl("rntbAppAmt").set_value(open_amount);
                                }

                                if (open_amount == 0) {
                                    alert("The bill does not have any open amount");
                                    sender.get_masterTableView().deselectItem(args.get_itemIndexHierarchical());
                                    return false;
                                }
                            }
                        }
                    }

                    function rgOpenBills_OnRowDeselected(sender, args) {
                        if (restrictOpenBillRowDeSelect == "Y") {
                            userSelectedRowFlag = "N";
                            var masterTableView = sender.get_masterTableView();
                            var bil_hdr_id = sender.get_masterTableView().get_dataItems()[args.get_itemIndexHierarchical()].getDataKeyValue("bil_hdr_id");
                            var rec_hdr_id = document.getElementById("<%= hfRecHdrID.ClientID %>").value;
                            var open_amt = masterTableView.getCellByColumnUniqueName(masterTableView.get_dataItems()[args.get_itemIndexHierarchical()], "open_amount");
                            if (bil_hdr_id == "" || bil_hdr_id == "0" || rec_hdr_id == "" || rec_hdr_id == "0") {
                                return false;
                            }
                            else {
                                var hfOpenAmt = masterTableView.get_dataItems()[args.get_itemIndexHierarchical()].findElement("hfOpenAmt").value; // hfOpenAmt- OpenBills(Open_amount)
                                hfOpenAmt = hfOpenAmt.replace(/,/g, '');
                                masterTableView.get_dataItems()[args.get_itemIndexHierarchical()].findControl("rntbAppAmt").set_value("");
                                var hfAppAmt = masterTableView.getCellByColumnUniqueName(masterTableView.get_dataItems()[args.get_itemIndexHierarchical()], "hfAppAmt").innerHTML;  //hfAppAmt - (applied_amount - reversal_amount)                 
                                if (hfAppAmt == "")
                                    hfAppAmt = 0;
                                open_amt.innerHTML = (RoundNum(parseFloat(hfOpenAmt) + parseFloat(hfAppAmt), 2)).toString().replace(/\B(?=(\d{3})+(?!\d))/g, ","); // Calculate open amount for open bills based on the row deselected 
                                if (hfAppAmt != 0)
                                    StoreBills(open_amt.innerHTML + "|" + "", bil_hdr_id);
                                else
                                    StoreBills(open_amt.innerHTML + "|" + "remove", bil_hdr_id);
                            }
                        }
                    }

                    //=========================================================Open Bills End=================================================//
                    //=========================================================Detail Bill==============================================//

                    function ibSearchBilDet_OnClientClick(sender, args) { // Search Option for Detail Bills
                        var billNum, billDate, glDate, docNum, chkAmount;
                        var masterTableView = $find("<%= rgOpenBills.ClientID %>").get_masterTableView();
                        openBilItemIndex = masterTableView.get_dataItems()[sender.getAttribute("INDEX")].get_itemIndexHierarchical();

                        recOpenAmtBillDet = ($find("<%= rgOpenReceipts.ClientID %>").get_masterTableView().getCellByColumnUniqueName($find("<%= rgOpenReceipts.ClientID %>").get_masterTableView().get_dataItems()[0], "open_amount").innerHTML).replace(/,/g, ''); //Openreceipts Openamount
                        bilAmt = masterTableView.getCellByColumnUniqueName(masterTableView.get_dataItems()[openBilItemIndex], "amount").innerHTML.trim(); // OpenBills Amount                  
                        bilOpenAmt = masterTableView.get_dataItems()[openBilItemIndex].findElement("hfOpenAmt").value; // OpenBills Open Amount
                        bilOpenAmt = bilOpenAmt.replace(/,/g, '');
                        bilAppAmt = masterTableView.getCellByColumnUniqueName(masterTableView.get_dataItems()[openBilItemIndex], "hfAppAmt").innerHTML.trim(); // hfAppAmt (applied_amt - reversal_amt)

                        billNum = masterTableView.get_dataItems()[openBilItemIndex].findElement("lblBillNum").innerHTML.trim();
                        billDate = masterTableView.getCellByColumnUniqueName(masterTableView.get_dataItems()[openBilItemIndex], "bill_date").innerHTML;
                        glDate = masterTableView.getCellByColumnUniqueName(masterTableView.get_dataItems()[openBilItemIndex], "gl_date").innerHTML;
                        docNum = $find("<%= rgOpenReceipts.ClientID %>").get_masterTableView().getCellByColumnUniqueName($find("<%= rgOpenReceipts.ClientID %>").get_masterTableView().get_dataItems()[0], "document_num").innerHTML;
                        chkAmount = $find("<%= rgOpenReceipts.ClientID %>").get_masterTableView().getCellByColumnUniqueName($find("<%= rgOpenReceipts.ClientID %>").get_masterTableView().get_dataItems()[0], "amount").innerHTML;

                        $find("<%= rwBillDetails.ClientID %>").set_title("Bill# " + billNum + " dated " + billDate + " GL Date " + glDate + " - CHECK# " + docNum + " for $" + chkAmount);
                        $find("<%= rwBillDetails.ClientID %>").show();
                        ClearBillDetailsFilter();
                        BindBillDetailsData();
                        return false;
                    }

                    function ClearBillDetailsFilter() {
                        var grid = $find("<%= rgBillDetails.ClientID %>");
                        var filterRow = $telerik.$(grid.get_element()).find(".rgFilterRow");

                        var fidSSN = $telerik.findElement(filterRow[0], "fid_ssn");
                        var bilAmt = $telerik.findElement(filterRow[0], "bil_amt");
                        var openAmt = $telerik.findElement(filterRow[0], "open_amt");
                        var ptyName = $telerik.findElement(filterRow[0], "pty_name");
                        var feeCode = $telerik.findElement(filterRow[0], "fee_code");

                        grid.get_masterTableView().get_filterExpressions().clear();

                        fidSSN.value = "";
                        bilAmt.value = "";
                        openAmt.value = "";
                        ptyName.value = "";
                        feeCode.value = "";
                    }

                    function AssignBillDetailDefaultFilterFunction() {
                        var filterRow = $telerik.$($find("<%= rgBillDetails.ClientID %>").get_element()).find(".rgFilterRow");
                        var fidSSN = $telerik.findElement(filterRow[0], "fid_ssn");
                        var bilAmt = $telerik.findElement(filterRow[0], "bil_amt");
                        var openAmt = $telerik.findElement(filterRow[0], "open_amt");
                        var ptyName = $telerik.findElement(filterRow[0], "pty_name");
                        var feeCode = $telerik.findElement(filterRow[0], "fee_code");

                        var masterTableView = $find("<%= rgBillDetails.ClientID %>").get_masterTableView();

                        if (fidSSN.value == "")
                            masterTableView.getColumnByUniqueName("fid_ssn").set_filterFunction("StartsWith");
                        if (bilAmt.value == "")
                            masterTableView.getColumnByUniqueName("bil_amt").set_filterFunction("EqualTo");
                        if (openAmt.value == "")
                            masterTableView.getColumnByUniqueName("open_amt").set_filterFunction("EqualTo");
                        if (ptyName.value == "")
                            masterTableView.getColumnByUniqueName("pty_name").set_filterFunction("StartsWith");
                        if (feeCode.value == "")
                            masterTableView.getColumnByUniqueName("fee_code").set_filterFunction("StartsWith");
                    }

                    function BindBillDetailsData() {
                        var masterTableView = $find("<%= rgBillDetails.ClientID %>").get_masterTableView();
                        var bil_hdr_id = $find("<%= rgOpenBills.ClientID %>").get_masterTableView().get_dataItems()[openBilItemIndex].getDataKeyValue("bil_hdr_id");
                        $find("<%= ralpReceipts.ClientID %>").show("<%= rgBillDetails.ClientID %>");
                        PageMethods.GetBillDetails(document.getElementById("<%= hfRecHdrId.ClientID %>").value, bil_hdr_id, masterTableView.get_currentPageIndex(), masterTableView.get_pageSize(), masterTableView.get_sortExpressions().toString(), masterTableView.get_filterExpressions().toList(), GetBillDetailsSuccess, GetBillDetailsFailure);
                    }

                    function GetBillDetailsSuccess(BilDetList) {
                        var rgBillDetails = $find("<%= rgBillDetails.ClientID %>").get_masterTableView();
                        if (BilDetList.length > 0) {
                            if (BilDetList[0].ErrMsg == "SUCCESS") {
                                $find("<%= rgBillDetails.ClientID %>").clearSelectedItems();
                                rgBillDetails.set_virtualItemCount(BilDetList[0].RowCount);
                                rgBillDetails.set_dataSource(BilDetList);
                                rgBillDetails.dataBind();
                                AssignBillDetailDefaultFilterFunction();
                                CalculateTotalBillDet();
                            }
                            else {
                                alert(BilDetList[0].ErrMsg);
                            }
                        }
                        else {
                            BindEmptyBillDetailsData();
                            $find("<%= rntbSumBilAmt.ClientID %>").set_value("");
                            $find("<%= rntbSumOpenAmt.ClientID %>").set_value("");
                            $find("<%= rntbSumAppAmt.ClientID %>").set_value("");
                        }
                        rgBillDetails_OnGridCreated($find("<%= rgBillDetails.ClientID %>"), '');
                        $find("<%= ralpReceipts.ClientID %>").hide("<%= rgBillDetails.ClientID %>");
                        $find("<%= rwBillDetails.ClientID %>").set_height(document.getElementById("<%= tblBillDetails.ClientID %>").clientHeight + 50);
                    }

                    function GetBillDetailsFailure(result) {
                        $find("<%= ralpReceipts.ClientID %>").hide("<%= rgBillDetails.ClientID %>");
                        alert(result.get_message());
                    }

                    function BindEmptyBillDetailsData() {
                        var masterTableView = $find("<%= rgBillDetails.ClientID %>").get_masterTableView();
                        masterTableView.clearSelectedItems();
                        masterTableView.set_virtualItemCount(0);
                        masterTableView.set_dataSource(new Array());
                        masterTableView.dataBind();
                        rgBillDetails_OnGridCreated($find("<%= rgBillDetails.ClientID %>"), '');
                        return false;
                    }

                    function rgBillDetails_OnGridCreated(sender, args) {
                        var scrollArea = sender.GridDataDiv;
                        var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                        var decideHeight = 300;
                        if (decideHeight > dataHeight)
                            scrollArea.style.height = dataHeight + 17 + "px";
                        else
                            scrollArea.style.height = decideHeight + "px";
                    }

                    function rgBillDetails_OnCommand(sender, args) {
                        var tableView = $find("<%= rgBillDetails.ClientID %>").get_masterTableView();
                        var rowCount = tableView.get_dataItems().length;

                        for (count = 0; count < rowCount; count++) {        // check whether any changes in the current page of Detail Bill(Rad Window)
                            row = tableView.get_dataItems()[count];
                            var app_amt = tableView.get_dataItems()[count].findControl("rntbDetAppAmt").get_value();
                            var hfDetAppAmt = tableView.get_dataItems()[count].findElement("hfDetAppAmt").value;
                            if (hfDetAppAmt != "")
                                hfDetAppAmt = parseFloat(hfDetAppAmt);
                            if (hfDetAppAmt != app_amt) {
                                if (confirm("There are unsaved changes. Are you sure you want to continue?") == false) {
                                    args.set_cancel(true);
                                    return false;
                                }
                                else
                                    break;
                            }
                        }
                        args.set_cancel(true);
                        BindBillDetailsData();
                    }

                    function CalculateTotalBillDet() {  // Calculate the open bill detail calculation                        
                        var sumWithPreAppAmt = 0;
                        var tableView = $find("<%= rgBillDetails.ClientID %>").get_masterTableView();
                        var rowCount = tableView.get_dataItems().length;
                        for (count = 0; count < rowCount; count++) {
                            var row = tableView.get_dataItems()[count];
                            var app_amt = tableView.get_dataItems()[count].findControl("rntbDetAppAmt").get_value();
                            var hfDetAppAmt = tableView.get_dataItems()[count].findElement("hfDetAppAmt").value;
                            if (app_amt == "")
                                app_amt = 0;
                            if (hfDetAppAmt == "")
                                hfDetAppAmt = 0;
                            if (app_amt != parseFloat(hfDetAppAmt))
                                sumWithPreAppAmt = RoundNum(parseFloat(sumWithPreAppAmt) + parseFloat(app_amt) - parseFloat(hfDetAppAmt), 2);   // To add 
                        }
                        if (bilOpenAmt == "")
                            bilOpenAmt = 0;
                        if (bilAppAmt == "")
                            bilAppAmt = 0;
                        $find("<%= rntbSumBilAmt.ClientID %>").set_value(bilAmt);  // Bill Detail - Total Bill Amount 
                        $find("<%= rntbSumOpenAmt.ClientID %>").set_value(bilOpenAmt - parseFloat(sumWithPreAppAmt)); // Bill Detail - Total Open Amount
                        $find("<%= rntbSumAppAmt.ClientID %>").set_value(parseFloat(bilAppAmt) + parseFloat(sumWithPreAppAmt)); // Bill Detail - Total Applied Amount
                        var rec_open_amt = $find("<%= rgOpenReceipts.ClientID %>").get_masterTableView().getCellByColumnUniqueName($find("<%= rgOpenReceipts.ClientID %>").get_masterTableView().get_dataItems()[0], "open_amount");
                        rec_open_amt.innerHTML = (RoundNum(parseFloat(recOpenAmtBillDet) - parseFloat(sumWithPreAppAmt), 2)).toString().replace(/\B(?=(\d{3})+(?!\d))/g, ","); // calculate open receipts open amount
                    }

                    function rgBillDetails_OnRowSelected(sender, args) {  // Detailed Bill OnRowSelected Validation                        
                        var masterTableView = sender.get_masterTableView();
                        var bil_hdr_id = masterTableView.getCellByColumnUniqueName(masterTableView.get_dataItems()[args.get_itemIndexHierarchical()], "bil_hdr_id").innerHTML;
                        var rec_hdr_id = document.getElementById("<%= hfRecHdrID.ClientID %>").value;
                        var rec_open_amt = ($find("<%= rgOpenReceipts.ClientID %>").get_masterTableView().getCellByColumnUniqueName($find("<%= rgOpenReceipts.ClientID %>").get_masterTableView().get_dataItems()[0], "open_amount").innerHTML).replace(/,/g, ''); // Receipts OpenAmount
                        var bil_det_open_amt = (masterTableView.getCellByColumnUniqueName(masterTableView.get_dataItems()[args.get_itemIndexHierarchical()], "open_amt").innerHTML).replace(/,/g, '');
                        var bil_det_app_amt = masterTableView.get_dataItems()[args.get_itemIndexHierarchical()].findControl("rntbDetAppAmt").get_value();
                        var l_app_amt = 0;
                        if (bil_hdr_id == "" || bil_hdr_id == "0" || rec_hdr_id == "" || rec_hdr_id == "0") {
                            alert("Please select a receipt and a bill");
                            sender.get_masterTableView().deselectItem(args.get_itemIndexHierarchical());
                        }
                        else {
                            if (bil_det_app_amt == 0 || bil_det_app_amt == "") {
                                if (rec_open_amt < 0)
                                    l_app_amt = Math.max(rec_open_amt, bil_det_open_amt);
                                else if (rec_open_amt > 0)
                                    l_app_amt = Math.min(rec_open_amt, bil_det_open_amt);
                                masterTableView.get_dataItems()[args.get_itemIndexHierarchical()].findControl("rntbDetAppAmt").set_value(l_app_amt);
                            }
                        }
                    }

                    function rgBillDetails_OnRowDeSelected(sender, args) {     // Detailed Bill OnRowDeSelected Validation                      
                        var masterTableView = sender.get_masterTableView();
                        var bil_hdr_id = masterTableView.getCellByColumnUniqueName(masterTableView.get_dataItems()[args.get_itemIndexHierarchical()], "bil_hdr_id").innerHTML;
                        var rec_hdr_id = document.getElementById("<%= hfRecHdrID.ClientID %>").value;
                        var open_amt = masterTableView.getCellByColumnUniqueName(masterTableView.get_dataItems()[args.get_itemIndexHierarchical()], "open_amt");
                        if (bil_hdr_id == "" || bil_hdr_id == "0" || rec_hdr_id == "" || rec_hdr_id == "0") {
                            alert("Please select a receipt and a bill");
                            args.set_cancel(true);
                        }
                        else {
                            masterTableView.get_dataItems()[args.get_itemIndexHierarchical()].findControl("rntbDetAppAmt").set_value("");
                            var hfDetOpenAmt = masterTableView.get_dataItems()[args.get_itemIndexHierarchical()].findElement("hfDetOpenAmt").value.replace(/,/g, ''); //hfDetOpenAmt - Detail Bills Open Amt
                            var hfDetAppAmt = masterTableView.get_dataItems()[args.get_itemIndexHierarchical()].findElement("hfDetAppAmt").value.replace(/,/g, ''); // hfDetAppAmt - Detail Bills Applied Amt
                            if (hfDetAppAmt == "")
                                hfDetAppAmt = 0;
                            open_amt.innerHTML = (RoundNum(parseFloat(hfDetOpenAmt) + parseFloat(hfDetAppAmt), 2)).toString().replace(/\B(?=(\d{3})+(?!\d))/g, ",");
                            CalculateTotalBillDet();
                        }
                    }

                    function RoundNum(num, length) {
                        var number = Math.round(num * Math.pow(10, length)) / Math.pow(10, length);
                        number = number.toFixed(2);
                        return number;
                    }

                    function rbBack_OnClientClicked(sender, args) { // Detail Bills Back Validation
                        if (document.getElementById("<%= hfReqContext.ClientID %>").value != "View") {
                            var tableView = $find("<%= rgBillDetails.ClientID %>").get_masterTableView();
                            var rowCount = tableView.get_dataItems().length;
                            if ($find("<%= rgOpenBills.ClientID %>").get_masterTableView().get_dataItems()[openBilItemIndex].get_selected() == false && $find("<%= rntbSumAppAmt.ClientID %>").get_value() != 0)
                                if (rowCount == 0) {
                                    $find("<%= rntbSumBilAmt.ClientID %>").set_value("");
                                    $find("<%= rntbSumOpenAmt.ClientID %>").set_value("");
                                    $find("<%= rntbSumAppAmt.ClientID %>").set_value("");
                                }
                            for (count = 0; count < rowCount; count++) {
                                row = $find("<%= rgBillDetails.ClientID %>").get_masterTableView().get_dataItems()[count];
                                if (row.get_selected() == true) {
                                    var bil_det_id = tableView.getCellByColumnUniqueName(row, "bil_dtl_id").innerHTML;
                                    var bil_hdr_id = tableView.getCellByColumnUniqueName(row, "bil_hdr_id").innerHTML;
                                    var open_amt = tableView.getCellByColumnUniqueName(row, "open_amt").innerHTML;
                                    var app_amt = tableView.get_dataItems()[count].findControl("rntbDetAppAmt").get_value();
                                    var hfDetAppAmt = tableView.get_dataItems()[count].findElement("hfDetAppAmt").value;
                                    if (hfDetAppAmt != "")
                                        hfDetAppAmt = parseFloat(hfDetAppAmt);
                                    if (hfDetAppAmt != app_amt) {
                                        StoreBillDet(bil_hdr_id + "|" + open_amt + "|" + app_amt, bil_det_id);
                                        restrictBillAppAmtValueChangedFlag = "Y";
                                    }
                                }
                                else {
                                    var hfDetAppAmt = tableView.get_dataItems()[count].findElement("hfDetAppAmt").value;
                                    if (hfDetAppAmt != "" || hfDetAppAmt != 0) {
                                        var bil_det_id = tableView.getCellByColumnUniqueName(row, "bil_dtl_id").innerHTML;
                                        var bil_hdr_id = tableView.getCellByColumnUniqueName(row, "bil_hdr_id").innerHTML;
                                        var open_amt = tableView.getCellByColumnUniqueName(row, "open_amt").innerHTML;
                                        StoreBillDet(bil_hdr_id + "|" + open_amt + "|" + 0, bil_det_id);
                                        restrictBillAppAmtValueChangedFlag = "Y";
                                    }
                                }
                            }

                            if ($find("<%= rgOpenBills.ClientID %>").get_masterTableView().get_dataItems()[openBilItemIndex].findControl("rntbAppAmt").get_value() != $find("<%= rntbSumAppAmt.ClientID %>").get_value()) {
                                restrictAppliedAmtValidation = "Y";
                            }
                            if ($find("<%= rntbSumAppAmt.ClientID %>").get_value() == 0)
                                $find("<%= rgOpenBills.ClientID %>").get_masterTableView().get_dataItems()[openBilItemIndex].findControl("rntbAppAmt").set_value("");
                            else
                                $find("<%= rgOpenBills.ClientID %>").get_masterTableView().get_dataItems()[openBilItemIndex].findControl("rntbAppAmt").set_value($find("<%= rntbSumAppAmt.ClientID %>").get_value());
                            $find("<%= rwBillDetails.ClientID %>").close();
                        }
                        $find("<%= rwBillDetails.ClientID %>").close();
                    }

                    function rntbDetAppAmt_OnValueChanged(sender, args) { // Detail Bill Applied Amount Value Changed Validation    

                        //var rowIndex = sender.get_element().parentNode.parentNode.parentNode.rowIndex - 1;
                        var rowIndex = sender.get_element().parentNode.parentNode.parentNode.control.get_itemIndexHierarchical();
                        masterTableView = $find("<%= rgBillDetails.ClientID %>").get_masterTableView();
                        var bil_hdr_id = masterTableView.getCellByColumnUniqueName(masterTableView.get_dataItems()[rowIndex], "bil_hdr_id").innerHTML;
                        var rec_hdr_id = document.getElementById("<%= hfRecHdrID.ClientID %>").value;
                        var det_max_app_amt = parseFloat(document.getElementById(sender.get_id().replace("rntbDetAppAmt", "hfDetMaxAppAmt")).value);
                        var open_amount = parseFloat(masterTableView.getCellByColumnUniqueName(masterTableView.get_dataItems()[rowIndex], "open_amt").innerHTML.replace(/,/g, ''));
                        var applied_amount = sender.get_value();
                        if (applied_amount == "")
                            applied_amount = 0;
                        var hfDetAppAmt = masterTableView.get_dataItems()[rowIndex].findElement("hfDetAppAmt").value;
                        if (hfDetAppAmt == "")
                            hfDetAppAmt = 0;
                        if (bil_hdr_id == "" || bil_hdr_id == "0" || rec_hdr_id == "" || rec_hdr_id == "0") {
                            alert("Please select a receipt and a bill");
                            args.set_cancel(true);
                        }
                        else {
                            if ((open_amount > 0 && applied_amount > open_amount) || (det_max_app_amt > 0 && (applied_amount < 0 || applied_amount > det_max_app_amt)) || (det_max_app_amt < 0 && (applied_amount > 0 || applied_amount < det_max_app_amt)) || (det_max_app_amt == 0 && applied_amount != 0)) {
                                alert("Please choose an appropriate amount");
                                sender.set_value("");
                                masterTableView.deselectItem(rowIndex);
                                sender.focus();
                                return false;
                            }
                            if (applied_amount != 0) {
                                masterTableView.selectItem(rowIndex);
                                var hfDetOpenAmt = masterTableView.get_dataItems()[rowIndex].findElement("hfDetOpenAmt").value.replace(/,/g, ''); // Bill Details (Open Amount)
                                masterTableView.getCellByColumnUniqueName(masterTableView.get_dataItems()[rowIndex], "open_amt").innerHTML = RoundNum(parseFloat(hfDetOpenAmt) + parseFloat(hfDetAppAmt) - parseFloat(applied_amount), 2);
                            }
                            else
                                masterTableView.deselectItem(rowIndex);
                        }
                        CalculateTotalBillDet();
                    }

                    function rgBillDetails_OnRowDataBound(sender, args) {
                        var rntbDetAppAmt = args.get_item().findControl("rntbDetAppAmt");
                        var det_max_app_amt = args.get_item().findElement("hfDetMaxAppAmt");
                        det_max_app_amt.value = args.get_dataItem()["MaxAppAmt"];
                        var hfDetOpenAmt = args.get_item().findElement("hfDetOpenAmt");
                        hfDetOpenAmt.value = args.get_dataItem()["OpenAmt"];
                        var hfDetAppAmt = args.get_item().findElement("hfDetAppAmt");
                        hfDetAppAmt.value = "";
                        if (document.getElementById("<%= hfReqContext.ClientID %>").value == "View") {
                            args.get_item().findControl("rntbDetAppAmt").disable();
                        }

                        if (args.get_dataItem()["AppAmt"] != null) {
                            hfDetAppAmt.value = args.get_dataItem()["AppAmt"];
                            sender.get_masterTableView().selectItem(args.get_item().get_itemIndexHierarchical());
                            rntbDetAppAmt.set_value(args.get_dataItem()["AppAmt"]);
                        }

                        else
                            rntbDetAppAmt.set_value("");
                        if ($find("<%= rgOpenBills.ClientID %>").get_masterTableView().get_dataItems()[0].findElement("rntbAppAmt").disabled == true)
                            rntbDetAppAmt.disabled = true;
                    }
                    // ============================================== Detail Bill End =====================================================================//

                    function StoreBillDet(text, value) {
                        var rlbBillDet = $find("<%= rlbBillDet.ClientID %>");
                        var matchItem = rlbBillDet.findItemByValue(value);
                        if (matchItem != null) {
                            rlbBillDet.trackChanges();
                            rlbBillDet.get_items().remove(matchItem);
                            rlbBillDet.commitChanges();
                        }
                        var item = new Telerik.Web.UI.RadListBoxItem();
                        item.set_text(text);
                        item.set_value(value);
                        rlbBillDet.trackChanges();
                        rlbBillDet.get_items().add(item);
                        rlbBillDet.commitChanges();
                    }

                    function StoreBills(text, value) {

                        var rlbBills = $find("<%= rlbBills.ClientID %>");
                        var matchItem = rlbBills.findItemByValue(value);
                        if (matchItem != null) {
                            rlbBills.trackChanges();
                            rlbBills.get_items().remove(matchItem);
                            rlbBills.commitChanges();
                        }
                        if (text.split("|")[1] != "remove") {
                            var item = new Telerik.Web.UI.RadListBoxItem();
                            item.set_text(text);
                            item.set_value(value);
                            rlbBills.trackChanges();
                            rlbBills.get_items().add(item);
                            rlbBills.commitChanges();
                        }
                    }

                    function FormApplyXML() { //  Form XML for Save Option
                        ApplyBillXML = "";
                        ApplyBillDetailXML = "";
                        var BillHdrID = new Array();
                        var billid;
                        var rlbBillDet = $find("<%= rlbBillDet.ClientID %>");
                        var listBoxItemCount = rlbBillDet.get_items().get_count();
                        for (listItemIndex = 0; listItemIndex < listBoxItemCount; listItemIndex++) {
                            var item = rlbBillDet.getItem(listItemIndex);
                            billid = item.get_text().split("|")[0];
                            if (BillHdrID.indexOf(billid) < 0) {
                                BillHdrID.push(billid);
                            }
                            ApplyBillDetail_FormXML(item.get_value(), item.get_text().split("|")[1], item.get_text().split("|")[2])
                        }

                        var rlbBills = $find("<%= rlbBills.ClientID %>");
                        var listBoxItemCount = rlbBills.get_items().get_count();
                        for (listItemIndex = 0; listItemIndex < listBoxItemCount; listItemIndex++) {
                            var item = rlbBills.getItem(listItemIndex);
                            var billhdid = item.get_text().split("|")[0];
                            if (BillHdrID.indexOf(item.get_value()) < 0) {
                                ApplyBill_FormXML(item.get_value(), item.get_text().split("|")[0], item.get_text().split("|")[1])
                            }
                        }
                    }

                    function ApplyBillDetail_FormXML(Bill_detail_id, open_amt, applied_amt) { // Detail Bill XML 
                        ApplyBillDetailXML = ApplyBillDetailXML + "<BIL_DET><BIL_DTL_ID>" + Bill_detail_id + "</BIL_DTL_ID>";
                        ApplyBillDetailXML = ApplyBillDetailXML + "<OPEN_AMT>" + open_amt + "</OPEN_AMT>";
                        ApplyBillDetailXML = ApplyBillDetailXML + "<APP_AMT>" + applied_amt + "</APP_AMT></BIL_DET>";
                    }

                    function ApplyBill_FormXML(Bill_id, open_amt, applied_amt) { // Open Bill XML
                        ApplyBillXML = ApplyBillXML + "<BIL_HDR><BIL_HDR_ID>" + Bill_id + "</BIL_HDR_ID>";
                        ApplyBillXML = ApplyBillXML + "<OPEN_AMT>" + open_amt + "</OPEN_AMT>";
                        ApplyBillXML = ApplyBillXML + "<APP_AMT>" + applied_amt + "</APP_AMT></BIL_HDR>";
                    }

                    function rbSaveBillApp_OnClientClicked(sender, args) { // Save 

                        if (document.getElementById("<%= hfRepLocID.ClientID %>").value == 0) {
                            alert("Please select a group");
                            return false;
                        }

                        if ($find("<%= rlbBills.ClientID %>").get_items().get_count() == 0 && $find("<%= rlbBillDet.ClientID %>").get_items().get_count() == 0) {
                            alert("No changes to save.");
                            return false;
                        }
                        FormApplyXML();
                        var repLocId = document.getElementById("<%= hfRepLocID.ClientID %>").value;
                        var repHdrId = document.getElementById("<%= hfRecHdrID.ClientID %>").value;
                        $find("<%= ralpReceipts.ClientID %>").show("<%= rpvApply.ClientID %>");
                        PageMethods.ManageSaveBill(repLocId, repHdrId, "<BIL_HDRS>" + ApplyBillXML + "</BIL_HDRS>", "<BIL_DETS>" + ApplyBillDetailXML + "</BIL_DETS>", ManageSaveBillSuccess, ManageSaveBillFailure)
                    }

                    function ManageSaveBillSuccess(result) {
                        $find("<%= ralpReceipts.ClientID %>").hide("<%= rpvApply.ClientID %>");
                        if (result.split("|")[0] == "ERROR") {
                            alert(result.split("|")[1]);
                        }
                        else {
                            BindOpenReceiptsData();
                        }
                        $find("<%= rlbBillDet.ClientID %>").get_items().clear();
                        $find("<%= rlbBills.ClientID %>").get_items().clear();
                        $find("<%= ralpReceipts.ClientID %>").hide("<%= rgBillDetails.ClientID %>");
                    }

                    function ManageSaveBillFailure(result) {
                        $find("<%= rlbBillDet.ClientID %>").get_items().clear();
                        $find("<%= rlbBills.ClientID %>").get_items().clear();
                        $find("<%= ralpReceipts.ClientID %>").hide("<%= rgBillDetails.ClientID %>");
                        alert(result.get_message());
                    }

                    function rbCancelBill_OnClientClicking(sender, args) {
                        if ($find("<%= rlbBills.ClientID %>").get_items().get_count() != 0 || $find("<%= rlbBillDet.ClientID %>").get_items().get_count() != 0) {
                            if (confirm("There are unsaved changes. Are you sure you want to continue?") == false) {
                                return false;
                            }
                        }
                        $find("<%= rlbBillDet.ClientID %>").get_items().clear();
                        $find("<%= rlbBills.ClientID %>").get_items().clear();
                        BindOpenReceiptsData();
                        BindOpenBills();
                        return false;
                    }

                    function rbApplyAll_OnClientClicking(sender, args) { // ApplyAll
                        if (document.getElementById("<%= hfRepLocID.ClientID %>").value == 0) {
                            alert("Please select a group");
                            return false;
                        }
                        var repHdrId = document.getElementById("<%= hfRecHdrID.ClientID %>").value;
                        var itemCount = $find("<%= rgOpenBills.ClientID %>").get_masterTableView().get_dataItems().length;
                        if (repHdrId == "" || repHdrId == "0") {
                            alert("Please select a receipt");
                            return false;
                        }
                        if (itemCount == 0) {
                            alert("There are no open bills");
                            return false;
                        }
                        $find("<%= ralpReceipts.ClientID %>").show("<%= rpvApply.ClientID %>");
                        PageMethods.ApplyAllOpenBills(document.getElementById("<%= hfRecHdrID.ClientID %>").value, document.getElementById("<%= hfRepLocID.ClientID %>").value, ApplyAllOpenBillsSuccess, ApplyAllOpenBillsFailure);
                    }

                    function ApplyAllOpenBillsSuccess(RetVal) {
                        $find("<%= ralpReceipts.ClientID %>").hide("<%= rpvApply.ClientID %>");
                        if (RetVal == "SUCCESS") {
                            BindOpenReceiptsData();
                        }
                        else {
                            $find("<%= ralpReceipts.ClientID %>").hide("<%= rpvApply.ClientID %>");
                            alert(RetVal);
                        }
                        $find("<%= rlbBillDet.ClientID %>").get_items().clear();
                        $find("<%= rlbBills.ClientID %>").get_items().clear();
                    }

                    function ApplyAllOpenBillsFailure(result) {
                        $find("<%= ralpReceipts.ClientID %>").hide("<%= rpvApply.ClientID %>");
                        alert(result.get_message());
                        $find("<%= rlbBillDet.ClientID %>").get_items().clear();
                        $find("<%= rlbBills.ClientID %>").get_items().clear();
                    }

                </script>
            </telerik:RadScriptBlock>
            <UC:ucHotKeys ID="ucHotKeys" runat="server" />
            <table id="tblReceipts" runat="server" width="100%">
                <tr>
                    <td>
                        <asp:HiddenField ID="hfReqContext" runat="server" />
                        <telerik:RadTabStrip ID="rtsReceipts" runat="server" MultiPageID="rmReceipts" OnClientTabSelected="rtsReceipts_OnClientTabSelected"
                            SelectedIndex="0" OnClientTabSelecting="rtsReceipts_OnClientTabSelecting">
                            <Tabs>
                                <telerik:RadTab Text="Receipt Batches" Value="RB" PageViewID="rpvReceiptBatches"
                                    Selected="true">
                                </telerik:RadTab>
                                <telerik:RadTab Text="Apply" Value="APP" PageViewID="rpvApply">
                                </telerik:RadTab>
                                <telerik:RadTab Text="Query Receipts" Value="QueRec" PageViewID="rpvQueryReceipts">
                                </telerik:RadTab>
                                <telerik:RadTab Text="Query Bills" Value="QueBill" PageViewID="rpvQueryBills">
                                </telerik:RadTab>
                                <telerik:RadTab Text="Reverse Receipt" Value="RevRec" PageViewID="rpvReverseReceipt">
                                </telerik:RadTab>
                                <telerik:RadTab Text="Unapply Receipt" Value="UnapRec" PageViewID="rpvUnapplyReceipt">
                                </telerik:RadTab>
                            </Tabs>
                        </telerik:RadTabStrip>
                        <telerik:RadMultiPage ID="rmReceipts" runat="server" Width="100%" SelectedIndex="0">
                            <telerik:RadPageView ID="rpvReceiptBatches" runat="server" Width="100%">
                                <table id="tblReceiptsBatches" runat="server" width="100%" style="table-layout: fixed;">
                                    <tr>
                                        <td>
                                            <table style="white-space: nowrap;">
                                                <tr>
                                                    <td></td>
                                                    <td></td>
                                                    <td>
                                                        <asp:Label ID="lblDate" runat="server" Text="Date" Font-Bold="true"></asp:Label>
                                                    </td>
                                                    <td>
                                                        <asp:Label ID="lblDescriptionHdr" runat="server" Text="Description" Font-Bold="true"></asp:Label>
                                                    </td>
                                                    <td>
                                                        <asp:Label ID="lblGLDateHdr" runat="server" Text="GL Date" Font-Bold="true"></asp:Label>
                                                    </td>
                                                    <td>
                                                        <asp:Label ID="lblBankAcc" runat="server" Text="Bank Account" Font-Bold="true"></asp:Label>
                                                    </td>
                                                    <td>
                                                        <asp:Label ID="lblBankDesc" runat="server" Text="Description" Font-Bold="true"></asp:Label>
                                                    </td>
                                                </tr>
                                                <tr>
                                                    <td valign="top">
                                                        <asp:ImageButton ID="ibSearchReceipt" runat="server" ImageUrl="~/Picture/FindImage.jpg"
                                                            ToolTip="Search Batch" Width="18px" Height="18px" OnClientClick="return ibSearchReceipts_OnClientClick(this);" />
                                                    </td>
                                                    <td valign="top">
                                                        <asp:ImageButton ID="ibAddReceipt" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                            CommandName="InitInsert" ToolTip="Add" OnClientClick="return ibAddReceipt_OnClientClick(this)" />
                                                    </td>
                                                    <td valign="top">
                                                        <telerik:RadDatePicker ID="rdpBatchDate" runat="server" Width="100px" AutoPostBack="false"
                                                            MaxDate="3000-01-01" MinDate="1800-01-01">
                                                            <DateInput ID="rdiBatchDate" DateFormat="MM-dd-yyyy" runat="server" TabIndex="11"
                                                                ClientEvents-OnKeyPress="RestrictEnterKey">
                                                            </DateInput>
                                                        </telerik:RadDatePicker>
                                                        <br />
                                                        <asp:RequiredFieldValidator ID="rfvBatchDate" runat="server" ControlToValidate="rdpBatchDate"
                                                            Display="Dynamic" ForeColor="Red" ErrorMessage="Please select Batch Date" ValidationGroup="vgReceiptBatches"></asp:RequiredFieldValidator>
                                                    </td>
                                                    <td valign="top">
                                                        <telerik:RadTextBox ID="rtbDescReceiptBatch" runat="server" MaxLength="80" Style="text-transform: uppercase;"
                                                            TabIndex="12" AutoPostBack="false">
                                                        </telerik:RadTextBox>
                                                        <br />
                                                        <asp:RequiredFieldValidator ID="rfvDesc" runat="server" ControlToValidate="rtbDescReceiptBatch"
                                                            Display="Dynamic" ForeColor="Red" ErrorMessage="Please enter Description" ValidationGroup="vgReceiptBatches"></asp:RequiredFieldValidator>
                                                    </td>
                                                    <td valign="top">
                                                        <telerik:RadDateInput ID="rdiGLDate" runat="server" Width="100px" DateFormat="MM-dd-yyyy"
                                                            ClientEvents-OnKeyPress="RestrictEnterKey" ReadOnly="true" onkeydown="PreventBackSpaceTemp(this,event);"
                                                            AutoPostBack="false">
                                                        </telerik:RadDateInput>
                                                    </td>
                                                    <td valign="top">
                                                        <telerik:RadComboBox ID="rcbBankAcc" runat="server" DataTextField="bnk_acc_code"
                                                            EnableLoadOnDemand="true" HighlightTemplatedItems="true" MarkFirstMatch="true"
                                                            OnClientKeyPressing="OnClientKeyPressing" DropDownWidth="400px" OnClientSelectedIndexChanged="rcbBankAcc_OnClientSelectedIndexChanged"
                                                            Filter="StartsWith" ChangeTextOnKeyBoardNavigation="true" EmptyMessage="Select"
                                                            OnClientItemsRequested="rcb_OnClientItemsRequested" AutoPostBack="false" DataValueField="bnk_acc_id"
                                                            OnClientDropDownClosed="rcbBankAcc_OnClientDropDownClosed" TabIndex="13" OnClientItemsRequesting="rcbBankAcc_OnClientItemsRequesting"
                                                            OnClientDropDownOpening="rcbBankAcc_OnClientDropDownOpening">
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
                                                            <ClientItemTemplate>
                                                            <table>
                                                                <tr>
                                                                    <td style="width: 110px;">
                                                                        #= Text #
                                                                    </td>
                                                                    <td align="left" style="width: 110px;">
                                                                        #= Attributes.bnk_acc_num #
                                                                    </td>
                                                                    <td>
                                                                        #= Attributes.description #
                                                                    </td>
                                                                </tr>
                                                            </table>
                                                            </ClientItemTemplate>
                                                            <WebServiceSettings Path="ReceiptsNew.aspx" Method="GetBankAccount" />
                                                        </telerik:RadComboBox>
                                                        <br />
                                                        <asp:RequiredFieldValidator ID="rfvBankAcc" runat="server" ControlToValidate="rcbBankAcc"
                                                            Display="Dynamic" ForeColor="Red" ErrorMessage="Please select Bank" ValidationGroup="vgReceiptBatches"></asp:RequiredFieldValidator>
                                                    </td>
                                                    <td valign="top">
                                                        <telerik:RadTextBox ID="rtbBankDesc" runat="server" ReadOnly="true" Width="200px"
                                                            onkeydown="PreventBackSpaceTemp(this,event);" AutoPostBack="false">
                                                        </telerik:RadTextBox>
                                                    </td>
                                                    <td valign="top">
                                                        <telerik:RadButton ID="rbRecBatPrint" runat="server" Text=" Print " Width="50px"
                                                            TabIndex="14" AutoPostBack="false" OnClientClicking="rbRecBatPrint_OnClientClicking">
                                                        </telerik:RadButton>
                                                    </td>
                                                    <td valign="top" style="padding-left: 10px;">
                                                        <telerik:RadButton ID="rbUpdate" runat="server" Text="Update" CommandName="Update"
                                                            AutoPostBack="false" Width="60px" TabIndex="15" ValidationGroup="vgReceiptBatches"
                                                            OnClientClicking="rbInsertUpdDel_OnClientClicking">
                                                        </telerik:RadButton>
                                                        <telerik:RadButton ID="rbInsert" runat="server" Text="Save" CommandName="PerformInsert"
                                                            Width="50px" TabIndex="14" ValidationGroup="vgReceiptBatches" AutoPostBack="false"
                                                            OnClientClicking="rbInsertUpdDel_OnClientClicking">
                                                        </telerik:RadButton>
                                                        <telerik:RadButton ID="rbCancel" runat="server" Text="Cancel" CommandName="Cancel"
                                                            Width="50px" TabIndex="15" AutoPostBack="false" OnClientClicking="rbCancel_OnClientClicking">
                                                        </telerik:RadButton>
                                                        <telerik:RadButton ID="rbDelete" runat="server" Text="Delete" CommandName="Delete"
                                                            AutoPostBack="false" Width="50px" TabIndex="17" ValidationGroup="vgReceiptBatches"
                                                            OnClientClicking="rbInsertUpdDel_OnClientClicking">
                                                        </telerik:RadButton>
                                                        <telerik:RadButton ID="rbFile" runat="server" Style="display: none;">
                                                        </telerik:RadButton>
                                                        <asp:HiddenField ID="hfReportName" runat="server" Value="" />
                                                    </td>
                                                </tr>
                                            </table>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td>
                                            <telerik:RadGrid ID="rgReceipts" runat="server" AutoGenerateColumns="False" AllowPaging="true"
                                                AllowSorting="True" AllowFilteringByColumn="true" Width="100%" GroupPanelPosition="Top" ResolvedRenderMode="Classic"
                                                PageSize="100" onkeydown="rgReceipts_onkeydown(this, event);">
                                                <ValidationSettings ValidationGroup="vgReceipts" />
                                                <ClientSettings>
                                                    <Scrolling AllowScroll="true" UseStaticHeaders="true" FrozenColumnsCount="4" />
                                                    <Selecting AllowRowSelect="true" />
                                                    <ClientEvents OnGridCreated="rgReceipts_OnGridCreated" OnCommand="rgReceipts_OnCommand" OnBatchEditOpening="rgReceipts_OnBatchEditOpening"
                                                        OnBatchEditOpened="rgReceipts_OnBatchEditOpened" OnRowDataBound="rgReceipts_OnRowDataBound" OnRowClick="rgReceipts_OnRowClick"
                                                        OnBatchEditCellValueChanged="rgReceipts_OnBatchEditCellValueChanged" OnBatchEditClosed="rgReceipts_OnBatchEditClosed" />
                                                </ClientSettings>
                                                <MasterTableView DataKeyNames="REC_HDR_ID" EditMode="Batch" AllowMultiColumnSorting="true" Width="100%"
                                                    ClientDataKeyNames="REC_HDR_ID,ADVANCE_PAYMENT, DOCUMENT_NUM, PAYMENT_TYPE, AMOUNT, REP_LOC_CODE, REP_LOC_ID, MEMO, REC_BCH_ID,VAL_KEY"
                                                    CommandItemDisplay="Top" CommandItemSettings-AddNewRecordText="Add Receipt" BatchEditingSettings-EditType="Row"
                                                    BatchEditingSettings-OpenEditingEvent="Click">
                                                    <NoRecordsTemplate>
                                                        <center>
                                                            No records to display.
                                                        </center>
                                                    </NoRecordsTemplate>
                                                    <CommandItemTemplate>
                                                        <table id="tblReceiptscmd" width="100%" runat="server">
                                                            <tr>
                                                                <td id="tdAddNewRecord" runat="server" style="width: 20px">
                                                                    <asp:ImageButton ID="ibAddNewRecord" runat="server" ImageUrl="~\Picture\AddRecord.gif" ToolTip="Add Receipt"
                                                                        OnClientClick="return AddNewRecord_OnClientClick(this);" />
                                                                </td>
                                                                <td style="width: 70px">
                                                                    <asp:LinkButton ID="lbAddNewRecord" runat="server" Text="Add Receipt" OnClientClick="return AddNewRecord_OnClientClick(this);" ToolTip="Add Receipt"
                                                                        CommandName="InitInsert"></asp:LinkButton>
                                                                </td>
                                                                <td style="width: 20px">
                                                                    <asp:ImageButton ID="ibRecSaveChanges" runat="server" ImageUrl="~\Picture\Save.gif"
                                                                        ToolTip="Save changes" OnClientClick="return ibRecSaveChanges_OnClientClick(this);" />
                                                                </td>
                                                                <td style="width: 75px">
                                                                    <asp:LinkButton ID="lbSaveChanges" runat="server" ToolTip="Save Changes" Text="Save Changes" OnClientClick="return ibRecSaveChanges_OnClientClick(this);"></asp:LinkButton>
                                                                </td>
                                                                <td style="width: 20px">
                                                                    <asp:ImageButton ID="ibRecCancelChanges" runat="server" ImageUrl="~\Picture\Cancel.gif" ToolTip="Cancel Changes"
                                                                        OnClientClick="return ibRecCancelChanges_OnClientClick(this);" />
                                                                </td>
                                                                <td style="white-space: nowrap; width: 60px;">
                                                                    <asp:LinkButton ID="lbRecCancelChanges" runat="server" Text="Cancel Changes" ToolTip="Cancel Changes" OnClientClick="return ibRecCancelChanges_OnClientClick(this);"></asp:LinkButton>
                                                                </td>
                                                                <td>
                                                                    <telerik:RadButton ID="rbGetRecordReceiptsHeader" runat="server" Text="Get Record (F8)"
                                                                        OnClientClicking="rbGetRecordReceiptsHeader_OnClientClicking" ToolTip="Get Record (F8)"
                                                                        AutoPostBack="false" />
                                                                </td>
                                                                <td style="width: 70px" align="right">
                                                                    <asp:LinkButton ID="lbRecClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                                        OnClientClick="return lbRecClearFilter_OnClientClick(this);"></asp:LinkButton>
                                                                </td>
                                                                <td style="width: 65px" align="right">
                                                                    <asp:LinkButton ID="lbShowRecFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"
                                                                        OnClientClick="return lbShowRecFilter_OnClientClick(this);"></asp:LinkButton>
                                                                </td>
                                                                <td id="tdimgHotKeys" align="right" style="white-space: nowrap; width: 25px" runat="server">
                                                                    <asp:ImageButton ID="imgHotKeys" runat="server" OnClientClick="return false" OnMouseOver="return imgHotKeys_OnMouseOver(this);"
                                                                        ImageUrl="~/Picture/HotKeys.png" Height="18px" Width="18px" />
                                                                </td>
                                                                <td style="width: 20px" align="right">
                                                                    <asp:ImageButton ID="ibRefreshReceiptsHdr" runat="server" ToolTip="Refresh" ImageUrl="~\Picture\Refresh.png"
                                                                        OnClientClick="return ibRefreshReceiptsHdr_OnClientClick(this);" />
                                                                </td>
                                                            </tr>
                                                        </table>
                                                    </CommandItemTemplate>
                                                    <Columns>
                                                        <telerik:GridTemplateColumn DataField="ADVANCE_PAYMENT" FilterControlAltText="Filter ADVANCE_PAYMENT column"
                                                            HeaderText="Adv?" SortExpression="ADVANCE_PAYMENT" UniqueName="ADVANCE_PAYMENT"
                                                            CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                            <EditItemTemplate>
                                                                <asp:CheckBox ID="cbEditAdvPay" runat="server" Style="text-align: center;" Width="40px"
                                                                    TabIndex="21" />
                                                            </EditItemTemplate>
                                                            <ItemTemplate>
                                                                <asp:CheckBox ID="cbAdvPay" runat="server" Width="40px" Enabled="false" />
                                                            </ItemTemplate>
                                                            <FilterTemplate>
                                                                <telerik:RadComboBox ID="rcbAdvPay" runat="server" Width="60px" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("ADVANCE_PAYMENT").CurrentFilterValue %>'
                                                                    OnClientSelectedIndexChanged="rcbAdvPay_OnClientSelectedIndexChanged" Filter="StartsWith"
                                                                    MarkFirstMatch="true">
                                                                    <Items>
                                                                        <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                                        <telerik:RadComboBoxItem runat="server" Text="Yes " Value="Y" />
                                                                        <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                                                    </Items>
                                                                </telerik:RadComboBox>
                                                                <telerik:RadScriptBlock ID="rsbRecERA" runat="server">
                                                                    <script type="text/javascript">
                                                                        function rcbAdvPay_OnClientSelectedIndexChanged(sender, args) {
                                                                            var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                            if (args.get_item().get_value() == "All")
                                                                                tableView.filter("ADVANCE_PAYMENT", args.get_item().get_value(), "NoFilter");
                                                                            else
                                                                                tableView.filter("ADVANCE_PAYMENT", args.get_item().get_value(), "EqualTo");
                                                                        }
                                                                    </script>
                                                                </telerik:RadScriptBlock>
                                                            </FilterTemplate>
                                                            <HeaderStyle HorizontalAlign="Center" Font-Bold="True"
                                                                Width="75px" />
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="NAME" FilterControlAltText="Filter TemplateColumn column"
                                                            AutoPostBackOnFilter="true" HeaderText="Group" UniqueName="GRP_ID" FilterControlWidth="260px"
                                                            SortExpression="NAME">
                                                            <EditItemTemplate>
                                                                <telerik:RadComboBox ID="rcbGroup" runat="server" AppendDataBoundItems="true" DataValueField="rep_loc_id"
                                                                    Width="250px" DropDownWidth="550px" EnableLoadOnDemand="true" TabIndex="22" MarkFirstMatch="true"
                                                                    DataTextField="name" OnClientItemsRequesting="rcbGroup_OnClientItemsRequesting"
                                                                    OnClientDropDownClosed="rcbGroup_OnClientDropDownClosed" OnClientItemsRequested="rcb_OnClientItemsRequested"
                                                                    ChangeTextOnKeyBoardNavigation="true" OnClientKeyPressing="OnClientKeyPressing"
                                                                    AutoPostBack="false" HighlightTemplatedItems="true" onkeydown="return rcbGroup_onkeyDown(this, event);">
                                                                    <HeaderTemplate>
                                                                        <table>
                                                                            <tr>
                                                                                <td align="left" style="width: 100px;">
                                                                                    <asp:Label ID="lblGroupNum" runat="server" Text="Group Num"></asp:Label>
                                                                                </td>
                                                                                <td align="left" style="width: 230px;">
                                                                                    <asp:Label ID="lblGroupName" runat="server" Text="Name"></asp:Label>
                                                                                </td>
                                                                                <td align="left" style="width: 100px;">
                                                                                    <asp:Label ID="lblRepLocCode" runat="server" Text="Location"></asp:Label>
                                                                                </td>
                                                                                <td align="left">
                                                                                    <asp:Label ID="lblDesc" runat="server"></asp:Label>
                                                                                </td>
                                                                            </tr>
                                                                        </table>
                                                                    </HeaderTemplate>
                                                                    <ClientItemTemplate> 
                                                                    <table>
                                                                        <tr>
                                                                            <td align="left" style="width: 100px;">
                                                                                #= Attributes.grpnum #  
                                                                            </td>
                                                                            <td align="left" style="width: 230px;">
                                                                            #= Attributes.name #   
                                                                            </td>
                                                                            <td align="left" style="width: 100px;">
                                                                            #= Attributes.rep_loc_code #   
                                                                            </td>
                                                                            <td align="left">
                                                                            #= Attributes.description #   
                                                                            </td>
                                                                        </tr>
                                                                    </table>
                                                                    </ClientItemTemplate>
                                                                    <WebServiceSettings Path="../wsAccount.asmx" Method="GetReportingLoc">
                                                                    </WebServiceSettings>
                                                                </telerik:RadComboBox>
                                                                <br />
                                                                <asp:CustomValidator ID="cvGroup" runat="server" ControlToValidate="rcbGroup" Display="Dynamic"
                                                                    ValidateEmptyText="true" ErrorMessage="Please select Group" ValidationGroup="vgReceipts"
                                                                    Font-Size="11px" ForeColor="Red" ClientValidationFunction="cvGroup_ClientValidationFunction"></asp:CustomValidator>
                                                            </EditItemTemplate>
                                                            <ClientItemTemplate>
                                                        #= NAME #
                                                            </ClientItemTemplate>
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="300px" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="GRP_NUM" FilterControlAltText="Filter TemplateColumn1 column"
                                                            AutoPostBackOnFilter="true" HeaderText="Group Num" UniqueName="GRP_NUM" FilterControlWidth="90px"
                                                            SortExpression="GRP_NUM" CurrentFilterFunction="StartsWith">
                                                            <EditItemTemplate>
                                                                <asp:Label ID="lblEdGrpNum" runat="server" SkinID="NoBold"></asp:Label>
                                                            </EditItemTemplate>
                                                            <ClientItemTemplate>
                                                        #= GRP_NUM #
                                                            </ClientItemTemplate>
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="130px" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="DOCUMENT_NUM" FilterControlAltText="Filter TemplateColumn2 column"
                                                            AutoPostBackOnFilter="true" HeaderText="Chk/Doc Num" UniqueName="DOCUMENT_NUM"
                                                            FilterControlWidth="90px" SortExpression="DOCUMENT_NUM" CurrentFilterFunction="StartsWith">
                                                            <EditItemTemplate>
                                                                <telerik:RadTextBox ID="rtbDocNum" runat="server" Style="text-transform: uppercase;"
                                                                    Width="110px" MaxLength="10" TabIndex="23" onkeydown="return rtbDocNum_onkeyDown(this, event);">
                                                                    <ClientEvents OnBlur="rtbDocNum_OnBlur" />
                                                                </telerik:RadTextBox>
                                                                <br />
                                                                <asp:RequiredFieldValidator ID="rfvDocNum" runat="server" ControlToValidate="rtbDocNum"
                                                                    Display="Dynamic" ForeColor="Red" ValidationGroup="vgReceipts">Please enter Doc Num</asp:RequiredFieldValidator>
                                                            </EditItemTemplate>
                                                            <ClientItemTemplate>
                                                        #= DOCUMENT_NUM # 
                                                            </ClientItemTemplate>
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="130px" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="PAYMENT_TYPE" FilterControlAltText="Filter TemplateColumn3 column"
                                                            AutoPostBackOnFilter="true" HeaderText="Payment Type" UniqueName="PAYMENT_TYPE"
                                                            FilterControlWidth="70px" SortExpression="PAYMENT_TYPE" CurrentFilterFunction="StartsWith">
                                                            <EditItemTemplate>
                                                                <telerik:RadComboBox ID="rcbPymType" runat="server" EmptyMessage="Select" Width="100px"
                                                                    Filter="StartsWith" MarkFirstMatch="true" TabIndex="24" OnClientKeyPressing="OnClientKeyPressing"
                                                                    ChangeTextOnKeyBoardNavigation="true" onkeydown="return rcbPymType_onkeyDown(this, event);">
                                                                    <Items>
                                                                        <telerik:RadComboBoxItem Text="CASH" Value="CASH" runat="server" />
                                                                        <telerik:RadComboBoxItem Text="EFT" Value="EFT" runat="server" />
                                                                        <telerik:RadComboBoxItem Text="CHECK" Value="CHECK" runat="server" />
                                                                    </Items>
                                                                </telerik:RadComboBox>
                                                                <asp:RequiredFieldValidator ID="rfvPymType" runat="server" ControlToValidate="rcbPymType"
                                                                    Display="Dynamic" ForeColor="Red" ValidationGroup="vgReceipts">Please select Pym Type</asp:RequiredFieldValidator>
                                                            </EditItemTemplate>
                                                            <ClientItemTemplate>
                                                       #= PAYMENT_TYPE#
                                                            </ClientItemTemplate>
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="110px" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="AMOUNT" FilterControlAltText="Filter TemplateColumn4 column"
                                                            AutoPostBackOnFilter="true" HeaderText="Amount" UniqueName="AMOUNT" FilterControlWidth="80px"
                                                            SortExpression="AMOUNT" CurrentFilterFunction="EqualTo">
                                                            <EditItemTemplate>
                                                                <telerik:RadNumericTextBox ID="rntbAmount" runat="server" MaxLength="12" Width="100px"
                                                                    TabIndex="25" onkeydown="return rntbAmount_onkeyDown(this, event);">
                                                                    <EnabledStyle HorizontalAlign="Right" />
                                                                </telerik:RadNumericTextBox>
                                                                <asp:RequiredFieldValidator ID="rfvAmount" runat="server" ControlToValidate="rntbAmount"
                                                                    Display="Dynamic" ForeColor="Red" ValidationGroup="vgReceipts">Please enter Amount</asp:RequiredFieldValidator>
                                                            </EditItemTemplate>
                                                            <ClientItemTemplate>
                                                        #= AMOUNT #
                                                            </ClientItemTemplate>
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="120px" />
                                                            <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="REP_LOC_CODE" FilterControlAltText="Filter TemplateColumn5 column"
                                                            AutoPostBackOnFilter="true" HeaderText="Location" UniqueName="REP_LOC_CODE" FilterControlWidth="80px"
                                                            SortExpression="REP_LOC_CODE" CurrentFilterFunction="StartsWith">
                                                            <EditItemTemplate>
                                                                <telerik:RadTextBox ID="rtbRepLoc" runat="server" ReadOnly="true" Width="100px" onkeydown="PreventBackSpaceTemp(this,event);">
                                                                </telerik:RadTextBox>
                                                            </EditItemTemplate>
                                                            <ClientItemTemplate>
                                                        #= REP_LOC_CODE #
                                                            </ClientItemTemplate>
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="120px" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="REP_LOC_ID" FilterControlAltText="Filter TemplateColumn5 column"
                                                            HeaderText="Location" UniqueName="REP_LOC_ID" CurrentFilterFunction="StartsWith">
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
                                                        <telerik:GridTemplateColumn DataField="MEMO" FilterControlAltText="Filter TemplateColumn8 column"
                                                            AutoPostBackOnFilter="true" HeaderText="Comment" UniqueName="MEMO" FilterControlWidth="220px"
                                                            SortExpression="MEMO" CurrentFilterFunction="StartsWith">
                                                            <EditItemTemplate>
                                                                <telerik:RadTextBox ID="rtbComment" runat="server" Width="245px" TabIndex="26" MaxLength="80"
                                                                    onkeydown="return rtbComment_onkeyDown(this, event);">
                                                                </telerik:RadTextBox>
                                                            </EditItemTemplate>
                                                            <%--<ItemTemplate>
                                                            <asp:Label ID="lblComment" runat="server" SkinID="NoBold"></asp:Label>
                                                        </ItemTemplate>--%>
                                                            <ClientItemTemplate>
                                                        #= MEMO #
                                                            </ClientItemTemplate>
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="260px" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="true" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="REC_BCH_ID" FilterControlAltText="Filter TemplateColumn5 column"
                                                            UniqueName="REC_BCH_ID">
                                                            <ClientItemTemplate>
                                                        #= REC_BCH_ID #
                                                            </ClientItemTemplate>
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="0px" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="VAL_KEY" FilterControlAltText="Filter VAL_KEY column"
                                                            UniqueName="VAL_KEY">
                                                            <ClientItemTemplate>
                                                        #= VAL_KEY #
                                                            </ClientItemTemplate>
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="0px" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="INTERFACE_PTY_NUM" FilterControlAltText="Filter TemplateColumn6 column"
                                                            HeaderText="Interface Pty Num" UniqueName="INTERFACE_PTY_NUM" CurrentFilterFunction="StartsWith">
                                                            <EditItemTemplate>
                                                                <telerik:RadTextBox ID="rtbInterfacePtyNum" runat="server">
                                                                </telerik:RadTextBox>
                                                            </EditItemTemplate>
                                                            <ClientItemTemplate>
                                                        #= INTERFACE_PTY_NUM #
                                                            </ClientItemTemplate>
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="0px" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" UniqueName="DeleteReceiptHdr"
                                                            ConfirmTextFormatString="Are you sure you want to delete - {0}?" ConfirmTextFields="NAME">
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="35px" Wrap="True" />
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="35px" Wrap="True" />
                                                        </telerik:GridButtonColumn>
                                                    </Columns>
                                                </MasterTableView>
                                            </telerik:RadGrid>
                                            <telerik:RadListBox ID="rlbReceiptHeader" runat="server" Style="display: none;">
                                            </telerik:RadListBox>
                                        </td>
                                    </tr>
                                </table>
                            </telerik:RadPageView>
                            <telerik:RadPageView ID="rpvApply" runat="server" Width="100%">
                                <table id="tblApply" runat="server" width="100%" style="table-layout: fixed;">
                                    <tr>
                                        <td colspan="2">
                                            <table id="tblRepLocApply" runat="server">
                                                <tr>
                                                    <td></td>
                                                    <td>
                                                        <asp:Label ID="lblAppGroupNum" runat="server" Text="Group Num" Font-Bold="true"></asp:Label>
                                                    </td>
                                                    <td>
                                                        <asp:Label ID="lblAppName" runat="server" Text="Name" Font-Bold="true"></asp:Label>
                                                    </td>
                                                    <td>
                                                        <asp:Label ID="lblAppLocation" runat="server" Text="Location" Font-Bold="true">
                                                        </asp:Label>
                                                    </td>
                                                    <td>
                                                        <asp:Label ID="lblAppDescription" runat="server" Text="Description" Font-Bold="true">
                                                        </asp:Label>
                                                    </td>
                                                </tr>
                                                <tr>
                                                    <td style="width: 20px;">
                                                        <asp:ImageButton ID="ibSearchRepLoc" runat="server" ImageUrl="~/Picture/FindImage.jpg"
                                                            ToolTip="Search Location" Width="18px" Height="18px" OnClientClick="return ibSearchRepLoc_OnClientClick(this);" />
                                                    </td>
                                                    <td>
                                                        <telerik:RadComboBox ID="rcbAppGroup" runat="server" AppendDataBoundItems="true"
                                                            Filter="StartsWith" DataValueField="rep_loc_id" Width="170px" DropDownWidth="550px" OnClientDropDownOpening="rcbAppGroup_OnClientDropDownOpening"
                                                            EnableLoadOnDemand="true" MarkFirstMatch="true" DataTextField="name" ChangeTextOnKeyBoardNavigation="true"
                                                            AutoPostBack="false" HighlightTemplatedItems="true" OnClientSelectedIndexChanged="rcbAppGroup_OnClientSelectedIndexChanged" OnClientSelectedIndexChanging="rcbAppGroup_OnClientSelectedIndexChanging"
                                                            OnClientItemsRequested="rcb_OnClientItemsRequested" OnClientDropDownClosed="rcbAppGroup_OnClientDropDownClosed"
                                                            OnClientItemsRequesting="rcbGroup_OnClientItemsRequesting" OnClientKeyPressing="OnClientKeyPressing">
                                                            <HeaderTemplate>
                                                                <table>
                                                                    <tr>
                                                                        <td align="left" style="width: 100px;">
                                                                            <asp:Label ID="lblGroupNum" runat="server" Text="Group Num"></asp:Label>
                                                                        </td>
                                                                        <td align="left" style="width: 230px;">
                                                                            <asp:Label ID="lblGroupName" runat="server" Text="Name"></asp:Label>
                                                                        </td>
                                                                        <td align="left" style="width: 90px;">
                                                                            <asp:Label ID="lblRepLocCode" runat="server" Text="Location"></asp:Label>
                                                                        </td>
                                                                        <td align="left">
                                                                            <asp:Label ID="lblDesc" runat="server"></asp:Label>
                                                                        </td>
                                                                    </tr>
                                                                </table>
                                                            </HeaderTemplate>
                                                            <ClientItemTemplate>
                                                        <table>
                                                            <tr>
                                                                <td align="left" style="width: 100px;">
                                                                    #= Attributes.grpnum #
                                                                </td>
                                                                <td align="left" style="width: 230px;">
                                                                    #= Attributes.name # 
                                                                </td>
                                                                <td align="left" style="width: 90px;">
                                                                     #= Attributes.rep_loc_code #   
                                                                 </td>
                                                                 <td align="left">
                                                                      #= Attributes.description #   
                                                                 </td>
                                                            </tr>
                                                        </table>
                                                            </ClientItemTemplate>
                                                            <WebServiceSettings Path="../wsAccount.asmx" Method="GetReportingLoc">
                                                            </WebServiceSettings>
                                                        </telerik:RadComboBox>
                                                    </td>
                                                    <td>
                                                        <telerik:RadTextBox ID="rtbAppName" runat="server" Width="200px" ReadOnly="true">
                                                        </telerik:RadTextBox>
                                                    </td>
                                                    <td>
                                                        <telerik:RadTextBox ID="rtbAppLocation" runat="server" Width="100px" ReadOnly="true">
                                                        </telerik:RadTextBox>
                                                    </td>
                                                    <td>
                                                        <telerik:RadTextBox ID="rtbAppDesc" runat="server" ReadOnly="true" Width="105px">
                                                        </telerik:RadTextBox>
                                                    </td>
                                                </tr>
                                            </table>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td colspan="2" style="height: 18px;">
                                            <asp:Label ID="lblOpenReceipts" runat="server" Text="Open Receipts"></asp:Label>
                                            <asp:ImageButton ID="ibSearchRecHdrs" runat="server" ImageUrl="~/Picture/FindImage.jpg"
                                                ToolTip="Search Open Receipts" ImageAlign="Bottom" Width="18px" Height="18px"
                                                OnClientClick="return ibSearchRecHdrs_OnClientClick(this);" />
                                        </td>
                                    </tr>
                                    <tr>
                                        <td colspan="2">
                                            <telerik:RadGrid ID="rgOpenReceipts" runat="server" Width="100%" AutoGenerateColumns="false"
                                                AllowSorting="false" GroupPanelPosition="Top" ResolvedRenderMode="Classic">
                                                <ClientSettings>
                                                    <Scrolling FrozenColumnsCount="3" AllowScroll="true" UseStaticHeaders="true" />
                                                    <ClientEvents OnCommand="rgOpenReceipts_OnCommand" OnGridCreated="rgBatches_OnGridCreated" />
                                                </ClientSettings>
                                                <MasterTableView TableLayout="Fixed" Width="100%">
                                                    <NoRecordsTemplate>
                                                        No records to display.
                                                    </NoRecordsTemplate>
                                                    <Columns>
                                                        <telerik:GridBoundColumn DataField="document_num" FilterControlAltText="Filter document_num column"
                                                            HeaderText="Doc" UniqueName="document_num">
                                                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" Width="100px" />
                                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" Wrap="false" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="rec_bch_date" FilterControlAltText="Filter rec_bch_date column"
                                                            HeaderText="Recd Date" UniqueName="rec_bch_date">
                                                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" Width="100px" />
                                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" Wrap="false" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="gl_date" FilterControlAltText="Filter gl_date column"
                                                            HeaderText="GL Date" UniqueName="gl_date">
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="100px" />
                                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" Wrap="false" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="amount" FilterControlAltText="Filter amount column"
                                                            HeaderText="Recd Amt" UniqueName="amount">
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="100px" />
                                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Right" Wrap="false" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="open_amount" FilterControlAltText="Filter open_amount column"
                                                            HeaderText="Open Amt" UniqueName="open_amount">
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="100px" />
                                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Right" Wrap="false" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="applied_amount" FilterControlAltText="Filter applied_amount column"
                                                            HeaderText="Applied Amt" UniqueName="applied_amount">
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="100px" />
                                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Right" Wrap="false" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="memo" FilterControlAltText="Filter memo column"
                                                            HeaderText="Comment" UniqueName="memo">
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="200px" />
                                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" Wrap="false" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="payment_type" FilterControlAltText="Filter payment_type column"
                                                            HeaderText="Payment Type" UniqueName="payment_type">
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="100px" />
                                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" Wrap="false" />
                                                        </telerik:GridBoundColumn>
                                                    </Columns>
                                                </MasterTableView>
                                            </telerik:RadGrid>
                                            <asp:HiddenField ID="hfRepLocID" runat="server" Value="0" />
                                            <asp:HiddenField ID="hfRecHdrID" runat="server" Value="0" />
                                            <asp:HiddenField ID="hfRecOpenAmt" runat="server" Value="0" />
                                            <asp:HiddenField ID="hfRecAppAmt" runat="server" Value="0" />
                                        </td>
                                    </tr>
                                    <tr>
                                        <td colspan="2">
                                            <asp:Label ID="lblOpenBills" runat="server" Text="Open Bills"></asp:Label>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td colspan="2">
                                            <telerik:RadGrid ID="rgOpenBills" runat="server" AutoGenerateColumns="false" Width="100%"
                                                AllowFilteringByColumn="true" AllowPaging="true" AllowSorting="true" PageSize="50"
                                                AllowMultiRowSelection="true" PagerStyle-AlwaysVisible="true" AllowMultiColumnSorting="true"
                                                OnKeyDown="rgOpenBills_OnkeyDown(this, event);">
                                                <ClientSettings>
                                                    <Selecting AllowRowSelect="true" UseClientSelectColumnOnly="true" />
                                                    <Scrolling AllowScroll="true" UseStaticHeaders="true" FrozenColumnsCount="5" />
                                                    <ClientEvents OnRowDataBound="rgOpenBills_OnRowDataBound" OnCommand="rgOpenBills_OnCommand"
                                                        OnRowSelected="rgOpenBills_OnRowSelected" OnRowDeselected="rgOpenBills_OnRowDeselected"
                                                        OnGridCreated="rgOpenBills_OnGridCreated" OnRowSelecting="rgOpenBills_OnRowSelecting" />
                                                </ClientSettings>
                                                <MasterTableView AllowMultiColumnSorting="true" CommandItemDisplay="Top" DataKeyNames="bil_hdr_id"
                                                    ClientDataKeyNames="bil_hdr_id,hfMaxAppAmt,hfAppAmt">
                                                    <NoRecordsTemplate>
                                                        No records to display.
                                                    </NoRecordsTemplate>
                                                    <CommandItemTemplate>
                                                        <table width="100%">
                                                            <tr>
                                                                <td align="center" style="text-align: left; white-space: nowrap;">
                                                                    <asp:LinkButton ID="lnkGetRecordBills" runat="server" Text="Get Record(F8)" CommandName="Rebind"
                                                                        OnClientClick="return lnkGetRecordBills_OnClientClicking(this);">
                                                                    </asp:LinkButton>
                                                                </td>
                                                                <td></td>
                                                                <td style="width: 70px" align="right">
                                                                    <asp:LinkButton ID="lbClearFilterOpenBills" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                                        OnClientClick="return lbClearFilterOpenBills_OnClientClick(this);" Visible="true">
                                                                    </asp:LinkButton>
                                                                </td>
                                                                <td style="width: 65px" align="right">
                                                                    <asp:LinkButton ID="lbOpenBillsFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"
                                                                        OnClientClick="return lbOpenBillsFilter_OnClientClick(this);" Visible="true">
                                                                    </asp:LinkButton>
                                                                </td>
                                                                <td style="width: 20px" align="right">
                                                                    <asp:ImageButton ID="ibRefreshButton" runat="server" CommandName="Refresh" ToolTip="Refresh"
                                                                        ImageUrl="~\Picture\Refresh.png" OnClientClick="return imgRefresh_OnClientClick(this)" />
                                                                </td>
                                                            </tr>
                                                        </table>
                                                    </CommandItemTemplate>
                                                    <Columns>
                                                        <telerik:GridClientSelectColumn>
                                                            <HeaderStyle Width="35px" HorizontalAlign="Center" />
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="35px" />
                                                        </telerik:GridClientSelectColumn>
                                                        <telerik:GridTemplateColumn DataField="bill_num" HeaderText="Bill Num" UniqueName="bill_num"
                                                            SortExpression="bill_num" FilterControlWidth="70px" AutoPostBackOnFilter="true"
                                                            CurrentFilterFunction="StartsWith">
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblBillNum" runat="server" SkinID="NoBold">
                                                                </asp:Label>
                                                                <asp:ImageButton ID="ibSearchBilDet" runat="server" ImageUrl="~/Picture/FindImage.jpg"
                                                                    ToolTip="Bill Detail" Width="18px" Height="18px" Style="vertical-align: middle;" />
                                                            </ItemTemplate>
                                                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" Width="110px" />
                                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" Wrap="false" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridBoundColumn DataField="bill_date" FilterControlAltText="Filter bill_date column"
                                                            AutoPostBackOnFilter="true" HeaderText="Bill Date" UniqueName="bill_date" SortExpression="bill_date"
                                                            FilterControlWidth="70px" CurrentFilterFunction="EqualTo">
                                                            <FilterTemplate>
                                                                <telerik:RadDatePicker ID="rdpBillDate" runat="server" Width="90px" MinDate="01-01-1990"
                                                                    MaxDate="01-01-3000" DatePopupButton-Visible="false">
                                                                    <DateInput ID="dirdpBillDate" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                                                                        ClientEvents-OnBlur="rdpBillDate_OnBlur">
                                                                    </DateInput>
                                                                </telerik:RadDatePicker>
                                                                <script type="text/javascript">
                                                                    function rdpBillDate_OnBlur(sender, args) {
                                                                        if (sender.get_value() != "") {
                                                                            var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                            var date = sender.get_selectedDate().format("MM-dd-yyyy");
                                                                            tableView.filter("bill_date", date, "EqualTo");
                                                                        }
                                                                        else {
                                                                            var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                            var date = sender.get_selectedDate();
                                                                            tableView.filter("bill_date", date, "NoFilter");
                                                                        }
                                                                    }
                                                                </script>
                                                            </FilterTemplate>
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="110px" />
                                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" Wrap="false" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="amount" FilterControlAltText="Filter amount column"
                                                            AutoPostBackOnFilter="true" HeaderText="Amount" UniqueName="amount" SortExpression="amount"
                                                            FilterControlWidth="70px" CurrentFilterFunction="EqualTo">
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="110px" />
                                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Right" Wrap="false" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="open_amount" FilterControlAltText="Filter open_amount column"
                                                            AutoPostBackOnFilter="true" HeaderText="Open Amount" UniqueName="open_amount"
                                                            SortExpression="open_amount" FilterControlWidth="70px" CurrentFilterFunction="EqualTo">
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="110px" />
                                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Right" Wrap="false" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridTemplateColumn HeaderText="Applied Amount" UniqueName="applied_amount"
                                                            AllowFiltering="false">
                                                            <ItemTemplate>
                                                                <telerik:RadNumericTextBox ID="rntbAppAmt" runat="server" Width="90px">
                                                                    <ClientEvents OnValueChanged="rntbAppAmt_OnValueChanged" />
                                                                    <EnabledStyle CssClass="RightAlign" />
                                                                </telerik:RadNumericTextBox>
                                                                <asp:HiddenField ID="hfItemIndex" runat="server" />
                                                                <asp:HiddenField ID="hfOpenAmt" runat="server" />
                                                            </ItemTemplate>
                                                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" Width="110px" />
                                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Right" Wrap="false" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridBoundColumn DataField="gl_date" FilterControlAltText="Filter gl_date column"
                                                            FilterControlWidth="70px" HeaderText="GL Date" SortExpression="gl_date" UniqueName="gl_date"
                                                            AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo">
                                                            <FilterTemplate>
                                                                <telerik:RadDatePicker ID="rdpGlDate" runat="server" Width="90px" MinDate="01-01-1990"
                                                                    MaxDate="01-01-3000" DatePopupButton-Visible="false">
                                                                    <DateInput ID="dirdpGlDate" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                                                                        ClientEvents-OnBlur="rdpGlDate_OnBlur">
                                                                    </DateInput>
                                                                </telerik:RadDatePicker>
                                                                <script type="text/javascript">
                                                                    function rdpGlDate_OnBlur(sender, args) {
                                                                        if (sender.get_value() != "") {
                                                                            var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                            var date = sender.get_selectedDate().format("MM-dd-yyyy");
                                                                            tableView.filter("gl_date", date, "EqualTo");
                                                                        }
                                                                        else {
                                                                            var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                            var date = sender.get_selectedDate();
                                                                            tableView.filter("gl_date", date, "NoFilter");
                                                                        }
                                                                    }
                                                                </script>
                                                            </FilterTemplate>
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="110px" />
                                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" Wrap="false" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridTemplateColumn DataField="cons_flag" FilterControlAltText="Filter cons_flag column"
                                                            HeaderText="Cons?" SortExpression="cons_flag" UniqueName="cons_flag" AutoPostBackOnFilter="true"
                                                            FilterControlWidth="110px" AllowFiltering="false">
                                                            <EditItemTemplate>
                                                                <asp:CheckBox ID="cbflag" runat="server" Enabled="false" CssClass="SmallCheckbox" />
                                                            </EditItemTemplate>
                                                            <ItemTemplate>
                                                                <asp:CheckBox ID="cbflag" runat="server" Enabled="false" Height="10px" CssClass="SmallCheckbox" />
                                                            </ItemTemplate>
                                                            <ItemStyle Width="60px" HorizontalAlign="Center" VerticalAlign="Top" />
                                                            <HeaderStyle Width="60px" Font-Bold="True" Wrap="false" VerticalAlign="Top" HorizontalAlign="Center" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridBoundColumn DataField="bil_typ_code" FilterControlAltText="Filter bil_typ_code column"
                                                            AutoPostBackOnFilter="true" HeaderText="Type" SortExpression="bil_typ_code" UniqueName="bil_typ_code"
                                                            FilterControlWidth="60px" CurrentFilterFunction="StartsWith">
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="100px" />
                                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" Wrap="false" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="cr_bill_num" FilterControlAltText="Filter cr_bill_num column"
                                                            FilterControlWidth="70px" HeaderText="CR for" SortExpression="cr_bill_num" UniqueName="cr_bill_num"
                                                            AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="110px" />
                                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" Wrap="false" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="bil_period_start_date" FilterControlAltText="Filter bil_period_start_date column"
                                                            AutoPostBackOnFilter="true" HeaderText="Start Date" SortExpression="bil_period_start_date"
                                                            UniqueName="bil_period_start_date" FilterControlWidth="70px" CurrentFilterFunction="EqualTo">
                                                            <FilterTemplate>
                                                                <telerik:RadDatePicker ID="rdpStartDate" runat="server" Width="90px" MinDate="01-01-1990"
                                                                    MaxDate="01-01-3000" DatePopupButton-Visible="false">
                                                                    <DateInput ID="dirdpStartDate" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                                                                        ClientEvents-OnBlur="rdpStartDate_OnBlur">
                                                                    </DateInput>
                                                                </telerik:RadDatePicker>
                                                                <script type="text/javascript">
                                                                    function rdpStartDate_OnBlur(sender, args) {
                                                                        if (sender.get_value() != "") {
                                                                            var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                            var date = sender.get_selectedDate().format("MM-dd-yyyy");
                                                                            tableView.filter("bil_period_start_date", date, "EqualTo");
                                                                        }
                                                                        else {
                                                                            var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                            var date = sender.get_selectedDate();
                                                                            tableView.filter("bil_period_start_date", date, "NoFilter");
                                                                        }
                                                                    }
                                                                </script>
                                                            </FilterTemplate>
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="110px" />
                                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" Wrap="false" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="bil_period_end_date" FilterControlAltText="Filter bil_period_end_date column"
                                                            AutoPostBackOnFilter="true" HeaderText="End Date" SortExpression="bil_period_end_date"
                                                            UniqueName="bil_period_end_date" FilterControlWidth="70px" CurrentFilterFunction="EqualTo">
                                                            <FilterTemplate>
                                                                <telerik:RadDatePicker ID="rdpEndDate" runat="server" Width="90px" MinDate="01-01-1990"
                                                                    MaxDate="01-01-3000" DatePopupButton-Visible="false">
                                                                    <DateInput ID="dirdpEndDate" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                                                                        ClientEvents-OnBlur="rdpEndDate_OnBlur">
                                                                    </DateInput>
                                                                </telerik:RadDatePicker>
                                                                <script type="text/javascript">
                                                                    function rdpEndDate_OnBlur(sender, args) {
                                                                        if (sender.get_value() != "") {
                                                                            var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                            var date = sender.get_selectedDate().format("MM-dd-yyyy");
                                                                            tableView.filter("bil_period_end_date", date, "EqualTo");
                                                                        }
                                                                        else {
                                                                            var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                            var date = sender.get_selectedDate();
                                                                            tableView.filter("bil_period_end_date", date, "NoFilter");
                                                                        }
                                                                    }
                                                                </script>
                                                            </FilterTemplate>
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="110px" />
                                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" Wrap="false" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="hfMaxAppAmt" HeaderText="hfMaxAppAmt" UniqueName="hfMaxAppAmt"
                                                            Display="false">
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="0px" />
                                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" Wrap="false" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="hfAppAmt" Display="false" HeaderText="hfAppAmt"
                                                            UniqueName="hfAppAmt">
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="0px" />
                                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" Wrap="false" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="bil_hdr_id" Display="false" HeaderText="bil_hdr_id"
                                                            UniqueName="bil_hdr_id">
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="0px" />
                                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" Wrap="false" />
                                                        </telerik:GridBoundColumn>
                                                    </Columns>
                                                </MasterTableView>
                                            </telerik:RadGrid>
                                            <asp:HiddenField ID="hfBillStatID" runat="server" Value="0" />
                                            <asp:HiddenField ID="hfBillTypID" runat="server" Value="0" />
                                            <asp:HiddenField ID="hfPreAppAmt" runat="server" Value="0" />
                                        </td>
                                    </tr>
                                    <tr align="center">
                                        <td style="text-align: right;">
                                            <telerik:RadButton ID="rbApplyAll" runat="server" Text="Apply All" Width="100px"
                                                AutoPostBack="false" OnClientClicking="rbApplyAll_OnClientClicking">
                                            </telerik:RadButton>
                                            <telerik:RadButton ID="rbSaveBillApp" runat="server" Text="Save" Width="100px" AutoPostBack="false"
                                                OnClientClicked="rbSaveBillApp_OnClientClicked">
                                            </telerik:RadButton>
                                        </td>
                                        <td style="text-align: left;">
                                            <telerik:RadButton ID="rbCancelBill" runat="server" Text="Cancel" Width="100px" AutoPostBack="false"
                                                OnClientClicking="rbCancelBill_OnClientClicking">
                                            </telerik:RadButton>
                                        </td>
                                    </tr>
                                </table>
                            </telerik:RadPageView>
                            <telerik:RadPageView ID="rpvQueryReceipts" runat="server" Width="100%">
                                <table id="tblQryReceipts" runat="server" width="100%">
                                    <tr>
                                        <td>
                                            <asp:Label ID="lblQryRec" runat="server" Text="Query Receipts"></asp:Label>
                                            <asp:ImageButton ID="ibSearchQryRec" runat="server" ImageUrl="~/Picture/FindImage.jpg"
                                                ToolTip="Search Receipt" ImageAlign="Bottom" Width="18px" Height="18px" OnClientClick="return ibSearchQryRec_OnClientClick(this);" />
                                        </td>
                                    </tr>
                                    <tr>
                                        <td>
                                            <telerik:RadGrid ID="rgQryReceipts" runat="server" Width="640px" AutoGenerateColumns="False"
                                                AllowSorting="false" GroupPanelPosition="Top" ResolvedRenderMode="Classic">
                                                <ClientSettings>
                                                    <Scrolling FrozenColumnsCount="3" AllowScroll="true" UseStaticHeaders="true" />
                                                    <ClientEvents OnGridCreated="rgQueryReceipts_OnGridCreated" OnCommand="rgQryReceipts_OnCommand" />
                                                </ClientSettings>
                                                <MasterTableView ClientDataKeyNames="REC_HDR_ID" TableLayout="Fixed">
                                                    <NoRecordsTemplate>
                                                        <div style="text-align: left">
                                                            No records to display.
                                                        </div>
                                                    </NoRecordsTemplate>
                                                    <Columns>
                                                        <telerik:GridBoundColumn DataField="REC_HDR_ID" FilterControlAltText="Filter column column"
                                                            HeaderText="REC_HDR_ID" UniqueName="REC_HDR_ID">
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="0px" />
                                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="GRP_NUM" FilterControlAltText="Filter GRP_NUM column"
                                                            HeaderText="Group Num" UniqueName="GRP_NUM">
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="100px" />
                                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="REP_LOC_CODE" FilterControlAltText="Filter REP_LOC_CODE column"
                                                            HeaderText="Location" UniqueName="REP_LOC_CODE">
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="100px" />
                                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="DOCUMENT_NUM" FilterControlAltText="Filter DOCUMENT_NUM column"
                                                            HeaderText="Document Num" UniqueName="DOCUMENT_NUM">
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="120px" />
                                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="AMOUNT" FilterControlAltText="Filter AMOUNT column"
                                                            HeaderText="Amount" UniqueName="AMOUNT" DataFormatString="{0:N}">
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="110px" />
                                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Right" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="REC_BCH_DATE" FilterControlAltText="Filter REC_BCH_DATE column"
                                                            HeaderText="Date" UniqueName="REC_BCH_DATE">
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="100px" />
                                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="REC_BCH_GL_DATE" FilterControlAltText="Filter REC_BCH_GL_DATE column"
                                                            HeaderText="GL Date" UniqueName="REC_BCH_GL_DATE">
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" />
                                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" />
                                                        </telerik:GridBoundColumn>
                                                    </Columns>
                                                </MasterTableView>
                                            </telerik:RadGrid>
                                            <asp:HiddenField ID="hfQryRecHdrID" runat="server" Value="0" />
                                        </td>
                                    </tr>
                                    <tr>
                                        <td>
                                            <asp:Label ID="lblAppliedBills" runat="server" Text="Applied Bills"></asp:Label>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td>
                                            <telerik:RadGrid ID="rgAppliedBills" runat="server" Width="880px" AllowFilteringByColumn="True" PagerStyle-Font-Bold="true"
                                                AllowSorting="true" AllowPaging="true" PageSize="100" GroupPanelPosition="Top" ResolvedRenderMode="Classic" onkeydown=" rgAppliedBills_OnKeyDown(this,event);">
                                                <GroupingSettings CaseSensitive="false" />
                                                <ClientSettings>
                                                    <Scrolling FrozenColumnsCount="3" UseStaticHeaders="true" AllowScroll="true" />
                                                    <Selecting AllowRowSelect="true" />
                                                    <ClientEvents OnGridCreated="rgQueryReceipts_OnGridCreated" OnCommand="rgAppliedBills_OnCommand"
                                                        OnRowSelected="rgAppliedBills_OnRowSelected" />
                                                </ClientSettings>
                                                <MasterTableView ClientDataKeyNames="BIL_HDR_ID,REC_HDR_ID" TableLayout="Fixed" AllowMultiColumnSorting="true"
                                                    CommandItemDisplay="Top">
                                                    <NoRecordsTemplate>
                                                        <div style="text-align: left">
                                                            No records to display.
                                                        </div>
                                                    </NoRecordsTemplate>
                                                    <CommandItemTemplate>
                                                        <table width="100%">
                                                            <tr>
                                                                <td align="left" style="white-space: nowrap;">
                                                                    <asp:LinkButton ID="lnkGetRecord" runat="server" Text="Get Record(F8)" CommandName="Rebind"
                                                                        OnClientClick="return lnkGetRecord_OnClientClicking(this)">
                                                                    </asp:LinkButton>
                                                                </td>
                                                                <td style="width: 70px" align="right">
                                                                    <asp:LinkButton ID="lbClearFilterAppBills" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                                        OnClientClick="return lbClearFilterAppBills_OnClientClick(this);"></asp:LinkButton>
                                                                </td>
                                                                <td style="width: 65px" align="right">
                                                                    <asp:LinkButton ID="lbAppBillsFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"
                                                                        OnClientClick="return lbAppBillsFilter_OnClientClick(this);"></asp:LinkButton>
                                                                </td>
                                                                <td style="width: 20px" align="right">
                                                                    <asp:ImageButton ID="ibRefreshButton" runat="server" ToolTip="Refresh" ImageUrl="~\Picture\Refresh.png"
                                                                        OnClientClick="return ibRefreshButton_OnClientClick(this);" />
                                                                </td>
                                                            </tr>
                                                        </table>
                                                    </CommandItemTemplate>
                                                    <Columns>
                                                        <telerik:GridBoundColumn DataField="REC_HDR_ID" FilterControlAltText="Filter REC_HDR_ID column"
                                                            FilterControlWidth="0px" HeaderText="REC_HDR_ID" UniqueName="REC_HDR_ID" CurrentFilterFunction="StartsWith"
                                                            AutoPostBackOnFilter="true" AllowFiltering="true">
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="0px" />
                                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="BIL_HDR_ID" FilterControlAltText="Filter BIL_HDR_ID column"
                                                            AllowFiltering="true" FilterControlWidth="0px" HeaderText="BIL_HDR_ID" UniqueName="BIL_HDR_ID"
                                                            AutoPostBackOnFilter="true">
                                                            <HeaderStyle Font-Bold="false" HorizontalAlign="Center" Width="0px" />
                                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="BILL_NUM" FilterControlAltText="Filter BILL_NUM column"
                                                            FilterControlWidth="70px" AllowFiltering="true" HeaderText="Bill Num" UniqueName="BILL_NUM"
                                                            CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="90px" />
                                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="BIL_TYP_CODE" FilterControlAltText="Filter BIL_TYP_CODE column"
                                                            FilterControlWidth="70px" HeaderText="Type" UniqueName="BIL_TYP_CODE" CurrentFilterFunction="StartsWith"
                                                            AutoPostBackOnFilter="true" AllowFiltering="true">
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="90px" />
                                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridDateTimeColumn DataField="BILL_DATE" FilterControlAltText="Filter BILL_DATE column"
                                                            FilterDateFormat="MM-dd-yyyy" HeaderText="Bill Date " SortExpression="BILL_DATE"
                                                            UniqueName="BILL_DATE" AutoPostBackOnFilter="true" AllowFiltering="true" FilterControlWidth="70%"
                                                            CurrentFilterFunction="EqualTo" PickerType="None" DataFormatString="{0:MM-dd-yyyy}"
                                                            DataType="System.DateTime" AndCurrentFilterFunction="EqualTo">
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                                Width="90px" />
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="90px" />
                                                        </telerik:GridDateTimeColumn>
                                                        <telerik:GridBoundColumn DataField="BILL_AMOUNT" FilterControlAltText="Filter BILL_AMOUNT column"
                                                            FilterControlWidth="70px" DataFormatString="{0:N}" HeaderText="Bill Amt" UniqueName="BILL_AMOUNT"
                                                            CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true" AllowFiltering="true">
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="90px" />
                                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Right" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="APPLIED_AMOUNT" FilterControlAltText="Filter APPLIED_AMOUNT column"
                                                            FilterControlWidth="70px" DataFormatString="{0:N}" HeaderText="Applied Amt" UniqueName="APPLIED_AMOUNT"
                                                            CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true" AllowFiltering="true">
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="100px" />
                                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Right" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridDateTimeColumn DataField="BIL_PERIOD_START_DATE" FilterControlAltText="Filter BIL_PERIOD_START_DATE column"
                                                            FilterDateFormat="MM-dd-yyyy" HeaderText="Start Date" SortExpression="BIL_PERIOD_START_DATE"
                                                            UniqueName="BIL_PERIOD_START_DATE" AutoPostBackOnFilter="true" AllowFiltering="true"
                                                            FilterControlWidth="70%" CurrentFilterFunction="EqualTo" PickerType="None" DataFormatString="{0:MM-dd-yyyy}"
                                                            DataType="System.DateTime" AndCurrentFilterFunction="EqualTo">
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                                Width="90px" />
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="90px" />
                                                        </telerik:GridDateTimeColumn>
                                                        <telerik:GridDateTimeColumn DataField="BIL_PERIOD_END_DATE" FilterControlAltText="Filter BIL_PERIOD_END_DATE column"
                                                            FilterDateFormat="MM-dd-yyyy" HeaderText="End Date" AllowFiltering="true" SortExpression="BIL_PERIOD_END_DATE"
                                                            UniqueName="BIL_PERIOD_END_DATE" AutoPostBackOnFilter="true" FilterControlWidth="70%"
                                                            CurrentFilterFunction="EqualTo" PickerType="None" DataFormatString="{0:MM-dd-yyyy}"
                                                            DataType="System.DateTime" AndCurrentFilterFunction="EqualTo">
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                                Width="90px" />
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="90px" />
                                                        </telerik:GridDateTimeColumn>
                                                        <telerik:GridDateTimeColumn DataField="GL_DATE" FilterControlAltText="Filter GL_DATE column"
                                                            FilterDateFormat="MM-dd-yyyy" HeaderText="GL Date " SortExpression="GL_DATE"
                                                            UniqueName="GL_DATE" AutoPostBackOnFilter="true" AllowFiltering="true" FilterControlWidth="70%"
                                                            CurrentFilterFunction="EqualTo" PickerType="None" DataFormatString="{0:MM-dd-yyyy}"
                                                            DataType="System.DateTime" AndCurrentFilterFunction="EqualTo">
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                                Width="90px" />
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="90px" />
                                                        </telerik:GridDateTimeColumn>
                                                    </Columns>
                                                </MasterTableView>
                                            </telerik:RadGrid>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td>
                                            <asp:Label ID="lblQryRecBillDet" runat="server" Text="Bill Applications by Date"></asp:Label>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td>
                                            <telerik:RadGrid ID="rgQryRecBillDet" runat="server" Width="220px" AutoGenerateColumns="False"
                                                AllowSorting="false" GroupPanelPosition="Top" ResolvedRenderMode="Classic">
                                                <ClientSettings>
                                                    <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                                    <ClientEvents OnGridCreated="rgQueryReceipts_OnGridCreated" OnCommand="rgQryRecBillDet_OnCommand" />
                                                </ClientSettings>
                                                <MasterTableView TableLayout="Fixed" ClientDataKeyNames="REC_HDR_ID,BIL_HDR_ID ">
                                                    <NoRecordsTemplate>
                                                        <div style="text-align: left">
                                                            No records to display.
                                                        </div>
                                                    </NoRecordsTemplate>
                                                    <Columns>
                                                        <telerik:GridBoundColumn DataField="REC_HDR_ID" FilterControlAltText="Filter REC_HDR_ID column"
                                                            FilterControlWidth="0px" HeaderText="REC_HDR_ID" UniqueName="REC_HDR_ID" AutoPostBackOnFilter="false">
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="0px" />
                                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="BIL_HDR_ID" FilterControlAltText="Filter BIL_HDR_ID column"
                                                            FilterControlWidth="0px" HeaderText="BIL_HDR_ID" UniqueName="BIL_HDR_ID" AutoPostBackOnFilter="false">
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="0px" />
                                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="GL_DATE" FilterControlAltText="Filter GL_DATE column"
                                                            HeaderText="Date" UniqueName="GL_DATE">
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="70px" />
                                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="APPLIED_AMOUNT" FilterControlAltText="Filter APPLIED_AMOUNT column"
                                                            DataFormatString="{0:N}" HeaderText="Applied Amount" UniqueName="APPLIED_AMOUNT">
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="75px" />
                                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Right" />
                                                        </telerik:GridBoundColumn>
                                                    </Columns>
                                                </MasterTableView>
                                            </telerik:RadGrid>
                                        </td>
                                    </tr>
                                </table>
                            </telerik:RadPageView>
                            <telerik:RadPageView ID="rpvQueryBills" runat="server" Width="100%">
                                <table id="tblQryBills" runat="server" width="100%">
                                    <tr>
                                        <td style="width: 930px;">
                                            <uc:ucBillHeadersView ID="ucBillHeadersView" runat="server" />
                                            <asp:HiddenField ID="hfQryBilHdrID" runat="server" Value="0" />
                                        </td>
                                    </tr>
                                    <tr>
                                        <td>
                                            <asp:Label ID="lblAppliedReceipts" runat="server" Text="Applied Receipts"></asp:Label>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td>
                                            <telerik:RadGrid ID="rgAppliedReceipts" runat="server" Width="800px" AutoGenerateColumns="False"
                                                AllowSorting="true" GroupPanelPosition="Top" ResolvedRenderMode="Classic" AllowFilteringByColumn="true"
                                                PagerStyle-AlwaysVisible="true" onkeydown="rgAppliedReceipts_OnKeyDown(this,event);">
                                                <ClientSettings>
                                                    <Scrolling FrozenColumnsCount="3" AllowScroll="true" UseStaticHeaders="true" />
                                                    <Selecting AllowRowSelect="true" />
                                                    <ClientEvents OnGridCreated="rgBillReciepts_OnGridCreated" OnCommand="rgAppliedReceipts_OnCommand"
                                                        OnRowSelected="rgAppliedReceipts_OnRowSelected" />
                                                </ClientSettings>
                                                <GroupingSettings CaseSensitive="false" />
                                                <MasterTableView ClientDataKeyNames="REC_HDR_ID,BIL_HDR_ID" TableLayout="Fixed" AllowMultiColumnSorting="true"
                                                    CommandItemDisplay="Top">
                                                    <NoRecordsTemplate>
                                                        <div style="text-align: left">
                                                            No records to display.
                                                        </div>
                                                    </NoRecordsTemplate>
                                                    <CommandItemTemplate>
                                                        <table width="100%">
                                                            <tr>
                                                                <td align="left" style="white-space: nowrap;">
                                                                    <asp:LinkButton ID="lnkGetRec" runat="server" Text="Get Record(F8)" CommandName="Rebind"
                                                                        OnClientClick="return lnkGetRec_OnClientClicking(this);">
                                                                    </asp:LinkButton>
                                                                </td>
                                                                <td></td>
                                                                <td style="width: 70px" align="right">
                                                                    <asp:LinkButton ID="lbClearFilterAppRec" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                                        OnClientClick="return lbClearFilterAppRec_OnClientClick(this);" Visible="true"></asp:LinkButton>
                                                                </td>
                                                                <td style="width: 65px" align="right">
                                                                    <asp:LinkButton ID="lbAppRecFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"
                                                                        OnClientClick="return lbAppRecFilter_OnClientClick(this);" Visible="true"></asp:LinkButton>
                                                                </td>
                                                                <td style="width: 20px" align="right">
                                                                    <asp:ImageButton ID="ibRefreshBut" runat="server" ToolTip="Refresh" ImageUrl="~\Picture\Refresh.png"
                                                                        OnClientClick="return ibRefreshBut_OnClientClick(this);" Visible="true" />
                                                                </td>
                                                            </tr>
                                                        </table>
                                                    </CommandItemTemplate>
                                                    <Columns>
                                                        <telerik:GridBoundColumn DataField="BIL_HDR_ID" FilterControlAltText="Filter BIL_HDR_ID column"
                                                            HeaderText="BIL_HDR_ID" UniqueName="BIL_HDR_ID" AutoPostBackOnFilter="true" AllowFiltering="true">
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="0px" />
                                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="REC_HDR_ID" FilterControlAltText="Filter REC_HDR_ID column"
                                                            HeaderText="REC_HDR_ID" UniqueName="REC_HDR_ID" AutoPostBackOnFilter="true" AllowFiltering="true">
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="0px" />
                                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="DOCUMENT_NUM" FilterControlAltText="Filter DOCUMENT_NUM column"
                                                            HeaderText="Doc Num" UniqueName="DOCUMENT_NUM" AutoPostBackOnFilter="true" AllowFiltering="true"
                                                            CurrentFilterFunction="StartsWith">
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="100px" />
                                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridDateTimeColumn DataField="REC_BCH_DATE" FilterControlAltText="Filter REC_BCH_DATE column"
                                                            FilterDateFormat="MM-dd-yyyy" HeaderText="Recd Date " SortExpression="REC_BCH_DATE"
                                                            UniqueName="REC_BCH_DATE" AutoPostBackOnFilter="true" AllowFiltering="true" FilterControlWidth="70%"
                                                            CurrentFilterFunction="EqualTo" PickerType="None" DataFormatString="{0:MM-dd-yyyy}"
                                                            DataType="System.DateTime" AndCurrentFilterFunction="EqualTo">
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                                Width="120px" />
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="120px" />
                                                        </telerik:GridDateTimeColumn>
                                                        <telerik:GridBoundColumn DataField="AMOUNT" FilterControlAltText="Filter AMOUNT column"
                                                            HeaderText="Recd Amt" UniqueName="AMOUNT" DataFormatString="{0:N}" AutoPostBackOnFilter="true"
                                                            AllowFiltering="true" CurrentFilterFunction="EqualTo">
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="100px" />
                                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Right" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="APPLIED_AMOUNT" FilterControlAltText="Filter APPLIED_AMOUNT column"
                                                            AutoPostBackOnFilter="true" AllowFiltering="true" DataFormatString="{0:N}" HeaderText="Applied Amt"
                                                            UniqueName="APPLIED_AMOUNT" CurrentFilterFunction="EqualTo">
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="100px" />
                                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Right" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridDateTimeColumn DataField="GL_DATE" FilterControlAltText="Filter GL_DATE column"
                                                            FilterDateFormat="MM-dd-yyyy" HeaderText="GL Date " SortExpression="GL_DATE"
                                                            UniqueName="GL_DATE" AutoPostBackOnFilter="true" AllowFiltering="true" FilterControlWidth="70%"
                                                            CurrentFilterFunction="EqualTo" PickerType="None" DataFormatString="{0:MM-dd-yyyy}"
                                                            DataType="System.DateTime" AndCurrentFilterFunction="EqualTo">
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                                Width="120px" />
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="120px" />
                                                        </telerik:GridDateTimeColumn>
                                                        <telerik:GridBoundColumn DataField="PAYMENT_TYPE" FilterControlAltText="Filter PAYMENT_TYPE column"
                                                            AutoPostBackOnFilter="true" AllowFiltering="true" HeaderText="Payment Type" UniqueName="PAYMENT_TYPE"
                                                            CurrentFilterFunction="StartsWith">
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="100px" />
                                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" />
                                                        </telerik:GridBoundColumn>
                                                    </Columns>
                                                </MasterTableView>
                                            </telerik:RadGrid>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td>
                                            <asp:Label ID="lblQryBilRecDet" runat="server" Text="Bill Applications by Date"></asp:Label>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td>
                                            <telerik:RadGrid ID="rgQryBilRecDet" runat="server" Width="220px" AutoGenerateColumns="False"
                                                AllowSorting="false" GroupPanelPosition="Top" ResolvedRenderMode="Classic">
                                                <ClientSettings>
                                                    <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                                    <ClientEvents OnGridCreated="rgBillReciepts_OnGridCreated" OnCommand="rgQryBilRecDet_OnCommand" />
                                                </ClientSettings>
                                                <MasterTableView TableLayout="Fixed" ClientDataKeyNames="REC_HDR_ID">
                                                    <NoRecordsTemplate>
                                                        <div style="text-align: left">
                                                            No records to display.
                                                        </div>
                                                    </NoRecordsTemplate>
                                                    <Columns>
                                                        <telerik:GridBoundColumn DataField="REC_HDR_ID" FilterControlAltText="Filter REC_HDR_ID column"
                                                            HeaderText="REC_HDR_ID" UniqueName="REC_HDR_ID">
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="0px" />
                                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="GL_DATE" FilterControlAltText="Filter column column"
                                                            HeaderText="Date" UniqueName="GL_DATE">
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="70px" />
                                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="APPLIED_AMOUNT" FilterControlAltText="Filter column column"
                                                            DataFormatString="{0:N}" HeaderText="Applied Amount" UniqueName="APPLIED_AMOUNT">
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="75px" />
                                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Right" />
                                                        </telerik:GridBoundColumn>
                                                    </Columns>
                                                </MasterTableView>
                                            </telerik:RadGrid>
                                        </td>
                                    </tr>
                                </table>
                            </telerik:RadPageView>
                            <telerik:RadPageView ID="rpvReverseReceipt" runat="server" Width="100%">
                                <table id="tblReverseRec" runat="server" width="100%">
                                    <tr>
                                        <td>
                                            <asp:Label ID="lblReverseRec" runat="server" Text="Reverse Receipt"></asp:Label>
                                            <asp:ImageButton ID="ibReverseRec" runat="server" ImageUrl="~/Picture/FindImage.jpg"
                                                ToolTip="Search Receipt" ImageAlign="Bottom" Width="18px" Height="18px" OnClientClick="return ibReverseRec_OnClientClick(this);" />
                                        </td>
                                    </tr>
                                    <tr>
                                        <td>
                                            <telerik:RadGrid ID="rgReverseRec" runat="server" Width="640px" AutoGenerateColumns="False"
                                                AllowSorting="false" GroupPanelPosition="Top" ResolvedRenderMode="Classic">
                                                <ClientSettings>
                                                    <Scrolling FrozenColumnsCount="3" AllowScroll="true" UseStaticHeaders="true" />
                                                    <ClientEvents OnGridCreated="rgReverseRec_OnGridCreated" OnCommand="rgReverseRec_OnCommand" />
                                                </ClientSettings>
                                                <MasterTableView ClientDataKeyNames="REC_HDR_ID" TableLayout="Fixed">
                                                    <NoRecordsTemplate>
                                                        <div style="text-align: left">
                                                            No records to display.
                                                        </div>
                                                    </NoRecordsTemplate>
                                                    <Columns>
                                                        <telerik:GridBoundColumn DataField="GRP_NUM" FilterControlAltText="Filter GRP_NUM column"
                                                            HeaderText="Group Num" UniqueName="GRP_NUM">
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="100px" />
                                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="REP_LOC_CODE" FilterControlAltText="Filter REP_LOC_CODE column"
                                                            HeaderText="Location" UniqueName="REP_LOC_CODE">
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="100px" />
                                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="DOCUMENT_NUM" FilterControlAltText="Filter DOCUMENT_NUM column"
                                                            HeaderText="Document Num" UniqueName="DOCUMENT_NUM">
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="120px" />
                                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="AMOUNT" FilterControlAltText="Filter AMOUNT column"
                                                            HeaderText="Amount" UniqueName="AMOUNT" DataFormatString="{0:N}">
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="110px" />
                                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Right" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="REC_BCH_DATE" FilterControlAltText="Filter REC_BCH_DATE column"
                                                            HeaderText="Date" UniqueName="REC_BCH_DATE">
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="100px" />
                                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="GL_DATE" FilterControlAltText="Filter GL_DATE column"
                                                            HeaderText="GL Date" UniqueName="REC_BCH_GL_DATE">
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" />
                                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" />
                                                        </telerik:GridBoundColumn>
                                                    </Columns>
                                                </MasterTableView>
                                            </telerik:RadGrid>
                                            <asp:HiddenField ID="hfRevRecHdrID" runat="server" Value="0" />
                                        </td>
                                    </tr>
                                    <tr>
                                        <td>
                                            <asp:Label ID="lblBillsToRev" runat="server" Text="Bills to Reverse"></asp:Label>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td>
                                            <telerik:RadGrid ID="rgExpBillApp" runat="server" Width="950px" AutoGenerateColumns="False" PagerStyle-Font-Bold="true"
                                                AllowSorting="true" GroupPanelPosition="Top" AllowPaging="true" PageSize="100" AllowFilteringByColumn="true" ResolvedRenderMode="Classic"
                                                onkeydown="rgExpBillApp_OnKeyDown(event);">
                                                <ClientSettings>
                                                    <Scrolling FrozenColumnsCount="3" AllowScroll="true" UseStaticHeaders="true" />
                                                    <Selecting AllowRowSelect="true" />
                                                    <ClientEvents OnGridCreated="rgReverseRec_OnGridCreated" OnCommand="rgExpBillApp_OnCommand" />
                                                </ClientSettings>
                                                <GroupingSettings CaseSensitive="false" />
                                                <MasterTableView ClientDataKeyNames="BIL_HDR_ID" TableLayout="Fixed" AllowMultiColumnSorting="true"
                                                    CommandItemDisplay="Top">
                                                    <NoRecordsTemplate>
                                                        <div style="text-align: left">
                                                            No records to display.
                                                        </div>
                                                    </NoRecordsTemplate>
                                                    <CommandItemTemplate>
                                                        <table width="100%">
                                                            <tr>
                                                                <td align="left" style="white-space: nowrap;">
                                                                    <asp:LinkButton ID="lnkGetRecd" runat="server" Text="Get Record(F8)" CommandName="Rebind"
                                                                        OnClientClick="return lnkGetRecd_OnClientClicking(this);">
                                                                    </asp:LinkButton>
                                                                </td>
                                                                <td style="width: 70px" align="right">
                                                                    <asp:LinkButton ID="lbClearFilterRevRec" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                                        OnClientClick="return lbClearFilterRevRec_OnClientClick(this);"></asp:LinkButton>
                                                                </td>
                                                                <td style="width: 65px" align="right">
                                                                    <asp:LinkButton ID="lbRevRecFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"
                                                                        OnClientClick="return lbRevRecFilter_OnClientClick(this);"></asp:LinkButton>
                                                                </td>
                                                                <td style="width: 20px" align="right">
                                                                    <asp:ImageButton ID="ibRefrshButton" runat="server" ToolTip="Refresh" ImageUrl="~\Picture\Refresh.png"
                                                                        OnClientClick="return ibRefrshButton_OnClientClick(this);" />
                                                                </td>
                                                            </tr>
                                                        </table>
                                                    </CommandItemTemplate>
                                                    <Columns>
                                                        <telerik:GridBoundColumn DataField="BILL_NUM" FilterControlAltText="Filter BILL_NUM column"
                                                            HeaderText="Bill Num" UniqueName="BILL_NUM" AutoPostBackOnFilter="true" AllowFiltering="true"
                                                            FilterControlWidth="70px" CurrentFilterFunction="StartsWith">
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="107px" />
                                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="BIL_TYP_CODE" FilterControlAltText="Filter BIL_TYP_CODE column"
                                                            HeaderText="Type" UniqueName="BIL_TYP_CODE" AutoPostBackOnFilter="true" AllowFiltering="true"
                                                            FilterControlWidth="60px" CurrentFilterFunction="StartsWith">
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="97px" />
                                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridDateTimeColumn DataField="BILL_DATE" FilterControlAltText="Filter BILL_DATE column"
                                                            FilterDateFormat="MM-dd-yyyy" HeaderText="Bill Date " SortExpression="BILL_DATE"
                                                            UniqueName="BILL_DATE" AutoPostBackOnFilter="true" AllowFiltering="true" FilterControlWidth="70%"
                                                            CurrentFilterFunction="EqualTo" PickerType="None" DataFormatString="{0:MM-dd-yyyy}"
                                                            DataType="System.DateTime" AndCurrentFilterFunction="EqualTo">
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                                Width="120px" />
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="120px" />
                                                        </telerik:GridDateTimeColumn>
                                                        <telerik:GridBoundColumn DataField="BILL_AMOUNT" FilterControlAltText="Filter BILL_AMOUNT column"
                                                            FilterControlWidth="70px" DataFormatString="{0:N}" HeaderText="Bill Amt" UniqueName="BILL_AMOUNT"
                                                            AutoPostBackOnFilter="true" AllowFiltering="true" CurrentFilterFunction="EqualTo">
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="107px" />
                                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Right" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="APPLIED_AMT" FilterControlAltText="Filter APPLIED_AMT column"
                                                            FilterControlWidth="70px" DataFormatString="{0:N}" HeaderText="Applied Amt" UniqueName="APPLIED_AMT"
                                                            AutoPostBackOnFilter="true" AllowFiltering="true" CurrentFilterFunction="EqualTo">
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="107px" />
                                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Right" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridDateTimeColumn DataField="BIL_PERIOD_START_DATE" FilterControlAltText="Filter BIL_PERIOD_START_DATE column"
                                                            FilterDateFormat="MM-dd-yyyy" HeaderText="Start Date " SortExpression="BIL_PERIOD_START_DATE"
                                                            UniqueName="BIL_PERIOD_START_DATE" AutoPostBackOnFilter="true" AllowFiltering="true"
                                                            FilterControlWidth="70%" CurrentFilterFunction="EqualTo" PickerType="None" DataFormatString="{0:MM-dd-yyyy}"
                                                            DataType="System.DateTime" AndCurrentFilterFunction="EqualTo">
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                                Width="120px" />
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="120px" />
                                                        </telerik:GridDateTimeColumn>
                                                        <telerik:GridDateTimeColumn DataField="BIL_PERIOD_END_DATE" FilterControlAltText="Filter BIL_PERIOD_END_DATE column"
                                                            FilterDateFormat="MM-dd-yyyy" HeaderText="End Date " SortExpression="BIL_PERIOD_END_DATE"
                                                            UniqueName="BIL_PERIOD_END_DATE" AutoPostBackOnFilter="true" AllowFiltering="true"
                                                            FilterControlWidth="70%" CurrentFilterFunction="EqualTo" PickerType="None" DataFormatString="{0:MM-dd-yyyy}"
                                                            DataType="System.DateTime" AndCurrentFilterFunction="EqualTo">
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                                Width="120px" />
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="120px" />
                                                        </telerik:GridDateTimeColumn>
                                                        <telerik:GridDateTimeColumn DataField="GL_DATE" FilterControlAltText="Filter GL_DATE column"
                                                            FilterDateFormat="MM-dd-yyyy" HeaderText="GL Date " SortExpression="GL_DATE"
                                                            UniqueName="GL_DATE" AutoPostBackOnFilter="true" AllowFiltering="true" FilterControlWidth="70%"
                                                            CurrentFilterFunction="EqualTo" PickerType="None" DataFormatString="{0:MM-dd-yyyy}"
                                                            DataType="System.DateTime" AndCurrentFilterFunction="EqualTo">
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                                Width="120px" />
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="120px" />
                                                        </telerik:GridDateTimeColumn>
                                                    </Columns>
                                                </MasterTableView>
                                            </telerik:RadGrid>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td>
                                            <table width="900px">
                                                <tr>
                                                    <td style="width: 700px"></td>
                                                    <td>
                                                        <telerik:RadButton ID="rbReverseRec" runat="server" Text="Reverse" Width="100px"
                                                            OnClientClicking="rbReverseRec_OnClientClicking" AutoPostBack="false">
                                                        </telerik:RadButton>
                                                    </td>
                                                </tr>
                                            </table>
                                        </td>
                                    </tr>
                                </table>
                            </telerik:RadPageView>
                            <telerik:RadPageView ID="rpvUnapplyReceipt" runat="server" Width="100%">
                                <table id="tblUnappRec" runat="server" width="100%" style="table-layout: fixed;">
                                    <tr>
                                        <td>
                                            <asp:Label ID="lblUnappRec" runat="server" Text="Unapply Receipt"></asp:Label>
                                            <asp:ImageButton ID="ibUnappRec" runat="server" ImageUrl="~/Picture/FindImage.jpg"
                                                ToolTip="Search Receipt" ImageAlign="Bottom" Width="18px" Height="18px" OnClientClick="return ibUnappRec_OnClientClick(this);" />
                                        </td>
                                    </tr>
                                    <tr>
                                        <td>
                                            <telerik:RadGrid ID="rgUnappRec" runat="server" Width="750px" AutoGenerateColumns="False"
                                                AllowSorting="false" GroupPanelPosition="Top" ResolvedRenderMode="Classic">
                                                <ClientSettings>
                                                    <Scrolling FrozenColumnsCount="3" AllowScroll="true" UseStaticHeaders="true" />
                                                    <ClientEvents OnGridCreated=" rgUnappRec_OnGridCreated" OnCommand="rgUnappRec_OnCommand" />
                                                </ClientSettings>
                                                <MasterTableView ClientDataKeyNames="REC_HDR_ID" TableLayout="Fixed">
                                                    <Columns>
                                                        <telerik:GridBoundColumn DataField="REC_HDR_ID" FilterControlAltText="Filter column column"
                                                            HeaderText="REC_HDR_ID" UniqueName="REC_HDR_ID">
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="0px" />
                                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="GRP_NUM" FilterControlAltText="Filter column column"
                                                            HeaderText="Group Num" UniqueName="GRP_NUM">
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="100px" />
                                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="REP_LOC_CODE" FilterControlAltText="Filter column column"
                                                            HeaderText="Location" UniqueName="REP_LOC_CODE">
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="100px" />
                                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="DOCUMENT_NUM" FilterControlAltText="Filter column column"
                                                            HeaderText="Document Num" UniqueName="DOCUMENT_NUM">
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="120px" />
                                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="AMOUNT" FilterControlAltText="Filter column column"
                                                            HeaderText="Amount" UniqueName="AMOUNT" DataFormatString="{0:N}">
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="110px" />
                                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Right" />
                                                        </telerik:GridBoundColumn>
                                                         <telerik:GridBoundColumn DataField="OPEN_AMOUNT" FilterControlAltText="Filter OPEN_AMOUNT column"
                                                            HeaderText="Open Amount" UniqueName="OPEN_AMOUNT">
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="110px" />
                                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Right" Wrap="false" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="REC_BCH_DATE" FilterControlAltText="Filter column column"
                                                            HeaderText="Date" UniqueName="REC_BCH_DATE">
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="100px" />
                                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="GL_DATE" FilterControlAltText="Filter column column"
                                                            HeaderText="GL Date" UniqueName="GL_DATE">
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" />
                                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" />
                                                        </telerik:GridBoundColumn>
                                                    </Columns>
                                                </MasterTableView>
                                            </telerik:RadGrid>
                                            <asp:HiddenField ID="hfUnappRecHdrID" runat="server" Value="0" />
                                        </td>
                                    </tr>
                                    <tr>
                                        <td>
                                            <asp:Label ID="lblBillsToUnapp" runat="server" Text="Bills to Unapply"></asp:Label>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td>
                                            <telerik:RadGrid ID="rgBillsToUnapp" runat="server" Width="100%" AutoGenerateColumns="False"
                                                AllowSorting="true" GroupPanelPosition="Top" AllowFilteringByColumn="true" ResolvedRenderMode="Classic"
                                                PagerStyle-Mode="NextPrevAndNumeric" PagerStyle-PageButtonCount="10" PagerStyle-Font-Bold="true" AllowMultiRowSelection="true"
                                                AllowPaging="true" PageSize="100" onkeydown="rgBillsToUnapp_OnKeyDown(event);">
                                                <GroupingSettings CaseSensitive="false" />
                                                <ClientSettings AllowKeyboardNavigation="true">
                                                    <Scrolling FrozenColumnsCount="3" AllowScroll="true" UseStaticHeaders="true" />
                                                    <Selecting AllowRowSelect="true" />
                                                    <ClientEvents OnGridCreated=" rgUnappRec_OnGridCreated" OnCommand="rgBillsToUnapp_OnCommand" />
                                                    <KeyboardNavigationSettings EnableKeyboardShortcuts="true" MoveDownKey="DownArrow"
                                                        MoveUpKey="UpArrow" />
                                                </ClientSettings>
                                                <MasterTableView ClientDataKeyNames="BIL_HDR_ID" TableLayout="Fixed" AllowMultiColumnSorting="true"
                                                    CommandItemDisplay="Top">
                                                    <CommandItemTemplate>
                                                        <table width="100%">
                                                            <tr>
                                                                <td align="left" style="white-space: nowrap;">
                                                                    <asp:LinkButton ID="lnkGetRecrd" runat="server" Text="Get Record(F8)" CommandName="Rebind"
                                                                        OnClientClick="return lnkGetRecrd_OnClientClicking(this);">
                                                                    </asp:LinkButton>
                                                                </td>
                                                                <td style="width: 70px" align="right">
                                                                    <asp:LinkButton ID="lbClearFilterUnappBil" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                                        OnClientClick="return lbClearFilterUnappBil_OnClientClick(this);"></asp:LinkButton>
                                                                </td>
                                                                <td style="width: 65px" align="right">
                                                                    <asp:LinkButton ID="lbUnappBilFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"
                                                                        OnClientClick="return lbUnappBilFilter_OnClientClick(this);"></asp:LinkButton>
                                                                </td>
                                                                <td style="width: 20px" align="right">
                                                                    <asp:ImageButton ID="ibRefButton" runat="server" ToolTip="Refresh" ImageUrl="~\Picture\Refresh.png"
                                                                        OnClientClick="return ibRefButton_OnClientClick(this);" />
                                                                </td>
                                                            </tr>
                                                        </table>
                                                    </CommandItemTemplate>
                                                    <Columns>
                                                        <telerik:GridClientSelectColumn UniqueName="Sel" HeaderStyle-HorizontalAlign="Center"
                                                            ItemStyle-HorizontalAlign="Center" HeaderStyle-Width="60px" ItemStyle-VerticalAlign="Top">
                                                        </telerik:GridClientSelectColumn>
                                                        <telerik:GridBoundColumn DataField="BILL_NUM" FilterControlAltText="Filter BILL_NUM column"
                                                            HeaderText="Bill Num" UniqueName="BILL_NUM" AutoPostBackOnFilter="true" AllowFiltering="true"
                                                            FilterControlWidth="70px" CurrentFilterFunction="StartsWith">
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="110px" />
                                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="BIL_TYP_CODE" FilterControlAltText="Filter BIL_TYP_CODE column"
                                                            HeaderText="Type" UniqueName="BIL_TYP_CODE" AutoPostBackOnFilter="true" AllowFiltering="true"
                                                            FilterControlWidth="60px" CurrentFilterFunction="StartsWith">
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="100px" />
                                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridDateTimeColumn DataField="BILL_DATE" FilterControlAltText="Filter BILL_DATE column"
                                                            FilterDateFormat="MM-dd-yyyy" HeaderText="Bill Date " SortExpression="BILL_DATE"
                                                            UniqueName="BILL_DATE" AutoPostBackOnFilter="true" AllowFiltering="true" FilterControlWidth="70%"
                                                            CurrentFilterFunction="EqualTo" PickerType="None" DataFormatString="{0:MM-dd-yyyy}"
                                                            DataType="System.DateTime" AndCurrentFilterFunction="EqualTo">
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                                Width="120px" />
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="120px" />
                                                        </telerik:GridDateTimeColumn>
                                                        <telerik:GridBoundColumn DataField="BILL_AMOUNT" FilterControlAltText="Filter BILL_AMOUNT column"
                                                            FilterControlWidth="70px" DataFormatString="{0:N}" HeaderText="Bill Amt" UniqueName="BILL_AMOUNT"
                                                            AutoPostBackOnFilter="true" AllowFiltering="true" CurrentFilterFunction="EqualTo">
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="110px" />
                                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Right" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="APPLIED_AMT" FilterControlAltText="Filter APPLIED_AMT column"
                                                            FilterControlWidth="70px" DataFormatString="{0:N}" HeaderText="Applied Amt" UniqueName="APPLIED_AMT"
                                                            AutoPostBackOnFilter="true" AllowFiltering="true" CurrentFilterFunction="EqualTo">
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="110px" />
                                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Right" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="OPEN_AMT" FilterControlAltText="Filter OPEN_AMT column"
                                                            FilterControlWidth="70px" DataFormatString="{0:N}" HeaderText="Open Amount" UniqueName="OPEN_AMT"
                                                            AutoPostBackOnFilter="true" AllowFiltering="true" CurrentFilterFunction="EqualTo">
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="110px" />
                                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Right" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridDateTimeColumn DataField="BIL_PERIOD_START_DATE" FilterControlAltText="Filter BIL_PERIOD_START_DATE column"
                                                            FilterDateFormat="MM-dd-yyyy" HeaderText="Start Date " SortExpression="BIL_PERIOD_START_DATE"
                                                            UniqueName="BIL_PERIOD_START_DATE" AutoPostBackOnFilter="true" AllowFiltering="true"
                                                            FilterControlWidth="70%" CurrentFilterFunction="EqualTo" PickerType="None" DataFormatString="{0:MM-dd-yyyy}"
                                                            DataType="System.DateTime" AndCurrentFilterFunction="EqualTo">
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                                Width="120px" />
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="120px" />
                                                        </telerik:GridDateTimeColumn>
                                                        <telerik:GridDateTimeColumn DataField="BILL_PERIOD_END_DATE" FilterControlAltText="Filter BILL_PERIOD_END_DATE column"
                                                            FilterDateFormat="MM-dd-yyyy" HeaderText="End Date " SortExpression="BILL_PERIOD_END_DATE"
                                                            UniqueName="BILL_PERIOD_END_DATE" AutoPostBackOnFilter="true" AllowFiltering="true"
                                                            FilterControlWidth="70%" CurrentFilterFunction="EqualTo" PickerType="None" DataFormatString="{0:MM-dd-yyyy}"
                                                            DataType="System.DateTime" AndCurrentFilterFunction="EqualTo">
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                                Width="120px" />
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="120px" />
                                                        </telerik:GridDateTimeColumn>
                                                        <telerik:GridDateTimeColumn DataField="GL_DATE" FilterControlAltText="Filter GL_DATE column"
                                                            FilterDateFormat="MM-dd-yyyy" HeaderText="GL Date " SortExpression="GL_DATE"
                                                            UniqueName="GL_DATE" AutoPostBackOnFilter="true" AllowFiltering="true" FilterControlWidth="70%"
                                                            CurrentFilterFunction="EqualTo" PickerType="None" DataFormatString="{0:MM-dd-yyyy}"
                                                            DataType="System.DateTime" AndCurrentFilterFunction="EqualTo">
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                                Width="120px" />
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="120px" />
                                                        </telerik:GridDateTimeColumn>
                                                    </Columns>
                                                </MasterTableView>
                                            </telerik:RadGrid>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td align="center">
                                            <telerik:RadButton ID="rbUnappBill" runat="server" Text="Unapply" OnClientClicking="rbUnappBill_OnClientClicking"
                                                AutoPostBack="false">
                                            </telerik:RadButton>
                                        </td>
                                    </tr>

                                </table>
                            </telerik:RadPageView>
                        </telerik:RadMultiPage>
                    </td>
                </tr>
            </table>
            <table id="tblList" runat="server" width="100%">
                <tr>
                    <td>
                        <telerik:RadListBox ID="rlbBillDet" runat="server" Style="display: none;">
                        </telerik:RadListBox>
                        <telerik:RadListBox ID="rlbBills" runat="server" Style="display: none;">
                        </telerik:RadListBox>
                    </td>
                </tr>
            </table>
            <telerik:RadWindow ID="rwReceiptBatch" runat="server" Behaviors="Close,Move" EnableShadow="true"
                Modal="true" VisibleStatusbar="false" Opacity="100" Width="530px">
                <ContentTemplate>
                    <table id="tblBatches" runat="server" width="100%" style="table-layout: fixed;">
                        <tr>
                            <td style="width: 60px; padding-left: 20px;">
                                <asp:Label ID="lblGLDate" runat="server" Text="GL Date"></asp:Label>
                            </td>
                            <td style="width: 110px;">
                                <telerik:RadDatePicker ID="rdpGLDte" runat="server" Width="100px">
                                    <DateInput ID="dIGLDate" TabIndex="1" runat="server" DateFormat="MM-dd-yyyy" ClientEvents-OnKeyPress="keyPressEventBatches">
                                    </DateInput>
                                </telerik:RadDatePicker>
                            </td>
                            <td style="width: 65px;">
                                <asp:Label ID="lblDescription" runat="server" Text="Description"></asp:Label>
                            </td>
                            <td style="width: 210px;">
                                <telerik:RadTextBox ID="rtbDesc" runat="server" Width="200px" TabIndex="2" ClientEvents-OnKeyPress="keyPressEventBatches">
                                </telerik:RadTextBox>
                            </td>
                        </tr>
                        <tr>
                            <td style="width: 60px; padding-left: 20px;">
                                <asp:Label ID="lblBatchDate" runat="server" Text="Batch Date"></asp:Label>
                            </td>
                            <td style="width: 110px;">
                                <telerik:RadDatePicker ID="rdpBatchDte" runat="server" Width="100px">
                                    <DateInput ID="dIBatchDate" TabIndex="3" runat="server" DateFormat="MM-dd-yyyy" ClientEvents-OnKeyPress="keyPressEventBatches">
                                    </DateInput>
                                </telerik:RadDatePicker>
                            </td>
                        </tr>
                        <tr align="center">
                            <td colspan="4">
                                <telerik:RadButton ID="rbFind" runat="server" Text=" Find " AutoPostBack="false"
                                    OnClientClicked="rbFind_OnClientClicked" TabIndex="4">
                                </telerik:RadButton>
                            </td>
                        </tr>
                        <tr>
                            <td colspan="4">
                                <telerik:RadGrid ID="rgBatches" runat="server" AutoGenerateColumns="false" Width="100%"
                                    AllowSorting="true" AllowPaging="true" PageSize="100">
                                    <ClientSettings EnablePostBackOnRowClick="false">
                                        <Selecting AllowRowSelect="true" />
                                        <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                        <ClientEvents OnCommand="rgBatches_OnCommand" OnGridCreated="rgBatches_OnGridCreated"
                                            OnRowSelected="rgBatches_OnRowSelected" />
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
                                            <telerik:GridBoundColumn DataField="RecBatID" FilterControlAltText="Filter column column"
                                                HeaderText="Batch ID" UniqueName="RecBatID" SortExpression="rec_bch_id">
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="0px" />
                                                <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" Width="0px" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="BatchDate" FilterControlAltText="Filter column column"
                                                HeaderText="Date" UniqueName="BatchDate" SortExpression="rec_bch_date">
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="120px" />
                                                <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" Width="120px" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="description" FilterControlAltText="Filter column column"
                                                HeaderText="Description" UniqueName="description" SortExpression="description">
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" />
                                                <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="glDate" FilterControlAltText="Filter column column"
                                                HeaderText="GL Date" SortExpression="gl_date">
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="100px" />
                                                <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" Width="100px" />
                                            </telerik:GridBoundColumn>
                                        </Columns>
                                    </MasterTableView>
                                </telerik:RadGrid>
                                <asp:HiddenField ID="hfReceiptBatchID" runat="server" Value="" />
                                <asp:HiddenField ID="hfValKey" runat="server" Value="" />
                            </td>
                        </tr>
                    </table>
                </ContentTemplate>
            </telerik:RadWindow>
            <%-- <asp:HiddenField ID="hfRecBchID" runat="server" />--%>
            <table id="tblListBox" runat="server" width="100%">
                <tr>
                    <td>
                        <telerik:RadListBox ID="rlbDocNumValClient" runat="server" AutoPostBackOnTransfer="true"
                            Style="display: none;">
                        </telerik:RadListBox>
                    </td>
                </tr>
            </table>
            <telerik:RadWindow ID="rwQryReceiptsList" runat="server" Behaviors="Close,Move" EnableShadow="true" OnClientClose="rwQryReceiptsList_OnClientClose"
                Modal="true" VisibleStatusbar="false" Opacity="100" Width="550px">
                <ContentTemplate>
                    <table id="tblQryReceiptsList" runat="server" width="100%" style="table-layout: fixed;">
                        <tr>
                            <td style="width: 40px;"></td>
                            <td style="width: 60px; padding-left: 20px;">
                                <asp:Label ID="lblGrpNumQry" runat="server" Text="Grp Num"></asp:Label>
                            </td>
                            <td style="width: 120px;">
                                <telerik:RadTextBox ID="rtbGrpNumQry" runat="server" Width="100px" TabIndex="1" ClientEvents-OnKeyPress="keyPressQueryTabs">
                                </telerik:RadTextBox>
                            </td>
                            <td style="width: 65px;">
                                <asp:Label ID="lblRepLocCodeQry" runat="server" Text="Location"></asp:Label>
                            </td>
                            <td>
                                <telerik:RadTextBox ID="rtbRepLocCodeQry" runat="server" Width="100px" TabIndex="2" ClientEvents-OnKeyPress="keyPressQueryTabs">
                                </telerik:RadTextBox>
                            </td>
                        </tr>
                        <tr>
                            <td style="width: 40px;"></td>
                            <td style="width: 60px; padding-left: 20px;">
                                <asp:Label ID="lblDocNumQry" runat="server" Text="Doc Num"></asp:Label>
                            </td>
                            <td style="width: 120px;">
                                <telerik:RadTextBox ID="rtbDocNumQry" runat="server" Width="100px" TabIndex="3" ClientEvents-OnKeyPress="keyPressQueryTabs">
                                </telerik:RadTextBox>
                            </td>
                            <td style="width: 65px;">
                                <asp:Label ID="lblRecBchDateQry" runat="server" Text="Date"></asp:Label>
                            </td>
                            <td>
                                <telerik:RadDatePicker ID="rdpRecBchDateQry" runat="server" Width="100px">
                                    <DateInput ID="DateInput1" TabIndex="4" runat="server" DateFormat="MM-dd-yyyy" ClientEvents-OnKeyPress="keyPressQueryTabs">
                                    </DateInput>
                                </telerik:RadDatePicker>
                            </td>
                        </tr>
                        <tr>
                            <td style="width: 40px;"></td>
                            <td style="width: 60px; padding-left: 20px;">
                                <asp:Label ID="IblAmountQry" runat="server" Text="Amount"></asp:Label>
                            </td>
                            <td style="width: 120px;">
                                <telerik:RadNumericTextBox ID="rtbAmountQry" runat="server" Width="100px" TabIndex="4" ClientEvents-OnKeyPress="keyPressQueryTabs">
                                </telerik:RadNumericTextBox>
                            </td>
                        </tr>
                        <tr align="center">
                            <td colspan="5">
                                <telerik:RadButton ID="rbFindQryRec" runat="server" Text="Find" AutoPostBack="false"
                                    TabIndex="6" OnClientClicked="rbFindQryRec_OnClientClicked">
                                </telerik:RadButton>
                            </td>
                        </tr>
                        <tr>
                            <td colspan="5">
                                <telerik:RadGrid ID="rgQryReceiptsList" runat="server" AutoGenerateColumns="false"
                                    Width="100%" AllowSorting="true" AllowPaging="true" PageSize="100">
                                    <ClientSettings EnablePostBackOnRowClick="false">
                                        <Selecting AllowRowSelect="true" />
                                        <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                        <ClientEvents OnGridCreated="rgQueryReceipts_OnGridCreated" OnCommand="rgQryReceiptsList_OnCommand"
                                            OnRowSelected="rgQryReceiptsList_OnRowSelected" />
                                    </ClientSettings>
                                    <MasterTableView AllowMultiColumnSorting="true" Width="100%">
                                        <NoRecordsTemplate>
                                            <div style="text-align: left">
                                                No records to display.
                                            </div>
                                        </NoRecordsTemplate>
                                        <Columns>
                                            <telerik:GridClientSelectColumn>
                                                <HeaderStyle Width="35px" HorizontalAlign="Center" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="35px" />
                                            </telerik:GridClientSelectColumn>
                                            <telerik:GridBoundColumn DataField="RecHdrId" FilterControlAltText="Filter RecHdrId column"
                                                HeaderText="RecHdr ID" UniqueName="RecHdrId" SortExpression="RecHdrId">
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="0px" />
                                                <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" Wrap="false" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="GrpNum" FilterControlAltText="Filter GrpNum column"
                                                HeaderText="Grp Num" UniqueName="GrpNum" SortExpression="grp_num">
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="90px" />
                                                <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" Wrap="false" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="Location" FilterControlAltText="Filter Location column"
                                                HeaderText="Rep Loc Code" UniqueName="Location" SortExpression="rep_loc_code">
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="90px" />
                                                <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" Wrap="false" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="DocumentNum" FilterControlAltText="Filter DocumentNum column"
                                                HeaderText="Doc #" UniqueName="DocumentNum" SortExpression="document_num">
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="90px" />
                                                <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" Wrap="false" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="Amount" FilterControlAltText="Filter Amount column"
                                                HeaderText="Amount" UniqueName="Amount" SortExpression="Amount">
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="90px" />
                                                <ItemStyle VerticalAlign="Top" HorizontalAlign="Right" Wrap="false" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="RecBchDate" FilterControlAltText="Filter RecBchDate column"
                                                HeaderText="Rec Bch Date" SortExpression="rec_bch_date" UniqueName="RecBchDate">
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" />
                                                <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" Wrap="false" />
                                            </telerik:GridBoundColumn>
                                        </Columns>
                                    </MasterTableView>
                                </telerik:RadGrid>
                            </td>
                        </tr>
                    </table>
                </ContentTemplate>
            </telerik:RadWindow>
            <telerik:RadWindow ID="rwBillDetails" runat="server" Behaviors="Move" EnableShadow="true"
                Modal="true" VisibleStatusbar="false" Opacity="100" Width="800px">
                <ContentTemplate>
                    <table id="tblBillDetails" runat="server" width="100%" style="table-layout: fixed;">
                        <tr>
                            <td>
                                <telerik:RadGrid ID="rgBillDetails" runat="server" AutoGenerateColumns="false" AllowMultiRowSelection="true"
                                    Width="100%" AllowSorting="true" AllowFilteringByColumn="true" AllowPaging="true"
                                    PageSize="50">
                                    <ClientSettings>
                                        <Selecting AllowRowSelect="true" />
                                        <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                        <ClientEvents OnGridCreated="rgBillDetails_OnGridCreated" OnCommand="rgBillDetails_OnCommand"
                                            OnRowDataBound="rgBillDetails_OnRowDataBound" OnRowSelected="rgBillDetails_OnRowSelected"
                                            OnRowDeselected="rgBillDetails_OnRowDeSelected" />
                                        <Selecting UseClientSelectColumnOnly="true" />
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
                                            <telerik:GridBoundColumn DataField="FidSsn" FilterControlAltText="Filter column column"
                                                HeaderText="SSN" UniqueName="fid_ssn" SortExpression="FidSsn" FilterControlWidth="50px"
                                                AutoPostBackOnFilter="true">
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="90px" />
                                                <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" Wrap="false" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="BilAmt" FilterControlAltText="Filter column column"
                                                HeaderText="Bil Amt" UniqueName="bil_amt" SortExpression="BilAmt" FilterControlWidth="70px"
                                                DataType="System.Decimal" AutoPostBackOnFilter="true">
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="110px" />
                                                <ItemStyle VerticalAlign="Top" HorizontalAlign="Right" Wrap="false" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="OpenAmt" FilterControlAltText="Filter column column"
                                                HeaderText="Open Amt" UniqueName="open_amt" SortExpression="OpenAmt" FilterControlWidth="70px"
                                                DataType="System.Decimal" AutoPostBackOnFilter="true">
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="110px" />
                                                <ItemStyle VerticalAlign="Top" HorizontalAlign="Right" Wrap="false" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridTemplateColumn HeaderText="Applied Amt" UniqueName="applied_amount"
                                                AllowFiltering="false">
                                                <ItemTemplate>
                                                    <telerik:RadNumericTextBox ID="rntbDetAppAmt" runat="server" Width="90px">
                                                        <ClientEvents OnValueChanged="rntbDetAppAmt_OnValueChanged" />
                                                        <EnabledStyle HorizontalAlign="Right" />
                                                    </telerik:RadNumericTextBox>
                                                    <asp:HiddenField ID="hfDetMaxAppAmt" runat="server" />
                                                    <asp:HiddenField ID="hfDetAppAmt" runat="server" />
                                                    <asp:HiddenField ID="hfDetOpenAmt" runat="server" />
                                                </ItemTemplate>
                                                <HeaderStyle Font-Bold="true" HorizontalAlign="Center" Width="110px" />
                                                <ItemStyle VerticalAlign="Top" HorizontalAlign="Right" Wrap="false" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridBoundColumn DataField="PtyName" FilterControlAltText="Filter column column"
                                                HeaderText="Name" UniqueName="pty_name" SortExpression="PtyName" FilterControlWidth="160px"
                                                AutoPostBackOnFilter="true">
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="200px" />
                                                <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" Wrap="false" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="FeeCode" FilterControlAltText="Filter column column"
                                                HeaderText="Fee Code" SortExpression="FeeCode" UniqueName="fee_code" FilterControlWidth="60px"
                                                AutoPostBackOnFilter="true">
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" />
                                                <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" Wrap="false" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="BilHdrId" FilterControlAltText="Filter column column"
                                                HeaderText="Bill Hdr Id" SortExpression="bil_hdr_id" UniqueName="bil_hdr_id">
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="0px" />
                                                <ItemStyle VerticalAlign="Top" HorizontalAlign="Right" Wrap="false" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="BilDtlId" FilterControlAltText="Filter column column"
                                                HeaderText="Bill Dtl Id" SortExpression="bil_dtl_id" UniqueName="bil_dtl_id">
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="0px" />
                                                <ItemStyle VerticalAlign="Top" HorizontalAlign="Right" Wrap="false" />
                                            </telerik:GridBoundColumn>
                                        </Columns>
                                    </MasterTableView>
                                </telerik:RadGrid>
                            </td>
                        </tr>
                        <tr>
                            <td id="tdSumBilAmt" runat="server" style="padding-left: 126px;">
                                <telerik:RadNumericTextBox ID="rntbSumBilAmt" Width="109px" runat="server" EnabledStyle-HorizontalAlign="Right"
                                    Enabled="false">
                                </telerik:RadNumericTextBox>
                                <telerik:RadNumericTextBox ID="rntbSumOpenAmt" Width="109px" runat="server" EnabledStyle-HorizontalAlign="Right"
                                    Enabled="false">
                                </telerik:RadNumericTextBox>
                                <telerik:RadNumericTextBox ID="rntbSumAppAmt" Width="99px" runat="server" EnabledStyle-HorizontalAlign="Right"
                                    Enabled="false">
                                </telerik:RadNumericTextBox>
                            </td>
                        </tr>
                        <tr>
                            <td align="center">
                                <telerik:RadButton ID="rbBack" Text="Back" runat="server" Width="100px" AutoPostBack="false"
                                    OnClientClicked="rbBack_OnClientClicked">
                                </telerik:RadButton>
                            </td>
                        </tr>
                    </table>
                </ContentTemplate>
            </telerik:RadWindow>
            <telerik:RadWindow ID="rwOpenReceiptsList" runat="server" Behaviors="Close,Move"
                EnableShadow="true" Modal="true" VisibleStatusbar="false" Opacity="100" Width="550px">
                <ContentTemplate>
                    <table id="tblOpenReceiptsList" runat="server" autogeneratecolumns="false" width="100%"
                        allowsorting="true">
                        <tr>
                            <td>
                                <telerik:RadGrid ID="rgOpenReceiptsList" runat="server" AutoGenerateColumns="false"
                                    Width="100%" AllowSorting="true">
                                    <ClientSettings>
                                        <Selecting AllowRowSelect="true"></Selecting>
                                        <Scrolling AllowScroll="true" UseStaticHeaders="true"></Scrolling>
                                        <ClientEvents OnCommand="rgOpenReceiptsList_OnCommand" OnGridCreated="rgBatches_OnGridCreated"
                                            OnRowSelected="rgOpenReceiptsList_OnRowSelected" />
                                    </ClientSettings>
                                    <MasterTableView AllowMultiColumnSorting="true" Width="100%">
                                        <NoRecordsTemplate>
                                            No records to display
                                        </NoRecordsTemplate>
                                        <Columns>
                                            <telerik:GridClientSelectColumn>
                                                <HeaderStyle Width="35px" HorizontalAlign="Center" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="35px" />
                                            </telerik:GridClientSelectColumn>
                                            <telerik:GridBoundColumn DataField="RecHdrID" FilterControlAltText="Filter RecHdrID column"
                                                HeaderText="RecHdr ID" UniqueName="RecHdrID" SortExpression="rec_hdr_id">
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="0px" />
                                                <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" Wrap="false" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="DocumentNum" FilterControlAltText="Filter DocumentNum column"
                                                HeaderText="Doc #" UniqueName="DocumentNum" SortExpression="document_num">
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="90px" />
                                                <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" Wrap="false" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="Amount" FilterControlAltText="Filter Amount column"
                                                HeaderText="Amount" UniqueName="Amount" SortExpression="amount">
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="90px" />
                                                <ItemStyle VerticalAlign="Top" HorizontalAlign="Right" Wrap="false" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="RecBchDate" FilterControlAltText="Filter column column"
                                                HeaderText="Date" SortExpression="rec_bch_date" UniqueName="RecBchDate">
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="80px" />
                                                <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" Wrap="false" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="UnappAmt" FilterControlAltText="Filter column column"
                                                HeaderText="Open Amount" SortExpression="unapp_amt" UniqueName="UnappAmt">
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="90px" />
                                                <ItemStyle VerticalAlign="Top" HorizontalAlign="Right" Wrap="false" />
                                            </telerik:GridBoundColumn>
                                        </Columns>
                                    </MasterTableView>
                                </telerik:RadGrid>
                            </td>
                        </tr>
                    </table>
                </ContentTemplate>
            </telerik:RadWindow>
            <telerik:RadWindow ID="rwRepLoc" runat="server" Behaviors="Close,Move" EnableShadow="true"
                Modal="true" VisibleStatusbar="false" Opacity="100" Width="650px">
                <ContentTemplate>
                    <table id="tblRepLoc" runat="server" width="100%" style="table-layout: fixed;">
                        <tr>
                            <td style="width: 0px;"></td>
                            <td style="width: 50px; padding-left: 20px;">
                                <asp:Label ID="lblGrpNum" runat="server" Text="Grp Num"></asp:Label>
                            </td>
                            <td style="width: 110px;">
                                <telerik:RadTextBox ID="rtbGrpNum" runat="server" Width="120px" ClientEvents-OnKeyPress="keyPressEventApply">
                                </telerik:RadTextBox>
                            </td>
                            <td style="width: 65px;">
                                <asp:Label ID="lblGrpName" runat="server" Text="Name"></asp:Label>
                            </td>
                            <td style="width: 210px;">
                                <telerik:RadTextBox ID="rtbName" runat="server" Width="200px" ClientEvents-OnKeyPress="keyPressEventApply">
                                </telerik:RadTextBox>
                            </td>
                        </tr>
                        <tr>
                            <td></td>
                            <td style="width: 50px; padding-left: 20px;">
                                <asp:Label ID="lblLocation" runat="server" Text="Location"></asp:Label>
                            </td>
                            <td style="width: 110px;">
                                <telerik:RadTextBox ID="rtbLocation" runat="server" Width="120px" ClientEvents-OnKeyPress="keyPressEventApply">
                                </telerik:RadTextBox>
                            </td>
                            <td style="width: 65px;">
                                <asp:Label ID="lblDesc" runat="server" Text="Description"></asp:Label>
                            </td>
                            <td style="width: 210px;">
                                <telerik:RadTextBox ID="rtbDescription" runat="server" Width="200px" ClientEvents-OnKeyPress="keyPressEventApply">
                                </telerik:RadTextBox>
                            </td>
                        </tr>
                        <tr align="center">
                            <td colspan="5">
                                <telerik:RadButton ID="rbFindRepLoc" runat="server" Text=" Find " AutoPostBack="false"
                                    OnClientClicked="rbFindRepLoc_OnClientClicked">
                                </telerik:RadButton>
                            </td>
                        </tr>
                        <tr>
                            <td colspan="5">
                                <telerik:RadGrid ID="rgRepLoc" runat="server" AutoGenerateColumns="false" Width="100%"
                                    AllowSorting="true">
                                    <ClientSettings>
                                        <Selecting AllowRowSelect="true" />
                                        <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                        <ClientEvents OnCommand="rgRepLoc_OnCommand" OnRowSelected="rgRepLoc_OnRowSelected"
                                            OnGridCreated="rgBatches_OnGridCreated" />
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
                                            <telerik:GridBoundColumn DataField="RepLocID" FilterControlAltText="Filter column column"
                                                HeaderText="RepLoc ID" UniqueName="RepLocID" SortExpression="RepLocID">
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="0px" />
                                                <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" Wrap="false" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="GrpNum" FilterControlAltText="Filter column column"
                                                HeaderText="Group Num" UniqueName="GrpNum" SortExpression="grp_num">
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="110px" />
                                                <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" Wrap="false" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="GrpName" FilterControlAltText="Filter column column"
                                                HeaderText="Name" UniqueName="GrpName" SortExpression="name">
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="250px" />
                                                <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" Wrap="false" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="RepLocCode" FilterControlAltText="Filter column column"
                                                HeaderText="Location" SortExpression="rep_loc_code" UniqueName="RepLocCode">
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="100px" />
                                                <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" Wrap="false" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="Description" FilterControlAltText="Filter column column"
                                                HeaderText="Description" SortExpression="Description" UniqueName="description">
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" />
                                                <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" Wrap="false" />
                                            </telerik:GridBoundColumn>
                                        </Columns>
                                    </MasterTableView>
                                </telerik:RadGrid>
                            </td>
                        </tr>
                    </table>
                </ContentTemplate>
            </telerik:RadWindow>
        </div>
         <asp:HiddenField ID="hfDefaultToTrdx" runat="server" />
    </form>
</body>
</html>
