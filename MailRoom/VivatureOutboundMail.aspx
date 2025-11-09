<%@ Page Language="VB" AutoEventWireup="false" CodeFile="VivatureOutboundMail.aspx.vb"
    Inherits="MailRoom_VivatureOutboundMail" %>

<%@ Register Src="~/Tools/ucClientAttachments.ascx" TagName="ucClientAttachments"
    TagPrefix="UC" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="form1" runat="server">
        <telerik:RadScriptManager ID="rsmARMailOut" runat="server" EnablePageMethods="true" AsyncPostBackTimeout="9000">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js"></asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js"></asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js"></asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpARMailOut" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="ramARMailOut" runat="server">
            <ClientEvents OnRequestStart="onRequestStart" />
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblARMailOut">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblARMailOut" LoadingPanelID="ralpARMailOut" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="rgSearchBatches">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblARMailOut" LoadingPanelID="ralpARMailOut" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblAttachments">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblAttachments" LoadingPanelID="ralpARMailOut" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="rgSearchPreAuthBatches">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblARMailOut" LoadingPanelID="ralpARMailOut" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbARMailOut" runat="server">
            <script type="text/javascript">
                function onRequestStart(sender, args) {
                    if (args.get_eventTarget().indexOf("lnkFileName") >= 0) {
                        args.set_enableAjax(false);
                    }
                    if (args.get_eventTarget().indexOf("btnViewAttach") >= 0) {
                        args.set_enableAjax(false);
                    }
                    if (args.get_eventTarget().indexOf("lnkPreAuthFileName") >= 0) {
                        args.set_enableAjax(false);
                    }
                }

                function TransGrid_OnGridCreated(sender, args) {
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

                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                    var decideHt = browserWinHeight - 180;
                    if (decideHt > dataHeight) {
                        scrollArea.style.height = dataHeight + 17 + "px";
                    }
                    else {
                        scrollArea.style.height = decideHt + "px";
                    }
                }

                function rbCreateBatch_OnClientClicking(sender, args) {
                    if ($find("<%= rtbDescription.ClientID %>").get_value() == "") {
                        alert("Please enter Description");
                        args.set_cancel(true);
                        return false;
                    }

                    if ($find("<%= rdpBatchDate.ClientID %>").get_selectedDate() == null) {
                        alert("Please select Batch Date");
                        args.set_cancel(true);
                        return false;
                    }

                    if ($find("<%= rgARQueueTxns.ClientID %>").get_masterTableView().get_selectedItems().length == 0) {
                        alert("Please select atleast one AR Transactions");
                        args.set_cancel(true);
                        return false;
                    }
                }

                function imgBatch_OnClientClick(sender) {
                    $find('<%= rgSearchBatches.ClientID %>').clearSelectedItems();
                    $find('<%= rcbSearchStatus.ClientID %>').findItemByText("NEW").select();
                    $find('<%= rdpSearchBatchDate.ClientID %>').clear();
                    $find('<%= rtbSearchBatchName.ClientID %>').clear();
                    $find('<%= rtbSearchBatchID.ClientID %>').clear();
                    $find('<%= rtbARRefNum.ClientID %>').clear();
                    $find('<%= rgSearchBatches.ClientID %>').get_masterTableView().set_dataSource(new Array());
                    $find('<%= rgSearchBatches.ClientID %>').get_masterTableView().dataBind();
                    $find("<%= rwSearchBatch.ClientID %>").set_height(230);

                    $find("<%= rwSearchBatch.ClientID %>").show();
                    BindBatchGrid();
                    return false;
                }

                function rbFind_OnClientClicked(sender, args) {
                    BindBatchGrid();
                }

                function BindBatchGrid() {
                    $find('<%= ralpARMailOut.ClientID %>').show('<%= rgSearchBatches.ClientID %>');
                    var filterCond = "";
                    var ARRefNum = "";
                    var masterTableView = $find("<%= rgSearchBatches.ClientID %>").get_masterTableView();
                    if ($find("<%= rtbSearchBatchID.ClientID %>").get_value() != "") {
                        filterCond = filterCond + " AND aob.ar_outbound_batch_id like '" + $find("<%= rtbSearchBatchID.ClientID %>").get_value() + "%'";
                    }
                    if ($find("<%= rtbSearchBatchName.ClientID %>").get_value() != "") {
                        filterCond = filterCond + " AND UPPER(aob.description) like '" + $find("<%= rtbSearchBatchName.ClientID %>").get_value() + "%'";
                    }
                    if ($find("<%= rdpSearchBatchDate.ClientID %>").get_selectedDate() != null) {
                        filterCond = filterCond + " AND aob.batch_date = '" + $find("<%= rdpSearchBatchDate.ClientID %>").get_selectedDate().format("dd-MMM-yy") + "'";
                    }
                    if ($find("<%= rcbSearchStatus.ClientID %>").get_value() != "All") {
                        filterCond = filterCond + " AND aob.status = '" + $find("<%= rcbSearchStatus.ClientID %>").get_value() + "'";
                    }
                    if ($find("<%= rtbARRefNum.ClientID %>").get_value() != "") {
                        ARRefNum = "'" + $find("<%= rtbARRefNum.ClientID %>").get_value() + "%'"
                    }
                    PageMethods.GetARBatches(masterTableView.get_sortExpressions().toString(), filterCond, ARRefNum, GetCheckBatchesSuccess, GetCheckBatchesFailure);
                }

                function GetCheckBatchesSuccess(BatList) {
                    var rgBatches = $find('<%= rgSearchBatches.ClientID %>').get_masterTableView();
                    if (BatList.length > 0) {
                        if (BatList[0].ErrMsg == "SUCCESS") {
                            rgBatches.set_dataSource(BatList);
                            rgBatches.dataBind();
                            $find('<%= rgSearchBatches.ClientID %>').clearSelectedItems();
                        }
                        else {
                            alert(BatList[0].ErrMsg);
                        }
                    }
                    else {
                        SearchBatchesEmptyGrid();
                    }

                    rgSearchBatches_OnGridCreated($find('<%= rgSearchBatches.ClientID %>'), '');
                    $find('<%= ralpARMailOut.ClientID %>').hide('<%= rgSearchBatches.ClientID %>');
                    $find("<%= rwSearchBatch.ClientID %>").set_height(document.getElementById("<%= tblSearchBatches.ClientID %>").clientHeight + 50); 
                }

                function GetCheckBatchesFailure() {
                    alert("Problem in loading Batches. Please contact Administrator.");
                    $find('<%= ralpARMailOut.ClientID %>').hide('<%= rgSearchBatches.ClientID %>');
                }

                function rgSearchBatches_OnCommand(sender, args) {
                    BindBatchGrid();
                    args.set_cancel(true);
                }

                function rgSearchBatches_OnRowSelected(sender, args) {
                    document.getElementById("<%= hfBatchID.ClientID %>").value = args.get_item().get_dataItem()["BatID"];
                    $find("<%= rtbBatchNum.ClientID %>").set_value(args.get_item().get_dataItem()["BatID"]);
                    $find("<%= rtbPrintDesc.ClientID %>").set_value(args.get_item().get_dataItem()["BatName"]);
                    $find("<%= rtbPrintBatDate.ClientID %>").set_value(args.get_item().get_dataItem()["BatchDate"]);
                    $find("<%= rtbPrintStatus.ClientID %>").set_value(args.get_item().get_dataItem()["Status"]);
                    $find('<%= rwSearchBatch.ClientID %>').close();
                    $find('<%= ralpARMailOut.ClientID %>').show('<%= tblARMailOut.ClientID %>');
                }

                function rgSearchBatches_OnGridCreated(sender, args) {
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

                function SearchBatchesEmptyGrid() {
                    $find('<%= rgSearchBatches.ClientID %>').get_masterTableView().set_dataSource(new Array());
                    $find('<%= rgSearchBatches.ClientID %>').get_masterTableView().dataBind();
                }

                // Modified By Vignesh Babu.S.S on 12-16-2016
                function lnkDocCount_OnClientClick(ARQueueTxnID) {
                    var grid_window = $find("<%= ucClientAttachments.ClientID %>_rwAttachment_C_rgAttachment");
                    document.getElementById("<%= ucClientAttachments.ClientID %>" + "_hfCurrentContextAttchmtId").value = "PM_AR_QUEUE_TXN_ID"
                    document.getElementById("<%= ucClientAttachments.ClientID %>" + "_hfPmARQueueTxnId").value = ARQueueTxnID;
                    document.getElementById("<%= ucClientAttachments.ClientID %>" + "_rwAttachment" + "_C_hfShowAccumulator").value = "SHOW_ACCUM";
                    document.getElementById("<%= ucClientAttachments.ClientID %>" + "_hfShowHierarchy").value = "N"
                    document.getElementById("<%= ucClientAttachments.ClientID %>" + "_rwAttachment" + "_C_hfAttWndTitle").value = "Attachments - AR Ref #: " + ARQueueTxnID;
                    $telerik.findElement(grid_window.get_element(), "AddNewRecordButton").style.display = "none";
                    $telerik.findElement(grid_window.get_element(), "InitInsertButton").style.display = "none";
                    grid_window.get_masterTableView().getColumnByUniqueName("EditAttachCommandColumn").Display = false;
                    grid_window.get_masterTableView().getColumnByUniqueName("AttachmtDeleteColumn").Display = false;
                    $find("<%= ucClientAttachments.ClientID %>_rwAttachment").show();
                    GetBindAttachments();
                    return false;
                }

                function rbPrintBatch_OnClientClicking(sender, args) {
                    if ((document.getElementById("<%= hfBatchID.ClientID %>").value == "0") || (document.getElementById("<%= hfBatchID.ClientID %>").value == "")) {
                        alert("Please select a Batch");
                        args.set_cancel(true);
                        return false;
                    }
                }

                // Modified By Vignesh Babu.S.S on 12-19-2016 -- Begin
                function rbPrintBatchLabel_OnClientClicking(sender, args) {

                    if ((document.getElementById("<%= hfBatchID.ClientID %>").value == "0") || (document.getElementById("<%= hfBatchID.ClientID %>").value == "")) {
                        alert("Please select a Batch");
                        args.set_cancel(true);
                        return false;
                    }
                    if (($find("<%= rntbEmptyLabelCount.ClientID %>").get_value() > 29) || ($find("<%= rntbEmptyLabelCount.ClientID %>").get_value() < 0)) {
                        alert("Please enter No of Empty Label value between 0 - 29");
                        args.set_cancel(true);
                        return false;
                    }
                    $find('<%= ralpARMailOut.ClientID %>').show('<%= tblARMailOut.ClientID %>');
                    PageMethods.GetCurrentDateTime(GetCurrentDateTimeSuccess, GetCurrentDateTimeFailure);
                    args.set_cancel(true);

                }

                function GetCurrentDateTimeSuccess(dateTime) {
                    var batchID = document.getElementById("<%= hfBatchID.ClientID %>").value;
                    var reportname = "ARLabel";
                    var destformat = "PDF";
                    var paramlist = "+P_AR_BATCH_ID=" + batchID +
                        "+P_NO_OF_EMPTY_LABELS=" + $find("<%= rntbEmptyLabelCount.ClientID %>").get_value() + "+P_REPORT_TYPE=AR";
                    PageMethods.RunVivatureOutboundMailReport(paramlist, reportname, destformat, RunTelerikReportWithButtonOffSuccess, RunTelerikReportWithButtonOffFailure);
                }

                function GetCurrentDateTimeFailure(result) {
                    $find('<%= ralpARMailOut.ClientID %>').hide('<%= tblARMailOut.ClientID %>');
                    alert(result.get_message());
                }

                function RunTelerikReportWithButtonOffSuccess(result) {
                    if (result.split("|")[0] == "SUCCESS") {
                        document.getElementById("<%= hfParam.ClientID %>").value = result.split("|")[1];
                        $find("<%=rbFile.ClientID %>").click();
                    }
                    else {
                        alert(result.split("|")[0]);
                    }
                    $find('<%= ralpARMailOut.ClientID %>').hide('<%= tblARMailOut.ClientID %>');
                }

                function RunTelerikReportWithButtonOffFailure(result) {
                    $find('<%= ralpARMailOut.ClientID %>').hide('<%= tblARMailOut.ClientID %>');
                    alert(result.get_message());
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
                    if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13) || (args.get_keyCode == 8) || (args.get_keyCode == 46)) {
                        args.set_cancel(true);
                    }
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
                    $find("<%= rwDownloadFileList.ClientID %>").set_height(document.getElementById("<%= tblDownloadFileList.ClientID %>").clientHeight + 50);

                }

                function rwDownloadFileList_OnClientShow(sender, args) {
                    rgDownloadFile_OnGridCreated($find("<%= rgDownloadFile.ClientID %>"), '');
                    rgDownloadFile_OnGridCreated($find("<%= rgHcfaForms.ClientID %>"), '');
                }

                //Create Pre Auth Batch             - Added by Sruthi V
                function rbCreatePreAuth_OnClientClicking(sender, args) {
                    if ($find("<%= rtbCreatePreAuthDesc.ClientID %>").get_value() == "") {
                        alert("Please enter Description");
                        args.set_cancel(true);
                        return false;
                    }

                    if ($find("<%= rdpCreatePreAuthDatepicker.ClientID %>").get_selectedDate() == null) {
                        alert("Please select Batch Date");
                        args.set_cancel(true);
                        return false;
                    }

                    if ($find("<%= rgCreatePreAuthBatch.ClientID %>").get_masterTableView().get_selectedItems().length == 0) {
                        alert("Please select atleast one Pre Auth Transactions");
                        args.set_cancel(true);
                        return false;
                    }
                }

                function lnkDocumentCount_OnClientClick(AdsPreAuthCallRespId, AdsPreAutQueTxnId) {
                    var grid_window = $find("<%= ucClientAttachments.ClientID %>_rwAttachment_C_rgAttachment");
                    document.getElementById("<%= ucClientAttachments.ClientID %>" + "_hfCurrentContextAttchmtId").value = "ADS_PRE_AUTH_CALL_RESP_ID";
                    document.getElementById("<%= ucClientAttachments.ClientID %>" + "_hfPmAdsPreAuthCallRespId").value = AdsPreAuthCallRespId;
                    document.getElementById("<%= ucClientAttachments.ClientID %>" + "_rwAttachment" + "_C_hfShowAccumulator").value = "SHOW_ACCUM";
                    document.getElementById("<%= ucClientAttachments.ClientID %>" + "_hfShowHierarchy").value = "N"
                    document.getElementById("<%= ucClientAttachments.ClientID %>" + "_rwAttachment" + "_C_hfAttWndTitle").value = "Attachments - Pre Auth Txn# : " + AdsPreAutQueTxnId;
                    $telerik.findElement(grid_window.get_element(), "AddNewRecordButton").style.display = "none";
                    $telerik.findElement(grid_window.get_element(), "InitInsertButton").style.display = "none";
                    grid_window.get_masterTableView().getColumnByUniqueName("EditAttachCommandColumn").Display = false;
                    grid_window.get_masterTableView().getColumnByUniqueName("AttachmtDeleteColumn").Display = false;
                    $find("<%= ucClientAttachments.ClientID %>_rwAttachment").show();
                    GetBindAttachments();
                    return false;
                }

                //Print Pre Auth Batch                  - Added by Pavithra D
                function imgPreAuthBatch_OnClientClick(sender) {
                    $find('<%= rgSearchPreAuthBatches.ClientID %>').clearSelectedItems();
                    $find('<%= rcbSearchPreAuthStatus.ClientID %>').findItemByText("NEW").select();
                    $find('<%= rdpSearchPreAuthBatchDate.ClientID %>').clear();
                    $find('<%= rtbSearchPreAuthBatchName.ClientID %>').clear();
                    $find('<%= rtbSearchPreAuthBatchID.ClientID %>').clear();
                    $find('<%= rtbPreAuthTxnNum.ClientID %>').clear();
                    $find('<%= rgSearchPreAuthBatches.ClientID %>').get_masterTableView().set_dataSource(new Array());
                    $find('<%= rgSearchPreAuthBatches.ClientID %>').get_masterTableView().dataBind();
                    $find("<%= rwSearchPreAuthBatch.ClientID %>").set_height(230);

                    $find("<%= rwSearchPreAuthBatch.ClientID %>").show();
                    BindPreAuthBatchGrid();
                    return false;
                }

                function rbPreAuthFind_OnClientClicked(sender, args) {
                    BindPreAuthBatchGrid();
                }

                function BindPreAuthBatchGrid() {
                    $find('<%= ralpARMailOut.ClientID %>').show('<%= rgSearchPreAuthBatches.ClientID %>');
                    var filterCond = "";
                    var preAuthARTxnNum = "";
                    var masterTableView = $find("<%= rgSearchPreAuthBatches.ClientID %>").get_masterTableView();

                    if ($find("<%= rtbSearchPreAuthBatchID.ClientID %>").get_value() != "") {
                        filterCond = filterCond + " AND paob.pre_auth_out_bch_id like '" + $find("<%= rtbSearchPreAuthBatchID.ClientID %>").get_value() + "%'";
                    }
                    if ($find("<%= rtbSearchPreAuthBatchName.ClientID %>").get_value() != "") {
                        filterCond = filterCond + " AND UPPER(paob.description) like '" + $find("<%= rtbSearchPreAuthBatchName.ClientID %>").get_value() + "%'";
                    }
                    if ($find("<%= rdpSearchPreAuthBatchDate.ClientID %>").get_selectedDate() != null) {
                        filterCond = filterCond + " AND paob.batch_date = '" + $find("<%= rdpSearchPreAuthBatchDate.ClientID %>").get_selectedDate().format("dd-MMM-yy") + "'";
                    }
                    if ($find("<%= rcbSearchPreAuthStatus.ClientID %>").get_value() != "All") {
                        filterCond = filterCond + " AND paob.status = '" + $find("<%= rcbSearchPreAuthStatus.ClientID %>").get_value() + "'";
                    }
                     if ($find("<%= rtbPreAuthTxnNum.ClientID %>").get_value() != "") {
                         preAuthARTxnNum = "'" + $find("<%= rtbPreAuthTxnNum.ClientID %>").get_value() + "%'";
                    }
                    PageMethods.GetPreAuthBatches(masterTableView.get_sortExpressions().toString(), filterCond, preAuthARTxnNum, GetCheckPreAuthBatchesSuccess, GetCheckPreAuthBatchesFailure);
                }

                function GetCheckPreAuthBatchesSuccess(BatList) {
                    var rgPreAuthBatches = $find('<%= rgSearchPreAuthBatches.ClientID %>').get_masterTableView();
                    if (BatList.length > 0) {
                        if (BatList[0].ErrMsg == "SUCCESS") {
                            rgPreAuthBatches.set_dataSource(BatList);
                            rgPreAuthBatches.dataBind();
                            $find('<%= rgSearchPreAuthBatches.ClientID %>').clearSelectedItems();
                        }
                        else {
                            alert(BatList[0].ErrMsg);
                        }
                    }
                    else {
                        EmptyGrid();
                    }

                    rgSearchPreAuthBatches_OnGridCreated($find('<%= rgSearchPreAuthBatches.ClientID %>'), '');
                    $find('<%= ralpARMailOut.ClientID %>').hide('<%= rgSearchPreAuthBatches.ClientID %>');
                    $find("<%= rwSearchPreAuthBatch.ClientID %>").set_height(document.getElementById("<%= tblSearchPreAuthBatch.ClientID %>").clientHeight + 50);
                }

                function GetCheckPreAuthBatchesFailure() {
                    alert("Problem in loading Batches. Please contact Administrator.");
                    $find('<%= ralpARMailOut.ClientID %>').hide('<%= rgSearchPreAuthBatches.ClientID %>');
                }

                function rgSearchPreAuthBatches_OnCommand(sender, args) {
                    BindPreAuthBatchGrid();
                    args.set_cancel(true);
                }

                function rgSearchPreAuthBatches_OnRowSelected(sender, args) {
                    document.getElementById("<%= hfBatchID.ClientID %>").value = args.get_item().get_dataItem()["PreAuthBatID"];
                    $find("<%= rtbPreAuthBatchNum.ClientID %>").set_value(args.get_item().get_dataItem()["PreAuthBatID"]);
                    $find("<%= rtbPreAuthPrintDesc.ClientID %>").set_value(args.get_item().get_dataItem()["PreAuthBatName"]);
                    $find("<%= rtbPreAuthPrintBatDate.ClientID %>").set_value(args.get_item().get_dataItem()["PreAuthBatchDate"]);
                    $find("<%= rtbPreAuthPrintStatus.ClientID %>").set_value(args.get_item().get_dataItem()["PreAuthStatus"]);
                    $find('<%= rwSearchPreAuthBatch.ClientID %>').close();
                    $find('<%= ralpARMailOut.ClientID %>').show('<%= tblARMailOut.ClientID %>');
                }

                function rgSearchPreAuthBatches_OnGridCreated(sender, args) {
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

                function EmptyGrid() {
                    $find('<%= rgSearchPreAuthBatches.ClientID %>').get_masterTableView().set_dataSource(new Array());
                    $find('<%= rgSearchPreAuthBatches.ClientID %>').get_masterTableView().dataBind();
                }

                function rbPrintPreAuthBatch_OnClientClilcking(sender, args) {
                    if ((document.getElementById("<%= hfBatchID.ClientID %>").value == "0") || (document.getElementById("<%= hfBatchID.ClientID %>").value == "")) {
                        alert("Please select a Batch");
                        args.set_cancel(true);
                        return false;
                    }
                }

                function rbPrintPreAuthBatchLabel_OnClientClicking(sender, args) {
                    if ((document.getElementById("<%= hfBatchID.ClientID %>").value == "0") || (document.getElementById("<%= hfBatchID.ClientID %>").value == "")) {
                        alert("Please select a Batch");
                        args.set_cancel(true);
                        return false;
                    }
                    if (($find("<%= rntbPreAuthEmptyLabelCount.ClientID %>").get_value() > 29) || ($find("<%= rntbPreAuthEmptyLabelCount.ClientID %>").get_value() < 0)) {
                        alert("Please enter No of Empty Label value between 0 - 29");
                        args.set_cancel(true);
                        return false;
                    }
                    $find('<%= ralpARMailOut.ClientID %>').show('<%= tblARMailOut.ClientID %>');
                    PageMethods.GetCurrentDateTime(GetPreAuthCurrentDateTimeSuccess, GetPreAuthCurrentDateTimeFailure);
                    args.set_cancel(true);
                }

                function GetPreAuthCurrentDateTimeSuccess(dateTime) {
                    var batchID = document.getElementById("<%= hfBatchID.ClientID %>").value;
                    var reportname = "ARLabel";
                    var destformat = "PDF";
                    var paramlist = "+P_PRE_AUTH_OUT_BCH_ID=" + batchID +
                        "+P_NO_OF_EMPTY_LABELS=" + $find("<%= rntbPreAuthEmptyLabelCount.ClientID %>").get_value() + "+P_REPORT_TYPE=PRE_AUTH";
                    PageMethods.RunVivatureOutboundMailReport(paramlist, reportname, destformat, RunTelerikReportWithButtonOffSuccess, RunTelerikReportWithButtonOffFailure);
                }

                function GetPreAuthCurrentDateTimeFailure(result) {
                    $find('<%= ralpARMailOut.ClientID %>').hide('<%= tblARMailOut.ClientID %>');
                    alert(result.get_message());
                }

                function rgDownloadPreAuthFile_OnGridCreated(sender, args) {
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

                    $find("<%= rwDownloadPreAuthFileList.ClientID %>").set_height(document.getElementById("<%= tblDownloadPreAuthFileList.ClientID %>").clientHeight + 50);
                }

                function rwDownloadPreAuthFileList_OnClientShow(sender, args) {
                    rgDownloadPreAuthFile_OnGridCreated($find("<%= rgDownloadPreAuthFile.ClientID %>"), '');
                }  

                function rbSeparateBatch_OnClientClicking(sender, args) { 
                    if ((document.getElementById("<%= hfBatchID.ClientID %>").value == "0") || (document.getElementById("<%= hfBatchID.ClientID %>").value == "")) {
                           alert("Please select a Batch");
                           args.set_cancel(true);
                           return false;
                    }
                    if ($find("<%= rgPrintARRecord.ClientID %>").get_masterTableView().get_dataItems().length == 1) {
                            alert("Can't separate one AR Transaction");
                             args.set_cancel(true);
                        return false;
                    }  
                }

                function rbCreateSeparateBatch_OnClientClicking(sender, args) {  
                    if ($find("<%= rgPrintARRecord.ClientID %>").get_masterTableView().get_selectedItems().length == 0) {
                        alert("Please select atleast one AR Transaction");
                        args.set_cancel(true);
                        return false;
                    }         
                    if ($find("rgPrintARRecord").get_masterTableView().get_dataItems().length == $find("rgPrintARRecord").get_masterTableView().get_selectedItems().length) {
                        alert("Can't separate All AR Transactions");
                        args.set_cancel(true);
                        return false;
                    }
                }
                
            </script>
        </telerik:RadScriptBlock>
        <div>
            <table id="tblARMailOut" runat="server" width="100%" style="table-layout: fixed">
                <tr>
                    <td>
                        <telerik:RadTabStrip ID="rtsCreateBatch" runat="server" MultiPageID="rmCreateBatch"
                            AutoPostBack="true" ResolvedRenderMode="Classic" SelectedIndex="0">
                            <Tabs>
                                <telerik:RadTab Text="Create AR Batch" Value="Create_Batch" PageViewID="rpvCreateARBatch">
                                </telerik:RadTab>
                                <telerik:RadTab Text="Print AR Batch" Value="Print_Batch" PageViewID="rpvPrintARBatch">
                                </telerik:RadTab>
                                <telerik:RadTab Text="Create Pre Auth Batch" Value="Create_Pre_Auth_Batch" PageViewID="rpvCreatePreAuthBatch">
                                </telerik:RadTab>
                                <telerik:RadTab Text="Print Pre Auth Batch" Value="Print_Pre_Auth_Batch" PageViewID="rpvPrintPreAuthBatch">
                                </telerik:RadTab>
                            </Tabs>
                        </telerik:RadTabStrip>
                        <telerik:RadMultiPage ID="rmCreateBatch" runat="server" Width="100%" SelectedIndex="0">
                            <telerik:RadPageView ID="rpvCreateARBatch" runat="server">
                                <table width="100%" style="table-layout: fixed">
                                    <tr>
                                        <td style="width: 70px;">
                                            <asp:Label ID="lblDescription" runat="server" Text="Description"></asp:Label>
                                        </td>
                                        <td style="width: 265px;">
                                            <telerik:RadTextBox ID="rtbDescription" runat="server" Width="250px">
                                            </telerik:RadTextBox>
                                            <asp:Label ID="lblStarDesc" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                        </td>
                                        <td style="width: 85px;">
                                            <asp:Label ID="lblBatchDate" runat="server" Text="Batch Date"></asp:Label>
                                        </td>
                                        <td style="width: 110px;">
                                            <telerik:RadDatePicker ID="rdpBatchDate" runat="server" DateInput-DateFormat="MM-dd-yyyy"
                                                Width="100px">
                                            </telerik:RadDatePicker>
                                            <asp:Label ID="lblStarBatchDate" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                        </td>
                                        <td style="width: 140px;">
                                            <telerik:RadButton ID="rbGetARRecord" runat="server" Text="Get AR Transactions">
                                            </telerik:RadButton>
                                        </td>
                                        <td>
                                            <telerik:RadButton ID="rbCreateBatch" runat="server" Text="Create Batch" OnClientClicking="rbCreateBatch_OnClientClicking">
                                            </telerik:RadButton>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td colspan="6">
                                            <telerik:RadGrid ID="rgARQueueTxns" runat="server" DataSourceID="sdsARQueue" AutoGenerateColumns="false"
                                                AllowMultiRowSelection="true" AllowPaging="true" PageSize="10" PagerStyle-AlwaysVisible="true"
                                                PagerStyle-PageSizes="10,15,30">
                                                <HeaderStyle Font-Bold="true" HorizontalAlign="Center" />
                                                <ClientSettings>
                                                    <ClientEvents OnGridCreated="TransGrid_OnGridCreated" />
                                                    <Selecting AllowRowSelect="true" />
                                                    <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                                </ClientSettings>
                                                <MasterTableView DataSourceID="sdsARQueue" DataKeyNames="pm_ar_queue_txn_id" PagerStyle-AlwaysVisible="true"
                                                    AllowPaging="true" PageSize="10">
                                                    <Columns>
                                                        <telerik:GridClientSelectColumn>
                                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" Width="35px" />
                                                            <HeaderStyle Width="35px" />
                                                        </telerik:GridClientSelectColumn>
                                                        <telerik:GridBoundColumn HeaderText="AR Ref #" DataField="pm_ar_queue_txn_id">
                                                            <HeaderStyle Width="70px" />
                                                            <ItemStyle Width="70px" VerticalAlign="Top" HorizontalAlign="Right" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn HeaderText="Student Name" DataField="studentname">
                                                            <HeaderStyle Width="150px" />
                                                            <ItemStyle Width="150px" VerticalAlign="Top" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn HeaderText="School Name" DataField="schoolname">
                                                            <HeaderStyle Width="190px" />
                                                            <ItemStyle Width="190px" VerticalAlign="Top" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn HeaderText="Carrier" DataField="pricarriername">
                                                            <HeaderStyle Width="270px" />
                                                            <ItemStyle Width="270px" VerticalAlign="Top" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn HeaderText="Application" DataField="application_name">
                                                            <HeaderStyle Width="80px" />
                                                            <ItemStyle Width="80px" VerticalAlign="Top" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn HeaderText="Category" DataField="Category">
                                                            <HeaderStyle Width="100px" />
                                                            <ItemStyle Width="100px" VerticalAlign="Top" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridTemplateColumn HeaderText="Doc Count">
                                                            <ItemTemplate>
                                                                <asp:LinkButton ID="lnkDocCount" runat="server" CommandName="Attachment" Text='<%# Eval("att_count") %>'
                                                                    ForeColor="Blue"></asp:LinkButton>
                                                            </ItemTemplate>
                                                            <HeaderStyle Width="50px" />
                                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Right" Width="50px" />
                                                        </telerik:GridTemplateColumn>
                                                    </Columns>
                                                </MasterTableView>
                                            </telerik:RadGrid>
                                            <asp:SqlDataSource ID="sdsARQueue" runat="server" ProviderName="System.Data.OracleClient"
                                                SelectCommand="SELECT
	paqt.pm_ar_queue_txn_id
	, pty_pkg.get_pty_name(stu.pty_id)	studentname
	, ( SELECT g.name FROM groups g     WHERE g.grp_id = stu.grp_id )                 schoolname
	, pm_inv_pkg.get_carrier_name(sii.ins_car_id, sii.pm_ins_car_id, stu.grp_id)      pricarriername
	, DECODE(paqt.application_name, 'PM', 'HEALTH','ADS', 'ATHLETIC', paqt.application_name )           application_name
    , pac.description                                                                 Category
	, stu.grp_id
	, paqt.org_usr_id
    , (SELECT count(a.att_id) FROM attachments a where a.pm_ar_queue_txn_id = paqt.pm_ar_queue_txn_id AND a.att_typ_id IN (SELECT att_typ_id FROM attachment_types WHERE att_typ_code IN ('COVERSHEET', 'OUTBOUNDAR', 'OUT_ARHCFA'))) att_count
FROM 
      pm_ar_queue_txns			paqt
      JOIN student_insurance_info	sii	ON	( sii.stu_ins_info_id = paqt.stu_ins_info_id )  
      JOIN students			stu	ON	( stu.stu_id = sii.stu_id )
      JOIN pm_ar_categories pac ON (pac.pm_ar_cat_id = paqt.pm_ar_cat_id)
WHERE
    paqt.outbound_type = 'MAIL'
    AND paqt.outbound_status = 'READY'
    AND paqt.ar_outbound_batch_id IS NULL
ORDER BY
    paqt.pm_ar_queue_txn_id"></asp:SqlDataSource>
                                        </td>
                                    </tr>
                                </table>
                            </telerik:RadPageView>
                            <telerik:RadPageView ID="rpvPrintARBatch" runat="server" Width="100%">
                                <table width="100%" style="table-layout: fixed">
                                    <tr>
                                        <td>
                                            <table>
                                                <tr>
                                                    <td style="width: 25px">
                                                        <asp:ImageButton ID="imgBatch" runat="server" ImageUrl="~/Picture/FindImageTrans.png"
                                                            Width="20px" Height="20px" ToolTip="Search Batch" OnClientClick="return imgBatch_OnClientClick(this,'');" />
                                                    </td>
                                                    <td style="width: 40px;">
                                                        <asp:Label ID="lblBatchNum" runat="server" Text="Batch# "></asp:Label>
                                                    </td>
                                                    <td style="width: 75px;">
                                                        <telerik:RadTextBox ID="rtbBatchNum" runat="server" Width="70px" ReadOnly="true"
                                                            ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                                        </telerik:RadTextBox>
                                                    </td>
                                                    <td style="width: 70px;">
                                                        <asp:Label ID="lblPrintDesc" runat="server" Text="Description"></asp:Label>
                                                    </td>
                                                    <td style="width: 245px;">
                                                        <telerik:RadTextBox ID="rtbPrintDesc" runat="server" Width="240px" ReadOnly="true"
                                                            ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                                        </telerik:RadTextBox>
                                                    </td>
                                                    <td style="width: 65px;">
                                                        <asp:Label ID="lblPrintBatDate" runat="server" Text="Batch Date"></asp:Label>
                                                    </td>
                                                    <td style="width: 85px;">
                                                        <telerik:RadTextBox ID="rtbPrintBatDate" runat="server" Width="80px" ReadOnly="true"
                                                            ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                                        </telerik:RadTextBox>
                                                    </td>
                                                    <td style="width: 40px;">
                                                        <asp:Label ID="lblPrintStatus" runat="server" Text="Status"></asp:Label>
                                                    </td>
                                                    <td style="width: 75px;">
                                                        <telerik:RadTextBox ID="rtbPrintStatus" runat="server" Width="70px" ReadOnly="true"
                                                            ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                                        </telerik:RadTextBox>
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
                                                        <telerik:RadButton ID="rbPrintBatch" runat="server" Text="Print Batch" OnClientClicking="rbPrintBatch_OnClientClicking">
                                                        </telerik:RadButton>
                                                    </td>
                                                    <td>
                                                        <table class="clsBorderTd">
                                                            <tr>
                                                                <td>
                                                                    <telerik:RadButton ID="rbPrintBatchLabel" runat="server" Text="Print Address Label"
                                                                        OnClientClicking="rbPrintBatchLabel_OnClientClicking">
                                                                    </telerik:RadButton>
                                                                    <asp:Label ID="lblAddressEmptyCount" runat="server" Text="No of Empty Label:"></asp:Label>
                                                                    <telerik:RadNumericTextBox ID="rntbEmptyLabelCount" runat="server" Value="0" Width="50px"
                                                                        NumberFormat-DecimalDigits="0">
                                                                    </telerik:RadNumericTextBox>
                                                                </td>
                                                                <td>
                                                                     <telerik:RadButton ID="rbSeparatebatch" runat="server" Text="Separate Batch" OnClientClicking="rbSeparateBatch_OnClientClicking">
                                                                     </telerik:RadButton>
                                                                </td>
                                                                 <td>
                                                                     <telerik:RadButton ID="rbSeparatebatchCancel" runat="server" Text="Cancel">
                                                                     </telerik:RadButton>
                                                                </td>
                                                            </tr>
                                                        </table>
                                                    </td>
                                                </tr>
                                            </table>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td>
                                            <telerik:RadGrid ID="rgPrintARRecord" runat="server" DataSourceID="sdsPrintARRecord"
                                                AutoGenerateColumns="false" AllowMultiRowSelection="true" Width="100%">
                                                <ClientSettings>
                                                    <ClientEvents OnGridCreated="TransGrid_OnGridCreated" />
                                                    <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                                      <Selecting AllowRowSelect="true" />
                                                </ClientSettings>
                                                <HeaderStyle Font-Bold="true" HorizontalAlign="Center" />
                                                <MasterTableView DataSourceID="sdsPrintARRecord" DataKeyNames="pm_ar_queue_txn_id">
                                                    <Columns>
                                                        <telerik:GridClientSelectColumn  UniqueName="ChkSelectColumn">
                                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" Width="35px" />
                                                            <HeaderStyle Width="35px" />
                                                        </telerik:GridClientSelectColumn>
                                                        <telerik:GridBoundColumn HeaderText="AR Ref #" DataField="pm_ar_queue_txn_id">
                                                            <HeaderStyle Width="70px" />
                                                            <ItemStyle Width="70px" VerticalAlign="Top" HorizontalAlign="Right" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn HeaderText="Student Name" DataField="studentname">
                                                            <HeaderStyle Width="150px" />
                                                            <ItemStyle Width="150px" VerticalAlign="Top" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn HeaderText="School Name" DataField="schoolname">
                                                            <HeaderStyle Width="220px" />
                                                            <ItemStyle Width="220px" VerticalAlign="Top" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn HeaderText="Carrier" DataField="pricarriername">
                                                            <HeaderStyle Width="280px" />
                                                            <ItemStyle Width="280px" VerticalAlign="Top" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn HeaderText="Application" DataField="application_name">
                                                            <HeaderStyle Width="80px" />
                                                            <ItemStyle Width="80px" VerticalAlign="Top" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn HeaderText="Category" DataField="Category">
                                                            <HeaderStyle Width="100px" />
                                                            <ItemStyle Width="100px" VerticalAlign="Top" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridTemplateColumn HeaderText="Doc Count" UniqueName="DocCount">
                                                            <ItemTemplate>
                                                                <asp:LinkButton ID="lnkDocCount" CommandName="Attachment" runat="server" Text='<%# Eval("att_count") %>'
                                                                    ForeColor="Blue"></asp:LinkButton>
                                                            </ItemTemplate>
                                                            <HeaderStyle Width="50px" />
                                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Right" Width="50px" />
                                                        </telerik:GridTemplateColumn>
                                                    </Columns>
                                                </MasterTableView>
                                            </telerik:RadGrid>
                                            <asp:SqlDataSource ID="sdsPrintARRecord" runat="server" ProviderName="System.Data.OracleClient"
                                                SelectCommand="SELECT
	paqt.pm_ar_queue_txn_id
	, pty_pkg.get_pty_name(stu.pty_id)	studentname
	, ( SELECT g.name FROM groups g     WHERE g.grp_id = stu.grp_id )                 schoolname
	, pm_inv_pkg.get_carrier_name(sii.ins_car_id, sii.pm_ins_car_id, stu.grp_id)      pricarriername
	, DECODE(paqt.application_name, 'PM', 'HEALTH','ADS', 'ATHLETIC', paqt.application_name )           application_name
    , pac.description                                                                 Category
	, stu.grp_id
	, paqt.org_usr_id
    , (SELECT count(a.att_id) FROM attachments a where a.pm_ar_queue_txn_id = paqt.pm_ar_queue_txn_id AND a.att_typ_id IN (SELECT att_typ_id FROM attachment_types WHERE att_typ_code IN ('COVERSHEET', 'OUTBOUNDAR', 'OUT_ARHCFA'))) att_count
FROM 
      pm_ar_queue_txns			paqt
      JOIN student_insurance_info	sii	ON	( sii.stu_ins_info_id = paqt.stu_ins_info_id )  
      JOIN students			stu	ON	( stu.stu_id = sii.stu_id )
      JOIN pm_ar_categories pac ON (pac.pm_ar_cat_id = paqt.pm_ar_cat_id)
WHERE
    paqt.ar_outbound_batch_id = :P_AR_OUT_BATCH_ID
ORDER BY
    att_count desc
    , paqt.pm_ar_queue_txn_id">

                                                <SelectParameters>
                                                    <asp:ControlParameter ControlID="hfBatchID" PropertyName="Value" Name="P_AR_OUT_BATCH_ID"
                                                        DefaultValue="0" />
                                                </SelectParameters>
                                            </asp:SqlDataSource>
                                        </td>
                                    </tr>
                                    <tr>
                                          <td align="center">
                                            <telerik:RadButton ID="rbCreateSeparateBatch" runat="server" Text="Create Separate Batch" OnClientClicking="rbCreateSeparateBatch_OnClientClicking">
                                            </telerik:RadButton>
                                        </td>
                                    </tr>
                                </table>
                            </telerik:RadPageView>
                            <telerik:RadPageView ID="rpvCreatePreAuthBatch" runat="server">
                                <table width="100%" style="table-layout: fixed">
                                    <tr>
                                        <td style="width: 70px;">
                                            <asp:Label ID="lblCreatePreAuthDesc" runat="server" Text="Description"></asp:Label>
                                        </td>
                                        <td style="width: 265px;">
                                            <telerik:RadTextBox ID="rtbCreatePreAuthDesc" runat="server" Width="250px" MaxLength="40">
                                            </telerik:RadTextBox>
                                            <asp:Label ID="lblCreatePreAuthValidation" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                        </td>
                                        <td style="width: 85px;">
                                            <asp:Label ID="lblCreatePreAuthDate" runat="server" Text="Batch Date"></asp:Label>
                                        </td>
                                        <td style="width: 110px;">
                                            <telerik:RadDatePicker ID="rdpCreatePreAuthDatepicker" runat="server" DateInput-DateFormat="MM-dd-yyyy"
                                                Width="100px">
                                            </telerik:RadDatePicker>
                                            <asp:Label ID="lblMandatory" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                        </td>
                                        <td style="width: 170px;">
                                            <telerik:RadButton ID="rbGetPreAuthTrns" runat="server" Text="Get Pre Auth Transactions">
                                            </telerik:RadButton>
                                        </td>
                                        <td>
                                            <telerik:RadButton ID="rbCreatePreAuth" runat="server" Text="Create Pre Auth Batch" OnClientClicking="rbCreatePreAuth_OnClientClicking">
                                            </telerik:RadButton>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td colspan="6">
                                            <telerik:RadGrid ID="rgCreatePreAuthBatch" DataSourceID="sdsCreatePreAuthBatch" runat="server" AutoGenerateColumns="false" GridLines="None"
                                                AllowMultiRowSelection="true" AllowPaging="true" PageSize="15" PagerStyle-AlwaysVisible="true"
                                                PagerStyle-PageSizeControlType="None">
                                                <HeaderStyle Font-Bold="true" HorizontalAlign="Center" />
                                                <ClientSettings>
                                                    <ClientEvents OnCommand="function(){}" OnGridCreated="TransGrid_OnGridCreated" />
                                                    <Selecting AllowRowSelect="true" />
                                                    <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                                </ClientSettings>
                                                <MasterTableView DataSourceID="sdsCreatePreAuthBatch" DataKeyNames="ads_pre_aut_que_txn_id, ads_pre_auth_call_resp_id" PagerStyle-AlwaysVisible="true" AutoGenerateColumns="false" ShowHeadersWhenNoRecords="true"
                                                    AllowPaging="true" PageSize="15" PagerStyle-PageSizeControlType="None">
                                                    <Columns>
                                                        <telerik:GridClientSelectColumn>
                                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" Width="30px" />
                                                            <HeaderStyle Width="30px" />
                                                        </telerik:GridClientSelectColumn>
                                                        <telerik:GridBoundColumn HeaderText="Pre Auth Txn#" DataField="txn_id">
                                                            <HeaderStyle Width="65px" />
                                                            <ItemStyle Width="65px" VerticalAlign="Top" HorizontalAlign="Right" Wrap="true" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn HeaderText="Injury ID" DataField="injuryid">
                                                            <HeaderStyle Width="44px" />
                                                            <ItemStyle Width="44px" VerticalAlign="Top" HorizontalAlign="Right" Wrap="true" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn HeaderText="Student Name" DataField="studentname">
                                                            <HeaderStyle Width="120px" />
                                                            <ItemStyle Width="120px" VerticalAlign="Top" Wrap="true" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn HeaderText="School Name" DataField="schoolname">
                                                            <HeaderStyle Width="210px" />
                                                            <ItemStyle Width="210px" VerticalAlign="Top" Wrap="true" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn HeaderText="Carrier" DataField="carriername">
                                                            <HeaderStyle Width="150px" />
                                                            <ItemStyle Width="150px" VerticalAlign="Top" Wrap="true" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn HeaderText="Policy Number" DataField="policynum">
                                                            <HeaderStyle Width="70px" />
                                                            <ItemStyle Width="70px" VerticalAlign="Top" HorizontalAlign="left" Wrap="true" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn HeaderText="Record Status" DataField="recordstatus">
                                                            <HeaderStyle Width="65px" />
                                                            <ItemStyle Width="65px" VerticalAlign="Top" Wrap="true" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="outboundtype" HeaderText="Outbound Type" AutoPostBackOnFilter="true">
                                                            <ItemStyle Width="75px" VerticalAlign="Top" HorizontalAlign="left" Wrap="true" />
                                                            <HeaderStyle Width="75px" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="outboundstatus" HeaderText="Outbound Status"
                                                            AutoPostBackOnFilter="true">
                                                            <ItemStyle Width="80px" VerticalAlign="Top" HorizontalAlign="left" Wrap="true" />
                                                            <HeaderStyle Width="80px" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="followupdate" HeaderText="Followup Date" DataType="System.DateTime"
                                                            AutoPostBackOnFilter="true" DataFormatString="{0:MM-dd-yyyy}">
                                                            <ItemStyle Width="70px" VerticalAlign="Top" HorizontalAlign="center" />
                                                            <HeaderStyle Width="70px" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridTemplateColumn HeaderText="Doc Count" UniqueName="DocCount">
                                                            <ItemTemplate>
                                                                <asp:LinkButton ID="lnkDocumentCount" runat="server" CommandName="Attachment" Text='<%# Eval("att_count") %>'
                                                                    ForeColor="Blue"></asp:LinkButton>
                                                            </ItemTemplate>
                                                            <HeaderStyle Width="50px" />
                                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Right" Width="50px" />
                                                        </telerik:GridTemplateColumn>
                                                    </Columns>
                                                </MasterTableView>
                                            </telerik:RadGrid>
                                            <asp:SqlDataSource ID="sdsCreatePreAuthBatch" runat="server" ProviderName="System.Data.OracleClient"
                                                SelectCommand="SELECT
                                                                apaqt.ads_pre_aut_que_txn_id                                                   txn_id
                                                                , (select max(ads_pre_auth_call_resp_id) from ads_pre_auth_call_response apcr where apcr.ads_pre_aut_que_txn_id = apaqt.ads_pre_aut_que_txn_id )    ads_pre_auth_call_resp_id
                                        	                    , apaqt.inj_inc_id												               injuryid		
   	                                                            , sii.policy_number											                   policynum
  	                                                            , DECODE(apaqt.renew_flag,'Y','RENEW', 'NEW')							       recordstatus
   	                                                            , pty_pkg.get_pty_name(stu.pty_id)                                             studentname
 	                                                            , apaqt.carrier_name											               carriername
                                                                , apaqt.ads_pre_aut_que_txn_id                                                 ads_pre_aut_que_txn_id
   	                                                            , (SELECT g.name FROM groups g WHERE g.grp_id = stu.grp_id)                    schoolname
                                                                , apaqt.outbound_type                                                          outboundtype
					                                            , apaqt.outbound_status                                                        outboundstatus
					                                            , apaqt.pre_auth_followup_date                                                 followupdate
	                                                            , ( SELECT 
                                                                        COUNT(a.att_id) 
                                                                    FROM 
                                                                        attachments a 
                                                                    WHERE 
                                                                        a.ads_pre_auth_call_resp_id = (select max(ads_pre_auth_call_resp_id) from ads_pre_auth_call_response apcr where apcr.ads_pre_aut_que_txn_id = apaqt.ads_pre_aut_que_txn_id ) 
                                                                        AND a.att_typ_id IN (SELECT at.att_typ_id FROM attachment_types at WHERE at.att_typ_code IN ('MED_REC', 'OB_PREAUTH'))
                                                                  ) att_count
                                                           FROM
           	                                                    ads_pre_auth_queue_txns             apaqt
          	                                                    JOIN student_insurance_info         sii   ON ( sii.stu_ins_info_id = apaqt.stu_ins_info_id )
                                                                JOIN students			            stu   ON ( stu.stu_id = sii.stu_id )
                                                          WHERE
            	                                                apaqt.outbound_type = 'MAIL'
                                                                AND apaqt.pre_auth_out_bch_id IS NULL
                                                                AND apaqt.ads_pre_auth_id IS NULL
                                                                AND apaqt.outbound_status = 'READY'
                                                                AND (SELECT rt.res_typ_code FROM response_types rt WHERE rt.res_typ_id = apaqt.curr_res_typ_id) = 'MED_REC'
                                                          ORDER BY
	                                                            apaqt.inj_inc_id"></asp:SqlDataSource>
                                        </td>
                                    </tr>
                                </table>
                            </telerik:RadPageView>
                            <telerik:RadPageView ID="rpvPrintPreAuthBatch" runat="server" Width="100%">
                                <table width="100%" style="table-layout: fixed">
                                    <tr>
                                        <td>
                                            <table>
                                                <tr>
                                                    <td style="width: 25px">
                                                        <asp:ImageButton ID="imgPreAuthBatch" runat="server" ImageUrl="~/Picture/FindImageTrans.png"
                                                            Width="20px" Height="20px" ToolTip="Search Batch" OnClientClick="return imgPreAuthBatch_OnClientClick(this,'');" />
                                                    </td>
                                                    <td style="width: 40px;">
                                                        <asp:Label ID="PreAuthBatchNum" runat="server" Text="Batch#"></asp:Label>
                                                    </td>
                                                    <td style="width: 75px;">
                                                        <telerik:RadTextBox ID="rtbPreAuthBatchNum" runat="server" Width="70px" ReadOnly="true"
                                                            ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                                        </telerik:RadTextBox>
                                                    </td>
                                                    <td style="width: 87px; padding-left: 10px">
                                                        <asp:Label ID="lblPreAuthPrintDesc" runat="server" Text="Description"></asp:Label>
                                                    </td>
                                                    <td style="width: 245px; padding-right: 10px">
                                                        <telerik:RadTextBox ID="rtbPreAuthPrintDesc" runat="server" Width="240px" ReadOnly="true"
                                                            ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                                        </telerik:RadTextBox>
                                                    </td>
                                                    <td>
                                                        <asp:Label ID="lblPreAuthPrintBatDate" runat="server" Width="66px" Text="Batch Date"></asp:Label>
                                                    </td>
                                                    <td style="width: 85px;">
                                                        <telerik:RadTextBox ID="rtbPreAuthPrintBatDate" runat="server" Width="80px" ReadOnly="true"
                                                            ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                                        </telerik:RadTextBox>
                                                    </td>
                                                    <td style="width: 40px; padding-left: 5px">
                                                        <asp:Label ID="lblPreAuthPrintStatus" runat="server" Text="Status"></asp:Label>
                                                    </td>
                                                    <td style="width: 75px; padding-left: 5px">
                                                        <telerik:RadTextBox ID="rtbPreAuthPrintStatus" runat="server" Width="70px" ReadOnly="true"
                                                            ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                                        </telerik:RadTextBox>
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
                                                        <telerik:RadButton ID="rbPrintPreAuthBatch" runat="server" Text="Print PreAuth Batch" OnClientClicking="rbPrintPreAuthBatch_OnClientClilcking">
                                                        </telerik:RadButton>
                                                    </td>
                                                    <td>
                                                        <table class="clsBorderTd">
                                                            <tr>
                                                                <td>
                                                                    <telerik:RadButton ID="rbPritnPreAuthBatchLabel" runat="server" Text="Print Address Label" OnClientClicking="rbPrintPreAuthBatchLabel_OnClientClicking">
                                                                    </telerik:RadButton>
                                                                </td>
                                                                <td>
                                                                    <asp:Label ID="lblPreAuthAddressEmptyCount" runat="server" Width="108px" Text="No of Empty Label:"></asp:Label>

                                                                </td>
                                                                <td>
                                                                    <telerik:RadNumericTextBox ID="rntbPreAuthEmptyLabelCount" runat="server" Value="0" Width="50px"
                                                                        NumberFormat-DecimalDigits="0">
                                                                    </telerik:RadNumericTextBox>
                                                                </td>
                                                            </tr>
                                                        </table>
                                                    </td>
                                                </tr>
                                            </table>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td>
                                            <telerik:RadGrid ID="rgPrintPreAuthRecord" runat="server" AutoGenerateColumns="false" Width="100%" DataSourceID="sdsPrintPreAuthRecord">
                                                <ClientSettings>
                                                    <ClientEvents OnCommand="function(){}" OnGridCreated="TransGrid_OnGridCreated" />
                                                    <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                                </ClientSettings>
                                                <HeaderStyle Font-Bold="true" HorizontalAlign="Center" />
                                                <MasterTableView DataSourceID="sdsPrintPreAuthRecord" DataKeyNames="ads_pre_aut_que_txn_id, ads_pre_auth_call_resp_id" Width="100%">
                                                    <Columns>
                                                        <telerik:GridBoundColumn HeaderText="Pre Auth Txn#" DataField="txn_id">
                                                            <HeaderStyle Width="60px" />
                                                            <ItemStyle Width="60px" VerticalAlign="Top" HorizontalAlign="Right" Wrap="true" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn HeaderText="Injury ID" DataField="injuryid">
                                                            <HeaderStyle Width="44px" />
                                                            <ItemStyle Width="44px" VerticalAlign="Top" HorizontalAlign="Right" Wrap="true" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn HeaderText="Student Name" DataField="studentname">
                                                            <HeaderStyle Width="120px" />
                                                            <ItemStyle Width="120px" VerticalAlign="Top" Wrap="true" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn HeaderText="School Name" DataField="schoolname">
                                                            <HeaderStyle Width="210px" />
                                                            <ItemStyle Width="210px" VerticalAlign="Top" Wrap="true" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn HeaderText="Carrier" DataField="carriername">
                                                            <HeaderStyle Width="150px" />
                                                            <ItemStyle Width="150px" VerticalAlign="Top" Wrap="true" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn HeaderText="Policy Num" DataField="policynum">
                                                            <HeaderStyle Width="70px" />
                                                            <ItemStyle Width="70px" VerticalAlign="Top" HorizontalAlign="left" Wrap="true" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn HeaderText="Record Status" DataField="recordstatus">
                                                            <HeaderStyle Width="65px" />
                                                            <ItemStyle Width="65px" VerticalAlign="Top" HorizontalAlign="left" Wrap="true" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="outboundtype" HeaderText="Outbound Type" AutoPostBackOnFilter="true">
                                                            <ItemStyle Width="75px" VerticalAlign="Top" HorizontalAlign="left" Wrap="true" />
                                                            <HeaderStyle Width="75px" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="outboundstatus" HeaderText="Outbound Status"
                                                            AutoPostBackOnFilter="true">
                                                            <ItemStyle Width="85px" VerticalAlign="Top" HorizontalAlign="left" Wrap="true" />
                                                            <HeaderStyle Width="85px" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="followupdate" HeaderText="Followup Date" DataType="System.DateTime"
                                                            AutoPostBackOnFilter="true" DataFormatString="{0:MM-dd-yyyy}">
                                                            <ItemStyle Width="70px" VerticalAlign="Top" HorizontalAlign="center" />
                                                            <HeaderStyle Width="70px" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridTemplateColumn HeaderText="Doc Count" UniqueName="DocCount">
                                                            <ItemTemplate>
                                                                <asp:LinkButton ID="lnkDocumentCount" CommandName="Attachment" runat="server" Text='<%# Eval("att_count") %>'
                                                                    ForeColor="Blue"></asp:LinkButton>
                                                            </ItemTemplate>
                                                            <HeaderStyle Width="45px" />
                                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Right" Width="45px" />
                                                        </telerik:GridTemplateColumn>
                                                    </Columns>
                                                </MasterTableView>
                                            </telerik:RadGrid>
                                            <asp:SqlDataSource ID="sdsPrintPreAuthRecord" runat="server" ProviderName="System.Data.OracleClient"
                                                SelectCommand="SELECT
                                                                    apaqt.ads_pre_aut_que_txn_id                                        txn_id
                                                                    , (select max(ads_pre_auth_call_resp_id) from ads_pre_auth_call_response apcr where apcr.ads_pre_aut_que_txn_id = apaqt.ads_pre_aut_que_txn_id )    ads_pre_auth_call_resp_id
                                	                                , apaqt.inj_inc_id	                                                injuryid		
   	                                                                , sii.policy_number					                                policynum
  	                                                                , DECODE(apaqt.renew_flag,'Y','RENEW','NEW')		                recordstatus
   	                                                                , pty_pkg.get_pty_name(stu.pty_id)                                  studentname
 	                                                                , apaqt.carrier_name				                                carriername
                                                                    , apaqt.ads_pre_aut_que_txn_id                                      ads_pre_aut_que_txn_id
                                                	                , ( SELECT g.name FROM groups g  WHERE g.grp_id = stu.grp_id )      schoolname
                                                                    , apaqt.outbound_type                                               outboundtype
					                                                , apaqt.outbound_status                                             outboundstatus
					                                                , apaqt.pre_auth_followup_date                                      followupdate
	                                                                , ( SELECT 
                                                                        COUNT(a.att_id) 
                                                                    FROM 
                                                                        attachments a 
                                                                    WHERE 
                                                                        a.ads_pre_auth_call_resp_id = (select max(ads_pre_auth_call_resp_id) from ads_pre_auth_call_response apcr where apcr.ads_pre_aut_que_txn_id = apaqt.ads_pre_aut_que_txn_id ) 
                                                                        AND a.att_typ_id IN (SELECT at.att_typ_id FROM attachment_types at WHERE at.att_typ_code IN ('MED_REC', 'OB_PREAUTH'))
                                                                  ) att_count
                                                               FROM
                                                                	 ads_pre_auth_queue_txns            apaqt
                                                                     JOIN student_insurance_info        sii     ON ( sii.stu_ins_info_id = apaqt.stu_ins_info_id )   
          	                                                         JOIN students			            stu	    ON ( stu.stu_id = sii.stu_id )	
                                                               WHERE
                                                                     apaqt.pre_auth_out_bch_id = :P_PRE_AUTH_OUT_BCH_ID
                                                               ORDER BY
	                                                                    apaqt.inj_inc_id ">
                                                <SelectParameters>
                                                    <asp:ControlParameter ControlID="hfBatchID" PropertyName="Value" Name="P_PRE_AUTH_OUT_BCH_ID"
                                                        DefaultValue="0" />
                                                </SelectParameters>
                                            </asp:SqlDataSource>
                                        </td>
                                    </tr>
                                </table>
                            </telerik:RadPageView>
                        </telerik:RadMultiPage>
                    </td>
                </tr>
                <tr>
                    <td>
                        <UC:ucClientAttachments ID="ucClientAttachments" runat="server" />
                        <asp:HiddenField ID="hfBatchID" runat="server" Value="0" />
                    </td>
                </tr>
                <tr>
                    <td>
                        <telerik:RadWindow ID="rwDownloadFileList" runat="server" Modal="true" VisibleStatusbar="false"
                            Behaviors="Move,Close" Title="Download Files for Batch" Width="450px" Height="250px"
                            OnClientShow="rwDownloadFileList_OnClientShow">
                            <ContentTemplate>
                                <table id="tblDownloadFileList" runat="server">
                                    <tr>
                                        <td>
                                            <telerik:RadGrid ID="rgDownloadFile" runat="server" AutoGenerateColumns="false">
                                                <HeaderStyle Font-Bold="true" HorizontalAlign="Center" />
                                                <ClientSettings>
                                                    <ClientEvents />
                                                    <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                                </ClientSettings>
                                                <MasterTableView DataKeyNames="FileName">
                                                    <Columns>
                                                        <telerik:GridBoundColumn HeaderText="Doc Ref#" DataField="Ref#">
                                                            <ItemStyle HorizontalAlign="Right" Width="100px" />
                                                            <HeaderStyle Width="100px" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridTemplateColumn HeaderText="File Name">
                                                            <ItemTemplate>
                                                                <asp:LinkButton ID="lnkFileName" runat="server" ForeColor="Blue" Text='<%# Eval("FileName") %>'
                                                                    CommandName="ViewAttach"></asp:LinkButton>
                                                            </ItemTemplate>
                                                            <ItemStyle Width="300px" />
                                                            <HeaderStyle Width="300px" />
                                                        </telerik:GridTemplateColumn>
                                                    </Columns>
                                                </MasterTableView>
                                            </telerik:RadGrid>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td>
                                            <telerik:RadGrid ID="rgHcfaForms" runat="server" AutoGenerateColumns="false">
                                                <HeaderStyle Font-Bold="true" HorizontalAlign="Center" />
                                                <ClientSettings>
                                                    <ClientEvents />
                                                    <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                                </ClientSettings>
                                                <MasterTableView DataKeyNames="FileName">
                                                    <Columns>
                                                        <telerik:GridBoundColumn HeaderText="Doc Ref#" DataField="Ref#">
                                                            <ItemStyle HorizontalAlign="Right" Width="100px" />
                                                            <HeaderStyle Width="100px" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridTemplateColumn HeaderText="HCFA Form">
                                                            <ItemTemplate>
                                                                <asp:LinkButton ID="lnkFileName" runat="server" ForeColor="Blue" Text='<%# Eval("FileName") %>'
                                                                    CommandName="ViewAttach"></asp:LinkButton>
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
                        <telerik:RadWindow ID="rwDownloadPreAuthFileList" runat="server" Modal="true" VisibleStatusbar="false"
                            Behaviors="Move,Close" Title="Download Files for Batch" Width="450px" Height="250px"
                            OnClientShow="rwDownloadPreAuthFileList_OnClientShow">
                            <ContentTemplate>
                                <table id="tblDownloadPreAuthFileList" runat="server">
                                    <tr>
                                        <td>
                                            <telerik:RadGrid ID="rgDownloadPreAuthFile" runat="server" AutoGenerateColumns="false">
                                                <HeaderStyle Font-Bold="true" HorizontalAlign="Center" />
                                                <ClientSettings>
                                                    <ClientEvents />
                                                    <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                                </ClientSettings>
                                                <MasterTableView DataKeyNames="FileName">
                                                    <Columns>
                                                        <telerik:GridBoundColumn HeaderText="Doc Ref#" DataField="Ref#">
                                                            <ItemStyle HorizontalAlign="Right" Width="100px" />
                                                            <HeaderStyle Width="100px" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridTemplateColumn HeaderText="File Name">
                                                            <ItemTemplate>
                                                                <asp:LinkButton ID="lnkPreAuthFileName" runat="server" ForeColor="Blue" Text='<%# Eval("FileName") %>'
                                                                    CommandName="PreAuthViewAttach"></asp:LinkButton>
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
            </table>
            <telerik:RadWindow ID="rwSearchBatch" runat="server" Behaviors="Close,Move" Modal="true"
                KeepInScreenBounds="true" Title="AR Outbound Batches" VisibleStatusbar="false"
                Opacity="100" Width="530px">
                <ContentTemplate>
                    <table id="tblSearchBatches" runat="server" width="100%">
                        <tr>
                            <td>
                                <asp:Label ID="lblSearchBatchID" runat="server" Text="Batch"></asp:Label>
                            </td>
                            <td>
                                <telerik:RadTextBox ID="rtbSearchBatchID" runat="server" Width="120px">
                                </telerik:RadTextBox>
                            </td>
                            <td>
                                <asp:Label ID="lblSearchBatchDate" runat="server" Text="Batch Date"></asp:Label>
                            </td>
                            <td>
                                <telerik:RadDatePicker ID="rdpSearchBatchDate" runat="server" Width="100px" DateInput-DateFormat="MM-dd-yyyy">
                                </telerik:RadDatePicker>
                            </td>
                        </tr>
                        <tr>
                            <td>
                                <asp:Label ID="lblSearchBatchName" runat="server" Text="Description"></asp:Label>
                            </td>
                            <td>
                                <telerik:RadTextBox ID="rtbSearchBatchName" runat="server" Width="200px">
                                </telerik:RadTextBox>
                            </td>
                            <td>
                                <asp:Label ID="lblBatchStatus" runat="server" Text="Status"></asp:Label>
                            </td>
                            <td>
                                <telerik:RadComboBox ID="rcbSearchStatus" runat="server" Width="100px">
                                    <Items>
                                        <telerik:RadComboBoxItem Text="All" Value="All" />
                                        <telerik:RadComboBoxItem Text="NEW" Value="NEW" Selected="true" />
                                        <telerik:RadComboBoxItem Text="PRINTED" Value="PRINTED" />
                                    </Items>
                                </telerik:RadComboBox>
                            </td>
                        </tr>
                        <tr>
                            <td>
                                <asp:Label ID="lblARRefNum" runat="server" Text="AR Ref #"></asp:Label>
                            </td>
                            <td>
                                <telerik:RadTextBox ID="rtbARRefNum" runat="server" Width="120px">
                                </telerik:RadTextBox>
                            </td>
                        </tr>
                        <tr>
                            <td colspan="4" align="center">
                                <telerik:RadButton ID="rbFind" runat="server" Text="Find" OnClientClicked="rbFind_OnClientClicked"
                                    AutoPostBack="false">
                                </telerik:RadButton>
                            </td>
                        </tr>
                        <tr>
                            <td colspan="4">
                                <telerik:RadGrid ID="rgSearchBatches" runat="server" AutoGenerateColumns="false"
                                    PageSize="100" Width="100%" AllowSorting="true">
                                    <ClientSettings EnablePostBackOnRowClick="true">
                                        <Selecting AllowRowSelect="true" />
                                        <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                        <ClientEvents OnCommand="rgSearchBatches_OnCommand" OnRowSelected="rgSearchBatches_OnRowSelected" />
                                    </ClientSettings>
                                    <MasterTableView AllowMultiColumnSorting="true" Width="100%">
                                        <Columns>
                                            <telerik:GridClientSelectColumn>
                                                <HeaderStyle Width="30px" HorizontalAlign="Center" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="30px" />
                                            </telerik:GridClientSelectColumn>
                                            <telerik:GridBoundColumn DataField="BatID" HeaderText="Batch" UniqueName="BatID"
                                                SortExpression="BatID">
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="100px" />
                                                <ItemStyle VerticalAlign="Top" HorizontalAlign="Right" Width="100px" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="BatName" HeaderText="Batch Name" UniqueName="BatName"
                                                SortExpression="batch_name">
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="250px" />
                                                <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" Width="250px" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="BatchDate" HeaderText="Date" UniqueName="BatchDate"
                                                SortExpression="batch_date">
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="100px" />
                                                <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" Width="100px" />
                                            </telerik:GridBoundColumn>
                                        </Columns>
                                    </MasterTableView>
                                </telerik:RadGrid>
                            </td>
                        </tr>
                    </table>
                </ContentTemplate>
            </telerik:RadWindow>
            <telerik:RadWindow ID="rwSearchPreAuthBatch" runat="server" Behaviors="Close,Move" Modal="true" KeepInScreenBounds="true" Title="Pre Auth Outbound Batches" VisibleStatusbar="false"
                Opacity="100" Width="530px">
                <ContentTemplate>
                    <table id="tblSearchPreAuthBatch" runat="server" width="100%">
                        <tr>
                            <td>
                                <asp:Label ID="lblSearchPreAuthBatchID" runat="server" Text="Batch"></asp:Label>
                            </td>
                            <td>
                                <telerik:RadTextBox ID="rtbSearchPreAuthBatchID" runat="server" Width="120px">
                                </telerik:RadTextBox>
                            </td>
                            <td>
                                <asp:Label ID="lblSearchPreAuthBatchDate" Width="63px" runat="server" Text="Batch Date"></asp:Label>
                            </td>
                            <td>
                                <telerik:RadDatePicker ID="rdpSearchPreAuthBatchDate" runat="server" Width="100px" DateInput-DateFormat="MM-dd-yyyy">
                                </telerik:RadDatePicker>
                            </td>
                        </tr>
                        <tr>
                            <td>
                                <asp:Label ID="lblSearchPreAuthBatchName" runat="server" Text="Description"></asp:Label>
                            </td>
                            <td>
                                <telerik:RadTextBox ID="rtbSearchPreAuthBatchName" runat="server" Width="200px" MaxLength="40">
                                </telerik:RadTextBox>
                            </td>
                            <td>
                                <asp:Label ID="lblPreAuthBatchStatus" runat="server" Text="Status"></asp:Label>
                            </td>
                            <td>
                                <telerik:RadComboBox ID="rcbSearchPreAuthStatus" runat="server" Width="100px">
                                    <Items>
                                        <telerik:RadComboBoxItem Text="All" Value="All" />
                                        <telerik:RadComboBoxItem Text="NEW" Value="NEW" Selected="true" />
                                        <telerik:RadComboBoxItem Text="PRINTED" Value="PRINTED" />
                                    </Items>
                                </telerik:RadComboBox>
                            </td>
                        </tr>
                        <tr>
                            <td>
                                <asp:Label ID="lblPreAuthTxnNum" runat="server" Text="Pre Auth Txn#"></asp:Label>
                            </td>
                            <td>
                                <telerik:RadTextBox ID="rtbPreAuthTxnNum" runat="server" Width="120px">
                                </telerik:RadTextBox>
                            </td>
                        </tr> 
                        <tr>
                            <td colspan="4" align="center">
                                <telerik:RadButton ID="rbPreAuthFind" runat="server" Text="Find" OnClientClicked="rbPreAuthFind_OnClientClicked"
                                    AutoPostBack="false">
                                </telerik:RadButton>
                            </td>
                        </tr>
                        <tr>
                            <td colspan="4">
                                <telerik:RadGrid ID="rgSearchPreAuthBatches" runat="server" AutoGenerateColumns="false"
                                    PageSize="100" Width="100%" AllowSorting="true">
                                    <ClientSettings EnablePostBackOnRowClick="true">
                                        <Selecting AllowRowSelect="true" />
                                        <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                        <ClientEvents OnCommand="rgSearchPreAuthBatches_OnCommand" OnRowSelected="rgSearchPreAuthBatches_OnRowSelected" OnGridCreated="rgSearchPreAuthBatches_OnGridCreated" />
                                    </ClientSettings>
                                    <MasterTableView AllowMultiColumnSorting="true" Width="100%">
                                        <Columns>
                                            <telerik:GridClientSelectColumn>
                                                <HeaderStyle Width="30px" HorizontalAlign="Center" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="30px" />
                                            </telerik:GridClientSelectColumn>
                                            <telerik:GridBoundColumn DataField="PreAuthBatID" HeaderText="Batch" UniqueName="PreAuthBatID"
                                                SortExpression="PreAuthBatID">
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="100px" />
                                                <ItemStyle VerticalAlign="Top" HorizontalAlign="Right" Width="100px" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="PreAuthBatName" HeaderText="Batch Name" UniqueName="PreAuthBatName"
                                                SortExpression="PreAuthBatchName">
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="250px" />
                                                <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" Width="250px" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="PreAuthBatchDate" HeaderText="Date" UniqueName="PreAuthBatchDate"
                                                SortExpression="PreAuthBatchDate">
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="100px" />
                                                <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" Width="100px" />
                                            </telerik:GridBoundColumn>
                                        </Columns>
                                    </MasterTableView>
                                </telerik:RadGrid>
                            </td>
                        </tr>
                    </table>
                </ContentTemplate>
            </telerik:RadWindow>
            <asp:Button ID="btnViewAttach" runat="server" Style="display: none;" />
            <asp:HiddenField ID="hfParam" runat="server" Value="" />
            <telerik:RadButton ID="rbFile" runat="server" Style="display: none;">
            </telerik:RadButton>
        </div>
    </form>
</body>
</html>
