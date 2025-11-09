<%@ Page Language="VB" AutoEventWireup="false" CodeFile="InvoiceReceipts.aspx.vb"
    Inherits="PM_InvoiceReceipts" %>

<%@ Register Src="~/Tools/ucSearchInvoiceReceipts.ascx" TagName="ucSearchInvoiceReceipts"
    TagPrefix="UC" %>
<%@ Register Src="~/Tools/ucClientAttachments.ascx" TagName="ucClientAttachments"
    TagPrefix="UC" %>
<%@ Register Src="~/Tools/ucSearchReceiptBatch.ascx" TagPrefix="UC" TagName="ReceiptBatch" %>
<%@ Register Src="~/Tools/ucGroupForGrid.ascx" TagPrefix="UC" TagName="ucGroupForGrid" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head id="Head1" runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
    <style type="text/css">
        #rgInvoiceReceipts .rgBatchCurrent
        {
            vertical-align: top !important;
        }
    </style>
</head>
<body>
    <form id="form1" runat="server">
    <telerik:RadScriptManager ID="rsmInvoiceReceipts" runat="server" EnablePageMethods="true">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
            </asp:ScriptReference>
        </Scripts>
    </telerik:RadScriptManager>
    <telerik:RadAjaxLoadingPanel ID="ralpInvoiceReceipts" runat="server">
    </telerik:RadAjaxLoadingPanel>
    <telerik:RadAjaxManager ID="ramInvoiceReceipts" runat="server" ClientEvents-OnRequestStart="ramInvoiceReceipts_OnRequestStart">
        <AjaxSettings>
            <telerik:AjaxSetting AjaxControlID="tblInvReceipts">
                <UpdatedControls>
                    <telerik:AjaxUpdatedControl ControlID="tblInvReceipts" LoadingPanelID="ralpInvoiceReceipts" />
                </UpdatedControls>
            </telerik:AjaxSetting>
        </AjaxSettings>
        <AjaxSettings>
            <telerik:AjaxSetting AjaxControlID="tblAttachmtDetails">
                <UpdatedControls>
                    <telerik:AjaxUpdatedControl ControlID="tblAttachmtDetails" LoadingPanelID="ralpInvoiceReceipts" />
                    <telerik:AjaxUpdatedControl ControlID="tblAttachmtDtl" />
                </UpdatedControls>
            </telerik:AjaxSetting>
        </AjaxSettings>
    </telerik:RadAjaxManager>
    <telerik:RadScriptBlock ID="rsbInvoiceReceipts" runat="server">
        <script type="text/javascript">
            var GrpName;
            var browserWinHeight;
            var oldnumm = "0";
            var Rdocumentnum;
            var Rdate;
            var Rtype;
            var Ramount;
            var Ropenamount;
            var Rappliedamount;
            var totall;
            var RreceiptID = 0;
            var receiptAllignment = 0;
            var valid = 0;
            var IsApplAmtAllowd = true;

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

                //                browserWinHeight = (browserWinHeight - 400);
                var tabStrip = $find("<%= rtsInvoiceReceiptBatch.ClientID %>");

                if (tabStrip != null) {

                    if (tabStrip.get_selectedTab().get_text() == "Receipt Batches") {

                        rgInvoiceReceipts_OnGridCreated($find("<%= rgInvoiceReceipts.ClientID %>"), '');
                        if ($find("rgInvoiceReceipts").get_masterTableView().get_dataItems().length > 0) {
                            valid = 1;
                        }
                        else {
                            valid = 0;
                        }

                    }
                    else if (tabStrip.get_selectedTab().get_text() == "Imaging") {
                        rgInvoiceReceiptImaging_OnGridCreated();

                    }
                    else if (tabStrip.get_selectedTab().get_text() == "Apply Receipt") {

                        //                        rgApplication_OnGridCreated();
                    }
                    else if (tabStrip.get_selectedTab().get_text() == "Query Receipt") {
                        rgAppliedQuery_OnGridCreated();
                        rgInvoiceReceiptQuery_OnGridCreated();
                    }
                    else if (tabStrip.get_selectedTab().get_text() == "Query Invoice") {
                        rgQueryInvApplied_OnGridCreated();
                        rgAppliedInvReceipt_OnGridCreated();
                    }
                }

            }
            
            //Redirect to WelcomeScreen.aspx
            function RedirectToWelcomeScreen() {
                var url = location.href;
                var urlparts = url.split("/");
                var refloc = '';
                if (urlparts[2].substr(9, 1) == ":") {
                    refloc = "/" + urlparts[3];
                }
                window.top.location.href = urlparts[0] + "/" + urlparts[2] + refloc + "/WelcomeScreen.aspx";
            }
            
            function rgInvoiceReceipts_OnGridCreated(sender, args) {
                 var scrollArea = $find("<%= rgInvoiceReceipts.ClientID %>").GridDataDiv;
                var provdecidedHt = browserWinHeight * 0.8;

                if (scrollArea != null) {
                    var dataHeight = $find("<%= rgInvoiceReceipts.ClientID %>").get_masterTableView().get_element().clientHeight;
                    if (provdecidedHt > dataHeight) {
                        scrollArea.style.height = dataHeight + 17 + "px";
                    }
                    else {
                        scrollArea.style.height = provdecidedHt + 17 + "px";
                    }
                }               
            }

            // Modified By Vignesh Babu.S.S on 01-03-2017
            function rgInvoiceReceiptImaging_OnGridCreated(sender, args) {
                var scrollArea = $find("<%= rgInvoiceReceiptImaging.ClientID %>").GridDataDiv;               
                var provdecidedHt = browserWinHeight * 0.60;

                if (scrollArea != null) {
                    var dataHeight = $find("<%= rgInvoiceReceiptImaging.ClientID %>").get_masterTableView().get_element().clientHeight;
                    if (provdecidedHt > dataHeight) {
                        scrollArea.style.height = dataHeight + 17 + "px";
                        $find("<%= rgInvoiceReceiptImaging.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                        $find("<%= rgInvoiceReceiptImaging.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                    }

                    else {
                        scrollArea.style.height = provdecidedHt + "px";
                        $find("<%= rgInvoiceReceiptImaging.ClientID %>").GridHeaderDiv.style.marginRight = "17px";
                        $find("<%= rgInvoiceReceiptImaging.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                    }
                }
            }

            function rgApplication_OnGridCreated(sender, args) {
                var scrollArea = $find("<%= rgApplication.ClientID %>").GridDataDiv;
                var provdecidedHt = browserWinHeight * 0.8;

                if (scrollArea != null) {
                    var dataHeight = $find("<%= rgApplication.ClientID %>").get_masterTableView().get_element().clientHeight;
                    if (provdecidedHt > dataHeight) {
                        scrollArea.style.height = dataHeight + "px";
                        $find("<%= rgApplication.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                        $find("<%= rgApplication.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                    }
                    else {
                        scrollArea.style.height = provdecidedHt + "px";
                        $find("<%= rgApplication.ClientID %>").GridHeaderDiv.style.marginRight = "17px";
                        $find("<%= rgApplication.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                    }
                }
            }

            // Modified By Vignesh Babu.S.S on 01-03-2017
            function rgInvoiceReceiptQuery_OnGridCreated(sender, args) {
                var scrollArea = $find("<%= rgInvoiceReceiptQuery.ClientID %>").GridDataDiv;                
                var provdecidedHt = browserWinHeight * 0.25;

                if (scrollArea != null) {
                    var dataHeight = $find("<%= rgInvoiceReceiptQuery.ClientID %>").get_masterTableView().get_element().clientHeight;
                    if (provdecidedHt > dataHeight) {
                        scrollArea.style.height = dataHeight + 17 + "px";
                        $find("<%= rgInvoiceReceiptQuery.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                        $find("<%= rgInvoiceReceiptQuery.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                    }
                    else {
                        scrollArea.style.height = provdecidedHt + "px";
                        $find("<%= rgInvoiceReceiptQuery.ClientID %>").GridHeaderDiv.style.marginRight = "17px";
                        $find("<%= rgInvoiceReceiptQuery.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                    }
                }
            }

            // Modified By Vignesh Babu.S.S on 01-03-2017 
            function rgAppliedQuery_OnGridCreated(sender, args) {
                var scrollArea = $find("<%= rgAppliedQuery.ClientID %>").GridDataDiv;                
                var provdecidedHt = browserWinHeight * 0.24;

                if (scrollArea != null) {
                    var dataHeight = $find("<%= rgAppliedQuery.ClientID %>").get_masterTableView().get_element().clientHeight;
                    if (provdecidedHt > dataHeight) {
                        scrollArea.style.height = dataHeight + "px";
                        $find("<%= rgAppliedQuery.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                        $find("<%= rgAppliedQuery.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                    }
                    else {
                        scrollArea.style.height = provdecidedHt + "px";
                        $find("<%= rgAppliedQuery.ClientID %>").GridHeaderDiv.style.marginRight = "17px";
                        $find("<%= rgAppliedQuery.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                    }
                    if ($find("<%= rgAppliedQuery.ClientID %>").get_masterTableView().get_selectedItems().length > 0) {
                        scrollArea.scrollTop = $find("<%= rgAppliedQuery.ClientID %>").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                    }
                }
            }

            function rgAppliedInvReceipt_OnGridCreated(sender, args) {
                var scrollArea = $find("<%= rgAppliedInvReceipt.ClientID %>").GridDataDiv;
                var provdecidedHt = browserWinHeight * 0.24;

                if (scrollArea != null) {
                    var dataHeight = $find("<%= rgAppliedInvReceipt.ClientID %>").get_masterTableView().get_element().clientHeight;
                    if (provdecidedHt > dataHeight) {
                        scrollArea.style.height = dataHeight + "px";
                        $find("<%= rgAppliedInvReceipt.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                        $find("<%= rgAppliedInvReceipt.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                    }

                    else {
                        scrollArea.style.height = provdecidedHt + "px";
                        $find("<%= rgAppliedInvReceipt.ClientID %>").GridHeaderDiv.style.marginRight = "17px";
                        $find("<%= rgAppliedInvReceipt.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                    }
                }
            }

            // Modified By Vignesh Babu.S.S on 01-03-2017
            function rgQueryInvApplied_OnGridCreated(sender, args) {
                var scrollArea = $find("<%= rgQueryInvApplied.ClientID %>").GridDataDiv;
                var provdecidedHt = browserWinHeight * 0.24;

                if (scrollArea != null) {
                    var dataHeight = $find("<%= rgQueryInvApplied.ClientID %>").get_masterTableView().get_element().clientHeight;
                    if (provdecidedHt > dataHeight) {
                        scrollArea.style.height = dataHeight + "px";
                        $find("<%= rgQueryInvApplied.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                        $find("<%= rgQueryInvApplied.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                    }
                    else {
                        scrollArea.style.height = provdecidedHt + "px";
                        $find("<%= rgQueryInvApplied.ClientID %>").GridHeaderDiv.style.marginRight = "17px";
                        $find("<%= rgQueryInvApplied.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                    }
                    if ($find("<%= rgQueryInvApplied.ClientID %>").get_masterTableView().get_selectedItems().length > 0) {
                        scrollArea.scrollTop = $find("<%= rgQueryInvApplied.ClientID %>").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                    }
                }
            }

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
            function ReceiptInsert_Click() {
                if (document.getElementById("<%= hfRecpBatchId.ClientID %>").value == "") {
                    alert("Please Select/Create a Batch");
                    return false;
                }
                else {
                    $find('<%= rgInvoiceReceipts.ClientID%>').get_batchEditingManager().addNewRecord($find('<%= rgInvoiceReceipts.ClientID%>').get_masterTableView());
                }
                return false;

            }

            function ReceiptSaveChanges_OnClientClick() {

                var grid = $find("<%= rgInvoiceReceipts.ClientID %>");
                if (!grid.get_batchEditingManager().hasChanges(grid.get_masterTableView())) {
                    alert("No Changes to save.");
                    return false;
                }
                grid.get_batchEditingManager().saveChanges(grid.get_masterTableView());

                return false;
            }

            function ReceiptCancelChanges_OnClientClick() {

                var grid = $find("<%= rgInvoiceReceipts.ClientID %>");
                if (grid.get_batchEditingManager().hasChanges(grid.get_masterTableView())) {
                    var res = confirm("There are Unsaved Changes. Are you sure you want to continue?");
                    if (res == false)
                        return false;
                }
                grid.get_batchEditingManager().cancelChanges(grid.get_masterTableView());

                return false;
            }


            function ReceiptshowHideClearFilter_OnClientClick() {

                var grid = $find("<%= rgInvoiceReceipts.ClientID %>");
                if (grid.get_batchEditingManager().hasChanges(grid.get_masterTableView())) {
                    var res = confirm("There are Unsaved Changes. Are you sure you want to continue?");
                    if (res == false)
                        return false;
                }
            }

            function RebindGridButton_OnClientClick(sender) {
                document.getElementById("<%= hfRefreshButton.ClientID %>").value = "Yes";
            }

            function ucSearchReceiptsReturn(ReceBatchID) {
                document.getElementById("<%= hfRecpBatchId.clientID %>").value = ReceBatchID;
                document.getElementById("<%=btnSelRecepBatch.ClientID %>").click();

            }

            function rgInvoiceReceipts_OnCommand(sender, args) {
                if (args.get_commandName() == "InitInsert") {
                    if (document.getElementById("<%= hfRecpBatchId.ClientID %>").value == "") {
                        alert("Please Select/Create a Batch");
                        args.set_cancel(true);
                    }
                }

            }
            //            To search
            function ibSearchReceipts_OnClientClick(sender) {
                $find("<%= ralpInvoiceReceipts.ClientID %>").show("<%= tblInvReceipts.ClientID %>");
                ucSearchReceipts();
                return false;
            }
            function hideAjax() {
                $find("<%= ralpInvoiceReceipts.ClientID %>").hide("<%= tblInvReceipts.ClientID %>");
            }
            var receiptCmdName = "";

            function ReceiptInsert_Click(sender) {
                var grid = $find('<%= rgInvoiceReceipts.ClientID%>');
                grid.clearSelectedItems();
                IsInsert = true;
                receiptCmdName = "Insert";
                grid.get_masterTableView().fireCommand("InitInsert", "")
                return false;
            }

            function rgInvoiceReceipts_OnRowClick(sender, args) {
                IsInsert = false;
            }

            var IsEditable = true;
            var allowRowSelect = false;


            var hiddenTest;
            function rgInvoiceReceipts_OnBatchEditOpening(sender, args) {

                if (args.get_row().id.indexOf("-") == -1) {
                    var lblHidden = $telerik.findElement(args.get_row(), "lblItHidden");
                    hiddenTest = lblHidden.innerHTML;

                    if (parseInt(lblHidden.innerHTML) > 0) {
                        if (args.get_columnUniqueName() != "MEMO")
                            args.set_cancel(true);
                    }
                }

            }

            function rgInvoiceReceipts_OnBatchEditOpened(sender, args) {


                if (args.get_columnUniqueName() == "GRP_ID") {
                    var GrpNum = $telerik.findControl(args.get_cell(), "GRP_ID_ucGroupForGrid_rcbGroup");
                    $telerik.findControl(args.get_cell(), "GRP_ID_ucGroupForGrid_rcbGroup").requestItems();
                }


                if (args.get_columnUniqueName() == "DOCUMENT_TYPE") {
                    if (IsInsert) {
                        var defaultValue = $find("<%= rcbDefault.ClientID%>").get_text();
                        var DocumentType = $telerik.findControl(args.get_cell(), "rcbDocumentType").findItemByText(defaultValue);
                        DocumentType.select();
                    }
                }

                var amount = $telerik.findControl(args.get_cell(), "rntbAmount");
                if (args.get_columnUniqueName() == "AMOUNT") {
                    if (amount.get_value() == "")
                        amount.set_value(".00");
                    if (args.get_row().control.get_itemIndexHierarchical().indexOf("-") != -1) {
                        for (var i = 0; i < $find('<%= rgInvoiceReceipts.ClientID%>').get_masterTableView().get_dataItems().length; i++) {
                            var row = $find('<%= rgInvoiceReceipts.ClientID%>').get_masterTableView().get_dataItems()[i];
                            if (row.get_itemIndexHierarchical().indexOf("-") != -1)
                                $find('<%= rgInvoiceReceipts.ClientID%>').get_masterTableView().getCellByColumnUniqueName(row, "DelCmdClmn").style.visibility = "hidden";
                            else
                                break;
                        }
                    }
                }
                rgInvoiceReceipts_OnGridCreated();
            }

            function rgInvoiceReceipts_OnBatchEditClosed(sender, args) {
                if (args.get_columnUniqueName() == "AMOUNT") {
                    if (args.get_row().control.get_itemIndexHierarchical().indexOf("-") != -1) {
                        for (var i = 0; i < $find('<%= rgInvoiceReceipts.ClientID%>').get_masterTableView().get_dataItems().length; i++) {
                            var row = $find('<%= rgInvoiceReceipts.ClientID%>').get_masterTableView().get_dataItems()[i];
                            if (row.get_itemIndexHierarchical().indexOf("-") != -1)
                                $find('<%= rgInvoiceReceipts.ClientID%>').get_masterTableView().getCellByColumnUniqueName(row, "DelCmdClmn").style.visibility = "";
                            else
                                break;
                        }
                    }
                }
                rgInvoiceReceipts_OnGridCreated();
            }

            function rcbGroup_SelectedIndexChanged(sender, args) {
                if (sender.get_value() != "") {
                    var grpname = sender.get_selectedItem().get_attributes().getAttribute("name");
                    var lblGrpName = document.getElementById(sender.get_id().replace("GRP_ID_ucGroupForGrid_rcbGroup", "GROUPS.NAME_lblGrpName"));
                    lblGrpName.innerHTML = grpname;
                }
            }

            function cvGroup_ClientValidationFunction(sender, args) {
                var rcbGroup = $find(sender.id.replace("cvGroup", "ucGroupForGrid_rcbGroup"));

                if (rcbGroup.get_value() == "") {
                    args.IsValid = false;
                }
                else {
                    args.IsValid = true;
                }
            }

            function ibeLabETDel_OnClientClick(sender) {

                if (confirm("Are you sure you want to delete this Batch?") == true) {
                }
                else {
                    return false;
                }
            }

            function imgbtnAttach_OnClientClick(sender, itemIndex) {
                var hfPmInvRecId = document.getElementById(sender.id.replace("imgbtnAttach", "hfPmInvRecId")).value;
                // Modified by Karthik on 05-Oct-2016
                document.getElementById("<%= ucClientAttachments.ClientID %>" + "_hfCurrentContextAttchmtId").value = "PM_INV_REC_ID"
                document.getElementById("<%= ucClientAttachments.ClientID %>" + "_hfPmInvRecId").value = hfPmInvRecId;
                document.getElementById("<%= ucClientAttachments.ClientID %>" + "_hfShowHierarchy").value = "N";

                var masterTableView = $find("<%= rgInvoiceReceiptImaging.ClientID %>").get_masterTableView();
                masterTableView.get_dataItems()[itemIndex].set_selected(true);
                var docNum = masterTableView.get_selectedItems()[0].getDataKeyValue("document_number");
                var batchDate = new Date(masterTableView.get_selectedItems()[0].getDataKeyValue("batch_date")).format("MM-dd-yyyy");
                var grpName = masterTableView.get_selectedItems()[0].getDataKeyValue("name");
                document.getElementById("<%= ucClientAttachments.ClientID %>_rwAttachment_C_hfAttWndTitle").value = " Attachments - Document #: " + docNum + " / Batch Date: " + batchDate + " / Group Name: " + grpName;

                $find("<%= ucClientAttachments.ClientID %>_rwAttachment").show();
                GetBindAttachments();
                return false;

            }

            function ucAttachmentClose() {
                if ($find("<%= rtsInvoiceReceiptBatch.ClientID %>").get_selectedTab().get_text() == "Imaging")
                    document.getElementById("<%=btnAttachmentClose.ClientID %>").click();
            }
            //Apply Receipt//

            function ibSearchInvoice_OnClientClick(sender) {
                var grpId = document.getElementById("<%= hfGroupId.ClientID %>").value;
                if (grpId == "" || grpId == 0) {

                    alert("Please select a Group");
                    return false;
                }
                else {
                    if ($find("rgApplication") != null) {
                        if ($find("rgApplication").get_masterTableView() != null) {

                            var item;
                            var IsChangesExists = false;
                            var gridCount = $find("rgApplication").get_masterTableView().get_dataItems().length;
                            for (item = 0; item < gridCount; item++) {
                                if (($telerik.findElement($find("rgApplication").get_masterTableView().get_dataItems()[item].get_element(), "txtApplAmt").style.backgroundColor == "rgb(255, 106, 106)") || ($telerik.findElement($find("rgApplication").get_masterTableView().get_dataItems()[item].get_element(), "txtApplAmt").style.backgroundColor == "rgb(128, 255, 128)")) {
                                    IsChangesExists = true;
                                    break;
                                }
                            }
                        }
                    }
                    if (IsChangesExists == true) {
                        alert("Save or Cancel the existing changes.");
                        return false;
                    }
                    else {
                        ucSearchInvoiceReceipts(grpId);
                        return false;
                    }
                }
            }



            function ucSearchInvoiceReceiptsReturn(ReceiptID, DocNo, Date, Type, Amount, OpenAmount, AppliedAmount, Memo) {
                var tabStrip = $find("<%= rtsInvoiceReceiptBatch.ClientID %>");

                if (tabStrip.get_selectedTab().get_text() == "Apply Receipt") {

                    document.getElementById("<%= hfSelBatchId.clientID %>").value = ReceiptID;
                    RreceiptID = ReceiptID;
                    document.getElementById("<%= rtbDocumentNum.ClientID %>").value = DocNo;
                    Rdocumentnum = DocNo;
                    document.getElementById("<%= rtbRecpDate.ClientID %>").value = Date;
                    Rdate = Date;
                    document.getElementById("<%= rtbdocumentType.ClientID %>").value = Type;
                    Rtype = Type;
                    document.getElementById("<%= rtbAmount.ClientID %>").value = Amount;
                    Ramount = Amount;
                    document.getElementById("<%= rtbOpenAmount.ClientID %>").value = OpenAmount;
                    Ropenamount = OpenAmount;
                    document.getElementById("<%= rtbAppliedAmount.clientID %>").value = AppliedAmount;
                    Rappliedamount = AppliedAmount;
                    document.getElementById("<%= rtbMemo.ClientID %>").value = Memo;
                    Rmemo = Memo;
                    document.getElementById("<%= btnApplyVisible.ClientID %>").click();
                }


            }


            function GrpNumSelectedIndexChanged(sender, args) {

                if (sender.get_value() != "") {
                    var rtbName = $find("<%= rtbName.ClientID %>");
                    var grpname = sender.get_selectedItem().get_attributes().getAttribute("name");

                    rtbName.set_value(grpname);
                    RreceiptID = 0;
                    document.getElementById("<%= hfGroupID.ClientID %>").value = sender.get_selectedItem().get_value();
                    document.getElementById("<%= rtbDocumentNum.ClientID %>").value = "";
                    document.getElementById("<%= rtbRecpDate.ClientID %>").value = "";
                    document.getElementById("<%= rtbdocumentType.ClientID %>").value = "";
                    document.getElementById("<%= rtbAmount.ClientID %>").value = "";
                    document.getElementById("<%= rtbOpenAmount.ClientID %>").value = "";
                    document.getElementById("<%= rtbAppliedAmount.clientID %>").value = "";
                    document.getElementById("<%= rtbMemo.ClientID %>").value = "";
                    document.getElementById("<%= hfSelBatchId.clientID %>").value = 0;
                    document.getElementById("<%= btnInvReceipt.ClientID %>").click();

                }
            }

            function GrpNum_OnClientTextChange(sender, args) {

                if (sender.get_value() == "") {

                    var rtbName = $find("<%= rtbName.ClientID %>").set_value("");
                    $find("<%= rtbDocumentNum.ClientID %>").set_value("");
                    $find("<%= rtbRecpDate.ClientID %>").set_value("");
                    $find("<%= rtbdocumentType.ClientID %>").set_value("");
                    $find("<%= rtbAmount.ClientID %>").set_value("");
                    $find("<%= rtbOpenAmount.ClientID %>").set_value("");
                    $find("<%= rtbAppliedAmount.ClientID %>").set_value("");
                    $find("<%= rtbMemo.ClientID %>").set_value("");
                    $find("<%= rtbName.ClientID %>").set_value("");
                    document.getElementById("<%= hfSelBatchId.clientID %>").value = 0;
                    document.getElementById("<%= hfGroupID.ClientID %>").value = 0;
                    document.getElementById("<%= btnInvReceipt.ClientID %>").click();
                }
            }

            function GrpNum_OnClientDropDownOpening(sender, args) {

                var item;
                var grpNumSel = 0;
                if ($find("rgApplication") != null) {
                    if ($find("rgApplication").get_masterTableView() != null) {
                        var gridCount = $find("rgApplication").get_masterTableView().get_dataItems().length;
                        for (item = 0; item < gridCount; item++) {
                            if (($telerik.findElement($find("rgApplication").get_masterTableView().get_dataItems()[item].get_element(), "txtApplAmt").style.backgroundColor == "rgb(255, 106, 106)") || ($telerik.findElement($find("rgApplication").get_masterTableView().get_dataItems()[item].get_element(), "txtApplAmt").style.backgroundColor == "rgb(128, 255, 128)")) {
                                $find("<%= rgApplication.ClientID %>").get_masterTableView().clearSelectedItems();
                                grpNumSel = 1;
                                break;
                            }
                        }
                    }
                }
                if (grpNumSel == 1) {
                    alert("Save or Cancel the existing changes.");
                    args.set_cancel(true);
                    return false;
                }
            }

            var oldApplAmt = "";
            var mask = "";
            function rgApplication_OnBatchEditOpened(sender, args) {
                var apAmount = $telerik.findControl(args.get_cell(), "rntbApplAmt");
                if (args.get_columnUniqueName() == "APPLIED_AMOUNT") {
                    oldApplAmt = $telerik.findControl(args.get_cell(), "rntbApplAmt").get_value().toString();
                    mask = oldApplAmt;
                    if (apAmount.get_value() == "")
                        apAmount.set_value(".00");
                }
            }

            function rgApplication_OnBatchEditClosed(sender, args) {
                oldApplAmt = "";
                var apAmmount = $telerik.findControl(args.get_cell(), "rntbApplAmt");
                if (args.get_columnUniqueName() == "APPLIED_AMOUNT") {
                    if (apAmmount.get_value() == "")
                        apAmmount.set_value(".00");
                }
            }


            Number.prototype.format = function (n, x) {
                var re = '\\d(?=(\\d{' + (x || 3) + '})+' + (n > 0 ? '\\.' : '$') + ')';
                return this.toFixed(Math.max(0, ~ ~n)).replace(new RegExp(re, 'g'), '$&,');
            };





            function rntbApplAmt_OnBlur(sender, args) {

                var fig = "";
                var newinvoiceAmount = parseFloat(document.getElementById(sender.get_id().replace("APPLIED_AMOUNT_rntbApplAmt", "INVOICE_AMOUNT_lblInvoiceAmount")).innerHTML.replace(/,/g, ""));
                oldApplAmt = sender.get_value().toString();

            }
            //Amount Format//
            function format(n, currency) {
                return currency + " " + n.toFixed(2).replace(/(\d)(?=(\d{3})+\.)/g, "$1,");
            }



            var IsTheApplAmtAllowd = true;

            function txtApplAmt_onmousedown(sender, GridItemIndex) {


                $find("<%= rgApplication.ClientID %>").get_masterTableView().clearSelectedItems();
                $find("<%= rgApplication.ClientID %>").get_masterTableView().get_dataItems()[GridItemIndex].set_selected(true);
            }
            var oldnumm;

            function txtApplAmt_onfocus(sender, args) {

                if (RreceiptID == 0) {
                    $find("<%= rgApplication.ClientID %>").get_masterTableView().clearSelectedItems();
                    return false;
                }
                if (document.getElementById("<%= rtbOpenAmount.ClientID %>").value < 0) {
                    document.getElementById("<%= rtbOpenAmount.ClientID %>").style.backgroundColor = "#FF6A6A";
                }

                //For getting focus and for validation to check whether the focusing amount is lesser than Invoice open amount else it will produce alert//
                totall = 0;
                oldnumm = sender.value;
                oldnumm = ((oldnumm == "") ? "0" : oldnumm);
                oldnumm = parseFloat(oldnumm.replace(/,/g, ""));

                var newinvoiceAmount = parseFloat(document.getElementById(sender.id.replace("txtApplAmt", "lblITInvoiceAmount")).innerHTML.replace(/,/g, ""));
                var invOpenAmt = document.getElementById(sender.id.replace("txtApplAmt", "lblitopAmount")).innerHTML;
                var hiddenamt = document.getElementById(sender.id.replace("txtApplAmt", "lblHiddenitopAmount")).innerHTML;
                var hiddenAppliedAmount = document.getElementById(sender.id.replace("txtApplAmt", "lblHiddenITAppliedAmount")).innerHTML;
                hiddenAppliedAmount = ((hiddenAppliedAmount == "") ? "0" : hiddenAppliedAmount);
                hiddenAppliedAmount = parseFloat(hiddenAppliedAmount.replace(/,/g, ""));

                hiddenamt = ((hiddenamt == "") ? "0" : hiddenamt);
                hiddenamt = parseFloat(hiddenamt.replace(/,/g, ""));


                if (newinvoiceAmount == "") {
                    newinvoiceAmount = "0";
                }

                hiddenAmount = hiddenAppliedAmount + hiddenamt;
                invOpenAmt = parseFloat(invOpenAmt.replace(/,/g, ""));
                var result = newinvoiceAmount - oldnumm                
            }

            var postingErrorControlID = "";
            var alertFlagAR = "Y";

            function txtApplAmt_onchange(sender, event, Index) {

                var newinvoiceAmount = parseFloat(document.getElementById(sender.id.replace("txtApplAmt", "lblITInvoiceAmount")).innerHTML.replace(/,/g, "")); //Invoice amount from Invoice without amount format//
                var newAppliedAmount = sender.value; //applied Amount from text box//
                var newOpenAAmount = parseFloat(document.getElementById(sender.id.replace("txtApplAmt", "lblitopAmount")).innerHTML.replace(/,/g, "")); //Open amount form Invoice without amount format//
                var newOpenAmount = document.getElementById(sender.id.replace("txtApplAmt", "lblitopAmount")).innerHTML; //Open amount form Invoice//
                var hiddenOpenAmount = parseFloat(document.getElementById(sender.id.replace("txtApplAmt", "lblHiddenitopAmount")).innerHTML.replace(/,/g, "")); //Hidden Open amount form Invoice without amount format//
                var hiddenAppliedAmount = document.getElementById(sender.id.replace("txtApplAmt", "lblHiddenITAppliedAmount")).innerHTML; //Hidden Applied amount form Invoice without amount format//
                newOpenAmount = parseFloat(newOpenAmount.replace(/,/g, ""));
                var recReceivedAmount = $find("<%= rtbAmount.ClientID %>").get_value(); //Open amount form Invoice Receipt amount format//
                var recRReceivedAmt = parseFloat(recReceivedAmount.replace(/,/g, "")); //Open amount form Invoice Receipt without amount format//
                var recAppAmtt = parseFloat($find("<%= rtbAppliedAmount.clientID %>").get_value().replace(/,/g, "")); //Applied amount form Invoice Receipt without amount format//
                var recOpenAmount = parseFloat($find("<%= rtbOpenAmount.ClientID %>").get_value().replace(/,/g, "")); //Open amount form Invoice Receipt without amount format//
                var recrApp = $find("<%= rtbAppliedAmount.clientID %>").get_value(); //Open amount form Invoice Receipt amount format//
                var recrOpp = $find("<%= rtbOpenAmount.ClientID %>").get_value(); //Open amount form Invoice Receipt amount format//
                newAppliedAmount = ((newAppliedAmount == "") ? "0" : newAppliedAmount);
                recAppAmtt = ((recAppAmtt == "") ? "0" : recAppAmtt);
                newAppliedAmount = parseFloat(newAppliedAmount.replace(/,/g, ""));


                var row = $find("<%= rgApplication.ClientID %>").get_masterTableView().get_selectedItems()[0];

                hiddenAppliedAmount = ((hiddenAppliedAmount == "") ? "0" : hiddenAppliedAmount);
                hiddenAppliedAmount = parseFloat(hiddenAppliedAmount.replace(/,/g, ""));
                hiddenOpenAmount = ((hiddenOpenAmount == "") ? 0 : hiddenOpenAmount);

                var oldie = document.getElementById(sender.id.replace("txtApplAmt", "lblOldITAppliedAmount")).innerHTML //Taking the Old-Instant Applied Amount//

                // For Invoice Receipt  Applied Amount calculation //

                if (row != undefined) {
                    var totalAppliedAmt = 0; //check if receipt applied amount is not equal to zero//
                    if (totall < 0 && recAppAmtt != 0) {
                        totalAppliedAmt = recAppAmtt - oldie + ((newAppliedAmount == "") ? 0 : newAppliedAmount);
                    }
                    else {
                        totalAppliedAmt = recAppAmtt - oldnumm + ((newAppliedAmount == "") ? 0 : newAppliedAmount);
                    }
                }
                totalAppliedAmt1 = format(totalAppliedAmt, "");
                if (oldnumm == newAppliedAmount && newAppliedAmount != 0) {
                    return false;
                }

                // Open Amount Calculation for Invoice //


                if (newAppliedAmount != 0) {

                    hiddenAmount = hiddenAppliedAmount + hiddenOpenAmount; //Calculated Amount=old applied amount-old open amount//
                    var count = hiddenAmount - newAppliedAmount; //count=Calculated Amount-New Applied Amount//

                    if (count < 0) {
                        total = -1;
                    }
                    else {
                        var total = (oldnumm - newAppliedAmount) + newOpenAmount;

                    }

                    //     var total = newinvoiceAmount - newAppliedAmount;
                    calc = hiddenOpenAmount + hiddenAppliedAmount; //By adding old applied amount and old open amount
                    calc = format(calc, "");

                    if (total < 0) {

                        sender.style.backgroundColor = "#FF6A6A"; //red colour to show error//
                        postingErrorControlID = sender.id;
                        document.getElementById(sender.id.replace("txtApplAmt", "lblitopAmount")).innerHTML = calc;                        

                        //Added by Yogesh  -- Start
                        if (alertFlagAR == "Y")
                        alert("Applied Amount Should not exceed the Invoice Open Amount");
                        $find("rgApplication").get_masterTableView().clearSelectedItems();
                        window.setTimeout(function () {
                        alertFlagAR = "N";

                            sender.focus();
                            $find("rgApplication").get_masterTableView().get_dataItems()[sender.parentElement.parentElement.parentElement.rowIndex - 1].set_selected(true);

                        }, 100);

                        return false;
                        document.getElementById(sender.id.replace("txtApplAmt", "lblOldITAppliedAmount")).innerHTML = oldnumm;
                        //Added by Yogesh  -- End


                    }
                    else {
                        IsApplAmtAllowd = true;
                        if (newAppliedAmount != 0 && oldnumm != 0) {
                            if (newAppliedAmount == oldnumm) {
                                sender.style.color = "#000000";  //Black color
                                sender.style.backgroundColor = "#FFFFFF"; //White Color
                                sender.SetFocus();
                                return false;
                            }
                        }
                        total = format(total, "");
                        sender.style.backgroundColor = "#80FF80";
                        $find("<%= rtbAppliedAmount.clientID %>").set_value(totalAppliedAmt1);
                        document.getElementById(sender.id.replace("txtApplAmt", "lblitopAmount")).innerHTML = total;
                    }
                }
                else {

                    if (newAppliedAmount != 0 && oldnumm != 0) {
                        if (newAppliedAmount == oldnumm) {
                            sender.style.color = "#000000";  //Black color
                            sender.style.backgroundColor = "#FFFFFF"; //White Color
                            sender.focus();
                            return false;
                        }
                    }

                    results = oldnumm + newOpenAmount;
                    results = format(results, "");
                    sender.style.backgroundColor = "#80FF80";
                    $find("<%= rtbAppliedAmount.clientID %>").set_value(totalAppliedAmt1);

                    userIsEditingSomething = "true";
                    document.getElementById(sender.id.replace("txtApplAmt", "lblitopAmount")).innerHTML = results;
                }


                // To change Open Amount in Invoice Receipt //

                var OpAmt = recRReceivedAmt - totalAppliedAmt;

                if (newAppliedAmount != 0 && oldnumm != 0) {
                    if (newAppliedAmount == oldnumm) {
                        sender.focus();
                        sender.style.color = "#000000";  //Black color
                        sender.style.backgroundColor = "#FFFFFF"; //White Color
                        return false;
                    }
                }

                IsApplAmtAllowd = true;
                sender.style.backgroundColor = "#80FF80";

                OpAmt = format(OpAmt, "");
                $find("<%= rtbOpenAmount.ClientID %>").set_value(OpAmt);
                if (newAppliedAmount == "0" || newAppliedAmount == "") {
                    sender.value = 0.00
                }

                if (newAppliedAmount == hiddenAppliedAmount) {
                    sender.style.color = "#000000";  //Black color
                    sender.style.backgroundColor = "#FFFFFF"; //White Color
                }
                if (document.getElementById("<%= rtbOpenAmount.ClientID %>").value < 0) {
                    document.getElementById("<%= rtbOpenAmount.ClientID %>").style.backgroundColor = "#FF6A6A";
                }
                var items;
                var IsChanges = false;
                var gridCounts = $find("rgApplication").get_masterTableView().get_dataItems().length;
                for (items = 0; items < gridCounts; items++) {
                    if (($telerik.findElement($find("rgApplication").get_masterTableView().get_dataItems()[items].get_element(), "txtApplAmt").style.backgroundColor == "rgb(255, 106, 106)") || ($telerik.findElement($find("rgApplication").get_masterTableView().get_dataItems()[items].get_element(), "txtApplAmt").style.backgroundColor == "rgb(128, 255, 128)")) {
                        IsChanges = true;
                        countMouseOut = 1;
                        break;
                    }
                }

                if (IsChanges == true) {
                    document.getElementById("<%= rtbAppliedAmount.ClientID %>").style.backgroundColor = "#80FF80";
                }
                else {
                    countMouseOut = 0;
                }

            }
            var countMouseOut = 0;

            function txtApplAmt_OnKeyDown(sender, event, Index) {
                if (RreceiptID == 0) {
                    $find("<%= rgApplication.ClientID %>").get_masterTableView().clearSelectedItems();
                    alert("Please select a Receipt.");
                    return false;
                }

                // when User press Shift + Tab key
                if (((event.shiftKey) && (event.keyCode == 9)) || (event.keyCode == 38)) {
                    $find("<%=rgApplication.ClientID%>").get_masterTableView().get_dataItems()[Index].set_selected(false);
                    if ($find("<%=rgApplication.ClientID%>").get_masterTableView().get_dataItems()[(Index - 1)] != undefined) {
                        $find("<%=rgApplication.ClientID%>").get_masterTableView().get_dataItems()[(Index - 1)].set_selected(true);
                    }
                    else
                        $find("<%=rgApplication.ClientID%>").get_masterTableView().get_dataItems()[Index].set_selected(true);
                    return false;
                }
                //when User press Enter or Tab key
                else if ((event.keyCode == 13) || (event.keyCode == 9) || (event.keyCode == 40)) {
                    $find("<%=rgApplication.ClientID%>").get_masterTableView().get_dataItems()[Index].set_selected(false);
                    if ($find("<%=rgApplication.ClientID%>").get_masterTableView().get_dataItems()[(Index + 1)] != undefined) {
                        $find("<%=rgApplication.ClientID%>").get_masterTableView().get_dataItems()[(Index + 1)].set_selected(true);
                    }
                    else
                        $find("<%=rgApplication.ClientID%>").get_masterTableView().get_dataItems()[Index].set_selected(true);
                    return false;
                }
                if (sender.readOnly) {
                    var evt = event || window.event;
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


            function rgApplication_OnCommand(sender, args) {

                if (args.get_commandName() == "RebindGrid") {
                    var item;
                    countMouseOut = 0;
                    var IsChangesExists = false;
                    var gridCount = sender.get_masterTableView().get_dataItems().length;
                    for (item = 0; item < gridCount; item++) {
                        if (($telerik.findElement(sender.get_masterTableView().get_dataItems()[item].get_element(), "txtApplAmt").style.backgroundColor == "rgb(255, 106, 106)") || ($telerik.findElement(sender.get_masterTableView().get_dataItems()[item].get_element(), "txtApplAmt").style.backgroundColor == "rgb(128, 255, 128)")) {
                            IsChangesExists = true;
                            break;

                        }


                    }
                    if (IsChangesExists) {
                        if (!confirm("Are you sure want to Discard this Changes?")) {
                            args.set_cancel(true);
                            return false;
                        }

                    }
                    else {
                        alert("No changes has been made.");
                        args.set_cancel(true);
                        return false;

                    }


                    $find("<%= rtbDocumentNum.ClientID %>").set_value(Rdocumentnum);
                    $find("<%= rtbRecpDate.ClientID %>").set_value(Rdate);
                    $find("<%= rtbdocumentType.ClientID %>").set_value(Rtype);
                    $find("<%= rtbAmount.ClientID %>").set_value(Ramount);
                    $find("<%= rtbOpenAmount.ClientID %>").set_value(Ropenamount);
                    $find("<%= rtbAppliedAmount.ClientID %>").set_value(Rappliedamount);
                    $find("<%= rtbMemo.ClientID %>").set_value(Rmemo);


                }

                else if (args.get_commandName() == "BatchEdit") {
                    var errOccurs = 0;
                    countMouseOut = 0;
                    var gridCount = sender.get_masterTableView().get_dataItems().length;
                    var item;
                    var IsChangesExists = false;
                    for (item = 0; item < gridCount; item++) {

                        sender.get_masterTableView().clearSelectedItems();
                        //To check if there is any Red colour cell in the Applied amount column if it is means it makes alert//
                        if ($telerik.findElement(sender.get_masterTableView().get_dataItems()[item].get_element(), "txtApplAmt").style.backgroundColor == "rgb(255, 106, 106)") {
                            $telerik.findElement(sender.get_masterTableView().get_dataItems()[item].get_element(), "txtApplAmt").focus();

                            sender.get_masterTableView().get_dataItems()[item].set_selected(true);
                            errOccurs = 1;
                            IsChangesExists = true;
                            args.set_cancel(true);
                            break;
                        }
                        if ($telerik.findElement(sender.get_masterTableView().get_dataItems()[item].get_element(), "txtApplAmt").style.backgroundColor == "rgb(128, 255, 128)") {
                            IsChangesExists = true;
                        }

                    }
                    if (!IsChangesExists) {
                        alert("No changes has been made.");
                        args.set_cancel(true);
                        return false;

                    }
                    if (errOccurs != 1) {
                        Rdocumentnum = document.getElementById("<%= rtbDocumentNum.ClientID %>").value;
                        Rdate = document.getElementById("<%= rtbRecpDate.ClientID %>").value;
                        Rtype = document.getElementById("<%= rtbdocumentType.ClientID %>").value;
                        Ramount = document.getElementById("<%= rtbAmount.ClientID %>").value;
                        Ropenamount = document.getElementById("<%= rtbOpenAmount.ClientID %>").value;
                        Rappliedamount = document.getElementById("<%= rtbAppliedAmount.clientID %>").value;
                        Rmemo = document.getElementById("<%= rtbMemo.ClientID %>").value;
                    }
                }
            }


            function rgApplication_OnRowSelected(sender, args) {
                // alert("txtApplAmt_OnKeyDown");
                // oldApplAmt = "";
                alertFlagAR = "Y";
                if (sender.get_masterTableView().get_dataItems()[args.get_itemIndexHierarchical()].findElement("txtApplAmt") != null)
                    sender.get_masterTableView().get_dataItems()[args.get_itemIndexHierarchical()].findElement("txtApplAmt").focus();
            }
            var IsReceiptEdited = false;



            function OnTextChanged(sender, args) {
                if (sender._value < 0) {
                    document.getElementById("<%= rtbOpenAmount.ClientID %>").style.backgroundColor = "#FF6A6A";
                }

            }
            function OnMouseOut(sender, args) {
                if (sender._value < 0) {
                    document.getElementById("<%= rtbOpenAmount.ClientID %>").style.backgroundColor = "#FF6A6A";
                }
            }
            function OnMouseOver(sender, args) {
                if (sender._value < 0) {
                    document.getElementById("<%= rtbOpenAmount.ClientID %>").style.backgroundColor = "#FF6A6A";
                }
            }
            function OnLoad(sender, args) {
                if (sender._value < 0) {
                    document.getElementById("<%= rtbOpenAmount.ClientID %>").style.backgroundColor = "#FF6A6A";
                }
            }

            function OnClientTabSelecting(sender, args) {
                var item;
                var IsChangesExists = false;
                countMouseOut = 0;
                var tabStrip = $find("<%= rtsInvoiceReceiptBatch.ClientID %>");
                if (tabStrip.get_selectedTab().get_text() == "Apply Receipt") {
                    if ($find("rgApplication") != null) {
                        if ($find("rgApplication").get_masterTableView() != null) {
                            var gridCount = $find("rgApplication").get_masterTableView().get_dataItems().length;
                            for (item = 0; item < gridCount; item++) {
                                if (($telerik.findElement($find("rgApplication").get_masterTableView().get_dataItems()[item].get_element(), "txtApplAmt").style.backgroundColor == "rgb(255, 106, 106)") || ($telerik.findElement($find("rgApplication").get_masterTableView().get_dataItems()[item].get_element(), "txtApplAmt").style.backgroundColor == "rgb(128, 255, 128)")) {
                                    $find("<%= rgApplication.ClientID %>").get_masterTableView().clearSelectedItems();
                                    IsChangesExists = true;
                                    break;
                                }
                            }
                        }
                    }
                }
                if (IsChangesExists == true) {
                    alert("Save or Cancel the existing changes.");
                    args.set_cancel(true);
                }
                else {
                    if (tabStrip.get_selectedTab().get_text() == "Apply Receipt") {
                        document.getElementById("<%= hfGroupID.ClientID %>").value = "";
                        document.getElementById("<%= rtbDocumentNum.ClientID %>").value = "";
                        document.getElementById("<%= rtbRecpDate.ClientID %>").value = "";
                        document.getElementById("<%= rtbdocumentType.ClientID %>").value = "";
                        document.getElementById("<%= rtbAmount.ClientID %>").value = "";
                        document.getElementById("<%= rtbOpenAmount.ClientID %>").value = "";
                        document.getElementById("<%= rtbAppliedAmount.clientID %>").value = "";
                        document.getElementById("<%= rtbMemo.ClientID %>").value = "";
                        document.getElementById("<%= hfSelBatchId.clientID %>").value = "";
                        document.getElementById("<%= rtbName.ClientID %>").value = "";
                    }
                }

            }
            function AppliedOnMouseOver(sender, args) {
                if (countMouseOut == 1) {
                    document.getElementById("<%= rtbAppliedAmount.ClientID %>").style.backgroundColor = "#80FF80";
                }
                else {
                    document.getElementById("<%= rtbAppliedAmount.ClientID %>").style.backgroundColor = "#FFFFFF";
                }
            }
            function AppliedOnMouseOut(sender, args) {
                if (countMouseOut == 1) {
                    document.getElementById("<%= rtbAppliedAmount.ClientID %>").style.backgroundColor = "#80FF80";
                }
                else {
                    document.getElementById("<%= rtbAppliedAmount.ClientID %>").style.backgroundColor = "#FFFFFF";
                }
            }
            function OnClientKeyPressing(sender, args) {
                if (sender.get_highlightedItem() != null) {
                    if (args.get_domEvent().keyCode == "9") {
                        sender.set_text(sender.get_highlightedItem().get_text());


                    }
                }

            }



            function rbETDel_OnClientClicking(sender, args) {
                if (confirm("Are you sure you want to delete this Batch?") == true) {

                }
                else {
                    args.set_cancel(true);

                }

            }

            // Added By Vignesh Babu.S.S on 12-30-2016 To fire "Get Record" button click event when clicking F8 Button -- Begin
            function invoiceReceipt_OnKeyDown(sender, event) {

                // To check the sender event is from Query Invoice Tab
                if (sender.id.toString() == "rgQueryInvApplied" && event.keyCode == 119)
                    rbGetRecordQueryInvApplied.click();
                // To check the sender event is from Query Receipt Tab
                else if (sender.id.toString() == "rgInvoiceReceiptQuery" && event.keyCode == 119)
                    rbGetRecordInvoiceReceiptQuery.click();
                // To check the sender event is from Imaging Tab
                else if (sender.id.toString() == "rgInvoiceReceiptImaging" && event.keyCode == 119)
                    rbGetRecordInvoiceReceiptImaging.click();
            }

            function rbGetRecordInvoiceReceiptImaging_OnClientClicking(sender, args) {
                if ($telerik.$($find("<%= rgInvoiceReceiptImaging.ClientID %>").get_element()).find(".rgFilterRow").length != "0" && $telerik.findElement($find("<%= rgInvoiceReceiptImaging.ClientID %>").get_element(), "cbShowAll").checked) {
                    var rgRceipts = $find("<%= rgInvoiceReceiptImaging.ClientId %>");
                    var filterRow = $telerik.$(rgRceipts.get_element()).find(".rgFilterRow");
                    var batch_date = $telerik.findElement(filterRow[0], "BATCH_DATE");
                    var grpNum = $telerik.findElement(filterRow[0], "GRP_NUM");
                    var name = $telerik.findElement(filterRow[0], "NAME");
                    var amount = $telerik.findElement(filterRow[0], "AMOUNT");
                    var rcbDocumentType = $telerik.findElement(filterRow[0], "rcbDocumentType");
                    var docNum = $telerik.findElement(filterRow[0], "DOCUMENT_NUMBER");
                    var memo = $telerik.findElement(filterRow[0], "MEMO");
                    var desc = $telerik.findElement(filterRow[0], "DESCRIPTION");
                    rcbDocumentType.value = rcbDocumentType.value == "All" ? "" : rcbDocumentType.value;
                    if (batch_date.value == "" && grpNum.value == "" && name.value == "" && amount.value == "" && rcbDocumentType.value == "" && docNum.value == "" && memo.value == "" && desc.value == "") {
                        alert("Please enter any one filter criteria.");
                        args.set_cancel(true);
                    }
                }
                else if ($telerik.$($find("<%= rgInvoiceReceiptImaging.ClientID %>").get_element()).find(".rgFilterRow").length == "0" && $telerik.findElement($find("<%= rgInvoiceReceiptImaging.ClientID %>").get_element(), "cbShowAll").checked) {
                    alert("Please enter any one filter criteria.");
                    args.set_cancel(true);
                }
            }
            // Added By Vignesh Babu.S.S on 12-30-2016 To fire "Get Record" button click event when clicking F8 Button -- End

            // Added By Madhumitha M on 18-Oct-2019 To Print The PMInvoiceRecList Report -- Start

            function rbPrintInvReceipts_OnClientClicking(sender, args) {
                if ($find("<%= rgInvoiceReceipts.ClientID %>").get_masterTableView().get_dataItems().length != 0) {
                    if ($find("<%= rgInvoiceReceipts.ClientID %>").get_batchEditingManager().get_currentlyEditedRow() != null) {
                        alert("Please save or cancel changes.");
                        return false;
                    }
                    if (($find("<%= rgInvoiceReceipts.ClientID%>").get_batchEditingManager().hasChanges($find("<%= rgInvoiceReceipts.ClientID%>").get_masterTableView()) == true) || ($find("<%=rgInvoiceReceipts.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0)) {
                        alert("Please save or cancel changes.");
                        return false;
                    }
                }
                $find("<%= ralpInvoiceReceipts.ClientID %>").show("<%= tblInvReceipts.ClientID %>");
                var Paramlist = "+P_PM_INV_REC_BCH_ID=" + document.getElementById("<%= hfRecpBatchId.ClientID %>").value;
                PageMethods.RunPMInvReceiptReport(Paramlist, RunPMInvReceiptReportSuccess, RunPMInvReceiptReportFailure);
            }

            function RunPMInvReceiptReportSuccess(retVal) {
                if (retVal.split("|")[0] == "SUCCESS") {
                    document.getElementById("<%= hfParam.ClientID %>").value = retVal.split("|")[1];
                    $find("<%= rbFile.ClientID %>").click();
                }
                else {
                    alert(retVal.split("|")[1]);
                }
                $find("<%= ralpInvoiceReceipts.ClientID %>").hide("<%= tblInvReceipts.ClientID %>");
            }

            function RunPMInvReceiptReportFailure(retVal) {
                $find("<%= ralpInvoiceReceipts.ClientID %>").hide("<%= tblInvReceipts.ClientID %>");
                alert(retVal.get_message());
            }

            function ramInvoiceReceipts_OnRequestStart(sender, args) {
                if (args.get_eventTarget().indexOf("rbFile") >= 0)
                    args.set_enableAjax(false);
            }

            // Added By Madhumitha M on 18-Oct-2019 To Print The PMInvoiceRecList Report -- End
        </script>
    </telerik:RadScriptBlock>
    <table id="tblInvReceipts" runat="server">
        <tr>
            <td>
                <UC:ucClientAttachments ID="ucClientAttachments" runat="server" />
                <telerik:RadTabStrip ID="rtsInvoiceReceiptBatch" runat="server" resolvedrendermode="Classic"
                    OnClientTabSelecting="OnClientTabSelecting" MultiPageID="rmpInvoiceReceiptBatch"
                    Width="100%" SelectedIndex="0">
                    <Tabs>
                        <telerik:RadTab Text="Receipt Batches" Value="Receipt Batches" Selected="True" PageViewID="rpvInvoiceReceiptBatch">
                        </telerik:RadTab>
                        <telerik:RadTab Text="Imaging" Value="Imaging" PageViewID="rpvImaging">
                        </telerik:RadTab>
                        <telerik:RadTab Text="Apply Receipt" Value="Apply Receipt" PageViewID="rpvApplication">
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
                <telerik:RadMultiPage ID="rmpInvoiceReceiptBatch" runat="server" SelectedIndex="0"
                    RenderSelectedPageOnly="true">
                    <telerik:RadPageView ID="rpvInvoiceReceiptBatch" runat="server">
                        <table>
                            <tr>
                                <td>
                                    <telerik:RadDataForm ID="rdfInvoiceReceiptBatch" runat="server" DataKeyNames="PM_INV_REC_BCH_ID"
                                        DataSourceID="edsInvoiceReceiptBatch">
                                        <ValidationSettings ValidationGroup="valInvoiceReceipts" />
                                        <ItemTemplate>
                                        </ItemTemplate>
                                        <EditItemTemplate>
                                            <table>
                                                <tr>
                                                    <td valign="top">
                                                        <asp:ImageButton ID="ibSearchInvoiceReceipts" runat="server" ImageUrl="~/Picture/FindImage.jpg"
                                                            Width="18px" Height="18px" OnClientClick="return ibSearchReceipts_OnClientClick(this);" />
                                                    </td>
                                                    <td valign="top">
                                                        <asp:ImageButton ID="ibAddInvoiceReceipts" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                            CommandName="InitInsert" ToolTip="Insert" />
                                                    </td>
                                                    <td valign="top">
                                                        <asp:Label ID="lblDate" runat="server" Text="Date">
                                                        </asp:Label>
                                                    </td>
                                                    <td valign="top">
                                                        <telerik:RadDatePicker ID="rdpDate" runat="server" DbSelectedDate='<%# Bind("BATCH_DATE") %>'>
                                                            <DateInput ID="diDate" runat="server" DateFormat="MM-dd-yyyy" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                            </DateInput>
                                                        </telerik:RadDatePicker>
                                                        <br />
                                                        <asp:RequiredFieldValidator ID="rfvDate" runat="server" ControlToValidate="rdpDate"
                                                            Display="Dynamic" ErrorMessage="Please enter Date" ForeColor="Red" ValidationGroup="valInvoiceReceiptBatch"></asp:RequiredFieldValidator>
                                                    </td>
                                                    <td valign="top">
                                                        <asp:Label ID="lblDescription" runat="server" Text="Description" Width="100%">
                                                        </asp:Label>
                                                    </td>
                                                    <td valign="top">
                                                        <telerik:RadTextBox ID="rtbDescription" runat="server" Style="text-transform: uppercase"
                                                            ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                                            Width="270px" Text='<%# Bind("DESCRIPTION") %>'>
                                                        </telerik:RadTextBox>
                                                        <asp:Label ID="lblDescStar" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                        <br />
                                                        <asp:RequiredFieldValidator ID="rfvDescription" runat="server" ControlToValidate="rtbDescription"
                                                            Display="Dynamic" ErrorMessage="Please enter Description" ForeColor="Red" ValidationGroup="valInvoiceReceiptBatch"></asp:RequiredFieldValidator>
                                                    </td>
                                                    <td valign="top">
                                                        <asp:ImageButton ID="ibSaveReceipt" runat="server" ImageUrl="~/Picture/Update.gif"
                                                            CommandName="Update" ToolTip="Update" ValidationGroup="valInvoiceReceiptBatch" />
                                                    </td>
                                                    <td valign="top">
                                                        <asp:ImageButton ID="ibDeleteReceipt" runat="server" ImageUrl="~/Picture/Cancel.gif"
                                                            CommandName="Cancel" ToolTip="Cancel" Width="18px" Height="18px" />
                                                    </td>
                                                    <td valign="top">
                                                        <telerik:RadButton ID="rbETDel" runat="server" Text="Delete" CommandName="Delete"
                                                            BorderStyle="Solid" OnClientClicking="rbETDel_OnClientClicking">
                                                        </telerik:RadButton>
                                                    </td>
                                                    <td valign="top">
                                                        <telerik:RadButton ID="rbPrintInvReceipts" runat="server" Text=" Print " AutoPostBack="false"
                                                           BorderStyle="Solid" OnClientClicking="rbPrintInvReceipts_OnClientClicking">
                                                         </telerik:RadButton>
                                                   </td>
                                                </tr>
                                            </table>
                                        </EditItemTemplate>
                                        <InsertItemTemplate>
                                            <table width="500px">
                                                <tr>
                                                    <td valign="top">
                                                        <asp:ImageButton ID="ibSearchInvoiceReceipts" runat="server" ImageUrl="~/Picture/FindImage.jpg"
                                                            Width="18px" Height="18px" OnClientClick="return ibSearchReceipts_OnClientClick(this);" />
                                                    </td>
                                                    <td valign="top">
                                                        <asp:Label ID="lblDate" runat="server" Text="Date">
                                                        </asp:Label>
                                                    </td>
                                                    <td valign="top">
                                                        <telerik:RadDatePicker ID="rdpDate" runat="server" DbSelectedDate='<%# Bind("BATCH_DATE") %>'>
                                                            <DateInput ID="diInsDate" runat="server" DateFormat="MM-dd-yyyy" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                            </DateInput>
                                                        </telerik:RadDatePicker>
                                                        <br />
                                                        <asp:RequiredFieldValidator ID="rfvDate" runat="server" ControlToValidate="rdpDate"
                                                            Display="Dynamic" ErrorMessage="Please enter Date" ForeColor="Red" ValidationGroup="valInvoiceReceiptBatch"></asp:RequiredFieldValidator>
                                                    </td>
                                                    <td valign="top">
                                                        <asp:Label ID="lblDescription" runat="server" Text="Description" Width="100%">
                                                        </asp:Label>
                                                    </td>
                                                    <td valign="top">
                                                        <telerik:RadTextBox ID="rtbDescription" runat="server" Width="270px" Style="text-transform: uppercase"
                                                            Text='<%# Bind("DESCRIPTION") %>' ClientEvents-OnKeyPress="RestrictEnterKey"
                                                            onkeydown="PreventBackSpaceTemp(this, event);">
                                                        </telerik:RadTextBox>
                                                        <br />
                                                        <asp:RequiredFieldValidator ID="rfvDescription" runat="server" ControlToValidate="rtbDescription"
                                                            Display="Dynamic" ErrorMessage="Please enter Description" ForeColor="Red" ValidationGroup="valInvoiceReceiptBatch"></asp:RequiredFieldValidator>
                                                        <td valign="top">
                                                            <asp:Label ID="lblDescStar" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                        </td>
                                                    </td>
                                                    <td valign="top">
                                                        <asp:ImageButton ID="ibSaveReceipt" runat="server" ImageUrl="~/Picture/Update.gif"
                                                            ValidationGroup="valInvoiceReceiptBatch" CommandName="PerformInsert" ToolTip="Save" />
                                                    </td>
                                                    <td valign="top">
                                                        <asp:ImageButton ID="ibDeleteReceipt" runat="server" ImageUrl="~/Picture/Cancel.gif"
                                                            CommandName="Cancel" ToolTip="Cancel" Width="18px" Height="18px" />
                                                    </td>
                                                </tr>
                                        </InsertItemTemplate>
                                    </telerik:RadDataForm>
                                    <asp:EntityDataSource ID="edsInvoiceReceiptBatch" runat="server" ConnectionString="name=PMInvoiceReceipts"
                                        DefaultContainerName="PMInvoiceReceipts" EnableDelete="True" EnableFlattening="False"
                                        EnableInsert="True" EnableUpdate="True" EntitySetName="PM_INV_REC_BATCHES" EntityTypeFilter="PM_INV_REC_BATCHES"
                                        Where="it.PM_INV_REC_BCH_ID=@PM_INV_REC_BCH_ID">
                                        <WhereParameters>
                                            <asp:ControlParameter ControlID="hfRecpBatchId" Name="PM_INV_REC_BCH_ID" PropertyName="Value"
                                                DbType="Int32" />
                                        </WhereParameters>
                                    </asp:EntityDataSource>
                                </td>
                            </tr>
                        </table>
                        <table width="100%" id="tblInvoiceReceipts" runat="server" style="table-layout: fixed;">
                            <tr>
                                <td>
                                    <telerik:RadGrid ID="rgInvoiceReceipts" runat="server" AllowAutomaticDeletes="True"
                                        AllowMultiColumnSorting="true" Width="100%" AllowAutomaticInserts="True" AllowAutomaticUpdates="True"
                                        AllowSorting="True" DataSourceID="edsInvoiceReceipts" GroupPanelPosition="Top"
                                        ResolvedRenderMode="Classic" AllowFilteringByColumn="false">
                                        <ClientSettings>
                                            <ClientEvents OnGridCreated="rgInvoiceReceipts_OnGridCreated" OnBatchEditOpened="rgInvoiceReceipts_OnBatchEditOpened"
                                                OnCommand="rgInvoiceReceipts_OnCommand" OnBatchEditClosed="rgInvoiceReceipts_OnBatchEditClosed"
                                                OnRowClick="rgInvoiceReceipts_OnRowClick" OnBatchEditOpening="rgInvoiceReceipts_OnBatchEditOpening" />
                                            <Scrolling AllowScroll="True" UseStaticHeaders="True" />
                                            <Selecting AllowRowSelect="true" />
                                        </ClientSettings>
                                        <MasterTableView AutoGenerateColumns="False" DataKeyNames="PM_INV_REC_ID" DataSourceID="edsInvoiceReceipts"
                                            AllowMultiColumnSorting="true" ClientDataKeyNames="PM_INV_REC_ID" EditMode="InPlace"
                                            CommandItemDisplay="Top">
                                            <BatchEditingSettings EditType="Row" OpenEditingEvent="Click" />
                                            <CommandItemSettings AddNewRecordText="Add Receipts" />
                                            <NoRecordsTemplate>
                                                <center>
                                                    No Receipt records to display.</center>
                                            </NoRecordsTemplate>
                                            <CommandItemTemplate>
                                                <table id="tblCommandReceipts" runat="server" width="100%">
                                                    <tr>
                                                        <td style="white-space: nowrap;">
                                                            <asp:ImageButton ID="ibAddNewRecord" runat="server" ImageUrl="~\Picture\AddRecord.gif"
                                                                OnClientClick="return ReceiptInsert_Click(this);" />
                                                        </td>
                                                        <td style="white-space: nowrap;">
                                                            <asp:LinkButton ID="lbAddNewRecordLink" runat="server" Text="Add Receipts" OnClientClick="return ReceiptInsert_Click(this);"></asp:LinkButton>
                                                        </td>
                                                        <td style="padding-left: 10px; white-space: nowrap;">
                                                            <asp:ImageButton ID="ibSaveChanges" runat="server" ImageUrl="~\Picture\Save.gif"
                                                                OnClientClick="return ReceiptSaveChanges_OnClientClick(this)" />
                                                        </td>
                                                        <td style="white-space: nowrap;">
                                                            <asp:LinkButton ID="lbSaveChanges" runat="server" Text="Save changes" OnClientClick="return ReceiptSaveChanges_OnClientClick(this)"></asp:LinkButton>
                                                        </td>
                                                        <td style="padding-left: 10px; white-space: nowrap;">
                                                            <asp:ImageButton ID="ibCancelChanges" runat="server" ImageUrl="~\Picture\Cancel.gif"
                                                                OnClientClick="return ReceiptCancelChanges_OnClientClick(this)" />
                                                        </td>
                                                        <td style="white-space: nowrap;">
                                                            <asp:LinkButton ID="lbCancelChanges" runat="server" Text="Cancel changes" OnClientClick="return ReceiptCancelChanges_OnClientClick(this)"></asp:LinkButton>
                                                        </td>
                                                        <td align="right" style="width: 94%; white-space: nowrap;">
                                                            <asp:LinkButton ID="lnkCBRcptsClrFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                                OnClientClick="return ReceiptshowHideClearFilter_OnClientClick(this)">
                                                            </asp:LinkButton>
                                                        </td>
                                                        <td align="right" style="width: 40%; white-space: nowrap;">
                                                            <asp:LinkButton ID="lnkCBRcptsShowFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"
                                                                OnClientClick="return ReceiptshowHideClearFilter_OnClientClick(this)">
                                                            </asp:LinkButton>
                                                        </td>
                                                        <td align="right" width="5%" style="white-space: nowrap;">
                                                            <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                                        </td>
                                                    </tr>
                                                </table>
                                            </CommandItemTemplate>
                                            <Columns>
                                                <telerik:GridTemplateColumn DataField="GRP_ID" FilterControlAltText="Filter GRP_ID column"
                                                    DataType="System.String" HeaderText="Group #" SortExpression="GRP_ID" UniqueName="GRP_ID"
                                                    AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" FilterControlWidth="70%">
                                                    <EditItemTemplate>
                                                        <table cellpadding="0" cellspacing="0" style="border-style: none;">
                                                            <tr align="center">
                                                                <td style="border-style: none; padding-left: 0px">
                                                                    <UC:ucGroupForGrid ID="ucGroupForGrid" runat="server" />
                                                                    <asp:TextBox ID="txtGrpIDHidden" runat="server" Height="0px" Width="0px" Style="display: none;"></asp:TextBox>
                                                                    <asp:CustomValidator ID="cvGroup" runat="server" ControlToValidate="txtGrpIDHidden"
                                                                        Display="Dynamic" ValidateEmptyText="true" ErrorMessage="Please select Group"
                                                                        Font-Size="11px" ForeColor="Red" ClientValidationFunction="cvGroup_ClientValidationFunction"></asp:CustomValidator>
                                                                </td>
                                                            </tr>
                                                        </table>
                                                    </EditItemTemplate>
                                                    <ItemTemplate>
                                                        <asp:Label ID="lblGrpNum" runat="server" SkinID="NoBold" Text='<%# Eval("GROUPS.GRP_NUM")%>'></asp:Label>
                                                    </ItemTemplate>
                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="false"
                                                        Width="150px" />
                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="150px" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridTemplateColumn DataField="GROUPS.NAME" FilterControlAltText="Filter GROUPS.NAME column"
                                                    HeaderText="Group Name" SortExpression="GROUPS.NAME" UniqueName="GROUPS.NAME"
                                                    FilterControlWidth="70%" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                    <EditItemTemplate>
                                                        <asp:Label ID="lblGrpName" runat="server" SkinID="NoBold" Text='<%# Eval("GROUPS.NAME") %>'></asp:Label>
                                                    </EditItemTemplate>
                                                    <ItemTemplate>
                                                        <asp:Label ID="lblGroupName" runat="server" SkinID="NoBold" Text='<%# Eval("GROUPS.NAME") %>'></asp:Label>
                                                    </ItemTemplate>
                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="False"
                                                        Width="20%" />
                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="20%" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridTemplateColumn DataField="AMOUNT" DataType="System.Decimal" FilterControlAltText="Filter AMOUNT column"
                                                    HeaderText="Amount" SortExpression="AMOUNT" UniqueName="AMOUNT" FilterControlWidth="70%"
                                                    AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo">
                                                    <EditItemTemplate>
                                                        <telerik:RadNumericTextBox ID="rntbAmount" NumberFormat-DecimalDigits="2" runat="server"
                                                            EnabledStyle-HorizontalAlign="Right" Width="80%" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                            onkeydown="PreventBackSpaceTemp(this, event);" Text='<%# Bind("AMOUNT") %>' MinValue="0">
                                                        </telerik:RadNumericTextBox>
                                                        <asp:Label ID="lblRfAmount" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                        <br>
                                                        <asp:RequiredFieldValidator ID="rfvAmount" runat="server" ControlToValidate="rntbAmount"
                                                            ValidationGroup="vgInvoiceReceipts" Display="Dynamic" ErrorMessage="Please enter Amount"
                                                            Font-Size="11px" ForeColor="Red"></asp:RequiredFieldValidator>
                                                    </EditItemTemplate>
                                                    <ItemTemplate>
                                                        <asp:Label ID="lblAmount" runat="server" SkinID="NoBold" Text='<%# String.Format("{0:n2}",Eval("AMOUNT")) %>'></asp:Label>
                                                    </ItemTemplate>
                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                        Width="13%" />
                                                    <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="13%" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridTemplateColumn DataField="DOCUMENT_TYPE" FilterControlAltText="Filter DOCUMENT_TYPE column"
                                                    HeaderText="Document Type" SortExpression="DOCUMENT_TYPE" UniqueName="DOCUMENT_TYPE"
                                                    AutoPostBackOnFilter="true" FilterControlWidth="70%" CurrentFilterFunction="StartsWith">
                                                    <FilterTemplate>
                                                        <telerik:RadComboBox ID="rcbDocumentType" runat="server" Width="85%" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("DOCUMENT_TYPE").CurrentFilterValue %>'
                                                            OnClientSelectedIndexChanged="rcbDocumentType_OnClientSelectedIndexChanged" MarkFirstMatch="true"
                                                            Filter="StartsWith" ChangeTextOnKeyBoardNavigation="true" OnClientKeyPressing="OnClientKeyPressing">
                                                            <Items>
                                                                <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                                <telerik:RadComboBoxItem runat="server" Text="CHECK" Value="CHECK" />
                                                                <telerik:RadComboBoxItem runat="server" Text="EFT" Value="EFT" />
                                                            </Items>
                                                        </telerik:RadComboBox>
                                                        <telerik:RadScriptBlock ID="rsbDocumentType" runat="server">
                                                            <script type="text/javascript">
                                                                function rcbDocumentType_OnClientSelectedIndexChanged(sender, args) {
                                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                    if (args.get_item().get_value() == "All")
                                                                        tableView.filter("DOCUMENT_TYPE", args.get_item().get_value(), "NoFilter");
                                                                    else
                                                                        tableView.filter("DOCUMENT_TYPE", args.get_item().get_value(), "EqualTo");

                                                                }
                                                            </script>
                                                        </telerik:RadScriptBlock>
                                                    </FilterTemplate>
                                                    <EditItemTemplate>
                                                        <telerik:RadComboBox ID="rcbDocumentType" runat="server" Width="85%" SelectedValue='<%# Bind("DOCUMENT_TYPE") %>'
                                                            MarkFirstMatch="true" Filter="StartsWith" ChangeTextOnKeyBoardNavigation="true"
                                                            EnableLoadOnDemand="True" OnClientKeyPressing="OnClientKeyPressing">
                                                            <Items>
                                                                <telerik:RadComboBoxItem runat="server" Text="CHECK" Value="CHECK" />
                                                                <telerik:RadComboBoxItem runat="server" Text="EFT" Value="EFT" />
                                                            </Items>
                                                        </telerik:RadComboBox>
                                                        <asp:Label ID="lblRfDocumentType" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                    </EditItemTemplate>
                                                    <ItemTemplate>
                                                        <asp:Label ID="DOCUMENT_TYPE" runat="server" SkinID="NoBold" Text='<%# Eval("DOCUMENT_TYPE") %>'></asp:Label>
                                                    </ItemTemplate>
                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                        Width="9%" />
                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="9%" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridTemplateColumn DataField="DOCUMENT_NUMBER" FilterControlAltText="Filter DOCUMENT_NUMBER column"
                                                    HeaderText="Document #" SortExpression="DOCUMENT_NUMBER" UniqueName="DOCUMENT_NUMBER"
                                                    FilterControlWidth="70%" CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true">
                                                    <EditItemTemplate>
                                                        <div id="divDocumentNumber" runat="server" style="table-layout: fixed;">
                                                            <telerik:RadTextBox ID="rtbDocumentNumber" runat="server" Width="130px" Text='<%# Bind("DOCUMENT_NUMBER") %>'
                                                                ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                                            </telerik:RadTextBox>
                                                            <asp:Label ID="lblRfDocumentNumber" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                            <br>
                                                            <asp:RequiredFieldValidator ID="rfvDocumentNumber" runat="server" ControlToValidate="rtbDocumentNumber"
                                                                Display="Dynamic" ErrorMessage="Please enter Document#" ForeColor="Red"></asp:RequiredFieldValidator>
                                                        </div>
                                                    </EditItemTemplate>
                                                    <ItemTemplate>
                                                        <asp:Label ID="DOCUMENT_NUMBER" runat="server" SkinID="NoBold" Text='<%# Eval("DOCUMENT_NUMBER") %>'></asp:Label>
                                                    </ItemTemplate>
                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="false"
                                                        Width="180px" />
                                                    <ItemStyle VerticalAlign="Top" Width="180px" Wrap="false" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridTemplateColumn DataField="MEMO" FilterControlAltText="Filter MEMO column"
                                                    HeaderText="Memo" SortExpression="MEMO" UniqueName="MEMO" FilterControlWidth="70%"
                                                    CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                    <EditItemTemplate>
                                                        <telerik:RadTextBox ID="rtbMEMO" runat="server" Width="95%" Text='<%# Bind("MEMO") %>'
                                                             MaxLength="80"  ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                                        </telerik:RadTextBox>
                                                    </EditItemTemplate>
                                                    <ItemTemplate>
                                                        <asp:Label ID="lblMEMO" runat="server" SkinID="NoBold" Text='<%# Eval("MEMO") %>'></asp:Label>
                                                    </ItemTemplate>
                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                        Width="23%" />
                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="23%" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridTemplateColumn DataField="Hidden" HeaderText="Hidden" SortExpression="Hidden"
                                                    UniqueName="Hidden">
                                                    <ItemTemplate>
                                                        <asp:Label ID="lblItHidden" runat="server" SkinID="NoBold"></asp:Label>
                                                    </ItemTemplate>
                                                    <ItemStyle Width="0%" />
                                                    <HeaderStyle Width="0%" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" UniqueName="DelCmdClmn"
                                                    ConfirmTextFormatString="Are you sure you want to delete this Group - {0}?" ConfirmTextFields="GROUPS.GRP_NUM">
                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="5%" Wrap="True" />
                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="5%" Wrap="True" />
                                                </telerik:GridButtonColumn>
                                            </Columns>
                                        </MasterTableView>
                                    </telerik:RadGrid>
                                    <asp:EntityDataSource ID="edsInvoiceReceipts" runat="server" ConnectionString="name=PMInvoiceReceipts"
                                        DefaultContainerName="PMInvoiceReceipts" EnableDelete="True" EnableFlattening="False"
                                        Include="GROUPS" OrderBy="it.DOCUMENT_TYPE" EnableInsert="True" EnableUpdate="True"
                                        EntitySetName="PM_INVOICE_RECEIPTS" EntityTypeFilter="PM_INVOICE_RECEIPTS" Where="it.PM_INV_REC_BCH_ID=@PM_INV_REC_BCH_ID">
                                        <WhereParameters>
                                            <asp:ControlParameter ControlID="hfRecpBatchId" Name="PM_INV_REC_BCH_ID" PropertyName="Value"
                                                DbType="Int32" />
                                        </WhereParameters>
                                        <InsertParameters>
                                            <asp:ControlParameter ControlID="hfRecpBatchId" Name="PM_INV_REC_BCH_ID" PropertyName="Value"
                                                DbType="Int32" />
                                        </InsertParameters>
                                        <UpdateParameters>
                                            <asp:ControlParameter ControlID="hfRecpBatchId" Name="PM_INV_REC_BCH_ID" PropertyName="Value"
                                                DbType="Int32" />
                                        </UpdateParameters>
                                    </asp:EntityDataSource>
                                </td>
                            </tr>
                        </table>
                        <table>
                            <tr>
                                <td>
                                    <asp:Label ID="lblDefault" runat="server" Text="Default">
                                    </asp:Label>
                                    <telerik:RadComboBox ID="rcbDefault" runat="server" MarkFirstMatch="true" Filter="StartsWith"
                                        ChangeTextOnKeyBoardNavigation="true" OnClientKeyPressing="OnClientKeyPressing">
                                        <Items>
                                            <telerik:RadComboBoxItem runat="server" Text="CHECK" Value="CHECK" />
                                            <telerik:RadComboBoxItem runat="server" Text="EFT" Value="EFT" />
                                        </Items>
                                    </telerik:RadComboBox>
                                </td>
                            </tr>
                        </table>
                    </telerik:RadPageView>
                    <telerik:RadPageView ID="rpvImaging" runat="server" Width="100%">
                        <table width="100%">
                            <tr>
                                <td width="20%">                                    
                                    <telerik:RadButton ID="rbGetRecordInvoiceReceiptImaging" runat="server" ToolTip="Get Record (F8)" OnClientClicking="rbGetRecordInvoiceReceiptImaging_OnClientClicking"
                                        Text="Get Record (F8)" />
                                </td>
                            </tr>
                        </table>
                        <table id="tblImaging" runat="server" width="100%" style="table-layout: fixed;">                        
                            <tr>
                                <td>
                                    <telerik:RadGrid ID="rgInvoiceReceiptImaging" runat="server" CellSpacing="-1" GridLines="None"
                                        DataSourceID="sdsInvoiceImagingReceipt" AllowMultiColumnSorting="true" GroupPanelPosition="Top"
                                        ResolvedRenderMode="Classic" AllowSorting="true" AllowAutomaticDeletes="true" OnKeyDown="invoiceReceipt_OnKeyDown(this,event);"
                                        AllowAutomaticInserts="true" AllowAutomaticUpdates="true">
                                        <GroupingSettings CaseSensitive="false" />
                                        <ClientSettings Selecting-AllowRowSelect="true">
                                            <Scrolling AllowScroll="true" UseStaticHeaders="true" FrozenColumnsCount="3" />
                                            <ClientEvents OnGridCreated="rgInvoiceReceiptImaging_OnGridCreated" />
                                        </ClientSettings>
                                        <MasterTableView AutoGenerateColumns="False" DataKeyNames="pm_inv_rec_id,document_number,batch_date,name"
                                            CommandItemDisplay="Top" AllowMultiColumnSorting="true" DataSourceID="sdsInvoiceImagingReceipt"
                                            ClientDataKeyNames="document_number,batch_date,name">
                                            <CommandItemSettings ShowAddNewRecordButton="false" />
                                            <NoRecordsTemplate>
                                                <center>
                                                    No Receipt records to display.</center>
                                            </NoRecordsTemplate>
                                            <CommandItemTemplate>
                                                <table width="100%">
                                                    <tr>
                                                        <td style="white-space: nowrap;">
                                                            <asp:Label ID="lblInvoiceImaging" runat="server" Text="" />
                                                        </td>
                                                        <td align="right" width="10px" valign="top" style="white-space: nowrap; height: 12px">
                                                            <asp:CheckBox ID="cbShowAll" runat="server" AutoPostBack="true" OnCheckedChanged="cbShowAll_CheckedChanged" />
                                                        </td>
                                                        <td align="right" width="45px" style="white-space: nowrap;">
                                                            <asp:Label ID="lblShowAll" runat="server" Text="Show All" SkinID="NoBold"></asp:Label>
                                                        </td>
                                                        <td align="right" style="white-space: nowrap; width: 70px;">
                                                            <asp:LinkButton ID="lnkClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                                            </asp:LinkButton>
                                                        </td>
                                                        <td align="right" style="white-space: nowrap; width: 63px;">
                                                            <asp:LinkButton ID="lnkShowHideFilter" runat="server" Text="Show Filter" CommandName="ShowFilter">
                                                            </asp:LinkButton>
                                                        </td>
                                                        <td align="right" width="20px" style="white-space: nowrap;">
                                                            <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                                        </td>
                                                    </tr>
                                                </table>
                                            </CommandItemTemplate>
                                            <Columns>
                                                <telerik:GridTemplateColumn HeaderText="" ItemStyle-VerticalAlign="Top" Display="true"
                                                    AllowFiltering="false" AllowSorting="false">
                                                    <ItemTemplate>
                                                        <asp:ImageButton ID="imgbtnAttach" runat="server" ToolTip="Attachment" ImageUrl="~/Picture/paper_clip.png"
                                                            Width="19px" Height="19px" />
                                                        <asp:HiddenField ID="hfPmInvRecId" runat="server" Value='<%# Eval("PM_INV_REC_ID") %>' />
                                                    </ItemTemplate>
                                                    <HeaderStyle Width="30px"></HeaderStyle>
                                                    <ItemStyle HorizontalAlign="Center" Width="30px" VerticalAlign="Top" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridTemplateColumn DataField="BATCH_DATE" FilterControlAltText="Filter BATCH_DATE column"
                                                    HeaderText="Batch Date" SortExpression="BATCH_DATE" UniqueName="BATCH_DATE" AutoPostBackOnFilter="false"
                                                    FilterControlWidth="70%" CurrentFilterFunction="EqualTo" DataType="System.DateTime"
                                                    AllowFiltering="true" AllowSorting="true">
                                                    <ItemTemplate>
                                                        <asp:Label ID="lblBchDate" runat="server" SkinID="NoBold" Text='<%# Bind("BATCH_DATE","{0:MM-dd-yyyy}") %>'>  ></asp:Label>
                                                    </ItemTemplate>
                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                        Width="120px" />
                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="120px" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridTemplateColumn DataField="GRP_NUM" DataType="System.String" HeaderText="Group #"
                                                    SortExpression="GRP_NUM" UniqueName="GRP_NUM" AllowSorting="true" FilterControlWidth="80%"
                                                    FilterControlAltText="Filter GRP_NUM column" AutoPostBackOnFilter="false">
                                                    <ItemTemplate>
                                                        <asp:Label ID="lblGrpNum" runat="server" SkinID="NoBold" Text='<%# Eval("GRP_NUM")%>'></asp:Label>
                                                    </ItemTemplate>
                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="False"
                                                        Width="120px" />
                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="120px" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridTemplateColumn DataField="NAME" FilterControlAltText="Filter NAME column"
                                                    HeaderText="Group Name" SortExpression="NAME" UniqueName="NAME" FilterControlWidth="60%"
                                                    CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="false" AllowSorting="true">
                                                    <ItemTemplate>
                                                        <asp:Label ID="lblGroupName" runat="server" SkinID="NoBold" Text='<%# Eval("NAME") %>'></asp:Label>
                                                    </ItemTemplate>
                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                        Width="300px" />
                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="300px" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridTemplateColumn DataField="AMOUNT" DataType="System.Decimal" FilterControlAltText="Filter AMOUNT column"
                                                    HeaderText="Amount" SortExpression="AMOUNT" UniqueName="AMOUNT" FilterControlWidth="70%"
                                                    AutoPostBackOnFilter="false" CurrentFilterFunction="EqualTo" AllowSorting="true">
                                                    <ItemTemplate>
                                                        <asp:Label ID="lblAmount" runat="server" SkinID="NoBold" Text='<%# String.Format("{0:n2}",Eval("AMOUNT")) %>'></asp:Label>
                                                    </ItemTemplate>
                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                        Width="130px" />
                                                    <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="130px" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridTemplateColumn DataField="DOCUMENT_TYPE" FilterControlAltText="Filter DOCUMENT_TYPE column"
                                                    HeaderText="Document Type" SortExpression="DOCUMENT_TYPE" UniqueName="DOCUMENT_TYPE"
                                                    AutoPostBackOnFilter="false" FilterControlWidth="70%" CurrentFilterFunction="StartsWith"
                                                    AllowSorting="true">
                                                    <FilterTemplate>
                                                        <telerik:RadComboBox ID="rcbDocumentType" runat="server" Width="85%" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("DOCUMENT_TYPE").CurrentFilterValue %>'
                                                            TabIndex="3" 
                                                            MarkFirstMatch="true" Filter="StartsWith" ChangeTextOnKeyBoardNavigation="true"
                                                            OnClientKeyPressing="OnClientKeyPressing">
                                                            <Items>
                                                                <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                                <telerik:RadComboBoxItem runat="server" Text="CHECK" Value="CHECK" />
                                                                <telerik:RadComboBoxItem runat="server" Text="EFT" Value="EFT" />
                                                            </Items>
                                                        </telerik:RadComboBox>                                                      
                                                    </FilterTemplate>
                                                    <ItemTemplate>
                                                        <asp:Label ID="DOCUMENT_TYPE" runat="server" SkinID="NoBold" Text='<%# Eval("DOCUMENT_TYPE") %>'></asp:Label>
                                                    </ItemTemplate>
                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                        Width="130px" />
                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="130px" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridTemplateColumn DataField="DOCUMENT_NUMBER" FilterControlAltText="Filter DOCUMENT_NUMBER column"
                                                    HeaderText="Document #" SortExpression="DOCUMENT_NUMBER" UniqueName="DOCUMENT_NUMBER"
                                                    FilterControlWidth="70%" CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="false"
                                                    AllowSorting="true">
                                                    <ItemTemplate>
                                                        <asp:Label ID="DOCUMENT_NUMBER" runat="server" SkinID="NoBold" Text='<%# Eval("DOCUMENT_NUMBER") %>'></asp:Label>
                                                    </ItemTemplate>
                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="True"
                                                        Width="120px" />
                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="120px" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridTemplateColumn DataField="MEMO" FilterControlAltText="Filter MEMO column"
                                                    HeaderText="Memo" SortExpression="MEMO" UniqueName="MEMO" FilterControlWidth="70%"
                                                    CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="false" AllowSorting="true">
                                                    <ItemTemplate>
                                                        <asp:Label ID="lblMEMO" runat="server" SkinID="NoBold" Text='<%# Eval("MEMO") %>'></asp:Label>
                                                    </ItemTemplate>
                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                        Width="250px" />
                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="250px" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridTemplateColumn DataField="DESCRIPTION" FilterControlAltText="Filter DESCRIPTION column"
                                                    HeaderText="Batch Description" SortExpression="DESCRIPTION" AutoPostBackOnFilter="false"
                                                    UniqueName="DESCRIPTION" FilterControlWidth="60%" CurrentFilterFunction="StartsWith"
                                                    AllowSorting="true">
                                                    <ItemTemplate>
                                                        <asp:Label ID="lblImaBchDescrip" runat="server" SkinID="NoBold" Text='<%# Eval("DESCRIPTION") %>'>  ></asp:Label>
                                                    </ItemTemplate>
                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                        Width="250px" />
                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="250px" />
                                                </telerik:GridTemplateColumn>
                                            </Columns>
                                        </MasterTableView>
                                    </telerik:RadGrid>
                                    <asp:SqlDataSource ID="sdsInvoiceImagingReceipt" runat="server" ProviderName="System.Data.OracleClient">
                                       <%-- SelectCommand="SELECT
pirb.batch_date
, g.grp_num
, g.name
, pir.amount
, pir.document_type
, pir.document_number
, pir.memo
, pirb.description
, pir.pm_inv_rec_id
FROM
            pm_invoice_receipts           pir
            JOIN pm_inv_rec_batches  pirb           ON	( pirb.pm_inv_rec_bch_id = pir.pm_inv_rec_bch_id )
            JOIN  groups                      g                ON ( g.grp_id = pir.grp_id)
WHERE
        (
        ( :P_SHOW_ALL = 'Y') 
        OR
        (:P_SHOW_ALL = 'N' AND NOT EXISTS (SELECT 1 FROM attachments att WHERE att.pm_inv_rec_id = pir.pm_inv_rec_id) ) )">
                                        <SelectParameters>
                                            <asp:Parameter Name="P_SHOW_ALL" DefaultValue="N" />
                                        </SelectParameters>--%>
                                    </asp:SqlDataSource>
                                    <asp:SqlDataSource ID="sdsDummyImagingReceipt" runat="server" ProviderName="System.Data.OracleClient">
                                       <%-- SelectCommand="SELECT
                                    pirb.batch_date
, g.grp_num
, g.name
, pir.amount
, pir.document_type
, pir.document_number
, pir.memo
, pirb.description
, pir.pm_inv_rec_id
FROM
            pm_invoice_receipts           pir
            JOIN pm_inv_rec_batches  pirb           ON	( pirb.pm_inv_rec_bch_id = pir.pm_inv_rec_bch_id )
            JOIN  groups                      g                ON ( g.grp_id = pir.grp_id)
WHERE
    pir.pm_inv_rec_id=0 ">--%></asp:SqlDataSource>
                                    <%-- <asp:EntityDataSource ID="edsInvoiceImagingReceipt" runat="server" ConnectionString="name=PMInvoiceReceipts"
                                    DefaultContainerName="PMInvoiceReceipts" EnableDelete="True" EnableFlattening="False"
                                    Include="GROUPS,PM_INV_REC_BATCHES,ATTACHMENTS" EnableInsert="True" EnableUpdate="True"
                                    EntitySetName="PM_INVOICE_RECEIPTS" OrderBy="it.PM_INV_REC_BATCHES.BATCH_DATE desc">
                                </asp:EntityDataSource>--%>
                                </td>
                            </tr>
                        </table>
                    </telerik:RadPageView>
                    <telerik:RadPageView ID="rpvApplication" runat="server" Width="100%">
                        <table id="tblInvoicePosting" runat="server" width="100%">
                            <tr>
                                <td>
                                    <table>
                                        <tr>
                                            <td style="white-space: nowrap;">
                                                <asp:Label ID="lblGrpNum" Text="Group #" runat="server"></asp:Label>
                                            </td>
                                            <td width="5px">
                                            </td>
                                            <td>
                                                <UC:ucGroupForGrid ID="ucGroupForGrid" runat="server" TabIndex="20" />
                                            </td>
                                            <td width="10px">
                                            </td>
                                            <td style="white-space: nowrap;">
                                                <asp:Label ID="lblGroupName" Text="Group Name" runat="server" />
                                            </td>
                                            <td width="5px">
                                            </td>
                                            <td>
                                                <telerik:RadTextBox ID="rtbName" runat="server" ReadOnly="true" Width="300px" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                    onkeydown="PreventBackSpaceTemp(this, event);" TabIndex="102">
                                                </telerik:RadTextBox>
                                            </td>
                                        </tr>
                                    </table>
                                    <table>
                                        <tr>
                                            <td rowspan="2" valign="top">
                                                <asp:ImageButton ID="ibSearchInvoice" runat="server" ImageUrl="~/Picture/FindImage.jpg"
                                                    ToolTip="Search Receipts" Width="20px" Height="20px" OnClientClick="return ibSearchInvoice_OnClientClick(this)" />
                                            </td>
                                            <td style="white-space: nowrap;">
                                                <asp:Label ID="lblDocumentNum" runat="server" Text="Document #">
                                                </asp:Label>
                                            </td>
                                            <td>
                                                <telerik:RadTextBox ID="rtbDocumentNum" runat="server" ReadOnly="true" MaxLength="20"
                                                    Width="90%" TabIndex="32" ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                                </telerik:RadTextBox>
                                            </td>
                                            <td>
                                                <asp:Label ID="lblRecpDate" runat="server" Text="Date">
                                                </asp:Label>
                                            </td>
                                            <td>
                                                <telerik:RadTextBox ID="rtbRecpDate" runat="server" ReadOnly="true" Width="75px"
                                                    TabIndex="42" ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                                </telerik:RadTextBox>
                                            </td>
                                            <td width="5px">
                                            </td>
                                            <td style="white-space: nowrap;">
                                                <asp:Label ID="lbldocuType" runat="server" Text="Document Type">
                                                </asp:Label>
                                            </td>
                                            <td>
                                                <telerik:RadTextBox ID="rtbdocumentType" runat="server" ReadOnly="true" MaxLength="20"
                                                    TabIndex="52" Width="90%" ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                                </telerik:RadTextBox>
                                            </td>
                                            <td style="white-space: nowrap;">
                                                <asp:Label ID="lblAmount" runat="server" Text="Received ">
                                                </asp:Label>
                                            </td>
                                            <td>
                                                <telerik:RadTextBox ID="rtbAmount" runat="server" ReadOnly="true" Width="90%" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                    onkeydown="PreventBackSpaceTemp(this, event);" EnabledStyle-HorizontalAlign="Right"
                                                    TabIndex="62">
                                                </telerik:RadTextBox>
                                            </td>
                                            <td style="white-space: nowrap;">
                                                <asp:Label ID="lblOpenAmount" runat="server" Text="Open ">
                                                </asp:Label>
                                            </td>
                                            <td>
                                                <telerik:RadTextBox ID="rtbOpenAmount" runat="server" ReadOnly="true" Width="90%"
                                                    ClientEvents-OnLoad="OnLoad" ClientEvents-OnMouseOver="OnMouseOver" ClientEvents-OnMouseOut="OnMouseOut"
                                                    TabIndex="82" ClientEvents-OnKeyPress="RestrictEnterKey" ClientEvents-OnValueChanged="OnTextChanged"
                                                    onkeydown="PreventBackSpaceTemp(this, event);" EnabledStyle-HorizontalAlign="Right">
                                                </telerik:RadTextBox>
                                            </td>
                                            <td style="white-space: nowrap;">
                                                <asp:Label ID="lblAppliedAmount" runat="server" Text="Applied ">
                                                </asp:Label>
                                            </td>
                                            <td>
                                                <telerik:RadTextBox ID="rtbAppliedAmount" runat="server" ReadOnly="true" Width="90%"
                                                    ClientEvents-OnMouseOver="AppliedOnMouseOver" ClientEvents-OnMouseOut="AppliedOnMouseOut"
                                                    TabIndex="72" ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                                    EnabledStyle-HorizontalAlign="Right">
                                                </telerik:RadTextBox>
                                            </td>
                                             </tr>
                                         <tr>
                                            <td style="white-space: nowrap;">
                                                <asp:Label ID="lblMemo" runat="server" Text="Memo">
                                                </asp:Label>
                                            </td>
                                            <td colspan="4" valign="top">
                                                 <telerik:RadTextBox ID="rtbMemo" runat="server" ReadOnly="true" MaxLength="80" 
                                                    TabIndex="92" Width="187%" ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                                </telerik:RadTextBox>
                                            </td>
                                          </tr>
                                    </table>                                   
                                    <table id="tblApplyInvoice" runat="server">
                                        <tr>
                                            <td id="tdApplyInvoice" runat="server">
                                                <telerik:RadGrid ID="rgApplication" runat="server" CellSpacing="-1" GridLines="None"
                                                    Visible="false" DataSourceID="sdsAppliedReceipt" GroupPanelPosition="Top" ResolvedRenderMode="Classic"
                                                    AllowFilteringByColumn="false" AllowSorting="false" AllowAutomaticDeletes="true"
                                                    AllowAutomaticInserts="true" AllowAutomaticUpdates="true">
                                                    <ClientSettings>
                                                        <ClientEvents OnGridCreated="rgApplication_OnGridCreated" OnCommand="rgApplication_OnCommand"
                                                            OnBatchEditOpened="rgApplication_OnBatchEditOpened" OnBatchEditClosed="rgApplication_OnBatchEditClosed"
                                                            OnRowSelected="rgApplication_OnRowSelected" />
                                                        <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                                        <Selecting AllowRowSelect="true" />
                                                    </ClientSettings>
                                                    <MasterTableView AutoGenerateColumns="False" DataKeyNames="inv_num, APPLIED_AMOUNT, EXP_BCH_ID"
                                                        CommandItemDisplay="Top" DataSourceID="sdsAppliedReceipt" EditMode="Batch">
                                                        <BatchEditingSettings EditType="Row" OpenEditingEvent="None" />
                                                        <CommandItemSettings ShowAddNewRecordButton="false" ShowSaveChangesButton="true"
                                                            ShowCancelChangesButton="true" />
                                                        <NoRecordsTemplate>
                                                            <center>
                                                                No Invoice records to display.</center>
                                                        </NoRecordsTemplate>
                                                        <Columns>
                                                            <telerik:GridTemplateColumn DataField="INV_NUM" FilterControlAltText="Filter INV_NUM column"
                                                                HeaderText="Invoice #" SortExpression="INV_NUM" UniqueName="INV_NUM" FilterControlWidth="70%"
                                                                CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true" AllowSorting="false">
                                                                <ItemTemplate>
                                                                    <asp:Label ID="lblInvoiceNum" runat="server" SkinID="NoBold" Text='<%# Eval("INV_NUM") %>'></asp:Label>
                                                                </ItemTemplate>
                                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="False"
                                                                    Width="50px" />
                                                                <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="50px" />
                                                            </telerik:GridTemplateColumn>
                                                            <telerik:GridTemplateColumn DataField="INVOICE_DATE" FilterControlAltText="Filter INVOICE_DATE column"
                                                                HeaderText="Date" SortExpression="INVOICE_DATE" UniqueName="INVOICE_DATE" AutoPostBackOnFilter="true"
                                                                FilterControlWidth="70%" CurrentFilterFunction="StartsWith" AllowFiltering="true"
                                                                AllowSorting="false">
                                                                <ItemTemplate>
                                                                    <asp:Label ID="lblInvoiceDate" runat="server" SkinID="NoBold" Text='<%# Bind("INVOICE_DATE","{0:MM-dd-yyyy}") %>'></asp:Label>
                                                                </ItemTemplate>
                                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                                    Width="50px" />
                                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" />
                                                            </telerik:GridTemplateColumn>
                                                            <telerik:GridTemplateColumn DataField="INVOICE_AMOUNT" DataType="System.Decimal"
                                                                FilterControlAltText="Filter INVOICE_AMOUNT column" HeaderText="Invoice Amount"
                                                                SortExpression="INVOICE_AMOUNT" UniqueName="INVOICE_AMOUNT" FilterControlWidth="70%"
                                                                AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo" AllowSorting="false">
                                                                <ItemTemplate>
                                                                    <asp:Label ID="lblITInvoiceAmount" runat="server" SkinID="NoBold" Text='<%# String.Format("{0:n2}",Eval("INVOICE_AMOUNT")) %>'></asp:Label>
                                                                </ItemTemplate>
                                                                <EditItemTemplate>
                                                                    <asp:Label ID="lblInvoiceAmount" runat="server" SkinID="NoBold" Text='<%# String.Format("{0:n2}",Eval("INVOICE_AMOUNT")) %>'></asp:Label>
                                                                </EditItemTemplate>
                                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="False"
                                                                    Width="60px" />
                                                                <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="60px" />
                                                            </telerik:GridTemplateColumn>
                                                            <telerik:GridTemplateColumn DataField="APPLIED_AMOUNT" FilterControlAltText="Filter APPLIED_AMOUNT column"
                                                                HeaderText="Applied Amount" SortExpression="APPLIED_AMOUNT" UniqueName="APPLIED_AMOUNT"
                                                                DataType="System.Decimal" FilterControlWidth="70%" AutoPostBackOnFilter="true"
                                                                CurrentFilterFunction="EqualTo" AllowSorting="false">
                                                                <EditItemTemplate>
                                                                    <telerik:RadNumericTextBox ID="rntbApplAmt" runat="server" EnabledStyle-HorizontalAlign="Right"
                                                                        MinValue="0" TabIndex="2" Width="70%" Text='<%# String.Format("{0:n2}", Eval("APPLIED_AMOUNT")) %>'>
                                                                        <ClientEvents OnBlur="rntbApplAmt_OnBlur" OnKeyPress="RestrictEnterKey" />
                                                                    </telerik:RadNumericTextBox>
                                                                    <br>
                                                                    <%--<asp:RequiredFieldValidator ID="rfvAppliedAmount" runat="server" ControlToValidate="rntbApplAmt"
                                                                    Display="Dynamic" ErrorMessage="Please enter Amount" ForeColor="Red"></asp:RequiredFieldValidator>--%>
                                                                </EditItemTemplate>
                                                                <ItemTemplate>
                                                                    <asp:TextBox ID="txtApplAmt" runat="server" Text='<%#Eval("APPLIED_AMOUNT") %>' Width="80%"
                                                                        onkeydown="PreventBackSpaceTemp(this, event);" MaxLength="16" EnableViewState="false"
                                                                        AutoPostBack="false" Style="text-align: right;"></asp:TextBox>
                                                                    <telerik:RadInputManager ID="rimKiosk" runat="server">
                                                                        <telerik:NumericTextBoxSetting DecimalDigits="2" SelectionOnFocus="SelectAll" BehaviorID="Applied_Amount"
                                                                            AllowRounding="true" InitializeOnClient="true" Type="Number">
                                                                            <TargetControls>
                                                                                <telerik:TargetInput ControlID="txtApplAmt" />
                                                                            </TargetControls>
                                                                        </telerik:NumericTextBoxSetting>
                                                                    </telerik:RadInputManager>
                                                                    <br />
                                                                    <%--<asp:RequiredFieldValidator ID="rfvApplAmt" runat="server" ControlToValidate="txtApplAmt"
                                                                    ErrorMessage="Please enter Amount" ForeColor="Red" Display="Dynamic"></asp:RequiredFieldValidator>--%>
                                                                    <%--<asp:Label ID="lblAppliedAmount" runat="server" SkinID="NoBold" Text='<%# String.Format("{0:n2}", Eval("APPLIED_AMOUNT")) %>'></asp:Label>--%>
                                                                </ItemTemplate>
                                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="False"
                                                                    Width="60px" />
                                                                <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="60px" />
                                                            </telerik:GridTemplateColumn>
                                                            <telerik:GridTemplateColumn DataField="OPEN_AMOUNT" DataType="System.Decimal" FilterControlAltText="Filter OPEN_AMOUNT column"
                                                                HeaderText="Open Amount" SortExpression="OPEN_AMOUNT" UniqueName="OPEN_AMOUNT"
                                                                FilterControlWidth="70%" AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo"
                                                                AllowSorting="false">
                                                                <EditItemTemplate>
                                                                    <asp:Label ID="lblopAmount" runat="server" SkinID="NoBold" Text='<%# String.Format("{0:n2}", Eval("OPEN_AMOUNT")) %>'></asp:Label>
                                                                </EditItemTemplate>
                                                                <ItemTemplate>
                                                                    <asp:Label ID="lblitopAmount" runat="server" SkinID="NoBold" Text='<%# String.Format("{0:n2}", Eval("OPEN_AMOUNT")) %>'></asp:Label>
                                                                </ItemTemplate>
                                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="False"
                                                                    Width="60px" />
                                                                <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="60px" />
                                                            </telerik:GridTemplateColumn>
                                                            <telerik:GridTemplateColumn DataField="HC_NAME" FilterControlAltText="Filter HC_NAME column"
                                                                HeaderText="HC Name" SortExpression="HC_NAME" UniqueName="HC_NAME" FilterControlWidth="70%"
                                                                CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true" AllowSorting="false">
                                                                <ItemTemplate>
                                                                    <asp:Label ID="lblHCName" runat="server" SkinID="NoBold" Text='<%# Eval("HC_NAME") %>'></asp:Label>
                                                                </ItemTemplate>
                                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="False"
                                                                    Width="150px" />
                                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="150px" />
                                                            </telerik:GridTemplateColumn>
                                                            <telerik:GridTemplateColumn DataField="OLD_APPLIED_AMOUNT" FilterControlAltText="Filter APPLIED_AMOUNT column"
                                                                HeaderText="Old Applied Amount" UniqueName="OLD_APPLIED_AMOUNT" DataType="System.Decimal"
                                                                AutoPostBackOnFilter="true">
                                                                <EditItemTemplate>
                                                                    <asp:Label ID="lblOldAppliedAmount" runat="server" SkinID="NoBold" Text='<%# String.Format("{0:n2}", Eval("APPLIED_AMOUNT")) %>'></asp:Label>
                                                                </EditItemTemplate>
                                                                <ItemTemplate>
                                                                    <asp:Label ID="lblOldITAppliedAmount" runat="server" SkinID="NoBold" Text='<%# String.Format("{0:n2}", Eval("APPLIED_AMOUNT")) %>'></asp:Label>
                                                                </ItemTemplate>
                                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="False"
                                                                    Width="0px" />
                                                                <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="0px" />
                                                            </telerik:GridTemplateColumn>
                                                            <telerik:GridTemplateColumn DataField="HIDDEN_APPLIED_AMOUNT" FilterControlAltText="Filter APPLIED_AMOUNT column"
                                                                HeaderText="Applied Amount" UniqueName="HIDDEN_APPLIED_AMOUNT" DataType="System.Decimal"
                                                                AutoPostBackOnFilter="true">
                                                                <EditItemTemplate>
                                                                    <asp:Label ID="lblHiddenAppliedAmount" runat="server" SkinID="NoBold" Text='<%# String.Format("{0:n2}", Eval("APPLIED_AMOUNT")) %>'></asp:Label>
                                                                </EditItemTemplate>
                                                                <ItemTemplate>
                                                                    <asp:Label ID="lblHiddenITAppliedAmount" runat="server" SkinID="NoBold" Text='<%# String.Format("{0:n2}", Eval("APPLIED_AMOUNT")) %>'></asp:Label>
                                                                </ItemTemplate>
                                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="False"
                                                                    Width="0px" />
                                                                <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="0px" />
                                                            </telerik:GridTemplateColumn>
                                                            <telerik:GridTemplateColumn DataField="HIDDEN_OPEN_AMOUNT" DataType="System.Decimal"
                                                                FilterControlAltText="Filter OPEN_AMOUNT column" HeaderText="Open Amount" UniqueName="HIDDEN_OPEN_AMOUNT"
                                                                FilterControlWidth="70%" AutoPostBackOnFilter="true">
                                                                <EditItemTemplate>
                                                                    <asp:Label ID="lblHiddenopAmount" runat="server" SkinID="NoBold" Text='<%# String.Format("{0:n2}", Eval("OPEN_AMOUNT")) %>'></asp:Label>
                                                                </EditItemTemplate>
                                                                <ItemTemplate>
                                                                    <asp:Label ID="lblHiddenitopAmount" runat="server" SkinID="NoBold" Text='<%# String.Format("{0:n2}", Eval("OPEN_AMOUNT")) %>'></asp:Label>
                                                                </ItemTemplate>
                                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="False"
                                                                    Width="0px" />
                                                                <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="0px" />
                                                            </telerik:GridTemplateColumn>
                                                        </Columns>
                                                    </MasterTableView>
                                                </telerik:RadGrid>
                                                <asp:SqlDataSource ID="sdsAppliedReceipt" runat="server" ProviderName="System.Data.OracleClient"
                                                    SelectCommand="SELECT
pi.pm_inv_id    inv_num
, pi.invoice_date
, pi.invoice_amount
, pira.applied_amount
, pi.open_amount
, hc.hc_name
, 'APPLIED' type
, pira.EXP_BCH_ID
FROM
pm_inv_rec_applications pira
JOIN pm_invoices        pi  ON ( pi.pm_inv_id = pira.pm_inv_id )
JOIN health_centers     hc  ON ( hc.hc_id = pi.hc_id )
WHERE
pira.pm_inv_rec_id = :P_PM_INV_REC_ID
UNION ALL
SELECT
pi.pm_inv_id	inv_num
, pi.invoice_date
, pi.invoice_amount
, NULL  applied_amount
, pi.open_amount
, hc.hc_name
, 'OPEN'    type
, NULL EXP_BCH_ID
FROM 
pm_invoices         pi
JOIN health_centers hc  ON ( hc.hc_id = pi.hc_id )
WHERE
hc.grp_id = :P_GRP_ID 
AND pi.invoicing_type = 'DUE_FROM'
AND pi.status= 'APPROVED'
AND pi.open_amount &lt; &gt; 0
AND NOT EXISTS ( SELECT 1 FROM pm_inv_rec_applications pira WHERE pira.pm_inv_id = pi.pm_inv_id AND pira.pm_inv_rec_id = :P_PM_INV_REC_ID )
ORDER BY
type, invoice_date">
                                                    <SelectParameters>
                                                        <asp:ControlParameter Name="P_GRP_ID" ControlID="hfGroupID" PropertyName="Value" />
                                                        <asp:ControlParameter Name="P_PM_INV_REC_ID" ControlID="hfSelBatchId" PropertyName="Value" />
                                                    </SelectParameters>
                                                </asp:SqlDataSource>
                                            </td>
                                        </tr>
                                    </table>
                                </td>
                            </tr>
                        </table>
                        <asp:Button ID="btnInvReceipt" runat="server" Style="display: none" />
                        <asp:Button ID="btnApplyVisible" runat="server" Style="display: none" />
                    </telerik:RadPageView>
                    <telerik:RadPageView ID="rpvQueryReceipt" runat="server" Width="100%">
                        <table id="tblQueryReceipt" runat="server" width="100%">
                            <tr>
                                <td>
                                    <telerik:RadButton ID="rbGetRecordInvoiceReceiptQuery" runat="server" Text="Get Invoice Receipts (F8)"
                                        ToolTip="Get Invoice Receipts (F8)" />
                                </td>
                            </tr>
                            <tr>
                                <td>
                                    <table width="100%" runat="server">
                                        <tr>
                                            <td>
                                                <telerik:RadGrid ID="rgInvoiceReceiptQuery" runat="server" GridLines="None" GroupPanelPosition="Top"
                                                    GroupingSettings-CaseSensitive="false" AllowSorting="true" AllowMultiColumnSorting="true"
                                                    ResolvedRenderMode="Classic" DataSourceID="sdsQueryInvoice" OnKeyDown="invoiceReceipt_OnKeyDown(this,event);">
                                                    <ClientSettings Selecting-AllowRowSelect="true" EnablePostBackOnRowClick="true">
                                                        <ClientEvents OnGridCreated="rgInvoiceReceiptQuery_OnGridCreated" />
                                                        <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                                    </ClientSettings>
                                                    <MasterTableView AutoGenerateColumns="False" DataKeyNames="ReceiptID" CommandItemDisplay="Top"
                                                        AllowMultiColumnSorting="true" DataSourceID="sdsQueryInvoice">
                                                        <NoRecordsTemplate>
                                                            <center>
                                                                No Receipt records to display.</center>
                                                        </NoRecordsTemplate>
                                                        <CommandItemTemplate>
                                                            <table width="100%">
                                                                <tr>
                                                                    <td style="white-space: nowrap;">
                                                                        <asp:Label ID="lblInvoiceReceipts" runat="server" Text="Invoice Receipts" />
                                                                    </td>
                                                                    <td align="right" style="white-space: nowrap; width: 70px;">
                                                                        <asp:LinkButton ID="lnkClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                                                        </asp:LinkButton>
                                                                    </td>
                                                                    <td align="right" style="white-space: nowrap; width: 63px;">
                                                                        <asp:LinkButton ID="lnkShowHideFilter" runat="server" Text="Show Filter" CommandName="ShowFilter">
                                                                        </asp:LinkButton>
                                                                    </td>
                                                                    <td align="right" width="20px" style="white-space: nowrap;">
                                                                        <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                            Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                                                    </td>
                                                                </tr>
                                                            </table>
                                                        </CommandItemTemplate>
                                                        <Columns>
                                                            <telerik:GridTemplateColumn DataField="ReceiptID" HeaderText="ReceiptID" SortExpression="ReceiptID"
                                                                UniqueName="ReceiptID" FilterControlAltText="Filter ReceiptID column" AutoPostBackOnFilter="false"
                                                                Display="false">
                                                                <ItemTemplate>
                                                                    <asp:Label ID="lblRecepID" runat="server" SkinID="NoBold" Text='<%# Eval("PM_INV_REC_ID") %>'></asp:Label>
                                                                </ItemTemplate>
                                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="False"
                                                                    Width="0px" />
                                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="0px" />
                                                            </telerik:GridTemplateColumn>
                                                            <telerik:GridTemplateColumn DataField="GRP_NUM" FilterControlAltText="Filter GRP_NUM column"
                                                                AllowSorting="true" DataType="System.String" HeaderText="Group #" SortExpression="GRP_NUM"
                                                                UniqueName="GRP_NUM" AutoPostBackOnFilter="false" CurrentFilterFunction="StartsWith"
                                                                FilterControlWidth="70%">
                                                                <ItemTemplate>
                                                                    <asp:Label ID="lblGrpNum" runat="server" SkinID="NoBold" Text='<%# Eval("GRP_NUM")%>'></asp:Label>
                                                                </ItemTemplate>
                                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                                    Width="9%" />
                                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="9%" />
                                                            </telerik:GridTemplateColumn>
                                                            <telerik:GridTemplateColumn DataField="NAME" FilterControlAltText="Filter NAME column"
                                                                AllowSorting="true" HeaderText="Group Name" SortExpression="NAME" UniqueName="NAME"
                                                                FilterControlWidth="70%" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="false">
                                                                <ItemTemplate>
                                                                    <asp:Label ID="lblGroupName" runat="server" SkinID="NoBold" Text='<%# Eval("NAME") %>'></asp:Label>
                                                                </ItemTemplate>
                                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                                    Width="20%" />
                                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="20%" />
                                                            </telerik:GridTemplateColumn>
                                                            <telerik:GridTemplateColumn DataField="DOCUMENT_NUMBER" FilterControlAltText="Filter DOCUMENT_NUMBER column"
                                                                HeaderText="Document #" SortExpression="DOCUMENT_NUMBER" UniqueName="DOCUMENT_NUMBER"
                                                                FilterControlWidth="70%" CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="false"
                                                                AllowSorting="true">
                                                                <ItemTemplate>
                                                                    <asp:Label ID="lblDocNum" runat="server" SkinID="NoBold" Text='<%# Eval("DOCUMENT_NUMBER") %>'></asp:Label>
                                                                </ItemTemplate>
                                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="False"
                                                                    Width="10%" />
                                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="10%" />
                                                            </telerik:GridTemplateColumn>
                                                            <telerik:GridTemplateColumn DataField="BATCH_DATE" FilterControlAltText="Filter BATCH_DATE column"
                                                                HeaderText="Date" SortExpression="BATCH_DATE" UniqueName="BATCH_DATE" AutoPostBackOnFilter="false"
                                                                FilterControlWidth="70%" CurrentFilterFunction="StartsWith" AllowFiltering="true"
                                                                AllowSorting="true">
                                                                <ItemTemplate>
                                                                    <asp:Label ID="lblBchDate" runat="server" SkinID="NoBold" Text='<%# Bind("batch_date","{0:MM-dd-yyyy}") %>'>  ></asp:Label>
                                                                </ItemTemplate>
                                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="false"
                                                                    Width="9%" />
                                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="9%" Wrap="false" />
                                                            </telerik:GridTemplateColumn>
                                                            <telerik:GridTemplateColumn DataField="DOCUMENT_TYPE" FilterControlAltText="Filter DOCUMENT_TYPE column"
                                                                HeaderText="Document Type" SortExpression="DOCUMENT_TYPE" UniqueName="DOCUMENT_TYPE"
                                                                AllowSorting="true" AutoPostBackOnFilter="false" FilterControlWidth="90%" CurrentFilterFunction="StartsWith">
                                                                <FilterTemplate>
                                                                    <telerik:RadComboBox ID="rcbDocumentType" runat="server" Width="90%" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("DOCUMENT_TYPE").CurrentFilterValue %>'
                                                                        TabIndex="3" MarkFirstMatch="true" Filter="StartsWith" ChangeTextOnKeyBoardNavigation="true"
                                                                        OnClientKeyPressing="OnClientKeyPressing">
                                                                        <Items>
                                                                            <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                                            <telerik:RadComboBoxItem runat="server" Text="CHECK" Value="CHECK" />
                                                                            <telerik:RadComboBoxItem runat="server" Text="EFT" Value="EFT" />
                                                                        </Items>
                                                                    </telerik:RadComboBox>
                                                                </FilterTemplate>
                                                                <ItemTemplate>
                                                                    <asp:Label ID="lblDocType" runat="server" SkinID="NoBold" Text='<%# Eval("DOCUMENT_TYPE") %>'></asp:Label>
                                                                </ItemTemplate>
                                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                                    Width="7%" />
                                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="7%" />
                                                            </telerik:GridTemplateColumn>
                                                            <telerik:GridTemplateColumn DataField="AMOUNT" DataType="System.Decimal" FilterControlAltText="Filter AMOUNT column"
                                                                HeaderText="Received Amount" SortExpression="AMOUNT" UniqueName="AMOUNT" FilterControlWidth="70%"
                                                                AutoPostBackOnFilter="false" CurrentFilterFunction="EqualTo" AllowSorting="true">
                                                                <ItemTemplate>
                                                                    <asp:Label ID="lblAmount" runat="server" SkinID="NoBold" Text='<%# String.Format("{0:n2}",Eval("AMOUNT")) %>'></asp:Label>
                                                                </ItemTemplate>
                                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="True"
                                                                    Width="9%" />
                                                                <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="9%" />
                                                            </telerik:GridTemplateColumn>
                                                            <telerik:GridTemplateColumn DataField="OPEN_AMOUNT" DataType="System.Decimal" FilterControlAltText="Filter OPEN_AMOUNT column"
                                                                HeaderText="Open Amount" SortExpression="OPEN_AMOUNT" UniqueName="OPEN_AMOUNT"
                                                                FilterControlWidth="70%" AutoPostBackOnFilter="false" CurrentFilterFunction="EqualTo"
                                                                AllowSorting="true">
                                                                <ItemTemplate>
                                                                    <asp:Label ID="lblopenAmount" runat="server" SkinID="NoBold" Text='<%# String.Format("{0:n2}",Eval("OPEN_AMOUNT")) %>'></asp:Label>
                                                                </ItemTemplate>
                                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="True"
                                                                    Width="9%" />
                                                                <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="9%" />
                                                            </telerik:GridTemplateColumn>
                                                            <telerik:GridTemplateColumn DataField="APPLIED_AMOUNT" DataType="System.Decimal"
                                                                FilterControlAltText="Filter APPLIED_AMOUNT column" HeaderText="Applied Amount"
                                                                SortExpression="APPLIED_AMOUNT" UniqueName="APPLIED_AMOUNT" FilterControlWidth="70%"
                                                                AutoPostBackOnFilter="false" CurrentFilterFunction="EqualTo" AllowSorting="true">
                                                                <ItemTemplate>
                                                                    <asp:Label ID="lblAppAmount" runat="server" SkinID="NoBold" Text='<%# String.Format("{0:n2}",Eval("APPLIED_AMOUNT")) %>'></asp:Label>
                                                                </ItemTemplate>
                                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="True"
                                                                    Width="9%" />
                                                                <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="9%" />
                                                            </telerik:GridTemplateColumn>
                                                        </Columns>
                                                    </MasterTableView>
                                                </telerik:RadGrid>
                                                <asp:SqlDataSource ID="sdsQueryInvoice" runat="server" ProviderName="System.Data.OracleClient">
                                                    <%--  SelectCommand="SELECT
pir.document_number
, pir.pm_inv_rec_bch_id  
, pir.document_type
, g.grp_num
, g.name
, pir.amount 
, pir.pm_inv_rec_id   ReceiptID
, pirb.batch_date
, pir.pm_inv_rec_id
, (pir.amount - NVL(SUM(pira.APPLIED_AMOUNT), 0))   open_amount
, NVL(SUM(pira.APPLIED_AMOUNT), 0)	applied_amount
FROM 
pm_invoice_receipts pir
JOIN pm_inv_rec_batches pirb ON	(pirb.pm_inv_rec_bch_id = pir.pm_inv_rec_bch_id )
JOIN groups g ON (g.grp_id = pir.grp_id)
LEFT JOIN pm_inv_rec_applications pira ON ( pira.pm_inv_rec_id = pir.pm_inv_rec_id )

GROUP BY
pir.document_number
, pir.pm_inv_rec_bch_id 
, pir.document_type
, g.grp_num
, g.name
, pir.amount
, pirb.batch_date
, pir.pm_inv_rec_id
ORDER BY
pirb.batch_date Desc">--%></asp:SqlDataSource>
                                            </td>
                                        </tr>
                                    </table>
                                </td>
                            </tr>
                            <tr>
                                <td>
                                    <table width="100%" runat="server">
                                        <tr>
                                            <td>
                                                <telerik:RadGrid ID="rgAppliedQuery" runat="server" CellSpacing="-1" GridLines="None"
                                                    GroupingSettings-CaseSensitive="false" AllowMultiColumnSorting="true" DataSourceID="sdsQueryReceipt"
                                                    GroupPanelPosition="Top" ResolvedRenderMode="Classic" AllowFilteringByColumn="False"
                                                    AllowSorting="true" AllowAutomaticDeletes="true" AllowAutomaticInserts="true"
                                                    AllowAutomaticUpdates="true">
                                                    <ClientSettings Selecting-AllowRowSelect="true">
                                                        <ClientEvents OnGridCreated="rgAppliedQuery_OnGridCreated" />
                                                        <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                                    </ClientSettings>
                                                    <MasterTableView AutoGenerateColumns="False" DataKeyNames="inv_num" CommandItemDisplay="Top"
                                                        AllowMultiColumnSorting="true" DataSourceID="sdsQueryReceipt" EditMode="Inplace">
                                                        <NoRecordsTemplate>
                                                            <center>
                                                                No Applied Invoice records to display.</center>
                                                        </NoRecordsTemplate>
                                                        <CommandItemSettings AddNewRecordText="" />
                                                        <CommandItemTemplate>
                                                            <table width="100%">
                                                                <tr>
                                                                    <td style="white-space: nowrap;">
                                                                        <asp:Label ID="lblAppliedInvoice" runat="server" Text="Applied Invoices" />
                                                                    </td>
                                                                    <td align="right" style="white-space: nowrap; width: 70px;">
                                                                        <asp:LinkButton ID="lnkClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                                                        </asp:LinkButton>
                                                                    </td>
                                                                    <td align="right" style="white-space: nowrap; width: 63px;">
                                                                        <asp:LinkButton ID="lnkShowHideFilter" runat="server" Text="Show Filter" CommandName="ShowFilter">
                                                                        </asp:LinkButton>
                                                                    </td>
                                                                    <td align="right" width="20px" style="white-space: nowrap;">
                                                                        <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                            Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                                                    </td>
                                                                </tr>
                                                            </table>
                                                        </CommandItemTemplate>
                                                        <Columns>
                                                            <telerik:GridTemplateColumn DataField="INV_NUM" FilterControlAltText="Filter INV_NUM column"
                                                                HeaderText="Invoice #" SortExpression="INV_NUM" UniqueName="INV_NUM" FilterControlWidth="70%"
                                                                CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true" AllowSorting="true"
                                                                AllowFiltering="true">
                                                                <ItemTemplate>
                                                                    <asp:Label ID="lblInvoiceNumQR" runat="server" SkinID="NoBold" Text='<%# Eval("INV_NUM") %>'></asp:Label>
                                                                </ItemTemplate>
                                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="False"
                                                                    Width="80px" />
                                                                <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="100px" />
                                                            </telerik:GridTemplateColumn>
                                                            <telerik:GridTemplateColumn DataField="LAST_UPDATE_DATE" FilterControlAltText="Filter LAST_UPDATE_DATE column"
                                                                HeaderText="Applied Date" SortExpression="LAST_UPDATE_DATE" UniqueName="LAST_UPDATE_DATE"
                                                                DataType="System.DateTime" AutoPostBackOnFilter="true" FilterControlWidth="70%"
                                                                CurrentFilterFunction="EqualTo" AllowFiltering="true" AllowSorting="true">
                                                                <ItemTemplate>
                                                                    <asp:Label ID="lblInvoiceDateQR" runat="server" SkinID="NoBold" Text='<%# Bind("LAST_UPDATE_DATE","{0:MM-dd-yyyy}") %>'>  ></asp:Label>
                                                                </ItemTemplate>
                                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                                    Width="110px" />
                                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="110px" />
                                                            </telerik:GridTemplateColumn>
                                                            <telerik:GridTemplateColumn DataField="INVOICE_AMOUNT" DataType="System.Decimal"
                                                                FilterControlAltText="Filter INVOICE_AMOUNT column" HeaderText="Invoice Amount"
                                                                SortExpression="INVOICE_AMOUNT" UniqueName="INVOICE_AMOUNT" FilterControlWidth="70%"
                                                                AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo" AllowSorting="true"
                                                                AllowFiltering="true">
                                                                <ItemTemplate>
                                                                    <asp:Label ID="lblITInvoiceAmountQR" runat="server" SkinID="NoBold" Text='<%# String.Format("{0:n2}",Eval("INVOICE_AMOUNT")) %>'></asp:Label>
                                                                </ItemTemplate>
                                                                <EditItemTemplate>
                                                                    <asp:Label ID="lblInvoiceAmountQR" runat="server" SkinID="NoBold" Text='<%# String.Format("{0:n2}",Eval("INVOICE_AMOUNT")) %>'></asp:Label>
                                                                </EditItemTemplate>
                                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="False"
                                                                    Width="110px" />
                                                                <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="110px" />
                                                            </telerik:GridTemplateColumn>
                                                            <telerik:GridTemplateColumn DataField="APPLIED_AMOUNT" FilterControlAltText="Filter APPLIED_AMOUNT column"
                                                                HeaderText="Applied Amount" SortExpression="APPLIED_AMOUNT" UniqueName="APPLIED_AMOUNT"
                                                                DataType="System.Decimal" FilterControlWidth="70%" AutoPostBackOnFilter="true"
                                                                AllowFiltering="true" CurrentFilterFunction="EqualTo" AllowSorting="true">
                                                                <EditItemTemplate>
                                                                    <asp:Label ID="lblAppAmountQR" runat="server" SkinID="NoBold" Text='<%# String.Format("{0:n2}", Eval("APPLIED_AMOUNT")) %>'></asp:Label>
                                                                </EditItemTemplate>
                                                                <ItemTemplate>
                                                                    <asp:Label ID="lblAppliedAmountQR" runat="server" SkinID="NoBold" Text='<%# String.Format("{0:n2}", Eval("APPLIED_AMOUNT")) %>'></asp:Label>
                                                                </ItemTemplate>
                                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="False"
                                                                    Width="110px" />
                                                                <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="110px" />
                                                            </telerik:GridTemplateColumn>
                                                            <telerik:GridTemplateColumn DataField="OPEN_AMOUNT" DataType="System.Decimal" FilterControlAltText="Filter OPEN_AMOUNT column"
                                                                HeaderText="Open Amount" SortExpression="OPEN_AMOUNT" UniqueName="OPEN_AMOUNT"
                                                                FilterControlWidth="70%" AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo"
                                                                AllowFiltering="true" AllowSorting="true">
                                                                <EditItemTemplate>
                                                                    <asp:Label ID="lblopAmountQR" runat="server" SkinID="NoBold" Text='<%# String.Format("{0:n2}", Eval("OPEN_AMOUNT")) %>'></asp:Label>
                                                                </EditItemTemplate>
                                                                <ItemTemplate>
                                                                    <asp:Label ID="lblitopAmountQR" runat="server" SkinID="NoBold" Text='<%# String.Format("{0:n2}", Eval("OPEN_AMOUNT")) %>'></asp:Label>
                                                                </ItemTemplate>
                                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="False"
                                                                    Width="110px" />
                                                                <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="110px" />
                                                            </telerik:GridTemplateColumn>
                                                            <telerik:GridTemplateColumn DataField="HC_NAME" FilterControlAltText="Filter HC_NAME column"
                                                                HeaderText="HC Name" SortExpression="HC_NAME" UniqueName="HC_NAME" FilterControlWidth="70%"
                                                                AllowFiltering="true" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true"
                                                                AllowSorting="true">
                                                                <ItemTemplate>
                                                                    <asp:Label ID="lblHCNameQR" runat="server" SkinID="NoBold" Text='<%# Eval("HC_NAME") %>'></asp:Label>
                                                                </ItemTemplate>
                                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="False"
                                                                    Width="200px" />
                                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="200px" />
                                                            </telerik:GridTemplateColumn>
                                                        </Columns>
                                                    </MasterTableView>
                                                </telerik:RadGrid>
                                                <asp:SqlDataSource ID="sdsQueryReceipt" runat="server" ProviderName="System.Data.OracleClient"
                                                    SelectCommand=" SELECT
pi.pm_inv_id	inv_num
, pira.last_update_date
, pi.invoice_amount
, pira.applied_amount
, pi.open_amount
, hc.hc_name
FROM
pm_inv_rec_applications     pira
JOIN pm_invoices            pi  ON ( pi.pm_inv_id = pira.pm_inv_id )
JOIN health_centers         hc  ON ( hc.hc_id = pi.hc_id )   
WHERE
pira.pm_inv_rec_id = :P_PM_INV_REC_ID ">
                                                    <SelectParameters>
                                                        <asp:ControlParameter Name="P_PM_INV_REC_ID" ControlID="rgInvoiceReceiptQuery" PropertyName="SelectedValue"
                                                            DefaultValue="0" />
                                                    </SelectParameters>
                                                </asp:SqlDataSource>
                                            </td>
                                        </tr>
                                    </table>
                                </td>
                            </tr>
                        </table>
                        <asp:Button ID="btnInvQueryReceipt" runat="server" Style="display: none" />
                    </telerik:RadPageView>
                    <telerik:RadPageView ID="rpvQueryInvoice" runat="server" Width="100%">
                        <table id="tblQueryInvReceipt" runat="server" width="100%">
                            <tr>
                                <td>
                                    <table width="100%" runat="server">
                                        <tr>
                                            <td>
                                                <telerik:RadButton ID="rbGetRecordQueryInvApplied" runat="server" ToolTip="Get Applied Invoices (F8)"
                                                    Text="Get Applied Invoices (F8)">
                                                </telerik:RadButton>
                                            </td>
                                        </tr>
                                        <tr>
                                            <td>
                                                <telerik:RadGrid ID="rgQueryInvApplied" runat="server" CellSpacing="-1" GridLines="None"
                                                    GroupingSettings-CaseSensitive="false" AllowMultiColumnSorting="true" DataSourceID="sdsQueryInvoiceReceipt"
                                                    GroupPanelPosition="Top" ResolvedRenderMode="Classic" AllowFilteringByColumn="False"
                                                    AllowSorting="true" AllowAutomaticDeletes="true" AllowAutomaticInserts="true"
                                                    AllowAutomaticUpdates="true" OnKeyDown="invoiceReceipt_OnKeyDown(this,event);">
                                                    <ClientSettings Selecting-AllowRowSelect="true" EnablePostBackOnRowClick="true">
                                                        <ClientEvents OnGridCreated="rgQueryInvApplied_OnGridCreated" />
                                                        <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                                    </ClientSettings>
                                                    <MasterTableView AutoGenerateColumns="False" DataKeyNames="INV_NUM" CommandItemDisplay="Top"
                                                        AllowMultiColumnSorting="true" DataSourceID="sdsQueryInvoiceReceipt" EditMode="Inplace">
                                                        <NoRecordsTemplate>
                                                            <center>
                                                                No Applied Invoice records to display.</center>
                                                        </NoRecordsTemplate>
                                                        <CommandItemSettings AddNewRecordText="" />
                                                        <CommandItemTemplate>
                                                            <table width="100%">
                                                                <tr>
                                                                    <td style="white-space: nowrap;">
                                                                        <asp:Label ID="lblQueryInvoice" runat="server" Text="Applied Invoices" />
                                                                    </td>
                                                                    <td align="right" style="white-space: nowrap; width: 70px;">
                                                                        <asp:LinkButton ID="lnkClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                                                        </asp:LinkButton>
                                                                    </td>
                                                                    <td align="right" style="white-space: nowrap; width: 63px;">
                                                                        <asp:LinkButton ID="lnkShowHideFilter" runat="server" Text="Show Filter" CommandName="ShowFilter">
                                                                        </asp:LinkButton>
                                                                    </td>
                                                                    <td align="right" width="20px" style="white-space: nowrap;">
                                                                        <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                            Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                                                    </td>
                                                                </tr>
                                                            </table>
                                                        </CommandItemTemplate>
                                                        <Columns>
                                                            <telerik:GridTemplateColumn DataField="GRP_NUM" FilterControlAltText="Filter GRP_NUM column"
                                                                DataType="System.String" HeaderText="Group #" SortExpression="GRP_NUM" UniqueName="GRP_NUM"
                                                                AutoPostBackOnFilter="false" CurrentFilterFunction="StartsWith" FilterControlWidth="70%">
                                                                <ItemTemplate>
                                                                    <asp:Label ID="lblGrpNum" runat="server" SkinID="NoBold" Text='<%# Eval("GRP_NUM")%>'></asp:Label>
                                                                </ItemTemplate>
                                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                                    Width="9%" />
                                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="9%" />
                                                            </telerik:GridTemplateColumn>
                                                            <telerik:GridTemplateColumn DataField="NAME" FilterControlAltText="Filter NAME column"
                                                                HeaderText="Group Name" SortExpression="NAME" UniqueName="NAME" FilterControlWidth="70%"
                                                                CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="false">
                                                                <ItemTemplate>
                                                                    <asp:Label ID="lblGroupName" runat="server" SkinID="NoBold" Text='<%# Eval("NAME") %>'></asp:Label>
                                                                </ItemTemplate>
                                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                                    Width="16%" />
                                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="16%" />
                                                            </telerik:GridTemplateColumn>
                                                            <telerik:GridTemplateColumn DataField="INV_NUM" FilterControlAltText="Filter INV_NUM column"
                                                                HeaderText="Invoice #" SortExpression="INV_NUM" UniqueName="INV_NUM" FilterControlWidth="70%"
                                                                CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="false" AllowSorting="true"
                                                                AllowFiltering="true">
                                                                <ItemTemplate>
                                                                    <asp:Label ID="lblInvoiceNumQR" runat="server" SkinID="NoBold" Text='<%# Eval("INV_NUM") %>'></asp:Label>
                                                                </ItemTemplate>
                                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="False"
                                                                    Width="8%" />
                                                                <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="8%" />
                                                            </telerik:GridTemplateColumn>
                                                            <telerik:GridTemplateColumn DataField="INVOICE_AMOUNT" DataType="System.Decimal"
                                                                FilterControlAltText="Filter INVOICE_AMOUNT column" HeaderText="Invoice Amount"
                                                                SortExpression="INVOICE_AMOUNT" UniqueName="INVOICE_AMOUNT" FilterControlWidth="70%"
                                                                AutoPostBackOnFilter="false" CurrentFilterFunction="EqualTo" AllowSorting="true"
                                                                AllowFiltering="true">
                                                                <ItemTemplate>
                                                                    <asp:Label ID="lblITInvoiceAmountQR" runat="server" SkinID="NoBold" Text='<%# String.Format("{0:n2}",Eval("INVOICE_AMOUNT")) %>'></asp:Label>
                                                                </ItemTemplate>
                                                                <EditItemTemplate>
                                                                    <asp:Label ID="lblInvoiceAmountQR" runat="server" SkinID="NoBold" Text='<%# String.Format("{0:n2}",Eval("INVOICE_AMOUNT")) %>'></asp:Label>
                                                                </EditItemTemplate>
                                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="True"
                                                                    Width="10%" />
                                                                <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="10%" />
                                                            </telerik:GridTemplateColumn>
                                                            <telerik:GridTemplateColumn DataField="APPLIED_AMOUNT" FilterControlAltText="Filter APPLIED_AMOUNT column"
                                                                HeaderText="Applied Amount" SortExpression="APPLIED_AMOUNT" UniqueName="APPLIED_AMOUNT"
                                                                DataType="System.Decimal" FilterControlWidth="70%" AutoPostBackOnFilter="false"
                                                                AllowFiltering="true" CurrentFilterFunction="EqualTo" AllowSorting="true">
                                                                <EditItemTemplate>
                                                                    <asp:Label ID="lblAppAmountQR" runat="server" SkinID="NoBold" Text='<%# String.Format("{0:n2}", Eval("APPLIED_AMOUNT")) %>'></asp:Label>
                                                                </EditItemTemplate>
                                                                <ItemTemplate>
                                                                    <asp:Label ID="lblAppliedAmountQR" runat="server" SkinID="NoBold" Text='<%# String.Format("{0:n2}", Eval("APPLIED_AMOUNT")) %>'></asp:Label>
                                                                </ItemTemplate>
                                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="True"
                                                                    Width="10%" />
                                                                <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="10%" />
                                                            </telerik:GridTemplateColumn>
                                                            <telerik:GridTemplateColumn DataField="OPEN_AMOUNT" DataType="System.Decimal" FilterControlAltText="Filter OPEN_AMOUNT column"
                                                                HeaderText="Open Amount" SortExpression="OPEN_AMOUNT" UniqueName="OPEN_AMOUNT"
                                                                FilterControlWidth="70%" AutoPostBackOnFilter="false" CurrentFilterFunction="EqualTo"
                                                                AllowFiltering="true" AllowSorting="true">
                                                                <EditItemTemplate>
                                                                    <asp:Label ID="lblopAmountQR" runat="server" SkinID="NoBold" Text='<%# String.Format("{0:n2}", Eval("OPEN_AMOUNT")) %>'></asp:Label>
                                                                </EditItemTemplate>
                                                                <ItemTemplate>
                                                                    <asp:Label ID="lblitopAmountQR" runat="server" SkinID="NoBold" Text='<%# String.Format("{0:n2}", Eval("OPEN_AMOUNT")) %>'></asp:Label>
                                                                </ItemTemplate>
                                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="True"
                                                                    Width="10%" />
                                                                <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="10%" />
                                                            </telerik:GridTemplateColumn>
                                                            <telerik:GridTemplateColumn DataField="HC_NAME" FilterControlAltText="Filter HC_NAME column"
                                                                HeaderText="HC Name" SortExpression="HC_NAME" UniqueName="HC_NAME" FilterControlWidth="70%"
                                                                AllowFiltering="true" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="false"
                                                                AllowSorting="true">
                                                                <ItemTemplate>
                                                                    <asp:Label ID="lblHCNameQR" runat="server" SkinID="NoBold" Text='<%# Eval("HC_NAME") %>'></asp:Label>
                                                                </ItemTemplate>
                                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="False"
                                                                    Width="200px" />
                                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="200px" />
                                                            </telerik:GridTemplateColumn>
                                                        </Columns>
                                                    </MasterTableView>
                                                </telerik:RadGrid>
                                                <asp:SqlDataSource ID="sdsQueryInvoiceReceipt" runat="server" ProviderName="System.Data.OracleClient"
                                                    SelectCommand="SELECT
	                                                                    pi.pm_inv_id	inv_num
	                                                                    , pi.invoice_amount
	                                                                    , pi.applied_amount
	                                                                    , pi.open_amount
                                                                        , hc.hc_name
                                                                        , grp.grp_num
                                                                        , grp.name
                                                                FROM
                                                                        pm_invoices                     pi
                                                                        JOIN health_centers             hc      ON ( hc.hc_id = pi.hc_id )
                                                                        JOIN groups                 grp     ON ( grp.grp_id = hc.grp_id )
                                                                WHERE
                                                                        pi.invoicing_type = 'DUE_FROM'
                                                                        AND pi.status= 'APPROVED'
                                                                        AND pi.invoice_amount &gt; 0 "></asp:SqlDataSource>
                                            </td>
                                        </tr>
                                    </table>
                                </td>
                            </tr>
                            <tr>
                                <td>
                                    <table width="100%" runat="server">
                                        <tr>
                                            <td>
                                                <telerik:RadGrid ID="rgAppliedInvReceipt" runat="server" GridLines="None" GroupPanelPosition="Top"
                                                    GroupingSettings-CaseSensitive="false" AllowSorting="true" AllowMultiColumnSorting="true"
                                                    ResolvedRenderMode="Classic" DataSourceID="sdsAppliedInvReceipt">
                                                    <ClientSettings Selecting-AllowRowSelect="true">
                                                        <ClientEvents OnGridCreated="rgAppliedInvReceipt_OnGridCreated" />
                                                        <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                                    </ClientSettings>
                                                    <MasterTableView AutoGenerateColumns="False" CommandItemDisplay="Top" DataSourceID="sdsAppliedInvReceipt"
                                                        AllowMultiColumnSorting="true">
                                                        <NoRecordsTemplate>
                                                            <center>
                                                                No Receipt records to display.</center>
                                                        </NoRecordsTemplate>
                                                        <CommandItemTemplate>
                                                            <table width="100%">
                                                                <tr>
                                                                    <td style="white-space: nowrap;">
                                                                        <asp:Label ID="lblQueryInvoices" runat="server" Text="Invoice Receipts" />
                                                                    </td>
                                                                    <td align="right" style="white-space: nowrap; width: 70px;">
                                                                        <asp:LinkButton ID="lnkClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                                                        </asp:LinkButton>
                                                                    </td>
                                                                    <td align="right" style="white-space: nowrap; width: 63px;">
                                                                        <asp:LinkButton ID="lnkShowHideFilter" runat="server" Text="Show Filter" CommandName="ShowFilter">
                                                                        </asp:LinkButton>
                                                                    </td>
                                                                    <td align="right" width="20px" style="white-space: nowrap;">
                                                                        <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                            Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                                                    </td>
                                                                </tr>
                                                            </table>
                                                        </CommandItemTemplate>
                                                        <Columns>
                                                            <telerik:GridTemplateColumn DataField="GRP_NUM" FilterControlAltText="Filter GRP_NUM column"
                                                                DataType="System.String" HeaderText="Group #" SortExpression="GRP_NUM" UniqueName="GRP_NUM"
                                                                AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" FilterControlWidth="70%">
                                                                <ItemTemplate>
                                                                    <asp:Label ID="lblGrpNum" runat="server" SkinID="NoBold" Text='<%# Eval("GRP_NUM")%>'></asp:Label>
                                                                </ItemTemplate>
                                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                                    Width="9%" />
                                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="9%" />
                                                            </telerik:GridTemplateColumn>
                                                            <telerik:GridTemplateColumn DataField="NAME" FilterControlAltText="Filter NAME column"
                                                                HeaderText="Group Name" SortExpression="NAME" UniqueName="NAME" FilterControlWidth="70%"
                                                                CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                                <ItemTemplate>
                                                                    <asp:Label ID="lblGroupName" runat="server" SkinID="NoBold" Text='<%# Eval("NAME") %>'></asp:Label>
                                                                </ItemTemplate>
                                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                                    Width="20%" />
                                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="20%" />
                                                            </telerik:GridTemplateColumn>
                                                            <telerik:GridTemplateColumn DataField="DOCUMENT_NUMBER" FilterControlAltText="Filter DOCUMENT_NUMBER column"
                                                                HeaderText="Document #" SortExpression="DOCUMENT_NUMBER" UniqueName="DOCUMENT_NUMBER"
                                                                FilterControlWidth="70%" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true"
                                                                AllowSorting="true">
                                                                <ItemTemplate>
                                                                    <asp:Label ID="lblDocNum" runat="server" SkinID="NoBold" Text='<%# Eval("DOCUMENT_NUMBER") %>'></asp:Label>
                                                                </ItemTemplate>
                                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="False"
                                                                    Width="10%" />
                                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="10%" />
                                                            </telerik:GridTemplateColumn>
                                                            <telerik:GridTemplateColumn DataField="BATCH_DATE" FilterControlAltText="Filter BATCH_DATE column"
                                                                HeaderText="Date" SortExpression="BATCH_DATE" UniqueName="BATCH_DATE" AutoPostBackOnFilter="true"
                                                                FilterControlWidth="70%" CurrentFilterFunction="StartsWith" AllowFiltering="true"
                                                                AllowSorting="true">
                                                                <ItemTemplate>
                                                                    <asp:Label ID="lblBchDate" runat="server" SkinID="NoBold" Text='<%# Bind("batch_date","{0:MM-dd-yyyy}") %>'>  ></asp:Label>
                                                                </ItemTemplate>
                                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="false"
                                                                    Width="9%" />
                                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="9%" Wrap="false" />
                                                            </telerik:GridTemplateColumn>
                                                            <telerik:GridTemplateColumn DataField="DOCUMENT_TYPE" FilterControlAltText="Filter DOCUMENT_TYPE column"
                                                                HeaderText="Document Type" SortExpression="DOCUMENT_TYPE" UniqueName="DOCUMENT_TYPE"
                                                                AutoPostBackOnFilter="true" FilterControlWidth="70%" CurrentFilterFunction="StartsWith">
                                                                <FilterTemplate>
                                                                    <telerik:RadComboBox ID="rcbDocumentType" runat="server" Width="85%" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("DOCUMENT_TYPE").CurrentFilterValue %>'
                                                                        TabIndex="3" OnClientSelectedIndexChanged="rcbDocumentType_OnClientSelectedIndexChanged"
                                                                        MarkFirstMatch="true" Filter="StartsWith" ChangeTextOnKeyBoardNavigation="true"
                                                                        OnClientKeyPressing="OnClientKeyPressing">
                                                                        <Items>
                                                                            <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                                            <telerik:RadComboBoxItem runat="server" Text="CHECK" Value="CHECK" />
                                                                            <telerik:RadComboBoxItem runat="server" Text="EFT" Value="EFT" />
                                                                        </Items>
                                                                    </telerik:RadComboBox>
                                                                    <telerik:RadScriptBlock ID="rsbDocumentType" runat="server">
                                                                        <script type="text/javascript">
                                                                            function rcbDocumentType_OnClientSelectedIndexChanged(sender, args) {
                                                                                var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                                if (args.get_item().get_value() == "All")
                                                                                    tableView.filter("DOCUMENT_TYPE", args.get_item().get_value(), "NoFilter");
                                                                                else
                                                                                    tableView.filter("DOCUMENT_TYPE", args.get_item().get_value(), "EqualTo");

                                                                            }
                                                                        </script>
                                                                    </telerik:RadScriptBlock>
                                                                </FilterTemplate>
                                                                <ItemTemplate>
                                                                    <asp:Label ID="lblDocType" runat="server" SkinID="NoBold" Text='<%# Eval("DOCUMENT_TYPE") %>'></asp:Label>
                                                                </ItemTemplate>
                                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                                    Width="7%" />
                                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="7%" />
                                                            </telerik:GridTemplateColumn>
                                                            <telerik:GridTemplateColumn DataField="APPLIED_AMOUNT" DataType="System.Decimal"
                                                                FilterControlAltText="Filter APPLIED_AMOUNT column" HeaderText="Applied Amount"
                                                                SortExpression="APPLIED_AMOUNT" UniqueName="APPLIED_AMOUNT" FilterControlWidth="70%"
                                                                AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo" AllowSorting="true">
                                                                <ItemTemplate>
                                                                    <asp:Label ID="lblAppAmount" runat="server" SkinID="NoBold" Text='<%# String.Format("{0:n2}",Eval("APPLIED_AMOUNT")) %>'></asp:Label>
                                                                </ItemTemplate>
                                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="True"
                                                                    Width="9%" />
                                                                <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="9%" />
                                                            </telerik:GridTemplateColumn>
                                                        </Columns>
                                                    </MasterTableView>
                                                </telerik:RadGrid>
                                                <asp:SqlDataSource ID="sdsAppliedInvReceipt" runat="server" ProviderName="System.Data.OracleClient"
                                                    SelectCommand="SELECT
pir.document_number
, pir.pm_inv_rec_bch_id  
, pir.document_type
, pir.document_number
, g.grp_num
, g.name    
, pirb.batch_date
, pira.APPLIED_AMOUNT
FROM
pm_inv_rec_applications     pira
    JOIN pm_invoice_receipts    pir     ON ( pir.pm_inv_rec_id = pira.pm_inv_rec_id )
    JOIN groups g ON (g.grp_id = pir.grp_id)
    JOIN pm_inv_rec_batches     pirb    ON ( pirb.pm_inv_rec_bch_id = pir.pm_inv_rec_bch_id )
WHERE
pira.pm_inv_id = :P_PM_INV_ID
ORDER BY
pirb.batch_date">
                                                    <SelectParameters>
                                                        <asp:ControlParameter Name="P_PM_INV_ID" ControlID="rgQueryInvApplied" PropertyName="SelectedValue"
                                                            DefaultValue="0" />
                                                    </SelectParameters>
                                                </asp:SqlDataSource>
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
                <asp:HiddenField ID="hfSelBatchId" runat="server" />
                <UC:ucSearchInvoiceReceipts ID="ucSearchInvoiceReceipts" runat="server" />
                <UC:ReceiptBatch ID="ucReceiptBatch" runat="server" />
                <asp:HiddenField ID="hfRecpBatchId" runat="server" />
                <asp:HiddenField ID="hfGrpUniversity" runat="server" />
                <asp:HiddenField ID="hfGroupHiden" runat="server" />
                <asp:HiddenField ID="hfGroupID" runat="server" Value="0" />
                <asp:HiddenField ID="hfFilter" runat="server" Value="Yes" />
                <asp:HiddenField ID="hfRefreshButton" runat="server" Value="No" />
                <asp:Button ID="btnSelRecepBatch" runat="server" Style="display: none;" />
                <asp:Button ID="btnAttachmentClose" runat="server" Style="display: none;" />
                <asp:HiddenField ID="hfDocTypeInvoiceReceiptQuery" runat="server" />
                <asp:HiddenField ID="hfDocTypeInvoiceReceiptImaging" runat="server" />
                <asp:HiddenField ID="hfParam" runat="server" />
                <telerik:RadButton ID="rbFile" runat="server" Style="display: none;"></telerik:RadButton>
            </td>
        </tr>
    </table>
    </form>
</body>
</html>
