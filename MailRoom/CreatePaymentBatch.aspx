<%@ Page Language="VB" AutoEventWireup="false" CodeFile="CreatePaymentBatch.aspx.vb"
    Inherits="MailRoom_CreatePaymentBatch" %>

<%@ Register Src="~/Tools/ucPaymentBatches.ascx" TagName="paymentbatch" TagPrefix="uc" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmCreatPayBatch" runat="server">
    <div>
        <telerik:RadScriptBlock ID="rsbCreatPayBatch" runat="server">
            <script type="text/javascript">
                var alertFlag = "YES";
                var browserWinHeight;

                window.onresize = function () {
                    BrowserHeight();
                    rgBatchCriteria_OnGridCreated($find("<%= rgBatchCriteria.ClientID %>"), '');
                    rgPayments_OnGridCreated($find("<%= rgPayments.ClientID %>"), '');
                }

                function pageLoad() {
                    $(document).ready(function () { $("input").attr("autocomplete", "off"); });
                    BrowserHeight();
                }

                function BrowserHeight() {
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

                function imgFind_OnClientClick(sender, args) {
                    ucPaymentBatch();
                    return false;
                }


                function ucPaymentBatchReturn(BatchId, BatchName, ProcessDate, BatchDate) {
                    document.getElementById("<%= hfPayBatchId.ClientID %>").value = BatchId;
                    document.getElementById("<%= hfPayBatName.ClientID %>").value = BatchName;
                    document.getElementById("<%= hfProcessDate.ClientID %>").value = ProcessDate;
                    document.getElementById("<%= hfBatchDate.ClientID %>").value = BatchDate;
                    document.getElementById("<%= btnRebind.ClientID %>").click();
                }

                function OnClientDropDownOpening(sender, args) {
                    var rtbBatchName = $find(sender.get_id().replace("rcbPayBatchtemp", "rtbBatchName"));
                    if (rtbBatchName.get_value() == "") {
                        alert("Please enter Batch name");
                        args.set_cancel(true);
                    }
                }

                function rcbPayBatchtemp_OnClientSelectedIndexChanging(sender, args) {
                    var rtbBatchName = $find(sender.get_id().replace("rcbPayBatchtemp", "rtbBatchName"));
                    if (rtbBatchName.get_value() == "") {
                        args.set_cancel(true);
                    } else {
                        if ((args.get_item().get_text() == "") || (args.get_item().get_value() == "")) {
                            args.set_cancel(true);
                        }
                    }
                }

                function rcbPayBatchtemp_OnClientSelectedIndexChanged(sender, args) {
                    var PrintMethod = $telerik.findElement(args.get_item().get_element(), "lblPrintMethod").innerHTML;
                    var lblBatchDesc = $telerik.findElement(args.get_item().get_element(), "lblHdrDesc").innerHTML;
                    var ReceipientType = $telerik.findElement(args.get_item().get_element(), "lblHdrRecipType").innerHTML;
                    var BatchtType = $telerik.findElement(args.get_item().get_element(), "lblHdrBatch").innerHTML;

                    $find("<%= rcbPrintMethod.ClientID %>").findItemByText(PrintMethod).select();
                    $find("<%= rtbDesc.ClientID %>").set_value(lblBatchDesc.replace("<em>", "").replace("</em>", ""));
                    $find("<%= rcbRecipientType.ClientID %>").findItemByText(ReceipientType).select();
                    $find("<%= rcbBatchType.ClientID %>").findItemByText(BatchtType).select();
                }

                function rcbPayBatchtemp_OnClientFocus(sender, args) {
                    if ($find("<%= rtbBatchName.ClientID %>").get_value() != "")
                        sender.showDropDown();
                }

                function OnRequestStart(sender, args) {
                    if ((args.get_eventTarget().indexOf("rbFile") >= 0))
                        args.set_enableAjax(false);
                }

                function rbPreviewPayments_OnClientClicking(sender, args) {
                    var rgPaymentsLength = $find("<%= rgPayments.ClientID %>").get_masterTableView().get_dataItems().length;
                    if (rgPaymentsLength == 0) {
                        alert("There is no payments to preview.");
                         args.set_cancel(true);
                    }
                    else if (document.getElementById("<%= hfPayBatchId.ClientID %>").value == "") {
                        alert("Please select any Batch or Create New Batch");
                        args.set_cancel(true);
                    }
                    else {
                        document.getElementById("<%= btnCommPrevPay.ClientID %>").click();
                        $find("<%= ralpPaymentBatch.ClientID %>").show("<%= tblPaymtTmpHdr.ClientID %>");
                        var ParmList = "+P_BATCH_ID=" + document.getElementById("<%= hfPayBatchId.ClientID %>").value;
                        // If Show_Report_Button="Y" and Default_to_trdx ="Y(or)N"
                        // If NewTechnolgy and rdf radio buttons are created
                        if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                            var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                            var i;
                            for (i = 0; i < radioLength; i++) {
                                if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                    if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                        PageMethods.RunCreatePaymentBatchReport(ParmList, RunReportSuccess, RunReportFailure);
                                        break;
                                    }
                                    else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                        wsBackStage.GetReportFileName("rpt_ant_pym", "PDF", ParmList, RunReportSuccess, RunReportFailure);
                                        break;
                                    }
                                }
                            }
                        }
                            //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"
                        else {
                            if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                                wsBackStage.GetReportFileName("rpt_ant_pym", "PDF", ParmList, RunReportSuccess, RunReportFailure);
                            }
                            else {
                                PageMethods.RunCreatePaymentBatchReport(ParmList, RunReportSuccess, RunReportFailure);
                            }

                        }
                    }
                }

                function RunReportSuccess(retval) {
                    if (retval.split("|")[0] == "SUCCESS") {
                        document.getElementById("<%= hfParam.ClientID %>").value = retval.split("|")[1];
                        $find("<%= rbFile.ClientID %>").click();
                    }
                    else {
                        alert(retval.split("|")[1]);
                    }
                    $find("<%= ralpPaymentBatch.ClientID %>").hide("<%= tblPaymtTmpHdr.ClientID %>");
                }

                function RunReportFailure(retval) {
                    $find("<%= ralpPaymentBatch.ClientID %>").hide("<%= tblPaymtTmpHdr.ClientID %>");
                    alert(retval.get_message());
                }

                function getRadWindow() {
                    var oWindow = null;
                    if (window.radWindow)
                        oWindow = window.radWindow;
                    else if (window.frameElement.radWindow)
                        oWindow = window.frameElement.radWindow;
                    return oWindow;
                }

                function rbGetPayments_OnClientClicking(sender, args) {
                    var BatchName = $find("<%= rtbBatchName.ClientID %>").get_value();
                    var ProcessDate = $find("<%= rdpProcessdate.ClientID %>").get_selectedDate();
                    var RecipientType = $find("<%= rcbRecipientType.ClientID %>").get_value();
                    var BatchType = $find("<%= rcbBatchType.ClientID %>").get_value();
                    var BatchId = document.getElementById("<%=hfPayBatchId.ClientID %>").value
                    if (BatchName == "") {
                        alert("Please enter batch name");
                        return false;
                    }
                    else if (ProcessDate == null) {
                        alert("Please enter process through date");
                        return false;
                    }
                    else if (RecipientType == "") {
                        alert("Please enter Recipient Type");
                        args.set_cancel(true);
                    }
                    else if (BatchType == "") {
                        alert("Please enter Payment Batch Type");
                        return false;
                    }
                    else if ($find("<%= rgBatchCriteria.ClientID %>").get_masterTableView().get_dataItems().length == 0) {
                        alert("Please enter atleast one payment batch criteria.");
                        return false;
                    }
                    else {
                        $find("<%= ralpPaymentBatch.ClientID %>").show("<%= tblPaymtTemplate.ClientID %>");
                        PageMethods.GetPayments(BatchId, BatchName, ProcessDate.format("MM-dd-yyyy"), $find("<%= rdpbatchDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy"), RecipientType, BatchType, $find("<%= rcbPayBatchtemp.ClientID %>").get_value(), $find("<%= rcbPrintMethod.ClientID %>").get_value(), GetPaymentsSuccess, GetPaymentsFailure);
                        return false;
                    }
                }

                function GetPaymentsSuccess(Result) {
                    $find("<%= ralpPaymentBatch.ClientID %>").hide("<%= tblPaymtTemplate.ClientID %>");
                    if (Result.split("|")[0] == "SUCCESS") {
                        if (Result.split("|")[1] > 0) {
                            alert(Result.split("|")[1] + " payments created that match this criteria.");
                            document.getElementById("<%= hfPayBatchId.ClientID %>").value = Result.split("|")[2];
                            document.getElementById("<%= lblEditBatchId.ClientID %>").innerHTML = Result.split("|")[2];
                            $find("<%=rgPayments.ClientID %>").get_masterTableView().rebind();
                        }
                        else if (Result.split("|")[1] == 0) {
                            alert("No Claims that are ready to pay match this criteria");
                        }
                    } else {
                        alert(Result.split("|")[1]);
                    }
                }

                function GetPaymentsFailure(Result) {
                    $find("<%= ralpPaymentBatch.ClientID %>").hide("<%= tblPaymtTemplate.ClientID %>");
                    alert(Result.get_message());
                }

                function rwPaymentDetails_OnClientClose(sender, args) {
                    //   RowFlag = "Y";
                    $find("<%= rgPayments.ClientID %>").get_masterTableView().clearSelectedItems();
                }

                function rbdetailsButton_OnClientClicked(sender, args) {
                    var ClmRefColour = "";
                    var ClmRefCell = "";
                    var Row = ""

                    var rgPayments = $find("<%= rgPayments.ClientID %>");
                    var RowIndex = sender.get_element().getAttribute("rowindex");
                    var PymId = rgPayments.get_masterTableView().get_dataItems()[RowIndex].getDataKeyValue("pym_id");
                    var fid_ssn = rgPayments.get_masterTableView().get_dataItems()[RowIndex].getDataKeyValue("fid_ssn");

                    rgPayments.clearSelectedItems();
                    rgPayments.get_masterTableView().get_dataItems()[RowIndex].set_selected(true);

                    var rgPaymentDetails = $find("<%= rgPaymentDetails.ClientID %>").get_masterTableView();

                    // checked based on Create Payment Batch Named routine 
                    if (fid_ssn == "" || fid_ssn == null) {
                        return false;
                    }

                    else {
                        PageMethods.GetClmHdrDetails(PymId, rgPaymentDetails.get_sortExpressions().toString(), GetClmHdrDetailsSuccess, GetClmHdrDetailsFailure)
                        function GetClmHdrDetailsSuccess(Result) {
                            if (Result.length > 0) {
                                if (Result[0].ErrMsg == "SUCCESS") {
                                    rgPaymentDetails.set_virtualItemCount(Result[0].RowCount);
                                    rgPaymentDetails.set_dataSource(Result);
                                    rgPaymentDetails.dataBind();
                                    for (var item = 0; item < Result[0].RowCount; item++) {
                                        Row = rgPaymentDetails.get_dataItems()[item];
                                        if (Result[item].FormTypCode == "FLEX") {
                                            ClmRefColour = '#d3d3d3';  //BLACK_ON_GRAY
                                        }
                                        if ((Result.orig_clm_hdr_id != null) && (Result[item].orig_clm_hdr_id != "")) {
                                            if (Result[item].adjustment_claim == "TRUE") {
                                                ClmRefColour = "#FFFFE0";  // BLACK_ON_LIGHTYELLOW
                                            }
                                            else if (Result[item].reversal_claim == "TRUE") {
                                                ClmRefColour = "#000000";    // WHITE_ON_BLACK
                                            }
                                            else {
                                                alert("Claims_Query: Color_Code: Unknown \"Child\" type");
                                            }
                                        }

                                        if (((Result[item].adj_clm_hdr_id != "") && (Result[item].adj_clm_hdr_id != null)) || ((Result[item].reversal_clm_hdr_id != "") && (Result[item].reversal_clm_hdr_id != null))) {
                                            ClmRefColour = "#FF42F9";   // "BLACK_ON_LIGHTMAGENTA"
                                        }
                                        if ((Result[item].repr_clm_hdr_id != "") && (Result[item].repr_clm_hdr_id != null)) {
                                            ClmRefColour = "#90EE90";   //"BLACK_ON_LIGHTGREEN"
                                        }
                                        ClmRefCell = rgPaymentDetails.getCellByColumnUniqueName(Row, "ClmRefNum");
                                        ClmRefCell.style.backgroundColor = ClmRefColour;
                                    }
                                    $find("<%= rtbTotal.ClientID %>").set_value(Result[0].Total)
                                    Result[0] = "";
                                }
                                else {
                                    alert(Result[0].ErrMsg);
                                }
                            }
                            else {
                                PaymentDetailsEmptyGrid();
                                RGDetailsEmptyGrid();
                            }
                        }
                        function GetClmHdrDetailsFailure(Result) {
                            alert(result.get_message());
                        }
                    }
                }

                function PaymentDetailsEmptyGrid() {
                    $find("<%= rgPaymentDetails.ClientID %>").get_masterTableView().set_dataSource(new Array());
                    $find("<%= rgPaymentDetails.ClientID %>").get_masterTableView().dataBind();
                    $find("<%= rwPaymentDetails.ClientID %>").set_height(document.getElementById("<%= tblPayments.ClientID %>").clientHeight + 50);
                    $find("<%= rtbTotal.ClientID %>").set_value("");
                    $find("<%=rwPaymentDetails.ClientID %>").show();
                }

                function rgPaymentDetails_OnGridCreated(sender, args) {
                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                    var rwPaymentDetails = $find("<%=rwPaymentDetails.ClientID%>");

                    var otherCtrlHt = 425;
                    var decideHt = browserWinHeight - otherCtrlHt;

                    if (sender.get_id() == "rwPaymentDetails_C_rgPaymentDetails") {
                        if (decideHt > dataHeight) {
                            scrollArea.style.height = dataHeight + 20 + "px";
                        }
                        else {
                            scrollArea.style.height = decideHt + "px";
                        }

                    }
                    if (sender.get_id() == "rwPaymentDetails_C_rgDetails") {

                        if (decideHt > dataHeight) {
                            scrollArea.style.height = dataHeight + 20 + "px";
                        }
                        else {
                            scrollArea.style.height = decideHt + "px";
                        }
                        if (sender.get_masterTableView().get_dataItems().length > 0) {
                            sender.get_masterTableView().clearSelectedItems();
                            sender.get_masterTableView().get_dataItems()[0].set_selected(true);
                        }
                    }
                    if (rwPaymentDetails != null) {
                        rwPaymentDetails.set_height(document.getElementById("<%= tblPayments.ClientID %>").clientHeight + 70 + "px");
                    }
                }

                function rwPaymentDetails_OnClientShow(sender, args) {
                    rgPaymentDetails_OnGridCreated($find("<%= rgPaymentDetails.ClientID %>"), '');
                    rgPaymentDetails_OnGridCreated($find("<%= rgDetails.ClientID %>"), '');
                }

                // var RowFlag = "Y";

                function rgPaymentDetails_OnRowSelected(sender, args) {
                    //   RowFlag = "N";
                    var ClmHdrId = sender.get_masterTableView().get_selectedItems(0)[0].getDataKeyValue("ClmHdrId");
                    var rgDetails = $find("<%= rgDetails.ClientID %>").get_masterTableView();

                    PageMethods.GetDetails(ClmHdrId, rgDetails.get_sortExpressions().toString(), GetDetailsSuccess, GetDetailsFailure)
                    function GetDetailsSuccess(Result) {
                        if (Result.length > 0) {
                            if (Result[0].ErrMsg == "SUCCESS") {
                                rgDetails.set_virtualItemCount(Result[0].RowCount);
                                rgDetails.set_dataSource(Result);
                                rgDetails.dataBind();
                                $find("<%= rtbDetailsTotal.ClientID %>").set_value(Result[0].Total);
                                $find("<%=rwPaymentDetails.ClientID %>").show();
                            }
                            else {
                                alert(Result[0].ErrMsg);
                                RGDetailsEmptyGrid();
                            }
                        }
                        else {
                            RGDetailsEmptyGrid();
                        }
                    }
                    function GetDetailsFailure(Result) {
                        alert(Result.get_message());
                    }
                }

                function RGDetailsEmptyGrid() {
                    $find("<%= rgDetails.ClientID %>").get_masterTableView().set_dataSource(new Array());
                    $find("<%= rgDetails.ClientID %>").get_masterTableView().dataBind();
                    $find("<%= rwPaymentDetails.ClientID %>").set_height(document.getElementById("<%= tblPayments.ClientID %>").clientHeight + 50);
                    $find("<%= rtbDetailsTotal.ClientID %>").set_value("");
                    $find("<%=rwPaymentDetails.ClientID %>").show();
                }

                function rgPaymentDetails_OnDataBound(sender, args) {
                    var rgPaymentDetails = $find("<%=rgPaymentDetails.ClientID%>").get_masterTableView();
                    if (rgPaymentDetails.get_dataItems().length > 0) {
                        rgPaymentDetails.selectItem(rgPaymentDetails.get_dataItems()[0].get_element());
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


                function rgPayments_OnGridCreated(sender, args) {
                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;

                    var otherCtrlHt = 75;
                    var decideHt = (browserWinHeight - otherCtrlHt) * 0.4;

                    if (decideHt > dataHeight) {
                        scrollArea.style.height = dataHeight + 20 + "px";
                    }
                    else {
                        scrollArea.style.height = decideHt + "px";
                    }
                    if (sender.get_masterTableView().get_dataItems().length > 0) {
                        sender.get_masterTableView().clearSelectedItems();
//                        sender.get_masterTableView().get_dataItems()[0].set_selected(true);
                    }
                }

                function rcbComboBox_OnClientItemsRequesting(sender, args) {
                    args.get_context()["matchStr"] = sender.get_text();
                    args.get_context()["ID"] = sender.get_value();
                }

                function rcbEmployeeSSN_OnClientItemsRequesting(sender, args) {
                    sender.trackChanges();
                    args.get_context()["matchStr"] = sender.get_text();
                    args.get_context()["ID"] = sender.get_value();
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

                function rntbClaimNum_OnValueChanged(sender, args) {
                    var ClaimRef = sender.get_value();
                    if (ClaimRef != "") {
                        $find("<%= ralpPaymentBatch.ClientID %>").show("<%= tblPaymtTemplate.ClientID %>");
                        //Call GetClaimDetails function to check whether the entered claim is valid or not.
                        PageMethods.getClaimDetails(ClaimRef, getClaimNumSuccess, getClaimFailure);
                    }

                    function getClaimNumSuccess(result) {
                        if (result.split("|")[1] == "SUCCESS") {
                            document.getElementById("<%= hfClmHdrId.ClientID %>").value = result.split("|")[0];
                            $find("<%= ralpPaymentBatch.ClientID %>").hide("<%= tblPaymtTemplate.ClientID %>");
                        }
                        else {
                            $find("<%= ralpPaymentBatch.ClientID %>").hide("<%= tblPaymtTemplate.ClientID %>");
                            document.getElementById("<%= hfClmHdrId.ClientID %>").value = "";
                            sender.focus();
                            sender.set_value("");
                            alert(result.split("|")[0]);
                        }
                    }

                    function getClaimFailure(result) {
                        $find("<%= ralpPaymentBatch.ClientID %>").hide("<%= tblPaymtTemplate.ClientID %>");
                        document.getElementById("<%= hfClmHdrId.ClientID %>").value = "";
                        alert(result.get_message());
                    }
                }

                function rcbCombo_onClientKeyPressing(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        if (args.get_domEvent().keyCode == "9") {
                            sender.set_value(sender.get_highlightedItem().get_value());
                        }
                    }
                }

                function rcbComboBox_OnClientDropDownOpening(sender, args) {
                    sender.requestItems();
                }

                function rgBatchCriteria_OnCommand(sender, args) {
                    var rgBatchCriteria = $find("<%= rgBatchCriteria.ClientID %>");

                    if (args.get_commandName() == "PerformInsert") {
                        var rcbBnkAcc = $telerik.findControl(sender.get_masterTableView().get_insertItem(), "rcbBnkAcc");
                        var rcbGroup = $telerik.findControl(sender.get_masterTableView().get_insertItem(), "rcbGroup");
                        var rcbProviderSSN = $telerik.findControl(sender.get_masterTableView().get_insertItem(), "rcbProviderSSN");
                        var rcbClmFrmTyp = $telerik.findControl(sender.get_masterTableView().get_insertItem(), "rcbClmFrmTyp");
                        var rntbClaimNum = $telerik.findControl(sender.get_masterTableView().get_insertItem(), "rntbClaimNum");
                        var rcbEmployeeSSN = $telerik.findControl(sender.get_masterTableView().get_insertItem(), "rcbEmployeeSSN");
                        var rcbRepLoc = $telerik.findControl(sender.get_masterTableView().get_insertItem(), "rcbRepLoc");

                        if ((rcbBnkAcc.get_value() == "") && (rcbGroup.get_value() == "") && (rcbProviderSSN.get_value() == "") && (rcbClmFrmTyp.get_value() == "") && (rntbClaimNum.get_value() == "") && (rcbRepLoc.get_value() == "") && (rcbEmployeeSSN.get_value() == "")) {
                            args.set_cancel(true);
                            alert("Add atleast one criteria or cancel inserting");
                        }
                    }
                    if (args.get_commandName() == "Update") {
                        var editItem = sender.get_masterTableView().get_editItems()[0];
                        var rcbBnkAcc = editItem.findControl("rcbBnkAcc");
                        var rcbGroup = editItem.findControl("rcbGroup");
                        var rcbProviderSSN = editItem.findControl("rcbProviderSSN");
                        var rcbClmFrmTyp = editItem.findControl("rcbClmFrmTyp");
                        var rntbClaimNum = editItem.findControl("rntbClaimNum");
                        var rcbEmployeeSSN = editItem.findControl("rcbEmployeeSSN");
                        var rcbRepLoc = editItem.findControl("rcbRepLoc");

                        if ((rcbBnkAcc.get_value() == "") && (rcbGroup.get_value() == "") && (rcbProviderSSN.get_value() == "") && (rcbClmFrmTyp.get_value() == "") && (rntbClaimNum.get_value() == "") && (rcbRepLoc.get_value() == "") && (rcbEmployeeSSN.get_value() == "")) {
                            alert("Add atleast one criteria or cancel updating");
                            args.set_cancel(true);
                        }
                    }
                }

                function rgBatchCriteria_OnGridCreated(sender, args) {
                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;

                    var otherCtrlHt = 75;
                    var decideHt = (browserWinHeight - otherCtrlHt) * 0.5;

                    if (scrollArea != null) {
                        if (decideHt > dataHeight) {
                            scrollArea.style.height = dataHeight + 17 + "px";
                        }
                        else {
                            scrollArea.style.height = decideHt + "px";
                        }
                    }

                    if ($find("<%= rgBatchCriteria.ClientID %>") != null) {
                        if ($find("<%= rgBatchCriteria.ClientID %>").get_masterTableView().get_selectedItems().length > 0) {
                            scrollArea.scrollTop = $find("<%= rgBatchCriteria.ClientID %>").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                        }
                    }
                }

                function AddPayBatCriteria_OnClientClick(sender) {
                    if (document.getElementById("<%= hfPayBatchId.ClientID %>").value == "") {
                        alert("Please select any Batch or Create New Batch");
                        return false;
                    }
                }
                
                function GetRadWindow() {
                    var oWindow = null;
                    if (window.radWindow) oWindow = window.radWindow; //Will work in Moz in all cases, including clasic dialog
                    else if (window.frameElement.radWindow) oWindow = window.frameElement.radWindow; //IE (and Moz az well) 
                    return oWindow;
                }

                function DeleteBatchSuccess(result) {
                    if (result.split("|")[0] == "SUCCESS") {
                        document.getElementById("<%=hfPayBatchId.ClientID %>").value = "";
                    }
                }

                function DeleteBatchFailure(result) {
                    alert(result.get_message());
                }


                function rcbGroup_OnClientItemsRequesting(sender, args) {
                    args.get_context()["matchStr"] = sender.get_text();
                    args.get_context()["grpUniversity"] = "N";
                    args.get_context()["Corporate"] = "N";
                }

                function PaymtBtchcritDelCmdClmn_OnClientClick(sender, index) {
                    $find("<%= rgBatchCriteria.ClientID%>").get_masterTableView().clearSelectedItems();
                    $find("<%= rgBatchCriteria.ClientID %>").get_masterTableView().get_dataItems()[index].set_selected(true);
                    var bnkAcc = sender.getAttribute("bnk_acc_code");
                    var grpNum = sender.getAttribute("grp_num");
                    var claimRef = sender.getAttribute("claim_ref");
                    var provSSN = sender.getAttribute("ProFidSSN");
                    var empSSN = sender.getAttribute("EmpFidSSN");
                    var location = sender.getAttribute("rep_loc_code");
                    var frmType = sender.getAttribute("frm_typ_code");
                    var dltMsg = "";
                    if (bnkAcc != "")
                        dltMsg = "Bank Account# " + bnkAcc;
                    if (grpNum != "") {
                        if (dltMsg != "")
                            dltMsg = dltMsg + ", Group Num# " + grpNum;
                        else
                            dltMsg = dltMsg + "Group Num# " + grpNum;
                    }
                    if (claimRef != "") {
                        if (dltMsg !="")
                            dltMsg = dltMsg + ", Claim Ref# " + claimRef;
                        else
                            dltMsg = dltMsg + "Claim Ref# " + claimRef;
                    }
                    if (provSSN != "") {
                        if (dltMsg !="")
                            dltMsg = dltMsg + ", Provider FID/SSN# " + provSSN;
                        else
                            dltMsg = dltMsg + "Provider FID/SSN# " + provSSN;
                    }
                    if (empSSN != "") {
                        if (dltMsg !="")
                            dltMsg = dltMsg + ", Employee SSN# " + empSSN;
                        else
                            dltMsg = dltMsg + "Employee SSN# " + empSSN;
                    }
                    if (location != "") {
                        if (dltMsg !="")
                            dltMsg = dltMsg + ", Location# " + location;
                        else
                            dltMsg = dltMsg + "Location# " + location;
                    }
                    if (frmType != "") {
                        if (dltMsg !="")
                            dltMsg = dltMsg + ", Form Type# " + frmType;
                        else
                            dltMsg = dltMsg + "Form Type# " + frmType;
                    }
                    if (!confirm("Are you sure you want to delete this Payment Batch Criteria - \n" + dltMsg + " ?"))
                        return false;
                }

                function rbDelete_OnClientClicking(sender, args) {
                    var lblEditBatchId = document.getElementById("<%= lblEditBatchId.ClientID %>").innerHTML;
                    if ($find("<%= rgPayments.ClientID %>").get_masterTableView().get_dataItems().length > 0) {
                        alert("There is the payments for the Payment Batch ID - " + lblEditBatchId);
                        args.set_cancel(true);
                        return false;
                    }
                    var payBatCritLength = $find("<%= rgBatchCriteria.ClientID %>").get_masterTableView().get_dataItems().length > 0;
                    var dltMsg = "Are you sure you want to delete the Payment Batch ID - " + lblEditBatchId;
                    if (lblEditBatchId != "") {
                        if (payBatCritLength > 0)
                            dltMsg = "Are you sure you want to delete the Payment Batch ID - " + lblEditBatchId + " with all payment batch criteria "
                        if (!confirm(dltMsg + "?"))
                            args.set_cancel(true);
                    }
                }

                function rcbEmployeeSSN_OnClientLoad(sender, args) {
                    sender.requestItems();
                }
                function rbCreatePayments_OnClientClicking(sender, args) {
                    var DataItems = $find("<%= rgPayments.ClientID %>").get_masterTableView().get_dataItems();
                     if (DataItems.length == 0) {
                        alert("There is no payments to create Check/EFT.");
                        args.set_cancel(true);
                        return false;
                     }
                     else if (DataItems.length > 0) {
                         var res = confirm("Are you sure you want to create Check/EFT ?");
                         if (res == false)
                            args.set_cancel(true);
                     }
                }

//                function rbCreatePayments_OnClientClicking(sender, args) {
//                    var UnselectFlag = false;
//                    var DataItems = $find("<%= rgPayments.ClientID %>").get_masterTableView().get_dataItems();
//                    var Paymentvalue = "";
//                    var l_pymid = "";
//                    if ($find("<%= rgPayments.ClientID %>").get_masterTableView().get_selectedItems().length == 0) {
//                        alert("Please select atleast one Payment.");
//                        args.set_cancel(true);
//                        return false;
//                    }
//                    else {
//                        for (var Item = 0; Item < DataItems.length; Item++) {
//                            if (document.getElementById($find("rgPayments").get_masterTableView().get_dataItems()[Item].findElement("_SelectColumnSelectCheckBox").id).checked == false) {
//                                UnselectFlag = true;
//                                l_pymid = $find("<%= rgPayments.ClientID %>").get_masterTableView().get_dataItems()[Item].getDataKeyValue("pym_id");
//                                if ((Paymentvalue != null) && (Paymentvalue != "")) {
//                                    Paymentvalue += ",";
//                                }
//                                Paymentvalue += l_pymid;
//                            }
//                        }
//                        if (UnselectFlag == true) {
//                            PageMethods.DelUnwantedRec(Paymentvalue, DelUnwantedRecSuccess, DelUnwantedRecFailure);
//                        }
//                    }
//                }

//                function DelUnwantedRecSuccess(result) {
//                    if (result.split("|")[0] != "SUCCESS") {
//                        alert(result.split("|")[1]);
//                        return false;
//                    }
//                }

//                function DelUnwantedRecFailure(result) {
//                    alert(result.get_message());
//                }

                function rbDelPayments_OnClientClicking(sender, args) {
                    var rgPayments = $find("<%= rgPayments.ClientID %>").get_masterTableView();
                    var l_pymid = "";                    
                    var count = rgPayments.get_selectedItems().length;
                    if (document.getElementById("<%= hfPayBatchId.ClientID %>").value == "") {
                        alert("Please select any Batch or Create New Batch");
                        args.set_cancel(true);
                        return false;
                    }
                    if ($find("<%= rgPayments.ClientID %>").get_masterTableView().get_selectedItems().length == 0) {
                        alert("No payments selected");
                        args.set_cancel(true);
                        return false;
                    }
                    else {
                        for (var index = 0; index < count; index++) {
                            if (l_pymid == "") {
                                l_pymid = rgPayments.get_selectedItems()[0].getDataKeyValue("pym_id");                                
                            }
                            else {
                                l_pymid = l_pymid + "," + rgPayments.get_selectedItems()[index].getDataKeyValue("pym_id");                                
                            }
                        }
                        if (l_pymid != "") {
                            if (!confirm("The selected payments will get deleted. Are you sure you want to continue?")) {
                                return false;
                            }
                            PageMethods.DelUnwantedRec(l_pymid, DelButtonUnwantedRecSuccess, DelButtonUnwantedRecFailure);
                        }
                    }
                }

                function DelButtonUnwantedRecSuccess(result) {
                    if (result.split("|")[0] != "SUCCESS") {
                        alert(result.split("|")[1]);
                        return false;
                    }
                    else {
                        document.getElementById("<%= btnGridRebind.ClientID %>").click();
                    }
                }

                function DelButtonUnwantedRecFailure(result) {
                    alert(result.get_message());
                }
                
            </script>
        </telerik:RadScriptBlock>
        <telerik:RadScriptManager ID="rsmPaymentBatch" runat="server" EnablePageMethods="true"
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
        <telerik:RadAjaxLoadingPanel ID="ralpPaymentBatch" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="ramPaymentBatch" runat="server" ClientEvents-OnRequestStart="OnRequestStart">
            <ClientEvents />
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblPaymtTemplate">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblPaymtTemplate" LoadingPanelID="ralpPaymentBatch" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <table id="tblPaymtTemplate" runat="server" cellpadding="0" cellspacing="0" width="100%"
            style="table-layout: fixed">
            <tr>
                <td>
                    <table id="tblPaymtTmpHdr" runat="server" cellpadding="0" cellspacing="0" width="100%"
                        style="table-layout: fixed">
                        <tr>
                            <td>
                                <table id="tblEditBatch" runat="server" width="100%" cellpadding="0">
                                    <tr style="height: 25px">
                                        <td valign="top" style="width: 3%">
                                            <asp:ImageButton ID="imgFind" runat="server" Height="18px" Width="18px" ImageUrl="~/Picture/FindImage.jpg"
                                                ToolTip="Search Payment Batches" OnClientClick="return imgFind_OnClientClick(this);" />
                                        </td>
                                        <td valign="top" style="width: 6%; white-space: nowrap">
                                            <asp:Label ID="lblPaymentBatchId" runat="server" Width="100%" Text="Payment Batch ID"></asp:Label>
                                        </td>
                                        <td style="width: 1%;">
                                        </td>
                                        <td valign="top" style="width: 15%">
                                            <asp:Label ID="lblBatchName" runat="server" Text="Payment Batch Name"></asp:Label>
                                        </td>
                                        <td valign="top" style="width: 10%">
                                            <asp:Label ID="lblTemplate" runat="server" Text="Template"></asp:Label>
                                        </td>
                                        <td valign="top" style="width: 8%">
                                            <asp:Label ID="lblPrintMethod" runat="server" Text="Print Method"></asp:Label>
                                        </td>
                                        <td valign="top" style="width: 18%">
                                            <asp:Label ID="lblDesc" runat="server" Text="Description"></asp:Label>
                                        </td>
                                        <td valign="top" style="width: 10%">
                                            <asp:Label ID="lblRecipientType" runat="server" Text="Recipient Type"></asp:Label>
                                        </td>
                                        <td valign="top" style="width: 10%">
                                            <asp:Label ID="lblBatchType" runat="server" Text="Batch Type"></asp:Label>
                                        </td>
                                        <td valign="top" style="width: 9%">
                                            <asp:Label ID="lblProcessDate" runat="server" Text="Process Date"></asp:Label>
                                        </td>
                                        <td valign="top" style="width: 11%">
                                            <asp:Label ID="lblBatchDate" runat="server" Text="Batch Date"></asp:Label>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td valign="top" style="width: 3%">
                                            <asp:ImageButton ID="imgAddPayBatch" runat="server" Height="18px" Width="18px" ToolTip="Add Payment Batch"
                                                CommandName="InitInsert" ImageUrl="~/Picture/AddRecord.gif" Style="display: none;" />
                                        </td>
                                        <td valign="top" style="width: 6%">
                                            <asp:Label ID="lblEditBatchId" runat="server" SkinID="NoBold"></asp:Label>
                                        </td>
                                        <td style="width: 1%;">
                                        </td>
                                        <td valign="top" style="width: 15%">
                                            <telerik:RadTextBox ID="rtbBatchName" runat="server" Width="90%" TabIndex="1" MaxLength="40"
                                                Style="text-transform: uppercase" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                onkeydown="PreventBackSpaceTemp(this, event);">
                                            </telerik:RadTextBox>
                                            <asp:Label ID="lblreqBatchName" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                            <br />
                                            <asp:RequiredFieldValidator ID="rfvBatchName" runat="server" ControlToValidate="rtbBatchName"
                                                Display="Dynamic" ErrorMessage="Please enter Batch Name" ForeColor="Red" ValidationGroup="vgCreatePayment"></asp:RequiredFieldValidator>
                                        </td>
                                        <td valign="top" style="width: 10%">
                                            <telerik:RadComboBox ID="rcbPayBatchtemp" runat="server" MarkFirstMatch="true" HighlightTemplatedItems="true"
                                                Width="90%" DataSourceID="sdsBatchTemplates" DataTextField="Pay_bat_tmp_code"
                                                AutoPostBack="true" OnClientDropDownOpening="OnClientDropDownOpening" EmptyMessage="Select"
                                                OnClientFocus="rcbPayBatchtemp_OnClientFocus" Filter="StartsWith" TabIndex="2"
                                                DataValueField="Pay_Bat_tmp_id" OnClientSelectedIndexChanging="rcbPayBatchtemp_OnClientSelectedIndexChanging"
                                                DropDownWidth="650px" OnClientKeyPressing="rcbCombo_onClientKeyPressing" OnClientSelectedIndexChanged="rcbPayBatchtemp_OnClientSelectedIndexChanged">
                                                <HeaderTemplate>
                                                    <table width="620px">
                                                        <tr>
                                                            <td style="width: 90px;" align="left">
                                                                <asp:Label ID="lblHdrTemp" runat="server" Text="Template"></asp:Label>
                                                            </td>
                                                            <td style="width: 90px;" align="left">
                                                                <asp:Label ID="lblHdrPrintMeth" runat="server" Text="Print Method"></asp:Label>
                                                            </td>
                                                            <td style="width: 280px;" align="left">
                                                                <asp:Label ID="lblHdrDesc" runat="server" Text="Description"></asp:Label>
                                                            </td>
                                                            <td style="width: 80px;" align="left">
                                                                <asp:Label ID="lblHdrRecipType" runat="server" Text="Recipient Type"></asp:Label>
                                                            </td>
                                                            <td style="width: 80px;" align="left">
                                                                <asp:Label ID="lblHdrBatch" runat="server" Text="Batch Type"></asp:Label>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </HeaderTemplate>
                                                <ItemTemplate>
                                                    <table width="620px">
                                                        <tr>
                                                            <td style="width: 90px;" align="left">
                                                                <asp:Label ID="lblTemp" runat="server" SkinID="NoBold" Text='<%# Eval("Pay_bat_tmp_code") %>'></asp:Label>
                                                            </td>
                                                            <td style="width: 90px;" align="left">
                                                                <asp:Label ID="lblPrintMethod" runat="server" SkinID="NoBold" Text='<%# Eval("Print_method") %>'></asp:Label>
                                                            </td>
                                                            <td style="width: 280px;" align="left">
                                                                <asp:Label ID="lblHdrDesc" runat="server" SkinID="NoBold" Text='<%# Eval("description") %>'></asp:Label>
                                                            </td>
                                                            <td style="width: 80px;" align="left">
                                                                <asp:Label ID="lblHdrRecipType" runat="server" SkinID="NoBold" Text='<%# Eval("Recipient_Type") %>'></asp:Label>
                                                            </td>
                                                            <td style="width: 80px;" align="left">
                                                                <asp:Label ID="lblHdrBatch" runat="server" SkinID="NoBold" Text='<%# Eval("Pay_bat_typ_code") %>'></asp:Label>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </ItemTemplate>
                                            </telerik:RadComboBox>
                                        </td>
                                        <td valign="top" style="width: 10%">
                                            <telerik:RadComboBox ID="rcbPrintMethod" runat="server" MarkFirstMatch="true" Filter="StartsWith"
                                                OnClientKeyPressing="rcbCombo_onClientKeyPressing" TabIndex="3" Width="90%">
                                                <Items>
                                                    <telerik:RadComboBoxItem Text="PITNEY" Value="PITNEY" />
                                                    <telerik:RadComboBoxItem Text="DIRECT" Value="DIRECT" />
                                                </Items>
                                            </telerik:RadComboBox>
                                        </td>
                                        <td valign="top" style="width: 18%">
                                            <telerik:RadTextBox ID="rtbDesc" runat="server" Width="92%" ReadOnly="true" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                onkeydown="PreventBackSpaceTemp(this, event);">
                                            </telerik:RadTextBox>
                                        </td>
                                        <td valign="top" style="width: 10%">
                                            <telerik:RadComboBox ID="rcbRecipientType" runat="server" Width="90%" MarkFirstMatch="true"
                                                TabIndex="4" Filter="StartsWith" OnClientKeyPressing="rcbCombo_onClientKeyPressing"
                                                HighlightTemplatedItems="true">
                                                <Items>
                                                    <telerik:RadComboBoxItem Text="ALL" Value="ALL" />
                                                    <telerik:RadComboBoxItem Text="PROVIDER" Value="PROVIDER" />
                                                    <telerik:RadComboBoxItem Text="EMPLOYEE" Value="EMPLOYEE" />
                                                </Items>
                                            </telerik:RadComboBox>
                                        </td>
                                        <td valign="top" style="width: 10%">
                                            <telerik:RadComboBox ID="rcbBatchType" runat="server" MarkFirstMatch="true" HighlightTemplatedItems="true"
                                                DataSourceID="sdsBatchTypes" DataValueField="pay_bat_typ_id" DataTextField="pay_bat_typ_code"
                                                OnClientKeyPressing="rcbCombo_onClientKeyPressing" TabIndex="5" Filter="StartsWith"
                                                Width="90%" DropDownWidth="250px">
                                                <HeaderTemplate>
                                                    <table width="220px">
                                                        <tr>
                                                            <td style="width: 100px;" align="left">
                                                                <asp:Label ID="lblHdrBatchTyp" runat="server" Text="Batch Type"></asp:Label>
                                                            </td>
                                                            <td style="width: 100px;" align="left">
                                                                <asp:Label ID="lblHdrDesc" runat="server" Text="Description"></asp:Label>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </HeaderTemplate>
                                                <ItemTemplate>
                                                    <table width="220px">
                                                        <tr>
                                                            <td style="width: 100px;" align="left">
                                                                <asp:Label ID="lblBatchType" runat="server" SkinID="NoBold" Text='<%# Eval("pay_bat_typ_code") %>'></asp:Label>
                                                            </td>
                                                            <td style="width: 100px;" align="left">
                                                                <asp:Label ID="lblDesc" runat="server" SkinID="NoBold" Text='<%# Eval("description") %>'></asp:Label>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </ItemTemplate>
                                            </telerik:RadComboBox>
                                        </td>
                                        <td valign="top" style="width: 10%">
                                            <telerik:RadDatePicker ID="rdpProcessdate" runat="server" Width="100px">
                                                <DateInput ID="diProcessdate" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                                                    TabIndex="6" ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                                </DateInput>
                                            </telerik:RadDatePicker>
                                        </td>
                                        <td valign="top" style="width: 11%">
                                            <telerik:RadDatePicker ID="rdpbatchDate" runat="server" Width="100px">
                                                <DateInput ID="diBatchDate" runat="server" DisplayDateFormat="MM-dd-yyyy" DateFormat="MM-dd-yyyy"
                                                    TabIndex="7" ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                                </DateInput>
                                            </telerik:RadDatePicker>
                                        </td>
                                    </tr>
                                </table>
                                <table width="100%">
                                    <tr>
                                        <td valign="top" align="center">
                                            <telerik:RadButton ID="rbSave" runat="server" ValidationGroup="vgCreatePayment" CausesValidation="true"
                                                TabIndex="8" Text="Save" Width="100px">
                                            </telerik:RadButton>
                                            <telerik:RadButton ID="rbCancel" runat="server" TabIndex="9" Text="Cancel" Width="100px">
                                            </telerik:RadButton>
                                            <telerik:RadButton ID="rbDelete" runat="server" Text="Delete" TabIndex="10" Width="100px"
                                                OnClientClicking="rbDelete_OnClientClicking" Style="display: none;">
                                            </telerik:RadButton>
                                            <telerik:RadButton ID="rbClearAll" runat="server" Text="Clear All" TabIndex="11" Width="100px">
                                            </telerik:RadButton>
                                        </td>
                                    </tr>
                                </table>
                                <asp:SqlDataSource ID="sdsBatchTemplates" runat="server" ProviderName="System.Data.OracleClient"
                                    SelectCommand="SELECT
                                            Pbt.Pay_Bat_tmp_id
                                            ,Pbt.Pay_bat_tmp_code
                                            ,Pbt.description
                                            ,Pbt.Print_method
                                            ,Pbt.Recipient_Type
                                            ,Pbt.Pay_bat_typ_id
                                            ,bt.Pay_bat_typ_code
                                    FROM
                                            Payment_batch_templates     Pbt
                                            JOIN Payment_batch_types    bt ON(bt.Pay_bat_typ_id = Pbt.Pay_bat_typ_id)
                                    ORDER BY
                                            Pbt.Pay_bat_tmp_code"></asp:SqlDataSource>
                                <asp:SqlDataSource ID="sdsBatchTypes" runat="server" ProviderName="System.Data.OracleClient"
                                    SelectCommand="SELECT
                                                           pay_bat_typ_id
                                                           ,pay_bat_typ_code
                                                           ,Description
                                                    FROM
                                                           Payment_batch_Types"></asp:SqlDataSource>
                            </td>
                        </tr>
                        <tr>
                            <td style="padding-top: 2px">
                                <asp:Label ID="lblPaymtDtlHdr" runat="server" Text="Payment Batch Criteria" Visible="false"></asp:Label>
                            </td>
                        </tr>
                        <tr>
                            <td style="padding-top: 5px">
                                <telerik:RadGrid ID="rgBatchCriteria" runat="server" AllowAutomaticDeletes="false"
                                    AllowAutomaticInserts="false" AllowAutomaticUpdates="false" DataSourceID="sdsBatchCriteriaView"
                                    GroupPanelPosition="Top" AllowFilteringByColumn="false" Width="100%" AllowSorting="true">
                                    <GroupingSettings CaseSensitive="false" />
                                    <ClientSettings EnablePostBackOnRowClick="false">
                                        <Scrolling AllowScroll="true" UseStaticHeaders="true" FrozenColumnsCount="5" />
                                        <ClientEvents OnGridCreated="rgBatchCriteria_OnGridCreated" OnCommand="rgBatchCriteria_OnCommand" />
                                        <Selecting AllowRowSelect="true" />
                                    </ClientSettings>
                                    <MasterTableView AutoGenerateColumns="False" DataKeyNames="pay_bat_cri_id,bnk_acc_id,clm_hdr_id,claim_ref,grp_num,grp_id,ProFidSSN,ProPtyID,EmpFidSSN,EmpPtyID,rep_loc_code,rep_loc_id,frm_typ_id,bnk_acc_code,frm_typ_code"
                                        ClientDataKeyNames="pay_bat_cri_id,clm_hdr_id" DataSourceID="sdsBatchCriteriaView"
                                        Width="100%" EditMode="InPlace" CommandItemDisplay="Top" AllowSorting="true"
                                        AllowMultiColumnSorting="true">
                                        <CommandItemTemplate>
                                            <table id="tblPayBtchTmpdtl" runat="server" width="100%">
                                                <tr>
                                                    <td style="width: 20px;">
                                                        <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                            OnClientClick="return AddPayBatCriteria_OnClientClick(this);" CommandName="InitInsert"
                                                            ToolTip="Add Payment Batch Criteria" />
                                                    </td>
                                                    <td style="white-space: nowrap;">
                                                        <asp:LinkButton ID="lnkAddBtn" runat="server" CommandName="InitInsert" Text="Add Payment Batch Criteria"
                                                            ToolTip="Add Payment Batch Criteria" OnClientClick="return AddPayBatCriteria_OnClientClick(this);"
                                                            SkinID="NoBold"></asp:LinkButton>
                                                    </td>
                                                    <td align="right" style="white-space: nowrap; width: 70px;">
                                                        <asp:LinkButton ID="lnkPayBtchCriteClrFltr" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                                        </asp:LinkButton>
                                                    </td>
                                                    <td align="right" style="white-space: nowrap; width: 63px;">
                                                        <asp:LinkButton ID="lnkPayBtchCriteShwFltr" runat="server" Text="Show Filter" CommandName="ShowFilter"></asp:LinkButton>
                                                    </td>
                                                    <td align="right" width="20px" style="white-space: nowrap;">
                                                        <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                            Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                                    </td>
                                                </tr>
                                            </table>
                                        </CommandItemTemplate>
                                        <Columns>
                                            <telerik:GridEditCommandColumn ButtonType="ImageButton" InsertText="Save" UpdateText="Update"
                                                FilterControlAltText="Filter PaymtBtchCritEditCmdClmn column" UniqueName="PaymtBtchCritEditCmdClmn">
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="False" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="False" />
                                            </telerik:GridEditCommandColumn>
                                            <telerik:GridTemplateColumn DataField="bnk_acc_code" DataType="System.String" CurrentFilterFunction="StartsWith"
                                                AutoPostBackOnFilter="true" FilterControlAltText="Filter bnk_acc_code column"
                                                HeaderText="Bank Account" FilterControlWidth="80%" SortExpression="bnk_acc_code"
                                                UniqueName="bnk_acc_code">
                                                <EditItemTemplate>
                                                    <telerik:RadComboBox ID="rcbBnkAcc" runat="server" EmptyMessage="Select" MarkFirstMatch="True"
                                                        HighlightTemplatedItems="true" ResolvedRenderMode="Classic" DataSourceID="sdsBankAccount"
                                                        DataTextField="bnk_acc_code" OnClientKeyPressing="rcbCombo_onClientKeyPressing"
                                                        TabIndex="11" Width="80%" Filter="StartsWith" DropDownWidth="450px" DataValueField="bnk_acc_id">
                                                        <HeaderTemplate>
                                                            <table width="100%" style="table-layout: fixed">
                                                                <tr>
                                                                    <td style="width: 30%">
                                                                        <asp:Label ID="lblBnkAccHdr" runat="server" Text="Bank Account"></asp:Label>
                                                                    </td>
                                                                    <td style="width: 30%">
                                                                        <asp:Label ID="lblbnkAccNumhdr" runat="server" Text="Account Number"></asp:Label>
                                                                    </td>
                                                                    <td style="width: 40%">
                                                                        <asp:Label ID="lblBnkAccDesHdr" runat="server" Text="Description"></asp:Label>
                                                                    </td>
                                                                </tr>
                                                            </table>
                                                        </HeaderTemplate>
                                                        <ItemTemplate>
                                                            <table width="100%" style="table-layout: fixed">
                                                                <tr>
                                                                    <td style="width: 30%">
                                                                        <asp:Label ID="lblBnkAccDtl" runat="server" SkinID="NoBold" Text='<%# Eval("BNK_ACC_CODE") %>'></asp:Label>
                                                                    </td>
                                                                    <td style="width: 30%">
                                                                        <asp:Label ID="lblBnkAccNumDtl" runat="server" SkinID="NoBold" Text='<%# Eval("BNK_ACC_NUM") %>'></asp:Label>
                                                                    </td>
                                                                    <td style="width: 40%">
                                                                        <asp:Label ID="lblBnkAccDesDtl" runat="server" SkinID="NoBold" Text='<%# Eval("DESCRIPTION") %>'></asp:Label>
                                                                    </td>
                                                                </tr>
                                                            </table>
                                                        </ItemTemplate>
                                                    </telerik:RadComboBox>
                                                </EditItemTemplate>
                                                <ItemTemplate>
                                                    <asp:Label ID="lblBnkAccCode" runat="server" SkinID="NoBold" Text='<%# Eval("bnk_acc_code") %>'></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="150px"
                                                    Wrap="false" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="False" Width="150px" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="grp_num" DataType="System.string" FilterControlAltText="Filter grp_num column"
                                                HeaderText="Group Num" SortExpression="grp_num" UniqueName="grp_num" HeaderStyle-Font-Bold="true"
                                                AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                                <EditItemTemplate>
                                                    <telerik:RadComboBox ID="rcbGroup" runat="server" TabIndex="11" EmptyMessage="" AppendDataBoundItems="true"
                                                        Width="100px" DropDownWidth="350px" EnableLoadOnDemand="true" MarkFirstMatch="true"
                                                        HighlightTemplatedItems="true" OnClientItemsRequesting="rcbGroup_OnClientItemsRequesting"
                                                        Filter="StartsWith" OnClientItemsRequested="rcb_OnClientItemsRequested" OnClientKeyPressing="rcbCombo_onClientKeyPressing"
                                                        ChangeTextOnKeyBoardNavigation="true" AutoPostBack="false">
                                                        <WebServiceSettings Path="~/wsBackStage.asmx" Method="GetGroups">
                                                        </WebServiceSettings>
                                                        <HeaderTemplate>
                                                            <table>
                                                                <tr>
                                                                    <td style="width: 130px;">
                                                                        <asp:Label ID="lblHdrGrpNum" runat="server" Text="Group Num"></asp:Label>
                                                                    </td>
                                                                    <td style="width: 500px;">
                                                                        <asp:Label ID="lblHdrGrpName" runat="server" Text="Name"></asp:Label>
                                                                    </td>
                                                                </tr>
                                                            </table>
                                                        </HeaderTemplate>
                                                        <ClientItemTemplate>
                                                            <table >
                                                        <tr>
                                                            <td align="left" style="width: 80px;">
                                                               #= Text #
                                                            </td> 
                                                            <td align="left" >
                                                                #= Attributes.name #     
                                                            </td>
                                                        </tr>
                                                    </table>
                                                        </ClientItemTemplate>
                                                    </telerik:RadComboBox>
                                                </EditItemTemplate>
                                                <ItemTemplate>
                                                    <asp:Label ID="lblGrpNum" runat="server" Text='<%# Eval("grp_num") %>' SkinID="NoBold"></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle Wrap="False" Width="130px" HorizontalAlign="Center" VerticalAlign="Top" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="130px" Wrap="false" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="claim_ref" DataType="System.String" FilterControlAltText="Filter claim_ref column"
                                                HeaderText="Claim Ref" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true"
                                                FilterControlWidth="80%" SortExpression="claim_ref" UniqueName="claim_ref">
                                                <EditItemTemplate>
                                                    <telerik:RadNumericTextBox ID="rntbClaimNum" runat="server" NumberFormat-DecimalDigits="0"
                                                        TabIndex="13" Width="80%" NumberFormat-GroupSeparator="" 
                                                        MaxLength="20">
                                                    </telerik:RadNumericTextBox>
                                                </EditItemTemplate>
                                                <ItemTemplate>
                                                    <asp:Label ID="lblClaimRef" runat="server" SkinID="NoBold" Text='<%# Eval("claim_ref") %>'></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="150px"
                                                    Wrap="false" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="150px" Wrap="false" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="ProFidSSN" DataType="System.String" CurrentFilterFunction="StartsWith"
                                                AutoPostBackOnFilter="true" FilterControlAltText="Filter ProFidSSN column" HeaderText="Provider FID/SSN"
                                                FilterControlWidth="80%" SortExpression="ProFidSSN" UniqueName="ProFidSSN">
                                                <EditItemTemplate>
                                                    <telerik:RadComboBox ID="rcbProviderSSN" runat="server" EnableLoadOnDemand="true"
                                                        AppendDataBoundItems="true" Width="80%" Height="200px" OnClientDropDownOpening="rcbComboBox_OnClientDropDownOpening"
                                                        DropDownWidth="550px" EmptyMessage="" OnClientItemsRequesting="rcbComboBox_OnClientItemsRequesting"
                                                        OnClientItemsRequested="rcb_OnClientItemsRequested" TabIndex="14" OnClientKeyPressing="rcbCombo_onClientKeyPressing"
                                                        EnableVirtualScrolling="true" OnClientLoad="rcbComboBox_OnClientDropDownOpening"
                                                        ChangeTextOnKeyBoardNavigation="true" HighlightTemplatedItems="true">
                                                        <HeaderTemplate>
                                                            <table width="510px">
                                                                <tr>
                                                                    <td align="center" style="width: 110px;">
                                                                        <asp:Label ID="lblProSSNHdr" runat="server" Text="SSN"></asp:Label>
                                                                    </td>
                                                                    <td align="center" style="width: 230px;">
                                                                        <asp:Label ID="lblHdrProvName" runat="server" Text="Name"></asp:Label>
                                                                    </td>
                                                                    <td align="center" style="width: 90px;">
                                                                        <asp:Label ID="lblDOBHdr" runat="server" Text="DOB"></asp:Label>
                                                                    </td>
                                                                    <td align="center" style="width: 80px;">
                                                                        <asp:Label ID="lblGenDerHdr" runat="server" Text="Gender"></asp:Label>
                                                                    </td>
                                                                </tr>
                                                            </table>
                                                        </HeaderTemplate>
                                                        <ClientItemTemplate>
                                                            <table width="510px">
                                                        <tr>
                                                            <td align="left" style="width: 110px;">
                                                               #= Text #
                                                            </td> 
                                                            <td align="left" style="width: 230px;" >
                                                                #= Attributes.FullName #     
                                                            </td>
                                                            <td align="left" style="width: 90px;" >
                                                                #= Attributes.birth_date #     
                                                            </td>
                                                            <td align="left" style="width: 80px;" >
                                                                #= Attributes.gender #     
                                                            </td>
                                                        </tr>
                                                    </table>
                                                        </ClientItemTemplate>
                                                        <WebServiceSettings Path="CreatePaymentBatch.aspx" Method="GetProviders">
                                                        </WebServiceSettings>
                                                    </telerik:RadComboBox>
                                                </EditItemTemplate>
                                                <ItemTemplate>
                                                    <asp:Label ID="lblProviderSSN" runat="server" SkinID="NoBold" Text='<%# Eval("ProFidSSN") %>'></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="150px"
                                                    Wrap="false" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="150px" Wrap="false" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="EmpFidSSN" DataType="System.String" FilterControlAltText="Filter EmpFidSSN column"
                                                HeaderText="Employee SSN" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true"
                                                FilterControlWidth="80%" SortExpression="EmpFidSSN" UniqueName="EmpFidSSN">
                                                <EditItemTemplate>
                                                    <telerik:RadComboBox ID="rcbEmployeeSSN" runat="server" AppendDataBoundItems="true"
                                                        OnClientDropDownOpening="rcbComboBox_OnClientDropDownOpening" TabIndex="15" DropDownWidth="550px"
                                                        EmptyMessage="" Width="80%" EnableLoadOnDemand="true" MarkFirstMatch="true" OnClientKeyPressing="rcbCombo_onClientKeyPressing"
                                                        DataTextField="fid_ssn" HighlightTemplatedItems="true" OnClientItemsRequested="rcb_OnClientItemsRequested"
                                                        OnClientItemsRequesting="rcbEmployeeSSN_OnClientItemsRequesting" ChangeTextOnKeyBoardNavigation="true"
                                                        AutoPostBack="false">
                                                        <HeaderTemplate>
                                                            <table width="510px">
                                                                <tr>
                                                                    <td align="left" style="width: 110px;">
                                                                        <asp:Label ID="lblEmpSSNHdr" runat="server" Text="SSN"></asp:Label>
                                                                    </td>
                                                                    <td align="left" style="width: 230px;">
                                                                        <asp:Label ID="lblHdEmpName" runat="server" Text="Name"></asp:Label>
                                                                    </td>
                                                                    <td align="left" style="width: 90px;">
                                                                        <asp:Label ID="lblFrstNameHdr" runat="server" Text="First Name"></asp:Label>
                                                                    </td>
                                                                </tr>
                                                            </table>
                                                        </HeaderTemplate>
                                                        <ClientItemTemplate>
                                                            <table width="510px">
                                                        <tr>
                                                            <td align="left" style="width: 110px;">
                                                               #= Text #
                                                            </td> 
                                                            <td align="left" style="width: 230px;" >
                                                                #= Attributes.name #     
                                                            </td>
                                                            <td align="left" style="width: 90px;" >
                                                                #= Attributes.first_name #     
                                                            </td>
                                                        </tr>
                                                    </table>
                                                        </ClientItemTemplate>
                                                        <WebServiceSettings Path="CreatePaymentBatch.aspx" Method="GetEmployees">
                                                        </WebServiceSettings>
                                                    </telerik:RadComboBox>
                                                </EditItemTemplate>
                                                <ItemTemplate>
                                                    <asp:Label ID="lblEmployeeSSN" runat="server" SkinID="NoBold" Text='<%# Eval("EmpFidSSN") %>'></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="150px"
                                                    Wrap="false" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="150px" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="rep_loc_code" DataType="System.String" FilterControlAltText="Filter rep_loc_code column"
                                                HeaderText="Location" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true"
                                                FilterControlWidth="80%" SortExpression="rep_loc_code" UniqueName="rep_loc_code">
                                                <EditItemTemplate>
                                                    <telerik:RadComboBox ID="rcbRepLoc" runat="server" AppendDataBoundItems="true" EmptyMessage=""
                                                        Width="80%" EnableLoadOnDemand="true" MarkFirstMatch="true" DataTextField="claim_ref"
                                                        IsCaseSensitive="true" Style="text-transform: uppercase" DropDownWidth="650px"
                                                        TabIndex="16" OnClientKeyPressing="rcbCombo_onClientKeyPressing" OnClientDropDownOpening="rcbComboBox_OnClientDropDownOpening"
                                                        OnClientItemsRequested="rcb_OnClientItemsRequested" OnClientItemsRequesting="rcbComboBox_OnClientItemsRequesting"
                                                        ChangeTextOnKeyBoardNavigation="true" AutoPostBack="false" HighlightTemplatedItems="true">
                                                        <WebServiceSettings Method="GetLocation" Path="../wsMailRoom.asmx">
                                                        </WebServiceSettings>
                                                        <HeaderTemplate>
                                                            <table width="600px">
                                                                <tr>
                                                                    <td align="left" style="width: 80px;">
                                                                        <asp:Label ID="lblGrpNumNHdr" runat="server" Text="Group"></asp:Label>
                                                                    </td>
                                                                    <td align="left" style="width: 250px;">
                                                                        <asp:Label ID="lblGrpNameHdr" runat="server" Text="Name"></asp:Label>
                                                                    </td>
                                                                    <td align="left" style="width: 90px;">
                                                                        <asp:Label ID="lblLocHdr" runat="server" Text="Location"></asp:Label>
                                                                    </td>
                                                                    <td align="left" style="width: 180px;">
                                                                        <asp:Label ID="lblDescHdr" runat="server" Text="Description"></asp:Label>
                                                                    </td>
                                                                </tr>
                                                            </table>
                                                        </HeaderTemplate>
                                                        <ClientItemTemplate>
                                                            <table width="600px">
                                                                <tr>
                                                                    <td align="left" style="width: 80px;">
                                                                        #= Attributes.grp_num #
                                                                    </td> 
                                                                    <td align="left" style="width: 250px;" >
                                                                        #= Attributes.name #     
                                                                    </td>
                                                                    <td align="left" style="width: 90px;" >  
                                                                        #= Text #
                                                                    </td>
                                                                    <td align="left" style="width: 180px;" >
                                                                        #= Attributes.description #     
                                                                    </td>
                                                                </tr>
                                                            </table>
                                                        </ClientItemTemplate>
                                                    </telerik:RadComboBox>
                                                </EditItemTemplate>
                                                <ItemTemplate>
                                                    <asp:Label ID="lblRepLoc" runat="server" SkinID="NoBold" Text='<%# Eval("rep_loc_code") %>'></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="150px"
                                                    Wrap="false" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="150px" Wrap="false" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="frm_typ_code" DataType="System.String" CurrentFilterFunction="StartsWith"
                                                AutoPostBackOnFilter="true" FilterControlWidth="80%" FilterControlAltText="Filter frm_typ_code column"
                                                HeaderText="Form Type" SortExpression="frm_typ_code" UniqueName="frm_typ_code">
                                                <EditItemTemplate>
                                                    <telerik:RadComboBox ID="rcbClmFrmTyp" runat="server" EmptyMessage="Select" MarkFirstMatch="True"
                                                        DataSourceID="sdsClmFormType" DataTextField="frm_typ_code" DataValueField="frm_typ_id"
                                                        HighlightTemplatedItems="true" OnClientKeyPressing="rcbCombo_onClientKeyPressing"
                                                        TabIndex="17" Filter="StartsWith" DropDownWidth="250px" Width="70%" ResolvedRenderMode="Classic">
                                                        <HeaderTemplate>
                                                            <table width="100%" style="table-layout: fixed">
                                                                <tr>
                                                                    <td style="width: 50%">
                                                                        <asp:Label ID="lblFrmTypHdr" runat="server" Text="Form Type"></asp:Label>
                                                                    </td>
                                                                    <td style="width: 50%">
                                                                        <asp:Label ID="lblFrmTypDesHdr" runat="server" Text="Description"></asp:Label>
                                                                    </td>
                                                                </tr>
                                                            </table>
                                                        </HeaderTemplate>
                                                        <ItemTemplate>
                                                            <table width="100%" style="table-layout: fixed">
                                                                <tr>
                                                                    <td style="width: 50%">
                                                                        <asp:Label ID="lblFrmTypDtl" runat="server" SkinID="NoBold" Text='<%# Eval("FRM_TYP_CODE") %>'></asp:Label>
                                                                    </td>
                                                                    <td style="width: 50%">
                                                                        <asp:Label ID="lblFrmTypDesDtl" runat="server" SkinID="NoBold" Text='<%# Eval("DESCRIPTION") %>'></asp:Label>
                                                                    </td>
                                                                </tr>
                                                            </table>
                                                        </ItemTemplate>
                                                    </telerik:RadComboBox>
                                                </EditItemTemplate>
                                                <ItemTemplate>
                                                    <asp:Label ID="lblFrmType" runat="server" SkinID="NoBold" Text='<%# Eval("frm_typ_code") %>'></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="150px"
                                                    Wrap="false" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="150px" Wrap="false" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridButtonColumn ButtonType="ImageButton" FilterControlAltText="Filter PaymtBtchcritDelCmdClmn column"
                                                CommandName="Delete" UniqueName="PaymtBtchcritDelCmdClmn">
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="False" Width="50px" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" />
                                            </telerik:GridButtonColumn>
                                        </Columns>
                                    </MasterTableView>
                                </telerik:RadGrid>
                                <asp:SqlDataSource ID="sdsBatchCriteriaView" runat="server" ProviderName="System.Data.OracleClient"
                                    SelectCommand="SELECT
	                                                     pbc.pay_bat_cri_id
	                                                    ,pbc.pay_bat_id
	                                                    ,ba.bnk_acc_id
                                                        ,ba.bnk_acc_code
	                                                    ,g.grp_id
                                                        ,g.grp_num
                                                        ,ch.clm_hdr_id
                                                        ,ch.claim_ref
	                                                    ,pty_pro.fid_ssn           ProFidSSN
                                                        ,pty_pro.pty_id            ProPtyID
                                                        ,pty_emp.fid_ssn           EmpFidSSN
                                                        ,pty_emp.pty_id            EmpPtyID
	                                                    ,rl.rep_loc_id
                                                        ,rl.rep_loc_code
	                                                    ,cft.frm_typ_id
	                                                    ,cft.frm_typ_code
                                                   FROM
	                                                    payment_batch_criteria      pbc                                                        
	                                                    LEFT JOIN  bank_accounts         ba  ON (ba.bnk_acc_id = pbc.bnk_acc_id)
                                                        LEFT JOIN  groups                g   ON (g.grp_id = pbc.grp_id)
                                                        LEFT JOIN  claim_hdrs            ch  ON (ch.clm_hdr_id = pbc.clm_hdr_id)
                                                        LEFT JOIN  parties               pty_pro  ON (pty_pro.pty_id = pbc.pty_id_provider)
                                                        LEFT JOIN  parties               pty_emp  ON (pty_emp.pty_id = pbc.pty_id_employee)
                                                        LEFT JOIN  reporting_locations   rl       ON (rl.rep_loc_id = pbc.rep_loc_id)
                                                        LEFT JOIN  claim_form_types      cft      ON (cft.frm_typ_id = pbc.frm_typ_id)
                                                   WHERE
	                                                    pbc.pay_bat_id = :P_PAY_BAT_ID
                                                   ORDER BY
                                                        pbc.pay_bat_cri_id">
                                    <SelectParameters>
                                        <asp:ControlParameter ControlID="hfPayBatchId" Name="P_PAY_BAT_ID" DbType="Int32"
                                            DefaultValue="0" PropertyName="Value" />
                                    </SelectParameters>
                                </asp:SqlDataSource>
                            </td>
                        </tr>
                        <tr>
                            <td style="padding-top: 5px">
                                <telerik:RadGrid ID="rgPayments" runat="server" DataSourceID="sdsPayments" Width="100%"
                                    AllowAutomaticDeletes="true" AllowMultiRowSelection="true" AllowSorting="true">
                                    <ClientSettings>
                                        <Selecting AllowRowSelect="true" />
                                        <Scrolling AllowScroll="true" UseStaticHeaders="true" FrozenColumnsCount="3" ScrollHeight="100px" />
                                        <ClientEvents OnCommand="function(){}" OnGridCreated="rgPayments_OnGridCreated" />
                                    </ClientSettings>
                                    <MasterTableView AutoGenerateColumns="False" DataKeyNames="pym_id,fid_ssn,instrument_type,chk_bat_id" ClientDataKeyNames="pym_id,fid_ssn,instrument_type"
                                        DataSourceID="sdsPayments" CommandItemDisplay="Top" AllowAutomaticDeletes="true"
                                        AllowSorting="true" AllowMultiColumnSorting="true">
                                        <CommandItemTemplate>
                                            <table id="tblcmd" runat="server" width="100%">
                                                <tr>
                                                    <td align="left">
                                                        <asp:Label ID="lblPayHdr" runat="server" Text="Payments" SkinID="NoBold"></asp:Label>
                                                    </td>
                                                </tr>
                                            </table>
                                        </CommandItemTemplate>
                                        <Columns>
                                            <telerik:GridBoundColumn DataField="instrument_type" DataType="System.String" FilterControlAltText="Filter instrument_type column"
                                                HeaderText="Payment Type" SortExpression="instrument_type" UniqueName="instrument_type">
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" Font-Bold="true" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="100px" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="fid_ssn" DataType="System.String" FilterControlAltText="Filter fid_ssn column"
                                                HeaderText="SSN/TIN" SortExpression="fid_ssn" UniqueName="fid_ssn">
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" Font-Bold="true" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="100px" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="RecipientName" FilterControlAltText="Filter RecipientName column"
                                                HeaderText="Recipient Name" SortExpression="RecipientName" UniqueName="RecipientName">
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="200px" Font-Bold="true" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="200px" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="TotalAmt" DataType="System.Int32" FilterControlAltText="Filter TotalAmt column"
                                                DataFormatString="{0:n2}" HeaderText="Amount" SortExpression="TotalAmt" UniqueName="TotalAmt">
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="70px" Font-Bold="true" />
                                                <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="70px" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridTemplateColumn DataField="refun_req_flag" UniqueName="refun_req_flag"
                                                HeaderText="Ref?" SortExpression="refun_req_flag">
                                                <ItemTemplate>
                                                    <asp:CheckBox ID="chRefreqflag" runat="server" Checked='<%# If(Eval("refun_req_flag") Is DBNull.Value, "False", IIF(Eval("refun_req_flag")="Y","True","False")) %>'
                                                        Enabled="false" />
                                                </ItemTemplate>
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px" Font-Bold="true" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn UniqueName="DetailsButton">
                                                <ItemTemplate>
                                                    <telerik:RadButton ID="rbdetailsButton" runat="server" Text="Details" AutoPostBack="false"
                                                        OnClientClicked="rbdetailsButton_OnClientClicked">
                                                    </telerik:RadButton>
                                                </ItemTemplate>
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="80px" Font-Bold="true" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="80px" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridBoundColumn DataField="bnk_acc_code" DataType="System.String" FilterControlAltText="Filter BNK_ACC_ID column"
                                                HeaderText="Bank Account" SortExpression="bnk_acc_code" UniqueName="bnk_acc_code">
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" Font-Bold="true" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="100px" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="Address" DataType="System.String" FilterControlAltText="Filter Address column"
                                                HeaderText="Address" SortExpression="Address" UniqueName="Address">
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="200px" Font-Bold="true" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="200px" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="chk_bat_id" DataType="System.Int32" FilterControlAltText="Filter chk_bat_id column" 
                                                HeaderText="Check/EFT Batch" SortExpression="chk_bat_id" UniqueName="chk_bat_id">
                                                 <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" Font-Bold="true" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="100px" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridClientSelectColumn UniqueName="SelectColumn">
                                                <HeaderStyle VerticalAlign="Top" HorizontalAlign="Center" Width="50px" />
                                                <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" Width="50px" />
                                            </telerik:GridClientSelectColumn>
                                        </Columns>
                                    </MasterTableView>
                                </telerik:RadGrid>
                                <asp:SqlDataSource ID="sdsPayments" runat="server" ProviderName="System.Data.OracleClient"
                                    SelectCommand="SELECT DISTINCT
                                                            pym.pym_id
                                                            , (SELECT bnk_acc_code FROM Bank_accounts WHERE bnk_acc_id = pym.bnk_acc_id) bnk_acc_code
                                                            , pym.add_id
                                                            , pym.pty_id
                                                            , p.fid_ssn           
                                                            , pym.instrument_type
                                                            , trim(p.name) || DECODE(p.suffix, NULL, NULL, ' ' || trim(p.suffix)) || DECODE(p.first_name, NULL, '', ', ') || trim(p.first_name ) || DECODE(p.middle_initial, NULL, NULL, ' ' || trim(p.middle_initial))  RecipientName 
                                                            , nvl(pym_pkg.get_pym_amt(pym.pym_id), 0)            TotalAmt
                                                            , pym_pkg.is_pym_refund_req(pym.pym_id)                              refun_req_flag
                                                            , clm_pkg.get_address(pym.add_id)                                    Address
                                                            , cb.chk_bat_id                                                      chk_bat_id
                                            FROM
                                                            Payments                                                         pym
                                                            JOIN  Parties                                                    P      ON (p.pty_id = pym.pty_id)
                                                            JOIN claim_detail_payments                                       cdp    ON (pym.pym_id = cdp.pym_id)
                                                            LEFT JOIN check_reg_payment_details                              crpd   ON ( cdp.cdp_id = crpd.cdp_id)
                                                            LEFT JOIN check_register                                         cr     ON ( crpd.chk_reg_id = cr.chk_reg_id)
                                                            LEFT JOIN check_batches                                          cb     ON ( cr.chk_bat_id = cb.chk_bat_id )
                                                            
                                            WHERE
                                                            pym.pay_bat_id = :P_PAY_BAT_ID
                                            ORDER BY
                                                            RecipientName">
                                    <SelectParameters>
                                        <asp:ControlParameter ControlID="hfPayBatchId" Name="P_PAY_BAT_ID" DbType="Int32"
                                            DefaultValue="0" PropertyName="Value" />
                                    </SelectParameters>
                                </asp:SqlDataSource>
                            </td>
                        </tr>
                        <tr>
                            <td>
                                <asp:SqlDataSource ID="sdsClmFormType" runat="server" ProviderName="System.Data.OracleClient"
                                    SelectCommand="SELECT
                                            frm_typ_id
                                            , frm_typ_code
                                            , description
                                    FROM
                                            claim_form_types
                                    ORDER BY
                                            frm_typ_code "></asp:SqlDataSource>
                                <asp:SqlDataSource ID="sdsBankAccount" runat="server" ProviderName="System.Data.OracleClient"
                                    SelectCommand="SELECT
                                            bnk_acc_id
                                            , bnk_acc_code
                                            , description
                                            , bnk_acc_num
                                    FROM
                                            bank_accounts
                                    ORDER BY
                                            bnk_acc_code "></asp:SqlDataSource>
                            </td>
                        </tr>
                        <tr>
                            <td>
                                <asp:HiddenField ID="hfClmHdrId" runat="server" />
                                <asp:HiddenField ID="hfAdd" runat="server" />
                                <asp:HiddenField ID="hfPayBatchId" runat="server" />
                                <asp:HiddenField ID="hfPayBatName" runat="server" />
                                <asp:HiddenField ID="hfProcessDate" runat="server" />
                                <asp:HiddenField ID="hfBatchDate" runat="server" />
                                <asp:Button ID="btnRebind" runat="server" Style="display: none" />
                                <asp:Button ID="btnCommPrevPay" runat ="server" style ="display:none"/>
                                <asp:Button ID="btnGridRebind" runat ="server" style="display :none "/>
                                <uc:paymentbatch ID="ucPaymentBatch" runat="server" />
                            </td>
                        </tr>
                        <tr>
                            <td>
                                <telerik:RadWindow ID="rwPaymentDetails" runat="server" Width="800px" Height="350px"
                                    Title="Payment Details" Modal="true" Behaviors="Close,Move" VisibleStatusbar="false"
                                    OnClientClose="rwPaymentDetails_OnClientClose" OnClientShow="rwPaymentDetails_OnClientShow">
                                    <ContentTemplate>
                                        <table id="tblPayments" runat="server" width="100%" style="table-layout: fixed">
                                            <tr>
                                                <td>
                                                    <telerik:RadGrid ID="rgPaymentDetails" runat="server" Width="770px" AllowSorting="true">
                                                        <ClientSettings>
                                                            <ClientEvents OnCommand="function(){}" OnRowSelected="rgPaymentDetails_OnRowSelected"
                                                                OnDataBound="rgPaymentDetails_OnDataBound" />
                                                            <Scrolling AllowScroll="true" UseStaticHeaders="true" FrozenColumnsCount="5" />
                                                            <Selecting AllowRowSelect="true" />
                                                        </ClientSettings>
                                                        <MasterTableView AutoGenerateColumns="false" DataKeyNames="ClmHdrId" ClientDataKeyNames="ClmHdrId">
                                                            <Columns>
                                                                <telerik:GridBoundColumn DataField="ClmRefNum" DataType="System.String" FilterControlAltText="Filter ClmRefNum column"
                                                                    HeaderText="Claim Num" SortExpression="ClmRefNum" AllowSorting="false" UniqueName="ClmRefNum">
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" Font-Bold="true"
                                                                        Wrap="false" />
                                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="100px" Wrap="false" />
                                                                </telerik:GridBoundColumn>
                                                                <telerik:GridBoundColumn DataField="GrpNum" DataType="System.String" FilterControlAltText="Filter GrpNum column"
                                                                    HeaderText="Group Num" SortExpression="GrpNum" AllowSorting="false" UniqueName="GrpNum">
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" Font-Bold="true"
                                                                        Wrap="false" />
                                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="100px" Wrap="false" />
                                                                </telerik:GridBoundColumn>
                                                                <telerik:GridBoundColumn DataField="ClaimDate" FilterControlAltText="Filter ClaimDate column"
                                                                    HeaderText="Claim Date" SortExpression="ClaimDate" AllowSorting="false" UniqueName="ClaimDate">
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" Font-Bold="true"
                                                                        Wrap="false" />
                                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" Wrap="false" />
                                                                </telerik:GridBoundColumn>
                                                                <telerik:GridBoundColumn DataField="ClaimPaid" DataType="System.Int32" FilterControlAltText="Filter ClaimPaid column"
                                                                    HeaderText="Amount" SortExpression="ClaimPaid" UniqueName="ClaimPaid" DataFormatString="{0:n2}"
                                                                    AllowSorting="false">
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" Font-Bold="true"
                                                                        Wrap="false" />
                                                                    <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="100px" Wrap="false" />
                                                                </telerik:GridBoundColumn>
                                                                <telerik:GridBoundColumn DataField="FormTypCode" DataType="System.String" FilterControlAltText="Filter FormTypCode column"
                                                                    HeaderText="Form Type" SortExpression="FormTypCode" UniqueName="FormTypCode"
                                                                    AllowSorting="false">
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" Font-Bold="true"
                                                                        Wrap="false" />
                                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="100px" Wrap="false" />
                                                                </telerik:GridBoundColumn>
                                                                <telerik:GridBoundColumn DataField="ClmStaCode" DataType="System.String" FilterControlAltText="Filter ClmStaCode column"
                                                                    HeaderText="Code" SortExpression="ClmStaCode" UniqueName="ClmStaCode" AllowSorting="false">
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="120px" Font-Bold="true"
                                                                        Wrap="false" />
                                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="120px" Wrap="false" />
                                                                </telerik:GridBoundColumn>
                                                                <telerik:GridBoundColumn DataField="ProviderSSN" DataType="System.String" FilterControlAltText="Filter ProviderSSN column"
                                                                    HeaderText="Provider TIN/SSN" SortExpression="ProviderSSN" UniqueName="ProviderSSN"
                                                                    AllowSorting="false">
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="120px" Font-Bold="true"
                                                                        Wrap="false" />
                                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="120px" Wrap="false" />
                                                                </telerik:GridBoundColumn>
                                                                <telerik:GridBoundColumn DataField="ProviderName" DataType="System.String" FilterControlAltText="Filter ProviderName column"
                                                                    HeaderText="Provider Name" SortExpression="ProviderName" UniqueName="ProviderName"
                                                                    AllowSorting="false">
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="180px" Font-Bold="true"
                                                                        Wrap="false" />
                                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="180px" Wrap="false" />
                                                                </telerik:GridBoundColumn>
                                                                <telerik:GridBoundColumn DataField="ProvFirstName" DataType="System.String" FilterControlAltText="Filter ProvFirstName column"
                                                                    HeaderText="Provider First Name" SortExpression="ProvFirstName" UniqueName="ProvFirstName"
                                                                    AllowSorting="false">
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="125px" Font-Bold="true"
                                                                        Wrap="false" />
                                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="125px" Wrap="false" />
                                                                </telerik:GridBoundColumn>
                                                                <telerik:GridBoundColumn DataField="PatientSSN" DataType="System.String" FilterControlAltText="Filter PatientSSN column"
                                                                    HeaderText="Patient SSN" SortExpression="PatientSSN" UniqueName="PatientSSN"
                                                                    AllowSorting="false">
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" Font-Bold="true"
                                                                        Wrap="false" />
                                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="100px" Wrap="false" />
                                                                </telerik:GridBoundColumn>
                                                                <telerik:GridBoundColumn DataField="PatientName" DataType="System.String" FilterControlAltText="Filter PatientName column"
                                                                    HeaderText="Patient Name" SortExpression="PatientName" UniqueName="PatientName"
                                                                    AllowSorting="false">
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="120px" Font-Bold="true"
                                                                        Wrap="false" />
                                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="120px" Wrap="false" />
                                                                </telerik:GridBoundColumn>
                                                                <telerik:GridBoundColumn DataField="PatientFirstName" DataType="System.String" FilterControlAltText="Filter PatientFirstName column"
                                                                    HeaderText="Patient First Name" SortExpression="PatientFirstName" UniqueName="PatientFirstName"
                                                                    AllowSorting="false">
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="125px" Font-Bold="true"
                                                                        Wrap="false" />
                                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="125px" Wrap="false" />
                                                                </telerik:GridBoundColumn>
                                                            </Columns>
                                                        </MasterTableView>
                                                    </telerik:RadGrid>
                                                </td>
                                            </tr>
                                            <tr>
                                                <td>
                                                    <table width="100%">
                                                        <tr>
                                                            <td align="right" style="width: 28%">
                                                                <asp:Label ID="lblPayments" runat="server" Text="Total" SkinID="NoBold"></asp:Label>
                                                            </td>
                                                            <td align="left" style="width: 72%">
                                                                <telerik:RadNumericTextBox ID="rtbTotal" runat="server" EnabledStyle-HorizontalAlign="Right"
                                                                    NumberFormat-DecimalDigits="2" Width="90px" ReadOnly="true" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                                    onkeydown="PreventBackSpaceTemp(this, event);">
                                                                </telerik:RadNumericTextBox>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </td>
                                            </tr>
                                            <tr>
                                                <td>
                                                    <telerik:RadGrid ID="rgDetails" runat="server" Width="770px" AllowSorting="true">
                                                        <ClientSettings>
                                                            <ClientEvents OnCommand="function(){}" OnGridCreated="rgPaymentDetails_OnGridCreated" />
                                                            <Scrolling AllowScroll="true" UseStaticHeaders="true" FrozenColumnsCount="5" />
                                                            <Selecting AllowRowSelect="true" />
                                                        </ClientSettings>
                                                        <MasterTableView AutoGenerateColumns="false" DataKeyNames="ClmDetId">
                                                            <Columns>
                                                                <telerik:GridBoundColumn DataField="ClmDetId" DataType="System.Int32" FilterControlAltText="Filter ClmDetId column"
                                                                    HeaderText="ClmDetId" ReadOnly="True" SortExpression="ClmDetId" UniqueName="ClmDetId"
                                                                    AllowSorting="false" Visible="false">
                                                                </telerik:GridBoundColumn>
                                                                <telerik:GridBoundColumn DataField="DOSFrom" DataType="System.String" FilterControlAltText="Filter DOSFrom column"
                                                                    HeaderText="DOS From" SortExpression="DOSFrom" UniqueName="DOSFrom" AllowSorting="false">
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" Font-Bold="true"
                                                                        Wrap="false" />
                                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" Wrap="false" />
                                                                </telerik:GridBoundColumn>
                                                                <telerik:GridBoundColumn DataField="DOSTo" FilterControlAltText="Filter DOSTo column"
                                                                    HeaderText="DOS To" SortExpression="DOSTo" UniqueName="DOSTo" AllowSorting="false">
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" Font-Bold="true"
                                                                        Wrap="false" />
                                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" Wrap="false" />
                                                                </telerik:GridBoundColumn>
                                                                <telerik:GridBoundColumn DataField="EntertedPrcCode" DataType="System.Int32" AllowSorting="false"
                                                                    FilterControlAltText="Filter EntertedPrcCode column" HeaderText="Proc Code" SortExpression="EntertedPrcCode"
                                                                    UniqueName="EntertedPrcCode">
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" Font-Bold="true"
                                                                        Wrap="false" />
                                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="100px" Wrap="false" />
                                                                </telerik:GridBoundColumn>
                                                                <telerik:GridBoundColumn DataField="AmountPaid" DataType="System.String" AllowSorting="false"
                                                                    FilterControlAltText="Filter AmountPaid column" HeaderText="Payment" SortExpression="AmountPaid"
                                                                    UniqueName="AmountPaid" DataFormatString="{0:n2}">
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" Font-Bold="true"
                                                                        Wrap="false" />
                                                                    <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="100px" Wrap="false" />
                                                                </telerik:GridBoundColumn>
                                                                <telerik:GridBoundColumn DataField="AmountCharged" DataType="System.String" AllowSorting="false"
                                                                    FilterControlAltText="Filter AmountCharged column" HeaderText="Charge" SortExpression="AmountCharged"
                                                                    UniqueName="AmountCharged" DataFormatString="{0:n2}">
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="110px" Font-Bold="true"
                                                                        Wrap="false" />
                                                                    <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="110px" Wrap="false" />
                                                                </telerik:GridBoundColumn>
                                                                <telerik:GridBoundColumn DataField="RepricedAmount" DataType="System.String" AllowSorting="false"
                                                                    FilterControlAltText="Filter RepricedAmount column" HeaderText="Reprice" SortExpression="RepricedAmount"
                                                                    UniqueName="RepricedAmount">
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" Font-Bold="true"
                                                                        Wrap="false" />
                                                                    <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="100px" Wrap="false" />
                                                                </telerik:GridBoundColumn>
                                                                <telerik:GridBoundColumn DataField="ContarctAmount" DataType="System.String" AllowSorting="false"
                                                                    FilterControlAltText="Filter ContarctAmount column" HeaderText="Contract Discount"
                                                                    SortExpression="ContarctAmount" UniqueName="ContarctAmount" DataFormatString="{0:n2}">
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="120px" Font-Bold="true"
                                                                        Wrap="false" />
                                                                    <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="120px" Wrap="false" />
                                                                </telerik:GridBoundColumn>
                                                                <telerik:GridBoundColumn DataField="IneligibleAmount" DataType="System.String" AllowSorting="false"
                                                                    FilterControlAltText="Filter IneligibleAmount column" HeaderText="Inel" SortExpression="IneligibleAmount"
                                                                    UniqueName="IneligibleAmount">
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="120px" Font-Bold="true"
                                                                        Wrap="false" />
                                                                    <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="120px" Wrap="false" />
                                                                </telerik:GridBoundColumn>
                                                                <telerik:GridBoundColumn DataField="DeductableAmount" DataType="System.String" AllowSorting="false"
                                                                    FilterControlAltText="Filter DeductableAmount column" HeaderText="Deduct" SortExpression="DeductableAmount"
                                                                    UniqueName="DeductableAmount" DataFormatString="{0:n2}">
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" Font-Bold="true"
                                                                        Wrap="false" />
                                                                    <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="100px" Wrap="false" />
                                                                </telerik:GridBoundColumn>
                                                                <telerik:GridBoundColumn DataField="CoPayAmount" DataType="System.String" AllowSorting="false"
                                                                    FilterControlAltText="Filter CoPayAmount column" HeaderText="Copay" SortExpression="CoPayAmount"
                                                                    UniqueName="CoPayAmount" DataFormatString="{0:n2}">
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="120px" Font-Bold="true"
                                                                        Wrap="false" />
                                                                    <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="120px" Wrap="false" />
                                                                </telerik:GridBoundColumn>
                                                                <telerik:GridNumericColumn DataField="CoinsuranceAmount" UniqueName="CoinsuranceAmount"
                                                                    DataFormatString="{0:n2}" DataType="System.Decimal" HeaderText="Co-Ins" AllowSorting="false">
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="120px" Font-Bold="true"
                                                                        Wrap="false" />
                                                                    <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="120px" Wrap="false" />
                                                                </telerik:GridNumericColumn>
                                                            </Columns>
                                                        </MasterTableView>
                                                    </telerik:RadGrid>
                                                </td>
                                            </tr>
                                            <tr>
                                                <td>
                                                    <table width="100%">
                                                        <tr>
                                                            <td align="right" style="width: 40%">
                                                                <asp:Label ID="lblDetTot" runat="server" Text="Total Claim Amount" SkinID="NoBold"></asp:Label>
                                                            </td>
                                                            <td align="left" style="width: 60%">
                                                                <telerik:RadNumericTextBox ID="rtbDetailsTotal" runat="server" EnabledStyle-HorizontalAlign="Right"
                                                                    NumberFormat-DecimalDigits="2" Width="100px" ReadOnly="true" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                                    onkeydown="PreventBackSpaceTemp(this, event);">
                                                                </telerik:RadNumericTextBox>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </td>
                                            </tr>
                                        </table>
                                    </ContentTemplate>
                                </telerik:RadWindow>
                            </td>
                        </tr>
                        <tr>
                            <td align="right">
                            <telerik:RadButton ID="rbDelPayments" runat="server" Text="Delete Payments" AutoPostBack="false"
                                    ToolTip="Delete Payments" OnClientClicking="rbDelPayments_OnClientClicking">
                                </telerik:RadButton>
                                <telerik:RadButton ID="rbGetPayments" runat="server" Text="Get Payments" AutoPostBack="false"
                                    ToolTip="Get Payments" OnClientClicking="rbGetPayments_OnClientClicking">
                                </telerik:RadButton>
                                <telerik:RadButton ID="rbCreatePayments" runat="server" Text="Create Check/EFT" AutoPostBack="true"
                                    ToolTip="Create Check/EFT" OnClientClicking="rbCreatePayments_OnClientClicking">
                                </telerik:RadButton>
                                <telerik:RadButton ID="rbPreviewPayments" runat="server" Text="Preview Payments"
                                    AutoPostBack="false" ToolTip="Preview Payments" OnClientClicking="rbPreviewPayments_OnClientClicking">
                                </telerik:RadButton>
                                <asp:HiddenField runat="server" ID="hfParam" />
                                 <asp:HiddenField ID="hfDefaultToTrdx" runat="server" />
                                <telerik:RadButton ID="rbFile" runat="server" Style="display: none;" />
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
