<%@ Page Language="VB" AutoEventWireup="false" CodeFile="BatchUnknownPymt.aspx.vb"
    Inherits="PM_BatchUnknownPymt" %>

<%@ Register Src="~/Tools/ucVWAttachments.ascx" TagName="ucVWAttachments" TagPrefix="UC" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmBatchUnknownPymt" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmBatchUnknownPymt" runat="server" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
                </asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpBatchUnknownPymt" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="ramBatchUnknownPymt" runat="server">
            <ClientEvents OnRequestStart="onRequestStart" />
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblBatch">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblBatch" LoadingPanelID="ralpBatchUnknownPymt" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="btnReceipts">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblQuery" LoadingPanelID="ralpBatchUnknownPymt" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblQuery">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblQuery" LoadingPanelID="ralpBatchUnknownPymt" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbBatchUnknownPymt" runat="server">
            <script type="text/javascript">
                var alertFlag = "YES";
                var browserWinHeight;
                var SelRecAmt = 0;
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
                    if (document.getElementById("<%= hfRecBchID.ClientID  %>").value != "") {
                        if ($find("<%= rtbStatus.ClientID%>").get_value() == "PAID") {
                            document.getElementById("<%= tdPaid.ClientID%>").style.display = "none";
                            document.getElementById("<%= tdPrint.ClientID%>").style.display = "";
                        }
                        else {
                            document.getElementById("<%= tdPaid.ClientID%>").style.display = "";
                            document.getElementById("<%= tdPrint.ClientID%>").style.display = "none";
                        }
                    }
                    else {
                        document.getElementById("<%= tdPaid.ClientID%>").style.display = "none";
                        document.getElementById("<%= tdPrint.ClientID%>").style.display = "none";
                    }
                }

                function rwBatch_OnClientPageLoad(sender, args) {
                    var totalWidth = 0;
                    var grid = $find("<%= rgBatches.ClientID %>");
                    var columns = grid.get_masterTableView().get_columns();
                    for (var i = 0; i < columns.length; i++) {
                        columns[i].resizeToFit(false, true);
                        totalWidth = totalWidth + columns[i]._element.offsetWidth;
                    }
                    grid._element.style.width = totalWidth + "px";
                    grid.repaint();
                }

                function onRequestStart(sender, args) {
                    if (args.get_eventTarget().indexOf("lnkFileName") >= 0) {
                        args.set_enableAjax(false);
                    }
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

                function rgBatchUnknownPymt_OnGridCreated(sender, args) {
                    ResizeWindow();
                    var otherCtrlHt = 380;
                    var decideHeight = (browserWinHeight - otherCtrlHt) * 0.92;

                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                    if (decideHeight > dataHeight)
                        scrollArea.style.height = dataHeight + 17 + "px";
                    else
                        scrollArea.style.height = decideHeight + "px";
                }

                function rgBatchUnknownPymt_OnCommand(sender, args) {
                    if (args.get_commandName() == "Filter") {
                        SelRecAmt = "0";
                    }
                }

                function rgBatchUnknownPymt_OnRowSelected(sender, args) {
                    if (SelRecAmt == "0") {
                        SelRecAmt = sender.get_masterTableView().get_dataItems()[args.get_itemIndexHierarchical()].getDataKeyValue("amount");
                    }
                    else {
                        SelRecAmt = parseFloat(SelRecAmt) + parseFloat(sender.get_masterTableView().get_dataItems()[args.get_itemIndexHierarchical()].getDataKeyValue("amount"));
                    }
                    document.getElementById("<%= lblEdSelRecAmt.ClientID%>").innerHTML = parseFloat(SelRecAmt).toFixed(2);
                    document.getElementById("<%= lblEdSelRecAmt.ClientID%>").style.backgroundColor = "#FFFF00";
                }

                function rgBatchUnknownPymt_OnRowDeselected(sender, args) {
                    if (SelRecAmt != "0") {
                        SelRecAmt = parseFloat(SelRecAmt) - parseFloat(sender.get_masterTableView().get_dataItems()[args.get_itemIndexHierarchical()].getDataKeyValue("amount"));
                    }
                    if (SelRecAmt == 0 || SelRecAmt < -0) {
                        SelRecAmt = "0.00";
                        document.getElementById("<%= lblEdSelRecAmt.ClientID%>").style.backgroundColor = "#FFFFFF";
                    }
                    document.getElementById("<%= lblEdSelRecAmt.ClientID%>").innerHTML = parseFloat(SelRecAmt).toFixed(2);
                }

                function OnClientKeyPressing(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        if (args.get_domEvent().keyCode == "9") {
                            sender.set_value(sender.get_highlightedItem().get_value());
                        }
                    }
                }

                function rcbReceGroup_OnClientItemsRequesting(sender, args) {
                    sender.trackChanges();
                    args.get_context()["matchStr"] = sender.get_text();
                }

                function rcbReceGroup_OnClientSelectedIndexChanging(sender, args) {
                    if (args.get_item() != null) {
                        args.get_item().set_text(args.get_item().get_attributes().getAttribute("name"));
                    }
                }

                function rcbReceGroup_OnClientSelectedIndexChanged(sender, args) {
                    if (sender.get_selectedItem() != null) {
                        document.getElementById("<%= hfGrpID.ClientID %>").value = sender.get_selectedItem().get_value();
                    }
                }

                function rcbReceGroup_OnClientDropDownClosed(sender, args) {
                    if (sender.get_value() == "") {
                        document.getElementById("<%= hfGrpID.ClientID %>").value = "";
                    }
                }

                function rcbReceGroup_OnClientItemsRequested(sender, args) {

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

                function rbCreateBatch_OnClientClicking(sender, args) {
                    var rgBatchUnknownPymt = $find("<%= rgBatchUnknownPymt.ClientID%>");
                    if (!Page_ClientValidate("vgBatchName")) {
                        Page_BlockSubmit = false;
                        args.set_cancel(true);
                    }
                    else {
                        if (rgBatchUnknownPymt.get_masterTableView().get_selectedItems().length == "0") {
                            alert("Please select the Receipt(s)");
                            args.set_cancel(true);
                        }
                        else {
                            if (!confirm("Are you sure you want to create a Batch?")) {
                                args.set_cancel(true);
                            }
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


                function rgBatchReceipts_OnGridCreated(sender, args) {
                    ResizeWindow();
                    var otherCtrlHt = 400;
                    var decideHeight = (browserWinHeight - otherCtrlHt) * 0.92;

                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                    if (decideHeight > dataHeight)
                        scrollArea.style.height = dataHeight + 17 + "px";
                    else
                        scrollArea.style.height = decideHeight + "px";
                }

                function lnkBatch_OnClientClick(sender) {
                    SelRecAmt = "0";
                }

                function rgBatches_OnGridCreated(sender, args) {
                    var browseWinHeight = document.body.clientHeight;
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

                    var otherCtrlHt = 250;
                    var DecidedHt = browserWinHeight - otherCtrlHt;
                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;

                    if (DecidedHt > dataHeight) {
                        scrollArea.style.height = dataHeight + 17 + "px";
                    }
                    else {
                        scrollArea.style.height = DecidedHt + "px";
                    }

                }

                function ibSearchBatch_OnClientClick(sender) {
                    $find("<%= rtbWBatchName.ClientID%>").focus();
                    $find("<%= rtbWBatchName.ClientID%>").set_value("");
                    $find("<%= rcbStatus.ClientID%>").set_text("NEW");
                    $find("<%= rgBatches.ClientID %>").clearSelectedItems();
                    $find("<%= rtbWBatchName.ClientID%>").focus();
                    $find("<%= rdpBatchDate.ClientID%>").set_selectedDate(null);
                    $find("<%= rtbCreatedBy.ClientID%>").set_value("");
                    $find("<%= rwBatch.ClientID%>").show();
                    BindBatchesGrid();
                    return false;
                }

                function rbFind_OnClientClicked(sender, args) {
                    BindBatchesGrid();
                    return false;
                }

                function EmptyBatchesGrid() {
                    $find("<%= rgBatches.ClientID %>").get_masterTableView().set_virtualItemCount(0);
                    $find("<%=rgBatches.ClientID %>").get_masterTableView().set_dataSource(new Array());
                    $find("<%=rgBatches.ClientID %>").get_masterTableView().dataBind();
                    $find("<%= rwBatch.ClientID %>").set_height(230);
                    $find("<%= rgBatches.ClientID %>").GridDataDiv.style.height = "50px"
                }

                function BindBatchesGrid() {
                    $find("<%=ralpBatchUnknownPymt.ClientID %>").show("<%=tblBatches.ClientID %>");
                    var filterCond = "";
                    if ($find("<%= rtbWBatchNo.ClientID%>").get_value() != "") {
                        filterCond = " AND pm_fwd_rec_bch_id like '" + $find("<%= rtbWBatchNo.ClientID%>").get_value() + "%'";
                    }
                    if ($find("<%= rtbWBatchName.ClientID%>").get_value() != "") {
                        filterCond = " AND batch_name like '" + $find("<%= rtbWBatchName.ClientID%>").get_value() + "%'";
                    }
                    if (filterCond == "") {
                        if ($find("<%= rcbStatus.ClientID%>").get_value() != "ALL") {
                            filterCond = " AND status like '" + $find("<%= rcbStatus.ClientID %>").get_text() + "%'";
                        }
                        else {
                            filterCond = filterCond;
                        }
                    }
                    else {
                        if ($find("<%= rcbStatus.ClientID%>").get_value() != "ALL") {
                            filterCond = filterCond + " AND status like '" + $find("<%= rcbStatus.ClientID %>").get_text() + "%'";
                        }
                        else {
                            filterCond = filterCond;
                        }
                    }
                    if ($find("<%= rdpBatchDate.ClientID%>").get_selectedDate() != null) {
                        filterCond = filterCond + " AND creation_date  = '" + $find("<%= rdpBatchDate.ClientID %>").get_selectedDate().format("dd-MMM-yyyy") + " ' ";
                    }
                    if ($find("<%= rtbCreatedBy.ClientID%>").get_value() != "") {
                        filterCond = filterCond + " AND created_by like '" + $find("<%= rtbCreatedBy.ClientID%>").get_value() + "%'";
                    }
                    PageMethods.GetBatches(filterCond, GetBatchesSuccess, GetBatchesFailure);
                    return false;
                }

                function GetBatchesSuccess(Batches) {
                    var rgBatches = $find("<%= rgBatches.ClientID %>").get_masterTableView();

                    if (Batches.length > 0) {
                        if (Batches[0].ErrMsg == "SUCCESS") {
                            rgBatches.set_dataSource(Batches)
                            rgBatches.dataBind();
                            $find("<%= ralpBatchUnknownPymt.ClientID %>").hide("<%= tblBatches.ClientID %>");
                            $find("<%=rwBatch.ClientID %>").show();
                        }
                        else {
                            alert(Batches[0].ErrMsg);
                        }
                    }
                    else {
                        EmptyBatchesGrid();
                        $find("<%= ralpBatchUnknownPymt.ClientID %>").hide("<%= tblBatches.ClientID %>");
                    }
                    rgBatches_OnGridCreated($find("<%= rgBatches.ClientID %>"), '');
                    $find("<%=rwBatch.ClientID %>").show();
                    $find("<%= rwBatch.ClientID %>").set_height(document.getElementById("<%= tblBatches.ClientID %>").clientHeight + 50);
                    $find("<%= ralpBatchUnknownPymt.ClientID %>").hide("<%= tblBatches.ClientID %>");
                    return false;
                }

                function GetBatchesFailure(result) {
                    alert(result.get_message());
                }

                function rgBatches_OnRowSelected(sender, args) {
                    var masterTableView = sender.get_masterTableView();
                    document.getElementById("<%= hfRecBchID.ClientID  %>").value = args.getDataKeyValue("PMFwdRecBchID");
                    $find("<%= rtbBatchNo.ClientID%>").set_value(args.getDataKeyValue("PMFwdRecBchID"));
                    $find("<%= rtbBatch.ClientID%>").set_value(args.getDataKeyValue("BatchName"));
                    $find("<%= rtbStatus.ClientID%>").set_value(args.getDataKeyValue("Status"));
                    $find("<%= rtbBatDate.ClientID%>").set_value(args.getDataKeyValue("CreationDate"));
                    $find("<%= rtbBatCreatedBy.ClientID%>").set_value(args.getDataKeyValue("CreatedBy"));
                    $find("<%= rtbQPayee.ClientID%>").set_value(args.getDataKeyValue("Payee"));
                    $find("<%= rtbQAttention.ClientID%>").set_value(args.getDataKeyValue("Attention"));
                    $find("<%= rtbQMemo.ClientID%>").set_value(args.getDataKeyValue("Memo"));
                    $find("<%= rtbQAddress.ClientID%>").set_value(args.getDataKeyValue("Address"));
                    document.getElementById("<%= hfStatus.ClientID%>").value = args.getDataKeyValue("Status");
                    if (masterTableView.get_selectedItems()[0].getDataKeyValue("Status") == "PAID") {
                        document.getElementById("<%= tdPaid.ClientID%>").style.display = "none";
                        document.getElementById("<%= tdPrint.ClientID%>").style.display = "";

                        $find("<%= rtbChkNo.ClientID%>").set_value(args.getDataKeyValue("ChkNo"));
                        $find("<%= rdpChkDate.ClientID%>").set_selectedDate(new Date(args.getDataKeyValue("ChkDate")));
                        $find("<%= rntbChkAmt.ClientID%>").set_value(args.getDataKeyValue("ChkAmt"));
                    }
                    else {
                        document.getElementById("<%= tdPaid.ClientID%>").style.display = "";
                        document.getElementById("<%= tdPrint.ClientID%>").style.display = "none";

                        $find("<%= rtbChkNo.ClientID%>").set_value("");
                        $find("<%= rdpChkDate.ClientID%>").set_selectedDate(null);
                        $find("<%= rntbChkAmt.ClientID%>").set_value("");
                    }
                    $find("<%=rwBatch.ClientID %>").close();
                    document.getElementById("<%= btnReceipts.ClientID%>").click();
                }

                function rbPaid_OnClientClicking(sender, args) {
                    $find("<%=rwBatch.ClientID %>").close();
                    if (document.getElementById("<%= hfRecBchID.ClientID%>").value == "") {
                        alert("Please select a Batch");
                        args.set_cancel(true);
                    }
                    else {
                        if (!Page_ClientValidate("vgPaid")) {
                            Page_BlockSubmit = false;
                            args.set_cancel(true);
                        }
                        else {
                            var footerAmt = 0;
                            var rgBatchReceipts = $find("<%= rgBatchReceipts.ClientID%>");
                            for (var itemIndex = 0; itemIndex < rgBatchReceipts.get_masterTableView().get_dataItems().length; itemIndex++) {
                                if (footerAmt == 0) {
                                    footerAmt = rgBatchReceipts.get_masterTableView().get_dataItems()[itemIndex].getDataKeyValue("amount");
                                }
                                else {
                                    footerAmt = parseFloat(footerAmt) + parseFloat(rgBatchReceipts.get_masterTableView().get_dataItems()[itemIndex].getDataKeyValue("amount"));
                                }
                            }
                            var ChkAmt = $find("<%= rntbChkAmt.ClientID%>").get_value();
                            if (parseFloat(footerAmt).toFixed(2) != ChkAmt) {
                                alert("Please enter the correct Check Amount");
                                $find("<%= rntbChkAmt.ClientID%>").focus();
                                args.set_cancel(true);
                            }
                            else {
                                if (!confirm("Are you sure you want to change the Batch Status as 'PAID'?")) {
                                    args.set_cancel(true);
                                }
                            }
                        }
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
                    $find("<%=rwBatch.ClientID %>").close();
                }

                function rbGetReceipts_OnClientClicked(sender, args) {
                    SelRecAmt = "0";
                    document.getElementById("<%= btnGetReceipts.ClientID%>").click();
                }

                function imgbtnAttach_OnClientClick(sender, grid, Index, pm_rec_id) {
                    if (grid == "rgBatchUnknownPymt") {
                        $find("<%= rgBatchUnknownPymt.ClientID%>").get_masterTableView().clearSelectedItems();
                        $find("<%= rgBatchUnknownPymt.ClientID %>").get_masterTableView().get_dataItems()[Index].set_selected(true);
                    }
                    else if (grid == "rgBatchReceipts") {
                        $find("<%= rgBatchReceipts.ClientID%>").get_masterTableView().clearSelectedItems();
                        $find("<%= rgBatchReceipts.ClientID %>").get_masterTableView().get_dataItems()[Index].set_selected(true);
                    }
                    document.getElementById("<%= ucVWAttachments.ClientID %>" + "_hfCurrentContextAttchmtId").value = "PM_REC_ID"
                    document.getElementById("<%= ucVWAttachments.ClientID %>" + "_hfPMRecId").value = pm_rec_id;
                    document.getElementById("<%= ucVWAttachments.ClientID %>" + "_hfShowHierarchy").value = "N";
                    ucVWAttachments()
                    return false;
                }
            </script>
        </telerik:RadScriptBlock>
        <table id="tblBatchUnknownPymt" runat="server" width="100%" style="table-layout: fixed">
            <tr>
                <td>
                    <telerik:RadTabStrip ID="rtsBatchUnknownPymt" runat="server" SelectedIndex="0" MultiPageID="rmpBatchUnknownPymt"
                        Width="100%">
                        <Tabs>
                            <telerik:RadTab Text="Batch" Value="Batch" PageViewID="rpvBatch" runat="server" Selected="true">
                            </telerik:RadTab>
                            <telerik:RadTab Text="Print/Query" PageViewID="rpvQuery" runat="server">
                            </telerik:RadTab>
                        </Tabs>
                    </telerik:RadTabStrip>
                    <telerik:RadMultiPage ID="rmpBatchUnknownPymt" runat="server" SelectedIndex="0" Width="100%">
                        <telerik:RadPageView ID="rpvBatch" runat="server" Width="100%">
                            <table id="tblBatch" runat="server" width="100%" style="table-layout: fixed">
                                <tr>
                                    <td>
                                        <table>
                                            <tr>
                                                <td valign="top">
                                                    <asp:Label ID="lblGroup" runat="server" Text="School"></asp:Label>
                                                </td>
                                                <td valign="top" width="310px">
                                                    <telerik:RadComboBox ID="rcbReceGroup" runat="server" AppendDataBoundItems="true"
                                                        EmptyMessage=" " Width="300px" DropDownWidth="470px" EnableLoadOnDemand="true"
                                                        TabIndex="1" MarkFirstMatch="true" DataTextField="grp_num" OnClientItemsRequesting="rcbReceGroup_OnClientItemsRequesting"
                                                        OnClientSelectedIndexChanging="rcbReceGroup_OnClientSelectedIndexChanging" OnClientItemsRequested="rcbReceGroup_OnClientItemsRequested"
                                                        ChangeTextOnKeyBoardNavigation="true" OnClientKeyPressing="OnClientKeyPressing"
                                                        OnClientDropDownClosed="rcbReceGroup_OnClientDropDownClosed" OnClientSelectedIndexChanged="rcbReceGroup_OnClientSelectedIndexChanged"
                                                        AutoPostBack="false" HighlightTemplatedItems="true">
                                                        <HeaderTemplate>
                                                            <table>
                                                                <tr>
                                                                    <td align="left" style="width: 100px;">
                                                                        <asp:Label ID="lblGroupNum" runat="server" Text="Group Num"></asp:Label>
                                                                    </td>
                                                                    <td align="left" style="width: 270px;">
                                                                        <asp:Label ID="lblGroupName" runat="server" Text="Name"></asp:Label>
                                                                    </td>
                                                                    <td align="right" style="width: 120px;">
                                                                        <asp:Label ID="lblRecAmount" runat="server" Text="Amount"></asp:Label>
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
                                         <td align="left" style="width: 270px;">
                                             #= Text #   
                                         </td>
                                         <td align="right" Style="width:120px">                                         
                                            #= Attributes.tot_rcpt_amt#                                         
                                         </td>
                                    </tr>
                                  </table>
                                                        </ClientItemTemplate>
                                                        <WebServiceSettings Path="BatchUnknownPymt.aspx" Method="GetGroups">
                                                        </WebServiceSettings>
                                                    </telerik:RadComboBox>
                                                    <asp:Label ID="lblGroupErr" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                    <br />
                                                    <asp:RequiredFieldValidator ID="rfvGroup" runat="server" ControlToValidate="rcbReceGroup"
                                                        ErrorMessage="Please select Group" Display="Dynamic" ForeColor="Red" ValidationGroup="vgBatchPymt"></asp:RequiredFieldValidator>
                                                </td>
                                                <td valign="top">
                                                    <telerik:RadButton ID="rbGetReceipts" runat="server" Text="Get Receipts" ToolTip="Get Receipts"
                                                        AutoPostBack="false" ValidationGroup="vgBatchPymt" TabIndex="2" OnClientClicked="rbGetReceipts_OnClientClicked">
                                                    </telerik:RadButton>
                                                </td>
                                                <td>
                                                    <asp:Label ID="lblSelRecAmt" runat="server" Text="Selected Amount:"></asp:Label>
                                                </td>
                                                <td>
                                                    <asp:Label ID="lblEdSelRecAmt" runat="server"></asp:Label>
                                                </td>
                                            </tr>
                                            <asp:Button ID="btnGetReceipts" runat="server" Style="display: none;" />
                                        </table>
                                        <table width="100%" style="table-layout: fixed;">
                                            <tr>
                                                <td>
                                                    <telerik:RadGrid ID="rgBatchUnknownPymt" runat="server" CellSpacing="-1" GridLines="None"
                                                        GroupingSettings-CaseSensitive="false" AllowFilteringByColumn="false" AllowSorting="true"
                                                        ShowFooter="true" Width="100%" AllowAutomaticInserts="false" AllowPaging="false"
                                                        AllowMultiRowSelection="true" AllowAutomaticDeletes="false" AllowAutomaticUpdates="False">
                                                        <ClientSettings Selecting-AllowRowSelect="true">
                                                            <ClientEvents OnGridCreated="rgBatchUnknownPymt_OnGridCreated" OnRowSelected="rgBatchUnknownPymt_OnRowSelected"
                                                                OnRowDeselected="rgBatchUnknownPymt_OnRowDeselected" OnCommand="rgBatchUnknownPymt_OnCommand" />
                                                            <Scrolling AllowScroll="true" UseStaticHeaders="true" FrozenColumnsCount="2" />
                                                        </ClientSettings>
                                                        <MasterTableView AutoGenerateColumns="False" DataKeyNames="pm_rec_id" ClientDataKeyNames="pm_rec_id,amount"
                                                            CommandItemDisplay="top" AllowMultiColumnSorting="true">
                                                            <CommandItemSettings AddNewRecordText="" ShowAddNewRecordButton="false" ShowCancelChangesButton="true"
                                                                ShowSaveChangesButton="true" />
                                                            <CommandItemTemplate>
                                                                <table id="tblUnknownReceipts" runat="server" width="100%">
                                                                    <tr>
                                                                        <td style="width: 95%; white-space: nowrap;" align="right">
                                                                            <asp:LinkButton ID="lnkClrFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                                                OnClientClick="return lnkBatch_OnClientClick(this);">
                                                                            </asp:LinkButton>
                                                                        </td>
                                                                        <td style="white-space: nowrap;" align="right">
                                                                            <asp:LinkButton ID="lnkShowFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"
                                                                                OnClientClick="return lnkBatch_OnClientClick(this);">
                                                                            </asp:LinkButton>
                                                                        </td>
                                                                        <td style="width: 20px" align="right">
                                                                            <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                                Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" OnClientClick="return lnkBatch_OnClientClick(this);" />
                                                                        </td>
                                                                    </tr>
                                                                </table>
                                                            </CommandItemTemplate>
                                                            <Columns>
                                                                <telerik:GridClientSelectColumn>
                                                                    <HeaderStyle Width="35px" HorizontalAlign="Center" />
                                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="35px" />
                                                                </telerik:GridClientSelectColumn>
                                                                <telerik:GridTemplateColumn HeaderText="" AllowFiltering="false" AllowSorting="false">
                                                                    <ItemTemplate>
                                                                        <asp:ImageButton ID="imgbtnAttach" runat="server" ImageUrl="~/Picture/paper_clip.png"
                                                                            Width="18px" Height="18px" />
                                                                    </ItemTemplate>
                                                                    <HeaderStyle Width="30px" />
                                                                    <ItemStyle Width="30px" HorizontalAlign="Center" VerticalAlign="Top" />
                                                                </telerik:GridTemplateColumn>
                                                                <telerik:GridBoundColumn DataField="grp_name" FilterControlAltText="Filter grp_name  column"
                                                                    HeaderText="School" SortExpression="grp_name" UniqueName="grp_name" AllowFiltering="true"
                                                                    FilterControlWidth="70%" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                                        Width="255px" />
                                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="255px" />
                                                                </telerik:GridBoundColumn>
                                                                <telerik:GridBoundColumn DataField="ins_carr_name" FilterControlAltText="Filter ins_carr_name  column"
                                                                    HeaderText="Carrier Name" SortExpression="ins_carr_name" UniqueName="ins_carr_name"
                                                                    FilterControlWidth="70%" AllowFiltering="true" CurrentFilterFunction="StartsWith"
                                                                    AutoPostBackOnFilter="true" FooterText="Total Amount" FooterStyle-Font-Bold="true"
                                                                    FooterStyle-HorizontalAlign="Right">
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                                        Width="290px" />
                                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="290px" />
                                                                </telerik:GridBoundColumn>
                                                                <telerik:GridBoundColumn DataField="amount" FilterControlAltText="Filter amount  column"
                                                                    FilterControlWidth="70%" AllowFiltering="true" CurrentFilterFunction="EqualTo"
                                                                    AutoPostBackOnFilter="true" HeaderText="Amount" SortExpression="amount" UniqueName="amount"
                                                                    DataFormatString="{0:n2}" FooterAggregateFormatString="{0:n2}" Aggregate="Sum"
                                                                    FooterStyle-HorizontalAlign="Right" FooterStyle-Font-Bold="true">
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                                        Width="120px" />
                                                                    <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="120px" />
                                                                </telerik:GridBoundColumn>
                                                                <telerik:GridTemplateColumn DataField="era_flag" FilterControlAltText="Filter era_flag column"
                                                                    HeaderText="ERA?" SortExpression="era_flag" UniqueName="era_flag" FilterControlWidth="35px"
                                                                    AllowFiltering="true" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                                    <ItemTemplate>
                                                                        <asp:CheckBox ID="cbEraFlag" runat="server" Width="30px" Checked='<%# If(Eval("era_flag") Is DBNull.Value, "True", IIF(Eval("era_flag")="Y","True","False")) %>'
                                                                            Enabled="false" />
                                                                    </ItemTemplate>
                                                                    <FilterTemplate>
                                                                        <telerik:RadComboBox ID="rcbRecERA" runat="server" Width="40px" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("era_flag").CurrentFilterValue %>'
                                                                            OnClientSelectedIndexChanged="rcbRecERA_OnClientSelectedIndexChanged" OnClientKeyPressing="OnClientKeyPressing"
                                                                            DropDownWidth="45px" Filter="StartsWith" MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true">
                                                                            <Items>
                                                                                <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                                                <telerik:RadComboBoxItem runat="server" Text="Yes " Value="Y" />
                                                                                <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                                                            </Items>
                                                                        </telerik:RadComboBox>
                                                                        <telerik:RadScriptBlock ID="rsbRecERA" runat="server">
                                                                            <script type="text/javascript">
                                                                                function rcbRecERA_OnClientSelectedIndexChanged(sender, args) {
                                                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                                    if (args.get_item().get_value() == "All")
                                                                                        tableView.filter("era_flag", args.get_item().get_value(), "NoFilter");
                                                                                    else
                                                                                        tableView.filter("era_flag", args.get_item().get_value(), "EqualTo");

                                                                                }
                                                                            </script>
                                                                        </telerik:RadScriptBlock>
                                                                    </FilterTemplate>
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                                        Width="70px" />
                                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="70px" />
                                                                </telerik:GridTemplateColumn>
                                                                <telerik:GridBoundColumn DataField="payment_type" FilterControlAltText="Filter payment_type  column"
                                                                    HeaderText="Type" SortExpression="payment_type" UniqueName="payment_type">
                                                                    <FilterTemplate>
                                                                        <telerik:RadComboBox ID="rcbRecPaymentType" runat="server" Width="100px" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("payment_type").CurrentFilterValue %>'
                                                                            OnClientSelectedIndexChanged="rcbRecPaymentType_OnClientSelectedIndexChanged"
                                                                            DropDownWidth="100px" OnClientKeyPressing="OnClientKeyPressing" Filter="StartsWith"
                                                                            MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true">
                                                                            <Items>
                                                                                <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                                                <telerik:RadComboBoxItem runat="server" Text="CHECK" Value="CHECK" />
                                                                                <telerik:RadComboBoxItem runat="server" Text="EFT" Value="EFT" />
                                                                                <telerik:RadComboBoxItem runat="server" Text="LOCKBOX" Value="LOCKBOX" />
                                                                                <telerik:RadComboBoxItem runat="server" Text="FORWARDED" Value="FORWARDED" />
                                                                                <telerik:RadComboBoxItem runat="server" Text="RETURNED" Value="RETURNED" />
                                                                                <telerik:RadComboBoxItem runat="server" Text="REFUND" Value="REFUND" />
                                                                                <telerik:RadComboBoxItem runat="server" Text="TRANSFER" Value="TRANSFER" />
                                                                                <telerik:RadComboBoxItem runat="server" Text="PATIENT" Value="PATIENT" />
                                                                                <telerik:RadComboBoxItem runat="server" Text="DOCTOR" Value="DOCTOR" />
                                                                                <telerik:RadComboBoxItem runat="server" Text="TRAINER" Value="TRAINER" />
                                                                                <telerik:RadComboBoxItem runat="server" Text="HEALTH" Value="HEALTH" />
                                                                                <telerik:RadComboBoxItem runat="server" Text="COUNSEL" Value="COUNSEL" />
                                                                                <telerik:RadComboBoxItem runat="server" Text="SCHOOL" Value="SCHOOL" />
                                                                                <telerik:RadComboBoxItem runat="server" Text="CREDITCARD" Value="CREDITCARD" />
                                                                            </Items>
                                                                        </telerik:RadComboBox>
                                                                        <telerik:RadScriptBlock ID="rsbPaymentType" runat="server">
                                                                            <script type="text/javascript">
                                                                                function rcbRecPaymentType_OnClientSelectedIndexChanged(sender, args) {
                                                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                                    if (args.get_item().get_value() == "All")
                                                                                        tableView.filter("payment_type", args.get_item().get_value(), "NoFilter");
                                                                                    else
                                                                                        tableView.filter("payment_type", args.get_item().get_value(), "EqualTo");

                                                                                }
                                                                            </script>
                                                                        </telerik:RadScriptBlock>
                                                                    </FilterTemplate>
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                                        Width="110px" />
                                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="110px" />
                                                                </telerik:GridBoundColumn>
                                                                <telerik:GridBoundColumn DataField="document_num" FilterControlAltText="Filter document_num  column"
                                                                    HeaderText="Doc Num" SortExpression="document_num" UniqueName="document_num"
                                                                    FilterControlWidth="70%" AllowFiltering="true" CurrentFilterFunction="StartsWith"
                                                                    AutoPostBackOnFilter="true">
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                                        Width="100px" />
                                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="100px" />
                                                                </telerik:GridBoundColumn>
                                                                <telerik:GridBoundColumn DataField="billing_memo" FilterControlAltText="Filter billing_memo  column"
                                                                    HeaderText="Memo" SortExpression="billing_memo" UniqueName="billing_memo" AllowFiltering="true"
                                                                    CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" FilterControlWidth="70%">
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                                        Width="330px" />
                                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="330px" />
                                                                </telerik:GridBoundColumn>
                                                                <telerik:GridBoundColumn DataField="grp_num" FilterControlAltText="Filter grp_num  column"
                                                                    FilterControlWidth="70%" HeaderText="Group Num" SortExpression="grp_num" UniqueName="grp_num"
                                                                    AllowFiltering="true" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                                        Width="100px" />
                                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="100px" />
                                                                </telerik:GridBoundColumn>
                                                                <telerik:GridBoundColumn DataField="ins_carr_address_1" FilterControlAltText="Filter ins_carr_address_1  column"
                                                                    AllowFiltering="true" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true"
                                                                    FilterControlWidth="70%" HeaderText="Carrier Address 1" SortExpression="ins_carr_address_1"
                                                                    UniqueName="ins_carr_address_1">
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                                        Width="250px" />
                                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="250px" />
                                                                </telerik:GridBoundColumn>
                                                                <telerik:GridBoundColumn DataField="ins_carr_address_2" FilterControlAltText="Filter ins_carr_address_2  column"
                                                                    AllowFiltering="true" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true"
                                                                    FilterControlWidth="70%" HeaderText="Carrier Address 2" SortExpression="ins_carr_address_2"
                                                                    UniqueName="ins_carr_address_2">
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                                        Width="170px" />
                                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="170px" />
                                                                </telerik:GridBoundColumn>
                                                                <telerik:GridBoundColumn DataField="ins_carr_city" FilterControlAltText="Filter ins_carr_city  column"
                                                                    AllowFiltering="true" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true"
                                                                    FilterControlWidth="70%" HeaderText="Carrier City" SortExpression="ins_carr_city"
                                                                    UniqueName="ins_carr_city">
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                                        Width="140px" />
                                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="140px" />
                                                                </telerik:GridBoundColumn>
                                                                <telerik:GridBoundColumn DataField="ins_carr_state" FilterControlAltText="Filter ins_carr_state  column"
                                                                    AllowFiltering="true" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true"
                                                                    FilterControlWidth="65%" HeaderText="Carrier State" SortExpression="ins_carr_state"
                                                                    UniqueName="ins_carr_state">
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                                        Width="80px" />
                                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="80px" />
                                                                </telerik:GridBoundColumn>
                                                                <telerik:GridBoundColumn DataField="ins_carr_zip" FilterControlAltText="Filter ins_carr_zip  column"
                                                                    AllowFiltering="true" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true"
                                                                    FilterControlWidth="60%" HeaderText="Carrier Zip" SortExpression="ins_carr_zip"
                                                                    UniqueName="ins_carr_zip">
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                                        Width="100px" />
                                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="100px" />
                                                                </telerik:GridBoundColumn>
                                                            </Columns>
                                                        </MasterTableView>
                                                    </telerik:RadGrid>
                                                    <asp:SqlDataSource ID="sdsBatchUnknownPymt" runat="server" ProviderName="System.Data.OracleClient">
                                                    </asp:SqlDataSource>
                                                </td>
                                            </tr>
                                        </table>
                                        <table>
                                            <tr>
                                                <td valign="top" width="70px">
                                                    <asp:Label ID="lblBatchName" runat="server" Text="Batch Name"></asp:Label>
                                                </td>
                                                <td valign="top">
                                                    <telerik:RadTextBox ID="rtbBatchName" runat="server" Width="300px" MaxLength="60"
                                                        TabIndex="3" Style="text-transform: uppercase" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                    </telerik:RadTextBox>
                                                    <asp:Label ID="lblBatchErr" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                    <br />
                                                    <asp:RequiredFieldValidator ID="rfvBatchName" runat="server" ControlToValidate="rtbBatchName"
                                                        ErrorMessage="Please enter Batch Name" Display="Dynamic" ForeColor="Red" ValidationGroup="vgBatchName"></asp:RequiredFieldValidator>
                                                </td>
                                                <td valign="top">
                                                    <asp:Label ID="lblAttention" runat="server" Text="Attention"></asp:Label>
                                                </td>
                                                <td valign="top" width="310px">
                                                    <telerik:RadTextBox ID="rtbAttention" runat="server" Width="355px" MaxLength="255"
                                                        TabIndex="4" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                    </telerik:RadTextBox>
                                                </td>
                                            </tr>
                                        </table>
                                        <table>
                                            <tr>
                                                <td valign="top" width="70px">
                                                    <asp:Label ID="lblPayeeName" runat="server" Text="Payee"></asp:Label>
                                                </td>
                                                <td valign="top">
                                                    <telerik:RadTextBox ID="rtbPayeeName" runat="server" Width="728px" MaxLength="400"
                                                        TabIndex="5" Style="text-transform: uppercase;" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                    </telerik:RadTextBox>
                                                    <asp:Label ID="lblPayeeNameErr" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                    <br />
                                                    <asp:RequiredFieldValidator ID="rfvPayeeName" runat="server" ControlToValidate="rtbPayeeName"
                                                        ErrorMessage="Please enter Payee" Display="Dynamic" ForeColor="Red" ValidationGroup="vgBatchName"></asp:RequiredFieldValidator>
                                                </td>
                                            </tr>
                                        </table>
                                        <table>
                                            <tr>
                                                <td valign="top" width="70px">
                                                    <asp:Label ID="lblMemo" runat="server" Text="Memo"></asp:Label>
                                                </td>
                                                <td valign="top">
                                                    <telerik:RadTextBox ID="rtbMemo" runat="server" Width="728px" MaxLength="4000" TextMode="MultiLine"
                                                        TabIndex="6">
                                                    </telerik:RadTextBox>
                                                </td>
                                            </tr>
                                        </table>
                                        <fieldset style="width: 795px">
                                            <legend>
                                                <asp:Label ID="lblMailAddtit" runat="server" Text="Mailing Address"></asp:Label>
                                            </legend>
                                            <table>
                                                <tr>
                                                    <td valign="top" width="63px">
                                                        <asp:Label ID="lblAddress1" runat="server" Text="Address 1"></asp:Label>
                                                    </td>
                                                    <td valign="top">
                                                        <telerik:RadTextBox ID="rtbAddress1" runat="server" Width="355px" MaxLength="60"
                                                            TabIndex="7" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                        </telerik:RadTextBox>
                                                    </td>
                                                    <td valign="top">
                                                        <asp:Label ID="lblAddress2" runat="server" Text="Address 2"></asp:Label>
                                                    </td>
                                                    <td valign="top">
                                                        <telerik:RadTextBox ID="rtbAddress2" runat="server" Width="300px" MaxLength="60"
                                                            TabIndex="8" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                        </telerik:RadTextBox>
                                                    </td>
                                                </tr>
                                            </table>
                                            <table>
                                                <tr>
                                                    <td valign="top" width="63px">
                                                        <asp:Label ID="lblCity" runat="server" Text="City"></asp:Label>
                                                    </td>
                                                    <td valign="top">
                                                        <telerik:RadTextBox ID="rtbCity" runat="server" Width="165px" MaxLength="30" TabIndex="9"
                                                            ClientEvents-OnKeyPress="RestrictEnterKey">
                                                        </telerik:RadTextBox>
                                                    </td>
                                                    <td valign="top">
                                                        <asp:Label ID="lblState" runat="server" Text="State"></asp:Label>
                                                    </td>
                                                    <td valign="top">
                                                        <telerik:RadTextBox ID="rtbState" runat="server" Width="35px" MaxLength="2" TabIndex="10"
                                                            ClientEvents-OnKeyPress="RestrictEnterKey">
                                                        </telerik:RadTextBox>
                                                    </td>
                                                    <td valign="top">
                                                        <asp:Label ID="lblZip" runat="server" Text="Zip"></asp:Label>
                                                    </td>
                                                    <td valign="top">
                                                        <telerik:RadTextBox ID="rtbZip" runat="server" Width="92px" MaxLength="10" TabIndex="11"
                                                            ClientEvents-OnKeyPress="RestrictEnterKey">
                                                        </telerik:RadTextBox>
                                                    </td>
                                                </tr>
                                            </table>
                                        </fieldset>
                                        <table>
                                            <tr>
                                                <td width="370px">
                                                </td>
                                                <td valign="top" align="left">
                                                    <telerik:RadButton ID="rbCreateBatch" runat="server" Text="Create Batch" TabIndex="12"
                                                        ValidationGroup="vgBatchName" OnClientClicking="rbCreateBatch_OnClientClicking">
                                                    </telerik:RadButton>
                                                </td>
                                            </tr>
                                        </table>
                                    </td>
                                </tr>
                            </table>
                        </telerik:RadPageView>
                        <telerik:RadPageView ID="rpvQuery" runat="server" Width="100%">
                            <table id="tblQuery" runat="server">
                                <tr>
                                    <td>
                                        <fieldset style="width: 800px">
                                            <legend>
                                                <asp:Label ID="lblBatchInfo" runat="server" Text="Batch/Check Info"></asp:Label></legend>
                                            <table>
                                                <tr>
                                                    <td valign="top">
                                                        <asp:ImageButton ID="ibSearchBatch" runat="server" ImageUrl="~/Picture/FindImage.jpg"
                                                            Width="18px" Height="18px" OnClientClick="return ibSearchBatch_OnClientClick(this);" />
                                                    </td>
                                                    <td valign="top" width="85px">
                                                        <asp:Label ID="lblBatchNo" runat="server" Text="Batch #"></asp:Label>
                                                    </td>
                                                    <td valign="top" width="95px">
                                                        <telerik:RadTextBox ID="rtbBatchNo" runat="server" Width="90px" ReadOnly="true" Style="text-align: right;"
                                                            ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                                        </telerik:RadTextBox>
                                                    </td>
                                                    <td valign="top" width="78px">
                                                        <asp:Label ID="lblBatch" runat="server" Text="Batch Name"></asp:Label>
                                                    </td>
                                                    <td valign="top">
                                                        <telerik:RadTextBox ID="rtbBatch" runat="server" ReadOnly="true" Width="375px" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                            onkeydown="PreventBackSpaceTemp(this, event);">
                                                        </telerik:RadTextBox>
                                                    </td>
                                                </tr>
                                            </table>
                                            <table>
                                                <tr>
                                                    <td width="18px">
                                                    </td>
                                                    <td valign="top" width="85px">
                                                        <asp:Label ID="lblBatDate" runat="server" Text="Batch Date"></asp:Label>
                                                    </td>
                                                    <td valign="top" width="95px">
                                                        <telerik:RadTextBox ID="rtbBatDate" runat="server" Width="90px" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                            onkeydown="PreventBackSpaceTemp(this, event);" ReadOnly="true">
                                                        </telerik:RadTextBox>
                                                    </td>
                                                    <td valign="top" width="78px">
                                                        <asp:Label ID="lblBatCreatedBy" runat="server" Text="Created By"></asp:Label>
                                                    </td>
                                                    <td valign="top" width="165px">
                                                        <telerik:RadTextBox ID="rtbBatCreatedBy" runat="server" Width="150px" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                            onkeydown="PreventBackSpaceTemp(this, event);" ReadOnly="true">
                                                        </telerik:RadTextBox>
                                                    </td>
                                                    <td valign="top">
                                                        <asp:Label ID="lblStatus" runat="server" Text="Status"></asp:Label>
                                                    </td>
                                                    <td valign="top">
                                                        <telerik:RadTextBox ID="rtbStatus" runat="server" ReadOnly="true" Width="50px" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                            onkeydown="PreventBackSpaceTemp(this, event);">
                                                        </telerik:RadTextBox>
                                                    </td>
                                                </tr>
                                            </table>
                                            <table>
                                                <tr>
                                                    <td width="18px">
                                                    </td>
                                                    <td valign="top" width="85px">
                                                        <asp:Label ID="lblChkNo" runat="server" Text="Check Number"></asp:Label>
                                                    </td>
                                                    <td valign="top" width="160px">
                                                        <telerik:RadTextBox ID="rtbChkNo" runat="server" MaxLength="20" TabIndex="11" Style="text-transform: uppercase;"
                                                            Width="150px" ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                                        </telerik:RadTextBox>
                                                        <asp:Label ID="lblEChkNo" runat="server" SkinID="NoBold" Style="display: none;"></asp:Label>
                                                        <asp:Label ID="lblChkNoErr" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                        <br />
                                                        <asp:RequiredFieldValidator ID="rfvChkNo" runat="server" ControlToValidate="rtbChkNo"
                                                            ErrorMessage="Please enter Check Num" Display="Dynamic" ForeColor="Red" ValidationGroup="vgPaid"></asp:RequiredFieldValidator>
                                                    </td>
                                                    <td valign="top" width="65px">
                                                        <asp:Label ID="lblChkDate" runat="server" Text="Check Date"></asp:Label>
                                                    </td>
                                                    <td valign="top" width="110px">
                                                        <telerik:RadDatePicker ID="rdpChkDate" runat="server" Width="100px">
                                                            <DateInput ID="diChkDate" runat="server" DateFormat="MM-dd-yyyy" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                                onkeydown="PreventBackSpaceTemp(this, event);" TabIndex="12">
                                                            </DateInput>
                                                        </telerik:RadDatePicker>
                                                        <asp:Label ID="lblChkDateErr" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                        <br />
                                                        <asp:RequiredFieldValidator ID="rfvChkDate" runat="server" ControlToValidate="rdpChkDate"
                                                            ErrorMessage="Please select Check Date" Display="Dynamic" ForeColor="Red" ValidationGroup="vgPaid"></asp:RequiredFieldValidator>
                                                    </td>
                                                    <td>
                                                    </td>
                                                    <td valign="top">
                                                        <asp:Label ID="lblChkAmt" runat="server" Text="Check Amount"></asp:Label>
                                                    </td>
                                                    <td valign="top">
                                                        <telerik:RadNumericTextBox ID="rntbChkAmt" NumberFormat-DecimalDigits="2" runat="server"
                                                            TabIndex="13" MaxLength="13" EnabledStyle-HorizontalAlign="Right" Width="120px"
                                                            ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                                        </telerik:RadNumericTextBox>
                                                        <asp:Label ID="lblChkAmtErr" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                        <br />
                                                        <asp:RequiredFieldValidator ID="rfvChkAmt" runat="server" ControlToValidate="rntbChkAmt"
                                                            ErrorMessage="Please enter <br/>Check Amount" Display="Dynamic" ForeColor="Red"
                                                            ValidationGroup="vgPaid"></asp:RequiredFieldValidator>
                                                    </td>
                                                    <td valign="top" id="tdPaid" runat="server">
                                                        <telerik:RadButton ID="rbPaid" runat="server" Text="Mark as Paid" ValidationGroup="vgPaid"
                                                            Width="80px" TabIndex="14" OnClientClicking="rbPaid_OnClientClicking">
                                                        </telerik:RadButton>
                                                    </td>
                                                    <td valign="top" id="tdPrint" runat="server">
                                                        <telerik:RadButton ID="rbPrint" runat="server" Text="Print" TabIndex="15">
                                                        </telerik:RadButton>
                                                    </td>
                                                </tr>
                                            </table>
                                        </fieldset>
                                        <fieldset style="width: 800px">
                                            <legend>
                                                <asp:Label ID="lblPayeeInfo" runat="server" Text="Payee Info"></asp:Label>
                                            </legend>
                                            <table>
                                                <tr>
                                                    <td valign="top">
                                                        <asp:Label ID="lblPayee" runat="server" Text="Payee: "></asp:Label>
                                                    </td>
                                                    <td valign="top">
                                                        <telerik:RadTextBox ID="rtbQPayee" runat="server" ReadOnly="true" Width="700px" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                            onkeydown="PreventBackSpaceTemp(this, event);">
                                                        </telerik:RadTextBox>
                                                    </td>
                                                </tr>
                                                <tr>
                                                    <td valign="top">
                                                        <asp:Label ID="lblQAttention" runat="server" Text="Attention: "></asp:Label>
                                                    </td>
                                                    <td valign="top">
                                                        <telerik:RadTextBox ID="rtbQAttention" runat="server" ReadOnly="true" Width="700px"
                                                            ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                                        </telerik:RadTextBox>
                                                    </td>
                                                </tr>
                                                <tr>
                                                    <td valign="top">
                                                        <asp:Label ID="lblQMemo" runat="server" Text="Memo: ">
                                                        </asp:Label>
                                                    </td>
                                                    <td valign="top">
                                                        <telerik:RadTextBox ID="rtbQMemo" runat="server" ReadOnly="true" Width="700px" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                            onkeydown="PreventBackSpaceTemp(this, event);" TextMode="MultiLine">
                                                        </telerik:RadTextBox>
                                                    </td>
                                                </tr>
                                                <tr>
                                                    <td valign="top" style="white-space: nowrap;">
                                                        <asp:Label ID="lblQAddress" runat="server" Text="Mailing Address: "></asp:Label>
                                                    </td>
                                                    <td valign="top">
                                                        <telerik:RadTextBox ID="rtbQAddress" runat="server" ReadOnly="true" Width="700px"
                                                            ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                                        </telerik:RadTextBox>
                                                    </td>
                                                </tr>
                                            </table>
                                        </fieldset>
                                        <table width="100%" style="table-layout: fixed;">
                                            <tr>
                                                <td>
                                                    <telerik:RadGrid ID="rgBatchReceipts" runat="server" CellSpacing="-1" GridLines="None"
                                                        ShowFooter="true" GroupingSettings-CaseSensitive="false" AllowFilteringByColumn="false"
                                                        AllowSorting="true" Width="100%" AllowAutomaticInserts="false" AllowAutomaticDeletes="false"
                                                        AllowAutomaticUpdates="False">
                                                        <ClientSettings Selecting-AllowRowSelect="true">
                                                            <ClientEvents OnGridCreated="rgBatchReceipts_OnGridCreated" />
                                                            <Scrolling AllowScroll="true" UseStaticHeaders="true" FrozenColumnsCount="2" />
                                                        </ClientSettings>
                                                        <MasterTableView AutoGenerateColumns="False" DataKeyNames="pm_rec_id" ClientDataKeyNames="pm_rec_id,amount,grp_num"
                                                            CommandItemDisplay="top" AllowMultiColumnSorting="true">
                                                            <CommandItemSettings AddNewRecordText="" ShowAddNewRecordButton="false" ShowCancelChangesButton="true"
                                                                ShowSaveChangesButton="true" />
                                                            <CommandItemTemplate>
                                                                <table id="tblUnknownReceipts" runat="server" width="100%">
                                                                    <tr>
                                                                        <td style="width: 95%; white-space: nowrap;" align="right">
                                                                            <asp:LinkButton ID="lnkClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                                                            </asp:LinkButton>
                                                                        </td>
                                                                        <td style="white-space: nowrap;" align="right">
                                                                            <asp:LinkButton ID="lnkShowHideFilter" runat="server" Text="Show Filter" CommandName="ShowFilter">
                                                                            </asp:LinkButton>
                                                                        </td>
                                                                        <td style="width: 20px" align="right">
                                                                            <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                                Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                                                        </td>
                                                                    </tr>
                                                                </table>
                                                            </CommandItemTemplate>
                                                            <Columns>
                                                                <telerik:GridTemplateColumn HeaderText="" AllowFiltering="false" AllowSorting="false">
                                                                    <ItemTemplate>
                                                                        <asp:ImageButton ID="imgbtnQueryAttach" runat="server" ImageUrl="~/Picture/paper_clip.png"
                                                                            Width="18px" Height="18px" />
                                                                    </ItemTemplate>
                                                                    <HeaderStyle Width="30px" />
                                                                    <ItemStyle Width="30px" HorizontalAlign="Center" VerticalAlign="Top" />
                                                                </telerik:GridTemplateColumn>
                                                                <telerik:GridBoundColumn DataField="grp_name" FilterControlAltText="Filter grp_name  column"
                                                                    HeaderText="School" SortExpression="grp_name" UniqueName="grp_name" AllowFiltering="true"
                                                                    FilterControlWidth="70%" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                                        Width="255px" />
                                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="255px" />
                                                                </telerik:GridBoundColumn>
                                                                <telerik:GridBoundColumn DataField="ins_carr_name" FilterControlAltText="Filter ins_carr_name  column"
                                                                    HeaderText="Carrier Name" SortExpression="ins_carr_name" UniqueName="ins_carr_name"
                                                                    FilterControlWidth="70%" AllowFiltering="true" CurrentFilterFunction="StartsWith"
                                                                    AutoPostBackOnFilter="true" FooterText="Total Amount" FooterStyle-HorizontalAlign="Right"
                                                                    FooterStyle-Font-Bold="true">
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                                        Width="290px" />
                                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="290px" />
                                                                </telerik:GridBoundColumn>
                                                                <telerik:GridBoundColumn DataField="amount" FilterControlAltText="Filter amount  column"
                                                                    FilterControlWidth="70%" AllowFiltering="true" CurrentFilterFunction="EqualTo"
                                                                    FooterAggregateFormatString="{0:n2}" Aggregate="Sum" AutoPostBackOnFilter="true"
                                                                    HeaderText="Amount" SortExpression="amount" UniqueName="amount" DataFormatString="{0:n2}">
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                                        Width="120px" />
                                                                    <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="120px" />
                                                                    <FooterStyle HorizontalAlign="Right" Font-Bold="true" />
                                                                </telerik:GridBoundColumn>
                                                                <telerik:GridTemplateColumn DataField="era_flag" FilterControlAltText="Filter era_flag column"
                                                                    HeaderText="ERA?" SortExpression="era_flag" UniqueName="era_flag" FilterControlWidth="35px"
                                                                    AllowFiltering="true" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                                    <ItemTemplate>
                                                                        <asp:CheckBox ID="cbEraFlag" runat="server" Width="30px" Checked='<%# If(Eval("era_flag") Is DBNull.Value, "True", IIF(Eval("era_flag")="Y","True","False")) %>'
                                                                            Enabled="false" />
                                                                    </ItemTemplate>
                                                                    <FilterTemplate>
                                                                        <telerik:RadComboBox ID="rcbRecERA" runat="server" Width="40px" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("era_flag").CurrentFilterValue %>'
                                                                            OnClientSelectedIndexChanged="rcbRecERA_OnClientSelectedIndexChanged" OnClientKeyPressing="OnClientKeyPressing"
                                                                            DropDownWidth="45px" Filter="StartsWith" MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true">
                                                                            <Items>
                                                                                <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                                                <telerik:RadComboBoxItem runat="server" Text="Yes " Value="Y" />
                                                                                <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                                                            </Items>
                                                                        </telerik:RadComboBox>
                                                                        <telerik:RadScriptBlock ID="rsbRecERA" runat="server">
                                                                            <script type="text/javascript">
                                                                                function rcbRecERA_OnClientSelectedIndexChanged(sender, args) {
                                                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                                    if (args.get_item().get_value() == "All")
                                                                                        tableView.filter("era_flag", args.get_item().get_value(), "NoFilter");
                                                                                    else
                                                                                        tableView.filter("era_flag", args.get_item().get_value(), "EqualTo");

                                                                                }
                                                                            </script>
                                                                        </telerik:RadScriptBlock>
                                                                    </FilterTemplate>
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                                        Width="70px" />
                                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="70px" />
                                                                </telerik:GridTemplateColumn>
                                                                <telerik:GridBoundColumn DataField="payment_type" FilterControlAltText="Filter payment_type  column"
                                                                    HeaderText="Type" SortExpression="payment_type" UniqueName="payment_type">
                                                                    <FilterTemplate>
                                                                        <telerik:RadComboBox ID="rcbRecPaymentType" runat="server" Width="100px" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("payment_type").CurrentFilterValue %>'
                                                                            OnClientSelectedIndexChanged="rcbRecPaymentType_OnClientSelectedIndexChanged"
                                                                            DropDownWidth="100px" OnClientKeyPressing="OnClientKeyPressing" Filter="StartsWith"
                                                                            MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true">
                                                                            <Items>
                                                                                <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                                                <telerik:RadComboBoxItem runat="server" Text="CHECK" Value="CHECK" />
                                                                                <telerik:RadComboBoxItem runat="server" Text="EFT" Value="EFT" />
                                                                                <telerik:RadComboBoxItem runat="server" Text="LOCKBOX" Value="LOCKBOX" />
                                                                                <telerik:RadComboBoxItem runat="server" Text="FORWARDED" Value="FORWARDED" />
                                                                                <telerik:RadComboBoxItem runat="server" Text="RETURNED" Value="RETURNED" />
                                                                                <telerik:RadComboBoxItem runat="server" Text="REFUND" Value="REFUND" />
                                                                                <telerik:RadComboBoxItem runat="server" Text="TRANSFER" Value="TRANSFER" />
                                                                                <telerik:RadComboBoxItem runat="server" Text="PATIENT" Value="PATIENT" />
                                                                                <telerik:RadComboBoxItem runat="server" Text="DOCTOR" Value="DOCTOR" />
                                                                                <telerik:RadComboBoxItem runat="server" Text="TRAINER" Value="TRAINER" />
                                                                                <telerik:RadComboBoxItem runat="server" Text="HEALTH" Value="HEALTH" />
                                                                                <telerik:RadComboBoxItem runat="server" Text="COUNSEL" Value="COUNSEL" />
                                                                                <telerik:RadComboBoxItem runat="server" Text="SCHOOL" Value="SCHOOL" />
                                                                                <telerik:RadComboBoxItem runat="server" Text="CREDITCARD" Value="CREDITCARD" />
                                                                            </Items>
                                                                        </telerik:RadComboBox>
                                                                        <telerik:RadScriptBlock ID="rsbPaymentType" runat="server">
                                                                            <script type="text/javascript">
                                                                                function rcbRecPaymentType_OnClientSelectedIndexChanged(sender, args) {
                                                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                                    if (args.get_item().get_value() == "All")
                                                                                        tableView.filter("payment_type", args.get_item().get_value(), "NoFilter");
                                                                                    else
                                                                                        tableView.filter("payment_type", args.get_item().get_value(), "EqualTo");

                                                                                }
                                                                            </script>
                                                                        </telerik:RadScriptBlock>
                                                                    </FilterTemplate>
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                                        Width="110px" />
                                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="110px" />
                                                                </telerik:GridBoundColumn>
                                                                <telerik:GridBoundColumn DataField="document_num" FilterControlAltText="Filter document_num  column"
                                                                    HeaderText="Doc Num" SortExpression="document_num" UniqueName="document_num"
                                                                    FilterControlWidth="70%" AllowFiltering="true" CurrentFilterFunction="StartsWith"
                                                                    AutoPostBackOnFilter="true">
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                                        Width="100px" />
                                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="100px" />
                                                                </telerik:GridBoundColumn>
                                                                <telerik:GridBoundColumn DataField="billing_memo" FilterControlAltText="Filter billing_memo  column"
                                                                    HeaderText="Memo" SortExpression="billing_memo" UniqueName="billing_memo" AllowFiltering="true"
                                                                    CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" FilterControlWidth="70%">
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                                        Width="330px" />
                                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="330px" />
                                                                </telerik:GridBoundColumn>
                                                                <telerik:GridBoundColumn DataField="grp_num" FilterControlAltText="Filter grp_num  column"
                                                                    FilterControlWidth="70%" HeaderText="Group Num" SortExpression="grp_num" UniqueName="grp_num"
                                                                    AllowFiltering="true" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                                        Width="100px" />
                                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="100px" />
                                                                </telerik:GridBoundColumn>
                                                                <telerik:GridBoundColumn DataField="ins_carr_address_1" FilterControlAltText="Filter ins_carr_address_1  column"
                                                                    AllowFiltering="true" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true"
                                                                    FilterControlWidth="70%" HeaderText="Carrier Address 1" SortExpression="ins_carr_address_1"
                                                                    UniqueName="ins_carr_address_1">
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                                        Width="250px" />
                                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="250px" />
                                                                </telerik:GridBoundColumn>
                                                                <telerik:GridBoundColumn DataField="ins_carr_address_2" FilterControlAltText="Filter ins_carr_address_2  column"
                                                                    AllowFiltering="true" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true"
                                                                    FilterControlWidth="70%" HeaderText="Carrier Address 2" SortExpression="ins_carr_address_2"
                                                                    UniqueName="ins_carr_address_2">
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                                        Width="170px" />
                                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="170px" />
                                                                </telerik:GridBoundColumn>
                                                                <telerik:GridBoundColumn DataField="ins_carr_city" FilterControlAltText="Filter ins_carr_city  column"
                                                                    AllowFiltering="true" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true"
                                                                    FilterControlWidth="70%" HeaderText="Carrier City" SortExpression="ins_carr_city"
                                                                    UniqueName="ins_carr_city">
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                                        Width="140px" />
                                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="140px" />
                                                                </telerik:GridBoundColumn>
                                                                <telerik:GridBoundColumn DataField="ins_carr_state" FilterControlAltText="Filter ins_carr_state  column"
                                                                    AllowFiltering="true" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true"
                                                                    FilterControlWidth="65%" HeaderText="Carrier State" SortExpression="ins_carr_state"
                                                                    UniqueName="ins_carr_state">
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                                        Width="80px" />
                                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="80px" />
                                                                </telerik:GridBoundColumn>
                                                                <telerik:GridBoundColumn DataField="ins_carr_zip" FilterControlAltText="Filter ins_carr_zip  column"
                                                                    AllowFiltering="true" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true"
                                                                    FilterControlWidth="60%" HeaderText="Carrier Zip" SortExpression="ins_carr_zip"
                                                                    UniqueName="ins_carr_zip">
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                                        Width="100px" />
                                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="100px" />
                                                                </telerik:GridBoundColumn>
                                                            </Columns>
                                                        </MasterTableView>
                                                    </telerik:RadGrid>
                                                    <asp:SqlDataSource ID="sdsRecQuery" runat="server" ProviderName="System.Data.OracleClient">
                                                    </asp:SqlDataSource>
                                                </td>
                                            </tr>
                                        </table>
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
                                                            <telerik:RadGrid ID="rgDownloadFile" runat="server" AutoGenerateColumns="false" Width="410px">
                                                                <HeaderStyle Font-Bold="true" HorizontalAlign="Center" />
                                                                <ClientSettings>
                                                                    <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                                                </ClientSettings>
                                                                <MasterTableView DataKeyNames="FileName">
                                                                    <Columns>
                                                                        <telerik:GridTemplateColumn HeaderText="File Name">
                                                                            <ItemTemplate>
                                                                                <asp:LinkButton ID="lnkFileName" runat="server" ForeColor="Blue" Text='<%# Eval("FileName")%>'
                                                                                    CommandName="ViewAttach"></asp:LinkButton>
                                                                            </ItemTemplate>
                                                                            <ItemStyle Width="350px" />
                                                                            <HeaderStyle Width="350px" />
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
                        </telerik:RadPageView>
                    </telerik:RadMultiPage>
                </td>
            </tr>
        </table>
        <asp:HiddenField ID="hfGrpID" runat="server" />
        <asp:HiddenField ID="hfRecBchID" runat="server" />
        <asp:HiddenField ID="hfStatus" runat="server" />
        <asp:Button ID="btnReceipts" runat="server" Style="display: none;" />
        <telerik:RadWindow runat="server" ID="rwBatch" Title="Select Batches" VisibleStatusbar="false"
            Width="800px" Height="400px" Modal="true" EnableShadow="true" Opacity="100" Behaviors="Move,Close, Resize"
            KeepInScreenBounds="true" OnClientShow="rwBatch_OnClientPageLoad">
            <ContentTemplate>
                <table id="tblBatches" runat="server">
                    <tr>
                        <td>
                            <table>
                                <tr>
                                    <td valign="top" width="50px">
                                        <asp:Label ID="lblBatchWNo" runat="server" Text="Batch #"></asp:Label>
                                    </td>
                                    <td valign="top" width="100px">
                                        <telerik:RadTextBox ID="rtbWBatchNo" runat="server" TabIndex="1" Width="100px" ClientEvents-OnKeyPress="RestrictEnterKey"
                                            onkeydown="PreventBackSpaceTemp(this, event);">
                                        </telerik:RadTextBox>
                                    </td>
                                    <td valign="top" width="80px">
                                        <asp:Label ID="lblWBatchName" runat="server" Text=" Batch Name"></asp:Label>
                                    </td>
                                    <td valign="top">
                                        <telerik:RadTextBox ID="rtbWBatchName" runat="server" TabIndex="2" Width="330px"
                                            ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                        </telerik:RadTextBox>
                                    </td>
                                </tr>
                            </table>
                            <table>
                                <tr>
                                    <td valign="top" width="50px">
                                        <asp:Label ID="lblBatStatus" runat="server" Text="Status">
                                        </asp:Label>
                                    </td>
                                    <td valign="top" width="100px">
                                        <telerik:RadComboBox ID="rcbStatus" runat="server" Filter="StartsWith" TabIndex="3"
                                            MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true" OnClientKeyPressing="OnClientKeyPressing"
                                            Width="80px">
                                            <Items>
                                                <telerik:RadComboBoxItem Text="NEW" Value="NEW" Selected="true" />
                                                <telerik:RadComboBoxItem Text="PAID" Value="PAID" />
                                                <telerik:RadComboBoxItem Text="ALL" Value="ALL" />
                                            </Items>
                                        </telerik:RadComboBox>
                                    </td>
                                    <td valign="top" width="80px">
                                        <asp:Label ID="lblBatchDate" runat="server" Text="Batch Date"></asp:Label>
                                    </td>
                                    <td valign="top">
                                        <telerik:RadDatePicker ID="rdpBatchDate" runat="server" Width="100px">
                                            <DateInput ID="diBatchDate" runat="server" DateFormat="MM-dd-yyyy" TabIndex="4" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                onkeydown="PreventBackSpaceTemp(this, event);">
                                            </DateInput>
                                        </telerik:RadDatePicker>
                                    </td>
                                    <td valign="top">
                                        <asp:Label ID="lblCreatedBy" runat="server" Text="Created By"></asp:Label>
                                    </td>
                                    <td valign="top">
                                        <telerik:RadTextBox ID="rtbCreatedBy" runat="server" TabIndex="5" MaxLength="30"
                                            Style="text-transform: uppercase;" ClientEvents-OnKeyPress="RestrictEnterKey"
                                            onkeydown="PreventBackSpaceTemp(this, event);">
                                        </telerik:RadTextBox>
                                    </td>
                                </tr>
                            </table>
                            <table>
                                <tr>
                                    <td width="300px">
                                    </td>
                                    <td colspan="3" valign="top">
                                        <telerik:RadButton ID="rbFind" runat="server" Text="Find" OnClientClicked="rbFind_OnClientClicked"
                                            ToolTip="Find Batches" TabIndex="6" AutoPostBack="false">
                                        </telerik:RadButton>
                                    </td>
                                </tr>
                            </table>
                            <table>
                                <tr>
                                    <td colspan="2">
                                        <telerik:RadGrid ID="rgBatches" runat="server" CellSpacing="-1" GridLines="None"
                                            PageSize="100" GroupPanelPosition="Top" ResolvedRenderMode="Classic">
                                            <ClientSettings Selecting-AllowRowSelect="true">
                                                <Resizing AllowColumnResize="true" AllowResizeToFit="true" ResizeGridOnColumnResize="true" />
                                                <ClientEvents OnRowSelected="rgBatches_OnRowSelected" OnGridCreated="rgBatches_OnGridCreated"
                                                    OnCommand="function(){}" />
                                                <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                            </ClientSettings>
                                            <MasterTableView AutoGenerateColumns="False" ClientDataKeyNames="PMFwdRecBchID,BatchName,Status,ChkNo,ChkDate,ChkAmt,Payee,Attention,Memo,Address,CreationDate,CreatedBy">
                                                <NoRecordsTemplate>
                                                    <center>
                                                        No Receipt records to display.</center>
                                                </NoRecordsTemplate>
                                                <Columns>
                                                    <telerik:GridClientSelectColumn>
                                                        <HeaderStyle HorizontalAlign="center" Width="30px" />
                                                        <ItemStyle HorizontalAlign="Center" Width="30px" />
                                                    </telerik:GridClientSelectColumn>
                                                    <telerik:GridBoundColumn DataField="PMFwdRecBchID" FilterControlAltText="Filter PMFwdRecBchID column"
                                                        HeaderText="Batch #" SortExpression="PMFwdRecBchID" UniqueName="PMFwdRecBchID">
                                                        <HeaderStyle Font-Bold="true" HorizontalAlign="Center" Wrap="false" />
                                                        <ItemStyle HorizontalAlign="Right" VerticalAlign="top" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="CreationDate" FilterControlAltText="Filter CreationDate column"
                                                        HeaderText="Batch Date" SortExpression="CreationDate" UniqueName="CreationDate"
                                                        DataFormatString="{0:MM-dd-yyyy}">
                                                        <HeaderStyle Font-Bold="true" HorizontalAlign="Center" />
                                                        <ItemStyle HorizontalAlign="center" VerticalAlign="top" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="CreatedBy" FilterControlAltText="Filter CreatedBy column"
                                                        HeaderText="Created By" SortExpression="CreatedBy" UniqueName="CreatedBy">
                                                        <HeaderStyle Font-Bold="true" HorizontalAlign="Center" Wrap="false" />
                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="top" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="BatchName" FilterControlAltText="Filter BatchName column"
                                                        HeaderText="Batch Name" SortExpression="BatchName" UniqueName="BatchName">
                                                        <HeaderStyle Font-Bold="true" HorizontalAlign="Center" Wrap="false" />
                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="top" Wrap="false" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="ChkNo" FilterControlAltText="Filter ChkNo column"
                                                        HeaderText="Check Num" SortExpression="ChkNo" UniqueName="ChkNo">
                                                        <HeaderStyle Font-Bold="true" HorizontalAlign="Center" Wrap="false" />
                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="top" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="ChkDate" FilterControlAltText="Filter ChkDate column"
                                                        HeaderText="Check Date" SortExpression="ChkDate" UniqueName="ChkDate" DataFormatString="{0:MM-dd-yyyy}">
                                                        <HeaderStyle Font-Bold="true" HorizontalAlign="Center" Wrap="false" />
                                                        <ItemStyle HorizontalAlign="center" VerticalAlign="top" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="ChkAmt" FilterControlAltText="Filter ChkAmt column"
                                                        HeaderText="Check Amount" SortExpression="ChkAmt" UniqueName="ChkAmt">
                                                        <HeaderStyle Font-Bold="true" HorizontalAlign="Center" Wrap="false" />
                                                        <ItemStyle HorizontalAlign="Right" VerticalAlign="top" />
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
        <UC:ucVWAttachments ID="ucVWAttachments" runat="server" />
    </div>
    </form>
</body>
</html>
