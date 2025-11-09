<%@ Page Language="VB" AutoEventWireup="false" CodeFile="CommissionReceipts.aspx.vb"
    Inherits="Commission_CommissionReceipts" %>

<%@ Register Src="~/Tools/ucCommGroupForGrid.ascx" TagName="ucCommGroupForGrid" TagPrefix="UC" %>
<%@ Register Src="~/Tools/ucHotKeys.ascx" TagName="ucHotKeys" TagPrefix="uc" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<%@ Register Src="~/Tools/ucClientAttachments.ascx" TagName="ucClientAttachments"
    TagPrefix="UC" %>
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
    <style type="text/css">
        #rgCommRecQuery .rgAdvPart {
            display: none;
        }

        #rgReceivableQuery .rgAdvPart {
            display: none;
        }

        #rgRecTrans .rgAdvPart {
            display: none;
        }
    </style>
</head>
<body>
    <form id="frmCommReceipt" runat="server">
        <telerik:RadScriptManager ID="RsmCommReceipt" runat="server" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js"></asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js"></asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js"></asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpCommReceipt" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="ramCommReceipt" runat="server">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblAttachmtDetails">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblAttachmtDetails" LoadingPanelID="ralpCommReceipt" />
                        <telerik:AjaxUpdatedControl ControlID="tblAttachmtDtl" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbReceipts" runat="server">
            <script type="text/javascript">

                var docNumValProgFlag = "N", docNumClientValFlag = "N", bankComboLoadFlag = "N", populateAllRec = "N";
                var firstInsertItemIndex = 0;
                var f4AddRecAfterValidation = "N", actionAfterValidation = "No", f4KeyPressedFlag = "N", onBlurCustomFired = "N";

                // Modified By Vignesh Babu.S.S on 04-17-2017
                function pageLoad() {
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
                    $(document).ready(function () { $("input").attr("autocomplete", "off"); });                 


                    var tabStrip = $find("<%= rtsCommReceipt.ClientID %>");
                    if (tabStrip != null) {
                        if (tabStrip.get_selectedTab().get_text() == "Receipts") {
                            BindBatchHdrs();
                            var rgCommReceipts = $find("<%= rgCommReceipts.ClientID %>");
                            rgCommReceipts.get_masterTableView().hideFilterItem();
                            $telerik.findElement(rgCommReceipts.get_element(), "lbClearFilter").style.display = "none";
                        }

                    }
                    defaultBankComboBox();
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

                // To populate combobox Records while clicking Enter or Tab Button
                function rcb_OnClientKeyPressing(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        if ((args.get_domEvent().keyCode == "9") || (args.get_domEvent().keyCode == "13") || (args.get_domEvent().keyCode == "10")) {
                            sender.set_value(sender.get_highlightedItem().get_value());
                        }
                    }
                }

                // To clear control and bind empty grid while initially searching batches
                function ibSearchBatches_OnClientClick(sender) {
                    var grid = $find("<%= rgCommReceipts.ClientID %>");
                if (grid.get_batchEditingManager().hasChanges(grid.get_masterTableView())) {
                    alert("Please Save/Cancel the existing changes.")
                    return false;
                }
                $find("<%= rdpRecpDate.ClientID %>").set_selectedDate("");
                $find("<%= rtbRwDescription.ClientID %>").set_value("");
                $find("<%= rdpRwGlDate.ClientID%>").set_selectedDate("");
                $find("<%= rwSearchBatches.ClientID %>").show();
                EmptyReceiptBatches();
                return false;
            }

            //Receipt Batch grid
            function rgReceiptBatch_OnGridCreated(sender, args) {
                if ($find("<%= rgCommBatches.ClientID %>") != null) {
                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                    var decideHeight = 250;
                    if (decideHeight > dataHeight)
                        scrollArea.style.height = dataHeight + 17 + "px";
                    else
                        scrollArea.style.height = decideHeight + "px";
                }
            }

            // To bind Empty Grid for Batch Grid 
            function EmptyReceiptBatches() {
                $find("<%= rgCommBatches.ClientID %>").get_masterTableView().set_virtualItemCount(0);
                $find("<%= rgCommBatches.ClientID %>").get_masterTableView().set_dataSource(new Array());
                $find("<%= rgCommBatches.ClientID %>").get_masterTableView().dataBind();
                $find("<%= rwSearchBatches.ClientID %>").set_height(230);
                $find("<%= rgCommBatches.ClientID %>").GridDataDiv.style.height = "50px";
                $find("<%= rdpRecpDate.ClientID%>").get_dateInput().focus();
            }


            // when search batch radwindow find button clicked
            function rbFind_OnClientClicked(sender, args) {
                BindCommBatches();
            }

            // To bind Receipt Batches grid
            function BindCommBatches() {
                $find("<%= ralpCommReceipt.ClientID %>").show("<%= rgCommBatches.ClientID %>");
                var filterCond = "";
                var masterTableView = $find("<%= rgCommBatches.ClientID%>").get_masterTableView();
                if ($find("<%= rdpRecpDate.ClientID%>").get_selectedDate() != null) {
                    filterCond = filterCond + " AND RecBchDate  = '" + $find("<%= rdpRecpDate.ClientID %>").get_selectedDate().format("dd-MMM-yyyy") + " ' ";
                }

                if ($find("<%= rtbRwDescription.ClientID%>").get_value() != "") {
                    filterCond = filterCond + " AND Description like '" + $find("<%= rtbRwDescription.ClientID %>").get_value() + "%'";
                }

                if ($find("<%= rdpRwGlDate.ClientID%>").get_selectedDate() != null) {
                    filterCond = filterCond + " AND GlDate  = '" + $find("<%= rdpRwGlDate.ClientID %>").get_selectedDate().format("dd-MMM-yyyy") + " ' ";
                }
                PageMethods.GetCommissionBatches(masterTableView.get_currentPageIndex(), masterTableView.get_pageSize(), masterTableView.get_sortExpressions().toString(), filterCond, GetCommissionBatchesSuccess, GetCommissionBatchesFailure);
            }

            function GetCommissionBatchesSuccess(CommReceipts) {
                var rgCommBatches = $find("<%= rgCommBatches.ClientID %>").get_masterTableView();

                if (CommReceipts.length > 0) {

                    if (CommReceipts[0].ErrMsg == "SUCCESS") {
                        rgCommBatches.set_virtualItemCount(CommReceipts[0].RowCount);
                        rgCommBatches.set_dataSource(CommReceipts)
                        rgCommBatches.dataBind();
                        rgCommBatches.clearSelectedItems();
                    }
                    else {
                        alert(CommReceipts[0].ErrMsg);

                    }
                }

                else {
                    EmptyReceiptBatches();
                    $find("<%= ralpCommReceipt.ClientID %>").hide("<%= rgCommBatches.ClientID %>");
                }

                rgReceiptBatch_OnGridCreated($find("<%= rgCommBatches.ClientID %>"), '');
                $find("<%= rwSearchBatches.ClientID %>").set_height(document.getElementById("<%= tblCommRec.ClientID %>").clientHeight + 50);
                $find("<%= ralpCommReceipt.ClientID %>").hide("<%= rgCommBatches.ClientID %>");
            }


            function GetCommissionBatchesFailure(result) {
                alert(result.get_message());
                return false;
            }

            // To fire find batches button while clicking enter key in textbox
            function EnterKeyRestrict(sender, event) {
                if (event.get_keyCode() == 13 || event.get_keyCode() == 10) {
                    sender.set_value(sender.get_textBoxValue());
                    if (sender.value != "") {
                        $find("<%= rbFind.ClientID %>").click();
                        sender.focus();
                    }
                    else {
                        EmptyReceiptBatches();
                        sender.focus();
                    }
                    $find("<%=rwOpenReceipts.ClientID %>").close();
                    event.set_cancel(true);
                }
            }


            function rgReceiptBatch_OnCommand(sender, args) {
                BindCommBatches();
                args.set_cancel(true); 
            }

            // when clicking a row in batch it will bind records in batch controls and receipt Grid
            function rgCommBatches_OnRowSelected(sender, args) {
                document.getElementById("<%= hfReceiptBatID.ClientID %>").value = args.getDataKeyValue("CommRecBchID");
                $find("<%= rwSearchBatches.ClientID %>").close();
                if (document.getElementById("<%= hfReqContext.ClientID %>").value != "View") {
                    document.getElementById("<%= imgAddReceipt.ClientID %>").style.display = "";
                    document.getElementById("<%= rbDelete.ClientID %>").style.display = "";
                }
                $find("<%= rbSave.ClientID %>").set_text("Update");
                BindBatchReceipts();
                clearFilterReceipt();
            }

            // To bind the receipts grid if batch id not null
            function BindBatchReceipts() {
                if (document.getElementById("<%= hfReceiptBatID.ClientID %>").value != "") {
                    $find("<%= ralpCommReceipt.ClientID %>").show("<%= tblCommissionReceipts.ClientID %>");
                    PageMethods.GetReceiptBatches(document.getElementById("<%= hfReceiptBatID.ClientID %>").value, BindBatchReceiptsSuccess, BindBatchReceiptsFailure);
                }
                return false;
            }

            // Modified By Vignesh Babu.S.S on 04-17-2017
            function BindBatchReceiptsSuccess(retList) {
                if (retList.split("|")[0] == "SUCCESS") {
                    $find("<%= rdpDate.ClientID %>").set_selectedDate(new Date(retList.split("|")[2]));
                    $find("<%= rtbDesc.ClientID %>").set_value(retList.split("|")[3]);
                    $find("<%= rdpGlDate.ClientID %>").set_selectedDate(new Date(retList.split("|")[4]));
                    $find("<%= rcbGLAccount.ClientID %>").get_items().clear();
                    $find("<%= rcbGLAccount.ClientID %>").clearSelection();
                    $find("<%= rcbGLAccount.ClientID %>").set_text(retList.split("|")[5]);
                    $find("<%= rcbGLAccount.ClientID %>").set_value(retList.split("|")[1]);
                    $find("<%= rtbBankDesc.ClientID %>").set_value(retList.split("|")[6]);
                }
                else {
                    alert(retList);
                }
                BindBatchHdrs();
                $find("<%= ralpCommReceipt.ClientID %>").hide("<%= tblCommissionReceipts.ClientID %>");
                return false;
            }

            function BindBatchReceiptsFailure(result) {
                $find("<%= ralpCommReceipt.ClientID %>").hide("<%= tblCommissionReceipts.ClientID %>");
                alert(result.get_message());
            }

            // combobox doesn't have values it will populate empty string in description
            function rcbGLAccount_OnClientDropDownClosed(sender, args) {
                if (sender.get_value() == "") {
                    $find(sender.get_id().replace("rcbGLAccount", "rtbBankDesc")).set_value("");
                }
            }

            // populate the glaccount select value description in bank description
            function rcbGLAccount_OnClientSelectedIndexChaged(sender, args) {
                if (sender.get_value() != null) {
                    $find(sender.get_id().replace("rcbGLAccount", "rtbBankDesc")).set_value(args.get_item().get_attributes().getAttribute("Description"));
                }
            }

            // To assign default values in batch controls
            function defaultBatch() {
                if (document.getElementById("<%= hfReceiptBatID.ClientID %>").value == "") {
                    $find("<%= ralpCommReceipt.ClientID %>").show("<%= tblCommissionReceipts.ClientID %>");
                    $find("<%= rdpDate.ClientID %>").set_selectedDate("");
                    $find("<%= rtbDesc.ClientID %>").set_value("");
                    wsBackStage.GetServerCurrentDate(function GetServerCurrentDateSuccess(retDate) {
                        $find("<%= rdpGlDate.ClientID %>").set_selectedDate(retDate);
                    }, function GetServerCurrentDateFailure(retVal) {
                        alert(retVal.get_message());
                    });
                    $find("<%= rcbGLAccount.ClientID %>").clearSelection();
                    $find("<%= rtbBankDesc.ClientID %>").set_value("");
                    $find("<%= ralpCommReceipt.ClientID %>").hide("<%= tblCommissionReceipts.ClientID %>");
                }
            }

            // Modified By Vignesh Babu.S.S on 04-17-2017
            function imgAddReceipt_OnClientClick(sender) {
                var grid = $find("<%= rgCommReceipts.ClientID %>");
                if (grid.get_batchEditingManager().hasChanges(grid.get_masterTableView())) {
                    alert("Please Save/Cancel the existing changes.")
                    return false;
                }
                document.getElementById("<%= hfReceiptBatID.ClientID %>").value = "";
                defaultBatch();
                document.getElementById("<%= imgAddReceipt.ClientID %>").style.display = "none";
                document.getElementById("<%= rbDelete.ClientID %>").style.display = "none";
                $find("<%= rbSave.ClientID %>").set_text("Save");
                BindBatchHdrs();
                clearFilterReceipt();
                defaultBankComboBox();
                return false;
            }

            // while insert,update,delete in Batches
            function rbSaveUpdateDel_OnClientClicking(sender, args) {
                var grid = $find("<%= rgCommReceipts.ClientID %>");
                if (grid.get_batchEditingManager().hasChanges(grid.get_masterTableView())) {
                    alert("Please Save/Cancel the existing changes.");
                    return false;
                }
                if ($telerik.findControl(document, "rdpDate").get_selectedDate() == null) {
                    alert("Please select Date");
                    args.set_cancel(true);
                }
                else if ($telerik.findControl(document, "rtbDesc").get_value() == "") {
                    alert("Please enter Description");
                    args.set_cancel(true);

                }
                else if ($telerik.findControl(document, "rdpGlDate").get_selectedDate() == null) {
                    alert("Please select Gl Date");
                    args.set_cancel(true);
                }
                else if ($telerik.findControl(document, "rcbGLAccount").get_value() == "") {
                    alert("Please select Gl Account");
                    args.set_cancel(true);
                }
                else if ($telerik.findControl(document, "rtbBankDesc").get_value() == "") {
                    alert("Please select Description");
                    args.set_cancel(true);
                }
                else {
                    if (sender.get_text() == "Save" || sender.get_text() == "Update") {
                        $find("<%= ralpCommReceipt.ClientID %>").show("<%= tblCommissionReceipts.ClientID %>");
                        if (sender.get_text() == "Save") { mode = "INSERT"; }
                        else { mode = "UPDATE"; }
                        PageMethods.BatchOperation(mode, document.getElementById("<%= hfReceiptBatID.ClientID %>").value, $find("<%= rdpDate.ClientID %>").get_selectedDate().format("dd-MMM-yy"),
                        $find("<%= rtbDesc.ClientID %>").get_value(), $find("<%= rdpGlDate.ClientID %>").get_selectedDate().format("dd-MMM-yy"), $find("<%= rcbGLAccount.ClientID %>").get_value(),
                         BatchSuccess, BatchFailure);
                    }
                    else {
                        var batchID = document.getElementById("<%= hfReceiptBatID.ClientID %>").value;
                        var delConfirm = confirm("Are you sure you want to delete this Batch - " + $find("<%= rdpDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy") + " ?");
                        if (batchID != "" && delConfirm) {
                            $find("<%= ralpCommReceipt.ClientID %>").show("<%= tblCommissionReceipts.ClientID %>");
                            PageMethods.BatchOperation("DELETE", batchID, "", "", "", "", BatchSuccess, BatchFailure);
                        }
                    }
                }
}

function BatchSuccess(result) {
    if (result.split("|")[0] == "SUCCESS") {
        if (result.split("|")[2] == "INSERT" || result.split("|")[2] == "UPDATE") {
            document.getElementById("<%= hfReceiptBatID.ClientID %>").value = result.split("|")[1];
            document.getElementById("<%= imgAddReceipt.ClientID %>").style.display = "";
            document.getElementById("<%= rbDelete.ClientID %>").style.display = "";
            $find("<%= rbSave.ClientID %>").set_text("Update");
        }
        else {
            document.getElementById("<%= hfReceiptBatID.ClientID %>").value = "";
            defaultBatch();
            document.getElementById("<%= imgAddReceipt.ClientID %>").style.display = "none";
            document.getElementById("<%= rbDelete.ClientID %>").style.display = "none";
            $find("<%= rbSave.ClientID %>").set_text("Save");
        }
    }
    else {
        alert(result);
    }
    BindBatchHdrs();
    $find("<%= ralpCommReceipt.ClientID %>").hide("<%= tblCommissionReceipts.ClientID %>");
}

function BatchFailure(result) {
    $find("<%= ralpCommReceipt.ClientID %>").hide("<%= tblCommissionReceipts.ClientID %>");
                alert(result.get_message());
            }

            // Modified By Vignesh Babu.S.S on 04-17-2017
            function rbCancel_OnClientClicking(sender, args) {
                var grid = $find("<%= rgCommReceipts.ClientID %>");
                if (grid.get_batchEditingManager().hasChanges(grid.get_masterTableView())) {
                    alert("Please Save/Cancel the existing changes.")
                    return false;
                }
                if (document.getElementById("<%= hfReceiptBatID.ClientID %>").value == "") {
                    defaultBatch();
                    defaultBankComboBox();
                }
                else {
                    ClearBatchEditChanges($find("<%= rgCommReceipts.ClientID %>"));
                    BindBatchReceipts();
                }
                return false;
            }

            // To print the report for Batches
                function rbPrint_OnClientClicking(sender, args) {                   
                var grid = $find("<%= rgCommReceipts.ClientID %>");
                if (grid.get_batchEditingManager().hasChanges(grid.get_masterTableView())) {
                    alert("Please Save/Cancel the existing changes.")
                    return false;
                }
                var recBatID = document.getElementById("<%= hfReceiptBatID.ClientID%>").value;
                    if (recBatID != "") { 
                        $find("<%= ralpCommReceipt.ClientID %>").show("<%= tblCommissionReceipt.ClientID %>");
                        var reportName = "CommReceiptsList";
                        var paramList = "+P_REC_BCH_ID=" + recBatID;
                    if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                        var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                        var i;                       
                        for (i = 0; i < radioLength; i++) {
                            if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                    PageMethods.RunCommissionReceiptsReport(reportName, paramList, RunReportSuccess, RunReportFailure);
                                    break;
                                }
                                else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                    wsBackStage.GetReportFileName("comm_receipts_list", "PDF", paramList, RunReportSuccess, RunReportFailure);
                                    break;
                                }
                            }
                        }
                    }
                    else {
                        if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                            wsBackStage.GetReportFileName("comm_receipts_list", "PDF", paramList, RunReportSuccess, RunReportFailure);
                        }
                        else {
                            PageMethods.RunCommissionReceiptsReport(reportName, paramList, RunReportSuccess, RunReportFailure);
                        }
                    }
                }
                    else {
                        alert("Please select/create a Receipt Batch");
                }
                return false;
                }

            function RunReportSuccess(retval) {
                if (retval.split("|")[0] == "SUCCESS") {
                    document.getElementById("<%= hfParam.ClientID %>").value = retval.split("|")[1];
                    $find("<%= rbFile.ClientID %>").click();
                }
                else {
                    alert(retval.split("|")[1]);
                }
                $find("<%= ralpCommReceipt.ClientID %>").hide("<%= tblCommissionReceipt.ClientID %>");
            }

            function RunReportFailure(retval) {
                $find("<%= ralpCommReceipt.ClientID %>").hide("<%= tblCommissionReceipt.ClientID %>");
                alert(retval.get_message());
            }


            function rgCommReceipts_OnCommand(sender, args) {
                args.set_cancel(true);
                if (args.get_commandName() == "Filter" || args.get_commandName() == "Sort" || args.get_commandName() == "Page" || args.get_commandName() == "PageSize") {
                    var commReceiptHasChanges = $find('<%= rgCommReceipts.ClientID %>').get_batchEditingManager().hasChanges($find('<%= rgCommReceipts.ClientID %>').get_masterTableView());
                    if (commReceiptHasChanges) {
                        alert("Please save or cancel the changes");
                        args.set_cancel(true);
                    }
                    else {
                        BindBatchHdrs();
                    }
                }
                return false;
            }

            function BindBatchHdrs() {
                if (document.getElementById("<%= hfReceiptBatID.ClientID %>").value != "") {
                    var masterTableView = $find("rgCommReceipts").get_masterTableView();
                    $find("<%= ralpCommReceipt.ClientID %>").show("<%= tblCommissionReceipts.ClientID %>");
                    DeleteNegativeIndexItem($find("<%= rgCommReceipts.ClientID %>"));
                    PageMethods.BindCommReceiptHdrs(masterTableView.get_currentPageIndex(), masterTableView.get_pageSize(), document.getElementById("<%= hfReceiptBatID.ClientID %>").value, masterTableView.get_sortExpressions().toString(),
                                                     masterTableView.get_filterExpressions().toList(), BindCommReceiptHdrsSuccess, BindCommReceiptHdrsFailure);
                }
                else {
                    BindEmptyBatchHdrs();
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

            function BindEmptyBatchHdrs() {
                var rgCommReceipts = $find("<%= rgCommReceipts.ClientID %>").get_masterTableView();
                rgCommReceipts.set_virtualItemCount(0);
                rgCommReceipts.set_dataSource(new Array());
                rgCommReceipts.dataBind();
                rgCommReceipts_OnGridCreated();
            }

            function BindCommReceiptHdrsSuccess(CommReceiptHdr) {
                var rgCommReceipts = $find("<%= rgCommReceipts.ClientID %>").get_masterTableView();

                if (CommReceiptHdr.length > 0) {

                    if (CommReceiptHdr[0].ErrMsg == "SUCCESS") {
                        rgCommReceipts.set_virtualItemCount(CommReceiptHdr[0].RowCount);
                        rgCommReceipts.set_dataSource(CommReceiptHdr);
                        rgCommReceipts.dataBind();
                        rgCommReceipts.clearSelectedItems();
                    }
                    else {
                        alert(CommReceiptHdr[0].ErrMsg);
                    }
                }
                else {
                    BindEmptyBatchHdrs();
                }

                rgCommReceipts_OnGridCreated();
                $find("<%= ralpCommReceipt.ClientID %>").hide("<%= tblCommissionReceipts.ClientID %>");
            }

            function BindCommReceiptHdrsFailure(result) {
                $find("<%= ralpCommReceipt.ClientID %>").hide("<%= tblCommissionReceipts.ClientID %>");
                alert(result.get_message());
            }

            //Receipts Grid
            // Modified By Vignesh Babu.S.S on 04-25-2017
            function rgCommReceipts_OnGridCreated(sender, args) {
                if ($find("<%= rgCommReceipts.ClientID %>") != null) {
                    var rgCommReceipts = $find("<%= rgCommReceipts.ClientID %>");
                    var scrollArea = rgCommReceipts.GridDataDiv;
                    var provdecidedHt = browserWinHeight - 275;

                    if (scrollArea != null) {
                        var dataHeight = rgCommReceipts.get_masterTableView().get_element().clientHeight;
                        if (provdecidedHt > dataHeight) {
                            scrollArea.style.height = dataHeight + 17 + "px";
                            rgCommReceipts.GridHeaderDiv.style.marginRight = "0px";
                            rgCommReceipts.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }
                        else {
                            scrollArea.style.height = provdecidedHt + "px";
                            rgCommReceipts.GridHeaderDiv.style.marginRight = "17px";
                            rgCommReceipts.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }
                    }
                }
            }

            function lbShowHideFilter_OnClientClick(sender) {
                var grid = $find("<%= rgCommReceipts.ClientID %>");
                if (grid.get_batchEditingManager().hasChanges(grid.get_masterTableView())) {
                    alert("Please Save/Cancel the existing changes.")
                    return false;
                }
                var rgCommReceipts = $find("<%= rgCommReceipts.ClientID %>");
                if (sender.innerHTML == "Show Filter") {
                    sender.innerHTML = "Hide Filter";
                    rgCommReceipts.get_masterTableView().showFilterItem();
                    $telerik.findElement(rgCommReceipts.get_element(), "lbClearFilter").style.display = "";
                }
                else {
                    sender.innerHTML = "Show Filter";
                    rgCommReceipts.get_masterTableView().hideFilterItem();
                    $telerik.findElement(rgCommReceipts.get_element(), "lbClearFilter").style.display = "none";
                    clearFilterReceipt();
                    BindBatchHdrs();
                }
                return false;
            }

            function lbClearFilter_OnClientClick(sender) {
                var grid = $find("<%= rgCommReceipts.ClientID %>");
                if (grid.get_batchEditingManager().hasChanges(grid.get_masterTableView())) {
                    alert("Please Save/Cancel the existing changes.")
                    return false;
                }
                clearFilterReceipt();
                BindBatchHdrs();
                return false;
            }

            function imgRefreshReceipt_OnClientClick(sender) {
                var grid = $find("<%= rgCommReceipts.ClientID %>");
                if (grid.get_batchEditingManager().hasChanges(grid.get_masterTableView())) {
                    alert("Please Save/Cancel the existing changes.")
                    return false;
                }
                ClearBatchEditChanges($find("<%= rgCommReceipts.ClientID %>"));
                BindBatchHdrs();
                return false;
            }

            function AddNewReceipt_Click(sender) {
                if (document.getElementById("<%= hfReceiptBatID.ClientID %>").value == "") {
                    alert("Please select/create a Receipt Batch");
                    return false;
                }
                else {
                    if (docNumValProgFlag == "N" && document.getElementById("<%= hfReceiptBatID.ClientID %>").value != "") {
                        var commReciptGrid = $find("<%= rgCommReceipts.ClientID %>");
                        commReciptGrid.clearSelectedItems();
                        commReciptGrid.ClientSettings.AllowRowSelect = false;
                        commReciptGrid.get_batchEditingManager().addNewRecord(commReciptGrid.get_masterTableView());
                    }
                    else {
                        actionAfterValidation = "Add";      // To add record after validation is success.
                    }
                }
                rgCommReceipts_OnGridCreated();
                return false;
            }

            function clearFilterReceipt() {
                var grid = $find("<%= rgCommReceipts.ClientID %>");
                var filterRow = $telerik.$(grid.get_element()).find(".rgFilterRow");
                grid.get_masterTableView().get_filterExpressions().clear();
                $telerik.findElement(filterRow[0], "partiesName").value = "";
                $telerik.findElement(filterRow[0], "carrierPtyID").value = "";
                $telerik.findElement(filterRow[0], "docNum").value = "";
                var rcbPaymentType = $telerik.findControl(filterRow[0], "rcbPaymentType");
                if (rcbPaymentType.get_value() != "All")
                    rcbPaymentType.findItemByText("All").select();
                $telerik.findElement(filterRow[0], "amount").value = "";
                $telerik.findElement(filterRow[0], "docDate").value = "";
                $telerik.findElement(filterRow[0], "receivedDate").value = "";
                $telerik.findElement(filterRow[0], "stmtDate").value = "";
                $telerik.findElement(filterRow[0], "PartiesNum").value = "";
                return false;
            }

            // DocNum onblur event check duplicate of same carrier,doc num,amount
            // Modified By Vignesh Babu.S.S on 04-24-2017
            function rtbDocumentNumber_OnBlur(sender, args) {
                if (f4KeyPressedFlag == "N" || onBlurCustomFired == "Y") {      // To restrict validation when f4 key pressed but allow when onblur is fired programatically.
                    if ($find("rgCommReceipts").get_batchEditingManager().get_currentlyEditedRow() != null) {
                        var amt = $telerik.findControl($find("rgCommReceipts").get_batchEditingManager().get_currentlyEditedRow(), "rntbAmount").get_value();
                        var doc_num = $telerik.findControl($find("rgCommReceipts").get_batchEditingManager().get_currentlyEditedRow(), "rtbDocumentNumber").get_value();
                        var pty_id = $telerik.findControl($find("rgCommReceipts").get_batchEditingManager().get_currentlyEditedRow(), "rtbCarrierPtyID").get_value();
                        if (pty_id != "" && amt != null && doc_num != "") {
                            docNumValProgFlag = "Y";
                            var comm_rec_hdr_id = "";
                            if ($find("rgCommReceipts").get_batchEditingManager().get_currentlyEditedRow().id.toString().indexOf("-") == -1) {
                                comm_rec_hdr_id = $find("rgCommReceipts").get_masterTableView().get_dataItems()[sender.get_element().parentNode.parentNode.parentNode.parentNode.parentNode.rowIndex - 1].getDataKeyValue("commRecHdrID");
                            }
                            var itemIndex = $find("rgCommReceipts").get_masterTableView().get_dataItems()[sender.get_element().parentNode.parentNode.parentNode.parentNode.parentNode.rowIndex - 1].get_itemIndexHierarchical();
                            var valRet = validateDocNumClient(pty_id, amt, doc_num, itemIndex);

                            if (valRet != "SUCCESS") {
                                alert("This receipt is a duplicate entry.  Please verify");
                                $telerik.findControl($find("rgCommReceipts").get_batchEditingManager().get_currentlyEditedRow(), "rtbDocumentNumber").set_value("");
                                docNumValProgFlag = "N";
                                f4AddRecAfterValidation = "N";
                                actionAfterValidation = "No";
                            }
                            else
                                PageMethods.ValidateAmount(comm_rec_hdr_id, amt, doc_num, pty_id, itemIndex, validateDocNumSuccess, validateDocNumFailure);
                        }
                    }
                    onBlurCustomFired = "N";
                }
            }

            // Amount onblur event check duplicate of same carrier,doc num,amount
            // Modified By Vignesh Babu.S.S on 04-24-2017
            function rntbAmount_OnBlur(sender, args) {
                if (f4KeyPressedFlag == "N" || onBlurCustomFired == "Y") {      // To restrict validation when f4 key pressed but allow when onblur is fired programatically.
                    if ($find("rgCommReceipts").get_batchEditingManager().get_currentlyEditedRow() != null) {
                        var pty_id = $telerik.findControl($find("rgCommReceipts").get_batchEditingManager().get_currentlyEditedRow(), "rtbCarrierPtyID").get_value();
                        var doc_num = $telerik.findControl($find("rgCommReceipts").get_batchEditingManager().get_currentlyEditedRow(), "rtbDocumentNumber").get_value();

                        if (sender.get_value() != null && pty_id != "" && doc_num != "") {
                            docNumValProgFlag = "Y";
                            var comm_rec_hdr_id = "";
                            if ($find("rgCommReceipts").get_batchEditingManager().get_currentlyEditedRow().id.toString().indexOf("-") == -1) {
                                comm_rec_hdr_id = $find("rgCommReceipts").get_masterTableView().get_dataItems()[sender.get_element().parentNode.parentNode.parentNode.parentNode.rowIndex - 1].getDataKeyValue("commRecHdrID");
                            }
                            var itemIndex = $find("rgCommReceipts").get_masterTableView().get_dataItems()[sender.get_element().parentNode.parentNode.parentNode.parentNode.rowIndex - 1].get_itemIndexHierarchical();
                            var valRet = validateDocNumClient(pty_id, sender.get_value(), doc_num, itemIndex);

                            if (valRet != "SUCCESS") {
                                alert("This receipt is a duplicate entry.  Please verify");
                                $telerik.findControl($find("rgCommReceipts").get_batchEditingManager().get_currentlyEditedRow(), "rtbDocumentNumber").set_value("");
                                docNumValProgFlag = "N";
                                f4AddRecAfterValidation = "N";
                                actionAfterValidation = "No";
                            }
                            else
                                PageMethods.ValidateAmount(comm_rec_hdr_id, sender.get_value(), doc_num, pty_id, itemIndex, validateDocNumSuccess, validateDocNumFailure);
                        }
                    }
                    onBlurCustomFired = "N";
                }
            }

            // party dropdownclosed event check duplicate of same carrier,doc num,amount
            // Modified By Vignesh Babu.S.S on 04-24-2017 
            function rcbParty_OnClientDropDownClosed(sender, args) {
                var lblGrpName = document.getElementById(sender.get_id().replace("partiesName_rcbParties", "PartiesNum_lblGrpName"));
                var rtbCarrierPtyID = $find(sender.get_id().replace("partiesName_rcbParties", "carrierPtyID_rtbCarrierPtyID"));
                if (sender.get_highlightedItem() != null) {
                    var pty_num = sender.get_highlightedItem().get_attributes().getAttribute("pty_num");
                    lblGrpName.innerHTML = pty_num;
                    rtbCarrierPtyID.set_value(sender.get_highlightedItem().get_value());
                    document.getElementById(sender.get_id().replace("rcbParties", "cvParties")).innerHTML = "";
                }
                else {
                    lblGrpName.innerHTML = "";
                    document.getElementById(sender.get_id().replace("rcbParties", "cvParties")).innerHTML = "Please select Carrier";
                    rtbCarrierPtyID.set_value("");
                }
                if (rtbCarrierPtyID.get_value() == "") {
                    var masterTableView = $find("<%= rgCommReceipts.ClientID %>").get_masterTableView();
                    if (GetSelectedItem() == false)
                        return false;
                    if (sender.get_text() != "") {
                        carrierPtyID = masterTableView.getCellByColumnUniqueName(selectedItem, "carrierPtyID").children[0].innerHTML;
                        rtbCarrierPtyID.set_value(carrierPtyID.trim());
                        lblGrpName.innerHTML = masterTableView.getCellByColumnUniqueName(selectedItem, "PartiesNum").children[0].innerHTML;
                    }
                }

                if (f4KeyPressedFlag == "N") {          // To restrict validation if f4 key is pressed.
                    var amt = $telerik.findControl($find("rgCommReceipts").get_batchEditingManager().get_currentlyEditedRow(), "rntbAmount").get_value();
                    var pty_id = rtbCarrierPtyID.get_value();
                    var doc_num = $telerik.findControl($find("rgCommReceipts").get_batchEditingManager().get_currentlyEditedRow(), "rtbDocumentNumber").get_value();
                    if (pty_id != "" && amt != null && doc_num != "") {
                        docNumValProgFlag = "Y";
                        var comm_rec_hdr_id = "";
                        if ($find("rgCommReceipts").get_batchEditingManager().get_currentlyEditedRow().id.toString().indexOf("-") == -1) {
                            comm_rec_hdr_id = $find("rgCommReceipts").get_masterTableView().get_dataItems()[sender.get_element().parentNode.parentNode.parentNode.parentNode.parentNode.parentNode.parentNode.rowIndex - 1].getDataKeyValue("commRecHdrID");
                        }
                        var itemIndex = $find("rgCommReceipts").get_masterTableView().get_dataItems()[sender.get_element().parentNode.parentNode.parentNode.parentNode.parentNode.parentNode.parentNode.rowIndex - 1].get_itemIndexHierarchical();
                        var valRet = validateDocNumClient(sender.get_value(), amt, doc_num, itemIndex);

                        if (valRet != "SUCCESS") {
                            alert("This receipt is a duplicate entry.  Please verify");
                            $telerik.findControl($find("rgCommReceipts").get_batchEditingManager().get_currentlyEditedRow(), "rtbDocumentNumber").set_value("");
                            docNumValProgFlag = "N";
                            f4AddRecAfterValidation = "N";
                            actionAfterValidation = "No";
                        }
                        else
                            PageMethods.ValidateAmount(comm_rec_hdr_id, amt, doc_num, pty_id, itemIndex, validateDocNumSuccess, validateDocNumFailure);
                    }
                }
                return false;
            }

            function validateDocNumSuccess(retVal) {
                var firstItemIndex;
                var itemIndex;
                docNumValProgFlag = "N";
                if (retVal != "SUCCESS") {
                    retVal = retVal.split("|");
                    firstItemIndex = $find("rgCommReceipts").get_masterTableView().get_dataItems()[0].get_itemIndex();
                    alert(retVal[0]);
                    itemIndex = retVal[1];
                    $find("<%= rgCommReceipts.ClientID%>").get_batchEditingManager().openRowForEdit($find("rgCommReceipts").get_masterTableView().get_dataItems()[itemIndex - firstItemIndex].get_element());
                    $telerik.findControl($find("rgCommReceipts").get_batchEditingManager().get_currentlyEditedRow(), "rtbDocumentNumber").set_value("");
                }
                else {
                    f4KeyPressedFlag = "N";     //Reset flag
                    if (f4AddRecAfterValidation == "Y") {   // Add record after validation success if f4 is pressed.
                        populateAllRec = "Y";
                        $find("<%= rgCommReceipts.ClientID %>").get_masterTableView().fireCommand("InitInsert", "");
                        populateAllRec = "N";
                        f4KeyPressedFlag = "Y";
                    }
                    if (actionAfterValidation == "Save") {  // Save record after validation success if save is pressed.
                        SaveReceipts_OnClientClick('');
                    }
                    else if (actionAfterValidation == "Add") {  // Add record after validation success if add is pressed.
                        AddNewReceipt_Click('');
                    }
                    else if (actionAfterValidation == "Cancel") {   // Cancel the changes after validation success if cancel is pressed.
                        CancelReceipts_OnClientClick('');
                    }
                }
                f4AddRecAfterValidation = "N";  //Reset flag
                actionAfterValidation = "No";   //Reset flag
            }

            function validateDocNumFailure() {
                alert("Problem in validating Document Number. Please contact administrator.");

                docNumValProgFlag = "N";
                $find("<%= rgCommReceipts.ClientID%>").get_batchEditingManager().openRowForEdit(currEditRow);
            }

            function validateDocNumClient(pty_id, amount, doc_num, rowIndex) {
                var rlbDocNumVal = $find("<%= rlbDocNumValClient.ClientID %>");
                amount = parseFloat(amount);
                var matchItem = rlbDocNumVal.findItemByValue(pty_id + "|" + amount + "|" + doc_num);
                if (matchItem == null) {
                    var matchItemRowIndex = rlbDocNumVal.findItemByText(rowIndex);
                    var item = new Telerik.Web.UI.RadListBoxItem();
                    item.set_text(rowIndex);
                    item.set_value(pty_id + "|" + amount + "|" + doc_num);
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
                        item.set_value(pty_id + "|" + amount + "|" + doc_num);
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

            function rcbPartySearch_OnClientItemsRequesting(sender, args) {
                args.get_context()["matchStr"] = sender.get_text();
                args.get_context()["partyTypes"] = "'COMM_CARR'";

            }

            // Modified By Vignesh Babu.S.S on 04-24-2017 
            function rgCommReceipts_OnBatchEditOpened(sender, args) {
                if (args.get_columnUniqueName() == "paymentType") {
                    var rcbEPaymentType = $telerik.findControl(args.get_cell(), "rcbEPaymentType");
                    if (rcbEPaymentType.get_text() == "") {
                        rcbEPaymentType.findItemByValue("CHECK").select();
                    }
                    rgCommReceipts_OnGridCreated();
                }
                if (populateAllRec == "N") {
                    if (args.get_columnUniqueName() == "partiesName") {
                        if (sender.get_masterTableView().get_selectedItems().length > 0) {
                            var selectedItemToCopy = sender.get_masterTableView().get_selectedItems()[0];
                            var masterTableView = sender.get_masterTableView();
                            var partiesName = masterTableView.getCellByColumnUniqueName(selectedItemToCopy, "partiesName").children[0].innerHTML;
                            $telerik.findControl(args.get_cell(), "rcbParties").get_items().clear();
                            $telerik.findControl(args.get_cell(), "rcbParties").clearSelection();
                            $telerik.findControl(args.get_cell(), "rcbParties").set_text(partiesName.trim());
                        }
                        else {
                            $telerik.findControl(args.get_cell(), "rcbParties").get_items().clear();
                            $telerik.findControl(args.get_cell(), "rcbParties").clearSelection();
                        }
                        //$telerik.findControl(args.get_cell(), "rcbParties").set_value(masterTableView.getCellByColumnUniqueName(selectedItemToCopy, "carrierPtyID").children[0].innerHTML.trim());                        
                    }
                }

                var amount = $telerik.findControl(args.get_cell(), "rntbAmount");
                if (args.get_columnUniqueName() == "amount") {
                    if (amount.get_value() == "")
                        amount.set_value(".00");
                }

                if (populateAllRec == "Y") {
                    var selectedItemToCopy = sender.get_masterTableView().get_selectedItems()[0];
                    var masterTableView = sender.get_masterTableView();

                    if (args.get_columnUniqueName() == "partiesName") {
                        var partiesName;
                        partiesName = masterTableView.getCellByColumnUniqueName(selectedItemToCopy, "partiesName").children[0].innerHTML;
                        $telerik.findControl(args.get_cell(), "rcbParties").get_items().clear();
                        $telerik.findControl(args.get_cell(), "rcbParties").clearSelection();
                        $telerik.findControl(args.get_cell(), "rcbParties").set_text(partiesName.trim());
                        $telerik.findControl(args.get_cell(), "rcbParties").set_value(masterTableView.getCellByColumnUniqueName(selectedItemToCopy, "carrierPtyID").children[0].innerHTML.trim());
                        $telerik.findControl(document, "rcbParties").selectText(0, $telerik.findControl(document, "rcbParties").get_text().length);
                    }

                    if (args.get_columnUniqueName() == "carrierPtyID") {
                        var carrierPtyID;
                        carrierPtyID = masterTableView.getCellByColumnUniqueName(selectedItemToCopy, "carrierPtyID").children[0].innerHTML;
                        $telerik.findControl(args.get_cell(), "rtbCarrierPtyID").set_value(carrierPtyID.trim());
                    }


                    if (args.get_columnUniqueName() == "docNum") {
                        var docNum;
                        docNum = masterTableView.getCellByColumnUniqueName(selectedItemToCopy, "docNum").children[0].innerHTML;
                        $telerik.findControl(args.get_cell(), "rtbDocumentNumber").set_value(docNum.trim());
                    }

                    if (args.get_columnUniqueName() == "paymentType") {
                        var paymentType;
                        paymentType = masterTableView.getCellByColumnUniqueName(selectedItemToCopy, "paymentType").children[0].innerHTML;
                        $telerik.findControl(args.get_cell(), "rcbEPaymentType").findItemByText(paymentType.trim()).select();
                    }

                    if (args.get_columnUniqueName() == "amount") {
                        var amount;
                        amount = masterTableView.getCellByColumnUniqueName(selectedItemToCopy, "amount").children[0].innerHTML;
                        $telerik.findControl(args.get_cell(), "rntbAmount").set_value(amount.trim());
                    }

                    if (args.get_columnUniqueName() == "docDate") {
                        var docDate;
                        docDate = masterTableView.getCellByColumnUniqueName(selectedItemToCopy, "docDate").children[0].innerHTML;
                        $telerik.findControl(args.get_cell(), "rdpdocdate").set_selectedDate(new Date(docDate.trim()));
                    }

                    if (args.get_columnUniqueName() == "receivedDate") {
                        var receivedDate;
                        receivedDate = masterTableView.getCellByColumnUniqueName(selectedItemToCopy, "receivedDate").children[0].innerHTML;
                        $telerik.findControl(args.get_cell(), "rdprecdate").set_selectedDate(new Date(receivedDate.trim()));
                    }

                    if (args.get_columnUniqueName() == "stmtDate") {
                        var stmtDate;
                        stmtDate = masterTableView.getCellByColumnUniqueName(selectedItemToCopy, "stmtDate").children[0].innerHTML;
                        $telerik.findControl(args.get_cell(), "rdpstmtdate").set_selectedDate(new Date(stmtDate.trim()));
                    }

                    if (args.get_columnUniqueName() == "PartiesNum") {
                        var PartiesNum;
                        PartiesNum = masterTableView.getCellByColumnUniqueName(selectedItemToCopy, "PartiesNum").children[0].innerHTML;
                        $telerik.findElement(args.get_cell(), "lblGrpName").innerHTML = PartiesNum.trim();
                    }
                }
            }

            function rgCommReceipts_OnBatchEditClosed(sender, args) {
                if (args.get_columnUniqueName() == "amount") {
                    currEditRow = $find("<%= rgCommReceipts.ClientID%>").get_batchEditingManager().get_currentlyEditedRow();
                    rgCommReceipts_OnGridCreated();
                }
                if (f4KeyPressedFlag == "Y") {      //Validate inserted record which is added by pressing f4.
                    if (args.get_columnUniqueName() == "PartiesNum") {
                        var pty_id = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(args.get_row().control, "carrierPtyID"));
                        var doc_num = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(args.get_row().control, "docNum"));
                        var amt = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(args.get_row().control, "amount")).replace(/,/g, "");

                        docNumValProgFlag = "Y";

                        var itemIndex = args.get_row().id.split("__")[1];
                        if (itemIndex >= 0)
                            return false;
                        var valRet = validateDocNumClient(pty_id, amt, doc_num, itemIndex);

                        if (valRet != "SUCCESS") {
                            alert("This receipt is a duplicate entry.  Please verify");
                            var firstItemIndex = sender.get_masterTableView().get_dataItems()[0].get_itemIndex();
                            setTimeout(function () {
                                sender.get_batchEditingManager().openRowForEdit(sender.get_masterTableView().get_dataItems()[itemIndex - firstItemIndex].get_element());
                                $telerik.findControl($find("rgCommReceipts").get_batchEditingManager().get_currentlyEditedRow(), "rtbDocumentNumber").set_value("");
                            }, 100);
                            docNumValProgFlag = "N";
                            f4AddRecAfterValidation = "N";
                            actionAfterValidation = "No";
                        }
                        else
                            PageMethods.ValidateAmount("", amt, doc_num, pty_id, itemIndex, validateDocNumSuccess, validateDocNumFailure);
                    }
                }
            }

            function SaveReceipts_OnClientClick(sender) {
                if (docNumValProgFlag == "N") {
                    var rgCommReceipts = $find("<%= rgCommReceipts.ClientID %>");
                    var ReceiptsGridHasChanges = rgCommReceipts.get_batchEditingManager().hasChanges(rgCommReceipts.get_masterTableView());
                    if (ReceiptsGridHasChanges == true) {
                        result = FormReceiptsXml();
                        if (result == false) {
                            return false;
                        }
                        PageMethods.ManageCommReceipts("INS_UPD", "<comm_rec_hdrs>" + CommRecXml + "</comm_rec_hdrs>", "", ManageCommReceiptsSuccess, ManageCommReceiptsFailure);
                    }
                    else {
                        CommRecXml = "";
                        alert("No changes to save");
                    }
                }
                else {
                    actionAfterValidation = "Save";
                }
                return false;
            }

            function ManageCommReceiptsSuccess(retList) {
                var returnList = retList.split("|");
                if (returnList[0] != "SUCCESS") {
                    CommRecXml = "";
                    alert(retList);
                }
                else {
                    ClearBatchEditChanges($find("<%= rgCommReceipts.ClientID %>"));
                    BindBatchHdrs();
                }

                return false;
            }

            function ManageCommReceiptsFailure(result) {
                alert(result.get_message());
                return false;
            }

            function ClearBatchEditChanges(sender) {
                $find("<%= rlbCommReceipts.ClientId %>").get_items().clear();
                $find("<%= rlbDocNumValClient.ClientId %>").get_items().clear();
                CommRecXml = "";
                sender.get_batchEditingManager()._changes = {};
                $('#' + sender.get_id() + ' td.rgBatchChanged').removeClass('rgBatchChanged');
                sender.repaint();
                return false;
            }

            function DeleteNegativeIndexItem(sender) {
                var masterTableView = sender.get_masterTableView();
                var itemCount = masterTableView.get_dataItems().length;
                if (itemCount > 0) {
                    for (itemIndex = 0; itemIndex < itemCount; itemIndex++) {
                        if (masterTableView.get_dataItems()[0].get_itemIndexHierarchical() < 0) {
                            sender.get_batchEditingManager().deleteRecord(masterTableView, masterTableView.get_dataItems()[0].get_element());
                        }
                        else
                            break;
                    }
                }
            }

            function FormReceiptsXml() {

                // For Update Receipts Item
                var CommReceiptsXml = "";
                var rlbCommReceipts = $find("<%= rlbCommReceipts.ClientID %>");
                var listBoxItemCount = rlbCommReceipts.get_items().get_count();
                for (var listItemIndex = 0; listItemIndex < listBoxItemCount; listItemIndex++) {
                    var item = rlbCommReceipts.getItem(listItemIndex);
                    document.getElementById("<%= hfSelRecHdrID.ClientID %>").value = item.get_value();
                    AppendCommRecXml(item.get_value(), item.get_text().split("|")[0], item.get_text().split("|")[1], item.get_text().split("|")[2], item.get_text().split("|")[3], item.get_text().split("|")[4], item.get_text().split("|")[5], item.get_text().split("|")[6], item.get_text().split("|")[7]);
                }

                // For Insert Items
                var masterTableView = $find("<%= rgCommReceipts.ClientID %>").get_masterTableView();
                var rgCommReceipts = $find("<%= rgCommReceipts.ClientID %>");
                GetGridFirstInsertItemIndex($find("<%= rgCommReceipts.ClientID %>"));
                for (var itemIndex = firstInsertItemIndex; itemIndex >= 0; itemIndex--) {
                    var dataItem = masterTableView.get_dataItems()[itemIndex];
                    var carrierPtyID, docNum, paymentType, amount, docDate, recDate, stmtDate, mode;
                    carrierPtyID = rgCommReceipts.get_batchEditingManager().getCellValue(dataItem.get_cell("carrierPtyID"));
                    docNum = rgCommReceipts.get_batchEditingManager().getCellValue(dataItem.get_cell("docNum"));
                    paymentType = rgCommReceipts.get_batchEditingManager().getCellValue(dataItem.get_cell("paymentType"));
                    amount = rgCommReceipts.get_batchEditingManager().getCellValue(dataItem.get_cell("amount"));
                    docDate = rgCommReceipts.get_batchEditingManager().getCellValue(dataItem.get_cell("docDate"));
                    recDate = rgCommReceipts.get_batchEditingManager().getCellValue(dataItem.get_cell("receivedDate"));
                    stmtDate = rgCommReceipts.get_batchEditingManager().getCellValue(dataItem.get_cell("stmtDate"));

                    AppendCommRecXml("", carrierPtyID, docNum, paymentType, amount, docDate, recDate, stmtDate);
                }
            }

            function AppendCommRecXml(CommRecHdrID, carrierPtyID, docNum, paymentType, amount, docDate, recDate, stmtDate) {
                if (docDate != "")
                    docDate = new Date(docDate).format("dd-MMM-yyyy");
                if (recDate != "")
                    recDate = new Date(recDate).format("dd-MMM-yyyy");
                if (stmtDate != "")
                    stmtDate = new Date(stmtDate).format("dd-MMM-yyyy");
                amount = amount.replace(/,/g, "");
                CommRecXml = CommRecXml + "<comm_rec_hdr>";
                CommRecXml = CommRecXml + "<comm_rec_hdr_id>" + CommRecHdrID + "</comm_rec_hdr_id>";
                CommRecXml = CommRecXml + "<doc_num>" + docNum + "</doc_num>";
                CommRecXml = CommRecXml + "<pay_type>" + paymentType + "</pay_type>";
                CommRecXml = CommRecXml + "<amt>" + amount + "</amt>";
                CommRecXml = CommRecXml + "<doc_dt>" + docDate + "</doc_dt>";
                CommRecXml = CommRecXml + "<rcv_dt>" + recDate + "</rcv_dt>";
                CommRecXml = CommRecXml + "<stmt_dt>" + stmtDate + "</stmt_dt>";
                CommRecXml = CommRecXml + "<comm_rec_bch_id>" + document.getElementById("<%= hfReceiptBatID.ClientID %>").value + "</comm_rec_bch_id>";
                CommRecXml = CommRecXml + "<carr_pty_id>" + carrierPtyID + "</carr_pty_id>";
                CommRecXml = CommRecXml + "</comm_rec_hdr>";

            }

            function GetGridFirstInsertItemIndex(sender) {
                var masterTableView = sender.get_masterTableView();
                var dataItemCount = masterTableView.get_dataItems().length;
                var insertItemCount = 0;
                for (var itemIndex = 0; itemIndex < dataItemCount; itemIndex++) {
                    var dataItem = masterTableView.get_dataItems()[itemIndex];
                    if (dataItem.get_itemIndexHierarchical() < 0) {
                        insertItemCount++;
                        if (itemIndex == dataItemCount - 1) {
                            firstInsertItemIndex = insertItemCount - 1;
                        }
                    }
                    else {
                        firstInsertItemIndex = insertItemCount - 1;
                        break;
                    }
                }
            }

            function CancelReceipts_OnClientClick(sender) {
                if (docNumValProgFlag == "N") {
                    var rgCommReceipts = $find("<%= rgCommReceipts.ClientID %>");
                    if (rgCommReceipts.get_masterTableView().get_dataItems().length == 0)
                        return false;
                    var commReceiptHasChanges = rgCommReceipts.get_batchEditingManager().hasChanges(rgCommReceipts.get_masterTableView());
                    if (commReceiptHasChanges == true) {
                        if (confirm("There are unsaved changes. Are you sure you want to continue?") == false)
                            return false;
                    }
                    if (commReceiptHasChanges == true)
                        ClearBatchEditChanges($find("<%= rgCommReceipts.ClientID %>"));
                    DeleteNegativeIndexItem($find("<%= rgCommReceipts.ClientID %>"));
                    BindBatchHdrs();
                }
                else {
                    actionAfterValidation = "Cancel";
                }
                return false;
            }

            function rgCommReceipts_OnBatchEditCellValueChanged(sender, args) {
                if (args.get_row().id.toString().indexOf("-") == -1) {
                    if (args.get_columnUniqueName() == "carrierPtyID" || args.get_columnUniqueName() == "docNum" || args.get_columnUniqueName() == "paymentType" || args.get_columnUniqueName() == "amount" || args.get_columnUniqueName() == "docDate" || args.get_columnUniqueName() == "receivedDate" || args.get_columnUniqueName() == "stmtDate") {
                        var dataItem = sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1];
                        var commRecHdrID = dataItem.getDataKeyValue("commRecHdrID");
                        var oldDocNum = dataItem.getDataKeyValue("docNum");
                        var oldPaymentType = dataItem.getDataKeyValue("paymentType");
                        var oldAmount = dataItem.getDataKeyValue("amount");
                        var oldDocDate = "";
                        var oldRecDate = "";
                        var oldStmtDate = "";
                        var oldcarrierPtyID = dataItem.getDataKeyValue("carrierPtyID");
                        var carrierPtyID, docNum, paymentType, amount, docDate, recDate, stmtDate, commRecBchID;

                        if (dataItem.getDataKeyValue("docDate") != "")
                            oldDocDate = new Date(dataItem.getDataKeyValue("docDate")).format("MM-dd-yyyy");
                        if (dataItem.getDataKeyValue("receivedDate") != "")
                            oldRecDate = new Date(dataItem.getDataKeyValue("receivedDate")).format("MM-dd-yyyy");
                        if (dataItem.getDataKeyValue("stmtDate") != "")
                            oldStmtDate = new Date(dataItem.getDataKeyValue("stmtDate")).format("MM-dd-yyyy");

                        if (args.get_columnUniqueName() == "carrierPtyID") {
                            carrierPtyID = args.get_editorValue();
                            docNum = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "docNum"));
                            paymentType = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "paymentType"));
                            amount = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "amount"));
                            docDate = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "docDate"));
                            recDate = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "receivedDate"));
                            stmtDate = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "stmtDate"));
                        }
                        else if (args.get_columnUniqueName() == "docNum") {
                            carrierPtyID = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "carrierPtyID"));
                            docNum = args.get_editorValue();
                            paymentType = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "paymentType"));
                            amount = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "amount"));
                            docDate = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "docDate"));
                            recDate = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "receivedDate"));
                            stmtDate = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "stmtDate"));
                        }
                        else if (args.get_columnUniqueName() == "paymentType") {
                            carrierPtyID = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "carrierPtyID"));
                            docNum = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "docNum"));
                            paymentType = args.get_editorValue();
                            amount = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "amount"));
                            docDate = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "docDate"));
                            recDate = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "receivedDate"));
                            stmtDate = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "stmtDate"));
                        }
                        else if (args.get_columnUniqueName() == "amount") {
                            carrierPtyID = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "carrierPtyID"));
                            docNum = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "docNum"));
                            paymentType = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "paymentType"));
                            amount = args.get_editorValue();
                            docDate = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "docDate"));
                            recDate = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "receivedDate"));
                            stmtDate = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "stmtDate"));
                        }
                        else if (args.get_columnUniqueName() == "docDate") {
                            carrierPtyID = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "carrierPtyID"));
                            docNum = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "docNum"));
                            paymentType = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "paymentType"));
                            amount = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "amount"));
                            docDate = args.get_editorValue();
                            recDate = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "receivedDate"));
                            stmtDate = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "stmtDate"));
                        }
                        else if (args.get_columnUniqueName() == "receivedDate") {
                            carrierPtyID = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "carrierPtyID"));
                            docNum = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "docNum"));
                            paymentType = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "paymentType"));
                            amount = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "amount"));
                            docDate = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "docDate"));
                            recDate = args.get_editorValue();
                            stmtDate = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "stmtDate"));
                        }
                        else if (args.get_columnUniqueName() == "stmtDate") {
                            carrierPtyID = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "carrierPtyID"));
                            docNum = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "docNum"));
                            paymentType = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "paymentType"));
                            amount = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "amount"));
                            docDate = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "docDate"));
                            recDate = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "receivedDate"));
                            stmtDate = args.get_editorValue();
                        }
                        else {
                            return false;
                        }
                        var rlbCommReceipts = $find("<%= rlbCommReceipts.ClientID %>");
                        var matchItem = rlbCommReceipts.findItemByValue(commRecHdrID);
                        if (matchItem == null) {
                            var item = new Telerik.Web.UI.RadListBoxItem();
                            item.set_text(carrierPtyID + "|" + docNum + "|" + paymentType + "|" + amount + "|" + docDate + "|" + recDate + "|" + stmtDate);
                            item.set_value(commRecHdrID);
                            rlbCommReceipts.trackChanges();
                            rlbCommReceipts.get_items().add(item);
                            rlbCommReceipts.commitChanges();
                        }
                        else {
                            if (oldcarrierPtyID != carrierPtyID || oldDocNum != docNum || oldPaymentType != paymentType || oldAmount != amount || oldDocDate != docDate || oldRecDate != recDate || oldStmtDate != stmtDate) {
                                matchItem.set_text(carrierPtyID + "|" + docNum + "|" + paymentType + "|" + amount + "|" + docDate + "|" + recDate + "|" + stmtDate);
                            }
                            else {
                                rlbCommReceipts.trackChanges();
                                rlbCommReceipts.get_items().remove(matchItem);
                                rlbCommReceipts.commitChanges();
                            }
                        }
                    }
                }
            }

            function rgCommReceipts_OnRowDataBound(sender, args) {
                var commRecHdrID = args.get_dataItem()["commRecHdrID"];
                var partiesName = args.get_dataItem()["partiesName"];
                var docNum = args.get_dataItem()["docNum"];

                if (commRecHdrID != null) {
                    if (args.get_item().findElement("DelReceipt") != null) {
                        document.getElementById(args.get_item().findElement("DelReceipt").id).setAttribute("commRecHdrID", commRecHdrID);
                        document.getElementById(args.get_item().findElement("DelReceipt").id).setAttribute("partiesName", partiesName);
                        document.getElementById(args.get_item().findElement("DelReceipt").id).setAttribute("onclick", "javascript:return DeleteReceipt(this)");
                    }
                }
                if (args.get_item().findElement("imgbtnAttach") != null) {
                    args.get_item().findElement("imgbtnAttach").setAttribute("RowIndex", args.get_item().get_itemIndexHierarchical());
                    args.get_item().findElement("imgbtnAttach").setAttribute("commRecHdrID", commRecHdrID);
                }
                return false;
            }

            function DeleteReceipt(sender) {
                var rgCommReceitps = $find("<%= rgCommReceipts.ClientID %>");
                var commRecHdrID = sender.getAttribute("commRecHdrID");
                var carrier = sender.getAttribute("partiesName");
                if (commRecHdrID != "") {
                    if (rgCommReceitps.get_batchEditingManager().hasChanges(rgCommReceitps.get_masterTableView()) == false) {
                        if (confirm("Are you sure you want to delete - " + carrier + "?")) {
                            PageMethods.ManageCommReceipts("DELETE", "", commRecHdrID, ManageCommReceiptsSuccess, ManageCommReceiptsFailure);
                        }
                    }
                    else {
                        alert("Please save or cancel the changes");
                        return false;
                    }
                }
                return false;
            }

            function imgbtnAttach_OnClientClick(sender) {
                $find("<%= rgCommReceipts.ClientID %>").clearSelectedItems();
                $find("<%= rgCommReceipts.ClientID %>").get_masterTableView().get_dataItems()[sender.getAttribute("RowIndex")].set_selected(true);
                document.getElementById("<%= ucClientAttachments.ClientID %>_rwAttachment_C_hfAttWndTitle").value = "";
                document.getElementById("<%= ucClientAttachments.ClientID %>" + "_hfCurrentContextAttchmtId").value = "COMM_REC_HDR_ID"
                document.getElementById("<%= ucClientAttachments.ClientID %>" + "_hfComRecHdrId").value = sender.getAttribute("commRecHdrID");
                document.getElementById("<%= ucClientAttachments.ClientID %>" + "_hfShowHierarchy").value = "N";
                var grid_window = $find("<%= ucClientAttachments.ClientID %>_rwAttachment_C_rgAttachment");
                if (document.getElementById("<%= hfReqContext.ClientID %>").value != "View") {
                    $telerik.findElement(grid_window.get_element(), "AddNewRecordButton").style.display = "";
                    $telerik.findElement(grid_window.get_element(), "InitInsertButton").style.display = "";
                    grid_window.get_masterTableView().showColumn(9);
                    grid_window.get_masterTableView().showColumn(3);
                }
                else {
                    $telerik.findElement(grid_window.get_element(), "AddNewRecordButton").style.display = "none";
                    $telerik.findElement(grid_window.get_element(), "InitInsertButton").style.display = "none";
                    grid_window.get_masterTableView().hideColumn(9);
                    grid_window.get_masterTableView().hideColumn(3);
                }
                $find("<%= ucClientAttachments.ClientID %>_rwAttachment").show();
                GetBindAttachments();
                return false;
            }

            // Modified By Vignesh Babu.S.S on 04-24-2017 
            function cvParties_ClientValidationFunction(sender, args) {
                var rtbCarrierPtyID = $find(sender.id.replace("partiesName_cvParties", "carrierPtyID_rtbCarrierPtyID"));
                if (rtbCarrierPtyID.get_value() == "") {
                    args.IsValid = false;
                }
                else {
                    args.IsValid = true;
                }
            }

            // Added By Vignesh Babu.S.S on 04-17-2017 For Enhancement -- Begin
            function rbClearBatches_OnClientClicking(sender, args) {
                var grid = $find("<%= rgCommReceipts.ClientID %>");
                if (grid.get_batchEditingManager().hasChanges(grid.get_masterTableView())) {
                    alert("Please Save/Cancel the existing changes.")
                    return false;
                }
                $find("<%= ralpCommReceipt.ClientID %>").show("<%= tblCommissionReceipts.ClientID %>");
                document.getElementById("<%= imgAddReceipt.ClientID %>").style.display = "none";
                document.getElementById("<%= hfReceiptBatID.ClientID %>").value = "";
                $find("<%= rbSave.ClientID %>").set_text("Save");
                document.getElementById("<%= rbDelete.ClientID %>").style.display = "none";

                $find("<%= rdpDate.ClientID %>").set_selectedDate("");
                $find("<%= rtbDesc.ClientID %>").set_value("");
                wsBackStage.GetServerCurrentDate(function GetServerCurrentDateSuccess(retDate) {
                    $find("<%= rdpGlDate.ClientID %>").set_selectedDate(retDate);
                }, function GetServerCurrentDateFailure(retVal) {
                    alert(retVal.get_message());
                });
                $find("<%= rcbGLAccount.ClientID %>").clearSelection();
                $find("<%= rtbBankDesc.ClientID %>").set_value("");
                var BankCombo = $find("<%= rcbGLAccount.ClientID %>");
                $find("<%= ralpCommReceipt.ClientID %>").hide("<%= tblCommissionReceipts.ClientID %>");
                BindEmptyBatchHdrs();
                clearFilterReceipt();
                defaultBankComboBox();
                return false;
            }

            // Added By Vignesh Babu.S.S on 04-24-2017 -- Begin
            function GetAddedRecordCount() {
                var count = 0;
                var totItemCount = $find("<%= rgCommReceipts.ClientID %>").get_masterTableView().get_dataItems().length;
                for (itemIndex = 0; itemIndex < totItemCount; itemIndex++) {
                    if ($find("<%= rgCommReceipts.ClientID %>").get_masterTableView().get_dataItems()[itemIndex].get_itemIndexHierarchical() < 0)
                        count++;
                    else
                        break;
                }
                return count;
            }

            function GetSelectedItem() {
                var masterTableView = $find("<%= rgCommReceipts.ClientID %>").get_masterTableView();
                var currentRecIndex = $find("<%= rgCommReceipts.ClientID %>").get_batchEditingManager().get_currentlyEditedRow().id.split("__")[1];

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

            function rcbParties_onkeyDown(sender, eve) {
                if (eve.keyCode == '<%= Resources.ShortCutKeys.CopyField %>') {
                    eve.preventDefault();
                    var masterTableView = $find("<%= rgCommReceipts.ClientID %>").get_masterTableView();
                    var carrier = "";
                    var lblGrpName = "";
                    var rtbCarrierPtyID = "";
                    if (GetSelectedItem() == false)
                        return false;

                    if (selectedItem.get_itemIndexHierarchical() < 0) {
                        carrier = masterTableView.getCellByColumnUniqueName(selectedItem, "partiesName").children[0].innerHTML;
                        rtbCarrierPtyID = masterTableView.getCellByColumnUniqueName(selectedItem, "carrierPtyID").children[0].innerHTML;
                        lblGrpName = masterTableView.getCellByColumnUniqueName(selectedItem, "PartiesNum").children[0].innerHTML;
                    }
                    else {
                        carrier = masterTableView.getCellByColumnUniqueName(selectedItem, "partiesName").children[0].innerHTML;
                        rtbCarrierPtyID = masterTableView.getCellByColumnUniqueName(selectedItem, "carrierPtyID").children[0].innerHTML;
                        lblGrpName = masterTableView.getCellByColumnUniqueName(selectedItem, "PartiesNum").children[0].innerHTML;
                    }
                    sender.control.get_items().clear();
                    sender.control.clearSelection();
                    sender.control.set_text(carrier.trim());
                    sender.control.set_value(masterTableView.getCellByColumnUniqueName(selectedItem, "carrierPtyID").children[0].innerHTML.trim());
                    $find(sender.control.get_id().replace("partiesName_rcbParties", "carrierPtyID_rtbCarrierPtyID")).set_value(rtbCarrierPtyID.trim());
                    document.getElementById(sender.control.get_id().replace("partiesName_rcbParties", "PartiesNum_lblGrpName")).innerHTML = lblGrpName.trim();
                }
            }


            function rtbDocumentNumber_onkeyDown(sender, eve) {
                if (eve.keyCode == '<%= Resources.ShortCutKeys.CopyField %>') {
                    eve.preventDefault();
                    var masterTableView = $find("<%= rgCommReceipts.ClientID %>").get_masterTableView();
                    var docNum = "";

                    if (GetSelectedItem() == false)
                        return false;

                    if (selectedItem.get_itemIndexHierarchical() < 0)
                        docNum = masterTableView.getCellByColumnUniqueName(selectedItem, "docNum").children[0].innerHTML;
                    else
                        docNum = masterTableView.getCellByColumnUniqueName(selectedItem, "docNum").children[0].innerHTML;
                    sender.control.set_value(docNum.trim());

                }
            }

            function rcbEPaymentType_onkeyDown(sender, eve) {
                if (eve.keyCode == '<%= Resources.ShortCutKeys.CopyField %>') {
                    eve.preventDefault();
                    var masterTableView = $find("<%= rgCommReceipts.ClientID %>").get_masterTableView();
                    var pay_type;

                    if (GetSelectedItem() == false)
                        return false;

                    if (selectedItem.get_itemIndexHierarchical() < 0)
                        pay_type = masterTableView.getCellByColumnUniqueName(selectedItem, "paymentType").children[0].innerHTML;
                    else
                        pay_type = masterTableView.getCellByColumnUniqueName(selectedItem, "paymentType").children[0].innerHTML;

                    sender.control.findItemByValue(pay_type.trim()).select();
                }
            }


            function rntbAmount_onkeyDown(sender, eve) {
                if (eve.keyCode == '<%= Resources.ShortCutKeys.CopyField %>') {
                    eve.preventDefault();
                    var masterTableView = $find("<%= rgCommReceipts.ClientID %>").get_masterTableView();
                    var amount = "";

                    if (GetSelectedItem() == false)
                        return false;

                    if (selectedItem.get_itemIndexHierarchical() < 0)
                        amount = masterTableView.getCellByColumnUniqueName(selectedItem, "amount").children[0].innerHTML;
                    else
                        amount = masterTableView.getCellByColumnUniqueName(selectedItem, "amount").children[0].innerHTML;
                    sender.control.set_value(amount.trim());
                }
            }

            function rdpdocdate_onkeyDown(sender, eve) {
                if (eve.keyCode == '<%= Resources.ShortCutKeys.CopyField %>') {
                    eve.preventDefault();
                    var masterTableView = $find("<%= rgCommReceipts.ClientID %>").get_masterTableView();
                    var docDate = "";

                    if (GetSelectedItem() == false)
                        return false;

                    if (selectedItem.get_itemIndexHierarchical() < 0)
                        docDate = masterTableView.getCellByColumnUniqueName(selectedItem, "docDate").children[0].innerHTML;
                    else
                        docDate = masterTableView.getCellByColumnUniqueName(selectedItem, "docDate").children[0].innerHTML;
                    sender.control.set_selectedDate(new Date(docDate.trim()));
                }
            }

            function rdprecdate_onkeyDown(sender, eve) {
                if (eve.keyCode == '<%= Resources.ShortCutKeys.CopyField %>') {
                    eve.preventDefault();
                    var masterTableView = $find("<%= rgCommReceipts.ClientID %>").get_masterTableView();
                    var receDate = "";

                    if (GetSelectedItem() == false)
                        return false;

                    if (selectedItem.get_itemIndexHierarchical() < 0)
                        receDate = masterTableView.getCellByColumnUniqueName(selectedItem, "receivedDate").children[0].innerHTML;
                    else
                        receDate = masterTableView.getCellByColumnUniqueName(selectedItem, "receivedDate").children[0].innerHTML;
                    sender.control.set_selectedDate(new Date(receDate.trim()));
                }
            }

            function rdpstmtdate_onkeyDown(sender, eve) {
                if (eve.keyCode == '<%= Resources.ShortCutKeys.CopyField %>') {
                    eve.preventDefault();
                    var masterTableView = $find("<%= rgCommReceipts.ClientID %>").get_masterTableView();
                    var stmtDate = "";

                    if (GetSelectedItem() == false)
                        return false;

                    if (selectedItem.get_itemIndexHierarchical() < 0)
                        stmtDate = masterTableView.getCellByColumnUniqueName(selectedItem, "stmtDate").children[0].innerHTML;
                    else
                        stmtDate = masterTableView.getCellByColumnUniqueName(selectedItem, "stmtDate").children[0].innerHTML;
                    sender.control.set_selectedDate(new Date(stmtDate.trim()));
                }
            }

            function defaultBankComboBox() {
                var BankCombo = $find("<%= rcbGLAccount.ClientID %>");
                if (BankCombo != null) {
                    $find("<%= ralpCommReceipt.ClientID %>").show("<%= tblCommissionReceipt.ClientID %>");
                    BankCombo.set_text("10000");
                    bankComboLoadFlag = "Y";
                    BankCombo.requestItems();
                }

            }
            function imgHotKeys_OnMouseOver(sender, args) {
                var grid = sender.id.split("_")[0];
                var radToolTip = $find("<%= ucHotKeys.ClientID %>" + "_rtHotKey");
                radToolTip.show();
                $telerik.findControl(document, "rtHotKey").set_targetControlID(sender.id);
                if (grid == "rgCommReceipts") {
                    ShowHideHotKeys('N', 'Y', 'Y', 'Y', 'N', 'N', 'N');
                }
            }
            // Added By Vignesh Babu.S.S on 04-24-2017 -- End


            // Added By Vignesh Babu.S.S on 04-18-2017
            function rcbGLAccount_OnClientItemsRequesting(sender, args) {
                args.get_context()["matchStr"] = sender.get_text();
            }

            // Added By Vignesh Babu.S.S on 04-18-2017
                function rgCommReceipts_onkeyDown(sender, eve) {
                    // For F6 ShortCut
                    if (document.getElementById("<%= hfReqContext.ClientID %>").value != "View") {
                        if (eve.keyCode == '<%= Resources.ShortCutKeys.AddNewRecord %>') {
                            eve.preventDefault();
                            if (document.getElementById("<%= hfReceiptBatID.ClientID %>").value == "") {
                                alert("Please select/create a Receipt Batch");
                                return false;
                            }
                            else {
                                if (docNumValProgFlag == "N" && document.getElementById("<%= hfReceiptBatID.ClientID %>").value != "") {
                                    var commReciptGrid = $find("<%= rgCommReceipts.ClientID %>");
                                    commReciptGrid.clearSelectedItems();
                                    commReciptGrid.ClientSettings.AllowRowSelect = false;
                                    commReciptGrid.get_batchEditingManager().addNewRecord(commReciptGrid.get_masterTableView());
                                }
                            }
                            rgCommReceipts_OnGridCreated();
                        }
                        // For F4 ShortCut
                        else if (eve.keyCode == '<%= Resources.ShortCutKeys.CopyAllField %>') {
                            eve.preventDefault();
                            var rgCommReceipts = $find("<%= rgCommReceipts.ClientID %>");
                            rgCommReceipts.get_batchEditingManager()._tryClosedEdits;
                            if (rgCommReceipts.get_masterTableView().get_selectedItems().length == 0) {
                                alert("Please select a record to copy");
                                return false;
                            }
                            if ($find("rgCommReceipts").get_batchEditingManager().get_currentlyEditedRow() != null && f4KeyPressedFlag == "Y") {    //If f4 pressed when already f4 added record is open, validate and allow add.
                                if ($find("rgCommReceipts").get_batchEditingManager().get_currentlyEditedRow().id.toString().split("__")[1] < 0) {
                                    f4AddRecAfterValidation = "Y";
                                    var grid = $find("<%= rgCommReceipts.ClientID %>");
                                    var currentEditedRow = $find("rgCommReceipts").get_batchEditingManager().get_currentlyEditedRow();
                                    var pty_id = $telerik.findControl(currentEditedRow, "rtbCarrierPtyID").get_value();
                                    var doc_num = $telerik.findControl(currentEditedRow, "rtbDocumentNumber").get_textBoxValue();
                                    var amt = $telerik.findControl(currentEditedRow, "rntbAmount").get_textBoxValue().replace(/,/g, "");

                                    if (pty_id == "" || doc_num == "" || amt == "") {
                                        return false;
                                    }

                                    docNumValProgFlag = "Y";

                                    var itemIndex = currentEditedRow.id.split("__")[1];
                                    var valRet = validateDocNumClient(pty_id, amt, doc_num, itemIndex);

                                    if (valRet != "SUCCESS") {
                                        alert("This receipt is a duplicate entry.  Please verify");
                                        setTimeout($telerik.findControl($find("rgCommReceipts").get_batchEditingManager().get_currentlyEditedRow(), "rtbDocumentNumber").set_value(""), 100);
                                        docNumValProgFlag = "N";
                                        f4AddRecAfterValidation = "N";
                                        actionAfterValidation = "No";
                                    }
                                    else
                                        PageMethods.ValidateAmount("", amt, doc_num, pty_id, itemIndex, validateDocNumSuccess, validateDocNumFailure);
                                    return false;
                                }
                            }

                            var focusedControl = "";
                            if (document.activeElement.className.indexOf("riTextBox") != -1)
                                focusedControl = document.activeElement.id.toString();

                            if (docNumValProgFlag == "N" && focusedControl.indexOf("rntbAmount") == -1 && focusedControl.indexOf("rtbDocumentNumber") == -1) {  //If f4 is pressed in doc num or amount field fire validation and add record in success
                                populateAllRec = "Y";
                                rgCommReceipts.get_masterTableView().fireCommand("InitInsert", "");
                                populateAllRec = "N";
                            }
                            else {
                                f4AddRecAfterValidation = "Y";
                            }

                            if (focusedControl.indexOf("rntbAmount") != -1 || focusedControl.indexOf("rtbDocumentNumber") != -1) {
                                onBlurCustomFired = "Y";
                                $find(focusedControl).blur();
                            }
                            f4KeyPressedFlag = "Y";
                        }
                    }
                }

            </script>
        </telerik:RadScriptBlock>
        <telerik:RadScriptBlock ID="rsbApply" runat="server">
            <script type="text/javascript">
                var browserWinHeight, CommRecXml = "", alertFlag = "YES", findClicked = "NO", setFocusInGroupItem = "Y";

                // Modified By Vignesh Babu.S.S on 04-21-2017
                function rgOpenReceivable_OnKeyDown(sender, e) {
                    if (document.getElementById("<%= hfReqContext.ClientID %>").value != "View") {
                        if (e.ctrlKey) {
                            if (e.keyCode == 83) {
                                e.preventDefault();
                                if (document.activeElement.className == "RadInputMgr RadInputMgr_WebBlue RadInput_Focused_WebBlue")
                                    document.activeElement.blur();
                                imgSaveCommChanges_OnClientClick('');
                                return false;
                            }
                        }
                    }
                    if (e.keyCode == 118) {
                        e.preventDefault();
                        setFocusInGroupItem = "N";
                        ClearFilter();
                        return false;
                    }
                }

                function ReceiptTextBoxKeyPress(sender, event) {
                    if (event.get_keyCode() == 13 || event.get_keyCode() == 10) {
                        sender.set_value(sender.get_textBoxValue());
                        if (sender.value != "") {
                            findClicked = "YES";
                            $find("<%= rbOpenReceipt.ClientID %>").click();
                            sender.focus();
                        }
                        else {
                            EmptyOpenReceipt();
                            sender.focus();
                        }
                        event.set_cancel(true);
                    }
                }

                function EmptyOpenReceipt() {
                    $find("<%= rgOpenReceipts.ClientID %>").get_masterTableView().set_virtualItemCount(0);
                $find("<%=rgOpenReceipts.ClientID %>").get_masterTableView().set_dataSource(new Array());
                $find("<%=rgOpenReceipts.ClientID %>").get_masterTableView().dataBind();
                $find("<%= rwOpenReceipts.ClientID %>").set_height(230);
                $find("<%= rdpBatchdate.ClientID%>").get_dateInput().focus();
            }

            function CheckChangeExists() {
                var item;
                var IsChangesExists = false;
                var gridCount = $find("rgOpenReceivable").get_masterTableView().get_dataItems().length;
                for (item = 0; item < gridCount; item++) {
                    if (($telerik.findElement($find("rgOpenReceivable").get_masterTableView().get_dataItems()[item].get_element(), "txtPremAmt").style.backgroundColor == "rgb(255, 106, 106)")
                    || ($telerik.findElement($find("rgOpenReceivable").get_masterTableView().get_dataItems()[item].get_element(), "txtPremAmt").style.backgroundColor == "rgb(128, 255, 128)")
                    || ($telerik.findElement($find("rgOpenReceivable").get_masterTableView().get_dataItems()[item].get_element(), "txtActualComm").style.backgroundColor == "rgb(255, 106, 106)")
                    || ($telerik.findElement($find("rgOpenReceivable").get_masterTableView().get_dataItems()[item].get_element(), "txtActualComm").style.backgroundColor == "rgb(128, 255, 128)")) {

                        IsChangesExists = true;
                        break;
                    }
                }
                return IsChangesExists;
            }

            function ibApplySearchReceipts_OnClientClick(sender) {
                var IsChangesExists = CheckChangeExists();
                if (IsChangesExists == true) {
                    alert("Save or Cancel the existing changes.");
                    return false;
                }
                if (findClicked != "YES") {
                    $find("<%= rdpBatchdate.ClientID%>").set_selectedDate("");
                    $find("<%= rtbPartyName.ClientID%>").set_value("");
                    $find("<%= rtbDocumentNum.ClientID%>").set_value("");
                    $find("<%= rtbSearchchAmount.ClientID%>").set_value("");
                    document.getElementById("<%= cbUnAppliedAmount.ClientID %>").checked = false;

                    $find("<%=rwOpenReceipts.ClientID %>").show();

                    EmptyOpenReceipt();
                    rgOpenReceipts_OnGridCreated($find("<%= rgOpenReceipts.ClientID %>"), '');
                }
                if (findClicked == "YES")
                    $find("<%= rbOpenReceipt.ClientID %>").click();
                return false;
            }

            function rwOpenReceipts_OnClientBeforeShow(sender, args) {
                findClicked = "NO";
            }

            function rwOpenReceipts_OnClientBeforeClose(sender, args) {
                findClicked = "NO";
            }

            function rgOpenReceipts_OnGridCreated(sender, args) {
                if ($find("<%= rgOpenReceipts.ClientID %>") != null) {
                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                    var decideHeight = 280;
                    if (decideHeight > dataHeight)
                        scrollArea.style.height = dataHeight + 17 + "px";
                    else
                        scrollArea.style.height = decideHeight + "px";
                }
            }

            function rgOpenReceipts_OnCommand(sender, args) {
                BindCommOpenReceiptBatches()
                args.set_cancel(true);
            }

            function rgOpenReceipt_OnRowSelected(sender, args) {
                var MasterTable = sender.get_masterTableView();
                document.getElementById("<%= hfAppComRecHdrID.ClientID  %>").value = MasterTable.get_selectedItems()[0].getDataKeyValue("comm_rec_hdr_id");
                document.getElementById("<%= hfAppPtyID.ClientID  %>").value = MasterTable.get_selectedItems()[0].getDataKeyValue("PtyID");
                document.getElementById("<%= hfStmtDate.ClientID  %>").value = MasterTable.get_selectedItems()[0].getDataKeyValue("Stmtdate");
                $find("<%= rcbCommApplyCarrier.ClientID %>").set_text(MasterTable.get_selectedItems()[0].getDataKeyValue("Name"));
                $find("<%= rtbDocNumber.ClientID %>").set_value(MasterTable.get_selectedItems()[0].getDataKeyValue("docNum"));
                $find("<%= rtbAmount.ClientID %>").set_value(MasterTable.get_selectedItems()[0].getDataKeyValue("Amount"));
                $find("<%= rtbUnapp.ClientID %>").set_value(MasterTable.get_selectedItems()[0].getDataKeyValue("UnAppl"));
                $find("<%= rdpStmtDate.ClientID %>").set_selectedDate(new Date(MasterTable.get_selectedItems()[0].getDataKeyValue("Stmtdate")));
                $find("<%= rdpRcddate.ClientID %>").set_selectedDate(new Date(MasterTable.get_selectedItems()[0].getDataKeyValue("received_date")));
                $find("<%= rtbPayType.ClientID %>").set_value(MasterTable.get_selectedItems()[0].getDataKeyValue("payment_type"));
                $find("<%= rdpDocDate.ClientID %>").set_selectedDate(new Date(MasterTable.get_selectedItems()[0].getDataKeyValue("document_date")));
                $find("<%= rtbCarrName.ClientID %>").set_value(MasterTable.get_selectedItems()[0].getDataKeyValue("PtyNum"));
                $find("<%=rwOpenReceipts.ClientID %>").close();
                ClearFilter();
            }

            function rbOpenRecFind_OnClientClicked(sender, args) {
                BindCommOpenReceiptBatches();
            }

            function BindCommOpenReceiptBatches() {
                $find("<%=ralpCommReceipt.ClientID %>").show("<%=rgOpenReceipts.ClientID %>");
                var filterCond = "";
                var masterTableView = $find("<%= rgOpenReceipts.ClientID%>").get_masterTableView();
                if ($find("<%= rdpBatchdate.ClientID%>").get_selectedDate() != null) {
                    filterCond = filterCond + " AND rec_bch_date  = '" + $find("<%= rdpBatchdate.ClientID %>").get_selectedDate().format("dd-MMM-yyyy") + "' ";
                }

                if ($find("<%= rtbPartyName.ClientID%>").get_value() != "") {
                    filterCond = filterCond + " AND name like '" + "%" + $find("<%= rtbPartyName.ClientID %>").get_value() + "%'";
                }

                if ($find("<%= rtbDocumentNum.ClientID%>").get_value() != "") {
                    filterCond = filterCond + " AND doc_num like '" + $find("<%= rtbDocumentNum.ClientID %>").get_value() + "%'";
                }

                if ($find("<%= rtbSearchchAmount.ClientID%>").get_value() != "") {
                    filterCond = filterCond + " AND amount   = '" + $find("<%= rtbSearchchAmount.ClientID %>").get_value() + "' ";
                }

                if (document.getElementById("<%= cbUnAppliedAmount.ClientID %>").checked == false) {
                    filterCond = filterCond + " AND unapplied_amt   <> 0";
                }
                PageMethods.GetCommissionOpenReceipts(masterTableView.get_currentPageIndex(), masterTableView.get_pageSize(), masterTableView.get_sortExpressions().toString(), filterCond, GetCommOpenReceiptsSuccess, GetCommOpenReceiptsFailure);
            }

            function GetCommOpenReceiptsSuccess(CommOpenReceipts) {
                findClicked = "NO";
                var rgOpenReceipts = $find("<%= rgOpenReceipts.ClientID %>").get_masterTableView();

                if (CommOpenReceipts.length > 0) {

                    if (CommOpenReceipts[0].ErrMsg == "SUCCESS") {
                        rgOpenReceipts.set_virtualItemCount(CommOpenReceipts[0].RowCount);
                        rgOpenReceipts.set_dataSource(CommOpenReceipts)
                        rgOpenReceipts.dataBind();
                        $find("<%= ralpCommReceipt.ClientID %>").hide("<%= rgOpenReceipts.ClientID %>");
                        rgOpenReceipts.clearSelectedItems();
                    }
                    else {
                        alert(CommOpenReceipts[0].ErrMsg);
                        $find("<%= ralpCommReceipt.ClientID %>").hide("<%= rgOpenReceipts.ClientID %>");
                    }
                }
                else {
                    EmptyOpenReceipt();
                    $find("<%= ralpCommReceipt.ClientID %>").hide("<%= rgOpenReceipts.ClientID %>");
                }
                rgOpenReceipts_OnGridCreated($find("<%= rgOpenReceipts.ClientID %>"), '');
                $find("<%= rwOpenReceipts.ClientID %>").set_height(document.getElementById("<%= tblCommOpenRec.ClientID %>").clientHeight + 80);
                $find("<%= ralpCommReceipt.ClientID %>").hide("<%= rgOpenReceipts.ClientID %>");
            }

            function GetCommOpenReceiptsFailure(result) {
                $find("<%= ralpCommReceipt.ClientID %>").hide("<%= rgOpenReceipts.ClientID %>");
                alert(result.get_message());
            }

                function rtsCommReceipt_OnClientTabSelected(sender, args) {
                    var SelTab = sender.get_selectedTab().get_value();
                    if (SelTab == "Apply") {
                        if (document.getElementById("<%= hfAppComRecHdrID.ClientID  %>").value == "") {
                            BindrgOpenReceivableEmptyGrid();
                        }
                        else {
                            BindrgOpenReceivable();
                        }
                    }
                    else if (SelTab == "Receivables") {
                        if (($find("<%= ucCommGroupForGrid.ClientID%>_rcbCommGroups").get_value() == "") && ($find("<%= rtbRecePolicyNumber.ClientID %>").get_value() == "")) {
                            BindEmptyReceiptsReceivables();
                            BindEmptyCommReceiptsRecTrans();
                            var rgRecTrans = $find("<%= rgRecTrans.ClientID %>");
                            rgRecTrans.get_masterTableView().hideFilterItem();
                            $telerik.findElement(rgRecTrans.get_element(), "lnkRecTransClearFilter").style.display = "none";
                            return false;
                        }
                        else {
                            $find("<%= rgReceivableQuery.ClientID%>").get_masterTableView().clearSelectedItems();
                            BindCommReceiptsReceivables();
                        }
                    }
                    else if (SelTab == "Query") {
                        BindCommReciptsQuery();
                        var rgAppliedReceivables = $find("<%= rgAppliedReceivables.ClientID %>");
                        rgAppliedReceivables.get_masterTableView().hideFilterItem();
                        $telerik.findElement(rgAppliedReceivables.get_element(), "lnkShowHideFilterApplied").innerHTML = "Show Filter";
                        $telerik.findElement(rgAppliedReceivables.get_element(), "lnkClearFilterApplied").style.display = "none";
                        $telerik.findElement(rgAppliedReceivables.get_element(), "tdAppRecClearFilter").style.display = "none";
                    }
                }

    function rtsCommReceipt_OnClientTabSelecting(sender, args) {
        if (sender.get_selectedTab().get_value() == "Apply") {
            var IsChangesExists = CheckChangeExists();
            if (IsChangesExists == true) {
                alert("Save or Cancel the existing changes.");
                args.set_cancel(true);
            }
        }
        if (sender.get_selectedTab().get_value() == "Receipts") {
            var grid = $find("<%= rgCommReceipts.ClientID %>");
            if (grid.get_batchEditingManager().hasChanges(grid.get_masterTableView())) {
                alert("Please Save/Cancel the existing changes.")
                args.set_cancel(true);
                return false;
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

    function BindrgOpenReceivableEmptyGrid() {
        var rgOpenReceivable = $find("<%= rgOpenReceivable.ClientID %>").get_masterTableView();
        rgOpenReceivable.clearSelectedItems();
        rgOpenReceivable.set_virtualItemCount(0);
        rgOpenReceivable.set_dataSource(new Array());
        rgOpenReceivable.dataBind();
        rgOpenReceivable_OnGridCreated($find("<%= rgOpenReceivable.ClientID %>"), '');
            }

            function rcbCommApplyCarrier_OnClientItemsRequesting(sender, args) {
                args.get_context()["matchStr"] = sender.get_text();
            }

            // Modified By Vignesh Babu.S.S on 04-17-2017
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
                if (bankComboLoadFlag == "Y") {
                    sender.findItemByText("10000").select();
                    $find(sender.get_id().replace("rcbGLAccount", "rtbBankDesc")).set_value(sender.get_selectedItem().get_attributes().getAttribute("Description"));
                    bankComboLoadFlag = "N";
                    setTimeout(function () { $find("<%= rdpDate.ClientID %>_dateInput").focus() }, 200);
                    $find("<%= ralpCommReceipt.ClientID %>").hide("<%= tblCommissionReceipt.ClientID %>");
                }
            }

            function rcbCommApplyCarrier_OnClientDropDownOpening(sender, args) {
                var IsChangesExists = CheckChangeExists();
                if (IsChangesExists == true) {
                    alert("Save or Cancel the existing changes.");
                    args.set_cancel(true);
                    return false;
                }
            }

            function rcbCommApplyCarrier_OnClientSelectedIndexChanged(sender, args) {
                if (sender.get_value() != "") {
                    document.getElementById("<%= hfAppComRecHdrID.ClientID  %>").value = sender.get_value();
                    document.getElementById("<%= hfAppPtyID.ClientID  %>").value = args.get_item().get_attributes().getAttribute("PtyID");
                    document.getElementById("<%= hfStmtDate.ClientID  %>").value = args.get_item().get_attributes().getAttribute("Stmtdate");
                    $find("<%= rtbDocNumber.ClientID %>").set_value(sender.get_selectedItem().get_attributes().getAttribute("docNum"));
                    $find("<%= rtbAmount.ClientID %>").set_value(sender.get_selectedItem().get_attributes().getAttribute("Amt"));
                    $find("<%= rtbUnapp.ClientID %>").set_value(sender.get_selectedItem().get_attributes().getAttribute("UnApplAmt"));
                    $find("<%= rdpStmtDate.ClientID %>").set_selectedDate(new Date(sender.get_selectedItem().get_attributes().getAttribute("Stmtdate")));
                    $find("<%= rdpRcddate.ClientID %>").set_selectedDate(new Date(sender.get_selectedItem().get_attributes().getAttribute("received_date")));
                    $find("<%= rtbPayType.ClientID %>").set_value(sender.get_selectedItem().get_attributes().getAttribute("payment_type"));
                    $find("<%= rdpDocDate.ClientID %>").set_selectedDate(new Date(sender.get_selectedItem().get_attributes().getAttribute("document_date")));
                    $find("<%= rtbCarrName.ClientID %>").set_value(sender.get_selectedItem().get_attributes().getAttribute("PtyNum"));
                    ClearFilter();
                }
            }

            function rcbCommApplyCarrier_OnClientDropDownClosed(sender, args) {
                if (sender.get_value() == "") {
                    document.getElementById("<%= hfAppComRecHdrID.ClientID  %>").value = "";
                    document.getElementById("<%= hfAppPtyID.ClientID  %>").value = "";
                    document.getElementById("<%= hfStmtDate.ClientID  %>").value = "";
                    $find("<%= rtbDocNumber.ClientID %>").set_value("");
                    $find("<%= rtbAmount.ClientID %>").set_value("");
                    $find("<%= rtbUnapp.ClientID %>").set_value("");
                    $find("<%= rdpStmtDate.ClientID %>").set_selectedDate(null);
                    $find("<%= rdpRcddate.ClientID %>").set_selectedDate(null);
                    $find("<%= rtbPayType.ClientID %>").set_value("");
                    $find("<%= rdpDocDate.ClientID %>").set_selectedDate(null);
                    $find("<%= rtbCarrName.ClientID %>").set_value("");
                    ClearFilter();
                }
            }

            function imgCancelCommChanges_OnClientClick(sender) {
                var IsChangesExists = CheckChangeExists();
                if (IsChangesExists) {
                    if (!confirm("Are you sure you want to Discard this Changes?")) {
                        return false;
                    }
                    else {
                        BindUnappAmt();
                        BindrgOpenReceivable();
                    }
                }
                else {
                    alert("No changes has been made.");
                }
                return false;
            }

            // Modified By Vignesh Babu.S.S on 04-25-2017
            function rgOpenReceivable_OnGridCreated(sender, args) {
                if ($find("<%= rgOpenReceivable.ClientID %>") != null) {
                    var scrollArea = $find("<%= rgOpenReceivable.ClientID %>").GridDataDiv;
                    var decideHt = browserWinHeight - 340;

                    if (scrollArea != null) {
                        var dataHeight = $find("<%= rgOpenReceivable.ClientID %>").get_masterTableView().get_element().clientHeight;
                        if (decideHt > dataHeight) {
                            scrollArea.style.height = dataHeight + 17 + "px";
                        }

                        else {
                            scrollArea.style.height = decideHt + "px";
                        }
                    }
                }
            }

            function imgSaveCommChanges_OnClientClick(sender) {
                var item;
                var IsChangesExists = false;
                var l_appliedAmtXML = "", txtPremAmt = "", txtActualComm = "", oldPremAmt = "", oldActualComm = "", oldActualHeadCount = "", comm_rcv_id = "";
                var rgOpenReceivable = $find("rgOpenReceivable").get_masterTableView();
                for (item = 0; item < rgOpenReceivable.get_dataItems().length; item++) {
                    txtPremAmt = $telerik.findElement(rgOpenReceivable.get_dataItems()[item].get_element(), "txtPremAmt").value.replace(/,/g, "");
                    txtActualComm = $telerik.findElement(rgOpenReceivable.get_dataItems()[item].get_element(), "txtActualComm").value.replace(/,/g, "");
                    oldPremAmt = rgOpenReceivable.get_dataItems()[item].getDataKeyValue("actual_premium_amount").replace(/,/g, "");
                    oldActualComm = rgOpenReceivable.get_dataItems()[item].getDataKeyValue("actual_comm_amount").replace(/,/g, "");
                    comm_rcv_id = rgOpenReceivable.get_dataItems()[item].getDataKeyValue("comm_rcv_id");
                    if (txtPremAmt == "") {
                        txtPremAmt = "0";
                    }
                    if (txtActualComm == "") {
                        txtActualComm = "0";
                    }

                    if (oldPremAmt != txtPremAmt || oldActualComm != txtActualComm) {
                        l_appliedAmtXML = l_appliedAmtXML + "<comm_rcv><comm_rcv_id>" + comm_rcv_id + "</comm_rcv_id><actual_comm_amt>" + txtActualComm + "</actual_comm_amt><actual_prem_amt>" +
                                                           txtPremAmt + "</actual_prem_amt></comm_rcv>"
                        IsChangesExists = true;
                    }

                }
                if (IsChangesExists == true) {
                    $find('<%= ralpCommReceipt.ClientID %>').show('<%= tblCommissionReceipt.ClientID %>');
                    PageMethods.SaveReceivables("<comm_rcvs>" + l_appliedAmtXML + "</comm_rcvs>", document.getElementById("<%= hfAppComRecHdrID.ClientID  %>").value, GetSaveReceivablesSuccess, GetSaveReceivablesFailure);
                }
                else {
                    alert("No changes has been made.");
                }
                return false;
            }
            function GetSaveReceivablesSuccess(result) {
                if (result == "SUCCESS") {
                    BindUnappAmt();
                    BindrgOpenReceivable();
                }
                else {
                    alert(result);
                }
                $find('<%= ralpCommReceipt.ClientID %>').hide('<%= tblCommissionReceipt.ClientID %>');
            }

            function BindUnappAmt() {
                PageMethods.GetUnappAmt(document.getElementById("<%= hfAppComRecHdrID.ClientID  %>").value, function GetUnAppAmtSuccess(result) {
                    if (result.split("|")[0] == "SUCCESS") {
                        $find("<%= rtbUnapp.ClientID %>").set_value(result.split("|")[1])
                    }
                    else {
                        alert(result);
                    }
                }, function GetUnAppAmtFailure(result) {
                    alert(result.get_message());
                });
            }


            function GetSaveReceivablesFailure(result) {
                alert(result.get_message());
                $find('<%= ralpCommReceipt.ClientID %>').hide('<%= tblCommissionReceipt.ClientID %>');
            }

            // Modified By Vignesh Babu.S.S on 04-21-2017
            function OpenRecClearFilter_OnClientClick(sender) {
                var IsChangesExists = CheckChangeExists();
                if (IsChangesExists == true) {
                    alert("Save or Cancel the existing changes.");
                    return false;
                }
                else {
                    setFocusInGroupItem = "N";
                    ClearFilter();
                    return false;
                }
            }

            function ClearFilter() {
                var rgOpenReceivable = $find("<%= rgOpenReceivable.ClientID %>");
                var filterRow = $telerik.$(rgOpenReceivable.get_element()).find(".rgFilterRow");

                $telerik.findElement(filterRow[0], "grp_name").value = "";
                $telerik.findElement(filterRow[0], "policy_number").value = "";
                $telerik.findElement(filterRow[0], "plan_type").value = "";
                $telerik.findElement(filterRow[0], "start_date").value = "";
                $telerik.findElement(filterRow[0], "actual_premium_amount").value = "";
                $telerik.findElement(filterRow[0], "actual_comm_amount").value = "";
                $telerik.findElement(filterRow[0], "end_date").value = "";
                $telerik.findElement(filterRow[0], "plan_typ_desc").value = "";
                $telerik.findElement(filterRow[0], "proj_premium_amount").value = "";
                $telerik.findElement(filterRow[0], "proj_headcount").value = "";
                $telerik.findElement(filterRow[0], "proj_comm_percent").value = "";
                $telerik.findElement(filterRow[0], "proj_comm_amount").value = "";
                var rcbauto = $telerik.findControl(filterRow[0], "rcbauto")
                if (rcbauto.get_value() != "All") {
                    rcbauto.findItemByText("All").select();
                }
                $telerik.findElement(filterRow[0], "agent_name").value = "";
                $telerik.findElement(filterRow[0], "reg_agent_name").value = "";
                rgOpenReceivable.get_masterTableView().get_filterExpressions().clear();
                $telerik.findElement(filterRow[0], "grp_name").focus();
                //BindrgOpenReceivableEmptyGrid();
                BindrgOpenReceivable();
            }

            // Modified By Vignesh Babu.S.S on 04-17-2017
            function imgRefreshOpenRecv_OnClientClick(sender) {
                var IsChangesExists = CheckChangeExists();
                if (IsChangesExists == true) {
                    alert("Save or Cancel the existing changes.");
                    return false;
                }
                BindUnappAmt();
                BindrgOpenReceivable();
                return false;
            }

            function RestrictEnterKey(sender, args) {
                if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13) || (args.get_keyCode() == 8)) {
                    args.set_cancel(true);
                }
            }

            function rcbsort_OnClientDropDownOpening(sender, args) {
                var IsChangesExists = CheckChangeExists();
                if (IsChangesExists == true) {
                    alert("Save or Cancel the existing changes.");
                    args.set_cancel(true);
                }
            }

            function imgbtnApplyAttach_OnClientClick(sender) {

                if (document.getElementById("<%= hfAppComRecHdrID.ClientID  %>").value == "") {
                    alert("Please select a Commission Receipt");
                    return false;
                }
                var IsChangesExists = CheckChangeExists();
                if (IsChangesExists == true) {
                    alert("Save or Cancel the existing changes.");
                    return false;
                }

                else {
                    document.getElementById("<%= ucClientAttachments.ClientID %>" + "_hfCurrentContextAttchmtId").value = "COMM_REC_HDR_ID"
                    document.getElementById("<%= ucClientAttachments.ClientID %>" + "_hfComRecHdrId").value = document.getElementById("<%= hfAppComRecHdrID.ClientID  %>").value;
                    document.getElementById("<%= ucClientAttachments.ClientID %>" + "_hfShowHierarchy").value = "N";
                    document.getElementById("<%= ucClientAttachments.ClientID %>_rwAttachment_C_hfAttWndTitle").value = "";
                    var grid_window = $find("<%= ucClientAttachments.ClientID %>_rwAttachment_C_rgAttachment");
                    $telerik.findElement(grid_window.get_element(), "AddNewRecordButton").style.display = "none";
                    $telerik.findElement(grid_window.get_element(), "InitInsertButton").style.display = "none";
                    grid_window.get_masterTableView().hideColumn(9);
                    grid_window.get_masterTableView().hideColumn(3);
                    $find("<%= ucClientAttachments.ClientID %>_rwAttachment").show();
                    GetBindAttachments();
                    return false;
                }
            }

            function rcbsort_OnClientSelectedIndexChanged(sender, args) {
                BindrgOpenReceivable();
            }

                function rbApplied_OnClicentClick(sender, args) {
                    var IsChangesExists = CheckChangeExists();
                    if (IsChangesExists == true) {
                        alert("Save or Cancel the existing changes.");
                        args.set_cancel(true);
                        return false;
                    }

                    if (document.getElementById("<%= hfAppComRecHdrID.ClientID  %>").value == "") {
                        alert("Please select Receipt");
                        args.set_cancel(true);
                    }
                    else {
                        $find('<%= ralpCommReceipt.ClientID %>').show('<%= tblCommissionReceipt.ClientID %>');
                        var SubTotal = "N";
                        if (document.getElementById("<%= chkSubTotal.ClientID %>").checked == true) {
                            SubTotal = "Y";
                        }
                        var paramList = "+P_COMM_REC_HDR_ID=" + document.getElementById("<%= hfAppComRecHdrID.ClientID  %>").value + "+P_ORDERBY=" + $find("<%=rcbsort.ClientID %>").get_value() + "+P_SHOW_SUBTOTAL=" + SubTotal;
                        var reportName = "CommReceiptApplyDetail";
                        if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                            var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                            var i;
                            for (i = 0; i < radioLength; i++) {
                                if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                    if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                        PageMethods.RunCommissionReceiptsReport(reportName, paramList, RunReportSuccess, RunReportFailure);
                                        break;
                                    }
                                    else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                        wsBackStage.GetReportFileName("comm_receipt_apply_detail", "PDF", paramList, RunReportSuccess, RunReportFailure);
                                        break;
                                    }
                                }
                            }
                        }
                        //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"
                        else {
                            if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                                wsBackStage.GetReportFileName("comm_receipt_apply_detail", "PDF", paramList, RunReportSuccess, RunReportFailure);
                            }
                            else {
                                PageMethods.RunCommissionReceiptsReport(reportName, paramList, RunReportSuccess, RunReportFailure);
                            }
                        }
                    }
                }
                function rgOpenReceivable_OnCommand(sender, args) {
                    args.set_cancel(true);
                    var IsChangesExists = CheckChangeExists();
                    if (IsChangesExists == true) {
                        alert("Save or Cancel the existing changes.");
                        return false;
                    }
                    if (args.get_commandName() == "Delete") {

                        if (confirm("Are you sure you want to delete - " + sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("grp_name") + "?") == true) {
                            PageMethods.DeleteReceivable(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("comm_rcv_id"),
                                GetReceivableDeleteSuccess, GetReceivableDeleteFailure);
                        }
                    }
                    else {
                        BindrgOpenReceivable();
                    }
                }

            function GetReceivableDeleteSuccess(result) {
                if (result == "SUCCESS") {
                    BindrgOpenReceivable();
                }
                else {
                    alert(result);
                }
            }

            function GetReceivableDeleteFailure(result) {
                alert(result.get_message());
            }

                function rgOpenReceivable_OnRowDataBound(sender, args) {
                    if (document.getElementById("<%= hfReqContext.ClientID %>").value == "View") {
                        args.get_item().findElement("txtGroupName").readOnly = true;
                        args.get_item().findElement("txtPremAmt").readOnly = true;
                        args.get_item().findElement("txtActualComm").readOnly = true;
                    }
                    args.get_item().findElement("txtGroupName").value = args.get_dataItem()["grp_name"];
                    args.get_item().findElement("txtPremAmt").value = args.get_dataItem()["actual_premium_amount"];
                    args.get_item().findElement("txtActualComm").value = args.get_dataItem()["actual_comm_amount"];
                    args.get_item().findElement("lblOldITAppliedAmount").innerHTML = args.get_dataItem()["actual_comm_amount"];
                    var chkAuto = args.get_item().findElement("chkAuto");
                    if (args.get_dataItem()["auto_generated_flag"] == "Y")
                        chkAuto.checked = true;
                    else
                        chkAuto.checked = false;
                    args.get_item().findElement("txtPremAmt").style.backgroundColor = "#FFFFFF";
                    args.get_item().findElement("txtActualComm").style.backgroundColor = "#FFFFFF";
                }
              

            function BindrgOpenReceivable() {
                var rgOpenReceivable = $find("<%= rgOpenReceivable.ClientID%>").get_masterTableView();
                //                if (rgOpenReceivable.get_filterExpressions().toString() == "") {
                //                    BindrgOpenReceivableEmptyGrid();
                //                    return false;
                //                }
                $find('<%= ralpCommReceipt.ClientID %>').show('<%= tblCommissionReceipt.ClientID %>');
                var futureflag = (document.getElementById("<%= chkFuture.ClientID %>").checked == true) ? "Y" : "N";
                var filterExpressionsAsSQL = "";
                PageMethods.GetOpenReceivables(rgOpenReceivable.get_currentPageIndex(), rgOpenReceivable.get_pageSize(), rgOpenReceivable.get_sortExpressions().toString(),
                $find("<%= rcbsort.ClientID%>").get_value(), futureflag, document.getElementById("<%= hfAppComRecHdrID.ClientID %>").value,
                document.getElementById("<%= hfAppPtyID.ClientID %>").value, document.getElementById("<%= hfStmtDate.ClientID %>").value, rgOpenReceivable.get_filterExpressions().toList(),
                GetOpenReceivableSuccess, GetOpenReceivableFailure);
                return false;
            }

            function GetOpenReceivableSuccess(GetOpenRecv) {
                var rgOpenReceivable = $find("<%= rgOpenReceivable.ClientID%>").get_masterTableView();
                if (GetOpenRecv.length > 0) {
                    if (GetOpenRecv[0].ErrMsg == "SUCCESS") {
                        rgOpenReceivable.set_virtualItemCount(GetOpenRecv[0].RowCount);
                        rgOpenReceivable.set_dataSource(GetOpenRecv);
                        rgOpenReceivable.dataBind();
                        rgOpenReceivable_OnGridCreated($find("<%= rgOpenReceivable.ClientID %>"), '');
                        if (rgOpenReceivable.get_selectedItems().length == 0)
                            rgOpenReceivable.selectItem(rgOpenReceivable.get_dataItems()[0].get_element());
                    }
                    else {
                        alert(GetOpenRecv[0].ErrMsg);
                    }
                }
                else {
                    BindrgOpenReceivableEmptyGrid();
                }
                $find('<%= ralpCommReceipt.ClientID %>').hide('<%= tblCommissionReceipt.ClientID %>');
            }

            function GetOpenReceivableFailure(result) {
                $find('<%= ralpCommReceipt.ClientID %>').hide('<%= tblCommissionReceipt.ClientID %>');
                alert(result.get_message());
            }

            // Modified By Vignesh Babu.S.S on 04-17-2017
            function rgOpenReceivable_OnDataBound(sender, args) {
                if ($find("<%= rgOpenReceivable.ClientID %>").get_masterTableView().get_dataItems().length != 0) {
                    $find("<%= rgOpenReceivable.ClientID %>").get_masterTableView().clearSelectedItems();
                    $find("<%= rgOpenReceivable.ClientID %>").get_masterTableView().get_dataItems()[0].set_selected(true);
                    if (setFocusInGroupItem == "Y") {
                        $telerik.findElement($find("<%= rgOpenReceivable.ClientID %>").get_masterTableView().get_dataItems()[0].get_element(), "txtGroupName").focus();
                    }
                    setFocusInGroupItem = "Y";
                }
            }

            function rtbGroupNamePreventBackSpaceTemp(sender, event) {
                var Index = sender.parentNode.parentNode.rowIndex - 1;
                if ((event.shiftKey) && (event.keyCode == 9)) {
                    $find("rgOpenReceivable").get_masterTableView().get_dataItems()[Index].set_selected(false);
                    if ($find("rgOpenReceivable").get_masterTableView().get_dataItems()[(Index - 1)] != undefined) {
                        $find("rgOpenReceivable").get_masterTableView().get_dataItems()[(Index - 1)].set_selected(true);
                        setTimeout(function () {
                            $telerik.findElement($find("rgOpenReceivable").get_masterTableView().get_dataItems()[(Index - 1)].get_element(), "txtActualComm").focus();
                        }, 10);
                        return false;
                    }
                    else {
                        var evt = event || window.event;
                        evt.preventDefault();
                        return false;
                    }

                }

                if (event.keyCode == 13 || event.keyCode == 9) {
                    setTimeout(function () {
                        document.getElementById(sender.id.replace("txtGroupName", "txtPremAmt")).focus();
                    }, 10);
                    event.preventDefault();
                    return false;
                }
                // keycode for down arrow
                if (event.keyCode == 40) {
                    $find("<%=rgOpenReceivable.ClientID%>").get_masterTableView().get_dataItems()[Index].set_selected(false);
                    if ($find("<%=rgOpenReceivable.ClientID%>").get_masterTableView().get_dataItems()[(Index + 1)] != undefined) {
                        $find("<%=rgOpenReceivable.ClientID%>").get_masterTableView().get_dataItems()[(Index + 1)].set_selected(true);
                        $telerik.findElement($find("<%=rgOpenReceivable.ClientID%>").get_masterTableView().get_dataItems()[(Index + 1)].get_element(), "txtGroupName").focus();
                        return false;
                    }
                    else {
                        $find("<%=rgOpenReceivable.ClientID%>").get_masterTableView().get_dataItems()[Index].set_selected(true);
                        $telerik.findElement($find("<%=rgOpenReceivable.ClientID%>").get_masterTableView().get_dataItems()[Index].get_element(), "txtGroupName").focus();
                        return false;
                    }
                }

                // keycode for up arrow
                if (event.keyCode == 38) {
                    $find("<%=rgOpenReceivable.ClientID%>").get_masterTableView().get_dataItems()[Index].set_selected(false);
                    if ($find("<%=rgOpenReceivable.ClientID%>").get_masterTableView().get_dataItems()[(Index - 1)] != undefined) {
                        $find("<%=rgOpenReceivable.ClientID%>").get_masterTableView().get_dataItems()[(Index - 1)].set_selected(true);
                        $telerik.findElement($find("<%=rgOpenReceivable.ClientID%>").get_masterTableView().get_dataItems()[(Index - 1)].get_element(), "txtGroupName").focus();
                        return false;
                    }
                    else {
                        $find("<%=rgOpenReceivable.ClientID%>").get_masterTableView().get_dataItems()[Index].set_selected(true);
                        $telerik.findElement($find("<%=rgOpenReceivable.ClientID%>").get_masterTableView().get_dataItems()[Index].get_element(), "txtGroupName").focus();
                        return false;
                    }
                }
                if (event.keyCode != 9) {
                    if (event.ctrlKey) {
                        if (event.keyCode != 67) {
                            return false;
                        }
                    }
                    else {
                        return false;
                    }
                }
            }

            function txtGroupName_onmousedown(sender) {
                var GridItemIndex = sender.parentNode.parentNode.rowIndex - 1;
                $find("<%= rgOpenReceivable.ClientID %>").get_masterTableView().clearSelectedItems();
                $find("<%= rgOpenReceivable.ClientID %>").get_masterTableView().get_dataItems()[GridItemIndex].set_selected(true);
            }

            // Keycode for actual premium 
            function txtPremAmt_OnKeyDown(sender, event) {
                var Index = sender.parentNode.parentNode.rowIndex - 1;
                if ((event.shiftKey) && (event.keyCode == 9)) {
                    setTimeout(function () {
                        document.getElementById(sender.id.replace("txtPremAmt", "txtGroupName")).focus();
                    }, 10);
                    return false;
                }

                if (event.keyCode == 13 || event.keyCode == 9) {
                    setTimeout(function () {
                        document.getElementById(sender.id.replace("txtPremAmt", "txtActualComm")).focus();
                    }, 10);
                    event.preventDefault();
                    return false;
                }
                // keycode for down arrow
                if (event.keyCode == 40) {
                    $find("<%=rgOpenReceivable.ClientID%>").get_masterTableView().get_dataItems()[Index].set_selected(false);
                    if ($find("<%=rgOpenReceivable.ClientID%>").get_masterTableView().get_dataItems()[(Index + 1)] != undefined) {
                        $find("<%=rgOpenReceivable.ClientID%>").get_masterTableView().get_dataItems()[(Index + 1)].set_selected(true);
                        setTimeout(function () {
                            $telerik.findElement($find("<%=rgOpenReceivable.ClientID%>").get_masterTableView().get_dataItems()[(Index + 1)].get_element(), "txtPremAmt").focus();
                        }, 10);
                        return false;
                    }
                    else {
                        $find("<%=rgOpenReceivable.ClientID%>").get_masterTableView().get_dataItems()[Index].set_selected(true);
                        setTimeout(function () {
                            $telerik.findElement($find("<%=rgOpenReceivable.ClientID%>").get_masterTableView().get_dataItems()[Index].get_element(), "txtPremAmt").focus();
                        }, 10);
                        return false;
                    }

                }

                // keycode for up arrow
                if (event.keyCode == 38) {
                    $find("<%=rgOpenReceivable.ClientID%>").get_masterTableView().get_dataItems()[Index].set_selected(false);
                    if ($find("<%=rgOpenReceivable.ClientID%>").get_masterTableView().get_dataItems()[(Index - 1)] != undefined) {
                        $find("<%=rgOpenReceivable.ClientID%>").get_masterTableView().get_dataItems()[(Index - 1)].set_selected(true);
                        setTimeout(function () {
                            $telerik.findElement($find("<%=rgOpenReceivable.ClientID%>").get_masterTableView().get_dataItems()[(Index - 1)].get_element(), "txtPremAmt").focus();
                        }, 10);
                        return false;
                    }
                    else {
                        $find("<%=rgOpenReceivable.ClientID%>").get_masterTableView().get_dataItems()[Index].set_selected(true);
                        setTimeout(function () {
                            $telerik.findElement($find("<%=rgOpenReceivable.ClientID%>").get_masterTableView().get_dataItems()[Index].get_element(), "txtPremAmt").focus();
                        }, 10);
                        return false;
                    }


                }
            }

            function txtPremAmt_onclick(sender, args) {
                var rgOpenReceivable = $find("<%=rgOpenReceivable.ClientID%>").get_masterTableView();
                rgOpenReceivable.clearSelectedItems();
                sender.focus();
                rgOpenReceivable.get_dataItems()[sender.parentNode.parentNode.rowIndex - 1].set_selected(true);
                return false;
            }

            function txtPremAmt_onchange(sender, event, Index) {
                sender.style.backgroundColor = "#80FF80"; //Green Color
                if (parseFloat(($find("<%=rgOpenReceivable.ClientID%>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("actual_premium_amount")).replace(/,/g, "")) == sender.value) {
                    sender.style.color = "#000000";  //Black color
                    sender.style.backgroundColor = "#FFFFFF"; //White Color
                    return false;
                }
            }

            function txtPremAmt_onmousedown(sender) {
                var rgOpenReceivable = $find("<%= rgOpenReceivable.ClientID %>").get_masterTableView();
                rgOpenReceivable.clearSelectedItems();
                rgOpenReceivable.get_dataItems()[sender.parentNode.parentNode.rowIndex - 1].set_selected(true);
            }

            //             Actual Commission on change
            function txtActualComm_onchange(sender, event) {
                sender.style.backgroundColor = "#80FF80"; //Green Colur
                NewCommAmt = sender.value;
                NewCommAmt = ((NewCommAmt == "") ? "0" : NewCommAmt);
                NewCommAmt = parseFloat(NewCommAmt.replace(/,/g, ""));
                var hiddenCommAmt = $find("<%=rgOpenReceivable.ClientID%>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("actual_comm_amount");
                hiddenCommAmt = ((hiddenCommAmt == "") ? "0" : hiddenCommAmt);
                hiddenCommAmt = parseFloat(hiddenCommAmt.replace(/,/g, ""));

                if (hiddenCommAmt == NewCommAmt) {
                    sender.style.color = "#000000";  //Black color
                    sender.style.backgroundColor = "#FFFFFF"; //White Color
                }

                var hfUnapplied = parseFloat($find("<%= rtbUnapp.ClientID %>").get_value().replace(/,/g, ""));  // get  Unapplied amount
                var oldCommAmt = document.getElementById(sender.id.replace("txtActualComm", "lblOldITAppliedAmount")).innerHTML;  // previous applied amount
                oldCommAmt = ((oldCommAmt == "") ? "0" : oldCommAmt);
                oldCommAmt = parseFloat(oldCommAmt.replace(/,/g, ""));

                var newUnapplied = (hfUnapplied + oldCommAmt) - NewCommAmt;      // formula to calculate Unapplied amount

                document.getElementById(sender.id.replace("txtActualComm", "lblOldITAppliedAmount")).innerHTML = NewCommAmt
                newUnapplied = format(newUnapplied, "");
                $find("<%= rtbUnapp.ClientID %>").set_value(newUnapplied);
            }

            function format(n, currency) {
                return currency + " " + n.toFixed(2).replace(/(\d)(?=(\d{3})+\.)/g, "$1,");
            }

            function txtActualComm_onclick(sender) {
                var rgOpenReceivable = $find("<%=rgOpenReceivable.ClientID%>").get_masterTableView();
                rgOpenReceivable.clearSelectedItems();
                sender.focus();
                rgOpenReceivable.get_dataItems()[sender.parentNode.parentNode.rowIndex - 1].set_selected(true);
                return false;
            }

            function txtActualComm_onmousedown(sender) {
                var rgOpenReceivable = $find("<%=rgOpenReceivable.ClientID%>").get_masterTableView();
                rgOpenReceivable.clearSelectedItems();
                rgOpenReceivable.get_dataItems()[sender.parentNode.parentNode.rowIndex - 1].set_selected(true);
            }

            //Actual Commission 

            function txtActualComm_OnKeyDown(sender, event) {
                var Index = sender.parentNode.parentNode.rowIndex - 1;
                if ((event.shiftKey) && (event.keyCode == 9)) {
                    setTimeout(function () {
                        document.getElementById(sender.id.replace("txtActualComm", "txtPremAmt")).focus();
                    }, 10);
                    return false;
                }

                //when User press Enter or Tab key
                else if ((event.keyCode == 13) || (event.keyCode == 9)) {
                    $find("<%=rgOpenReceivable.ClientID%>").get_masterTableView().get_dataItems()[Index].set_selected(false);
                    if ($find("<%=rgOpenReceivable.ClientID%>").get_masterTableView().get_dataItems()[(Index + 1)] != undefined) {
                        $find("<%=rgOpenReceivable.ClientID%>").get_masterTableView().get_dataItems()[(Index + 1)].set_selected(true);
                        setTimeout(function () {
                            $telerik.findElement($find("<%=rgOpenReceivable.ClientID%>").get_masterTableView().get_dataItems()[(Index + 1)].get_element(), "txtGroupName").focus();
                        }, 10);
                        event.preventDefault();
                        return false;
                    }
                    else {
                        $find("<%=rgOpenReceivable.ClientID%>").get_masterTableView().get_dataItems()[Index].set_selected(true);
                        setTimeout(function () {
                            $telerik.findElement($find("<%=rgOpenReceivable.ClientID%>").get_masterTableView().get_dataItems()[Index].get_element(), "txtGroupName").focus();
                        }, 10);
                        event.preventDefault();
                        return false;
                    }
                }
                // keycode for down arrow
                if (event.keyCode == 40) {
                    $find("<%=rgOpenReceivable.ClientID%>").get_masterTableView().get_dataItems()[Index].set_selected(false);
                    if ($find("<%=rgOpenReceivable.ClientID%>").get_masterTableView().get_dataItems()[(Index + 1)] != undefined) {
                        $find("<%=rgOpenReceivable.ClientID%>").get_masterTableView().get_dataItems()[(Index + 1)].set_selected(true);
                        setTimeout(function () {
                            $telerik.findElement($find("<%=rgOpenReceivable.ClientID%>").get_masterTableView().get_dataItems()[(Index + 1)].get_element(), "txtActualComm").focus();
                        }, 10);
                        return false;
                    }
                    else {
                        $find("<%=rgOpenReceivable.ClientID%>").get_masterTableView().get_dataItems()[Index].set_selected(true);
                        setTimeout(function () {
                            $telerik.findElement($find("<%=rgOpenReceivable.ClientID%>").get_masterTableView().get_dataItems()[Index].get_element(), "txtActualComm").focus();
                        }, 10);
                        return false;
                    }
                }

                // keycode for up arrow
                if (event.keyCode == 38) {
                    $find("<%=rgOpenReceivable.ClientID%>").get_masterTableView().get_dataItems()[Index].set_selected(false);
                    if ($find("<%=rgOpenReceivable.ClientID%>").get_masterTableView().get_dataItems()[(Index - 1)] != undefined) {
                        $find("<%=rgOpenReceivable.ClientID%>").get_masterTableView().get_dataItems()[(Index - 1)].set_selected(true);
                        setTimeout(function () {
                            $telerik.findElement($find("<%=rgOpenReceivable.ClientID%>").get_masterTableView().get_dataItems()[(Index - 1)].get_element(), "txtActualComm").focus();
                        }, 10);
                        return false;
                    }
                    else {
                        $find("<%=rgOpenReceivable.ClientID%>").get_masterTableView().get_dataItems()[Index].set_selected(true);
                        setTimeout(function () {
                            $telerik.findElement($find("<%=rgOpenReceivable.ClientID%>").get_masterTableView().get_dataItems()[Index].get_element(), "txtActualComm").focus();
                        }, 10);
                        return false;
                    }
                }
            }

            // View Attachment
            function ibvwAttachment_OnClientClick(sender) {
                if (document.getElementById("<%= hfAppComRecHdrID.ClientID  %>").value == "") {
                    alert("Please Select Receipt");
                    return false;
                }
                var IsChangesExists = CheckChangeExists();
                if (IsChangesExists == true) {
                    alert("Save or Cancel the existing changes.");
                    return false;
                }
                $find('<%= ralpCommReceipt.ClientID %>').show('<%= tblCommissionReceipt.ClientID %>');
                PageMethods.ViewAttachment(document.getElementById("<%= hfAppComRecHdrID.ClientID  %>").value, getAttachSuccess, getAttachFailure);
                return false;
            }

            function getAttachSuccess(result) {
                if (result.split("|")[0] == "SUCCESS") {
                    wsClaims.GetAttachmentImage(result.split("|")[1],
                    function ViewAttachSuccess(retval) {
                        if (retval.split("|")[0] == "SUCCESS") {
                            $find('<%= ralpCommReceipt.ClientID %>').hide('<%= tblCommissionReceipt.ClientID %>');
                            document.getElementById("<%= hfParam.ClientID %>").value = retval.split("|")[1];
                            $find("<%= rbFile.ClientID %>").click();
                        }
                        else {
                            $find('<%= ralpCommReceipt.ClientID %>').hide('<%= tblCommissionReceipt.ClientID %>');
                            alert(retval.split("|")[0]);
                        }
                    }, function ViewAttachFailure() {
                        $find('<%= ralpCommReceipt.ClientID %>').hide('<%= tblCommissionReceipt.ClientID %>');
                        alert(retval.get_message());
                    });
                }
                else {
                    alert(result.split("|")[0]);
                    $find('<%= ralpCommReceipt.ClientID %>').hide('<%= tblCommissionReceipt.ClientID %>');
                }
            }

            function getAttachFailure() {
                alert(Result.get_message());
                $find('<%= ralpCommReceipt.ClientID %>').hide('<%= tblCommissionReceipt.ClientID %>');
            }

            function chkFuture_onClick(sender) {
                var IsChangesExists = CheckChangeExists();
                if (IsChangesExists == true) {
                    var cbFuture = document.getElementById("<%= chkFuture.ClientID %>");
                    if (cbFuture.checked == true) {
                        cbFuture.checked = false
                        alert("Save or Cancel the existing changes.");
                        return false;
                    }
                    else {
                        cbFuture.checked = true
                        alert("Save or Cancel the existing changes.");
                        return false;
                    }
                }
                else {
                    BindrgOpenReceivable();
                }
            }

            // Added By Priyanka C.S. on 01-Jun-2017 
            function rbApplyClear_OnClientClicking(sender, args) {
                var IsChangesExists = CheckChangeExists();
                if (IsChangesExists == true) {
                    alert("Save or Cancel the existing changes.");
                    return false;
                }
                document.getElementById("<%= hfAppComRecHdrID.ClientID  %>").value = "";
                document.getElementById("<%= hfAppPtyID.ClientID  %>").value = "";
                document.getElementById("<%= hfStmtDate.ClientID  %>").value = "";
                $find("<%= ralpCommReceipt.ClientID %>").show("<%= tblOpenRecv.ClientID%>");
                $find("<%= rcbCommApplyCarrier.ClientID %>").clearSelection();
                $find("<%= rcbCommApplyCarrier.ClientID %>").get_items().clear();
                $find("<%= rtbDocNumber.ClientID%>").set_value("");
                $find("<%= rtbAmount.ClientID%>").set_value("");
                $find("<%= rtbUnapp.ClientID%>").set_value("");
                $find("<%= rdpStmtDate.ClientID%>").set_selectedDate("");
                $find("<%= rdpRcddate.ClientID%>").set_selectedDate("");
                $find("<%= rtbPayType.ClientID%>").set_value("");
                $find("<%= rdpDocDate.ClientID%>").set_selectedDate("");
                $find("<%= rtbCarrName.ClientID%>").set_value("");
                document.getElementById("<%= chkFuture.ClientID %>").checked == false;
                document.getElementById("<%= chkSubTotal.ClientID %>").checked == true;
                $find("<%= ralpCommReceipt.ClientID %>").hide("<%= tblOpenRecv.ClientID%>");
                BindrgOpenReceivableEmptyGrid();
                ClearFilter();
                return false;
            }

            </script>
        </telerik:RadScriptBlock>
        <telerik:RadScriptBlock ID="rsbQuery" runat="server">
            <script type="text/javascript">
                function rgCommRecQuery_OnGridCreated(sender, args) {
                    var decidedHt = browserWinHeight * 0.17;
                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                    if (scrollArea != null) {
                        if (decidedHt > dataHeight) {
                            scrollArea.style.height = dataHeight + 17 + "px";
                        }
                        else {
                            scrollArea.style.height = decidedHt + "px";
                        }
                    }                   
                }

                function rgAppliedReceivables_OnCommand(sender, args) {
                    args.set_cancel(true);
                    if (args.get_commandName() == "Filter" || args.get_commandName() == "Sort" || args.get_commandName() == "Page" || args.get_commandName() == "PageSize") {
                        BindCommappliedReceivables();
                    }
                }

                function getFilterQuery(fieldName, FieldValue, filterFunction) {
                    var FilterExpressionVal = "";
                    var strExpression;
                    switch (filterFunction) {
                        case "NoFilter":
                            FilterExpressionVal = "1 = 1";
                            break;
                        case "Contains":
                            if (FieldValue != "") {
                                FilterExpressionVal = String.format(" {0} LIKE '%{1}%' ", fieldName, FieldValue);
                                break;
                            }
                        case "DoesNotContain":
                            if (FieldValue != "") {
                                FilterExpressionVal = String.format(" {0} NOT LIKE '%{1}%' ", fieldName, FieldValue);
                                break;
                            }
                        case "StartsWith":
                            if (FieldValue != "") {
                                FilterExpressionVal = String.format(" {0} LIKE '{1}%' ", fieldName, FieldValue);
                                break;
                            }
                        case "EndsWith":
                            if (FieldValue != "") {
                                FilterExpressionVal = String.format(" {0} LIKE '%{1}' ", fieldName, FieldValue);
                                break;
                            }
                        case "EqualTo":
                            if (FieldValue != "") {
                                FilterExpressionVal = String.format(" {0} = '{1}' ", fieldName, FieldValue);
                                break;
                            }
                        case "NotEqualTo":
                            if (FieldValue != "") {
                                FilterExpressionVal = String.format(" {0} <> '{1}' ", fieldName, FieldValue);
                                break;
                            }
                        case "GreaterThan":
                            if (FieldValue != "") {
                                FilterExpressionVal = String.format(" {0} > '{1}' ", fieldName, FieldValue);
                                break;
                            }
                        case "LessThan":
                            if (FieldValue != "") {
                                FilterExpressionVal = String.format(" {0} < '{1}' ", fieldName, FieldValue);
                                break;
                            }
                        case "GreaterThanOrEqualTo":
                            if (FieldValue != "") {
                                FilterExpressionVal = String.format(" {0} >= '{1}' ", fieldName, FieldValue);
                                break;
                            }
                        case "LessThanOrEqualTo":
                            if (FieldValue != "") {
                                FilterExpressionVal = String.format(" {0} <= '{1}' ", fieldName, FieldValue);
                                break;
                            }
                        case "Between":
                            if (FieldValue != "") {
                                strExpression = FieldValue.split(" ")
                                FilterExpressionVal = String.format(" ({0} >= '{1}') AND ({0} <= '{2}') ", fieldName, strExpression[0], strExpression[1]);
                                break;
                            }
                        case "NotBetween":
                            if (FieldValue != "") {
                                strExpression = FieldValue.split(" ")
                                FilterExpressionVal = String.format(" ({0} < '{1}') OR ({0} > '{2}') ", fieldName, strExpression[0], strExpression[1]);
                                break;
                            }
                        case "IsEmpty":
                            if (FieldValue != "") {
                                FilterExpressionVal = String.format(" {0} = '{1}' ", fieldName, FieldValue);
                                break;
                            }
                        case "NotIsEmpty":
                            if (FieldValue != "") {
                                FilterExpressionVal = String.format(" {0} <> '{1}' ", fieldName, FieldValue);
                                break;
                            }
                        case "IsNull":
                            FilterExpressionVal = String.format(" {0} IS NULL ", fieldName);
                            break;
                        case "NotIsNull":
                            FilterExpressionVal = String.format(" NOT {0} IS NULL ", fieldName);
                            break;
                    }
                    return FilterExpressionVal;
                }


                function getFilterExpressionQuery() {
                    var FilterExpressionQuery = "";
                    var l_filterExpression = "";

                    var rgCommRecQuery = $find("<%= rgCommRecQuery.ClientID%>");
                    var FilterRow = $telerik.$(rgCommRecQuery.get_element()).find(".rgFilterRow");
                    if (FilterRow.length >= 1) {
                        var CARRIER_NAME = $telerik.findElement(FilterRow[0], "CARRIER_NAME");
                        var DOC_NUM = $telerik.findElement(FilterRow[0], "DOC_NUM");
                        var AMOUNT = $telerik.findElement(FilterRow[0], "AMOUNT");
                        var REC_BCH_DATE = $telerik.findElement(FilterRow[0], "REC_BCH_DATE");
                        var RECEIVED_DATE = $telerik.findElement(FilterRow[0], "RECEIVED_DATE");
                        var DOCUMENT_DATE = $telerik.findElement(FilterRow[0], "DOCUMENT_DATE");
                        var STATEMENT_DATE = $telerik.findElement(FilterRow[0], "STATEMENT_DATE");
                        var UNAPPLIED_AMT = $telerik.findElement(FilterRow[0], "UNAPPLIED_AMT");
                        var PAYMENT_TYPE = $telerik.findElement(FilterRow[0], "PAYMENT_TYPE");
                        var GL_DATE = $telerik.findElement(FilterRow[0], "GL_DATE");
                        var PTY_NUM = $telerik.findElement(FilterRow[0], "PTY_NUM");

                        if (CARRIER_NAME.value != "") {
                            FilterExpressionQuery = getFilterQuery("CARRIER_NAME", CARRIER_NAME.value, rgCommRecQuery.get_masterTableView().getColumnByUniqueName("CARRIER_NAME").get_filterFunction());
                            if (FilterExpressionQuery != "") {
                                l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                            }
                        }
                        else if (rgCommRecQuery.get_masterTableView().getColumnByUniqueName("CARRIER_NAME").get_filterFunction() == "IsNull" || rgCommRecQuery.get_masterTableView().getColumnByUniqueName("CARRIER_NAME").get_filterFunction() == "NotIsNull") {
                            FilterExpressionQuery = getFilterQuery("CARRIER_NAME", '', rgCommRecQuery.get_masterTableView().getColumnByUniqueName("CARRIER_NAME").get_filterFunction());
                            if (FilterExpressionQuery != "") {
                                l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                            }
                        }
                        if (DOC_NUM.value != "") {
                            FilterExpressionQuery = getFilterQuery("DOC_NUM", DOC_NUM.value, rgCommRecQuery.get_masterTableView().getColumnByUniqueName("DOC_NUM").get_filterFunction());
                            if (FilterExpressionQuery != "") {
                                l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                            }
                        }
                        else if (rgCommRecQuery.get_masterTableView().getColumnByUniqueName("DOC_NUM").get_filterFunction() == "IsNull" || rgCommRecQuery.get_masterTableView().getColumnByUniqueName("DOC_NUM").get_filterFunction() == "NotIsNull") {
                            FilterExpressionQuery = getFilterQuery("DOC_NUM", '', rgCommRecQuery.get_masterTableView().getColumnByUniqueName("DOC_NUM").get_filterFunction());
                            if (FilterExpressionQuery != "") {
                                l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                            }
                        }
                        if (AMOUNT.value != "") {
                            FilterExpressionQuery = getFilterQuery("AMOUNT", AMOUNT.value, rgCommRecQuery.get_masterTableView().getColumnByUniqueName("AMOUNT").get_filterFunction());
                            if (FilterExpressionQuery != "") {
                                l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                            }
                        }
                        else if (rgCommRecQuery.get_masterTableView().getColumnByUniqueName("AMOUNT").get_filterFunction() == "IsNull" || rgCommRecQuery.get_masterTableView().getColumnByUniqueName("AMOUNT").get_filterFunction() == "NotIsNull") {
                            FilterExpressionQuery = getFilterQuery("AMOUNT", '', rgCommRecQuery.get_masterTableView().getColumnByUniqueName("AMOUNT").get_filterFunction());
                            if (FilterExpressionQuery != "") {
                                l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                            }
                        }
                        if (REC_BCH_DATE.value != "") {
                            FilterExpressionQuery = getFilterQuery("REC_BCH_DATE", new Date(REC_BCH_DATE.value).format("dd-MMM-yy"), rgCommRecQuery.get_masterTableView().getColumnByUniqueName("REC_BCH_DATE").get_filterFunction());
                            if (REC_BCH_DATE.value.length < 6) {
                                alert("Date must be entered in a format like MM-DD-RRRR");
                                l_filterExpression = "Invalid Date";
                                return l_filterExpression;
                            }
                            if (FilterExpressionQuery != "") {
                                l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                            }
                        }
                        else if (rgCommRecQuery.get_masterTableView().getColumnByUniqueName("REC_BCH_DATE").get_filterFunction() == "IsNull" || rgCommRecQuery.get_masterTableView().getColumnByUniqueName("REC_BCH_DATE").get_filterFunction() == "NotIsNull") {
                            FilterExpressionQuery = getFilterQuery("REC_BCH_DATE", '', rgCommRecQuery.get_masterTableView().getColumnByUniqueName("REC_BCH_DATE").get_filterFunction());
                            if (FilterExpressionQuery != "") {
                                l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                            }
                        }
                        if (RECEIVED_DATE.value != "") {
                            FilterExpressionQuery = getFilterQuery("RECEIVED_DATE", new Date(RECEIVED_DATE.value).format("dd-MMM-yy"), rgCommRecQuery.get_masterTableView().getColumnByUniqueName("RECEIVED_DATE").get_filterFunction());
                            if (RECEIVED_DATE.value.length < 6) {
                                alert("Date must be entered in a format like MM-DD-RRRR");
                                l_filterExpression = "Invalid Date";
                                return l_filterExpression;
                            }
                            if (FilterExpressionQuery != "") {
                                l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                            }
                        }
                        else if (rgCommRecQuery.get_masterTableView().getColumnByUniqueName("RECEIVED_DATE").get_filterFunction() == "IsNull" || rgCommRecQuery.get_masterTableView().getColumnByUniqueName("RECEIVED_DATE").get_filterFunction() == "NotIsNull") {
                            FilterExpressionQuery = getFilterQuery("RECEIVED_DATE", '', rgCommRecQuery.get_masterTableView().getColumnByUniqueName("RECEIVED_DATE").get_filterFunction());
                            if (FilterExpressionQuery != "") {
                                l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                            }
                        }
                        if (DOCUMENT_DATE.value != "") {
                            FilterExpressionQuery = getFilterQuery("DOCUMENT_DATE", new Date(DOCUMENT_DATE.value).format("dd-MMM-yy"), rgCommRecQuery.get_masterTableView().getColumnByUniqueName("DOCUMENT_DATE").get_filterFunction());
                            if (DOCUMENT_DATE.value.length < 6) {
                                alert("Date must be entered in a format like MM-DD-RRRR");
                                l_filterExpression = "Invalid Date";
                                return l_filterExpression;
                            }
                            if (FilterExpressionQuery != "") {
                                l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                            }
                        }
                        else if (rgCommRecQuery.get_masterTableView().getColumnByUniqueName("DOCUMENT_DATE").get_filterFunction() == "IsNull" || rgCommRecQuery.get_masterTableView().getColumnByUniqueName("DOCUMENT_DATE").get_filterFunction() == "NotIsNull") {
                            FilterExpressionQuery = getFilterQuery("DOCUMENT_DATE", '', rgCommRecQuery.get_masterTableView().getColumnByUniqueName("DOCUMENT_DATE").get_filterFunction());
                            if (FilterExpressionQuery != "") {
                                l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                            }
                        }
                        if (STATEMENT_DATE.value != "") {
                            FilterExpressionQuery = getFilterQuery("STATEMENT_DATE", new Date(STATEMENT_DATE.value).format("dd-MMM-yy"), rgCommRecQuery.get_masterTableView().getColumnByUniqueName("STATEMENT_DATE").get_filterFunction());
                            if (STATEMENT_DATE.value.length < 6) {
                                alert("Date must be entered in a format like MM-DD-RRRR");
                                l_filterExpression = "Invalid Date";
                                return l_filterExpression;
                            }
                            if (FilterExpressionQuery != "") {
                                l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                            }
                        }
                        else if (rgCommRecQuery.get_masterTableView().getColumnByUniqueName("STATEMENT_DATE").get_filterFunction() == "IsNull" || rgCommRecQuery.get_masterTableView().getColumnByUniqueName("STATEMENT_DATE").get_filterFunction() == "NotIsNull") {
                            FilterExpressionQuery = getFilterQuery("STATEMENT_DATE", '', rgCommRecQuery.get_masterTableView().getColumnByUniqueName("STATEMENT_DATE").get_filterFunction());
                            if (FilterExpressionQuery != "") {
                                l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                            }
                        }
                        if (UNAPPLIED_AMT.value != "") {
                            FilterExpressionQuery = getFilterQuery("UNAPPLIED_AMT", UNAPPLIED_AMT.value, rgCommRecQuery.get_masterTableView().getColumnByUniqueName("UNAPPLIED_AMT").get_filterFunction());
                            if (FilterExpressionQuery != "") {
                                l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                            }
                        }
                        else if (rgCommRecQuery.get_masterTableView().getColumnByUniqueName("UNAPPLIED_AMT").get_filterFunction() == "IsNull" || rgCommRecQuery.get_masterTableView().getColumnByUniqueName("UNAPPLIED_AMT").get_filterFunction() == "NotIsNull") {
                            FilterExpressionQuery = getFilterQuery("UNAPPLIED_AMT", '', rgCommRecQuery.get_masterTableView().getColumnByUniqueName("UNAPPLIED_AMT").get_filterFunction());
                            if (FilterExpressionQuery != "") {
                                l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                            }
                        }
                        if (PAYMENT_TYPE.value != "") {
                            FilterExpressionQuery = getFilterQuery("PAYMENT_TYPE", PAYMENT_TYPE.value, rgCommRecQuery.get_masterTableView().getColumnByUniqueName("PAYMENT_TYPE").get_filterFunction());
                            if (FilterExpressionQuery != "") {
                                l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                            }
                        }
                        else if (rgCommRecQuery.get_masterTableView().getColumnByUniqueName("PAYMENT_TYPE").get_filterFunction() == "IsNull" || rgCommRecQuery.get_masterTableView().getColumnByUniqueName("PAYMENT_TYPE").get_filterFunction() == "NotIsNull") {
                            FilterExpressionQuery = getFilterQuery("PAYMENT_TYPE", '', rgCommRecQuery.get_masterTableView().getColumnByUniqueName("PAYMENT_TYPE").get_filterFunction());
                            if (FilterExpressionQuery != "") {
                                l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                            }
                        }
                        if (GL_DATE.value != "") {
                            FilterExpressionQuery = getFilterQuery("GL_DATE", new Date(GL_DATE.value).format("dd-MMM-yy"), rgCommRecQuery.get_masterTableView().getColumnByUniqueName("GL_DATE").get_filterFunction());
                            if (GL_DATE.value.length < 6) {
                                alert("Date must be entered in a format like MM-DD-RRRR");
                                l_filterExpression = "Invalid Date";
                                return l_filterExpression;
                            }
                            if (FilterExpressionQuery != "") {
                                l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                            }
                        }
                        else if (rgCommRecQuery.get_masterTableView().getColumnByUniqueName("GL_DATE").get_filterFunction() == "IsNull" || rgCommRecQuery.get_masterTableView().getColumnByUniqueName("GL_DATE").get_filterFunction() == "NotIsNull") {
                            FilterExpressionQuery = getFilterQuery("GL_DATE", '', rgCommRecQuery.get_masterTableView().getColumnByUniqueName("GL_DATE").get_filterFunction());
                            if (FilterExpressionQuery != "") {
                                l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                            }
                        }
                        if (PTY_NUM.value != "") {
                            FilterExpressionQuery = getFilterQuery("PTY_NUM", PTY_NUM.value, rgCommRecQuery.get_masterTableView().getColumnByUniqueName("PTY_NUM").get_filterFunction());
                            if (FilterExpressionQuery != "") {
                                l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                            }
                        }
                        else if (rgCommRecQuery.get_masterTableView().getColumnByUniqueName("PTY_NUM").get_filterFunction() == "IsNull" || rgCommRecQuery.get_masterTableView().getColumnByUniqueName("PTY_NUM").get_filterFunction() == "NotIsNull") {
                            FilterExpressionQuery = getFilterQuery("PTY_NUM", '', rgCommRecQuery.get_masterTableView().getColumnByUniqueName("PTY_NUM").get_filterFunction());
                            if (FilterExpressionQuery != "") {
                                l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                            }
                        }
                        return l_filterExpression;
                    }
                    else
                        return l_filterExpression;
                }

                function BindCommReciptsQuery() {
                    var rgCommRecQuery = $find("<%= rgCommRecQuery.ClientID%>").get_masterTableView();
                    var FilterExp = getFilterExpressionQuery();
                    if (FilterExp != "Invalid Date") {
                        $find('<%= ralpCommReceipt.ClientID %>').show('<%= tblCommissionReceipt.ClientID %>');
                    PageMethods.GetCommReceiptsQuery(rgCommRecQuery.get_currentPageIndex(), rgCommRecQuery.get_pageSize(),
                                                 rgCommRecQuery.get_sortExpressions().toString(), FilterExp, GetCommReceiptsQuerySuccess, GetCommReceiptsQueryFailure);
                }
                return false;
            }

            function GetCommReceiptsQuerySuccess(Result) {
                var rgCommRecQuery = $find("<%= rgCommRecQuery.ClientID%>").get_masterTableView();
                if (Result.length > 0) {
                    if (Result[0].ErrMsg == "SUCCESS") {
                        rgCommRecQuery.set_virtualItemCount(Result[0].RowCount);
                        rgCommRecQuery.set_dataSource(Result);
                        rgCommRecQuery.clearSelectedItems();
                        rgCommRecQuery.dataBind();
                        rgCommRecQuery_OnGridCreated($find("<%= rgCommRecQuery.ClientID%>"), '');
                        if (rgCommRecQuery.get_selectedItems().length == 0)
                            rgCommRecQuery.selectItem(rgCommRecQuery.get_dataItems()[0].get_element());
                    }
                    else {
                        alert(Result[0].ErrMsg);
                    }
                }
                else {
                    BindEmptyReceiptsQuery();
                    BindEmptyAppliedReceivable();
                }
                $find('<%= ralpCommReceipt.ClientID %>').hide('<%= tblCommissionReceipt.ClientID %>');
            }

            function GetCommReceiptsQueryFailure(Result) {
                $find('<%= ralpCommReceipt.ClientID %>').hide('<%= tblCommissionReceipt.ClientID %>');
                alert(Result.get_message());
            }

            function BindEmptyReceiptsQuery() {
                var rgCommRecQuery = $find("<%= rgCommRecQuery.ClientID%>").get_masterTableView();
                rgCommRecQuery.clearSelectedItems();
                rgCommRecQuery.set_virtualItemCount(0);
                rgCommRecQuery.set_dataSource(new Array());
                rgCommRecQuery.dataBind();
                rgCommRecQuery_OnGridCreated($find("<%= rgCommRecQuery.ClientID %>"), '');
            }

            function imgRefreshQuery_OnClientClick(sender) {
                BindCommReciptsQuery();
                return false;
            }

            function imgRefreshApplied_OnClientClick(sender) {
                BindCommappliedReceivables();
                return false;
            }

            function rbCommReceiptQuery_OnClientClicked(sender, args) {
                BindCommReciptsQuery();
            }

            function rgCommRecQuery_OnCommand(sender, args) {
                args.set_cancel(true);
                if (args.get_commandName() == "Filter" || args.get_commandName() == "Sort" || args.get_commandName() == "Page" || args.get_commandName() == "PageSize") {
                    BindCommReciptsQuery();
                }
            }

            function lnkQueryClearfilter_OnClientClick(sender) {
                ClearReceiptsQueryFilter();
                return false;
            }

            function ClearReceiptsQueryFilter() {
                var rgCommRecQuery = $find("<%= rgCommRecQuery.ClientID%>");
                var FilterRow = $telerik.$(rgCommRecQuery.get_element()).find(".rgFilterRow");
                $telerik.findElement(FilterRow[0], "CARRIER_NAME").value = "";
                $telerik.findElement(FilterRow[0], "DOC_NUM").value = "";
                $telerik.findElement(FilterRow[0], "AMOUNT").value = "";
                $telerik.findElement(FilterRow[0], "REC_BCH_DATE").value = "";
                $telerik.findElement(FilterRow[0], "RECEIVED_DATE").value = "";
                $telerik.findElement(FilterRow[0], "DOCUMENT_DATE").value = "";
                $telerik.findElement(FilterRow[0], "STATEMENT_DATE").value = "";
                $telerik.findElement(FilterRow[0], "UNAPPLIED_AMT").value = "";
                $telerik.findElement(FilterRow[0], "PAYMENT_TYPE").value = "";
                $telerik.findElement(FilterRow[0], "GL_DATE").value = "";
                $telerik.findElement(FilterRow[0], "PTY_NUM").value = "";

                rgCommRecQuery.get_masterTableView().get_filterExpressions().clear();
                if ($find("<%= rgCommRecQuery.ClientID%>").get_masterTableView().get_currentPageIndex() > 0) {
                    $find("<%= rgCommRecQuery.ClientID%>").get_masterTableView().set_currentPageIndex(0);
                }
                else {
                    BindCommReciptsQuery();
                }
            }

            function lnkQueryShowHideFilter_OnClientClick(sender) {
                if (sender.innerHTML == "Show Filter") {
                    $find("<%= rgCommRecQuery.ClientID%>").get_masterTableView().showFilterItem();
                    sender.innerHTML = "Hide Filter";
                    $telerik.findElement($find("<%= rgCommRecQuery.ClientID%>").get_element(), "lnkQueryClearfilter").style.display = "";
                    rgCommRecQuery_OnGridCreated($find("<%= rgCommRecQuery.ClientID%>"), '');
                }
                else {
                    $find("<%= rgCommRecQuery.ClientID%>").get_masterTableView().hideFilterItem();
                    sender.innerHTML = "Show Filter";
                    $telerik.findElement($find("<%= rgCommRecQuery.ClientID%>").get_element(), "lnkQueryClearfilter").style.display = "none";
                    ClearReceiptsQueryFilter();
                }
                return false;
            }

            function rgCommRecQuery_OnRowSelected(sender, args) {
                BindCommappliedReceivables();
            }

            function BindCommappliedReceivables() {
                var rgAppliedReceivables = $find("<%= rgAppliedReceivables.ClientID%>").get_masterTableView();
                $find('<%= ralpCommReceipt.ClientID %>').show('<%= tblCommissionReceipt.ClientID %>');
                PageMethods.GetAppReceivables($find("<%= rgCommRecQuery.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("COMM_REC_HDR_ID"), rgAppliedReceivables.get_currentPageIndex(), rgAppliedReceivables.get_pageSize(),
                rgAppliedReceivables.get_sortExpressions().toString(), rgAppliedReceivables.get_filterExpressions().toList(), GetAppliedRecSuccess, GetAppliedRecFailure);
                return false;
            }

            function GetAppliedRecSuccess(Result) {
                var rgAppliedReceivables = $find("<%= rgAppliedReceivables.ClientID%>").get_masterTableView();
                if (Result.length > 0) {
                    if (Result[0].ErrMsg == "SUCCESS") {
                        rgAppliedReceivables.set_virtualItemCount(Result[0].RowCount);
                        rgAppliedReceivables.set_dataSource(Result);
                        rgAppliedReceivables.clearSelectedItems();
                        rgAppliedReceivables.dataBind();
                        rgCommRecQuery_OnGridCreated($find("<%= rgAppliedReceivables.ClientID%>"), '');
                        if (rgAppliedReceivables.get_selectedItems().length == 0)
                            rgAppliedReceivables.selectItem(rgAppliedReceivables.get_dataItems()[0].get_element());
                    }
                    else {
                        alert(Result[0].ErrMsg);
                    }
                }
                else {
                    BindEmptyAppliedReceivable();
                }
                $find('<%= ralpCommReceipt.ClientID %>').hide('<%= tblCommissionReceipt.ClientID %>');
            }


            function GetAppliedRecFailure(Result) {
                $find('<%= ralpCommReceipt.ClientID %>').hide('<%= tblCommissionReceipt.ClientID %>');
                alert(Result.get_message());
            }

            function BindEmptyAppliedReceivable() {
                var rgAppliedReceivables = $find("<%= rgAppliedReceivables.ClientID%>").get_masterTableView();
                rgAppliedReceivables.clearSelectedItems();
                rgAppliedReceivables.set_virtualItemCount(0);
                rgAppliedReceivables.set_dataSource(new Array());
                rgAppliedReceivables.dataBind();
                rgCommRecQuery_OnGridCreated($find("<%= rgAppliedReceivables.ClientID %>"), '');
            }

            function lnkClearFilterApplied_OnClientClick(sender) {
                ClearAppliedReceivablesFilter();
                return false;
            }

            function ClearAppliedReceivablesFilter() {
                var rgAppliedReceivables = $find("<%=rgAppliedReceivables.ClientID%>");
                var FilterRow = $telerik.$(rgAppliedReceivables.get_element()).find(".rgFilterRow");

                $telerik.findElement(FilterRow[0], "NAME").value = "";
                $telerik.findElement(FilterRow[0], "COMM_PLN_TYP_CODE").value = "";
                $telerik.findElement(FilterRow[0], "DUE_DATE").value = "";
                $telerik.findElement(FilterRow[0], "actual_premium_amount").value = "";
                $telerik.findElement(FilterRow[0], "actual_comm_amount").value = "";
                $telerik.findElement(FilterRow[0], "actual_headcount").value = "";
                $telerik.findElement(FilterRow[0], "end_date").value = "";
                $telerik.findElement(FilterRow[0], "proj_premium_amount").value = "";
                $telerik.findElement(FilterRow[0], "Proj_headcount").value = "";
                $telerik.findElement(FilterRow[0], "proj_comm_percent").value = "";
                $telerik.findElement(FilterRow[0], "proj_comm_amount").value = "";
                var rcbAutoFlag = $telerik.findControl(FilterRow[0], "rcbAutoFlag");
                if (rcbAutoFlag.get_value() != "All") {
                    rcbAutoFlag.findItemByText("All").select();
                }
                $telerik.findElement(FilterRow[0], "GLDate").value = "";
                rgAppliedReceivables.get_masterTableView().get_filterExpressions().clear();
                BindCommappliedReceivables();
            }

            function lnkShowHideFilterApplied_OnClientClick(sender) {
                var rgAppliedReceivables = $find("<%=rgAppliedReceivables.ClientID%>");
                if (sender.innerHTML == "Show Filter") {                    
                    rgAppliedReceivables.get_masterTableView().showFilterItem();
                    sender.innerHTML = "Hide Filter";
                    $telerik.findElement(rgAppliedReceivables.get_element(), "lnkClearFilterApplied").style.display = "";
                    $telerik.findElement(rgAppliedReceivables.get_element(), "tdAppRecClearFilter").style.display = "";
                    rgCommRecQuery_OnGridCreated($find("<%= rgAppliedReceivables.ClientID %>"), '');
                }
                else {
                    rgAppliedReceivables.get_masterTableView().hideFilterItem();
                    sender.innerHTML = "Show Filter";
                    $telerik.findElement(rgAppliedReceivables.get_element(), "lnkClearFilterApplied").style.display = "none";
                    $telerik.findElement(rgAppliedReceivables.get_element(), "tdAppRecClearFilter").style.display = "none";
                    ClearAppliedReceivablesFilter();
                }
                return false;
            }

            function rgAppliedReceivables_OnRowDataBound(sender, args) {
                var cbautogeneratedflag = args.get_item().findElement("cbautogeneratedflag");
                if (cbautogeneratedflag != null) {
                    if (args.get_dataItem()["auto_generated_flag"] == "Y") {
                        cbautogeneratedflag.checked = true;
                    }
                    else {
                        cbautogeneratedflag.checked = false;
                    }
                }
            }

            function rgCommRecQuery_OnRowDataBound(sender, args) {
                var COMM_REC_HDR_ID = args.get_dataItem()["COMM_REC_HDR_ID"];
                var REC_BCH_DATE = args.get_dataItem()["REC_BCH_DATE"];
                var CARRIER_NAME = args.get_dataItem()["CARRIER_NAME"];
                var DOC_NUM = args.get_dataItem()["DOC_NUM"];

                if (args.get_item().findElement("imgbtnAttachQuery") != null) {
                    args.get_item().findElement("imgbtnAttachQuery").setAttribute("RowIndex", args.get_item().get_itemIndexHierarchical());
                    args.get_item().findElement("imgbtnAttachQuery").setAttribute("COMM_REC_HDR_ID", COMM_REC_HDR_ID);
                    args.get_item().findElement("imgbtnAttachQuery").setAttribute("REC_BCH_DATE", REC_BCH_DATE);
                    args.get_item().findElement("imgbtnAttachQuery").setAttribute("CARRIER_NAME", CARRIER_NAME);
                    args.get_item().findElement("imgbtnAttachQuery").setAttribute("DOC_NUM", DOC_NUM);
                }
                return false;
            }

            function imgbtnAttachQuery_OnClientClick(sender) {
                var masterTableView = $find("<%= rgCommRecQuery.ClientID %>").get_masterTableView();
                if (masterTableView.get_dataItems().length > 0) {
                    $find("<%= rgCommRecQuery.ClientID %>").clearSelectedItems();
                    masterTableView.get_dataItems()[sender.getAttribute("RowIndex")].set_selected(true);
                    document.getElementById("<%= ucClientAttachments.ClientID %>_rwAttachment_C_hfAttWndTitle").value = " Attachments - Document #: " + sender.getAttribute("DOC_NUM")
                                                + " / Batch Date: " + sender.getAttribute("REC_BCH_DATE") + " / Carrier Name: " + sender.getAttribute("CARRIER_NAME");
                    document.getElementById("<%= ucClientAttachments.ClientID %>" + "_hfCurrentContextAttchmtId").value = "COMM_REC_HDR_ID"
                    document.getElementById("<%= ucClientAttachments.ClientID %>" + "_hfComRecHdrId").value = sender.getAttribute("COMM_REC_HDR_ID");
                    document.getElementById("<%= ucClientAttachments.ClientID %>" + "_hfShowHierarchy").value = "N";
                    var grid_window = $find("<%= ucClientAttachments.ClientID %>_rwAttachment_C_rgAttachment");
                    $telerik.findElement(grid_window.get_element(), "AddNewRecordButton").style.display = "none";
                    $telerik.findElement(grid_window.get_element(), "InitInsertButton").style.display = "none";
                    grid_window.get_masterTableView().hideColumn(3);
                    grid_window.get_masterTableView().hideColumn(9);
                    $find("<%= ucClientAttachments.ClientID %>_rwAttachment").show();
                    GetBindAttachments();
                    return false;
                }
            }

                function imgExportToPdf_OnClientClick(sender) {                    
                    $find('<%= ralpCommReceipt.ClientID %>').show('<%= tblCommissionReceipt.ClientID %>');
                    var AppComRecHdrID = $find("<%=rgCommRecQuery.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("COMM_REC_HDR_ID");
                    var paramList = "+P_COMM_REC_HDR_ID=" + AppComRecHdrID + "+P_ORDERBY=" + "GD" + "+P_SHOW_SUBTOTAL=" + "Y";
                    var reportName = "CommReceiptApplyDetail";
                    if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                        var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                        var i;
                        for (i = 0; i < radioLength; i++) {
                            if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                    PageMethods.RunCommissionReceiptsReport(reportName, paramList, RunReportSuccess, RunReportFailure);
                                    break;
                                }
                                else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                    wsBackStage.GetReportFileName("comm_receipt_apply_detail", "PDF", paramList, RunReportSuccess, RunReportFailure);
                                    break;
                                }
                            }
                        }
                    }
                    //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"
                    else {
                        if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                            wsBackStage.GetReportFileName("comm_receipt_apply_detail", "PDF", paramList, RunReportSuccess, RunReportFailure);
                        }
                        else {
                            PageMethods.RunCommissionReceiptsReport(reportName, paramList, RunReportSuccess, RunReportFailure);
                        }
                    }
                }             
                
            </script>
        </telerik:RadScriptBlock>
        <telerik:RadScriptBlock ID="rsbReceivables" runat="server">
            <script type="text/javascript">
                var l_comm_rcv_id = "";
                function Receivables_OnGridCreated(sender, args) {
                    var browserWinHeight;
                    browserWinHeight = window.innerHeight;
                    BrowserWinHeight = browserWinHeight - 200;
                    var decidedHt = BrowserWinHeight * 0.38;
                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                    if (scrollArea != null) {
                        if (decidedHt > dataHeight) {
                            scrollArea.style.height = dataHeight + 17 + "px";
                        }
                        else {
                            scrollArea.style.height = decidedHt + "px";
                        }
                    }
                }

                function commissionReceipts_OnKeyDown(sender, event) {
                    if (sender.id.toString() == "rgCommRecQuery" && event.keyCode == 119) {
                        document.activeElement.blur();
                        setTimeout(function () {
                            $telerik.findElement($find("<%= rgCommRecQuery.ClientID %>").get_element(), "rbCommReceiptQuery").click();
                        }, 50);
                    }
                    if (sender.id.toString() == "rgReceivableQuery" && event.keyCode == 119) {
                        document.activeElement.blur();
                        setTimeout(function () {
                            $find("<%= rbReceGetRecord.ClientID  %>").click();
                        }, 50);

                        return false;
                    }
                }

                function rbReceGetRecord_OnClientClicked(sender, args) {
                    if (($find("<%= ucCommGroupForGrid.ClientID%>_rcbCommGroups").get_value() == "") && ($find("<%= rtbRecePolicyNumber.ClientID %>").get_value() == "")) {
                    alert("Please select Group Name or Policy Number");
                    return false;
                }
                else {
                    BindCommReceiptsReceivables();
                }
            }

            function getFilterExpressionRecv() {
                var FilterExpressionReceivables = "";
                var l_filterExpression = "";

                var rgReceivableQuery = $find("<%= rgReceivableQuery.ClientID%>");
                var FilterRow = $telerik.$(rgReceivableQuery.get_element()).find(".rgFilterRow");

                var GROUP_NAME = $telerik.findElement(FilterRow[0], "GROUP_NAME");
                var POLICY_NUMBER = $telerik.findElement(FilterRow[0], "POLICY_NUMBER");
                var COMM_PLN_TYP_CODE = $telerik.findElement(FilterRow[0], "COMM_PLN_TYP_CODE");
                var CARRIER_NAME = $telerik.findElement(FilterRow[0], "CARRIER_NAME");
                var AGENT_PTY_NUM = $telerik.findElement(FilterRow[0], "AGENT_PTY_NUM");
                var START_DATE = $telerik.findElement(FilterRow[0], "START_DATE");
                var DOC_NUM = $telerik.findElement(FilterRow[0], "DOC_NUM");
                var CHECK_AMOUNT = $telerik.findElement(FilterRow[0], "CHECK_AMOUNT");
                var REC_BCH_DATE = $telerik.findElement(FilterRow[0], "REC_BCH_DATE");
                var STATEMENT_DATE = $telerik.findElement(FilterRow[0], "STATEMENT_DATE");
                var ACTUAL_PREMIUM_AMOUNT = $telerik.findElement(FilterRow[0], "ACTUAL_PREMIUM_AMOUNT");
                var ACTUAL_COMM_PERCENT = $telerik.findElement(FilterRow[0], "ACTUAL_COMM_PERCENT");
                var ACTUAL_COMM_AMOUNT = $telerik.findElement(FilterRow[0], "ACTUAL_COMM_AMOUNT");
                var ACTUAL_HEADCOUNT = $telerik.findElement(FilterRow[0], "ACTUAL_HEADCOUNT");
                var PROJ_PREMIUM_AMOUNT = $telerik.findElement(FilterRow[0], "PROJ_PREMIUM_AMOUNT");
                var PROJ_COMM_AMOUNT = $telerik.findElement(FilterRow[0], "PROJ_COMM_AMOUNT");
                var PROJ_HEADCOUNT = $telerik.findElement(FilterRow[0], "PROJ_HEADCOUNT");
                var PROJ_COMM_PERCENT = $telerik.findElement(FilterRow[0], "PROJ_COMM_PERCENT");
                var rcbauto = $telerik.findControl(FilterRow[0], "rcbAutoFlag");
                var CREATED_BY = $telerik.findElement(FilterRow[0], "CREATED_BY");
                var CREATION_DATE = $telerik.findElement(FilterRow[0], "CREATION_DATE");
                var REMARKS = $telerik.findElement(FilterRow[0], "REMARKS");
                var END_DATE = $telerik.findElement(FilterRow[0], "END_DATE");
                var GL_DATE = $telerik.findElement(FilterRow[0], "GL_DATE");
                var COMM_PLN_TYP_DESC = $telerik.findElement(FilterRow[0], "COMM_PLN_TYP_DESC");


                if (GROUP_NAME.value != "") {
                    FilterExpressionReceivables = getFilterQuery("GROUP_NAME", GROUP_NAME.value, rgReceivableQuery.get_masterTableView().getColumnByUniqueName("GROUP_NAME").get_filterFunction());
                    if (FilterExpressionReceivables != "") {
                        l_filterExpression = l_filterExpression + " AND " + FilterExpressionReceivables;
                    }
                }
                if (POLICY_NUMBER.value != "") {
                    FilterExpressionReceivables = getFilterQuery("POLICY_NUMBER", POLICY_NUMBER.value, rgReceivableQuery.get_masterTableView().getColumnByUniqueName("POLICY_NUMBER").get_filterFunction());
                    if (FilterExpressionReceivables != "") {
                        l_filterExpression = l_filterExpression + " AND " + FilterExpressionReceivables;
                    }
                }
                if (COMM_PLN_TYP_CODE.value != "") {
                    FilterExpressionReceivables = getFilterQuery("COMM_PLN_TYP_CODE", COMM_PLN_TYP_CODE.value, rgReceivableQuery.get_masterTableView().getColumnByUniqueName("COMM_PLN_TYP_CODE").get_filterFunction());
                    if (FilterExpressionReceivables != "") {
                        l_filterExpression = l_filterExpression + " AND " + FilterExpressionReceivables;
                    }
                }
                if (CARRIER_NAME.value != "") {
                    FilterExpressionReceivables = getFilterQuery("CARRIER_NAME", CARRIER_NAME.value, rgReceivableQuery.get_masterTableView().getColumnByUniqueName("CARRIER_NAME").get_filterFunction());
                    if (FilterExpressionReceivables != "") {
                        l_filterExpression = l_filterExpression + " AND " + FilterExpressionReceivables;
                    }
                }
                if (AGENT_PTY_NUM.value != "") {
                    FilterExpressionReceivables = getFilterQuery("AGENT_PTY_NUM", AGENT_PTY_NUM.value, rgReceivableQuery.get_masterTableView().getColumnByUniqueName("AGENT_PTY_NUM").get_filterFunction());
                    if (FilterExpressionReceivables != "") {
                        l_filterExpression = l_filterExpression + " AND " + FilterExpressionReceivables;
                    }
                }
                if (START_DATE.value != "") {
                    FilterExpressionReceivables = getFilterQuery("START_DATE", new Date(START_DATE.value).format("dd-MMM-yy"), rgReceivableQuery.get_masterTableView().getColumnByUniqueName("START_DATE").get_filterFunction());
                    if (FilterExpressionReceivables != "") {
                        l_filterExpression = l_filterExpression + " AND " + FilterExpressionReceivables;
                    }
                }
                if (DOC_NUM.value != "") {
                    FilterExpressionReceivables = getFilterQuery("DOC_NUM", DOC_NUM.value, rgReceivableQuery.get_masterTableView().getColumnByUniqueName("DOC_NUM").get_filterFunction());
                    if (FilterExpressionReceivables != "") {
                        l_filterExpression = l_filterExpression + " AND " + FilterExpressionReceivables;
                    }
                }
                if (CHECK_AMOUNT.value != "") {
                    FilterExpressionReceivables = getFilterQuery("CHECK_AMOUNT", CHECK_AMOUNT.value, rgReceivableQuery.get_masterTableView().getColumnByUniqueName("CHECK_AMOUNT").get_filterFunction());
                    if (FilterExpressionReceivables != "") {
                        l_filterExpression = l_filterExpression + " AND " + FilterExpressionReceivables;
                    }
                }
                if (REC_BCH_DATE.value != "") {
                    FilterExpressionReceivables = getFilterQuery("REC_BCH_DATE", new Date(REC_BCH_DATE.value).format("dd-MMM-yy"), rgReceivableQuery.get_masterTableView().getColumnByUniqueName("REC_BCH_DATE").get_filterFunction());
                    if (FilterExpressionReceivables != "") {
                        l_filterExpression = l_filterExpression + " AND " + FilterExpressionReceivables;
                    }
                }
                if (STATEMENT_DATE.value != "") {
                    FilterExpressionReceivables = getFilterQuery("STATEMENT_DATE", new Date(STATEMENT_DATE.value).format("dd-MMM-yy"), rgReceivableQuery.get_masterTableView().getColumnByUniqueName("STATEMENT_DATE").get_filterFunction());
                    if (FilterExpressionReceivables != "") {
                        l_filterExpression = l_filterExpression + " AND " + FilterExpressionReceivables;
                    }
                }
                if (ACTUAL_PREMIUM_AMOUNT.value != "") {
                    FilterExpressionReceivables = getFilterQuery("ACTUAL_PREMIUM_AMOUNT", ACTUAL_PREMIUM_AMOUNT.value, rgReceivableQuery.get_masterTableView().getColumnByUniqueName("ACTUAL_PREMIUM_AMOUNT").get_filterFunction());
                    if (FilterExpressionReceivables != "") {
                        l_filterExpression = l_filterExpression + " AND " + FilterExpressionReceivables;
                    }
                }
                if (ACTUAL_COMM_AMOUNT.value != "") {
                    FilterExpressionReceivables = getFilterQuery("ACTUAL_COMM_AMOUNT", ACTUAL_COMM_AMOUNT.value, rgReceivableQuery.get_masterTableView().getColumnByUniqueName("ACTUAL_COMM_AMOUNT").get_filterFunction());
                    if (FilterExpressionReceivables != "") {
                        l_filterExpression = l_filterExpression + " AND " + FilterExpressionReceivables;
                    }
                }
                if (ACTUAL_COMM_PERCENT.value != "") {
                    FilterExpressionReceivables = getFilterQuery("ACTUAL_COMM_PERCENT", ACTUAL_COMM_PERCENT.value, rgReceivableQuery.get_masterTableView().getColumnByUniqueName("ACTUAL_COMM_PERCENT").get_filterFunction());
                    if (FilterExpressionReceivables != "") {
                        l_filterExpression = l_filterExpression + " AND " + FilterExpressionReceivables;
                    }
                }
                if (ACTUAL_HEADCOUNT.value != "") {
                    FilterExpressionReceivables = getFilterQuery("ACTUAL_HEADCOUNT", ACTUAL_HEADCOUNT.value, rgReceivableQuery.get_masterTableView().getColumnByUniqueName("ACTUAL_HEADCOUNT").get_filterFunction());
                    if (FilterExpressionReceivables != "") {
                        l_filterExpression = l_filterExpression + " AND " + FilterExpressionReceivables;
                    }
                }
                if (PROJ_PREMIUM_AMOUNT.value != "") {
                    FilterExpressionReceivables = getFilterQuery("PROJ_PREMIUM_AMOUNT", PROJ_PREMIUM_AMOUNT.value, rgReceivableQuery.get_masterTableView().getColumnByUniqueName("PROJ_PREMIUM_AMOUNT").get_filterFunction());
                    if (FilterExpressionReceivables != "") {
                        l_filterExpression = l_filterExpression + " AND " + FilterExpressionReceivables;
                    }
                }

                if (PROJ_COMM_AMOUNT.value != "") {
                    FilterExpressionReceivables = getFilterQuery("PROJ_COMM_AMOUNT", PROJ_COMM_AMOUNT.value, rgReceivableQuery.get_masterTableView().getColumnByUniqueName("PROJ_COMM_AMOUNT").get_filterFunction());
                    if (FilterExpressionReceivables != "") {
                        l_filterExpression = l_filterExpression + " AND " + FilterExpressionReceivables;
                    }
                }
                if (PROJ_HEADCOUNT.value != "") {
                    FilterExpressionReceivables = getFilterQuery("PROJ_HEADCOUNT", PROJ_HEADCOUNT.value, rgReceivableQuery.get_masterTableView().getColumnByUniqueName("PROJ_HEADCOUNT").get_filterFunction());
                    if (FilterExpressionReceivables != "") {
                        l_filterExpression = l_filterExpression + " AND " + FilterExpressionReceivables;
                    }
                }
                if (PROJ_COMM_PERCENT.value != "") {
                    FilterExpressionReceivables = getFilterQuery("PROJ_COMM_PERCENT", PROJ_COMM_PERCENT.value, rgReceivableQuery.get_masterTableView().getColumnByUniqueName("PROJ_COMM_PERCENT").get_filterFunction());
                    if (FilterExpressionReceivables != "") {
                        l_filterExpression = l_filterExpression + " AND " + FilterExpressionReceivables;
                    }
                }
                if (rcbauto.get_value() != "") {
                    var FilterFunction = "";
                    if (rcbauto.get_value() == "All") {
                        FilterFunction = "NoFilter";
                    }
                    else {
                        FilterFunction = "EqualTo";
                    }
                    FilterExpressionReceivables = getFilterQuery("auto_generated_flag", rcbauto.get_value(), FilterFunction);
                    if (FilterExpressionReceivables != "") {
                        l_filterExpression = l_filterExpression + " AND " + FilterExpressionReceivables;
                    }
                }
                if (CREATED_BY.value != "") {
                    FilterExpressionReceivables = getFilterQuery("CREATED_BY", CREATED_BY.value, rgReceivableQuery.get_masterTableView().getColumnByUniqueName("CREATED_BY").get_filterFunction());
                    if (FilterExpressionReceivables != "") {
                        l_filterExpression = l_filterExpression + " AND " + FilterExpressionReceivables;
                    }
                }
                if (CREATION_DATE.value != "") {
                    FilterExpressionReceivables = getFilterQuery("CREATION_DATE", new Date(CREATION_DATE.value).format("dd-MMM-yy"), rgReceivableQuery.get_masterTableView().getColumnByUniqueName("CREATION_DATE").get_filterFunction());
                    if (FilterExpressionReceivables != "") {
                        l_filterExpression = l_filterExpression + " AND " + FilterExpressionReceivables;
                    }
                }
                if (REMARKS.value != "") {
                    FilterExpressionReceivables = getFilterQuery("REMARKS", REMARKS.value, rgReceivableQuery.get_masterTableView().getColumnByUniqueName("REMARKS").get_filterFunction());
                    if (FilterExpressionReceivables != "") {
                        l_filterExpression = l_filterExpression + " AND " + FilterExpressionReceivables;
                    }
                }
                if (END_DATE.value != "") {
                    FilterExpressionReceivables = getFilterQuery("END_DATE", new Date(END_DATE.value).format("dd-MMM-yy"), rgReceivableQuery.get_masterTableView().getColumnByUniqueName("END_DATE").get_filterFunction());
                    if (FilterExpressionReceivables != "") {
                        l_filterExpression = l_filterExpression + " AND " + FilterExpressionReceivables;
                    }
                }
                if (GL_DATE.value != "") {
                    FilterExpressionReceivables = getFilterQuery("GL_DATE", new Date(GL_DATE.value).format("dd-MMM-yy"), rgReceivableQuery.get_masterTableView().getColumnByUniqueName("GL_DATE").get_filterFunction());
                    if (FilterExpressionReceivables != "") {
                        l_filterExpression = l_filterExpression + " AND " + FilterExpressionReceivables;
                    }
                }
                if (COMM_PLN_TYP_DESC.value != "") {
                    FilterExpressionReceivables = getFilterQuery("COMM_PLN_TYP_DESC", COMM_PLN_TYP_DESC.value, rgReceivableQuery.get_masterTableView().getColumnByUniqueName("COMM_PLN_TYP_DESC").get_filterFunction());
                    if (FilterExpressionReceivables != "") {
                        l_filterExpression = l_filterExpression + " AND " + FilterExpressionReceivables;
                    }
                }

                return l_filterExpression;
            }



            function BindCommReceiptsReceivables() {
                $find('<%= ralpCommReceipt.ClientID %>').show('<%= tblCommissionReceipt.ClientID %>');
                var rgReceivableQuery = $find("<%= rgReceivableQuery.ClientID%>").get_masterTableView();
                var FilterExp = getFilterExpressionRecv();
                PageMethods.GetCommReceiptsReceivables(rgReceivableQuery.get_currentPageIndex(), rgReceivableQuery.get_pageSize(), rgReceivableQuery.get_sortExpressions().toString(),
                 FilterExp, $find("<%= ucCommGroupForGrid.ClientID%>_rcbCommGroups").get_text(), $find("<%= rtbRecePolicyNumber.ClientID %>").get_value(),
                 GetCommReceiptsReceivablesSuccess, GetCommReceiptsReceivablesFailure);
                return false;
                }


                function GetCommReceiptsReceivablesSuccess(Result) {
                    var rgReceivableQuery = $find("<%= rgReceivableQuery.ClientID%>").get_masterTableView();
                    if (Result.length > 0) {
                        if (Result[0].ErrMsg == "SUCCESS") {
                            rgReceivableQuery.set_virtualItemCount(Result[0].RowCount);
                            rgReceivableQuery.set_dataSource(Result)
                            rgReceivableQuery.clearSelectedItems();
                            rgReceivableQuery.dataBind();
                            Receivables_OnGridCreated($find("<%= rgReceivableQuery.ClientID%>"), '');
                            if (rgReceivableQuery.get_selectedItems().length == 0)
                                rgReceivableQuery.selectItem(rgReceivableQuery.get_dataItems()[0].get_element());
                        }
                        else {
                            alert(Result[0].ErrMsg);
                        }
                    }
                    else {
                        BindEmptyReceiptsReceivables();
                        BindEmptyCommReceiptsRecTrans();
                    }
                    $find('<%= ralpCommReceipt.ClientID %>').hide('<%= tblCommissionReceipt.ClientID %>');
                }

                function GetCommReceiptsReceivablesFailure(Result) {
                    alert(Result.get_message());
                    $find('<%= ralpCommReceipt.ClientID %>').hide('<%= tblCommissionReceipt.ClientID %>');
                }

                function rgReceivableQuery_OnCommand(sender, args) {
                    args.set_cancel(true);
                    if (($find("<%= ucCommGroupForGrid.ClientID%>_rcbCommGroups").get_value() == "") && ($find("<%= rtbRecePolicyNumber.ClientID %>").get_value() == "")) {
                    BindEmptyReceiptsReceivables();
                    BindEmptyCommReceiptsRecTrans();
                    return false;
                }
                if (args.get_commandName() == "Filter" || args.get_commandName() == "Sort" || args.get_commandName() == "Page" || args.get_commandName() == "PageSize") {
                    $find("<%= rgReceivableQuery.ClientID%>").get_masterTableView().clearSelectedItems();
                    BindCommReceiptsReceivables();
                }
            }

            function BindEmptyReceiptsReceivables() {
                var rgReceivableQuery = $find("<%= rgReceivableQuery.ClientID%>").get_masterTableView();
                rgReceivableQuery.clearSelectedItems();
                rgReceivableQuery.set_virtualItemCount(0);
                rgReceivableQuery.set_dataSource(new Array());
                rgReceivableQuery.dataBind();
                Receivables_OnGridCreated($find("<%= rgReceivableQuery.ClientID %>"), '');
            }

            function BindCommReceiptsRecTrans() {
                $find('<%= ralpCommReceipt.ClientID %>').show('<%= tblCommissionReceipt.ClientID %>');
                var rgRecTrans = $find("<%= rgRecTrans.ClientID %>").get_masterTableView();
                PageMethods.GetCommReceiptsRecTrans(l_comm_rcv_id, rgRecTrans.get_filterExpressions().toList(), rgRecTrans.get_sortExpressions().toString(),
                                                    GetCommReceiptsRecTransSuccess, GetCommReceiptsRecTransFailure);
                return false;
            }

            function GetCommReceiptsRecTransSuccess(Result) {
                var rgRecTrans = $find("<%= rgRecTrans.ClientID %>").get_masterTableView();
                if (Result.length > 0) {
                    if (Result[0].ErrMsg == "SUCCESS") {
                        rgRecTrans.set_virtualItemCount(Result[0].RowCount);
                        rgRecTrans.clearSelectedItems();
                        rgRecTrans.set_dataSource(Result);
                        rgRecTrans.dataBind();
                        Receivables_OnGridCreated($find("<%= rgRecTrans.ClientID%>"), '');
                        if (rgRecTrans.get_selectedItems().length == 0)
                            rgRecTrans.selectItem(rgRecTrans.get_dataItems()[0].get_element());
                    }
                    else {
                        alert(Result[0].ErrMsg);
                    }
                }
                else {
                    BindEmptyCommReceiptsRecTrans();
                }
                $find('<%= ralpCommReceipt.ClientID %>').hide('<%= tblCommissionReceipt.ClientID %>');
            }

            function GetCommReceiptsRecTransFailure(Result) {
                $find('<%= ralpCommReceipt.ClientID %>').hide('<%= tblCommissionReceipt.ClientID %>');
                alert(Result.get_message());
            }

            function BindEmptyCommReceiptsRecTrans() {
                var rgRecTrans = $find("<%= rgRecTrans.ClientID%>").get_masterTableView();
                rgRecTrans.clearSelectedItems();
                rgRecTrans.set_virtualItemCount(0);
                rgRecTrans.set_dataSource(new Array());
                rgRecTrans.dataBind();
                Receivables_OnGridCreated($find("<%= rgRecTrans.ClientID %>"), '');
            }

            function rgRecTrans_OnCommand(sender, args) {
                args.set_cancel(true);
                if (args.get_commandName() == "Filter" || args.get_commandName() == "Sort") {
                    if ($find("<%= rgReceivableQuery.ClientID%>").get_masterTableView().get_selectedItems().length == 0) {
                        BindEmptyCommReceiptsRecTrans();
                        return false;
                    }
                    else {
                        $find("<%= rgRecTrans.ClientID%>").get_masterTableView().clearSelectedItems();
                        BindCommReceiptsRecTrans();
                    }
                }
            }

            function rgReceivableQuery_OnRowSelecting(sender, args) {
                l_comm_rcv_id = args.getDataKeyValue("comm_rcv_id");
                BindCommReceiptsRecTrans();
            }

            function rgReceivableQuery_OnRowDataBound(sender, args) {
                var cbAutoFlag = args.get_item().findElement("cbAutoFlag")
                if (cbAutoFlag != null) {
                    if (args.get_dataItem()["auto_generated_flag"] == "Y") {
                        cbAutoFlag.checked = true;
                    }
                    else {
                        cbAutoFlag.checked = false;
                    }
                }
            }

            function lnkCommRecClrFilter_OnClientClick(sender, args) {
                ClearReceivablesFilter();
                return false;
            }


            function ClearReceivablesFilter() {
                if (($find("<%= ucCommGroupForGrid.ClientID%>_rcbCommGroups").get_value() == "") && ($find("<%= rtbRecePolicyNumber.ClientID %>").get_value() == "")) {
                    BindEmptyReceiptsReceivables();
                    BindEmptyCommReceiptsRecTrans();
                    return false;
                }
                var rgReceivableQuery = $find("<%= rgReceivableQuery.ClientID %>");
                var filterRow = $telerik.$(rgReceivableQuery.get_element()).find(".rgFilterRow");

                $telerik.findElement(filterRow[0], "GROUP_NAME").value = "";
                $telerik.findElement(filterRow[0], "POLICY_NUMBER").value = "";
                $telerik.findElement(filterRow[0], "COMM_PLN_TYP_CODE").value = "";
                $telerik.findElement(filterRow[0], "CARRIER_NAME").value = "";
                $telerik.findElement(filterRow[0], "AGENT_PTY_NUM").value = "";
                $telerik.findElement(filterRow[0], "START_DATE").value = "";
                $telerik.findElement(filterRow[0], "DOC_NUM").value = "";
                $telerik.findElement(filterRow[0], "CHECK_AMOUNT").value = "";
                $telerik.findElement(filterRow[0], "REC_BCH_DATE").value = "";
                $telerik.findElement(filterRow[0], "STATEMENT_DATE").value = "";
                $telerik.findElement(filterRow[0], "ACTUAL_PREMIUM_AMOUNT").value = "";
                $telerik.findElement(filterRow[0], "ACTUAL_COMM_AMOUNT").value = "";
                $telerik.findElement(filterRow[0], "ACTUAL_COMM_PERCENT").value = "";
                $telerik.findElement(filterRow[0], "ACTUAL_HEADCOUNT").value = "";
                $telerik.findElement(filterRow[0], "PROJ_PREMIUM_AMOUNT").value = "";
                $telerik.findElement(filterRow[0], "PROJ_COMM_AMOUNT").value = "";
                $telerik.findElement(filterRow[0], "PROJ_HEADCOUNT").value = "";
                $telerik.findElement(filterRow[0], "PROJ_COMM_PERCENT").value = "";
                $telerik.findElement(filterRow[0], "CREATED_BY").value = "";
                $telerik.findElement(filterRow[0], "CREATION_DATE").value = "";
                $telerik.findElement(filterRow[0], "REMARKS").value = "";
                $telerik.findElement(filterRow[0], "END_DATE").value = "";
                $telerik.findElement(filterRow[0], "GL_DATE").value = "";
                $telerik.findElement(filterRow[0], "COMM_PLN_TYP_DESC").value = "";

                var rcbAutoFlag = $telerik.findControl(filterRow[0], "rcbAutoFlag");
                if (rcbAutoFlag.get_value() != "All") {
                    rcbAutoFlag.findItemByText("All").select();
                }

                rgReceivableQuery.get_masterTableView().get_filterExpressions().clear();
                BindCommReceiptsReceivables();
                return false;
            }

            function lnkCommRecShowHideFilter_OnClientClick(sender) {
                if (sender.innerHTML == "Show Filter") {
                    $find("<%= rgReceivableQuery.ClientID%>").get_masterTableView().showFilterItem();
                    sender.innerHTML = "Hide Filter";
                    $telerik.findElement($find("<%= rgReceivableQuery.ClientID%>").get_element(), "lnkCommRecClrFilter").style.display = "";
                    Receivables_OnGridCreated($find("<%= rgReceivableQuery.ClientID%>"), '');
                }
                else {
                    $find("<%= rgReceivableQuery.ClientID%>").get_masterTableView().hideFilterItem();
                    sender.innerHTML = "Show Filter";
                    $telerik.findElement($find("<%= rgReceivableQuery.ClientID%>").get_element(), "lnkCommRecClrFilter").style.display = "none";
                    ClearReceivablesFilter();
                }
                return false;
            }

            function imgRefreshCommRec_OnClientClick(sender, args) {
                if (($find("<%= ucCommGroupForGrid.ClientID%>_rcbCommGroups").get_value() == "") && ($find("<%= rtbRecePolicyNumber.ClientID %>").get_value() == "")) {
                    BindEmptyReceiptsReceivables();
                    BindEmptyCommReceiptsRecTrans();
                    return false;
                }
                BindCommReceiptsReceivables();
                return false;
            }

            function lnkRecTransShowHideFilter_OnClientClick(sender) {
                var rgRecTrans = $find("<%= rgRecTrans.ClientID %>");
                if (sender.innerHTML === "Show Filter") {
                    sender.innerHTML = "Hide Filter";
                    rgRecTrans.get_masterTableView().showFilterItem();
                    $telerik.findElement(rgRecTrans.get_element(), "lnkRecTransClearFilter").style.display = "";
                }
                else {
                    sender.innerHTML = "Show Filter";
                    rgRecTrans.get_masterTableView().hideFilterItem();
                    $telerik.findElement(rgRecTrans.get_element(), "lnkRecTransClearFilter").style.display = "none";
                    clearFilterRecTransReceipt();
                }
                return false;
            }

            function lnkRecTransClearFilter_OnClientClick(sender, args) {
                clearFilterRecTransReceipt();
                return false;
            }


            function clearFilterRecTransReceipt() {
                if ($find("<%= rgReceivableQuery.ClientID%>").get_masterTableView().get_selectedItems().length == 0) {
                    BindEmptyCommReceiptsRecTrans();
                    return false;
                }
                var rgRecTrans = $find("<%= rgRecTrans.ClientID %>");
                var filterRow = $telerik.$(rgRecTrans.get_element()).find(".rgFilterRow");

                $telerik.findElement(filterRow[0], "pty_num").value = "";
                $telerik.findElement(filterRow[0], "percentage").value = "";
                $telerik.findElement(filterRow[0], "amount").value = "";
                $telerik.findElement(filterRow[0], "gl_date").value = "";
                $telerik.findElement(filterRow[0], "exp_bch_id").value = "";

                rgRecTrans.get_masterTableView().get_filterExpressions().clear();
                BindCommReceiptsRecTrans();
                return false;
            }

            function imgRefreshRecTrans_OnClientClick(sender, args) {
                if ($find("<%= rgReceivableQuery.ClientID%>").get_masterTableView().get_selectedItems().length == 0) {
                    BindEmptyCommReceiptsRecTrans();
                    return false;
                }
                BindCommReceiptsRecTrans();
                return false;
            }

            </script>
        </telerik:RadScriptBlock>
        <uc:ucHotKeys ID="ucHotKeys" runat="server"></uc:ucHotKeys>
        <div>
            <table id="tblCommissionReceipt" runat="server" width="100%" style="table-layout: fixed">
                <tr>
                    <td>
                        <uc:ucClientAttachments ID="ucClientAttachments" runat="server" />
                        <asp:HiddenField ID="hfParam" runat="server" />
                        <telerik:RadButton ID="rbFile" runat="server" Style="display: none;" />
                        <asp:HiddenField ID="hfReceiptBatID" runat="server" />
                        <asp:HiddenField ID="hfRecBatIdToSel" runat="server" />
                        <asp:HiddenField ID="hfAppComRecHdrID" runat="server" />
                        <asp:HiddenField ID="hfAppPtyID" runat="server" />
                        <asp:HiddenField ID="hfStmtDate" runat="server" />
                        <asp:HiddenField ID="hfSelRecHdrID" runat="server" />
                        <asp:HiddenField ID="hfReqContext" runat="server" />
                        <telerik:RadTabStrip ID="rtsCommReceipt" runat="server" MultiPageID="rmpCommReceipts"
                            OnClientTabSelected="rtsCommReceipt_OnClientTabSelected" Width="100%" SelectedIndex="0"
                            OnClientTabSelecting="rtsCommReceipt_OnClientTabSelecting">
                            <Tabs>
                                <telerik:RadTab Text="Receipts" PageViewID="rpvCommissionReceipts" Value="Receipts"
                                    Selected="true">
                                </telerik:RadTab>
                                <telerik:RadTab Text="Apply" PageViewID="rpvApply" Value="Apply">
                                </telerik:RadTab>
                                <telerik:RadTab Text="Query" PageViewID="rpvQuery" Value="Query">
                                </telerik:RadTab>
                                <telerik:RadTab Text="Receivables" PageViewID="rpvReceivables" Value="Receivables">
                                </telerik:RadTab>
                            </Tabs>
                        </telerik:RadTabStrip>
                    </td>
                </tr>
                <tr>
                    <td>
                        <telerik:RadMultiPage ID="rmpCommReceipts" runat="server" SelectedIndex="0">
                            <telerik:RadPageView ID="rpvCommissionReceipts" runat="server">
                                <table id="tblCommissionReceipts" runat="server">
                                    <tr>
                                        <td>
                                            <table id="tblCommReceipts" runat="server">
                                                <tr>
                                                    <td valign="top"></td>
                                                    <td valign="top"></td>
                                                    <td valign="top">
                                                        <asp:Label ID="lblDate" runat="server" Text="Date" Font-Bold="true">
                                                        </asp:Label>
                                                    </td>
                                                    <td valign="top">
                                                        <asp:Label ID="lblInsDesc" runat="server" Text="Description" Font-Bold="true">
                                                        </asp:Label>
                                                    </td>
                                                    <td valign="top">
                                                        <asp:Label ID="lblGLDate" runat="server" Text="Gl Date" Font-Bold="true">
                                                        </asp:Label>
                                                    </td>
                                                    <td>
                                                        <asp:Label ID="lblBank" runat="server" Text="Bank" Font-Bold="true">
                                                        </asp:Label>
                                                    </td>
                                                    <td>
                                                        <asp:Label ID="lblBankDesc" runat="server" Text="Description" Font-Bold="true">
                                                        </asp:Label>
                                                    </td>
                                                </tr>
                                                <tr>
                                                    <td valign="top">
                                                        <asp:ImageButton ID="ibSearchReceipt" runat="server" ImageUrl="~/Picture/FindImage.jpg"
                                                            OnClientClick="return ibSearchBatches_OnClientClick(this);" Width="18px" TabIndex="1"
                                                            Height="18px" />
                                                    </td>
                                                    <td style="vertical-align: top;">
                                                        <asp:ImageButton ID="imgAddReceipt" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                            TabIndex="2" OnClientClick="return imgAddReceipt_OnClientClick(this)" ToolTip="Add"
                                                            Style="display: none;" />
                                                    </td>
                                                    <td valign="top" width="120px">
                                                        <telerik:RadDatePicker ID="rdpDate" runat="server" Width="100px" MaxDate="3000-01-01"
                                                            MinDate="1800-01-01">
                                                            <DateInput ID="diDate" runat="server" DateFormat="MM-dd-yyyy" TabIndex="3" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                            </DateInput>
                                                        </telerik:RadDatePicker>
                                                        <asp:Label ID="lblReqDate" runat="server" Text="*" ForeColor="Red" />
                                                    </td>
                                                    <td valign="top" width="220px">
                                                        <telerik:RadTextBox ID="rtbDesc" runat="server" Width="200px" TabIndex="4" MaxLength="60"
                                                            Style="text-transform: uppercase">
                                                        </telerik:RadTextBox>
                                                        <asp:Label ID="lblReqDesc" runat="server" Text="*" ForeColor="Red" />
                                                    </td>
                                                    <td valign="top" width="120px">
                                                        <telerik:RadDatePicker ID="rdpGlDate" runat="server" MinDate="1800-01-01" MaxDate="3000-01-01"
                                                            Width="100px">
                                                            <DateInput ID="digldate" runat="server" DateFormat="MM-dd-yyyy" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                                TabIndex="5">
                                                            </DateInput>
                                                        </telerik:RadDatePicker>
                                                        <asp:Label ID="lblReqGLDate" runat="server" Text="*" ForeColor="Red" />
                                                    </td>
                                                    <td valign="top" width="170px">
                                                        <telerik:RadComboBox ID="rcbGLAccount" runat="server" Width="80%" EnableLoadOnDemand="true"
                                                            OnClientItemsRequesting="rcbGLAccount_OnClientItemsRequesting" AutoPostBack="false"
                                                            OnClientKeyPressing="rcb_OnClientKeyPressing" OnClientSelectedIndexChanged="rcbGLAccount_OnClientSelectedIndexChaged"
                                                            OnClientItemsRequested="rcb_OnClientItemsRequested" OnClientDropDownClosed="rcbGLAccount_OnClientDropDownClosed"
                                                            MarkFirstMatch="true" DropDownWidth="330px" DataTextField="comm_gl_number" DataValueField="comm_acc_id"
                                                            AppendDataBoundItems="true" ChangeTextOnKeyBoardNavigation="true" HighlightTemplatedItems="true"
                                                            TabIndex="6">
                                                            <HeaderTemplate>
                                                                <table>
                                                                    <tr>
                                                                        <td style="width: 70px" valign="top">
                                                                            <asp:Label ID="lblGlAccHdr" runat="server" Text="GL Number"></asp:Label>
                                                                        </td>
                                                                        <td style="width: 70px" valign="top">
                                                                            <asp:Label ID="lblGLDescHdr" runat="server" Text="Description"></asp:Label>
                                                                        </td>
                                                                    </tr>
                                                                </table>
                                                            </HeaderTemplate>
                                                            <ClientItemTemplate>
                                                        <table>
                                                        <tr>
                                                           <td style="width: 70px; white-space:nowrap" valign="top" align="left">
                                                                #= Text #
                                                            </td>
                                                             <td style="width:70px; white-space: nowrap" valign="top" align="left">
                                                                #= Attributes.Description #
                                                            </td>
                                                        </tr>
                                                        </table>
                                                            </ClientItemTemplate>
                                                            <WebServiceSettings Path="CommissionReceipts.aspx" Method="GetGLAccount" />
                                                        </telerik:RadComboBox>
                                                        <asp:Label ID="lblReqBank" runat="server" Text="*" ForeColor="Red" />
                                                    </td>
                                                    <td valign="top" width="180px">
                                                        <telerik:RadTextBox ID="rtbBankDesc" runat="server" TabIndex="7" ReadOnly="true"
                                                            ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                                        </telerik:RadTextBox>
                                                        <asp:Label ID="lblReqBankDesc" runat="server" Text="*" ForeColor="Red" />
                                                    </td>
                                                    <td valign="top">
                                                        <telerik:RadButton ID="rbSave" runat="server" ValidationGroup="ValidateBatch" AutoPostBack="false"
                                                            CausesValidation="true" TabIndex="8" Text="Save" OnClientClicking="rbSaveUpdateDel_OnClientClicking">
                                                        </telerik:RadButton>
                                                    </td>
                                                    <td valign="top">
                                                        <telerik:RadButton ID="rbCancel" runat="server" Text="Cancel" TabIndex="9" AutoPostBack="false"
                                                            OnClientClicking="rbCancel_OnClientClicking">
                                                        </telerik:RadButton>
                                                    </td>
                                                    <td valign="top">
                                                        <telerik:RadButton ID="rbDelete" runat="server" Text="Delete" TabIndex="10" AutoPostBack="false"
                                                            OnClientClicking="rbSaveUpdateDel_OnClientClicking" Style="display: none;">
                                                        </telerik:RadButton>
                                                    </td>
                                                    <td valign="top">
                                                        <telerik:RadButton ID="rbPrint" runat="server" Text="Print" ToolTip="Enter value for Print"
                                                            TabIndex="11" ValidationGroup="ValidateBatch" AutoPostBack="false" OnClientClicking="rbPrint_OnClientClicking">
                                                        </telerik:RadButton>
                                                    </td>
                                                    <td valign="top">
                                                        <telerik:RadButton ID="rbClearBatches" runat="server" Text="Clear" ToolTip="Clear Batches"
                                                            TabIndex="12" ValidationGroup="ValidateBatch" AutoPostBack="false" OnClientClicking="rbClearBatches_OnClientClicking">
                                                        </telerik:RadButton>
                                                    </td>
                                                </tr>
                                            </table>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td height="30px">
                                            <table width="100%" style="table-layout: fixed;">
                                                <tr>
                                                    <td>
                                                        <telerik:RadGrid ID="rgCommReceipts" runat="server" GridLines="None" PagerStyle-AlwaysVisible="true"
                                                            AllowPaging="true" AllowFilteringByColumn="true" AllowSorting="true" Width="100%"
                                                            AllowAutomaticInserts="true" AllowAutomaticDeletes="true" AllowAutomaticUpdates="true"
                                                            PageSize="50" onkeyDown="return rgCommReceipts_onkeyDown(this,event);">
                                                            <ValidationSettings ValidationGroup="vgCommReceipt" />
                                                            <ClientSettings Selecting-AllowRowSelect="true" EnablePostBackOnRowClick="false">
                                                                <ClientEvents OnGridCreated="rgCommReceipts_OnGridCreated" OnCommand="rgCommReceipts_OnCommand"
                                                                    OnRowDataBound="rgCommReceipts_OnRowDataBound" OnBatchEditOpened="rgCommReceipts_OnBatchEditOpened"
                                                                    OnBatchEditClosed="rgCommReceipts_OnBatchEditClosed" OnBatchEditCellValueChanged="rgCommReceipts_OnBatchEditCellValueChanged" />
                                                                <Scrolling AllowScroll="true" UseStaticHeaders="true" FrozenColumnsCount="1" />
                                                            </ClientSettings>
                                                            <MasterTableView AutoGenerateColumns="False" AllowMultiColumnSorting="true" EditMode="Batch"
                                                                TableLayout="Fixed" DataKeyNames="commRecHdrID" CommandItemDisplay="top" ClientDataKeyNames="commRecHdrID,partiesName,carrierPtyID,docNum,paymentType,amount,docDate,receivedDate,stmtDate,PartiesNum">
                                                                <BatchEditingSettings EditType="Row" OpenEditingEvent="Click" />
                                                                <CommandItemSettings RefreshText="commRecHdrID,partiesName,carrierPtyID,docNum,paymentType,amount,docDate,receivedDate,stmtDate,PartiesNum" />
                                                                <CommandItemTemplate>
                                                                    <table width="100%">
                                                                        <tr>
                                                                            <td style="white-space: nowrap;">
                                                                                <asp:ImageButton ID="ibAddNewReceipt" runat="server" ImageUrl="~\Picture\AddRecord.gif"
                                                                                    CommandName="InitInsert" OnClientClick="return AddNewReceipt_Click(this);" TabIndex="12" />
                                                                            </td>
                                                                            <td style="white-space: nowrap;">
                                                                                <asp:LinkButton ID="lbAddNewReceipt" runat="server" Text="Add Receipt" OnClientClick="return AddNewReceipt_Click(this);"
                                                                                    CommandName="InitInsert" TabIndex="13"></asp:LinkButton>
                                                                            </td>
                                                                            <td style="padding-left: 10px; white-space: nowrap;">
                                                                                <asp:ImageButton ID="ibSaveChanges" runat="server" ImageUrl="~\Picture\Save.gif"
                                                                                    OnClientClick="return SaveReceipts_OnClientClick(this);" TabIndex="14" />
                                                                            </td>
                                                                            <td style="white-space: nowrap;">
                                                                                <asp:LinkButton ID="lbSaveChanges" runat="server" Text="Save changes" OnClientClick="return SaveReceipts_OnClientClick(this);"
                                                                                    TabIndex="15"></asp:LinkButton>
                                                                            </td>
                                                                            <td style="padding-left: 10px; white-space: nowrap;">
                                                                                <asp:ImageButton ID="ibCancelChanges" runat="server" ImageUrl="~\Picture\Cancel.gif"
                                                                                    TabIndex="16" OnClientClick="return CancelReceipts_OnClientClick(this);" />
                                                                            </td>
                                                                            <td style="white-space: nowrap;">
                                                                                <asp:LinkButton ID="lbCancelChanges" runat="server" Text="Cancel changes" OnClientClick="return CancelReceipts_OnClientClick(this);"
                                                                                    TabIndex="17"></asp:LinkButton>
                                                                            </td>
                                                                            <td align="right" style="width: 94%; white-space: nowrap;">
                                                                                <asp:LinkButton ID="lbClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                                                    TabIndex="18" OnClientClick="return lbClearFilter_OnClientClick(this);">
                                                                                </asp:LinkButton>
                                                                            </td>
                                                                            <td align="right" style="width: 40%; white-space: nowrap;">
                                                                                <asp:LinkButton ID="lbShowHideFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"
                                                                                    TabIndex="19" OnClientClick="return lbShowHideFilter_OnClientClick(this);">
                                                                                </asp:LinkButton>
                                                                            </td>
                                                                            <td align="right" style="white-space: nowrap; width: 25px">
                                                                                <asp:ImageButton ID="imgHotKeys" runat="server" OnClientClick="return false" OnMouseOver="return imgHotKeys_OnMouseOver(this);"
                                                                                    ImageUrl="~/Picture/HotKeys.png" Height="18px" Width="18px" />
                                                                            </td>
                                                                            <td align="right" width="5%" style="white-space: nowrap;">
                                                                                <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                                    Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" OnClientClick="return imgRefreshReceipt_OnClientClick(this);"
                                                                                    TabIndex="20" />
                                                                            </td>
                                                                        </tr>
                                                                    </table>
                                                                </CommandItemTemplate>
                                                                <Columns>
                                                                    <telerik:GridTemplateColumn ItemStyle-VerticalAlign="Top" Display="true" UniqueName="attchment"
                                                                        AllowFiltering="false" AllowSorting="false">
                                                                        <ItemTemplate>
                                                                            <asp:ImageButton ID="imgbtnAttach" runat="server" ToolTip="Attachment" ImageUrl="~/Picture/paper_clip.png"
                                                                                Width="18px" Height="18px" OnClientClick="return imgbtnAttach_OnClientClick(this);" />
                                                                        </ItemTemplate>
                                                                        <HeaderStyle Width="30px" VerticalAlign="Top"></HeaderStyle>
                                                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" />
                                                                    </telerik:GridTemplateColumn>
                                                                    <telerik:GridTemplateColumn DataField="partiesName" FilterControlAltText="Filter partiesName column"
                                                                        DataType="System.String" HeaderText="Carrier" SortExpression="partiesName" UniqueName="partiesName"
                                                                        AutoPostBackOnFilter="true" FilterControlWidth="70%" CurrentFilterFunction="StartsWith">
                                                                        <ClientItemTemplate>
                                                                        #= partiesName #
                                                                        </ClientItemTemplate>
                                                                        <InsertItemTemplate>
                                                                            <table cellpadding="0" cellspacing="0" style="border-style: none;">
                                                                                <tr align="center">
                                                                                    <td style="border-style: none; vertical-align: top; padding-left: 0px">
                                                                                        <telerik:RadComboBox ID="rcbParties" runat="server" Height="300px" OnClientKeyPressing="rcb_OnClientKeyPressing"
                                                                                            onkeyDown="return rcbParties_onkeyDown(this,event);" HighlightTemplatedItems="true"
                                                                                            EnableTextSelection="true" EnableVirtualScrolling="true" DataTextField="name"
                                                                                            TabIndex="21" MarkFirstMatch="true" Filter="StartsWith" AutoPostBack="false"
                                                                                            Width="230px" AppendDataBoundItems="true" OnClientDropDownClosed="rcbParty_OnClientDropDownClosed"
                                                                                            ChangeTextOnKeyBoardNavigation="true" DataValueField="pty_id" EnableLoadOnDemand="true"
                                                                                            OnClientItemsRequesting="rcbPartySearch_OnClientItemsRequesting" OnClientItemsRequested="rcb_OnClientItemsRequested"
                                                                                            DropDownWidth="400px">
                                                                                            <WebServiceSettings Method="GetCommParties" Path="CommissionReceipts.aspx" />
                                                                                            <HeaderTemplate>
                                                                                                <table>
                                                                                                    <tr>
                                                                                                        <td align="left" style="width: 200px;" valign="top">
                                                                                                            <asp:Label ID="lblName" runat="server" Text="Name">
                                                                                                            </asp:Label>
                                                                                                        </td>
                                                                                                        <td align="left" style="width: 150px;" valign="top">
                                                                                                            <asp:Label ID="lblPartyNum" runat="server" Text="Party Num">
                                                                                                            </asp:Label>
                                                                                                        </td>
                                                                                                    </tr>
                                                                                                </table>
                                                                                            </HeaderTemplate>
                                                                                            <ClientItemTemplate>
                                                                                            <table>
                                                                                                <tr>
                                                                                                    <td align="left" valign="top" style="width: 200px; white-space: normal;">
                                                                                                        #= Text #
                                                                                                    </td>
                                                                                                    <td align="left" valign="top" style="width: 150px;">
                                                                                                        #= Attributes.pty_num #
                                                                                                    </td>
                                                                                                </tr>
                                                                                            </table>
                                                                                            </ClientItemTemplate>
                                                                                        </telerik:RadComboBox>
                                                                                        <asp:TextBox ID="txtGrpIDHidden" runat="server" Height="0px" Width="0px" Style="display: none;"></asp:TextBox>
                                                                                        <asp:CustomValidator ID="cvParties" runat="server" ControlToValidate="rcbParties"
                                                                                            Display="Dynamic" ValidateEmptyText="true" ErrorMessage="Please select Carrier"
                                                                                            ValidationGroup="vgCommReceipt" Font-Size="11px" ForeColor="Red" ClientValidationFunction="cvParties_ClientValidationFunction"></asp:CustomValidator>
                                                                                    </td>
                                                                                </tr>
                                                                            </table>
                                                                        </InsertItemTemplate>
                                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="false"
                                                                            Width="260px" />
                                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" />
                                                                    </telerik:GridTemplateColumn>
                                                                    <telerik:GridTemplateColumn DataField="carrierPtyID" FilterControlAltText="Filter carrierPtyID  column"
                                                                        SortExpression="carrierPtyID" UniqueName="carrierPtyID" FilterControlWidth="70%"
                                                                        AutoPostBackOnFilter="true">
                                                                        <ClientItemTemplate>
                                                                        #= carrierPtyID #
                                                                        </ClientItemTemplate>
                                                                        <EditItemTemplate>
                                                                            <telerik:RadTextBox ID="rtbCarrierPtyID" runat="server">
                                                                            </telerik:RadTextBox>
                                                                        </EditItemTemplate>
                                                                        <HeaderStyle Width="0px" VerticalAlign="Top"></HeaderStyle>
                                                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" />
                                                                    </telerik:GridTemplateColumn>
                                                                    <telerik:GridTemplateColumn DataField="docNum" FilterControlAltText="Filter docNum column"
                                                                        HeaderText="Doc Num" SortExpression="docNum" UniqueName="docNum" FilterControlWidth="70%"
                                                                        AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                                                        <ClientItemTemplate>
                                                                        #= docNum #
                                                                        </ClientItemTemplate>
                                                                        <EditItemTemplate>
                                                                            <div id="divDocumentNumber" runat="server" style="table-layout: fixed;">
                                                                                <telerik:RadTextBox ID="rtbDocumentNumber" runat="server" Width="100px" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                                                    onkeyDown="return rtbDocumentNumber_onkeyDown(this,event);" TabIndex="22" MaxLength="10"
                                                                                    ClientEvents-OnBlur="rtbDocumentNumber_OnBlur">
                                                                                </telerik:RadTextBox>
                                                                                <asp:Label ID="lblReqDocNum" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                                                <br />
                                                                                <asp:RequiredFieldValidator ID="rfvDocumentNumber" runat="server" ControlToValidate="rtbDocumentNumber"
                                                                                    ValidationGroup="vgCommReceipt" Display="Dynamic" ErrorMessage="Please enter Doc Num"
                                                                                    ForeColor="Red"></asp:RequiredFieldValidator>
                                                                            </div>
                                                                        </EditItemTemplate>
                                                                        <HeaderStyle HorizontalAlign="Center" Font-Bold="True" Wrap="false" Width="140px"
                                                                            VerticalAlign="Top" />
                                                                        <ItemStyle VerticalAlign="Top" Wrap="false" />
                                                                    </telerik:GridTemplateColumn>
                                                                    <telerik:GridTemplateColumn DataField="paymentType" FilterControlAltText="Filter paymentType column"
                                                                        HeaderText="Pay Type" SortExpression="paymentType" UniqueName="paymentType" AllowFiltering="true"
                                                                        FilterControlWidth="70%" AutoPostBackOnFilter="true">
                                                                        <ClientItemTemplate>
                                                                        #= paymentType #
                                                                        </ClientItemTemplate>
                                                                        <EditItemTemplate>
                                                                            <telerik:RadComboBox ID="rcbEPaymentType" runat="server" Width="100px" OnClientKeyPressing="rcb_OnClientKeyPressing"
                                                                                onkeyDown="return rcbEPaymentType_onkeyDown(this,event);" TabIndex="23" Filter="StartsWith"
                                                                                MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true">
                                                                                <Items>
                                                                                    <telerik:RadComboBoxItem runat="server" Text="CHECK" Value="CHECK" />
                                                                                    <telerik:RadComboBoxItem runat="server" Text="EFT" Value="EFT" />
                                                                                </Items>
                                                                            </telerik:RadComboBox>
                                                                            <asp:Label ID="lblRfPaymentType" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                                            <br>
                                                                            <asp:RequiredFieldValidator ID="rfvPaymentType" runat="server" ControlToValidate="rcbEPaymentType"
                                                                                ValidationGroup="vgCommReceipt" Display="Dynamic" ErrorMessage="Please select Payment Type"
                                                                                ForeColor="Red"></asp:RequiredFieldValidator>
                                                                        </EditItemTemplate>
                                                                        <FilterTemplate>
                                                                            <telerik:RadComboBox ID="rcbPaymentType" runat="server" Filter="StartsWith" MarkFirstMatch="true"
                                                                                TabIndex="23" Width="100px" OnClientKeyPressing="rcb_OnClientKeyPressing" ChangeTextOnKeyBoardNavigation="true"
                                                                                OnClientSelectedIndexChanged="rcbPaymentType_OnClientSelectedIndexChanged">
                                                                                <Items>
                                                                                    <telerik:RadComboBoxItem runat="server" Text="All" Value="All" />
                                                                                    <telerik:RadComboBoxItem runat="server" Text="CHECK" Value="CHECK" />
                                                                                    <telerik:RadComboBoxItem runat="server" Text="EFT" Value="EFT" />
                                                                                </Items>
                                                                            </telerik:RadComboBox>
                                                                            <telerik:RadScriptBlock ID="rsbPlanType" runat="server">
                                                                                <script type="text/javascript">
                                                                                    function rcbPaymentType_OnClientSelectedIndexChanged(sender, args) {
                                                                                        var ownerTableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID  %>");
                                                                                        if (args.get_item().get_value() == "All")
                                                                                            ownerTableView.filter("paymentType", args.get_item().get_value(), "NoFilter");
                                                                                        else
                                                                                            ownerTableView.filter("paymentType", args.get_item().get_value(), "EqualTo");
                                                                                    }
                                                                                </script>
                                                                            </telerik:RadScriptBlock>
                                                                        </FilterTemplate>
                                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                                            Width="140px" />
                                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" />
                                                                    </telerik:GridTemplateColumn>
                                                                    <telerik:GridTemplateColumn DataField="amount" DataType="System.Decimal" FilterControlAltText="Filter amount column"
                                                                        HeaderText="Amount" SortExpression="amount" UniqueName="amount" FilterControlWidth="70%"
                                                                        AllowFiltering="true" AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo">
                                                                        <ClientItemTemplate>
                                                                        #= amount #
                                                                        </ClientItemTemplate>
                                                                        <EditItemTemplate>
                                                                            <telerik:RadNumericTextBox ID="rntbAmount" NumberFormat-DecimalDigits="2" runat="server"
                                                                                onkeyDown="return rntbAmount_onkeyDown(this,event);" TabIndex="24" MaxLength="9"
                                                                                EnabledStyle-HorizontalAlign="Right" Width="90px">
                                                                                <ClientEvents OnBlur="rntbAmount_OnBlur" />
                                                                            </telerik:RadNumericTextBox>
                                                                            <asp:Label ID="lblRfAmount" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                                            <br>
                                                                            <asp:RequiredFieldValidator ID="rfvAmount" runat="server" ControlToValidate="rntbAmount"
                                                                                ValidationGroup="vgCommReceipt" Display="Dynamic" ErrorMessage="Please enter Amount"
                                                                                ForeColor="Red"></asp:RequiredFieldValidator>
                                                                        </EditItemTemplate>
                                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                                            Width="130px" />
                                                                        <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" />
                                                                    </telerik:GridTemplateColumn>
                                                                    <telerik:GridTemplateColumn DataField="docDate" DataType="System.DateTime" AutoPostBackOnFilter="true"
                                                                        FilterControlAltText="Filter  docDate column" HeaderText="Doc Date" SortExpression="docDate"
                                                                        UniqueName="docDate" CurrentFilterFunction="EqualTo">
                                                                        <ClientItemTemplate>
                                                                        #= docDate #
                                                                        </ClientItemTemplate>
                                                                        <EditItemTemplate>
                                                                            <telerik:RadDatePicker ID="rdpdocdate" runat="server" Culture="en-US" MinDate="1800-01-01"
                                                                                Width="100px" MaxDate="3000-01-01">
                                                                                <DateInput ID="dieffDate" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                                                                                    TabIndex="25" LabelWidth="40%" onkeyDown="return rdpdocdate_onkeyDown(this,event);">
                                                                                </DateInput>
                                                                            </telerik:RadDatePicker>
                                                                            <asp:Label ID="lblReqdocdate" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                                            <br></br>
                                                                            <asp:RequiredFieldValidator ID="rfvdocdate" runat="server" ControlToValidate="rdpdocdate"
                                                                                ValidationGroup="vgCommReceipt" Width="100px" Display="Dynamic" ErrorMessage="Please select Doc Date"
                                                                                ForeColor="Red"></asp:RequiredFieldValidator>
                                                                        </EditItemTemplate>
                                                                        <HeaderStyle Font-Bold="true" HorizontalAlign="Center" Width="140px" VerticalAlign="Top" />
                                                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" />
                                                                    </telerik:GridTemplateColumn>
                                                                    <telerik:GridTemplateColumn DataField="receivedDate" DataType="System.DateTime" AutoPostBackOnFilter="true"
                                                                        FilterControlAltText="Filter   receivedDate column" HeaderText="Rcd Date" SortExpression="receivedDate"
                                                                        UniqueName="receivedDate" CurrentFilterFunction="EqualTo">
                                                                        <ClientItemTemplate>
                                                                        #= receivedDate #
                                                                        </ClientItemTemplate>
                                                                        <EditItemTemplate>
                                                                            <telerik:RadDatePicker ID="rdprecdate" runat="server" Culture="en-US" MinDate="1800-01-01"
                                                                                Width="100px" MaxDate="3000-01-01">
                                                                                <DateInput ID="dieffDate" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                                                                                    TabIndex="26" LabelWidth="40%" onkeyDown="return rdprecdate_onkeyDown(this,event);">
                                                                                </DateInput>
                                                                            </telerik:RadDatePicker>
                                                                            <asp:Label ID="lblReqrecvdate" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                                            <br></br>
                                                                            <asp:RequiredFieldValidator ID="rfvRecdate" runat="server" ControlToValidate="rdprecdate"
                                                                                ValidationGroup="vgCommReceipt" Width="100px" Display="Dynamic" ErrorMessage="Please select Rcd Date"
                                                                                ForeColor="Red"></asp:RequiredFieldValidator>
                                                                        </EditItemTemplate>
                                                                        <HeaderStyle Font-Bold="true" HorizontalAlign="Center" Width="140px" VerticalAlign="Top" />
                                                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" />
                                                                    </telerik:GridTemplateColumn>
                                                                    <telerik:GridTemplateColumn DataField="stmtDate" DataType="System.DateTime" AutoPostBackOnFilter="true"
                                                                        FilterControlAltText="Filter  stmtDate column" HeaderText="Stmt Date" SortExpression="stmtDate"
                                                                        UniqueName="stmtDate" CurrentFilterFunction="EqualTo">
                                                                        <ClientItemTemplate>
                                                                        #= stmtDate #
                                                                        </ClientItemTemplate>
                                                                        <EditItemTemplate>
                                                                            <telerik:RadDatePicker ID="rdpstmtdate" runat="server" Culture="en-US" MinDate="1800-01-01"
                                                                                Width="100px" MaxDate="3000-01-01" DbSelectedDate='<%# Bind("STATEMENT_DATE","{0:MM-dd-yyyy}") %>'>
                                                                                <DateInput ID="dieffDate" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                                                                                    TabIndex="27" LabelWidth="40%" onkeyDown="return rdpstmtdate_onkeyDown(this,event);">
                                                                                </DateInput>
                                                                            </telerik:RadDatePicker>
                                                                            <asp:Label ID="lblReqStmdate" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                                            <br></br>
                                                                            <asp:RequiredFieldValidator ID="rfvStmtdate" runat="server" ControlToValidate="rdpstmtdate"
                                                                                ValidationGroup="vgCommReceipt" Width="100px" Display="Dynamic" ErrorMessage="Please select Stmt Date"
                                                                                ForeColor="Red"></asp:RequiredFieldValidator>
                                                                        </EditItemTemplate>
                                                                        <HeaderStyle Font-Bold="true" HorizontalAlign="Center" Width="140px" VerticalAlign="Top" />
                                                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" />
                                                                    </telerik:GridTemplateColumn>
                                                                    <telerik:GridTemplateColumn DataField="PartiesNum" FilterControlAltText="Filter PartiesNum  column"
                                                                        HeaderText="Pty Num" SortExpression="PartiesNum" UniqueName="PartiesNum" FilterControlWidth="70%"
                                                                        AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                                                        <ClientItemTemplate>
                                                                        #= PartiesNum #
                                                                        </ClientItemTemplate>
                                                                        <EditItemTemplate>
                                                                            <asp:Label ID="lblGrpName" runat="server" SkinID="NoBold"></asp:Label>
                                                                        </EditItemTemplate>
                                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="False"
                                                                            Width="120px" />
                                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" />
                                                                    </telerik:GridTemplateColumn>
                                                                    <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" UniqueName="DelReceipt"
                                                                        FilterControlAltText="Filter DelReceipt column">
                                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="25px" Wrap="True" />
                                                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="True" />
                                                                    </telerik:GridButtonColumn>
                                                                </Columns>
                                                            </MasterTableView>
                                                        </telerik:RadGrid>
                                                        <telerik:RadListBox ID="rlbCommReceipts" runat="server" Style="display: none;" />
                                                        <telerik:RadListBox ID="rlbDocNumValClient" runat="server" Style="display: none;" />
                                                    </td>
                                                </tr>
                                            </table>
                                        </td>
                                    </tr>
                                </table>
                            </telerik:RadPageView>
                            <telerik:RadPageView ID="rpvApply" runat="server">
                                <table id="tblApply" runat="server">
                                    <tr>
                                        <td>
                                            <table id="tblOpen" runat="server" width="100%">
                                                <tr>
                                                    <td>
                                                        <table>
                                                            <tr>
                                                                <td>
                                                                    <asp:ImageButton ID="ibSearchApplyReceipt" runat="server" ImageUrl="~/Picture/FindImage.jpg"
                                                                        ToolTip="Enter value for Find" Width="18px" Height="18px" OnClientClick="return ibApplySearchReceipts_OnClientClick(this);" />
                                                                </td>
                                                                <td>
                                                                    <asp:Label ID="lblCarrName" runat="server" Text="Carrier Name"></asp:Label>
                                                                </td>
                                                                <td>
                                                                    <telerik:RadComboBox ID="rcbCommApplyCarrier" runat="server" EmptyMessage="" MarkFirstMatch="true"
                                                                        EnableLoadOnDemand="true" OnClientKeyPressing="rcb_OnClientKeyPressing" OnClientDropDownOpening="rcbCommApplyCarrier_OnClientDropDownOpening"
                                                                        Filter="StartsWith" Height="200px" CurrentFilterFunction="StartsWith" DropDownWidth="650px"
                                                                        ItemRequestTimeout="300" DataTextField="Name" Width="230px" ChangeTextOnKeyBoardNavigation="true"
                                                                        OnClientItemsRequesting="rcbCommApplyCarrier_OnClientItemsRequesting" OnClientItemsRequested="rcb_OnClientItemsRequested"
                                                                        OnClientSelectedIndexChanged="rcbCommApplyCarrier_OnClientSelectedIndexChanged"
                                                                        OnClientDropDownClosed="rcbCommApplyCarrier_OnClientDropDownClosed" TabIndex="1">
                                                                        <HeaderTemplate>
                                                                            <table width="100%" cellpadding="0" cellspacing="0" style="table-layout: fixed;">
                                                                                <tr>
                                                                                    <td align="left" style="width: 27%" valign="top">
                                                                                        <asp:Label ID="lblApName" runat="server" Text="Name">
                                                                                        </asp:Label>
                                                                                    </td>
                                                                                    <td align="left" style="width: 16%" valign="top">
                                                                                        <asp:Label ID="lblApPtyNum" runat="server" Text="Pty Num">
                                                                                        </asp:Label>
                                                                                    </td>
                                                                                    <td align="left" style="width: 16%;" valign="top">
                                                                                        <asp:Label ID="lblApAmount" runat="server" Text="Amount">
                                                                                        </asp:Label>
                                                                                    </td>
                                                                                    <td align="left" style="width: 16%" valign="top">
                                                                                        <asp:Label ID="lblApUnAppAmt" runat="server" Text="UnApplied">
                                                                                        </asp:Label>
                                                                                    </td>
                                                                                    <td align="left" style="width: 16%" valign="top">
                                                                                        <asp:Label ID="lblApDocNum" runat="server" Text="Doc Num">
                                                                                        </asp:Label>
                                                                                    </td>
                                                                                    <td align="left" style="width: 15%" valign="top">
                                                                                        <asp:Label ID="lblApRecDate" runat="server" Text="Bch Date">
                                                                                        </asp:Label>
                                                                                    </td>
                                                                                </tr>
                                                                            </table>
                                                                        </HeaderTemplate>
                                                                        <ClientItemTemplate>
                                       <table width="100%" cellpadding="0" cellspacing="0" style="table-layout: fixed;">
                                         <tr>
                                        
                                                <td align="left" style="width: 27%" valign="top">
                                                     #= Text #   
                                               </td>
                                                <td align="left" style="width: 16%" valign="top">
                                                    #= Attributes.PtyNum #  
                                               </td>
                                             <td align="left" style="width: 16%;" valign="top">
                                                    #= Attributes.Amount #     
                                               </td>
                                              <td align="left" style="width: 16%" valign="top">
                                                    #= Attributes.UnAppl #     
                                               </td>
                                              <td align="left" style="width: 16%" valign="top">
                                                    #= Attributes.docNum #     
                                               </td>
                                              
                                                 <td align="left" style="width: 15%" valign="top">
                                                 #= Attributes.RecBchDate #    
                                              </td>
                                                                                    </tr>
                                 </table>
                                                                        </ClientItemTemplate>
                                                                        <WebServiceSettings Path="CommissionReceipts.aspx" Method="GetApCarrierName">
                                                                        </WebServiceSettings>
                                                                    </telerik:RadComboBox>
                                                                </td>
                                                                <td>
                                                                    <asp:Label ID="lblDocNum" runat="server" Text="Doc Num"></asp:Label>
                                                                </td>
                                                                <td>
                                                                    <telerik:RadTextBox ID="rtbDocNumber" TabIndex="302" Width="120px" runat="server"
                                                                        ClientEvents-OnKeyPress="RestrictEnterKey" ReadOnly="true" onkeydown="PreventBackSpaceTemp(this, event);">
                                                                    </telerik:RadTextBox>
                                                                </td>
                                                                <td>
                                                                    <table>
                                                                        <tr>
                                                                            <td width="60px">
                                                                                <asp:Label ID="lblAmount" runat="server" Text="   Amount   "></asp:Label>
                                                                            </td>
                                                                            <td width="120px">
                                                                                <telerik:RadTextBox ID="rtbAmount" runat="server" TabIndex="303" ReadOnly="true"
                                                                                    Style="text-align: right;" Width="110px" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                                                    onkeydown="PreventBackSpaceTemp(this, event);">
                                                                                </telerik:RadTextBox>
                                                                            </td>
                                                                            <td width="100px">
                                                                                <asp:Label ID="lblUnApp" runat="server" Text="Unapp Amount"></asp:Label>
                                                                            </td>
                                                                            <td width="150px">
                                                                                <telerik:RadTextBox ID="rtbUnapp" runat="server" TabIndex="304" ReadOnly="true" BackColor="#80ff80"
                                                                                    Style="text-align: right;" Width="110px" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                                                    onkeydown="PreventBackSpaceTemp(this, event);">
                                                                                </telerik:RadTextBox>
                                                                            </td>
                                                                        </tr>
                                                                    </table>
                                                                </td>
                                                            </tr>
                                                            <tr>
                                                                <td colspan="9">
                                                                    <table>
                                                                        <tr>
                                                                            <td width="20px"></td>
                                                                            <td width="70px">
                                                                                <asp:Label ID="lblStmtDate" runat="server" Text="Stmt Date"></asp:Label>
                                                                            </td>
                                                                            <td width="105px">
                                                                                <telerik:RadDatePicker ID="rdpStmtDate" runat="server" Width="100px" MaxDate="3000-01-01"
                                                                                    MinDate="1800-01-01" DatePopupButton-Enabled="false">
                                                                                    <DateInput ID="distmt" runat="server" ReadOnly="true" TabIndex="305" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                                                        DateFormat="MM-dd-yyyy" onkeydown="PreventBackSpaceTemp(this, event);">
                                                                                    </DateInput>
                                                                                </telerik:RadDatePicker>
                                                                            </td>
                                                                            <td width="60px">
                                                                                <asp:Label ID="lblRcdDate" runat="server" Text="Rcd Date"></asp:Label>
                                                                            </td>
                                                                            <td width="105px">
                                                                                <telerik:RadDatePicker ID="rdpRcddate" runat="server" MaxDate="3000-01-01" MinDate="1800-01-01"
                                                                                    DatePopupButton-Enabled="false" Width="100px">
                                                                                    <DateInput ID="diRcddate" runat="server" ReadOnly="true" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                                                        DateFormat="MM-dd-yyyy" TabIndex="306" onkeydown="PreventBackSpaceTemp(this, event);">
                                                                                    </DateInput>
                                                                                </telerik:RadDatePicker>
                                                                            </td>
                                                                            <td width="95px">
                                                                                <asp:Label ID="lblPayType" runat="server" Text="Payment Type"></asp:Label>
                                                                            </td>
                                                                            <td width="100px">
                                                                                <telerik:RadTextBox ID="rtbPayType" runat="server" ReadOnly="true" Width="90px" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                                                    TabIndex="307" onkeydown="PreventBackSpaceTemp(this, event);">
                                                                                </telerik:RadTextBox>
                                                                            </td>
                                                                            <td width="65px">
                                                                                <asp:Label ID="lblDocDate" runat="server" Text="Doc Date"></asp:Label>
                                                                            </td>
                                                                            <td width="105px">
                                                                                <telerik:RadDatePicker ID="rdpDocDate" runat="server" MaxDate="3000-01-01" MinDate="1800-01-01"
                                                                                    DatePopupButton-Enabled="false" Width="100px">
                                                                                    <DateInput ID="diDocdate" runat="server" ReadOnly="true" TabIndex="308" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                                                        DateFormat="MM-dd-yyyy" onkeydown="PreventBackSpaceTemp(this, event);">
                                                                                    </DateInput>
                                                                                </telerik:RadDatePicker>
                                                                            </td>
                                                                            <td width="35px">
                                                                                <asp:Label ID="lblCarrierName" runat="server" Text="Carrier"></asp:Label>
                                                                            </td>
                                                                            <td>
                                                                                <telerik:RadTextBox ID="rtbCarrName" runat="server" ReadOnly="true" TabIndex="309"
                                                                                    ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                                                                </telerik:RadTextBox>
                                                                            </td>
                                                                        </tr>
                                                                    </table>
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
                                            <table>
                                                <tr>
                                                    <td width="90px">
                                                        <asp:CheckBox ID="chkFuture" runat="server" Text="Future?" TabIndex="310" onClick="return chkFuture_onClick(this);" />
                                                    </td>
                                                    <td width="90px">
                                                        <asp:CheckBox ID="chkSubTotal" runat="server" Text="SubTot?" Checked="true" TabIndex="311" />
                                                    </td>
                                                    <td>
                                                        <asp:Label ID="lblsort" runat="server" Text="Sort" />
                                                    </td>
                                                    <td width="230px">
                                                        <telerik:RadComboBox ID="rcbsort" runat="server" Width="200px" AutoPostBack="false"
                                                            OnClientSelectedIndexChanged="rcbsort_OnClientSelectedIndexChanged" OnClientDropDownOpening="rcbsort_OnClientDropDownOpening"
                                                            TabIndex="312">
                                                            <Items>
                                                                <telerik:RadComboBoxItem runat="server" Text="Group, Date" Value="GD" />
                                                                <telerik:RadComboBoxItem runat="server" Text="Agent, Group, Date" Value="AGD" />
                                                                <telerik:RadComboBoxItem runat="server" Text="Registered Agent, Group,Date" Value="RGD" />
                                                                <telerik:RadComboBoxItem runat="server" Text="Policy Number, Date" Value="PD" />
                                                                <telerik:RadComboBoxItem runat="server" Text="Agent, Policy" Value="APD" />
                                                            </Items>
                                                        </telerik:RadComboBox>
                                                    </td>
                                                    <td>
                                                        <asp:ImageButton ID="imgbtnApplyAttach" runat="server" ToolTip="Enter value for Attachment"
                                                            TabIndex="313" ImageUrl="~/Picture/paper_clip.png" OnClientClick="return imgbtnApplyAttach_OnClientClick(this);"
                                                            Width="18px" Height="18px" />
                                                    </td>
                                                    <td>
                                                        <asp:ImageButton ID="ibViewAttachment" runat="server" ToolTip="Enter value for View"
                                                            ImageUrl="~/Picture/ViewIcon.png" TabIndex="314" Width="18px" Height="18px" OnClientClick="return ibvwAttachment_OnClientClick(this);" />
                                                    </td>
                                                    <td>
                                                        <telerik:RadButton ID="rbApplied" runat="server" Text="Applied" OnClientClicking="rbApplied_OnClicentClick"
                                                            ToolTip="Enter value for Applied" TabIndex="315" AutoPostBack="false" UseSubmitBehavior="true">
                                                        </telerik:RadButton>
                                                    </td>
                                                    <td>
                                                        <telerik:RadButton ID="rbApplyClear" runat="server" Text="Clear" ToolTip="Clear Batches"
                                                            TabIndex="316" AutoPostBack="false" OnClientClicking="rbApplyClear_OnClientClicking">
                                                        </telerik:RadButton>
                                                    </td>
                                                </tr>
                                            </table>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td>
                                            <table width="100%" style="table-layout: fixed;" id="tblOpenRecv" runat="server">
                                                <tr>
                                                    <td>
                                                        <telerik:RadGrid ID="rgOpenReceivable" runat="server" PageSize="50" GroupPanelPosition="Top"
                                                            AllowSorting="true" AllowFilteringByColumn="true" AllowPaging="true" OnKeyDown="rgOpenReceivable_OnKeyDown(this,event);">
                                                            <GroupingSettings CaseSensitive="false" />
                                                            <PagerStyle AlwaysVisible="true" />
                                                            <ClientSettings>
                                                                <ClientEvents OnGridCreated="rgOpenReceivable_OnGridCreated" OnCommand="rgOpenReceivable_OnCommand"
                                                                    OnRowDataBound="rgOpenReceivable_OnRowDataBound" OnDataBound="rgOpenReceivable_OnDataBound" />
                                                                <KeyboardNavigationSettings EnableKeyboardShortcuts="true" SaveChangesKey="S" />
                                                                <Scrolling AllowScroll="true" UseStaticHeaders="true" SaveScrollPosition="true" />
                                                                <Selecting AllowRowSelect="true" />
                                                            </ClientSettings>
                                                            <MasterTableView AutoGenerateColumns="False" CommandItemDisplay="Top" HeaderStyle-VerticalAlign="Top"
                                                                ClientDataKeyNames="actual_premium_amount, actual_comm_amount,comm_rcv_id,actual_headcount,grp_name"
                                                                AllowMultiColumnSorting="true" HeaderStyle-Font-Bold="true" HeaderStyle-HorizontalAlign="Center">
                                                                <BatchEditingSettings EditType="Row" OpenEditingEvent="None" />
                                                                <CommandItemTemplate>
                                                                    <table width="100%">
                                                                        <tr>
                                                                            <td style="padding-left: 10px; white-space: nowrap;">
                                                                                <asp:ImageButton ID="imgSaveCommChanges" runat="server" ImageUrl="~\Picture\Save.gif"
                                                                                    ToolTip="Save changes" CommandName="SaveChanges" OnClientClick="return imgSaveCommChanges_OnClientClick(this)" />
                                                                            </td>
                                                                            <td style="white-space: nowrap;">
                                                                                <asp:LinkButton ID="lbSaveCommChanges" runat="server" OnClientClick="return imgSaveCommChanges_OnClientClick(this)"
                                                                                    Text="Save changes" CommandName="SaveChanges"></asp:LinkButton>
                                                                            </td>
                                                                            <td style="padding-left: 10px; white-space: nowrap;">
                                                                                <asp:ImageButton ID="imgCommCancelChanges" runat="server" ImageUrl="~\Picture\Cancel.gif"
                                                                                    ToolTip="Cancel changes" CommandName="Cancel" OnClientClick="return imgCancelCommChanges_OnClientClick(this)" />
                                                                            </td>
                                                                            <td style="white-space: nowrap;">
                                                                                <asp:LinkButton ID="lbCancelChanges" runat="server" Text="Cancel changes" CommandName="Cancel"
                                                                                    OnClientClick="return imgCancelCommChanges_OnClientClick(this)"></asp:LinkButton>
                                                                            </td>
                                                                            <td align="right" style="width: 94%; white-space: nowrap;"></td>
                                                                            <td align="right" style="width: 40%; white-space: nowrap;">
                                                                                <asp:LinkButton ID="lnkOpenRecClrFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                                                    OnClientClick="return OpenRecClearFilter_OnClientClick(this)">
                                                                                </asp:LinkButton>
                                                                            </td>
                                                                            <td align="right" width="5%" style="white-space: nowrap;">
                                                                                <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                                    OnClientClick="return imgRefreshOpenRecv_OnClientClick(this)" Width="18px" Height="18px"
                                                                                    ToolTip="Refresh" CommandName="RebindGrid" />
                                                                            </td>
                                                                        </tr>
                                                                    </table>
                                                                </CommandItemTemplate>
                                                                <CommandItemSettings ShowAddNewRecordButton="false" ShowSaveChangesButton="true"
                                                                    ShowCancelChangesButton="true" RefreshText="" />
                                                                <Columns>
                                                                    <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" UniqueName="Delete">
                                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="True" />
                                                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="True" />
                                                                    </telerik:GridButtonColumn>
                                                                    <telerik:GridTemplateColumn DataField="grp_name" FilterControlAltText="Filter grp_name column"
                                                                        CurrentFilterFunction="StartsWith" AndCurrentFilterFunction="StartsWith" HeaderText="Group Name"
                                                                        SortExpression="grp_name" UniqueName="grp_name" FilterControlWidth="80%" AllowSorting="true"
                                                                        AutoPostBackOnFilter="true">
                                                                        <ItemTemplate>
                                                                            <asp:TextBox ID="txtGroupName" runat="server" Width="240px" EnableViewState="false"
                                                                                ClientEvents-OnKeyPress="RestrictEnterKey" AutoPostBack="false" Style="text-align: left;"
                                                                                onkeydown="rtbGroupNamePreventBackSpaceTemp(this, event);" onmousedown="txtGroupName_onmousedown(this, event);"></asp:TextBox>
                                                                            <telerik:RadInputManager ID="rimGroupName" runat="server">
                                                                                <telerik:TextBoxSetting SelectionOnFocus="SelectAll" BehaviorID="grp_name" InitializeOnClient="true">
                                                                                    <TargetControls>
                                                                                        <telerik:TargetInput ControlID="txtGroupName" />
                                                                                    </TargetControls>
                                                                                </telerik:TextBoxSetting>
                                                                            </telerik:RadInputManager>
                                                                            <br />
                                                                        </ItemTemplate>
                                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="False"
                                                                            Width="270px" />
                                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="270px" />
                                                                    </telerik:GridTemplateColumn>
                                                                    <telerik:GridBoundColumn DataField="policy_number" HeaderText="Policy" SortExpression="policy_number"
                                                                        UniqueName="policy_number" CurrentFilterFunction="StartsWith" AndCurrentFilterFunction="StartsWith"
                                                                        AutoPostBackOnFilter="true" HeaderStyle-Width="140px" FilterControlWidth="75%"
                                                                        ItemStyle-VerticalAlign="top">
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn DataField="plan_type" HeaderText="Plan" SortExpression="plan_type"
                                                                        UniqueName="plan_type" CurrentFilterFunction="StartsWith" AndCurrentFilterFunction="StartsWith"
                                                                        AutoPostBackOnFilter="true" HeaderStyle-Width="120px" FilterControlWidth="70%"
                                                                        ItemStyle-VerticalAlign="top">
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridDateTimeColumn DataField="start_date" HeaderText="Date" DataFormatString="{0:MM-dd-yyyy}"
                                                                        PickerType="None" AutoPostBackOnFilter="true" DataType="System.DateTime" SortExpression="start_date"
                                                                        FilterDateFormat="MM-dd-yyyy" UniqueName="start_date" FilterControlWidth="75%"
                                                                        HeaderStyle-Width="120px" CurrentFilterFunction="EqualTo" AndCurrentFilterFunction="EqualTo">
                                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" />
                                                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" />
                                                                    </telerik:GridDateTimeColumn>
                                                                    <telerik:GridTemplateColumn DataField="actual_premium_amount" DataType="System.Decimal"
                                                                        FilterControlAltText="Filter actual_premium_amount column" HeaderText="Actual Premium"
                                                                        CurrentFilterFunction="EqualTo" AndCurrentFilterFunction="EqualTo" SortExpression="actual_premium_amount"
                                                                        UniqueName="actual_premium_amount" FilterControlWidth="70%" AutoPostBackOnFilter="true"
                                                                        AllowSorting="true">
                                                                        <ItemTemplate>
                                                                            <asp:TextBox ID="txtPremAmt" runat="server" Width="75px" onkeydown="txtPremAmt_OnKeyDown(this, event);"
                                                                                EnableViewState="false" MaxLength="10" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                                                onmousedown="txtPremAmt_onmousedown(this)" onclick="txtPremAmt_onclick(this);" 
                                                                                onchange="txtPremAmt_onchange(this, event);" AutoPostBack="false" Style="text-align: right;"></asp:TextBox>
                                                                            <telerik:RadInputManager ID="rimKiosk" runat="server">
                                                                                <telerik:NumericTextBoxSetting DecimalDigits="2" SelectionOnFocus="SelectAll" BehaviorID="actual_premium_amount"
                                                                                    InitializeOnClient="true" Type="Number">
                                                                                    <TargetControls>
                                                                                        <telerik:TargetInput ControlID="txtPremAmt" />
                                                                                    </TargetControls>
                                                                                </telerik:NumericTextBoxSetting>
                                                                            </telerik:RadInputManager>
                                                                            <br />
                                                                        </ItemTemplate>
                                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="False"
                                                                            Width="100px" />
                                                                        <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="100px" />
                                                                    </telerik:GridTemplateColumn>
                                                                    <telerik:GridTemplateColumn DataField="actual_comm_amount" DataType="System.Decimal"
                                                                        FilterControlAltText="Filter actual_comm_amount column" HeaderText="Actual Comm"
                                                                        CurrentFilterFunction="EqualTo" AndCurrentFilterFunction="EqualTo" SortExpression="actual_comm_amount"
                                                                        UniqueName="actual_comm_amount" FilterControlWidth="70%" AutoPostBackOnFilter="true">
                                                                        <ItemTemplate>
                                                                            <asp:TextBox ID="txtActualComm" runat="server" Width="75px" onkeydown="txtActualComm_OnKeyDown(this, event);"
                                                                                EnableViewState="false" MaxLength="9" AutoPostBack="false" Style="text-align: right;"
                                                                                onmousedown="txtActualComm_onmousedown(this);" onchange="txtActualComm_onchange(this, event);"
                                                                                onclick="txtActualComm_onclick(this);"></asp:TextBox>
                                                                            <telerik:RadInputManager ID="rimActualComm" runat="server">
                                                                                <telerik:NumericTextBoxSetting DecimalDigits="2" SelectionOnFocus="SelectAll" BehaviorID="actual_comm_amount"
                                                                                    InitializeOnClient="true" Type="Number">
                                                                                    <TargetControls>
                                                                                        <telerik:TargetInput ControlID="txtActualComm" />
                                                                                    </TargetControls>
                                                                                </telerik:NumericTextBoxSetting>
                                                                            </telerik:RadInputManager>
                                                                            <br />
                                                                        </ItemTemplate>
                                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="False"
                                                                            Width="100px" />
                                                                        <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="100px" />
                                                                    </telerik:GridTemplateColumn>
                                                                    <telerik:GridTemplateColumn DataField="actual_comm_amount" FilterControlAltText="Filter OLD_ACT_COMM_amount column"
                                                                        UniqueName="old_act_comm_amount" DataType="System.Decimal" AllowFiltering="false">
                                                                        <ItemTemplate>
                                                                            <asp:Label ID="lblOldITAppliedAmount" runat="server" SkinID="NoBold"></asp:Label>
                                                                        </ItemTemplate>
                                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="False"
                                                                            Width="0px" />
                                                                        <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="0px" />
                                                                    </telerik:GridTemplateColumn>
                                                                    <telerik:GridDateTimeColumn DataField="end_date" HeaderText="End Date" DataFormatString="{0:MM-dd-yyyy}"
                                                                        AutoPostBackOnFilter="true" DataType="System.DateTime" SortExpression="end_date"
                                                                        PickerType="None" FilterDateFormat="MM-dd-yyyy" UniqueName="end_date" FilterControlWidth="75%"
                                                                        HeaderStyle-Width="120px" CurrentFilterFunction="EqualTo" AndCurrentFilterFunction="EqualTo">
                                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" />
                                                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" />
                                                                    </telerik:GridDateTimeColumn>
                                                                    <telerik:GridBoundColumn DataField="plan_typ_desc" HeaderText="Plan Type" SortExpression="plan_typ_desc"
                                                                        AutoPostBackOnFilter="true" UniqueName="plan_typ_desc" CurrentFilterFunction="StartsWith"
                                                                        AndCurrentFilterFunction="StartsWith" HeaderStyle-Width="200px" FilterControlWidth="70%"
                                                                        ItemStyle-VerticalAlign="top">
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn DataField="proj_premium_amount" HeaderText="Proj Prem Amount"
                                                                        DataType="System.Decimal" AutoPostBackOnFilter="true" SortExpression="proj_premium_amount"
                                                                        UniqueName="proj_premium_amount" CurrentFilterFunction="EqualTo" AndCurrentFilterFunction="EqualTo"
                                                                        HeaderStyle-Width="130px" FilterControlWidth="70%" ItemStyle-VerticalAlign="top"
                                                                        ItemStyle-HorizontalAlign="Right">
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn DataField="proj_headcount" HeaderText="Proj Cnt" SortExpression="proj_headcount"
                                                                        DataType="System.Int32" AutoPostBackOnFilter="true" UniqueName="proj_headcount"
                                                                        CurrentFilterFunction="EqualTo" AndCurrentFilterFunction="EqualTo" HeaderStyle-Width="70px"
                                                                        FilterControlWidth="60%" ItemStyle-VerticalAlign="top" ItemStyle-HorizontalAlign="Right">
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn DataField="proj_comm_percent" HeaderText="Proj %" SortExpression="proj_comm_percent"
                                                                        DataType="System.Int32" UniqueName="proj_comm_percent" CurrentFilterFunction="EqualTo"
                                                                        AndCurrentFilterFunction="EqualTo" HeaderStyle-Width="70px" FilterControlWidth="60%"
                                                                        ItemStyle-VerticalAlign="top" AutoPostBackOnFilter="true" ItemStyle-HorizontalAlign="Right">
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn DataField="proj_comm_amount" HeaderText="Proj Amt" SortExpression="proj_comm_amount"
                                                                        DataType="System.Decimal" UniqueName="proj_comm_amount" CurrentFilterFunction="EqualTo"
                                                                        AndCurrentFilterFunction="EqualTo" HeaderStyle-Width="100px" FilterControlWidth="70%"
                                                                        ItemStyle-VerticalAlign="top" AutoPostBackOnFilter="true" ItemStyle-HorizontalAlign="Right">
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridTemplateColumn DataField="auto_generated_flag" FilterControlAltText="Filter auto_generated_flag column"
                                                                        HeaderText="Auto?" SortExpression="auto_generated_flag" UniqueName="auto_generated_flag"
                                                                        FilterControlWidth="70%" AutoPostBackOnFilter="true">
                                                                        <FilterTemplate>
                                                                            <telerik:RadComboBox ID="rcbauto" runat="server" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("auto_generated_flag").CurrentFilterValue %>'
                                                                                Width="80%" MarkFirstMatch="true" Filter="StartsWith" ChangeTextOnKeyBoardNavigation="true"
                                                                                OnClientSelectedIndexChanged="auto_generated_flag_OnClientSelectedIndexChanged">
                                                                                <Items>
                                                                                    <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                                                    <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                                                    <telerik:RadComboBoxItem Text="No" Value="N" />
                                                                                </Items>
                                                                            </telerik:RadComboBox>
                                                                            <telerik:RadScriptBlock ID="rsbauto_generated_flag" runat="server">
                                                                                <script type="text/javascript">
                                                                                    function auto_generated_flag_OnClientSelectedIndexChanged(sender, args) {
                                                                                        var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                                        if (args.get_item().get_value() == "All")
                                                                                            tableView.filter("auto_generated_flag", args.get_item().get_value(), "NoFilter");
                                                                                        else
                                                                                            tableView.filter("auto_generated_flag", args.get_item().get_value(), "EqualTo");
                                                                                    }
                                                                                </script>
                                                                            </telerik:RadScriptBlock>
                                                                        </FilterTemplate>
                                                                        <ItemTemplate>
                                                                            <asp:CheckBox ID="chkAuto" runat="server" Enabled="false" />
                                                                        </ItemTemplate>
                                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                                            Width="100px" />
                                                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                                                    </telerik:GridTemplateColumn>
                                                                    <telerik:GridBoundColumn DataField="agent_name" HeaderText="Agent" SortExpression="agent_name"
                                                                        UniqueName="agent_name" CurrentFilterFunction="StartsWith" AndCurrentFilterFunction="StartsWith"
                                                                        HeaderStyle-Width="200px" FilterControlWidth="70%" ItemStyle-VerticalAlign="top"
                                                                        AutoPostBackOnFilter="true">
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn DataField="reg_agent_name" HeaderText="Regis Agent" SortExpression="reg_agent_name"
                                                                        UniqueName="reg_agent_name" CurrentFilterFunction="StartsWith" AndCurrentFilterFunction="StartsWith"
                                                                        HeaderStyle-Width="200px" FilterControlWidth="70%" ItemStyle-VerticalAlign="top"
                                                                        AutoPostBackOnFilter="true">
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
                            <telerik:RadPageView ID="rpvQuery" runat="server">
                                <table id="tblCommRecQuery" runat="server" width="100%">
                                    <tr>
                                        <td>
                                            <table id="tblCommQuery" runat="server" width="100%" style="table-layout: fixed;">
                                                <tr>
                                                    <td>
                                                        <telerik:RadGrid ID="rgCommRecQuery" runat="server" GridLines="None" AllowMultiColumnSorting="true"
                                                            GroupPanelPosition="Top" AllowFilteringByColumn="true" PagerStyle-AlwaysVisible="true"
                                                            AllowSorting="True" AllowPaging="true" OnKeyDown="commissionReceipts_OnKeyDown(this,event);">
                                                            <ClientSettings Selecting-AllowRowSelect="true">
                                                                <ClientEvents OnGridCreated="rgCommRecQuery_OnGridCreated" OnCommand="rgCommRecQuery_OnCommand"
                                                                    OnRowSelected="rgCommRecQuery_OnRowSelected" OnRowDataBound="rgCommRecQuery_OnRowDataBound" />
                                                                <Scrolling AllowScroll="true" UseStaticHeaders="true" FrozenColumnsCount="3" />
                                                            </ClientSettings>
                                                            <MasterTableView AutoGenerateColumns="False" CommandItemDisplay="Top" AllowMultiColumnSorting="true"
                                                                ClientDataKeyNames="COMM_REC_HDR_ID,DOC_NUM,REC_BCH_DATE,CARRIER_NAME">
                                                                <NoRecordsTemplate>
                                                                    <left>
                                                                    No Records to display.</center>
                                                                </NoRecordsTemplate>
                                                                <CommandItemTemplate>
                                                                    <table width="100%">
                                                                        <tr>
                                                                            <td style="white-space: nowrap; width: 70px;">
                                                                                <asp:Label ID="lblCommRecQuery" runat="server" Text="Query" />
                                                                            </td>
                                                                            <td>
                                                                                <telerik:RadButton ID="rbCommReceiptQuery" runat="server" Text="Get Commission Receipts(F8)"
                                                                                    AutoPostBack="false" ToolTip="Get Commission Receipts" OnClientClicked="rbCommReceiptQuery_OnClientClicked">
                                                                                </telerik:RadButton>
                                                                            </td>
                                                                            <td align="right" style="white-space: nowrap; width: 70px;">
                                                                                <asp:LinkButton ID="lnkQueryClearfilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                                                    OnClientClick="return lnkQueryClearfilter_OnClientClick(this)">
                                                                                </asp:LinkButton>
                                                                            </td>
                                                                            <td align="right" style="white-space: nowrap; width: 63px;">
                                                                                <asp:LinkButton ID="lnkQueryShowHideFilter" runat="server" Text="Hide Filter" CommandName="ShowFilter"
                                                                                    OnClientClick="return lnkQueryShowHideFilter_OnClientClick(this)">
                                                                                </asp:LinkButton>
                                                                            </td>
                                                                            <td align="right" width="20px" style="white-space: nowrap;">
                                                                                <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/refresh.png"
                                                                                    Width="18px" Height="18px" ToolTip="Refresh" OnClientClick="return imgRefreshQuery_OnClientClick(this)" />
                                                                            </td>
                                                                        </tr>
                                                                    </table>
                                                                </CommandItemTemplate>
                                                                <Columns>
                                                                    <telerik:GridTemplateColumn HeaderText="" ItemStyle-VerticalAlign="Top" Display="true"
                                                                        AllowFiltering="false" AllowSorting="false">
                                                                        <ItemTemplate>
                                                                            <asp:ImageButton ID="imgbtnAttachQuery" runat="server" ToolTip="Attachment" ImageUrl="~/Picture/paper_clip.png"
                                                                                OnClientClick="return imgbtnAttachQuery_OnClientClick(this);" Width="19px" Height="19px" />
                                                                        </ItemTemplate>
                                                                        <HeaderStyle Width="30px"></HeaderStyle>
                                                                        <ItemStyle HorizontalAlign="Center" Width="30px" VerticalAlign="Top" />
                                                                    </telerik:GridTemplateColumn>
                                                                    <telerik:GridBoundColumn DataField="CARRIER_NAME" FilterControlAltText="Filter CARRIER_NAME column"
                                                                        AllowSorting="true" HeaderText="Carrier Name" SortExpression="CARRIER_NAME" UniqueName="CARRIER_NAME"
                                                                        FilterControlWidth="70%" AutoPostBackOnFilter="false" CurrentFilterFunction="StartsWith">
                                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                                            Width="200px" />
                                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="200px" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn DataField="DOC_NUM" FilterControlAltText="Filter DOC_NUM column"
                                                                        HeaderText="Doc Num" SortExpression="DOC_NUM" UniqueName="DOC_NUM" FilterControlWidth="70%"
                                                                        AllowSorting="true" AutoPostBackOnFilter="false" CurrentFilterFunction="StartsWith">
                                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="False"
                                                                            Width="100px" />
                                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="100px" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn DataField="AMOUNT" FilterControlAltText="Filter AMOUNT Column"
                                                                        HeaderText="Amount" SortExpression="AMOUNT" FilterControlWidth="70%" UniqueName="AMOUNT"
                                                                        AllowSorting="true" AutoPostBackOnFilter="false" CurrentFilterFunction="EqualTo"
                                                                        DataType="System.Decimal" DataFormatString="{0:n2}">
                                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="True"
                                                                            Width="100px" />
                                                                        <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="100px" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridDateTimeColumn DataField="REC_BCH_DATE" FilterControlAltText="Filter REC_BCH_DATE column"
                                                                        HeaderText="Bch Date" FilterControlWidth="70%" UniqueName="REC_BCH_DATE" SortExpression="REC_BCH_DATE"
                                                                        AllowSorting="true" AutoPostBackOnFilter="False" FilterDateFormat="MM-dd-yyyy"
                                                                        DataType="System.DateTime" ItemStyle-HorizontalAlign="Center" ItemStyle-VerticalAlign="Top"
                                                                        CurrentFilterFunction="EqualTo" AndCurrentFilterFunction="EqualTo" ItemStyle-Width="122px"
                                                                        ItemStyle-Wrap="false" HeaderStyle-HorizontalAlign="Center" HeaderStyle-VerticalAlign="Top"
                                                                        HeaderStyle-Width="122px" HeaderStyle-Wrap="false" PickerType="None" HeaderStyle-Font-Bold="true">
                                                                    </telerik:GridDateTimeColumn>
                                                                    <telerik:GridDateTimeColumn DataField="RECEIVED_DATE" FilterControlAltText="Filter RECEIVED_DATE column"
                                                                        HeaderText="Recd Date" FilterControlWidth="70%" UniqueName="RECEIVED_DATE" SortExpression="RECEIVED_DATE"
                                                                        AllowSorting="true" AutoPostBackOnFilter="False" FilterDateFormat="MM-dd-yyyy"
                                                                        DataType="System.DateTime" ItemStyle-HorizontalAlign="Center" ItemStyle-VerticalAlign="Top"
                                                                        CurrentFilterFunction="EqualTo" AndCurrentFilterFunction="EqualTo" ItemStyle-Width="122px"
                                                                        ItemStyle-Wrap="false" HeaderStyle-HorizontalAlign="Center" HeaderStyle-VerticalAlign="Top"
                                                                        HeaderStyle-Width="122px" HeaderStyle-Wrap="false" PickerType="None" HeaderStyle-Font-Bold="true">
                                                                    </telerik:GridDateTimeColumn>
                                                                    <telerik:GridDateTimeColumn DataField="DOCUMENT_DATE" FilterControlAltText="Filter DOCUMENT_DATE column"
                                                                        HeaderText="Doc Date" SortExpression="DOCUMENT_DATE" UniqueName="DOCUMENT_DATE"
                                                                        DataType="System.DateTime" FilterControlWidth="70%" AutoPostBackOnFilter="false"
                                                                        AllowFiltering="true" AllowSorting="true" FilterDateFormat="MM-dd-yyyy" CurrentFilterFunction="EqualTo"
                                                                        AndCurrentFilterFunction="EqualTo" ItemStyle-Width="122px" ItemStyle-Wrap="false"
                                                                        HeaderStyle-HorizontalAlign="Center" HeaderStyle-VerticalAlign="Top" HeaderStyle-Width="122px"
                                                                        HeaderStyle-Wrap="false" PickerType="None" HeaderStyle-Font-Bold="true" ItemStyle-HorizontalAlign="Center">
                                                                    </telerik:GridDateTimeColumn>
                                                                    <telerik:GridDateTimeColumn DataField="STATEMENT_DATE" FilterControlAltText="Filter STATEMENT_DATE column"
                                                                        HeaderText="Stmt Date" SortExpression="STATEMENT_DATE" UniqueName="STATEMENT_DATE"
                                                                        DataType="System.DateTime" FilterControlWidth="70%" AutoPostBackOnFilter="false"
                                                                        AllowFiltering="true" AllowSorting="true" FilterDateFormat="MM-dd-yyyy" CurrentFilterFunction="EqualTo"
                                                                        AndCurrentFilterFunction="EqualTo" ItemStyle-Width="122px" ItemStyle-Wrap="false"
                                                                        HeaderStyle-HorizontalAlign="Center" HeaderStyle-VerticalAlign="Top" HeaderStyle-Width="122px"
                                                                        HeaderStyle-Wrap="false" PickerType="None" HeaderStyle-Font-Bold="true" ItemStyle-HorizontalAlign="Center">
                                                                    </telerik:GridDateTimeColumn>
                                                                    <telerik:GridBoundColumn DataField="UNAPPLIED_AMT" FilterControlAltText="Filter UNAPPLIED_AMT column"
                                                                        HeaderText="Unapplied Amt" SortExpression="UNAPPLIED_AMT" UniqueName="UNAPPLIED_AMT"
                                                                        FilterControlWidth="70%" AutoPostBackOnFilter="false" AllowFiltering="true" AllowSorting="true"
                                                                        CurrentFilterFunction="EqualTo" DataFormatString="{0:n2}" DataType="System.Decimal">
                                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="True"
                                                                            Width="100px" />
                                                                        <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="100px" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn DataField="PAYMENT_TYPE" FilterControlAltText="Filter PAYMENT_TYPE column"
                                                                        HeaderText="Payment Type" SortExpression="PAYMENT_TYPE" UniqueName="PAYMENT_TYPE"
                                                                        FilterControlWidth="70%" AutoPostBackOnFilter="false" AllowFiltering="true" AllowSorting="true"
                                                                        CurrentFilterFunction="StartsWith">
                                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                                            Width="150px" />
                                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="150px" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridDateTimeColumn DataField="GL_DATE" FilterControlAltText="Filter GL_DATE column"
                                                                        DataType="System.DateTime" HeaderText="GL Date" SortExpression="GL_DATE" UniqueName="GL_DATE"
                                                                        FilterControlWidth="70%" AutoPostBackOnFilter="false" AllowFiltering="true" AllowSorting="true"
                                                                        DataFormatString="{0:MM-dd-yyyy}" FilterDateFormat="MM-dd-yyyy" CurrentFilterFunction="EqualTo"
                                                                        AndCurrentFilterFunction="EqualTo" ItemStyle-Width="122px" ItemStyle-Wrap="false"
                                                                        HeaderStyle-HorizontalAlign="Center" HeaderStyle-VerticalAlign="Top" HeaderStyle-Width="122px"
                                                                        HeaderStyle-Wrap="false" PickerType="None" HeaderStyle-Font-Bold="true">
                                                                    </telerik:GridDateTimeColumn>
                                                                    <telerik:GridBoundColumn DataField="PTY_NUM" FilterControlAltText="Filter PTY_NUM column"
                                                                        HeaderText="Pty Num" SortExpression="PTY_NUM" UniqueName="PTY_NUM" FilterControlWidth="70%"
                                                                        AutoPostBackOnFilter="false" AllowFiltering="true" AllowSorting="true" CurrentFilterFunction="StartsWith">
                                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                                            Width="150px" />
                                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="150px" />
                                                                    </telerik:GridBoundColumn>
                                                                </Columns>
                                                            </MasterTableView>
                                                        </telerik:RadGrid>
                                                    </td>
                                                </tr>
                                            </table>
                                            <table id="tblCommApplied" width="100%" style="table-layout: fixed;" runat="server">
                                                <tr>
                                                    <td>
                                                        <telerik:RadGrid ID="rgAppliedReceivables" runat="server" GridLines="None" AllowMultiColumnSorting="true"
                                                            GroupPanelPosition="Top" AllowFilteringByColumn="true" AllowSorting="true" AllowPaging="true"
                                                            PagerStyle-AlwaysVisible="true" PageSize="100">
                                                            <ClientSettings Selecting-AllowRowSelect="true">
                                                                <ClientEvents OnGridCreated="rgCommRecQuery_OnGridCreated" OnCommand="rgAppliedReceivables_OnCommand"
                                                                    OnRowDataBound="rgAppliedReceivables_OnRowDataBound" />
                                                                <Scrolling AllowScroll="true" UseStaticHeaders="true" FrozenColumnsCount="3" />
                                                            </ClientSettings>
                                                            <MasterTableView AutoGenerateColumns="false" CommandItemDisplay="Top" ClientDataKeyNames="COMM_REC_HDR_ID"
                                                                AllowMultiColumnSorting="true">
                                                                <NoRecordsTemplate>
                                                                    <left>
                                                                    No Records to display.</center>
                                                                </NoRecordsTemplate>
                                                                <CommandItemTemplate>
                                                                    <table width="100%">
                                                                        <tr>
                                                                            <td style="white-space: nowrap;">
                                                                                <asp:Label ID="lblReceivable" runat="server" Text="Applied Receivables" />
                                                                            </td>
                                                                            <td align="right" width="20px" style="white-space: nowrap;">
                                                                                <asp:ImageButton ID="imgExportToPdf" runat="server" ImageUrl="~/Picture/ExportToPdf.gif"
                                                                                    Width="18px" Height="18px" ToolTip="Export To PDF" CommandName="ExportToPdf" OnClientClick="return imgExportToPdf_OnClientClick(this);" />
                                                                            </td>
                                                                            <td id="tdAppRecClearFilter" align="right" style="white-space: nowrap; width: 70px;">
                                                                                <asp:LinkButton ID="lnkClearFilterApplied" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                                                    Style="display: none" OnClientClick="return lnkClearFilterApplied_OnClientClick(this)">
                                                                                </asp:LinkButton>
                                                                            </td>
                                                                            <td align="right" style="white-space: nowrap; width: 63px;">
                                                                                <asp:LinkButton ID="lnkShowHideFilterApplied" runat="server" Text="Show Filter" CommandName="ShowFilter"
                                                                                    OnClientClick="return lnkShowHideFilterApplied_OnClientClick(this)">
                                                                                </asp:LinkButton>
                                                                            </td>
                                                                            <td align="right" width="20px" style="white-space: nowrap;">
                                                                                <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                                    Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" OnClientClick="return imgRefreshApplied_OnClientClick(this)" />
                                                                            </td>
                                                                        </tr>
                                                                    </table>
                                                                </CommandItemTemplate>
                                                                <Columns>
                                                                    <telerik:GridBoundColumn DataField="NAME" FilterControlAltText="Filter NAME column"
                                                                        HeaderText="Group Name" SortExpression="NAME" AllowSorting="true" UniqueName="NAME"
                                                                        AllowFiltering="true" FilterControlWidth="70%" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                                            Width="300px" />
                                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="300px" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn DataField="COMM_PLN_TYP_CODE" FilterControlAltText="Filter COMM_PLN_TYP_CODE column"
                                                                        HeaderText="Plan Type" SortExpression="COMM_PLN_TYP_CODE" UniqueName="COMM_PLN_TYP_CODE"
                                                                        AllowFiltering="true" Display="true" AutoPostBackOnFilter="true" FilterControlWidth="70%"
                                                                        CurrentFilterFunction="StartsWith">
                                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                                            Width="100px" />
                                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="100px" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridDateTimeColumn DataField="DUE_DATE" FilterControlAltText="Filter DUE_DATE column"
                                                                        DataType="System.DateTime" HeaderText="Due Date" SortExpression="DUE_DATE" UniqueName="DUE_DATE"
                                                                        AutoPostBackOnFilter="true" FilterControlWidth="70%" AllowFiltering="true" AllowSorting="true"
                                                                        FilterDateFormat="MM-dd-yyyy" CurrentFilterFunction="EqualTo" AndCurrentFilterFunction="EqualTo"
                                                                        ItemStyle-Width="100px" ItemStyle-Wrap="false" HeaderStyle-HorizontalAlign="Center"
                                                                        HeaderStyle-VerticalAlign="Top" HeaderStyle-Width="100px" HeaderStyle-Wrap="false"
                                                                        PickerType="None" HeaderStyle-Font-Bold="true">
                                                                    </telerik:GridDateTimeColumn>
                                                                    <telerik:GridBoundColumn DataField="actual_premium_amount" FilterControlAltText="Filter actual_premium_amount column"
                                                                        HeaderText="Actual Premium" SortExpression="actual_premium_amount" AllowSorting="true"
                                                                        AllowFiltering="true" UniqueName="actual_premium_amount" FilterControlWidth="70%"
                                                                        AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo" DataType="System.Decimal"
                                                                        DataFormatString="{0:n2}">
                                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Width="110px"
                                                                            Wrap="true" />
                                                                        <ItemStyle HorizontalAlign="right" VerticalAlign="Top" Width="110px" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn DataField="actual_comm_amount" FilterControlAltText="Filter actual_comm_amount column"
                                                                        HeaderText="Actual Comm" SortExpression="actual_comm_amount" AllowSorting="true"
                                                                        UniqueName="actual_comm_amount" FilterControlWidth="70%" AllowFiltering="True"
                                                                        AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo" DataType="System.Decimal"
                                                                        DataFormatString="{0:n2}">
                                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Width="110px"
                                                                            Wrap="true" />
                                                                        <ItemStyle HorizontalAlign="right" VerticalAlign="Top" Width="110px" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn DataField="actual_headcount" FilterControlAltText="Filter actual_headcount column"
                                                                        AllowFiltering="true" HeaderText="Head Count" SortExpression="actual_headcount"
                                                                        UniqueName="actual_headcount" CurrentFilterFunction="EqualTo" AllowSorting="true"
                                                                        FilterControlWidth="70%" AutoPostBackOnFilter="true">
                                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="False"
                                                                            Width="90px" />
                                                                        <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="90px" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridDateTimeColumn DataField="end_date" FilterControlAltText="Filter end_date column"
                                                                        DataType="System.DateTime" HeaderText="End Date" SortExpression="end_date" UniqueName="end_date"
                                                                        AutoPostBackOnFilter="true" FilterControlWidth="70%" AllowFiltering="true" AllowSorting="true"
                                                                        FilterDateFormat="MM-dd-yyyy" CurrentFilterFunction="EqualTo" AndCurrentFilterFunction="EqualTo"
                                                                        ItemStyle-Width="100px" ItemStyle-Wrap="false" HeaderStyle-HorizontalAlign="Center"
                                                                        HeaderStyle-VerticalAlign="Top" HeaderStyle-Width="100px" HeaderStyle-Wrap="false"
                                                                        PickerType="None" HeaderStyle-Font-Bold="true">
                                                                    </telerik:GridDateTimeColumn>
                                                                    <telerik:GridBoundColumn DataField="proj_premium_amount" DataType="System.Decimal"
                                                                        AllowFiltering="true" FilterControlAltText="Filter proj_premium_amount column"
                                                                        HeaderText="Proj Prem Amt" SortExpression="proj_premium_amount" UniqueName="proj_premium_amount"
                                                                        FilterControlWidth="70%" AutoPostBackOnFilter="true" AllowSorting="true" CurrentFilterFunction="EqualTo"
                                                                        DataFormatString="{0:n2}">
                                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="True"
                                                                            Width="80px" />
                                                                        <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="80px" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn DataField="Proj_headcount" FilterControlAltText="Filter Proj_headcount column"
                                                                        HeaderText="Proj Cnt" SortExpression="Proj_headcount" UniqueName="Proj_headcount"
                                                                        CurrentFilterFunction="EqualTo" AllowSorting="true" AllowFiltering="true" FilterControlWidth="70%"
                                                                        AutoPostBackOnFilter="true">
                                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="False"
                                                                            Width="70px" />
                                                                        <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="70px" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn DataField="proj_comm_percent" DataType="System.Decimal"
                                                                        AllowFiltering="true" FilterControlAltText="Filter proj_comm_percent column"
                                                                        HeaderText="Proj %" SortExpression="proj_comm_percent" UniqueName="proj_comm_percent"
                                                                        FilterControlWidth="70%" AutoPostBackOnFilter="true" AllowSorting="true" CurrentFilterFunction="EqualTo"
                                                                        DataFormatString="{0:n2}">
                                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="True"
                                                                            Width="80px" />
                                                                        <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="80px" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn DataField="proj_comm_amount" DataType="System.Decimal" FilterControlAltText="Filter proj_comm_amount column"
                                                                        HeaderText="Proj Amt" SortExpression="proj_comm_amount" UniqueName="proj_comm_amount"
                                                                        AllowFiltering="true" FilterControlWidth="70%" AutoPostBackOnFilter="true" AllowSorting="true"
                                                                        CurrentFilterFunction="EqualTo" DataFormatString="{0:n2}">
                                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="True"
                                                                            Width="100px" />
                                                                        <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="100px" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridTemplateColumn DataField="auto_generated_flag" FilterControlAltText="Filter auto_generated_flag column"
                                                                        HeaderText="Auto?" SortExpression="auto_generated_flag" UniqueName="auto_generated_flag"
                                                                        FilterControlWidth="70%" AutoPostBackOnFilter="true">
                                                                        <ItemTemplate>
                                                                            <asp:CheckBox ID="cbautogeneratedflag" runat="server" Enabled="false" />
                                                                        </ItemTemplate>
                                                                        <FilterTemplate>
                                                                            <telerik:RadComboBox ID="rcbAutoFlag" runat="server" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("auto_generated_flag").CurrentFilterValue %>'
                                                                                Width="80%" MarkFirstMatch="true" Filter="StartsWith" ChangeTextOnKeyBoardNavigation="true"
                                                                                OnClientSelectedIndexChanged="rcbAutoFlagFilter_OnClientSelectedIndexChanged">
                                                                                <Items>
                                                                                    <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                                                    <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                                                    <telerik:RadComboBoxItem Text="No" Value="N" />
                                                                                </Items>
                                                                            </telerik:RadComboBox>
                                                                            <telerik:RadScriptBlock ID="rsbauto_generated_flag" runat="server">
                                                                                <script type="text/javascript">
                                                                                    function rcbAutoFlagFilter_OnClientSelectedIndexChanged(sender, args) {
                                                                                        var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                                        if (args.get_item().get_value() == "All")
                                                                                            tableView.filter("auto_generated_flag", args.get_item().get_value(), "NoFilter");
                                                                                        else
                                                                                            tableView.filter("auto_generated_flag", args.get_item().get_value(), "EqualTo");
                                                                                    }
                                                                                </script>
                                                                            </telerik:RadScriptBlock>
                                                                        </FilterTemplate>
                                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                                            Width="100px" />
                                                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                                                    </telerik:GridTemplateColumn>
                                                                    <telerik:GridDateTimeColumn DataField="GLDate" FilterControlAltText="Filter GLDate column"
                                                                        HeaderText="Gl Date" SortExpression="GLDate" UniqueName="GLDate" AutoPostBackOnFilter="true"
                                                                        FilterControlWidth="70%" AllowFiltering="true" Display="False" AllowSorting="true"
                                                                        FilterDateFormat="MM-dd-yyyy" CurrentFilterFunction="EqualTo" AndCurrentFilterFunction="EqualTo"
                                                                        ItemStyle-Width="100px" ItemStyle-Wrap="false" HeaderStyle-HorizontalAlign="Center"
                                                                        HeaderStyle-VerticalAlign="Top" HeaderStyle-Width="100px" HeaderStyle-Wrap="false"
                                                                        PickerType="None" HeaderStyle-Font-Bold="true">
                                                                    </telerik:GridDateTimeColumn>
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
                            <telerik:RadPageView ID="rpvReceivables" runat="server">
                                <table id="tblReceivable" runat="server">
                                    <tr>
                                        <td>
                                            <table>
                                                <tr>
                                                    <td style="white-space: nowrap;">
                                                        <asp:Label ID="lblMergeGroups" Text="Group Name" runat="server">
                                                        </asp:Label>
                                                    </td>
                                                    <td width="5px"></td>
                                                    <td>
                                                        <uc:ucCommGroupForGrid ID="ucCommGroupForGrid" runat="server" />
                                                    </td>
                                                    <td width="5px"></td>
                                                    <td>
                                                        <asp:Label ID="lblRecePolicyNumber" runat="server" Text="Policy Number ">
                                                        </asp:Label>
                                                    </td>
                                                    <td width="5px"></td>
                                                    <td>
                                                        <telerik:RadTextBox ID="rtbRecePolicyNumber" Width="120px" runat="server" onkeydown="PreventBackSpaceTemp(this, event);">
                                                        </telerik:RadTextBox>
                                                    </td>
                                                    <td width="5px"></td>
                                                    <td>
                                                        <telerik:RadButton ID="rbReceGetRecord" runat="server" Text="Get Record(F8)" ToolTip="Get Record"
                                                            AutoPostBack="false" OnClientClicked="rbReceGetRecord_OnClientClicked">
                                                        </telerik:RadButton>
                                                    </td>
                                                </tr>
                                            </table>
                                            <table width="100%" style="table-layout: fixed;">
                                                <tr>
                                                    <td>
                                                        <telerik:RadGrid ID="rgReceivableQuery" runat="server" GridLines="None" GroupPanelPosition="Top"
                                                            AllowFilteringByColumn="true" AllowMultiColumnSorting="true" AllowPaging="true"
                                                            OnKeyDown="commissionReceipts_OnKeyDown(this,event);" PagerStyle-AlwaysVisible="true"
                                                            AllowSorting="true">
                                                            <ClientSettings Selecting-AllowRowSelect="true">
                                                                <ClientEvents OnCommand="rgReceivableQuery_OnCommand" OnGridCreated="Receivables_OnGridCreated"
                                                                    OnRowSelecting="rgReceivableQuery_OnRowSelecting" OnRowDataBound="rgReceivableQuery_OnRowDataBound" />
                                                                <Scrolling AllowScroll="true" UseStaticHeaders="true" FrozenColumnsCount="2" />
                                                            </ClientSettings>
                                                            <MasterTableView AutoGenerateColumns="false" CommandItemDisplay="Top" AllowMultiColumnSorting="true"
                                                                ClientDataKeyNames="comm_rcv_id">
                                                                <NoRecordsTemplate>
                                                                    <left>
                                                                    No Records to display.</center>
                                                                </NoRecordsTemplate>
                                                                <CommandItemTemplate>
                                                                    <table width="100%">
                                                                        <tr>
                                                                            <td style="white-space: nowrap;">
                                                                                <asp:Label ID="lblCommRec" runat="server" Text="Receivables" />
                                                                            </td>
                                                                            <td align="right" style="white-space: nowrap; width: 70px;">
                                                                                <asp:LinkButton ID="lnkCommRecClrFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                                                    OnClientClick="return lnkCommRecClrFilter_OnClientClick(this);">
                                                                                </asp:LinkButton>
                                                                            </td>
                                                                            <td align="right" style="white-space: nowrap; width: 63px;">
                                                                                <asp:LinkButton ID="lnkCommRecShowHideFilter" runat="server" Text="Hide Filter" CommandName="HideFilter"
                                                                                    OnClientClick="return lnkCommRecShowHideFilter_OnClientClick(this)">
                                                                                </asp:LinkButton>
                                                                            </td>
                                                                            <td align="right" width="20px" style="white-space: nowrap;">
                                                                                <asp:ImageButton ID="imgRefreshCommRec" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                                    Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" OnClientClick="return imgRefreshCommRec_OnClientClick(this)" />
                                                                            </td>
                                                                        </tr>
                                                                    </table>
                                                                </CommandItemTemplate>
                                                                <Columns>
                                                                    <telerik:GridBoundColumn DataField="GROUP_NAME" FilterControlAltText="Filter GROUP_NAME column"
                                                                        AllowSorting="true" HeaderText="Group Name" SortExpression="GROUP_NAME" UniqueName="GROUP_NAME"
                                                                        CurrentFilterFunction="StartsWith" FilterControlWidth="70%">
                                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                                            Width="270px" />
                                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="270px" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn DataField="POLICY_NUMBER" FilterControlAltText="Filter POLICY_NUMBER column"
                                                                        HeaderText="Policy Number" SortExpression="POLICY_NUMBER" UniqueName="POLICY_NUMBER"
                                                                        CurrentFilterFunction="StartsWith" FilterControlWidth="70%" AllowSorting="true">
                                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="False"
                                                                            Width="110px" />
                                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="110px" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn DataField="COMM_PLN_TYP_CODE" FilterControlAltText="Filter COMM_PLN_TYP_CODE column"
                                                                        HeaderText="Plan Type" SortExpression="COMM_PLN_TYP_CODE" UniqueName="COMM_PLN_TYP_CODE"
                                                                        CurrentFilterFunction="StartsWith" Display="true" AutoPostBackOnFilter="false"
                                                                        FilterControlWidth="70%">
                                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                                            Width="110px" />
                                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="110px" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn DataField="CARRIER_NAME" FilterControlAltText="Filter CARRIER_NAME column"
                                                                        AllowSorting="true" HeaderText="Carrier Name" SortExpression="CARRIER_NAME" UniqueName="CARRIER_NAME"
                                                                        FilterControlWidth="70%" AutoPostBackOnFilter="false" CurrentFilterFunction="StartsWith">
                                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Wrap="true"
                                                                            Width="250px" />
                                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="250px" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn DataField="AGENT_PTY_NUM" FilterControlAltText="Filter AGENT_PTY_NUM column"
                                                                        HeaderText="Agent" SortExpression="AGENT_PTY_NUM" UniqueName="AGENT_PTY_NUM"
                                                                        Display="true" AutoPostBackOnFilter="false" FilterControlWidth="70%" CurrentFilterFunction="StartsWith">
                                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                                            Width="180px" />
                                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="180px" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridDateTimeColumn DataField="START_DATE" FilterControlAltText="Filter START_DATE column"
                                                                        HeaderText="Due Date" SortExpression="START_DATE" UniqueName="START_DATE" AutoPostBackOnFilter="false"
                                                                        FilterControlWidth="80%" AllowFiltering="true" AllowSorting="true" FilterDateFormat="MM-dd-yyyy"
                                                                        CurrentFilterFunction="EqualTo" PickerType="None">
                                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="false"
                                                                            Width="120px" />
                                                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="120px" Wrap="false" />
                                                                    </telerik:GridDateTimeColumn>
                                                                    <telerik:GridBoundColumn DataField="DOC_NUM" FilterControlAltText="Filter DOC_NUM column"
                                                                        SortExpression="DOC_NUM" UniqueName="DOC_NUM" HeaderText="Check Num" FilterControlWidth="70%"
                                                                        AutoPostBackOnFilter="false" AllowSorting="true" CurrentFilterFunction="EqualTo">
                                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="False"
                                                                            Width="100px" />
                                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="100px" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn DataField="CHECK_AMOUNT" DataType="System.Decimal" FilterControlAltText="Filter CHECK_AMOUNT column"
                                                                        HeaderText="Check Amount" SortExpression="CHECK_AMOUNT" UniqueName="CHECK_AMOUNT"
                                                                        FilterControlWidth="70%" AutoPostBackOnFilter="false" AllowSorting="true" CurrentFilterFunction="EqualTo"
                                                                        DataFormatString="{0:n2}">
                                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="True"
                                                                            Width="100px" />
                                                                        <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="100px" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridDateTimeColumn DataField="REC_BCH_DATE" FilterControlAltText="Filter REC_BCH_DATE column"
                                                                        HeaderText="Rec Bch Date" SortExpression="REC_BCH_DATE" UniqueName="REC_BCH_DATE"
                                                                        AutoPostBackOnFilter="false" FilterControlWidth="70%" AllowFiltering="true" AllowSorting="true"
                                                                        FilterDateFormat="MM-dd-yyyy" CurrentFilterFunction="EqualTo" PickerType="None">
                                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="false"
                                                                            Width="120px" />
                                                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="120px" Wrap="false" />
                                                                    </telerik:GridDateTimeColumn>
                                                                    <telerik:GridDateTimeColumn DataField="STATEMENT_DATE" FilterControlAltText="Filter STATEMENT_DATE column"
                                                                        HeaderText="Stmt Date" SortExpression="STATEMENT_DATE" UniqueName="STATEMENT_DATE"
                                                                        AutoPostBackOnFilter="false" FilterControlWidth="70%" AllowFiltering="true" AllowSorting="true"
                                                                        FilterDateFormat="MM-dd-yyyy" CurrentFilterFunction="EqualTo" PickerType="None">
                                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="false"
                                                                            Width="120px" />
                                                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="120px" Wrap="false" />
                                                                    </telerik:GridDateTimeColumn>
                                                                    <telerik:GridBoundColumn DataField="ACTUAL_PREMIUM_AMOUNT" FilterControlAltText="Filter ACTUAL_PREMIUM_AMOUNT column"
                                                                        HeaderText="Actual Prem Amt" SortExpression="ACTUAL_PREMIUM_AMOUNT" DataType="System.Decimal"
                                                                        UniqueName="ACTUAL_PREMIUM_AMOUNT" AllowFiltering="True" FilterControlWidth="70%"
                                                                        AutoPostBackOnFilter="false" AllowSorting="true" CurrentFilterFunction="EqualTo"
                                                                        DataFormatString="{0:n2}">
                                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Width="120px" />
                                                                        <ItemStyle HorizontalAlign="right" VerticalAlign="Top" Width="120px" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn DataField="ACTUAL_COMM_AMOUNT" DataType="System.Decimal"
                                                                        FilterControlAltText="Filter ACTUAL_COMM_AMOUNT column" HeaderText="Actual Comm "
                                                                        SortExpression="ACTUAL_COMM_AMOUNT" UniqueName="ACTUAL_COMM_AMOUNT" AllowFiltering="True"
                                                                        FilterControlWidth="70%" AutoPostBackOnFilter="false" AllowSorting="true" CurrentFilterFunction="EqualTo"
                                                                        DataFormatString="{0:n2}">
                                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Width="100px" />
                                                                        <ItemStyle HorizontalAlign="right" VerticalAlign="Top" Width="100px" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn DataField="ACTUAL_COMM_PERCENT" DataType="System.Decimal"
                                                                        FilterControlAltText="Filter ACTUAL_COMM_PERCENT column" HeaderText="Actual Comm %"
                                                                        SortExpression="ACTUAL_COMM_PERCENT" UniqueName="ACTUAL_COMM_PERCENT" AllowFiltering="True"
                                                                        FilterControlWidth="70%" AutoPostBackOnFilter="false" AllowSorting="true" CurrentFilterFunction="EqualTo"
                                                                        DataFormatString="{0:n2}">
                                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Width="120px" />
                                                                        <ItemStyle HorizontalAlign="right" VerticalAlign="Top" Width="120px" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn DataField="ACTUAL_HEADCOUNT" DataType="System.Decimal" FilterControlAltText="Filter ACTUAL_HEADCOUNT column"
                                                                        HeaderText="Actual Head" SortExpression="ACTUAL_HEADCOUNT" UniqueName="ACTUAL_HEADCOUNT"
                                                                        AllowSorting="true" AllowFiltering="true" FilterControlWidth="70%" AutoPostBackOnFilter="false"
                                                                        CurrentFilterFunction="EqualTo" DataFormatString="{0:n2}">
                                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="False"
                                                                            Width="100px" />
                                                                        <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="100px" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn DataField="PROJ_PREMIUM_AMOUNT" DataType="System.Decimal"
                                                                        FilterControlAltText="Filter PROJ_PREMIUM_AMOUNT column" HeaderText="Proj Premium"
                                                                        SortExpression="PROJ_PREMIUM_AMOUNT" UniqueName="PROJ_PREMIUM_AMOUNT" FilterControlWidth="70%"
                                                                        AutoPostBackOnFilter="false" AllowSorting="true" CurrentFilterFunction="EqualTo"
                                                                        DataFormatString="{0:n2}">
                                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="True"
                                                                            Width="100px" />
                                                                        <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="100px" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn DataField="PROJ_COMM_AMOUNT" DataType="System.Decimal" FilterControlAltText="Filter PROJ_COMM_AMOUNT column"
                                                                        HeaderText="Proj Comm" SortExpression="PROJ_COMM_AMOUNT" UniqueName="PROJ_COMM_AMOUNT"
                                                                        FilterControlWidth="70%" AutoPostBackOnFilter="false" AllowSorting="true" CurrentFilterFunction="EqualTo"
                                                                        DataFormatString="{0:n2}">
                                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="True"
                                                                            Width="100px" />
                                                                        <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="100px" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn DataField="PROJ_HEADCOUNT" DataType="System.Decimal" FilterControlAltText="Filter PROJ_HEADCOUNT column"
                                                                        HeaderText="Proj Head" SortExpression="PROJ_HEADCOUNT" UniqueName="PROJ_HEADCOUNT"
                                                                        AllowSorting="true" AllowFiltering="true" FilterControlWidth="70%" AutoPostBackOnFilter="false"
                                                                        CurrentFilterFunction="EqualTo" DataFormatString="{0:n2}">
                                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="False"
                                                                            Width="100px" />
                                                                        <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="100px" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn DataField="PROJ_COMM_PERCENT" DataType="System.Decimal"
                                                                        FilterControlAltText="Filter PROJ_COMM_PERCENT column" HeaderText="Proj Comm Percent"
                                                                        SortExpression="PROJ_COMM_PERCENT" UniqueName="PROJ_COMM_PERCENT" FilterControlWidth="70%"
                                                                        AutoPostBackOnFilter="false" AllowSorting="true" CurrentFilterFunction="EqualTo"
                                                                        DataFormatString="{0:n2}">
                                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="True"
                                                                            Width="130px" />
                                                                        <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="130px" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridTemplateColumn DataField="auto_generated_flag" FilterControlAltText="Filter auto_generated_flag column"
                                                                        AllowFiltering="true" HeaderText="Auto?" SortExpression="auto_generated_flag"
                                                                        AllowSorting="true" UniqueName="auto_generated_flag" FilterControlWidth="60%">
                                                                        <ItemTemplate>
                                                                            <asp:CheckBox ID="cbAutoFlag" runat="server" Enabled="false" />
                                                                        </ItemTemplate>
                                                                        <FilterTemplate>
                                                                            <telerik:RadComboBox ID="rcbAutoFlag" runat="server" Width="80%" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("auto_generated_flag").CurrentFilterValue %>'
                                                                                Filter="StartsWith" MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true">
                                                                                <Items>
                                                                                    <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                                                    <telerik:RadComboBoxItem runat="server" Text="Yes" Value="Y" />
                                                                                    <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                                                                </Items>
                                                                            </telerik:RadComboBox>
                                                                        </FilterTemplate>
                                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Width="80px"
                                                                            Wrap="True" />
                                                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="80px" Wrap="True" />
                                                                    </telerik:GridTemplateColumn>
                                                                    <telerik:GridBoundColumn DataField="CREATED_BY" FilterControlAltText="Filter CREATED_BY column"
                                                                        HeaderText="Created By" SortExpression="CREATED_BY" UniqueName="CREATED_BY" Display="true"
                                                                        AutoPostBackOnFilter="false" FilterControlWidth="70%" CurrentFilterFunction="StartsWith">
                                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                                            Width="120px" />
                                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="120px" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridDateTimeColumn DataField="CREATION_DATE" FilterControlAltText="Filter CREATION_DATE column"
                                                                        DataType="System.DateTime" HeaderText="Creation Date" SortExpression="CREATION_DATE"
                                                                        UniqueName="CREATION_DATE" AutoPostBackOnFilter="false" FilterControlWidth="70%"
                                                                        AllowFiltering="true" Display="True" AllowSorting="true" FilterDateFormat="MM-dd-yyyy"
                                                                        CurrentFilterFunction="EqualTo" PickerType="None">
                                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="false"
                                                                            Width="120px" />
                                                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="120px" Wrap="false" />
                                                                    </telerik:GridDateTimeColumn>
                                                                    <telerik:GridBoundColumn DataField="REMARKS" FilterControlAltText="Filter REMARKS column"
                                                                        HeaderText="Remarks" SortExpression="REMARKS" UniqueName="REMARKS" Display="true"
                                                                        AutoPostBackOnFilter="false" FilterControlWidth="70%" CurrentFilterFunction="StartsWith">
                                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                                            Width="300px" />
                                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="300px" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridDateTimeColumn DataField="END_DATE" FilterControlAltText="Filter END_DATE column"
                                                                        DataType="System.DateTime" HeaderText="End Date" SortExpression="END_DATE" UniqueName="END_DATE"
                                                                        AutoPostBackOnFilter="false" CurrentFilterFunction="EqualTo" FilterControlWidth="70%"
                                                                        AllowFiltering="true" Display="True" AllowSorting="true" FilterDateFormat="MM-dd-yyyy"
                                                                        PickerType="None">
                                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="false"
                                                                            Width="120px" />
                                                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="120px" Wrap="false" />
                                                                    </telerik:GridDateTimeColumn>
                                                                    <telerik:GridDateTimeColumn DataField="GL_DATE" FilterControlAltText="Filter GL_DATE column"
                                                                        DataType="System.DateTime" HeaderText="Gl Date" SortExpression="GL_DATE" UniqueName="GL_DATE"
                                                                        AutoPostBackOnFilter="false" CurrentFilterFunction="EqualTo" FilterControlWidth="70%"
                                                                        AllowFiltering="true" Display="True" AllowSorting="true" FilterDateFormat="MM-dd-yyyy"
                                                                        PickerType="None">
                                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="false"
                                                                            Width="120px" />
                                                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="120px" Wrap="false" />
                                                                    </telerik:GridDateTimeColumn>
                                                                    <telerik:GridBoundColumn DataField="COMM_PLN_TYP_DESC" FilterControlAltText="Filter COMM_PLN_TYP_DESC column"
                                                                        HeaderText="Plan Type" SortExpression="COMM_PLN_TYP_DESC" UniqueName="COMM_PLN_TYP_DESC"
                                                                        Display="true" AutoPostBackOnFilter="false" FilterControlWidth="70%" CurrentFilterFunction="StartsWith">
                                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                                            Width="300px" />
                                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="300px" />
                                                                    </telerik:GridBoundColumn>
                                                                </Columns>
                                                            </MasterTableView>
                                                        </telerik:RadGrid>
                                                    </td>
                                                </tr>
                                            </table>
                                            <table width="70%">
                                                <tr>
                                                    <td>
                                                        <telerik:RadGrid ID="rgRecTrans" runat="server" GridLines="None" HeaderStyle-Font-Bold="true"
                                                            AllowMultiColumnSorting="true" GroupPanelPosition="Top" AllowFilteringByColumn="true"
                                                            AllowSorting="true">
                                                            <ClientSettings Selecting-AllowRowSelect="true">
                                                                <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                                                <ClientEvents OnCommand="rgRecTrans_OnCommand" OnGridCreated="Receivables_OnGridCreated" />
                                                            </ClientSettings>
                                                            <MasterTableView AutoGenerateColumns="False" CommandItemDisplay="Top" AllowMultiColumnSorting="true"
                                                                ClientDataKeyNames="comm_rcv_id,percentage" EditMode="Inplace">
                                                                <NoRecordsTemplate>
                                                                    <center>
                                                                        No Records to display.</center>
                                                                </NoRecordsTemplate>
                                                                <CommandItemTemplate>
                                                                    <table width="100%">
                                                                        <tr>
                                                                            <td style="white-space: nowrap;">
                                                                                <asp:Label ID="lblCommRec" runat="server" Text="Query" />
                                                                            </td>
                                                                            <td align="right" style="white-space: nowrap; width: 70px;">
                                                                                <asp:LinkButton ID="lnkRecTransClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                                                    OnClientClick="return lnkRecTransClearFilter_OnClientClick(this)">
                                                                                </asp:LinkButton>
                                                                            </td>
                                                                            <td align="right" style="white-space: nowrap; width: 63px;">
                                                                                <asp:LinkButton ID="lnkRecTransShowHideFilter" runat="server" Text="Show Filter"
                                                                                    CommandName="ShowFilter" OnClientClick="return lnkRecTransShowHideFilter_OnClientClick(this)">
                                                                                </asp:LinkButton>
                                                                            </td>
                                                                            <td align="right" width="20px" style="white-space: nowrap;">
                                                                                <asp:ImageButton ID="imgRefreshRecTrans" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                                    Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" OnClientClick=" return imgRefreshRecTrans_OnClientClick(this)" />
                                                                            </td>
                                                                        </tr>
                                                                    </table>
                                                                </CommandItemTemplate>
                                                                <Columns>
                                                                    <telerik:GridBoundColumn DataField="pty_num" FilterControlAltText="Filter pty_num column"
                                                                        CurrentFilterFunction="StartsWith" DataType="System.String" HeaderText="Recipient"
                                                                        SortExpression="pty_num" UniqueName="pty_num" AutoPostBackOnFilter="true" FilterControlWidth="70%">
                                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                                            Width="60px" />
                                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="60px" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn DataField="percentage" DataType="System.Decimal" FilterControlAltText="Filter percentage column"
                                                                        HeaderText="Percent" SortExpression="percentage" UniqueName="percentage" FilterControlWidth="70%"
                                                                        CurrentFilterFunction="EqualTo" DataFormatString="{0:n2}" AutoPostBackOnFilter="true"
                                                                        AllowSorting="true">
                                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="True"
                                                                            Width="60px" />
                                                                        <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="60px" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn DataField="amount" DataType="System.Decimal" FilterControlAltText="Filter amount column"
                                                                        HeaderText="Amount" SortExpression="amount" UniqueName="amount" FilterControlWidth="70%"
                                                                        CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true" DataFormatString="{0:n2}"
                                                                        AllowSorting="true">
                                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="True"
                                                                            Width="60px" />
                                                                        <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="60px" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridDateTimeColumn DataField="gl_date" FilterControlAltText="Filter gl_date column"
                                                                        CurrentFilterFunction="EqualTo" HeaderText="GL Date" SortExpression="gl_date"
                                                                        FilterDateFormat="MM-dd-yyyy" UniqueName="gl_date" AutoPostBackOnFilter="true"
                                                                        FilterControlWidth="70%" AllowFiltering="true" Display="True" AllowSorting="true"
                                                                        PickerType="None">
                                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="false"
                                                                            Width="60px" />
                                                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px" Wrap="false" />
                                                                    </telerik:GridDateTimeColumn>
                                                                    <telerik:GridBoundColumn DataField="exp_bch_id" FilterControlAltText="Filter exp_bch_id column"
                                                                        CurrentFilterFunction="EqualTo" HeaderText="Exp ID" SortExpression="exp_bch_id"
                                                                        UniqueName="exp_bch_id" AllowFiltering="True" FilterControlWidth="70%" AutoPostBackOnFilter="true"
                                                                        AllowSorting="true">
                                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="False"
                                                                            Width="60px" />
                                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="60px" />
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
                        <telerik:RadWindow ID="rwOpenReceipts" runat="server" Title="Open Receipts" Modal="true"
                            OnClientBeforeShow="rwOpenReceipts_OnClientBeforeShow" OnClientBeforeClose="rwOpenReceipts_OnClientBeforeClose"
                            VisibleStatusbar="false" AutoSize="true" EnableShadow="true" Opacity="100" Width="900px"
                            Behaviors="Move,Close, Resize" KeepInScreenBounds="true">
                            <ContentTemplate>
                                <table id="tblCommOpenRec" runat="server">
                                    <tr>
                                        <td>
                                            <table id="tblopenreceipt" runat="server">
                                                <tr>
                                                    <td>
                                                        <asp:Label ID="lblBatchdate" runat="server" Text="Bch Date">
                                                        </asp:Label>
                                                    </td>
                                                    <td>
                                                        <telerik:RadDatePicker ID="rdpBatchdate" runat="server" MaxDate="3000-01-01" MinDate="1800-01-01"
                                                            Width="100px">
                                                            <DateInput ID="DIbatchdate" runat="server" DateFormat="MM-dd-yyyy" TabIndex="601"
                                                                ClientEvents-OnKeyPress="ReceiptTextBoxKeyPress">
                                                            </DateInput>
                                                        </telerik:RadDatePicker>
                                                    </td>
                                                    <td style="width: 40px">
                                                        <asp:Label ID="lblPtyName" runat="server" Text="Name">
                                                        </asp:Label>
                                                    </td>
                                                    <td style="width: 180px">
                                                        <telerik:RadTextBox ID="rtbPartyName" runat="server" Width="170px" TabIndex="602"
                                                            MaxLength="40" ClientEvents-OnKeyPress="ReceiptTextBoxKeyPress">
                                                        </telerik:RadTextBox>
                                                    </td>
                                                    <td style="width: 60px">
                                                        <asp:Label ID="lblDocumentNum" runat="server" Text="Doc Num">
                                                        </asp:Label>
                                                    </td>
                                                    <td style="width: 160px">
                                                        <telerik:RadTextBox ID="rtbDocumentNum" runat="server" Width="150px" TabIndex="603"
                                                            MaxLength="10" ClientEvents-OnKeyPress="ReceiptTextBoxKeyPress">
                                                        </telerik:RadTextBox>
                                                    </td>
                                                    <td style="width: 45px">
                                                        <asp:Label ID="lblSearchAmount" runat="server" Text="Amount">
                                                        </asp:Label>
                                                    </td>
                                                    <td style="width: 150px">
                                                        <telerik:RadNumericTextBox ID="rtbSearchchAmount" NumberFormat-DecimalDigits="2"
                                                            runat="server" IncrementSettings-InterceptArrowKeys="false" IncrementSettings-InterceptMouseWheel="false"
                                                            EnabledStyle-HorizontalAlign="Right" Width="140px" TabIndex="604" MaxLength="12"
                                                            ClientEvents-OnKeyPress="ReceiptTextBoxKeyPress">
                                                        </telerik:RadNumericTextBox>
                                                    </td>
                                                    <td>
                                                        <asp:CheckBox ID="cbUnAppliedAmount" runat="server" TabIndex="605" Checked="false" />
                                                    </td>
                                                    <td>
                                                        <asp:Label ID="lblUnAppliedAmount" runat="server" Text="Show All">
                                                        </asp:Label>
                                                    </td>
                                                </tr>
                                                <tr>
                                                    <td align="center" colspan="8">
                                                        <telerik:RadButton ID="rbOpenReceipt" runat="server" AutoPostBack="false" Text="Find"
                                                            UseSubmitBehavior="true" TabIndex="605" OnClientClicked="rbOpenRecFind_OnClientClicked">
                                                        </telerik:RadButton>
                                                    </td>
                                                </tr>
                                            </table>
                                            <table>
                                                <tr>
                                                    <td colspan="4">
                                                        <telerik:RadGrid ID="rgOpenReceipts" runat="server" GridLines="None" AllowSorting="true"
                                                            GroupPanelPosition="Top" Width="900px" AllowPaging="true" PageSize="50" PagerStyle-AlwaysVisible="true">
                                                            <ClientSettings Selecting-AllowRowSelect="true">
                                                                <ClientEvents OnGridCreated="rgOpenReceipts_OnGridCreated" OnCommand="rgOpenReceipts_OnCommand"
                                                                    OnRowSelected="rgOpenReceipt_OnRowSelected" />
                                                                <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                                            </ClientSettings>
                                                            <MasterTableView AutoGenerateColumns="False" ClientDataKeyNames="comm_rec_hdr_id,PtyID,Stmtdate,docNum,Amount,UnAppl,received_date,payment_type,document_date,PtyNum,Name"
                                                                AllowMultiColumnSorting="true">
                                                                <NoRecordsTemplate>
                                                                    <center>
                                                                        No Commission Open Receipts records to display.</center>
                                                                </NoRecordsTemplate>
                                                                <Columns>
                                                                    <telerik:GridClientSelectColumn>
                                                                        <HeaderStyle HorizontalAlign="center" Width="30px" />
                                                                        <ItemStyle HorizontalAlign="Center" Width="30px" />
                                                                    </telerik:GridClientSelectColumn>
                                                                    <telerik:GridBoundColumn DataField="comm_rec_hdr_id" FilterControlAltText="Filter comm_rec_hdr_id column"
                                                                        SortExpression="comm_rec_hdr_id" UniqueName="comm_rec_hdr_id" Display="false">
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn DataField="RecBchDate" FilterControlAltText="Filter RecBchDate column"
                                                                        HeaderText="Bch Date" SortExpression="RecBchDate" UniqueName="RecBchDate" DataFormatString="{0:dd-MMM-yyyy}">
                                                                        <HeaderStyle Width="80px" Font-Bold="true" HorizontalAlign="Center" />
                                                                        <ItemStyle Width="80px" HorizontalAlign="Center" VerticalAlign="top" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn DataField="Name" FilterControlAltText="Filter Name column"
                                                                        HeaderText="Name" SortExpression="Name" UniqueName="Name">
                                                                        <HeaderStyle Width="230px" Font-Bold="true" HorizontalAlign="Center" />
                                                                        <ItemStyle Width="230px" HorizontalAlign="Left" VerticalAlign="top" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn DataField="Amount" FilterControlAltText="Filter Amount column"
                                                                        DataFormatString="{0:n2}" HeaderText="Amount" SortExpression="Amount" UniqueName="Amount">
                                                                        <HeaderStyle Width="100px" Font-Bold="true" HorizontalAlign="Center" />
                                                                        <ItemStyle Width="100px" HorizontalAlign="Right" VerticalAlign="top" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn DataField="UnAppl" FilterControlAltText="Filter UnAppl column"
                                                                        DataFormatString="{0:n2}" HeaderText="UnApplied" SortExpression="UnAppl" UniqueName="UnAppl">
                                                                        <HeaderStyle Width="100px" Font-Bold="true" HorizontalAlign="Center" />
                                                                        <ItemStyle Width="100px" HorizontalAlign="Right" VerticalAlign="top" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn DataField="docNum" FilterControlAltText="Filter docNum column"
                                                                        HeaderText="Doc Num" SortExpression="docNum" UniqueName="docNum">
                                                                        <HeaderStyle Width="120px" Font-Bold="true" HorizontalAlign="Center" />
                                                                        <ItemStyle Width="120px" HorizontalAlign="Left" VerticalAlign="top" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn DataField="PtyNum" FilterControlAltText="Filter PtyNum column"
                                                                        HeaderText="Pty Num" SortExpression="PtyNum" UniqueName="PtyName">
                                                                        <HeaderStyle Width="150px" Font-Bold="true" HorizontalAlign="Center" />
                                                                        <ItemStyle Width="150px" HorizontalAlign="Left" VerticalAlign="top" />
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
                            </ContentTemplate>
                        </telerik:RadWindow>
                        <telerik:RadWindow runat="server" ID="rwSearchBatches" Title="Commission Receipt Batches"
                            VisibleStatusbar="false" AutoSize="true" Modal="true" EnableShadow="true" Opacity="100"
                            Behaviors="Move,Close,Resize" KeepInScreenBounds="true">
                            <ContentTemplate>
                                <table id="tblCommRec" runat="server">
                                    <tr>
                                        <td>
                                            <table id="tblReceipts" runat="server">
                                                <tr>
                                                    <td>
                                                        <asp:Label ID="lblRecpDate" runat="server" Text="Date">
                                                        </asp:Label>
                                                    </td>
                                                    <td>
                                                        <telerik:RadDatePicker ID="rdpRecpDate" MaxDate="3000-01-01" MinDate="1800-01-01"
                                                            runat="server" Width="100px">
                                                            <DateInput ID="diRecpDate" runat="server" DateFormat="MM-dd-yyyy" TabIndex="1" ClientEvents-OnKeyPress="EnterKeyRestrict">
                                                            </DateInput>
                                                        </telerik:RadDatePicker>
                                                    </td>
                                                    <td>
                                                        <asp:Label ID="lblRwDescription" runat="server" Text="Description">
                                                        </asp:Label>
                                                    </td>
                                                    <td>
                                                        <telerik:RadTextBox ID="rtbRwDescription" runat="server" Width="170px" TabIndex="2"
                                                            ClientEvents-OnKeyPress="EnterKeyRestrict">
                                                        </telerik:RadTextBox>
                                                    </td>
                                                    <td>
                                                        <asp:Label ID="Label1" runat="server" Text="Gl Date">
                                                        </asp:Label>
                                                    </td>
                                                    <td>
                                                        <telerik:RadDatePicker ID="rdpRwGlDate" runat="server" MaxDate="3000-01-01" MinDate="1800-01-01"
                                                            Width="100px">
                                                            <DateInput ID="DateInput1" runat="server" DateFormat="MM-dd-yyyy" TabIndex="3" ClientEvents-OnKeyPress="EnterKeyRestrict">
                                                            </DateInput>
                                                        </telerik:RadDatePicker>
                                                    </td>
                                                </tr>
                                            </table>
                                            <table>
                                                <tr>
                                                    <td align="center" colspan="6">
                                                        <telerik:RadButton ID="rbFind" runat="server" AutoPostBack="false" Text="Find" TabIndex="4"
                                                            OnClientClicked="rbFind_OnClientClicked">
                                                        </telerik:RadButton>
                                                    </td>
                                                </tr>
                                                <tr>
                                                    <td colspan="4">
                                                        <telerik:RadGrid ID="rgCommBatches" runat="server" GridLines="None" PageSize="50"
                                                            PagerStyle-AlwaysVisible="true" AllowSorting="true" GroupPanelPosition="Top"
                                                            Width="600px" AllowPaging="true">
                                                            <ClientSettings Selecting-AllowRowSelect="true">
                                                                <ClientEvents OnGridCreated="rgReceiptBatch_OnGridCreated" OnCommand="rgReceiptBatch_OnCommand"
                                                                    OnRowSelected="rgCommBatches_OnRowSelected" />
                                                                <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                                            </ClientSettings>
                                                            <MasterTableView AutoGenerateColumns="False" ClientDataKeyNames="CommRecBchID,BankAccID,RecBchDate,Description,GlDate"
                                                                AllowMultiColumnSorting="true">
                                                                <NoRecordsTemplate>
                                                                    <center>
                                                                        No Commission Receipt records to display.</center>
                                                                </NoRecordsTemplate>
                                                                <Columns>
                                                                    <telerik:GridClientSelectColumn>
                                                                        <HeaderStyle HorizontalAlign="center" Width="30px" />
                                                                        <ItemStyle HorizontalAlign="Center" Width="30px" />
                                                                    </telerik:GridClientSelectColumn>
                                                                    <telerik:GridBoundColumn DataField="CommRecBchID" FilterControlAltText="Filter CommRecBchID column"
                                                                        SortExpression="CommRecBchID" UniqueName="CommRecBchID" Display="false">
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn DataField="BankAccID" FilterControlAltText="Filter BankAccID column"
                                                                        SortExpression="BankAccID" UniqueName="BankAccID" Display="false">
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn DataField="RecBchDate" FilterControlAltText="Filter RecBchDate column"
                                                                        HeaderText="Date" SortExpression="RecBchDate" UniqueName="RecBchDate">
                                                                        <HeaderStyle Width="100px" Font-Bold="true" HorizontalAlign="Center" />
                                                                        <ItemStyle Width="100px" HorizontalAlign="Center" VerticalAlign="top" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn DataField="Description" FilterControlAltText="Filter Description column"
                                                                        HeaderText="Description" SortExpression="Description" UniqueName="Description">
                                                                        <HeaderStyle Width="200px" Font-Bold="true" HorizontalAlign="Center" />
                                                                        <ItemStyle Width="200px" HorizontalAlign="Left" VerticalAlign="top" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn DataField="GlDate" FilterControlAltText="Filter  GlDate column"
                                                                        HeaderText="Gl Date" SortExpression="GlDate" UniqueName="GlDate">
                                                                        <HeaderStyle Width="80px" Font-Bold="true" HorizontalAlign="Center" />
                                                                        <ItemStyle Width="80px" HorizontalAlign="center" VerticalAlign="top" />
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
                                <asp:HiddenField ID="hfDefaultToTrdx" runat="server" />
                            </ContentTemplate>
                        </telerik:RadWindow>
                    </td>
                </tr>
            </table>
        </div>
    </form>
</body>
</html>
