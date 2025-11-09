<%@ Page Language="VB" AutoEventWireup="false" CodeFile="Receipts.aspx.vb" Inherits="PM_Account_Receipts" %>

<%@ Register Src="~/Tools/ucBillHdrsView.ascx" TagName="ucBillHdrsView" TagPrefix="UC" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
    <title></title>
    <style type="text/css">
        .RightAlign
        {
            text-align: right;
        }
    </style>
</head>
<body>
    <form id="fmReceipts" runat="server">
    <div>
        <telerik:RadAjaxLoadingPanel ID="ralpReceipts" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadScriptManager ID="rsmReceipts" runat="server" EnablePageMethods="true"
            AsyncPostBackTimeout="30000">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
                </asp:ScriptReference>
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
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblApply">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblApply" LoadingPanelID="ralpReceipts" />
                        <telerik:AjaxUpdatedControl ControlID="tblListBox" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblBatches">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblBatches" />
                        <telerik:AjaxUpdatedControl ControlID="tblReceipts" LoadingPanelID="ralpReceipts" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblRepLoc">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblRepLoc" />
                        <telerik:AjaxUpdatedControl ControlID="tblApply" LoadingPanelID="ralpReceipts" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblOpenReceiptsList">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblOpenReceiptsList" />
                        <telerik:AjaxUpdatedControl ControlID="tblApply" LoadingPanelID="ralpReceipts" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblQryReceiptsList">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblQryReceiptsList" />
                        <telerik:AjaxUpdatedControl ControlID="tblQryReceipts" LoadingPanelID="ralpReceipts" />
                        <telerik:AjaxUpdatedControl ControlID="tblReverseRec" LoadingPanelID="ralpReceipts" />
                        <telerik:AjaxUpdatedControl ControlID="tblUnappRec" LoadingPanelID="ralpReceipts" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblQryBills">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblQryBills" LoadingPanelID="ralpReceipts" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblQryReceipts">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblQryReceipts" LoadingPanelID="ralpReceipts" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblQryBillsList">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblQryBillsList" />
                        <telerik:AjaxUpdatedControl ControlID="tblQryBills" LoadingPanelID="ralpReceipts" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbReceipts" runat="server">
            <script type="text/javascript">
                var currEditRow, docNumValProgFlag = "N", valBilDetOnValChng = "Y", restrictBillAppAmtValueChangedFlag = "N";
                var doc_num, openBilItemIndex;
                var valBilDetOnRowSel = "Y";
                var valBilOnRowSel = "Y";
                var recOpenAmtBillDet = 0, bilAmt = 0, bilOpenAmt = 0, bilAppAmt = 0;
                var currOpenedRow = "", userSelectedRowFlag = "N";
                var rbRecBatPrint;
                var populateRecFlag = "N"; // To populate record for F4 option.
                var selectedItem;
                var restrictAppliedAmtValidation = "N"; // Flag to fix validation issue when back button pressed. (It was restricting app amt more than open amt before)

                $(document).ready(function () { $("input").attr("autocomplete", "off"); });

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

                function rbRecBatPrint_OnClientClicking(sender, args) {
                    var grid = $find("<%= rgReceipts.ClientID %>");
                    if (grid.get_batchEditingManager() != null) {
                        if (grid.get_batchEditingManager().hasChanges(grid.get_masterTableView())) {
                            var res = confirm("There are Unsaved Changes. Are you sure you want to continue?");
                            if (res == false) {
                                args.set_cancel(true);
                                return false;
                            }
                        }
                    }
                    $find("<%= ralpReceipts.ClientID %>").show("<%= tblReceiptsBatches.ClientID %>");
                    var p_rec_bch_id = document.getElementById("<%= hfReceiptBatchID.ClientID %>").value;
                    var param = "+P_REC_BCH_ID= " + p_rec_bch_id;
                    wsBackStage.GetReportFileName("receipts_list", "PDF", param, GetReportFileNameSuccess, GetReportFileNameFailure);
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
                    $find("<%= ralpReceipts.ClientID %>").hide("<%= tblReceiptsBatches.ClientID %>");
                }

                function GetReportFileNameFailure(result) {
                    $find("<%= ralpReceipts.ClientID %>").hide("<%= tblReceiptsBatches.ClientID %>");
                    alert(result.get_message());
                }

                function rb_OnClientClicking(sender, args) {
                    var grid = $find("<%= rgReceipts.ClientID %>");
                    if (grid.get_batchEditingManager() != null) {
                        if (grid.get_batchEditingManager().hasChanges(grid.get_masterTableView())) {
                            var res = confirm("There are Unsaved Changes. Are you sure you want to continue?");
                            if (res == false) {
                                args.set_cancel(true);
                                return false;
                            }
                        }
                    }
                    if (sender.get_id().indexOf("rbDelete") != -1) {
                        if (confirm("Are you sure you want to delete this Batch?") == false) {
                            args.set_cancel(true);
                        }
                    }
                }

                function ibSearchReceipts_OnClientClick() {
                    var grid = $find("<%= rgReceipts.ClientID %>");
                    if (grid.get_batchEditingManager() != null) {
                        if (grid.get_batchEditingManager().hasChanges(grid.get_masterTableView())) {
                            var res = confirm("There are Unsaved Changes. Are you sure you want to continue?");
                            if (res == false)
                                return false;
                        }
                    }
                    $find("<%= rtbGLDate.ClientID %>").set_value("");
                    $find("<%= rtbDesc.ClientID %>").set_value("");
                    $find("<%= rtbBatchDate.ClientID %>").set_value("");
                    $find('<%= rwReceiptBatch.ClientID %>').set_title("Receipt Batches");
                    $find('<%= rwReceiptBatch.ClientID %>').show();
                    BindEmptyBatchGrid();
                    $find("<%= rtbGLDate.ClientID %>").focus();
                    return false;
                }

                function rbFind_OnClientClicked() {
                    var rtbGLDate = $find("<%= rtbGLDate.ClientID %>").get_value();
                    var rtbDesc = $find("<%= rtbDesc.ClientID %>").get_value();
                    var rtbBatchDate = $find("<%= rtbBatchDate.ClientID %>").get_value();
                    if (rtbGLDate == "" && rtbDesc == "" && rtbBatchDate == "") {
                        alert("Please enter search condition");
                    }
                    else {
                        if (rtbGLDate.indexOf("%") < 0 && rtbGLDate.indexOf("-") < 0) {
                            if (rtbGLDate.length >= 6) {
                                rtbGLDate_OnBlur($find("<%= rtbGLDate.ClientID %>"), '');
                            }
                        }
                        if (rtbBatchDate.indexOf("%") < 0 && rtbBatchDate.indexOf("-") < 0) {
                            if (rtbBatchDate.length >= 6) {
                                rtbBatchDate_OnBlur($find("<%= rtbBatchDate.ClientID %>"), '');
                            }
                        }
                        BindBatchGrid();
                    }
                }

                function BindEmptyBatchGrid() {
                    $find('<%= rgBatches.ClientID %>').get_masterTableView().set_virtualItemCount(0);
                    $find('<%= rgBatches.ClientID %>').get_masterTableView().set_dataSource(new Array());
                    $find('<%= rgBatches.ClientID %>').get_masterTableView().dataBind();
                    rgBatches_OnGridCreated($find('<%= rgBatches.ClientID %>'), '');
                    $find("<%= rwReceiptBatch.ClientID %>").set_height(document.getElementById("<%= tblBatches.ClientID %>").clientHeight + 50);
                }

                function BindBatchGrid() {
                    var glDate = $find("<%= rtbGLDate.ClientID %>").get_value();
                    var bchDate = $find("<%= rtbBatchDate.ClientID %>").get_value();        
                    if ((glDate != "" && glDate.indexOf("%") < 0 && glDate.indexOf("-") < 0) || (bchDate != "" && bchDate.indexOf("%") < 0 && bchDate.indexOf("-") < 0)) {
                        alert("Date must be entered in a format like MM-DD-RRRR");
                        return false;
                    }
                    $find('<%= ralpReceipts.ClientID %>').show('<%= rgBatches.ClientID %>');
                    var filterCond = "";
                    var masterTableView = $find("<%= rgBatches.ClientID %>").get_masterTableView();                               

                    if ($find("<%= rtbGLDate.ClientID %>").get_value() != "") {
                        var glDtExp = "";
                        if ($find("<%= rtbGLDate.ClientID %>").get_value().indexOf("%") < 0) {
                            if ($find("<%= rtbGLDate.ClientID %>").get_value().length == 10) {
                                glDtExp = " gl_date = '" + new Date($find("<%= rtbGLDate.ClientID %>").get_value()).format("dd-MMM-yyyy") + "'";
                            }
                            else if ($find("<%= rtbGLDate.ClientID %>").get_value().length >= 6) {
                                glDtExp = " gl_date = '" + new Date($find("<%= rtbGLDate.ClientID %>").get_value()).format("dd-MMM-yy") + "'";
                            }
                        }
                        else {
                            glDtExp = " TO_CHAR(gl_date, 'MM-DD-YYYY') LIKE '" + $find("<%= rtbGLDate.ClientID %>").get_value() + "'";
                        }
                        if (filterCond == "")
                            filterCond = glDtExp;
                        else
                            filterCond = filterCond + " AND " + glDtExp;
                    }
                    if ($find("<%= rtbDesc.ClientID %>").get_value() != "") {
                        if (filterCond == "")
                            filterCond = filterCond + " description like '" + $find("<%= rtbDesc.ClientID %>").get_value() + "%'";
                        else
                            filterCond = filterCond + " AND description like '" + $find("<%= rtbDesc.ClientID %>").get_value() + "%'";
                    }
                    if ($find("<%= rtbBatchDate.ClientID %>").get_value() != "") {
                        var bchDtExp = "";
                        if ($find("<%= rtbBatchDate.ClientID %>").get_value().indexOf("%") < 0) {
                            if ($find("<%= rtbBatchDate.ClientID %>").get_value().length == 10) {
                                bchDtExp = " rec_bch_date = '" + new Date($find("<%= rtbBatchDate.ClientID %>").get_value()).format("dd-MMM-yyyy") + "'";
                            }
                            else if ($find("<%= rtbBatchDate.ClientID %>").get_value().length >= 6) {
                                bchDtExp = " rec_bch_date = '" + new Date($find("<%= rtbBatchDate.ClientID %>").get_value()).format("dd-MMM-yy") + "'";
                            }
                        }
                        else {
                            bchDtExp = " TO_CHAR(rec_bch_date, 'MM-DD-YYYY') LIKE '" + $find("<%= rtbBatchDate.ClientID %>").get_value() + "'";
                        }
                        if (filterCond == "")
                            filterCond = bchDtExp;
                        else
                            filterCond = filterCond + " AND " + bchDtExp;
                    }
                    PageMethods.GetReceiptBatches(masterTableView.get_sortExpressions().toString(), filterCond, masterTableView.get_currentPageIndex(), masterTableView.get_pageSize(), GetReceiptBatchesSuccess, GetReceiptBatchesFailure);
                }

                function GetReceiptBatchesSuccess(ReceiptBatchList) {
                    var rgBatches = $find('<%= rgBatches.ClientID %>').get_masterTableView();
                    if (ReceiptBatchList.length > 0) {
                        if (ReceiptBatchList[0].ErrMsg == "SUCCESS") {
                            rgBatches.set_virtualItemCount(ReceiptBatchList[0].RowCount);
                            rgBatches.set_dataSource(ReceiptBatchList);
                            rgBatches.dataBind();
                            $find('<%= rgBatches.ClientID %>').clearSelectedItems();
                        }
                        else {
                            alert(ReceiptBatchList[0].ErrMsg);
                        }
                    }
                    else {
                        EmptyGrid($find('<%= rgBatches.ClientID %>'));
                    }
                    rgBatches_OnGridCreated($find('<%= rgBatches.ClientID %>'), '');
                    $find('<%= ralpReceipts.ClientID %>').hide('<%= rgBatches.ClientID %>');
                    $find("<%= rwReceiptBatch.ClientID %>").set_height(document.getElementById("<%= tblBatches.ClientID %>").clientHeight + 50);
                }

                function GetReceiptBatchesFailure(result) {
                    alert(result.get_message());
                    $find('<%= ralpReceipts.ClientID %>').hide('<%= rgBatches.ClientID %>');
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

                function rgBillDetails_OnGridCreated(sender, args) {
                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                    var decideHeight = 300;
                    if (decideHeight > dataHeight)
                        scrollArea.style.height = dataHeight + 17 + "px";
                    else
                        scrollArea.style.height = decideHeight + "px";
                }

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
                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                    var decideHeight = browserWinHeight - 350;
                    if (decideHeight > dataHeight)
                        scrollArea.style.height = dataHeight + 17 + "px";
                    else
                        scrollArea.style.height = decideHeight + "px";
                }

                function EmptyGrid(sender) {
                    sender.get_masterTableView().set_dataSource(new Array());
                    sender.get_masterTableView().dataBind();
                }

                function rgBatches_OnCommand(sender, args) {
                    BindBatchGrid();
                    args.set_cancel(true);
                }

                function rgRepLoc_OnCommand(sender, args) {
                    BindRepLocGrid();
                    args.set_cancel(true);
                }

                function rgOpenReceiptsList_OnCommand(sender, args) {
                    PageMethods.GetOpenReceipts(document.getElementById("<%= hfRepLocID.ClientID %>").value, sender.get_masterTableView().get_sortExpressions().toString(), GetOpenReceiptsSuccess, GetOpenReceiptsFailure);
                    args.set_cancel(true);
                }

                function rgBatches_OnRowSelected(sender, args) {
                    document.getElementById("<%= hfReceiptBatchID.ClientID %>").value = args.get_tableView().get_dataItems()[args.get_itemIndexHierarchical()].get_cell("RecBatID").innerHTML.trim();
                    $find('<%= rwReceiptBatch.ClientID %>').close();
                }

                function rgRepLoc_OnRowSelected(sender, args) {
                    document.getElementById("<%= hfRepLocID.ClientID %>").value = args.get_tableView().get_dataItems()[args.get_itemIndexHierarchical()].get_cell("RepLocID").innerHTML.trim();
                    document.getElementById("<%= hfRecHdrID.ClientID %>").value = 0;
                    $find("<%= rcbAppGroup.ClientID %>").set_text(args.get_tableView().get_dataItems()[args.get_itemIndexHierarchical()].get_cell("GrpNum").innerHTML.trim());
                    $find("<%= rtbAppName.ClientID %>").set_value(args.get_tableView().get_dataItems()[args.get_itemIndexHierarchical()].get_cell("GrpName").innerHTML.trim());
                    $find("<%= rtbAppLocation.ClientID %>").set_value(args.get_tableView().get_dataItems()[args.get_itemIndexHierarchical()].get_cell("RepLocCode").innerHTML.trim());
                    $find("<%= rtbAppDesc.ClientID %>").set_value(args.get_tableView().get_dataItems()[args.get_itemIndexHierarchical()].get_cell("description").innerHTML.trim());
                    $find('<%= rwRepLoc.ClientID %>').close();
                    document.getElementById("<%= btnHiddenForRepLoc.ClientID %>").click();
                }

                function rgOpenReceiptsList_OnRowSelected(sender, args) {
                    document.getElementById("<%= hfRecHdrID.ClientID %>").value = args.get_tableView().get_dataItems()[args.get_itemIndexHierarchical()].get_cell("RecHdrID").innerHTML.trim();
                    $find('<%= rwOpenReceiptsList.ClientID %>').close();
                }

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
                    if ($telerik.findElement(sender.get_element(), "lbRecFilter").innerHTML == "Show Filter") {
                        var decideHt = browserWinHeight - 200;
                    }
                    else {
                        var decideHt = browserWinHeight - 230;
                    }
                    if (decideHt > dataHeight)
                        scrollArea.style.height = dataHeight + 17 + "px";
                    else
                        scrollArea.style.height = decideHt + "px";
                }

                function rgReceipts_OnCommand(sender, args) {
                    if (document.getElementById("<%= hfReceiptBatchID.ClientID %>").value == "") {
                        alert("Please select/add Receipt Batch.");
                        args.set_cancel(true);
                    }
                    if (sender.get_batchEditingManager() != null && (args.get_commandName() != "BatchEdit" && args.get_commandName() != "RebindGrid" && args.get_commandName() != "InitInsert" && args.get_commandName() != "Delete")) {
                        if (sender.get_batchEditingManager().hasChanges(sender.get_masterTableView())) {
                            var res = confirm("There are Unsaved Changes. Are you sure you want to continue?");
                            if (res == false)
                                args.set_cancel(true);
                        }
                    }
                }

                function rgReceipts_OnBatchEditOpened(Sender, args) {
                    if (args.get_columnUniqueName() == "GRP_ID") {
                        rgReceipts_OnGridCreated($find("<%= rgReceipts.ClientID %>"), '');
                        var rcbGroup = $telerik.findControl(args.get_cell(), "rcbGroup");
                        rcbGroup.get_items().clear();
                    }
                    if (args.get_columnUniqueName() == "ADVANCE_PAYMENT") {
                        if (args.get_cell().getElementsByTagName("div")[0].childNodes[1] == undefined) {
                            var element = document.createElement("input");
                            element.setAttribute("type", "checkbox");
                            element.setAttribute("disabled", "true");
                            element.style.textAlign = "center";
                            args.get_cell().getElementsByTagName("div")[0].appendChild(element);
                            args.get_cell().getElementsByTagName("div")[0].style.textAlign = "center";
                        }
                    }
                    if (args.get_columnUniqueName() == "PAYMENT_TYPE") {
                        var rcbPymType = $telerik.findControl(args.get_cell(), "rcbPymType");
                        if (rcbPymType.get_text() == "") {
                            rcbPymType.findItemByValue("CHECK").select();
                        }
                    }
                    if (args.get_columnUniqueName() == "AMOUNT") {
                        var rntbAmount = $telerik.findControl(args.get_cell(), "rntbAmount");
                        if (rntbAmount.get_value() == "") {
                            rntbAmount.set_value("0");
                        }
                    }

                    if (populateRecFlag == "Y") {
                        var selectedItemToCopy = Sender.get_masterTableView().get_selectedItems()[0];
                        var masterTableView = Sender.get_masterTableView();

                        if (args.get_columnUniqueName() == "ADVANCE_PAYMENT") {
                            if (selectedItemToCopy.getDataKeyValue("ADVANCE_PAYMENT") == "Y") {
                                $telerik.findElement(args.get_cell(), "cbAdvPay").checked = true;
                            }
                            else {
                                $telerik.findElement(args.get_cell(), "cbAdvPay").checked = false;
                            }
                        }
                        if (args.get_columnUniqueName() == "GRP_ID") {
                            var rcbGroup = $telerik.findControl(args.get_cell(), "rcbGroup");
                            var grp_name;
                            if (selectedItemToCopy.get_itemIndexHierarchical() < 0) {
                                grp_name = masterTableView.getCellByColumnUniqueName(selectedItemToCopy, "GRP_ID").children[0].innerHTML;
                            }
                            else {
                                grp_name = masterTableView.getCellByColumnUniqueName(selectedItemToCopy, "GRP_ID").children[0].children[0].innerHTML;
                            }
                            rcbGroup.clearSelection();
                            rcbGroup.get_items().clear();
                            rcbGroup.set_text(grp_name);
                        }
                        if (args.get_columnUniqueName() == "GRP_NUM") {
                            var grp_num;
                            if (selectedItemToCopy.get_itemIndexHierarchical() < 0) {
                                grp_num = masterTableView.getCellByColumnUniqueName(selectedItemToCopy, "GRP_NUM").children[0].innerHTML;
                            }
                            else {
                                grp_num = masterTableView.getCellByColumnUniqueName(selectedItemToCopy, "GRP_NUM").children[0].children[0].innerHTML;
                            }
                            $telerik.findElement(args.get_cell(), "lblEdGrpNum").innerHTML = grp_num;
                        }
                        if (args.get_columnUniqueName() == "DOCUMENT_NUM") {
                            var doc_num;
                            if (selectedItemToCopy.get_itemIndexHierarchical() < 0) {
                                doc_num = masterTableView.getCellByColumnUniqueName(selectedItemToCopy, "DOCUMENT_NUM").children[0].innerHTML;
                            }
                            else {
                                doc_num = masterTableView.getCellByColumnUniqueName(selectedItemToCopy, "DOCUMENT_NUM").children[0].children[0].innerHTML;
                            }
                            setTimeout(function () {
                                $telerik.findControl(args.get_cell(), "rtbDocNum").focus();
                                $telerik.findControl(args.get_cell(), "rtbDocNum").set_value(doc_num);
                            }, 300);
                        }
                        if (args.get_columnUniqueName() == "PAYMENT_TYPE") {
                            var pym_type;
                            if (selectedItemToCopy.get_itemIndexHierarchical() < 0) {
                                pym_type = masterTableView.getCellByColumnUniqueName(selectedItemToCopy, "PAYMENT_TYPE").children[0].innerHTML;
                            }
                            else {
                                pym_type = masterTableView.getCellByColumnUniqueName(selectedItemToCopy, "PAYMENT_TYPE").children[0].children[0].innerHTML;
                            }
                            $telerik.findControl(args.get_cell(), "rcbPymType").findItemByValue(pym_type).select();
                        }
                        if (args.get_columnUniqueName() == "AMOUNT") {
                            var amount;
                            if (selectedItemToCopy.get_itemIndexHierarchical() < 0) {
                                amount = masterTableView.getCellByColumnUniqueName(selectedItemToCopy, "AMOUNT").children[0].innerHTML;
                            }
                            else {
                                amount = masterTableView.getCellByColumnUniqueName(selectedItemToCopy, "AMOUNT").children[0].children[0].innerHTML;
                            }
                            $telerik.findControl(args.get_cell(), "rntbAmount").set_value(amount);
                        }
                        if (args.get_columnUniqueName() == "REP_LOC_CODE") {
                            var rep_loc_code;
                            if (selectedItemToCopy.get_itemIndexHierarchical() < 0) {
                                rep_loc_code = masterTableView.getCellByColumnUniqueName(selectedItemToCopy, "REP_LOC_CODE").children[0].innerHTML;
                            }
                            else {
                                rep_loc_code = masterTableView.getCellByColumnUniqueName(selectedItemToCopy, "REP_LOC_CODE").children[0].children[0].innerHTML;
                            }
                            $telerik.findControl(args.get_cell(), "rtbRepLoc").set_value(rep_loc_code);
                        }
                        if (args.get_columnUniqueName() == "REP_LOC_ID") {
                            var rep_loc_id;
                            if (selectedItemToCopy.get_itemIndexHierarchical() < 0) {
                                rep_loc_id = masterTableView.getCellByColumnUniqueName(selectedItemToCopy, "REP_LOC_ID").children[0].innerHTML;
                            }
                            else {
                                rep_loc_id = masterTableView.getCellByColumnUniqueName(selectedItemToCopy, "REP_LOC_ID").children[0].children[0].innerHTML;
                            }
                            $telerik.findControl(args.get_cell(), "rtbRepLocID").set_value(rep_loc_id);
                            $telerik.findControl(args.get_row(), "rcbGroup").set_value(rep_loc_id);
                        }
                        if (args.get_columnUniqueName() == "MEMO") {
                            var memo;
                            if (selectedItemToCopy.get_itemIndexHierarchical() < 0) {
                                memo = masterTableView.getCellByColumnUniqueName(selectedItemToCopy, "MEMO").children[0].innerHTML;
                            }
                            else {
                                memo = masterTableView.getCellByColumnUniqueName(selectedItemToCopy, "MEMO").children[0].children[0].innerHTML;
                            }
                            if (memo == "&nbsp;")
                                memo = "";
                            $telerik.findControl(args.get_cell(), "rtbComment").set_value(memo);
                        }

                        if (args.get_columnUniqueName() == "REPORTING_LOCATIONS.INTERFACE_PTY_NUM") {
                            var interface_pty_num;
                            if (selectedItemToCopy.get_itemIndexHierarchical() < 0) {
                                interface_pty_num = masterTableView.getCellByColumnUniqueName(selectedItemToCopy, "REPORTING_LOCATIONS.INTERFACE_PTY_NUM").children[0].innerHTML;
                            }
                            else {
                                interface_pty_num = masterTableView.getCellByColumnUniqueName(selectedItemToCopy, "REPORTING_LOCATIONS.INTERFACE_PTY_NUM").children[0].children[0].innerHTML;
                            }
                            $telerik.findControl(args.get_cell(), "rtbInterfacePtyNum").set_value(interface_pty_num);
                        }
                    }
                }

                function rgReceipts_OnBatchEditClosed(sender, args) {
                    if (args.get_columnUniqueName() == "DOCUMENT_NUM") {
                        doc_num = $telerik.findControl(args.get_cell(), "rtbDocNum").get_value();
                    }
                    if (args.get_columnUniqueName() == "REP_LOC_ID") {
                        currEditRow = $find("<%= rgReceipts.ClientID%>").get_batchEditingManager().get_currentlyEditedRow();
                    }
                }

                function rgReceipts_OnRowDeleting(sender, args) {
                    currOpenedRow = $find("<%= rgReceipts.ClientID%>").get_batchEditingManager().get_currentlyEditedRow();
                }

                function DeleteReceipt(sender, grp, itemIndex, doc_num) {
                    var grid = $find("<%= rgReceipts.ClientID %>");
                    if (grid.get_batchEditingManager() != null) {
                        if (grid.get_batchEditingManager().hasChanges(grid.get_masterTableView()) == true) {
                            alert("Please save/cancel the changes");
                            return false;
                        }
                    }
                    grid.get_masterTableView().clearSelectedItems();
                    grid.get_masterTableView().get_dataItems()[itemIndex].set_selected(true);
                    if (confirm("Are you sure you want to delete - '" + grp + "' with Chk/Doc Num '" + doc_num + "'?") == false)
                        return false;
                }

                function rgReceipts_OnRowDeleted(sender, args) {
                    var rlbDocNumVal = $find("<%= rlbDocNumValClient.ClientID %>");
                    var matchItem = rlbDocNumVal.findItemByText(args.get_itemIndexHierarchical());
                    if (matchItem != null) {
                        rlbDocNumVal.trackChanges();
                        rlbDocNumVal.get_items().remove(matchItem);
                        rlbDocNumVal.commitChanges();
                    }
                    if (currOpenedRow != null) {
                        if (currOpenedRow.id != args.get_id())
                            $find("<%= rgReceipts.ClientID%>").get_batchEditingManager().openRowForEdit(currOpenedRow);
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

                function rtbDocNum_OnBlur(sender, args) {                  
                    if ($find("rgReceipts").get_batchEditingManager().get_currentlyEditedRow() == null)
                        $find("<%= rgReceipts.ClientID%>").get_batchEditingManager().openRowForEdit(currEditRow);
                    var rep_loc_id = $telerik.findControl($find("rgReceipts").get_batchEditingManager().get_currentlyEditedRow().cells[7], "rtbRepLocID").get_value();
                    var interfacePtyNum = $telerik.findControl($find("rgReceipts").get_batchEditingManager().get_currentlyEditedRow().cells[9], "rtbInterfacePtyNum").get_value();
                    if (sender.get_value() != "" && rep_loc_id != "") {
                        docNumValProgFlag = "Y";
                        var rec_hdr_id = "";
                        if ($find("rgReceipts").get_batchEditingManager().get_currentlyEditedRow().id.toString().indexOf("-") == -1) {
                            rec_hdr_id = $find("rgReceipts").get_masterTableView().get_dataItems()[sender.get_element().parentNode.parentNode.parentNode.parentNode.rowIndex - 1].getDataKeyValue("REC_HDR_ID");
                        }
                        var itemIndex = $find("rgReceipts").get_masterTableView().get_dataItems()[sender.get_element().parentNode.parentNode.parentNode.parentNode.rowIndex - 1].get_itemIndexHierarchical();
                        var valRet = validateDocNumClient(interfacePtyNum, sender.get_value().trim(), itemIndex);
                        if (valRet != "SUCCESS") {
                            alert("The check number cannot be duplicated for this Location. Please suffix the number with '-MM-DD-YYYY'");
                            $telerik.findControl($find("rgReceipts").get_batchEditingManager().get_currentlyEditedRow().cells[3], "rtbDocNum").set_value("");
                            docNumValProgFlag = "N";
                            populateRecFlag = "N";
                        }
                        else
                            PageMethods.validateDocNum(rec_hdr_id, rep_loc_id, sender.get_value().trim(), itemIndex, validateDocNumSuccess, validateDocNumFailure);
                    }
                }

                function validateDocNumSuccess(retVal) {
                    docNumValProgFlag = "N";
                    retVal = retVal.split("|");
                    if (retVal[0] != "SUCCESS") {
                        alert(retVal[0]);
                        // Find deleted items
                        var itemIndex = retVal[1];
                        var firstItemIndex = $find("<%= rgReceipts.ClientID%>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical();

                        var itemCount = $find("rgReceipts").get_masterTableView().get_dataItems().length;
                        var itemIndexHier, lastItemIndex = firstItemIndex;
                        var deletedItemIndexList = "";
                        for (itemInd = 0; itemInd < itemCount; itemInd++) {
                            itemIndexHier = $find("rgReceipts").get_masterTableView().get_dataItems()[itemInd].get_itemIndexHierarchical();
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
                        $telerik.findControl($find("rgReceipts").get_batchEditingManager().get_currentlyEditedRow().cells[3], "rtbDocNum").set_value("");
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

                function rcbGroup_OnClientItemsRequesting(sender, args) {
                    args.get_context()["matchStr"] = sender.get_text();
                    args.get_context()["billable_flag"] = "Y";
                    args.get_context()["page_name"] = "RECEIPTS";
                }

                function rcbGroup_OnClientDropDownClosed(sender, args) {
                    var lblEGroupNum = document.getElementById(sender.get_id().replace("GRP_ID_rcbGroup", "GRP_NUM_lblEdGrpNum"));
                    var rtbRepLocID = $find(sender.get_id().replace("GRP_ID_rcbGroup", "REP_LOC_ID_rtbRepLocID"));
                    var rtbRepLoc = $find(sender.get_id().replace("GRP_ID_rcbGroup", "REP_LOC_CODE_rtbRepLoc"));
                    var rtbInterfacePtyNum = $find(sender.get_id().replace("GRP_ID_rcbGroup", "REPORTING_LOCATIONS.INTERFACE_PTY_NUM_rtbInterfacePtyNum"));                   
                    
                    if (sender.get_value() != "") {
                        lblEGroupNum.innerHTML = sender.get_selectedItem().get_attributes().getAttribute("grpnum");
                        rtbRepLoc.set_value(sender.get_selectedItem().get_attributes().getAttribute("rep_loc_code"));
                        rtbRepLocID.set_value(sender.get_value());
                        rtbInterfacePtyNum.set_value(sender.get_selectedItem().get_attributes().getAttribute("interface_pty_num"));                        
                    }

                    var doc_num = $telerik.findControl($find("rgReceipts").get_batchEditingManager().get_currentlyEditedRow().cells[3], "rtbDocNum").get_value().trim();
                    if (doc_num != "" && sender.get_value() != "") {
                        docNumValProgFlag = "Y";
                        var rec_hdr_id = "";
                        if ($find("rgReceipts").get_batchEditingManager().get_currentlyEditedRow().id.toString().indexOf("-") == -1) {
                            rec_hdr_id = $find("rgReceipts").get_masterTableView().get_dataItems()[sender.get_element().parentNode.parentNode.parentNode.rowIndex - 1].getDataKeyValue("REC_HDR_ID");
                        }
                        var itemIndex = $find("rgReceipts").get_masterTableView().get_dataItems()[sender.get_element().parentNode.parentNode.parentNode.rowIndex - 1].get_itemIndexHierarchical();                        
                        var valRet = validateDocNumClient(rtbInterfacePtyNum.get_value(), doc_num, itemIndex);
                        if (valRet != "SUCCESS") {
                            alert("The check number cannot be duplicated for this Location. Please suffix the number with '-MM-DD-YYYY'");
                            $telerik.findControl($find("rgReceipts").get_batchEditingManager().get_currentlyEditedRow().cells[3], "rtbDocNum").set_value("");
                            docNumValProgFlag = "N";
                        }
                        else
                            PageMethods.validateDocNum(rec_hdr_id, sender.get_value(), doc_num, sender.get_element().parentNode.parentNode.parentNode.rowIndex - 1, validateDocNumSuccess, validateDocNumFailure);
                    }
                }

                function rcbAppGroup_OnClientSelectedIndexChanging(sender, args) {
                    if (args.get_item() != null) {
                        args.get_item().set_text(args.get_item().get_attributes().getAttribute("grpnum"));
                    }
                }

                function rcbAppGroup_OnClientSelectedIndexChanged(sender, args) {
                    if (document.getElementById("<%= hfRepLocID.ClientID %>").value != sender.get_value()) {
                        $find("<%= rtbAppName.ClientID %>").set_value(sender.get_selectedItem().get_attributes().getAttribute("name"));
                        $find("<%= rtbAppLocation.ClientID %>").set_value(sender.get_selectedItem().get_attributes().getAttribute("rep_loc_code"));
                        $find("<%= rtbAppDesc.ClientID %>").set_value(sender.get_selectedItem().get_attributes().getAttribute("description"));
                        document.getElementById("<%= hfRepLocID.ClientID %>").value = sender.get_value();
                        document.getElementById("<%= hfRecHdrID.ClientID %>").value = 0;
                        document.getElementById("<%= btnHiddenForRepLoc.ClientID %>").click();
                    }
                }

                function rcbAppGroup_OnClientDropDownClosed(sender, args) {
                    if (sender.get_value() == "" && document.getElementById("<%= hfRepLocID.ClientID %>").value != "0" && sender.get_text() == "") {
                        $find("<%= rtbAppName.ClientID %>").set_value("");
                        $find("<%= rtbAppLocation.ClientID %>").set_value("");
                        $find("<%= rtbAppDesc.ClientID %>").set_value("");
                        document.getElementById("<%= hfRepLocID.ClientID %>").value = "0";
                        document.getElementById("<%= hfRecHdrID.ClientID %>").value = 0;
                        document.getElementById("<%= btnHiddenForRepLoc.ClientID %>").click();
                    }
                }

                function rcbAppGroup_OnClientItemsRequested(sender, args) {
                    if (sender.get_items().get_count() != 0) {
                        if (sender.get_items().getItem(0).get_text() == "Session Expired") {
                            sender.get_items().clear();
                            sender.hideDropDown();
                            alert("Session Expired");
                            return false;
                        }
                        else {
                            if (sender.get_items().getItem(0).get_text() == "Error") {
                                alert(sender.get_items().getItem(0).get_attributes().getAttribute("ErrorMsg"));
                                sender.get_items().clear();
                                sender.hideDropDown();
                                return false;
                            }
                        }
                    }
                }

                function rcbGroup_OnClientItemsRequested(sender, args) {
                    if (sender.get_items().get_count() != 0) {
                        if (sender.get_items().getItem(0).get_text() != "Error" && sender.get_items().getItem(0).get_text() != "Session Expired") {
                            var item = sender.findItemByValue($find(sender.get_id().replace("GRP_ID_rcbGroup", "REP_LOC_ID_rtbRepLocID")).get_value());
                            if (item != null) {
                                item.select();
                            }
                            sender.commitChanges();
                        }
                        else if (sender.get_items().getItem(0).get_text() == "Session Expired") {
                            sender.get_items().clear();
                            sender.hideDropDown();
                            alert("Session Expired");
                            return false;
                        }
                        else {
                            if (sender.get_items().getItem(0).get_text() == "Error") {
                                alert(sender.get_items().getItem(0).get_attributes().getAttribute("ErrorMsg"));
                                sender.get_items().clear();
                                sender.hideDropDown();
                                return false;
                            }
                        }
                    }
                }

                function OnClientKeyPressing(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        if (args.get_domEvent().keyCode == "9") {
                            sender.get_highlightedItem().select();
                        }
                    }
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

                function rcbBankAcc_OnClientSelectedIndexChanged(sender, args) {
                    $find(sender.get_id().replace("rcbBankAcc", "rtbBankDesc")).set_value(args.get_item().get_element().getElementsByTagName("span")[2].innerHTML);
                }

                function onRequestStart(sender, args) {
                    if (args.get_eventTarget().indexOf("rbFile") >= 0) {
                        args.set_enableAjax(false);
                    }
                }

                function ibSearchRepLoc_OnClientClick(sender, args) {
                    if ($find("<%= rlbBills.ClientID %>").get_items().get_count() != 0 || $find("<%= rlbBillDet.ClientID %>").get_items().get_count() != 0) {
                        if (confirm("There are unsaved changes. Are you sure you want to continue?") == false)
                            return false;
                    }
                    $find("<%= rtbGrpNum.ClientID %>").set_value("");
                    $find("<%= rtbName.ClientID %>").set_value("");
                    $find("<%= rtbLocation.ClientID %>").set_value("");
                    $find("<%= rtbDescription.ClientID %>").set_value("");
                    $find('<%= rwRepLoc.ClientID %>').set_title("Reporting Locations");
                    $find('<%= rwRepLoc.ClientID %>').show();
                    BindEmptyRepLocGrid();
                    $find("<%= rtbGrpNum.ClientID %>").focus();
                    return false;
                }

                function BindEmptyRepLocGrid() {
                    var rgRepLoc = $find('<%= rgRepLoc.ClientID %>').get_masterTableView();
                    rgRepLoc.set_dataSource(new Array());
                    rgRepLoc.dataBind();
                    rgBatches_OnGridCreated($find('<%= rgRepLoc.ClientID %>'), '');
                    $find("<%= rwRepLoc.ClientID %>").set_height(document.getElementById("<%= tblRepLoc.ClientID %>").clientHeight + 50);
                }

                function BindRepLocGrid() {
                    $find('<%= ralpReceipts.ClientID %>').show('<%= rgRepLoc.ClientID %>');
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
                    var rgRepLoc = $find('<%= rgRepLoc.ClientID %>').get_masterTableView();
                    if (RepLocList.length > 0) {
                        if (RepLocList[0].ErrMsg == "SUCCESS") {
                            rgRepLoc.set_dataSource(RepLocList);
                            rgRepLoc.dataBind();
                            $find('<%= rgRepLoc.ClientID %>').clearSelectedItems();
                        }
                        else {
                            alert(RepLocList[0].ErrMsg);
                        }
                    }
                    else {
                        EmptyGrid($find('<%= rgRepLoc.ClientID %>'));
                    }
                    rgBatches_OnGridCreated($find('<%= rgRepLoc.ClientID %>'), '');
                    $find('<%= ralpReceipts.ClientID %>').hide('<%= rgRepLoc.ClientID %>');
                    $find("<%= rwRepLoc.ClientID %>").set_height(document.getElementById("<%= tblRepLoc.ClientID %>").clientHeight + 50);
                }

                function GetReportingLocationsFailure(result) {
                    alert(result.get_message());
                }

                function ibSearchQryRec_OnClientClick(sender, args) {
                    $find("<%= rtbGrpNumQry.ClientID %>").set_value("");
                    $find("<%= rtbRepLocCodeQry.ClientID %>").set_value("");
                    $find("<%= rtbDocNumQry.ClientID %>").set_value("");
                    $find("<%= rdpRecBchDateQry.ClientID %>").set_selectedDate("");
                    $find("<%= rtbAmountQry.ClientID %>").set_value("");
                    $find('<%= rwQryReceiptsList.ClientID %>').set_title("Query Receipts");
                    $find('<%= rwQryReceiptsList.ClientID %>').show();
                    BindQryRecListGrid("query");
                    $find("<%= rtbGrpNumQry.ClientID %>").focus();
                    return false;
                }

                function BindQryRecListGrid(sender) {
                    $find('<%= ralpReceipts.ClientID %>').show('<%= rgQryReceiptsList.ClientID %>');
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
                    if($find("<%=rtbAmountQry.ClientID %>").get_value()!=""){
                        if(filterCond=="")
                            filterCond = filterCond + "AMOUNT ='"  + $find("<%= rtbAmountQry.ClientID %>").get_value() +"'";
                        else
                            filterCond = filterCond+ "AND AMOUNT = '" + $find("<%= rtbAmountQry.ClientID %>").get_value() + "'";
                    }
                                                              
                       if (filterCond != "") {
                        if (sender == "reverse")
                            PageMethods.GetReverseRec(masterTableView.get_sortExpressions().toString(), filterCond, "reverse", GetQryReceiptsSuccess, GetQryReceiptsFailure);
                        else if (sender == "unapply")
                            PageMethods.GetReverseRec(masterTableView.get_sortExpressions().toString(), filterCond, "unapply", GetQryReceiptsSuccess, GetQryReceiptsFailure);
                        else
                            PageMethods.GetQryReceipts(masterTableView.get_sortExpressions().toString(), filterCond, GetQryReceiptsSuccess, GetQryReceiptsFailure);
                    }
                    else {
                        $find('<%= ralpReceipts.ClientID %>').hide('<%= rgQryReceiptsList.ClientID %>');
                        EmptyGrid($find('<%= rgQryReceiptsList.ClientID %>'));
                        rgBatches_OnGridCreated($find('<%= rgQryReceiptsList.ClientID %>'), '');
                        $find("<%= rwQryReceiptsList.ClientID %>").set_height(document.getElementById("<%= tblQryReceiptsList.ClientID %>").clientHeight + 50);
                    }
                }

                function GetQryReceiptsSuccess(QryRecList) {
                    var rgQryReceiptsList = $find('<%= rgQryReceiptsList.ClientID %>').get_masterTableView();
                    if (QryRecList.length > 0) {
                        if (QryRecList[0].ErrMsg == "SUCCESS") {                           
                            rgQryReceiptsList.set_dataSource(QryRecList);
                            rgQryReceiptsList.dataBind();
                            $find('<%= rgQryReceiptsList.ClientID %>').clearSelectedItems();
                        }
                        else {
                            alert(QryRecList[0].ErrMsg);
                        }
                    }
                    else {
                        EmptyGrid($find('<%= rgQryReceiptsList.ClientID %>'));
                    }
                    rgBatches_OnGridCreated($find('<%= rgQryReceiptsList.ClientID %>'), '');
                    $find('<%= ralpReceipts.ClientID %>').hide('<%= rgQryReceiptsList.ClientID %>');
                    $find("<%= rwQryReceiptsList.ClientID %>").set_height(document.getElementById("<%= tblQryReceiptsList.ClientID %>").clientHeight + 50);
                }

                function GetQryReceiptsFailure(result) {
                    alert(result.get_message());
                }

                function rbFindQryRec_OnClientClicked() {
                    if ($find("<%= rwQryReceiptsList.ClientID %>").get_title() == "Reverse Receipts")
                        BindQryRecListGrid("reverse");
                    else if ($find("<%= rwQryReceiptsList.ClientID %>").get_title() == "Unapply Receipts")
                        BindQryRecListGrid("unapply");
                    else
                        BindQryRecListGrid("query");
                }

                function ibReverseRec_OnClientClick(sender, args) {
                    $find("<%= rtbGrpNumQry.ClientID %>").set_value("");
                    $find("<%= rtbRepLocCodeQry.ClientID %>").set_value("");
                    $find("<%= rtbDocNumQry.ClientID %>").set_value("");
                    $find("<%= rdpRecBchDateQry.ClientID %>").set_selectedDate("");
                    $find("<%= rtbAmountQry.ClientID %>").set_value("");
                    $find('<%= rwQryReceiptsList.ClientID %>').set_title("Reverse Receipts");
                    $find('<%= rwQryReceiptsList.ClientID %>').show();
                    BindQryRecListGrid("reverse");
                    $find("<%= rtbGrpNumQry.ClientID %>").focus();
                    return false;
                }

                function ibUnappRec_OnClientClick(sender, args) {
                    $find("<%= rtbGrpNumQry.ClientID %>").set_value("");
                    $find("<%= rtbRepLocCodeQry.ClientID %>").set_value("");
                    $find("<%= rtbDocNumQry.ClientID %>").set_value("");
                    $find("<%= rdpRecBchDateQry.ClientID %>").set_selectedDate("");
                    $find("<%= rtbAmountQry.ClientID %>").set_value("");
                    $find('<%= rwQryReceiptsList.ClientID %>').set_title("Unapply Receipts");
                    $find('<%= rwQryReceiptsList.ClientID %>').show();
                    BindQryRecListGrid("unapply");
                    $find("<%= rtbGrpNumQry.ClientID %>").focus();
                    return false;
                }

                function rbFindQryBills_OnClientClicked() {
                    BindQryBillsListGrid();
                }

                function ibSearchRecHdrs_OnClientClick(sender, args) {
                    if ($find("<%= rlbBills.ClientID %>").get_items().get_count() != 0 || $find("<%= rlbBillDet.ClientID %>").get_items().get_count() != 0) {
                        if (confirm("There are unsaved changes. Are you sure you want to continue?") == false)
                            return false;
                    }
                    if (document.getElementById("<%= hfRepLocID.ClientID %>").value != "" && document.getElementById("hfRepLocID").value != 0) {
                        var masterTableView = $find("<%= rgOpenReceiptsList.ClientID %>").get_masterTableView();
                        $find('<%= rwOpenReceiptsList.ClientID %>').set_title("Open Receipts");
                        $find('<%= rwOpenReceiptsList.ClientID %>').show();
                        $find('<%= ralpReceipts.ClientID %>').show('<%= rgOpenReceiptsList.ClientID %>');
                        PageMethods.GetOpenReceipts(document.getElementById("<%= hfRepLocID.ClientID %>").value, masterTableView.get_sortExpressions().toString(), GetOpenReceiptsSuccess, GetOpenReceiptsFailure);
                    }
                    else
                        alert("Please select reporting location");
                    return false;
                }

                function GetOpenReceiptsSuccess(OpenRecList) {
                    var rgOpenReceiptsList = $find('<%= rgOpenReceiptsList.ClientID %>').get_masterTableView();
                    if (OpenRecList.length > 0) {
                        if (OpenRecList[0].ErrMsg == "SUCCESS") {
                            rgOpenReceiptsList.set_dataSource(OpenRecList);
                            rgOpenReceiptsList.dataBind();
                            $find('<%= rgOpenReceiptsList.ClientID %>').clearSelectedItems();
                        }
                        else {
                            alert(OpenRecList[0].ErrMsg);
                        }
                    }
                    else {
                        EmptyGrid($find('<%= rgOpenReceiptsList.ClientID %>'));
                    }
                    rgBatches_OnGridCreated($find('<%= rgOpenReceiptsList.ClientID %>'), '');
                    $find('<%= ralpReceipts.ClientID %>').hide('<%= rgOpenReceiptsList.ClientID %>');
                    $find("<%= rwOpenReceiptsList.ClientID %>").set_height(document.getElementById("<%= tblOpenReceiptsList.ClientID %>").clientHeight + 50);
                }

                function GetOpenReceiptsFailure(result) {
                    alert(result.get_message());
                }

                function rbFindRepLoc_OnClientClicked(sender, args) {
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

                function CheckBoxOnClick(sender) {
                    userSelectedRowFlag = "Y";
                }

                function rgOpenBills_OnRowSelecting(sender, args) {
                    var masterTableView = $find("<%= rgOpenReceipts.ClientID %>").get_masterTableView();
                    var billsMasterTableView = sender.get_masterTableView();
                    var openAmount = masterTableView.getCellByColumnUniqueName(masterTableView.get_dataItems()[0], "OPEN_AMOUNT").innerHTML;
                    var bil_open_amount = (billsMasterTableView.getCellByColumnUniqueName(billsMasterTableView.get_dataItems()[args.get_itemIndexHierarchical()], "open_amount").innerHTML).replace(/,/g, '');
                    if ((parseFloat(openAmount) == "0" && userSelectedRowFlag == "N") || (parseFloat(bil_open_amount) == "0" && userSelectedRowFlag == "N"))
                        args.set_cancel(true);
                    else
                        userSelectedRowFlag = "N";
                }

                function rgOpenBills_OnRowSelected(sender, args) {
                    userSelectedRowFlag = "N";
                    if (valBilOnRowSel == "Y") {
                        var masterTableView = sender.get_masterTableView();
                        var open_amount = (masterTableView.getCellByColumnUniqueName(masterTableView.get_dataItems()[args.get_itemIndexHierarchical()], "open_amount").innerHTML).replace(/,/g, '');
                        var applied_amount = masterTableView.get_dataItems()[args.get_itemIndexHierarchical()].findControl("rntbAppAmt").get_value();
                        var bil_hdr_id = sender.get_masterTableView().get_dataItems()[args.get_itemIndexHierarchical()].getDataKeyValue("BIL_HDR_ID");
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
                                masterTableView.get_dataItems()[args.get_itemIndexHierarchical()].findControl("rntbAppAmt").set_value(open_amount);  // assume whole amount is going to be paid                          
                            }
                            if (open_amount == 0) {
                                alert("The bill does not have any open amount");
                                sender.get_masterTableView().deselectItem(args.get_itemIndexHierarchical());
                                return false;
                            }
                        }
                    }
                    valBilOnRowSel = "Y";
                }

                function rgOpenBills_OnRowDeselected(sender, args) {
                    userSelectedRowFlag = "N";
                    var masterTableView = sender.get_masterTableView();
                    var bil_hdr_id = sender.get_masterTableView().get_dataItems()[args.get_itemIndexHierarchical()].getDataKeyValue("BIL_HDR_ID");
                    var rec_hdr_id = document.getElementById("<%= hfRecHdrID.ClientID %>").value;
                    var open_amt = masterTableView.getCellByColumnUniqueName(masterTableView.get_dataItems()[args.get_itemIndexHierarchical()], "open_amount");
                    if (bil_hdr_id == "" || bil_hdr_id == "0" || rec_hdr_id == "" || rec_hdr_id == "0") {
                        alert("Please select a receipt and a bill");
                        return false;
                    }
                    else {
                        var hfOpenAmt = masterTableView.get_dataItems()[args.get_itemIndexHierarchical()].findElement("hfOpenAmt").value;
                        masterTableView.get_dataItems()[args.get_itemIndexHierarchical()].findControl("rntbAppAmt").set_value("");
                        var hfAppAmt = masterTableView.get_dataItems()[args.get_itemIndexHierarchical()].findElement("hfAppAmt").value;
                        if (hfAppAmt == "")
                            hfAppAmt = 0;
                        open_amt.innerHTML = (RoundNum(parseFloat(hfOpenAmt) + parseFloat(hfAppAmt), 2)).toString().replace(/\B(?=(\d{3})+(?!\d))/g, ",");
                        if (hfAppAmt != 0)
                            StoreBills(open_amt.innerHTML + "|" + "", bil_hdr_id);
                        else
                            StoreBills(open_amt.innerHTML + "|" + "remove", bil_hdr_id);
                    }
                    valBilOnRowSel = "Y";
                }

                function calculateTotBillAppAmt() {
                    var masterTableView = $find("<%= rgOpenBills.ClientID %>").get_masterTableView();
                    var recMasterTableView = $find("<%= rgOpenReceipts.ClientID %>").get_masterTableView();
                    var openAmt = recMasterTableView.getCellByColumnUniqueName(recMasterTableView.get_dataItems()[0], "OPEN_AMOUNT");
                    var itemCount = masterTableView.get_dataItems().length;
                    var sumAppAmt = 0;
                    for (itemIndex = 0; itemIndex < itemCount; itemIndex++) {
                        if (masterTableView.get_dataItems()[itemIndex].get_selected() == true) {
                            var rntbAppAmt = masterTableView.get_dataItems()[itemIndex].findControl("rntbAppAmt").get_value();
                            if (rntbAppAmt == "")
                                rntbAppAmt = 0;
                            sumAppAmt = RoundNum(parseFloat(sumAppAmt) + parseFloat(rntbAppAmt), 2);
                        }
                    }
                    recMasterTableView.getCellByColumnUniqueName(recMasterTableView.get_dataItems()[0], "APPLIED_AMOUNT").innerHTML = (RoundNum(parseFloat(document.getElementById("<%= hfRecAppAmt.ClientID %>").value) + parseFloat(sumAppAmt) - parseFloat(document.getElementById("<%= hfPreAppAmt.ClientID %>").value), 2)).toString().replace(/\B(?=(\d{3})+(?!\d))/g, ",");
                    openAmt.innerHTML = (RoundNum(parseFloat(document.getElementById("<%= hfRecOpenAmt.ClientID %>").value) - parseFloat(sumAppAmt) + parseFloat(document.getElementById("<%= hfPreAppAmt.ClientID %>").value), 2)).toString().replace(/\B(?=(\d{3})+(?!\d))/g, ",");
                }

                function rbApplyAll_OnClientClicking(sender, args) {
                    args.set_cancel(true);
                    var rec_hdr_id = document.getElementById("<%= hfRecHdrID.ClientID %>").value;
                    var itemCount = $find("<%= rgOpenBills.ClientID %>").get_masterTableView().get_dataItems().length;
                    if (rec_hdr_id == "" || rec_hdr_id == "0") {
                        alert("Please select a receipt");
                        return false;
                    }
                    if (itemCount == 0) {
                        alert("There are no open bills");
                        return false;
                    }
                    if ($find("<%= rlbBills.ClientID %>").get_items().get_count() != 0 || $find("<%= rlbBillDet.ClientID %>").get_items().get_count() != 0) {
                        if (confirm("There are unsaved changes. Are you sure you want to continue?") == false)
                            return false;
                    }
                    $find('<%= ralpReceipts.ClientID %>').show('<%= rpvApply.ClientID %>');
                    PageMethods.ApplyAllOpenBills(document.getElementById("<%= hfRecHdrID.ClientID %>").value, document.getElementById("<%= hfRepLocID.ClientID %>").value, ApplyAllOpenBillsSuccess, ApplyAllOpenBillsFailure);
                }

                function ApplyAllOpenBillsSuccess(RetVal) {
                    $find('<%= ralpReceipts.ClientID %>').hide('<%= rpvApply.ClientID %>');
                    if (RetVal == "SUCCESS") {
                        $find('<%= rbHiddenForRefresh.ClientID %>').click();
                    }
                    else
                        alert(RetVal);
                }

                function ApplyAllOpenBillsFailure(result) {
                    alert(result.get_message());
                    $find('<%= ralpReceipts.ClientID %>').hide('<%= rpvApply.ClientID %>');
                }

                function rbSaveBillApp_OnClientClicking(sender, args) {
                    if ($find("<%= rlbBills.ClientID %>").get_items().get_count() == 0 && $find("<%= rlbBillDet.ClientID %>").get_items().get_count() == 0) {
                        alert("No changes to save.");
                        args.set_cancel(true);
                    }
                }

                function rbCancel_OnClientClicking(sender, args) {
                    if ($find("<%= rlbBills.ClientID %>").get_items().get_count() != 0 || $find("<%= rlbBillDet.ClientID %>").get_items().get_count() != 0) {
                        if (confirm("There are unsaved changes. Are you sure you want to continue?") == false)
                            args.set_cancel(true);
                    }
                }

                function lbRecClearFilter_OnClientClick() {
                    var grid = $find("<%= rgReceipts.ClientID %>");
                    if (grid.get_batchEditingManager() != null) {
                        if (grid.get_batchEditingManager().hasChanges(grid.get_masterTableView())) {
                            var res = confirm("There are Unsaved Changes. Are you sure you want to continue?");
                            if (res == false)
                                return false;
                        }
                    }
                }

                function lbOpenBillsFilter_OnClientClick() {
                    if ($find("<%= rlbBills.ClientID %>").get_items().get_count() != 0 || $find("<%= rlbBillDet.ClientID %>").get_items().get_count() != 0) {
                        var res = confirm("There are Unsaved Changes. Are you sure you want to continue?");
                        if (res == false)
                            return false;
                    }
                }

                function RecInsert_Click() {
                    if (docNumValProgFlag == "N" && document.getElementById("<%= hfReceiptBatchID.ClientID %>").value != "") {
                        var grid = $find("<%= rgReceipts.ClientID %>");
                        if ($telerik.findElement(grid.get_element(), "lbRecFilter").innerHTML.trim() == "Hide Filter") {
                            alert("Please hide filter");
                            return false;
                        }
                        grid.get_masterTableView().fireCommand("InitInsert", "");
                    }
                    else if (document.getElementById("<%= hfReceiptBatchID.ClientID %>").value == "") {
                        alert("Please select/add a Receipt Batch");
                    }
                    return false;
                }

                function ibSaveChanges_OnClientClick() {
                    if (docNumValProgFlag == "N") {
                        var grid = $find("<%= rgReceipts.ClientID %>");
                        if (!grid.get_batchEditingManager().hasChanges(grid.get_masterTableView())) {
                            alert("No changes to save.");
                            return false;
                        }
                        if (grid.get_batchEditingManager().get_currentlyEditedRow() == null) {
                            grid.get_batchEditingManager().saveChanges(grid.get_masterTableView());
                        }
                    }
                    return false;
                }

                function ibCancelChanges_OnClientClick() {
                    if (docNumValProgFlag == "N") {
                        var grid = $find("<%= rgReceipts.ClientID %>");
                        if (grid.get_batchEditingManager().hasChanges(grid.get_masterTableView())) {
                            var res = confirm("There are Unsaved Changes. Are you sure you want to continue?");
                            if (res == false)
                                return false;
                        }
                        grid.get_batchEditingManager().cancelChanges(grid.get_masterTableView());
                    }
                    return false;
                }

                function ibSearchBilDet_OnClientClick(sender, args) {
                    var billNum, billDate, glDate, docNum, chkAmount;
                    var masterTableView = $find("<%= rgOpenBills.ClientID %>").get_masterTableView();
                    openBilItemIndex = document.getElementById(sender.id.replace("ibSearchBilDet", "hfItemIndex")).value;
                    masterTableView.get_dataItems()[openBilItemIndex].findControl("rntbAppAmt").set_value(masterTableView.get_dataItems()[openBilItemIndex].findElement("hfAppAmt").value);

                    recOpenAmtBillDet = ($find("<%= rgOpenReceipts.ClientID %>").get_masterTableView().getCellByColumnUniqueName($find("<%= rgOpenReceipts.ClientID %>").get_masterTableView().get_dataItems()[0], "OPEN_AMOUNT").innerHTML).replace(/,/g, '');
                    bilAmt = masterTableView.getCellByColumnUniqueName(masterTableView.get_dataItems()[openBilItemIndex], "Amount").innerHTML.trim();
                    bilOpenAmt = masterTableView.get_dataItems()[openBilItemIndex].findElement("hfOpenAmt").value;
                    bilAppAmt = masterTableView.get_dataItems()[openBilItemIndex].findElement("hfAppAmt").value;

                    billNum = masterTableView.get_dataItems()[openBilItemIndex].findElement("lblBillNum").innerHTML.trim();
                    billDate = masterTableView.getCellByColumnUniqueName(masterTableView.get_dataItems()[openBilItemIndex], "BILL_DATE").innerHTML;
                    glDate = masterTableView.getCellByColumnUniqueName(masterTableView.get_dataItems()[openBilItemIndex], "GL_DATE").innerHTML;
                    docNum = $find("<%= rgOpenReceipts.ClientID %>").get_masterTableView().getCellByColumnUniqueName($find("<%= rgOpenReceipts.ClientID %>").get_masterTableView().get_dataItems()[0], "DOCUMENT_NUM").innerHTML;
                    chkAmount = $find("<%= rgOpenReceipts.ClientID %>").get_masterTableView().getCellByColumnUniqueName($find("<%= rgOpenReceipts.ClientID %>").get_masterTableView().get_dataItems()[0], "AMOUNT").innerHTML;

                    $find('<%= rwBillDetails.ClientID %>').set_title("Bill# " + billNum + " dated " + billDate + " GL Date " + glDate + " - CHECK# " + docNum + " for $" + chkAmount);
                    $find('<%= rwBillDetails.ClientID %>').show();
                    ClearBillDetailsFilter();
                    BindBillDetails();
                    return false;
                }

                function BindBillDetails() {
                    var masterTableView = $find("<%= rgBillDetails.ClientID %>").get_masterTableView();
                    var bil_hdr_id = $find("<%= rgOpenBills.ClientID %>").get_masterTableView().get_dataItems()[openBilItemIndex].getDataKeyValue("BIL_HDR_ID");
                    $find('<%= ralpReceipts.ClientID %>').show('<%= rgBillDetails.ClientID %>');
                    PageMethods.GetBillDetails(document.getElementById("<%= hfRecHdrId.ClientID %>").value, bil_hdr_id, masterTableView.get_currentPageIndex(), masterTableView.get_pageSize(), masterTableView.get_sortExpressions().toString(), masterTableView.get_filterExpressions().toList(), GetBillDetailsSuccess, GetBillDetailsFailure);
                }

                function GetBillDetailsSuccess(BilDetList) {
                    var rgBillDetails = $find('<%= rgBillDetails.ClientID %>').get_masterTableView();
                    if (BilDetList.length > 0) {
                        if (BilDetList[0].ErrMsg == "SUCCESS") {
                            valBilDetOnRowSel = "N";
                            $find('<%= rgBillDetails.ClientID %>').clearSelectedItems();
                            valBilDetOnRowSel = "Y";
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
                        EmptyGrid($find('<%= rgBillDetails.ClientID %>'));
                        rgBillDetails.set_virtualItemCount(0);
                    }
                    rgBillDetails_OnGridCreated($find('<%= rgBillDetails.ClientID %>'), '');
                    $find('<%= ralpReceipts.ClientID %>').hide('<%= rgBillDetails.ClientID %>');
                    $find("<%= rwBillDetails.ClientID %>").set_height(document.getElementById("<%= tblBillDetails.ClientID %>").clientHeight + 50);
                }

                function GetBillDetailsFailure(result) {
                    $find('<%= ralpReceipts.ClientID %>').hide('<%= rgBillDetails.ClientID %>');
                    alert(result.get_message());
                }

                function CalculateTotalBillDet() {
                    var sumWithPreAppAmt = 0;
                    var tableView = $find('<%= rgBillDetails.ClientID %>').get_masterTableView();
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
                            sumWithPreAppAmt = RoundNum(parseFloat(sumWithPreAppAmt) + parseFloat(app_amt) - parseFloat(hfDetAppAmt), 2);
                    }

                    if (bilOpenAmt == "")
                        bilOpenAmt = 0;
                    if (bilAppAmt == "")
                        bilAppAmt = 0;

                    $find("<%= rntbSumBilAmt.ClientID %>").set_value(bilAmt);
                    $find("<%= rntbSumOpenAmt.ClientID %>").set_value(parseFloat(bilOpenAmt) - parseFloat(sumWithPreAppAmt));
                    $find("<%= rntbSumAppAmt.ClientID %>").set_value(parseFloat(bilAppAmt) + parseFloat(sumWithPreAppAmt));
                    var rec_open_amt = $find("<%= rgOpenReceipts.ClientID %>").get_masterTableView().getCellByColumnUniqueName($find("<%= rgOpenReceipts.ClientID %>").get_masterTableView().get_dataItems()[0], "OPEN_AMOUNT");
                    rec_open_amt.innerHTML = (RoundNum(parseFloat(recOpenAmtBillDet) - parseFloat(sumWithPreAppAmt), 2)).toString().replace(/\B(?=(\d{3})+(?!\d))/g, ",");
                }

                function rgBillDetails_OnCommand(sender, args) {
                    var tableView = $find('<%= rgBillDetails.ClientID %>').get_masterTableView();
                    var rowCount = tableView.get_dataItems().length;

                    for (count = 0; count < rowCount; count++) {        // check whether any changes in the current page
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
                    BindBillDetails();
                    args.set_cancel(true);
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

                function rgBillDetails_OnRowSelected(sender, args) {
                    if (valBilDetOnRowSel == "Y") {
                        var masterTableView = sender.get_masterTableView();
                        var bil_hdr_id = masterTableView.getCellByColumnUniqueName(masterTableView.get_dataItems()[args.get_itemIndexHierarchical()], "bil_hdr_id").innerHTML;
                        var rec_hdr_id = document.getElementById("<%= hfRecHdrID.ClientID %>").value;
                        var rec_open_amt = ($find("<%= rgOpenReceipts.ClientID %>").get_masterTableView().getCellByColumnUniqueName($find("<%= rgOpenReceipts.ClientID %>").get_masterTableView().get_dataItems()[0], "OPEN_AMOUNT").innerHTML).replace(/,/g, '');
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
                    valBilDetOnRowSel = "Y";
                }

                function rgBillDetails_OnRowDeSelected(sender, args) {
                    if (valBilDetOnRowSel == "Y") {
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
                            var hfDetOpenAmt = masterTableView.get_dataItems()[args.get_itemIndexHierarchical()].findElement("hfDetOpenAmt").value.replace(/,/g, '');
                            var hfDetAppAmt = masterTableView.get_dataItems()[args.get_itemIndexHierarchical()].findElement("hfDetAppAmt").value.replace(/,/g, '');
                            if (hfDetAppAmt == "")
                                hfDetAppAmt = 0;
                            open_amt.innerHTML = (RoundNum(parseFloat(hfDetOpenAmt) + parseFloat(hfDetAppAmt), 2)).toString().replace(/\B(?=(\d{3})+(?!\d))/g, ",");
                            CalculateTotalBillDet();
                        }
                    }
                }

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

                function rgQryReceiptsList_OnRowSelected(sender, args) {
                    if ($find("<%= rwQryReceiptsList.ClientID %>").get_title() == "Reverse Receipts")
                        document.getElementById("<%= hfRevRecHdrID.ClientID %>").value = args.get_tableView().get_dataItems()[args.get_itemIndexHierarchical()].get_cell("RecHdrId").innerHTML.trim();
                    else if ($find("<%= rwQryReceiptsList.ClientID %>").get_title() == "Unapply Receipts")
                        document.getElementById("<%= hfUnappRecHdrID.ClientID %>").value = args.get_tableView().get_dataItems()[args.get_itemIndexHierarchical()].get_cell("RecHdrId").innerHTML.trim();
                    else
                        document.getElementById("<%= hfQryRecHdrID.ClientID %>").value = args.get_tableView().get_dataItems()[args.get_itemIndexHierarchical()].get_cell("RecHdrId").innerHTML.trim();
                    $find('<%= rwQryReceiptsList.ClientID %>').close();
                }

                function rgBillDetails_OnRowDataBound(sender, args) {
                    var rntbDetAppAmt = args.get_item().findControl("rntbDetAppAmt");
                    var det_max_app_amt = args.get_item().findElement("hfDetMaxAppAmt");
                    det_max_app_amt.value = args.get_dataItem()["MaxAppAmt"];
                    var hfDetOpenAmt = args.get_item().findElement("hfDetOpenAmt");
                    hfDetOpenAmt.value = args.get_dataItem()["OpenAmt"];
                    var hfDetAppAmt = args.get_item().findElement("hfDetAppAmt");
                    hfDetAppAmt.value = "";
                    if (args.get_dataItem()["AppAmt"] != null) {
                        hfDetAppAmt.value = args.get_dataItem()["AppAmt"];
                        valBilDetOnRowSel = "N";
                        sender.get_masterTableView().selectItem(args.get_item().get_itemIndexHierarchical());
                        valBilDetOnValChng = "N";
                        rntbDetAppAmt.set_value(args.get_dataItem()["AppAmt"]);
                        valBilDetOnValChng = "Y";
                    }
                    else
                        rntbDetAppAmt.set_value("");
                    if ($find("<%= rgOpenBills.ClientID %>").get_masterTableView().get_dataItems()[0].findElement("rntbAppAmt").disabled == true)
                        rntbDetAppAmt.disabled = true;
                }

                function rgQryReceiptsList_OnCommand(sender, args) {
                    if ($find("<%= rwQryReceiptsList.ClientID %>").get_title() == "Reverse Receipts")
                        BindQryRecListGrid("reverse");
                    else if ($find("<%= rwQryReceiptsList.ClientID %>").get_title() == "Unapply Receipts")
                        BindQryRecListGrid("unapply");
                    else
                        BindQryRecListGrid("query");
                    args.set_cancel(true);
                }

                function rntbAppAmt_OnValueChanged(sender, args) {
                    var rowIndex = document.getElementById(sender.get_id().replace("rntbAppAmt", "hfItemIndex")).value;
                    var masterTableView = $find("<%= rgOpenBills.ClientID %>").get_masterTableView();
                    var bil_hdr_id = masterTableView.get_dataItems()[rowIndex].getDataKeyValue("BIL_HDR_ID");
                    var rec_hdr_id = document.getElementById("<%= hfRecHdrID.ClientID %>").value;
                    var max_app_amt = parseFloat(document.getElementById(sender.get_id().replace("rntbAppAmt", "hfMaxAppAmt")).value);
                    var open_amount = parseFloat(masterTableView.getCellByColumnUniqueName(masterTableView.get_dataItems()[rowIndex], "open_amount").innerHTML.replace(/,/g, ''));
                    var applied_amount = sender.get_value();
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
                                if (restrictBillAppAmtValueChangedFlag == "N") {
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
                                masterTableView.selectItem(rowIndex);
                                var hfOpenAmt = masterTableView.get_dataItems()[rowIndex].findElement("hfOpenAmt").value;
                                var hfAppAmt = masterTableView.get_dataItems()[rowIndex].findElement("hfAppAmt").value;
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

                function rntbDetAppAmt_OnValueChanged(sender, args) {
                    if (valBilDetOnValChng == "Y") {
                        var rowIndex = sender.get_element().parentNode.parentNode.parentNode.rowIndex - 1;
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
                                var hfDetOpenAmt = masterTableView.get_dataItems()[rowIndex].findElement("hfDetOpenAmt").value.replace(/,/g, '');
                                masterTableView.getCellByColumnUniqueName(masterTableView.get_dataItems()[rowIndex], "open_amt").innerHTML = RoundNum(parseFloat(hfDetOpenAmt) + parseFloat(hfDetAppAmt) - parseFloat(applied_amount), 2);
                            }
                            else
                                masterTableView.deselectItem(rowIndex);
                        }
                    }
                    CalculateTotalBillDet();
                }

                function rbBack_OnClientClicked(sender, args) {
                    if ($find("<%= rgOpenBills.ClientID %>").get_masterTableView().get_dataItems()[openBilItemIndex].get_selected() == false && $find("<%= rntbSumAppAmt.ClientID %>").get_value() != 0)
                        valBilOnRowSel = "N";
                    
                    var tableView = $find('<%= rgBillDetails.ClientID %>').get_masterTableView();
                    var rowCount = tableView.get_dataItems().length;
                    if (rowCount == 0) {
                        $find("<%= rntbSumBilAmt.ClientID %>").set_value("");
                        $find("<%= rntbSumOpenAmt.ClientID %>").set_value("");
                        $find("<%= rntbSumAppAmt.ClientID %>").set_value("");
                    }
                    for (count = 0; count < rowCount; count++) {
                        row = tableView.get_dataItems()[count];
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

                function rbReverseRec_OnClientClicking(sender, args) {
                    if (document.getElementById("<%= hfRevRecHdrID.ClientID %>").value != 0) {
                        if (confirm("Are you sure you want to Reverse this receipt?.  Can not undo this operation.") == false)
                            args.set_cancel(true);
                    }
                    else {
                        alert("Please select a Receipt to reverse");
                        args.set_cancel(true);
                    }
                }

                function rbUnappBill_OnClientClicking(sender, args) {
                    var itemIndex = sender.get_element().parentNode.parentNode.rowIndex - 1;
                    $find("<%= rgBillsToUnapp.ClientID %>").get_masterTableView().selectItem(itemIndex);
                    var bil_hdr_id = $find("<%= rgBillsToUnapp.ClientID %>").get_masterTableView().get_dataItems()[itemIndex].getDataKeyValue("BIL_HDR_ID");
                    if (bil_hdr_id == "" || bil_hdr_id == "0") {
                        alert("Please select a Bill to unapply");
                        args.set_cancel(true);
                    }
                    else {
                        if (confirm("Are you sure you want to Unapply this Bill?") == false)
                            args.set_cancel(true);
                    }
                }

                function BillHdrsViewReturn(bil_hdr_id) {
                    document.getElementById("<%= hfQryBilHdrID.ClientID %>").value = bil_hdr_id;
                    $find("<%= rbHiddenButton.ClientID %>").click();
                }

                function RoundNum(num, length) {
                    var number = Math.round(num * Math.pow(10, length)) / Math.pow(10, length);
                    number = number.toFixed(2);
                    return number;
                }

                function rtsReceipts_OnClientTabSelecting(sender, args) {
                    var grid = $find("<%= rgReceipts.ClientID %>");
                    if (grid != null) {
                        if (grid.get_batchEditingManager() != null) {
                            if (grid.get_batchEditingManager().hasChanges(grid.get_masterTableView())) {
                                var res = confirm("There are Unsaved Changes. Are you sure you want to continue?");
                                if (res == false)
                                    args.set_cancel(true);
                            }
                        }
                    }
                    if ($find("<%= rlbBills.ClientID %>") != null) {
                        if ($find("<%= rlbBills.ClientID %>").get_items().get_count() != 0 || $find("<%= rlbBillDet.ClientID %>").get_items().get_count() != 0) {
                            if (confirm("There are unsaved changes. Are you sure you want to continue?") == false)
                                args.set_cancel(true);
                        }
                    }
                }

                function rgOpenBills_OnCommand(sender, args) {
                    if ($find("<%= rlbBills.ClientID %>").get_items().get_count() != 0 || $find("<%= rlbBillDet.ClientID %>").get_items().get_count() != 0) {
                        if (confirm("There are unsaved changes. Are you sure you want to continue?") == false)
                            args.set_cancel(true);
                    }
                }

                // Added by Karthik on 12-26-2016 for F3 option.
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

                function rcbGroup_onkeyDown(sender, eve) {                   
                    if (eve.keyCode == '<%= Resources.ShortCutKeys.CopyField %>') {
                        var masterTableView = $find("<%= rgReceipts.ClientID %>").get_masterTableView();
                        var grp_name, rep_loc_id, rep_loc_code, grp_num, interface_pty_num;

                        if (GetSelectedItem() == false)
                            return false;

                        sender.control.clearSelection();
                        sender.control.get_items().clear();

                        if (selectedItem.get_itemIndexHierarchical() < 0) {
                            grp_name = masterTableView.getCellByColumnUniqueName(selectedItem, "GRP_ID").children[0].innerHTML;
                            rep_loc_id = masterTableView.getCellByColumnUniqueName(selectedItem, "REP_LOC_ID").children[0].innerHTML;
                            rep_loc_code = masterTableView.getCellByColumnUniqueName(selectedItem, "REP_LOC_CODE").children[0].innerHTML;
                            grp_num = masterTableView.getCellByColumnUniqueName(selectedItem, "GRP_NUM").children[0].innerHTML;                           
                            interface_pty_num = masterTableView.getCellByColumnUniqueName(selectedItem, "REPORTING_LOCATIONS.INTERFACE_PTY_NUM").children[0].children[0].innerHTML;
                        }
                        else {
                            grp_name = masterTableView.getCellByColumnUniqueName(selectedItem, "GRP_ID").children[0].children[0].innerHTML;
                            rep_loc_id = masterTableView.getCellByColumnUniqueName(selectedItem, "REP_LOC_ID").children[0].children[0].innerHTML;
                            rep_loc_code = masterTableView.getCellByColumnUniqueName(selectedItem, "REP_LOC_CODE").children[0].children[0].innerHTML;
                            grp_num = masterTableView.getCellByColumnUniqueName(selectedItem, "GRP_NUM").children[0].children[0].innerHTML;
                            interface_pty_num = masterTableView.getCellByColumnUniqueName(selectedItem, "REPORTING_LOCATIONS.INTERFACE_PTY_NUM").children[0].children[0].innerHTML;
                        }

                        sender.control.set_text(grp_name);
                        $find(sender.control.get_id().replace("GRP_ID_rcbGroup", "REP_LOC_ID_rtbRepLocID")).set_value(rep_loc_id);
                        $find(sender.control.get_id().replace("GRP_ID_rcbGroup", "REP_LOC_CODE_rtbRepLoc")).set_value(rep_loc_code);
                        $find(sender.control.get_id().replace("GRP_ID_rcbGroup", "REPORTING_LOCATIONS.INTERFACE_PTY_NUM_rtbInterfacePtyNum")).set_value(interface_pty_num);
                        document.getElementById(sender.control.get_id().replace("GRP_ID_rcbGroup", "GRP_NUM_lblEdGrpNum")).innerHTML = grp_num;
                        eve.preventDefault();
                    }
                }

                function rtbDocNum_onkeyDown(sender, eve) {
                    if (eve.keyCode == '<%= Resources.ShortCutKeys.CopyField %>') {
                        var masterTableView = $find("<%= rgReceipts.ClientID %>").get_masterTableView();
                        var doc_num;

                        if (GetSelectedItem() == false)
                            return false;

                        if (selectedItem.get_itemIndexHierarchical() < 0)
                            doc_num = masterTableView.getCellByColumnUniqueName(selectedItem, "DOCUMENT_NUM").children[0].innerHTML;
                        else
                            doc_num = masterTableView.getCellByColumnUniqueName(selectedItem, "DOCUMENT_NUM").children[0].children[0].innerHTML;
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

                        if (selectedItem.get_itemIndexHierarchical() < 0)
                            pay_type = masterTableView.getCellByColumnUniqueName(selectedItem, "PAYMENT_TYPE").children[0].innerHTML;
                        else
                            pay_type = masterTableView.getCellByColumnUniqueName(selectedItem, "PAYMENT_TYPE").children[0].children[0].innerHTML;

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

                        if (selectedItem.get_itemIndexHierarchical() < 0)
                            amount = masterTableView.getCellByColumnUniqueName(selectedItem, "AMOUNT").children[0].innerHTML;
                        else
                            amount = masterTableView.getCellByColumnUniqueName(selectedItem, "AMOUNT").children[0].children[0].innerHTML;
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

                        if (selectedItem.get_itemIndexHierarchical() < 0)
                            memo = masterTableView.getCellByColumnUniqueName(selectedItem, "MEMO").children[0].innerHTML;
                        else
                            memo = masterTableView.getCellByColumnUniqueName(selectedItem, "MEMO").children[0].children[0].innerHTML;
                        if (memo == "&nbsp;")
                            memo = "";
                        sender.control.set_value(memo);
                        eve.preventDefault();
                    }
                }

                function rgReceipts_onkeydown(sender, eve) {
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

                function rgBillsToUnapp_OnGridCreated(sender, args) {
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
                    var decideHeight;
                    if ($telerik.findElement(sender.get_element(), "lbUnappBilFilter").innerHTML == "Show Filter")
                        decideHeight = browserWinHeight - 255;
                    else
                        decideHeight = browserWinHeight - 287;
                    if (decideHeight > dataHeight)
                        scrollArea.style.height = dataHeight + 17 + "px";
                    else
                        scrollArea.style.height = decideHeight + "px";
                }

                function rtbBatchDate_OnBlur(sender, args) {
                    if (sender.get_value().indexOf("%") < 0 && sender.get_value().indexOf("-") < 0) {
                        if (sender.get_value().length >= 6) {
                            sender.set_value(sender.get_value().substring(0, 2) + "-" + sender.get_value().substring(2, 4) + "-" + sender.get_value().substring(4));
                        }
                    }
                }

                function rtbGLDate_OnBlur(sender, args) {
                    if (sender.get_value().indexOf("%") < 0 && sender.get_value().indexOf("-") < 0) {
                        if (sender.get_value().length >= 6) {
                            sender.set_value(sender.get_value().substring(0, 2) + "-" + sender.get_value().substring(2, 4) + "-" + sender.get_value().substring(4));
                        }
                    }
                }
            </script>
        </telerik:RadScriptBlock>
        <table id="tblReceipts" runat="server" width="100%">
            <tr>
                <td>
                    <telerik:RadTabStrip ID="rtsReceipts" runat="server" MultiPageID="rmReceipts" AutoPostBack="true"
                        OnClientTabSelecting="rtsReceipts_OnClientTabSelecting" ResolvedRenderMode="Classic"
                        SelectedIndex="0">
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
                    <telerik:RadMultiPage ID="rmReceipts" runat="server" Width="100%" SelectedIndex="0"
                        RenderSelectedPageOnly="true">
                        <telerik:RadPageView ID="rpvReceiptBatches" runat="server" Width="100%">
                            <table id="tblReceiptsBatches" runat="server" width="100%" style="table-layout: fixed;">
                                <tr>
                                    <td>
                                        <telerik:RadDataForm ID="rdfReceiptBatches" runat="server" DataSourceCount="0" ResolvedRenderMode="Classic"
                                            DataKeyNames="REC_BCH_ID" ValidationSettings-ValidationGroup="vgReceiptBatches">
                                            <ItemTemplate>
                                            </ItemTemplate>
                                            <InsertItemTemplate>
                                                <table style="white-space: nowrap;">
                                                    <tr>
                                                        <td>
                                                        </td>
                                                        <td>
                                                            <asp:Label ID="lblDate" runat="server" Text="Date" Font-Bold="true"></asp:Label>
                                                        </td>
                                                        <td>
                                                            <asp:Label ID="lblDescription" runat="server" Text="Description" Font-Bold="true"></asp:Label>
                                                        </td>
                                                        <td>
                                                            <asp:Label ID="lblGLDate" runat="server" Text="GL Date" Font-Bold="true"></asp:Label>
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
                                                            <telerik:RadDatePicker ID="rdpBatchDate" runat="server" Width="100px" SelectedDate='<%# Bind("REC_BCH_DATE") %>'>
                                                                <DateInput ID="rdiBatchDate" DateFormat="MM-dd-yyyy" runat="server" TabIndex="11">
                                                                </DateInput>
                                                            </telerik:RadDatePicker>
                                                            <br />
                                                            <asp:RequiredFieldValidator ID="rfvBatchDate" runat="server" ControlToValidate="rdpBatchDate"
                                                                Display="Dynamic" ForeColor="Red" ErrorMessage="Please select Batch Date" ValidationGroup="vgReceiptBatches"></asp:RequiredFieldValidator>
                                                        </td>
                                                        <td valign="top">
                                                            <telerik:RadTextBox ID="rtbDesc" runat="server" Text='<%# Bind("DESCRIPTION") %>'
                                                                MaxLength="80" Style="text-transform: uppercase;" TabIndex="12">
                                                            </telerik:RadTextBox>
                                                            <br />
                                                            <asp:RequiredFieldValidator ID="rfvDesc" runat="server" ControlToValidate="rtbDesc"
                                                                Display="Dynamic" ForeColor="Red" ErrorMessage="Please enter Description" ValidationGroup="vgReceiptBatches"></asp:RequiredFieldValidator>
                                                        </td>
                                                        <td valign="top">
                                                            <telerik:RadDateInput ID="rdiGLDate" runat="server" Width="100px" SelectedDate='<%# Bind("GL_DATE") %>'
                                                                DateFormat="MM-dd-yyyy" ReadOnly="true" onkeydown="PreventBackSpaceTemp(this,event);">
                                                            </telerik:RadDateInput>
                                                        </td>
                                                        <td valign="top">
                                                            <telerik:RadComboBox ID="rcbBankAcc" runat="server" DataTextField="BNK_ACC_CODE"
                                                                HighlightTemplatedItems="true" MarkFirstMatch="true" OnClientKeyPressing="OnClientKeyPressing"
                                                                DropDownWidth="400px" OnClientSelectedIndexChanged="rcbBankAcc_OnClientSelectedIndexChanged"
                                                                Filter="StartsWith" ChangeTextOnKeyBoardNavigation="true" EmptyMessage="Select"
                                                                DataValueField="BNK_ACC_ID" DataSourceID="sdsBankAcc" SelectedValue='<%# Bind("BNK_ACC_ID") %>'
                                                                TabIndex="13">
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
                                                                Display="Dynamic" ForeColor="Red" ErrorMessage="Please select Bank" ValidationGroup="vgReceiptBatches"></asp:RequiredFieldValidator>
                                                        </td>
                                                        <td valign="top">
                                                            <telerik:RadTextBox ID="rtbBankDesc" runat="server" Text='<%# Eval("BANK_ACCOUNTS.DESCRIPTION") %>'
                                                                ReadOnly="true" Width="200px" onkeydown="PreventBackSpaceTemp(this,event);">
                                                            </telerik:RadTextBox>
                                                        </td>
                                                        <td valign="top" style="padding-left: 10px;">
                                                            <telerik:RadButton ID="rbInsert" runat="server" Text="Save" CommandName="PerformInsert"
                                                                Width="50px" TabIndex="14" ValidationGroup="vgReceiptBatches">
                                                            </telerik:RadButton>
                                                            <telerik:RadButton ID="rbCancel" runat="server" Text="Cancel" CommandName="Cancel"
                                                                Width="50px" TabIndex="15">
                                                            </telerik:RadButton>
                                                        </td>
                                                    </tr>
                                                </table>
                                            </InsertItemTemplate>
                                            <EditItemTemplate>
                                                <table style="white-space: nowrap;">
                                                    <tr>
                                                        <td>
                                                        </td>
                                                        <td>
                                                        </td>
                                                        <td>
                                                            <asp:Label ID="lblDate" runat="server" Text="Date" Font-Bold="true"></asp:Label>
                                                        </td>
                                                        <td>
                                                            <asp:Label ID="lblDescription" runat="server" Text="Description" Font-Bold="true"></asp:Label>
                                                        </td>
                                                        <td>
                                                            <asp:Label ID="lblGLDate" runat="server" Text="GL Date" Font-Bold="true"></asp:Label>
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
                                                                CommandName="InitInsert" ToolTip="Add" OnClientClick="return lbRecClearFilter_OnClientClick(this)" />
                                                        </td>
                                                        <td valign="top">
                                                            <telerik:RadDatePicker ID="rdpBatchDate" runat="server" Width="100px" SelectedDate='<%# Bind("REC_BCH_DATE") %>'>
                                                                <DateInput ID="rdiBatchDate" DateFormat="MM-dd-yyyy" runat="server" TabIndex="11">
                                                                </DateInput>
                                                            </telerik:RadDatePicker>
                                                            <br />
                                                            <asp:RequiredFieldValidator ID="rfvBatchDate" runat="server" ControlToValidate="rdpBatchDate"
                                                                Display="Dynamic" ForeColor="Red" ErrorMessage="Please select Batch Date" ValidationGroup="vgReceiptBatches"></asp:RequiredFieldValidator>
                                                        </td>
                                                        <td valign="top">
                                                            <telerik:RadTextBox ID="rtbDesc" runat="server" Text='<%# Bind("DESCRIPTION") %>'
                                                                MaxLength="80" Style="text-transform: uppercase;" TabIndex="12">
                                                            </telerik:RadTextBox>
                                                            <br />
                                                            <asp:RequiredFieldValidator ID="rfvDesc" runat="server" ControlToValidate="rtbDesc"
                                                                Display="Dynamic" ForeColor="Red" ErrorMessage="Please enter Description" ValidationGroup="vgReceiptBatches"></asp:RequiredFieldValidator>
                                                        </td>
                                                        <td valign="top">
                                                            <telerik:RadDateInput ID="rdiGLDate" runat="server" Width="100px" SelectedDate='<%# Bind("GL_DATE") %>'
                                                                DateFormat="MM-dd-yyyy" ReadOnly="true" onkeydown="PreventBackSpaceTemp(this,event);">
                                                            </telerik:RadDateInput>
                                                        </td>
                                                        <td valign="top">
                                                            <telerik:RadComboBox ID="rcbBankAcc" runat="server" DataTextField="BNK_ACC_CODE"
                                                                HighlightTemplatedItems="true" MarkFirstMatch="true" OnClientKeyPressing="OnClientKeyPressing"
                                                                DropDownWidth="400px" OnClientSelectedIndexChanged="rcbBankAcc_OnClientSelectedIndexChanged"
                                                                Filter="StartsWith" ChangeTextOnKeyBoardNavigation="true" EmptyMessage="Select"
                                                                DataValueField="BNK_ACC_ID" DataSourceID="sdsBankAcc" SelectedValue='<%# Bind("BNK_ACC_ID") %>'
                                                                TabIndex="13">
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
                                                                Display="Dynamic" ForeColor="Red" ErrorMessage="Please select Bank" ValidationGroup="vgReceiptBatches"></asp:RequiredFieldValidator>
                                                        </td>
                                                        <td>
                                                            <telerik:RadTextBox ID="rtbBankDesc" runat="server" Text='<%# Eval("BANK_ACCOUNTS.DESCRIPTION") %>'
                                                                ReadOnly="true" Width="200px" onkeydown="PreventBackSpaceTemp(this,event);">
                                                            </telerik:RadTextBox>
                                                        </td>
                                                        <td valign="top">
                                                            <telerik:RadButton ID="rbRecBatPrint" runat="server" Text="Print" Width="50px" OnClientClicking="rbRecBatPrint_OnClientClicking"
                                                                TabIndex="14" AutoPostBack="false">
                                                            </telerik:RadButton>
                                                        </td>
                                                        <td valign="top" style="padding-left: 10px;">
                                                            <telerik:RadButton ID="rbUpdate" runat="server" Text="Update" CommandName="Update"
                                                                Width="50px" TabIndex="15" ValidationGroup="vgReceiptBatches" OnClientClicking="rb_OnClientClicking">
                                                            </telerik:RadButton>
                                                            <telerik:RadButton ID="rbCancel" runat="server" Text="Cancel" CommandName="Cancel"
                                                                Width="50px" TabIndex="16" OnClientClicking="rb_OnClientClicking">
                                                            </telerik:RadButton>
                                                            <telerik:RadButton ID="rbDelete" runat="server" Text="Delete" CommandName="Delete"
                                                                Width="50px" TabIndex="17" ValidationGroup="vgReceiptBatches" OnClientClicking="rb_OnClientClicking">
                                                            </telerik:RadButton>
                                                        </td>
                                                    </tr>
                                                </table>
                                            </EditItemTemplate>
                                        </telerik:RadDataForm>
                                        <asp:EntityDataSource ID="edsReceiptBatches" runat="server" DefaultContainerName="AccReceipts"
                                            EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                                            EntitySetName="RECEIPT_BATCHES" Include="BANK_ACCOUNTS" Where="it.REC_BCH_ID=0">
                                        </asp:EntityDataSource>
                                        <asp:SqlDataSource ID="sdsBankAcc" runat="server" ProviderName="System.Data.OracleClient"
                                            SelectCommand="SELECT 
                                                                ba.bnk_acc_id
                                                                ,ba.bnk_acc_code
                                                                ,ba.bnk_acc_num
                                                                ,ba.description
                                                            FROM
                                                                bank_accounts ba
                                                            WHERE
                                                                ba.bnk_acc_code IN ('MAIN','CITIBANK')
                                                            ORDER BY    
                                                                ba.bnk_acc_code"></asp:SqlDataSource>
                                        <telerik:RadButton ID="rbFile" runat="server" Style="display: none;">
                                        </telerik:RadButton>
                                        <asp:HiddenField ID="hfReportName" runat="server" Value="" />
                                    </td>
                                </tr>
                                <tr>
                                    <td>
                                        <telerik:RadGrid ID="rgReceipts" runat="server" Width="100%" AutoGenerateColumns="False"
                                            AllowSorting="True" AllowAutomaticInserts="True" AllowFilteringByColumn="false"
                                            AllowAutomaticDeletes="true" GroupPanelPosition="Top" AllowAutomaticUpdates="true"
                                            ResolvedRenderMode="Classic" onkeydown="rgReceipts_onkeydown(this, event);">
                                            <ValidationSettings ValidationGroup="vgReceipts" />
                                            <ClientSettings>
                                                <Scrolling AllowScroll="true" UseStaticHeaders="true" FrozenColumnsCount="4" />
                                                <Selecting AllowRowSelect="true" />
                                                <ClientEvents OnGridCreated="rgReceipts_OnGridCreated" OnCommand="rgReceipts_OnCommand"
                                                    OnBatchEditOpened="rgReceipts_OnBatchEditOpened" OnBatchEditClosed="rgReceipts_OnBatchEditClosed"
                                                    OnRowDeleted="rgReceipts_OnRowDeleted" OnRowDeleting="rgReceipts_OnRowDeleting" />                                                
                                            </ClientSettings>
                                            <MasterTableView DataKeyNames="REC_HDR_ID" EditMode="Batch" AllowMultiColumnSorting="true"
                                                TableLayout="Fixed" ClientDataKeyNames="REC_HDR_ID,ADVANCE_PAYMENT" CommandItemDisplay="Top"
                                                CommandItemSettings-AddNewRecordText="Add Receipt">
                                                <BatchEditingSettings EditType="Row" />
                                                <CommandItemTemplate>
                                                    <table width="100%" runat="server">
                                                        <tr>
                                                            <td id="tdAddNewRecord" runat="server" style="width: 20px">
                                                                <asp:ImageButton ID="ibAddNewRecord" runat="server" ImageUrl="~\Picture\AddRecord.gif"
                                                                    OnClientClick="return RecInsert_Click(this);" />
                                                            </td>
                                                            <td style="width: 70px">
                                                                <asp:LinkButton ID="lbAddNewRecord" runat="server" Text="Add Receipt" OnClientClick="return RecInsert_Click(this);"></asp:LinkButton>
                                                            </td>
                                                            <td style="width: 20px">
                                                                <asp:ImageButton ID="ibSaveChanges" runat="server" ImageUrl="~\Picture\Save.gif"
                                                                    OnClientClick="return ibSaveChanges_OnClientClick(this)" />
                                                            </td>
                                                            <td style="width: 75px">
                                                                <asp:LinkButton ID="lbSaveChanges" runat="server" Text="Save Changes" OnClientClick="return ibSaveChanges_OnClientClick(this)"></asp:LinkButton>
                                                            </td>
                                                            <td style="width: 20px">
                                                                <asp:ImageButton ID="ibCancelChanges" runat="server" ImageUrl="~\Picture\Cancel.gif"
                                                                    OnClientClick="return ibCancelChanges_OnClientClick(this)" />
                                                            </td>
                                                            <td style="white-space: nowrap;">
                                                                <asp:LinkButton ID="lbCancelChanges" runat="server" Text="Cancel Changes" OnClientClick="return ibCancelChanges_OnClientClick(this)"></asp:LinkButton>
                                                            </td>
                                                            <td style="width: 70px" align="right">
                                                                <asp:LinkButton ID="lbRecClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                                    OnClientClick="return lbRecClearFilter_OnClientClick(this)"></asp:LinkButton>
                                                            </td>
                                                            <td style="width: 65px" align="right">
                                                                <asp:LinkButton ID="lbRecFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"
                                                                    OnClientClick="return lbRecClearFilter_OnClientClick(this)"></asp:LinkButton>
                                                            </td>
                                                            <td style="width: 20px" align="right">
                                                                <asp:ImageButton ID="ibRefreshButton" runat="server" ToolTip="Refresh" ImageUrl="~\Picture\Refresh.png"
                                                                    OnClientClick="return lbRecClearFilter_OnClientClick(this)" />
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </CommandItemTemplate>
                                                <Columns>
                                                    <telerik:GridTemplateColumn DataField="ADVANCE_PAYMENT" FilterControlAltText="Filter ADVANCE_PAYMENT column"
                                                        HeaderText="Adv?" SortExpression="ADVANCE_PAYMENT" UniqueName="ADVANCE_PAYMENT"
                                                        AllowFiltering="true" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                        <EditItemTemplate>
                                                            <asp:CheckBox ID="cbAdvPay" runat="server" Style="text-align: center;" Width="40px"
                                                                TabIndex="21" Checked='<%# If(Eval("ADVANCE_PAYMENT") Is DBNull.Value,"False",IIF(Eval("ADVANCE_PAYMENT")="Y","True","False")) %>' />
                                                        </EditItemTemplate>
                                                        <ItemTemplate>
                                                            <asp:CheckBox ID="cbAdvPay" runat="server" Width="40px" Checked='<%# If(Eval("ADVANCE_PAYMENT") Is DBNull.Value,"False",IIF(Eval("ADVANCE_PAYMENT")="Y","True","False")) %>'
                                                                Enabled="false" />
                                                        </ItemTemplate>
                                                        <FilterTemplate>
                                                            <telerik:RadComboBox ID="rcbAdvPay" runat="server" Width="60px" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("ADVANCE_PAYMENT").CurrentFilterValue %>'
                                                                OnClientSelectedIndexChanged="rcbAdvPay_OnClientSelectedIndexChanged">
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
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                            Width="75px" />
                                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="REPORTING_LOCATIONS.GROUPS.NAME" FilterControlAltText="Filter TemplateColumn column"
                                                        AutoPostBackOnFilter="true" HeaderText="Group" UniqueName="GRP_ID" FilterControlWidth="260px"
                                                        SortExpression="REPORTING_LOCATIONS.GROUPS.NAME">
                                                        <EditItemTemplate>
                                                            <telerik:RadComboBox ID="rcbGroup" runat="server" AppendDataBoundItems="true" DataValueField="rep_loc_id"
                                                                Width="250px" DropDownWidth="550px" EnableLoadOnDemand="true" TabIndex="22" MarkFirstMatch="true"
                                                                DataTextField="name" OnClientItemsRequesting="rcbGroup_OnClientItemsRequesting"
                                                                OnClientDropDownClosed="rcbGroup_OnClientDropDownClosed" OnClientItemsRequested="rcbGroup_OnClientItemsRequested"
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
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblGroup" runat="server" Text='<%# Eval("REPORTING_LOCATIONS.GROUPS.NAME") %>'
                                                                SkinID="NoBold"></asp:Label>
                                                        </ItemTemplate>
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="300px" />
                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="REPORTING_LOCATIONS.GROUPS.GRP_NUM" FilterControlAltText="Filter TemplateColumn1 column"
                                                        AutoPostBackOnFilter="true" HeaderText="Group Num" UniqueName="GRP_NUM" FilterControlWidth="90px"
                                                        SortExpression="REPORTING_LOCATIONS.GROUPS.GRP_NUM">
                                                        <EditItemTemplate>
                                                            <asp:Label ID="lblEdGrpNum" runat="server" SkinID="NoBold"></asp:Label>
                                                        </EditItemTemplate>
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblGrpNum" runat="server" Text='<%# Eval("REPORTING_LOCATIONS.GROUPS.GRP_NUM") %>'
                                                                SkinID="NoBold"></asp:Label>
                                                        </ItemTemplate>
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="130px" />
                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="DOCUMENT_NUM" FilterControlAltText="Filter TemplateColumn2 column"
                                                        AutoPostBackOnFilter="true" HeaderText="Chk/Doc Num" UniqueName="DOCUMENT_NUM"
                                                        FilterControlWidth="90px" SortExpression="DOCUMENT_NUM">
                                                        <EditItemTemplate>
                                                            <telerik:RadTextBox ID="rtbDocNum" runat="server" Text='<%# Bind("DOCUMENT_NUM") %>'
                                                                Style="text-transform: uppercase;" Width="110px" MaxLength="10" TabIndex="23"
                                                                onkeydown="return rtbDocNum_onkeyDown(this, event);">
                                                                <ClientEvents OnBlur="rtbDocNum_OnBlur" />
                                                            </telerik:RadTextBox>
                                                            <br />
                                                            <asp:RequiredFieldValidator ID="rfvDocNum" runat="server" ControlToValidate="rtbDocNum"
                                                                Display="Dynamic" ForeColor="Red" ValidationGroup="vgReceipts">Pls enter Doc Num</asp:RequiredFieldValidator>
                                                        </EditItemTemplate>
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblDocNum" runat="server" Text='<%# Eval("DOCUMENT_NUM") %>' SkinID="NoBold"></asp:Label>
                                                        </ItemTemplate>
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="130px" />
                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="PAYMENT_TYPE" FilterControlAltText="Filter TemplateColumn3 column"
                                                        AutoPostBackOnFilter="true" HeaderText="Payment Type" UniqueName="PAYMENT_TYPE"
                                                        FilterControlWidth="70px" SortExpression="PAYMENT_TYPE">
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
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblPymType" runat="server" Text='<%# Eval("PAYMENT_TYPE") %>' SkinID="NoBold"></asp:Label>
                                                        </ItemTemplate>
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="110px" />
                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="AMOUNT" FilterControlAltText="Filter TemplateColumn4 column"
                                                        AutoPostBackOnFilter="true" HeaderText="Amount" UniqueName="AMOUNT" FilterControlWidth="80px"
                                                        SortExpression="AMOUNT">
                                                        <EditItemTemplate>
                                                            <telerik:RadNumericTextBox ID="rntbAmount" runat="server" DbValue='<%# Bind("AMOUNT") %>'
                                                                MaxLength="12" Width="100px" TabIndex="25" onkeydown="return rntbAmount_onkeyDown(this, event);">
                                                                <EnabledStyle HorizontalAlign="Right" />
                                                            </telerik:RadNumericTextBox>
                                                            <asp:RequiredFieldValidator ID="rfvAmount" runat="server" ControlToValidate="rntbAmount"
                                                                Display="Dynamic" ForeColor="Red" ValidationGroup="vgReceipts">Please enter Amount</asp:RequiredFieldValidator>
                                                        </EditItemTemplate>
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblAmount" runat="server" Text='<%# Eval("AMOUNT","{0:N}") %>' SkinID="NoBold"></asp:Label>
                                                        </ItemTemplate>
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="120px" />
                                                        <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="REPORTING_LOCATIONS.REP_LOC_CODE" FilterControlAltText="Filter TemplateColumn5 column"
                                                        AutoPostBackOnFilter="true" HeaderText="Location" UniqueName="REP_LOC_CODE" FilterControlWidth="80px"
                                                        SortExpression="REPORTING_LOCATIONS.REP_LOC_CODE">
                                                        <EditItemTemplate>
                                                            <telerik:RadTextBox ID="rtbRepLoc" runat="server" ReadOnly="true" Width="100px" onkeydown="PreventBackSpaceTemp(this,event);">
                                                            </telerik:RadTextBox>
                                                        </EditItemTemplate>
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblRepLocCode" runat="server" Text='<%# Eval("REPORTING_LOCATIONS.REP_LOC_CODE") %>'
                                                                SkinID="NoBold"></asp:Label>
                                                        </ItemTemplate>
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="120px" />
                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="REP_LOC_ID" FilterControlAltText="Filter TemplateColumn5 column"
                                                        HeaderText="Location" UniqueName="REP_LOC_ID">
                                                        <EditItemTemplate>
                                                            <telerik:RadTextBox ID="rtbRepLocID" runat="server">
                                                            </telerik:RadTextBox>
                                                        </EditItemTemplate>
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblRepLocCodeID" runat="server" Text='<%# Eval("REP_LOC_ID") %>' SkinID="NoBold"></asp:Label>
                                                        </ItemTemplate>
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="0px" />
                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="MEMO" FilterControlAltText="Filter TemplateColumn8 column"
                                                        AutoPostBackOnFilter="true" HeaderText="Comment" UniqueName="MEMO" FilterControlWidth="220px"
                                                        SortExpression="MEMO">
                                                        <EditItemTemplate>
                                                            <telerik:RadTextBox ID="rtbComment" runat="server" Text='<%# Bind("MEMO") %>' Width="245px"
                                                                TabIndex="26" onkeydown="return rtbComment_onkeyDown(this, event);" MaxLength="80">
                                                            </telerik:RadTextBox>
                                                        </EditItemTemplate>
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblComment" runat="server" Text='<%# Eval("MEMO") %>' SkinID="NoBold"></asp:Label>
                                                        </ItemTemplate>
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="260px" />
                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="true" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="REPORTING_LOCATIONS.INTERFACE_PTY_NUM" FilterControlAltText="Filter TemplateColumn6 column"
                                                        HeaderText="Interface Pty Num" UniqueName="REPORTING_LOCATIONS.INTERFACE_PTY_NUM">
                                                        <EditItemTemplate>
                                                            <telerik:RadTextBox ID="rtbInterfacePtyNum" runat="server">
                                                            </telerik:RadTextBox>
                                                        </EditItemTemplate>
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblInterfacePtyNum" runat="server" Text='<%# Eval("REPORTING_LOCATIONS.INTERFACE_PTY_NUM") %>' SkinID="NoBold"></asp:Label>
                                                        </ItemTemplate>
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="0px" />
                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" />
                                                    </telerik:GridTemplateColumn>                                                    
                                                    <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" UniqueName="Delete"
                                                        ConfirmTextFormatString="Are you sure you want to delete - {0}?" ConfirmTextFields="REPORTING_LOCATIONS.GROUPS.NAME">
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="35px" Wrap="True" />
                                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="35px" Wrap="True" />
                                                    </telerik:GridButtonColumn>
                                                </Columns>
                                            </MasterTableView>
                                        </telerik:RadGrid>
                                        <asp:EntityDataSource ID="edsReceipts" runat="server" Include="REPORTING_LOCATIONS.GROUPS"
                                            DefaultContainerName="AccReceipts" EnableDelete="True" EnableFlattening="False"
                                            EnableInsert="True" EnableUpdate="True" EntitySetName="RECEIPT_HDRS">
                                        </asp:EntityDataSource>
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
                                                    <asp:Label ID="lblAppLocation" runat="server" Text="Location" Font-Bold="true"></asp:Label>
                                                </td>
                                                <td>
                                                    <asp:Label ID="lblAppDescription" runat="server" Text="Description" Font-Bold="true"></asp:Label>
                                                </td>
                                            </tr>
                                            <tr>
                                                <td style="width:20px;">
                                                    <asp:ImageButton ID="ibSearchRepLoc" runat="server" ImageUrl="~/Picture/FindImage.jpg"
                                                        ToolTip="Search Location" Width="18px" Height="18px" OnClientClick="return ibSearchRepLoc_OnClientClick(this);" />
                                                </td>
                                                <td>
                                                    <telerik:RadComboBox ID="rcbAppGroup" runat="server" AppendDataBoundItems="true" 
                                                        DataValueField="rep_loc_id" Width="170px" DropDownWidth="550px" EnableLoadOnDemand="true" Filter="StartsWith"
                                                        TabIndex="22" MarkFirstMatch="true" DataTextField="name" OnClientItemsRequesting="rcbGroup_OnClientItemsRequesting"
                                                        OnClientSelectedIndexChanged="rcbAppGroup_OnClientSelectedIndexChanged" OnClientItemsRequested="rcbAppGroup_OnClientItemsRequested"
                                                        ChangeTextOnKeyBoardNavigation="true" OnClientKeyPressing="OnClientKeyPressing" OnClientSelectedIndexChanging="rcbAppGroup_OnClientSelectedIndexChanging"
                                                        AutoPostBack="false" HighlightTemplatedItems="true" OnClientDropDownClosed="rcbAppGroup_OnClientDropDownClosed">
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
                                                </td>
                                                <td>
                                                    <telerik:RadTextBox ID="rtbAppName" runat="server" Text='<%# Bind("NAME") %>' Width="200px"
                                                        ReadOnly="true" onkeydown="PreventBackSpaceTemp(this,event);">
                                                    </telerik:RadTextBox>
                                                </td>
                                                <td>
                                                    <telerik:RadTextBox ID="rtbAppLocation" runat="server" Text='<%# Bind("REP_LOC_CODE") %>'
                                                        ReadOnly="true" onkeydown="PreventBackSpaceTemp(this,event);" Width="100px">
                                                    </telerik:RadTextBox>
                                                </td>
                                                <td>
                                                    <telerik:RadTextBox ID="rtbAppDesc" runat="server" Text='<%# Bind("DESCRIPTION") %>'
                                                        ReadOnly="true" onkeydown="PreventBackSpaceTemp(this,event);" Width="150px">
                                                    </telerik:RadTextBox>
                                                    <asp:Button ID="btnHiddenForRepLoc" runat="server" style="display:none;" />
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
                                        <telerik:RadGrid ID="rgOpenReceipts" runat="server" Width="100%" AutoGenerateColumns="False"
                                            AllowSorting="false" GroupPanelPosition="Top" ResolvedRenderMode="Classic">
                                            <ClientSettings>
                                                <Scrolling FrozenColumnsCount="3" AllowScroll="true" UseStaticHeaders="true" />
                                                <ClientEvents OnGridCreated="rgBatches_OnGridCreated" />
                                            </ClientSettings>
                                            <MasterTableView DataKeyNames="REC_HDR_ID,OPEN_AMOUNT,APPLIED_AMOUNT" TableLayout="Fixed">
                                                <Columns>
                                                    <telerik:GridBoundColumn DataField="DOCUMENT_NUM" FilterControlAltText="Filter column column"
                                                        HeaderText="Doc" UniqueName="DOCUMENT_NUM">
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="100px" />
                                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="REC_BCH_DATE" FilterControlAltText="Filter column column"
                                                        HeaderText="Recd Date" UniqueName="REC_BCH_DATE">
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="100px" />
                                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="GL_DATE" FilterControlAltText="Filter column column"
                                                        HeaderText="GL Date" UniqueName="GL_DATE">
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="100px" />
                                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="AMOUNT" FilterControlAltText="Filter column column"
                                                        HeaderText="Recd Amt" UniqueName="AMOUNT" DataFormatString="{0:N}">
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="100px" />
                                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Right" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="OPEN_AMOUNT" FilterControlAltText="Filter column column"
                                                        HeaderText="Open Amt" UniqueName="OPEN_AMOUNT" DataFormatString="{0:N}">
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="100px" />
                                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Right" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="APPLIED_AMOUNT" FilterControlAltText="Filter column column"
                                                        HeaderText="Applied Amt" UniqueName="APPLIED_AMOUNT" DataFormatString="{0:N}">
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="100px" />
                                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Right" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="MEMO" FilterControlAltText="Filter column column"
                                                        HeaderText="Comment" UniqueName="MEMO">
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="200px" />
                                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="PAYMENT_TYPE" FilterControlAltText="Filter column column"
                                                        HeaderText="Payment Type" UniqueName="PAYMENT_TYPE">
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="100px" />
                                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" />
                                                    </telerik:GridBoundColumn>
                                                </Columns>
                                            </MasterTableView>
                                        </telerik:RadGrid>
                                        <asp:SqlDataSource ID="sdsOpenReceipts" runat="server" ProviderName="System.Data.OracleClient"
                                            SelectCommand=" SELECT
                                                            rh.document_num
                                                            ,rh.rec_hdr_id
                                                            ,NVL(rh.amount,0) amount
                                                            ,rh.memo
                                                            ,rh.payment_type
                                                            ,rh.rec_hdr_id
                                                            ,rh.rep_loc_id
                                                            ,TO_CHAR(rb.rec_bch_date,'MM-dd-yyyy') rec_bch_date
                                                            ,TO_CHAR(rb.gl_date,'MM-dd-yyyy') gl_date
                                                            ,(select rct_pkg.rct_applied_amt(rh.rec_hdr_id) from dual) applied_amount
                                                            ,(select rct_pkg.rct_unapplied_amt(rh.rec_hdr_id) from dual) open_amount
                                                        FROM
                                                            receipt_hdrs rh
                                                            JOIN receipt_batches rb ON(rb.rec_bch_id=rh.rec_bch_id)
                                                        WHERE
                                                            rh.rec_hdr_id=:P_REC_HDR_ID
                                                            AND rh.reversal_rec_hdr_id IS NULL
                                                            AND rct_pkg.rct_is_open(rh.rec_hdr_id)='TRUE'                                                           
                                                            AND rb.rec_bch_date &gt; TO_DATE('31-DEC-04','DD-MON-RR')
                                                            ">
                                            <SelectParameters>
                                                <asp:ControlParameter ControlID="hfRecHdrID" Name="P_REC_HDR_ID" DefaultValue="0"
                                                    PropertyName="Value" />
                                            </SelectParameters>
                                        </asp:SqlDataSource>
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
                                            AllowPaging="true" PageSize="50" AllowMultiRowSelection="true" AllowSorting="true"
                                            AllowFilteringByColumn="false" DataSourceID="sdsOpenBills">
                                            <GroupingSettings CaseSensitive="false" />
                                            <ClientSettings>
                                                <Selecting AllowRowSelect="true" UseClientSelectColumnOnly="true" />
                                                <Scrolling AllowScroll="true" UseStaticHeaders="true" FrozenColumnsCount="5" />
                                                <ClientEvents OnRowSelected="rgOpenBills_OnRowSelected" OnGridCreated="rgOpenBills_OnGridCreated"
                                                    OnRowDeselected="rgOpenBills_OnRowDeselected" OnCommand="rgOpenBills_OnCommand"
                                                    OnRowSelecting="rgOpenBills_OnRowSelecting" />
                                            </ClientSettings>
                                            <MasterTableView AllowMultiColumnSorting="true" DataKeyNames="BIL_HDR_ID" TableLayout="Fixed"
                                                CommandItemDisplay="Top" ClientDataKeyNames="BIL_HDR_ID">
                                                <NoRecordsTemplate>
                                                    No records to display.
                                                </NoRecordsTemplate>
                                                <CommandItemTemplate>
                                                    <table width="100%">
                                                        <tr>
                                                            <td>
                                                            </td>
                                                            <td style="width: 70px" align="right">
                                                                <asp:LinkButton ID="lbClearFilterOpenBills" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                                    OnClientClick="return lbOpenBillsFilter_OnClientClick(this)"></asp:LinkButton>
                                                            </td>
                                                            <td style="width: 65px" align="right">
                                                                <asp:LinkButton ID="lbOpenBillsFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"
                                                                    OnClientClick="return lbOpenBillsFilter_OnClientClick(this)"></asp:LinkButton>
                                                            </td>
                                                            <td style="width: 20px" align="right">
                                                                <asp:ImageButton ID="ibRefreshButton" runat="server" CommandName="Refresh" ToolTip="Refresh"
                                                                    ImageUrl="~\Picture\Refresh.png" OnClientClick="return lbOpenBillsFilter_OnClientClick(this)" />
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </CommandItemTemplate>
                                                <Columns>
                                                    <telerik:GridClientSelectColumn>
                                                        <HeaderStyle Width="35px" HorizontalAlign="Center" />
                                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="35px" />
                                                    </telerik:GridClientSelectColumn>
                                                    <telerik:GridTemplateColumn DataField="BILL_NUM" HeaderText="Bill Num" UniqueName="BILL_NUM"
                                                        SortExpression="bill_num" AutoPostBackOnFilter="true" FilterControlWidth="70px">
                                                        <ItemTemplate>
                                                            <table cellpadding="0" cellspacing="0">
                                                                <tr>
                                                                    <td style="border: 0px;">
                                                                        <asp:Label ID="lblBillNum" runat="server" Text='<%# Eval("BILL_NUM") %>' SkinID="NoBold"
                                                                            Style="vertical-align: top;"></asp:Label>
                                                                    </td>
                                                                    <td style="border: 0px;">
                                                                        <asp:ImageButton ID="ibSearchBilDet" runat="server" ImageUrl="~/Picture/FindImage.jpg"
                                                                            ToolTip="Bill Detail" Width="18px" Height="18px" OnClientClick="return ibSearchBilDet_OnClientClick(this);" />
                                                                    </td>
                                                                </tr>
                                                            </table>
                                                        </ItemTemplate>
                                                        <HeaderStyle Font-Bold="true" HorizontalAlign="Center" Width="110px" />
                                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridBoundColumn DataField="BILL_DATE" FilterControlAltText="Filter column column"
                                                        AutoPostBackOnFilter="true" HeaderText="Bill Date" UniqueName="BILL_DATE" SortExpression="BILL_DATE"
                                                        FilterControlWidth="70px" DataType="System.DateTime">
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="110px" />
                                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="Amount" FilterControlAltText="Filter column column"
                                                        AutoPostBackOnFilter="true" DataType="System.Decimal" HeaderText="Amount" UniqueName="Amount"
                                                        SortExpression="Amount" FilterControlWidth="70px" DataFormatString="{0:N}">
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="110px" />
                                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Right" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="open_amount" FilterControlAltText="Filter column column"
                                                        AutoPostBackOnFilter="true" DataType="System.Decimal" HeaderText="Open Amount"
                                                        UniqueName="open_amount" SortExpression="open_amount" FilterControlWidth="70px"
                                                        DataFormatString="{0:N}">
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="110px" />
                                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Right" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridTemplateColumn HeaderText="Applied Amount" UniqueName="applied_amount"
                                                        AllowFiltering="false">
                                                        <ItemTemplate>
                                                            <telerik:RadNumericTextBox ID="rntbAppAmt" runat="server" Width="90px" DbValue='<%# IIF((Eval("applied_amt")-Eval("reversal_amt"))=0, "", (Eval("applied_amt")-Eval("reversal_amt"))) %>'>
                                                                <ClientEvents OnValueChanged="rntbAppAmt_OnValueChanged" />
                                                                <EnabledStyle CssClass="RightAlign" />
                                                            </telerik:RadNumericTextBox>
                                                            <asp:HiddenField ID="hfAppAmt" runat="server" Value='<%# IIF((Eval("applied_amt")-Eval("reversal_amt"))=0, "", (Eval("applied_amt")-Eval("reversal_amt"))) %>' />
                                                            <asp:HiddenField ID="hfMaxAppAmt" runat="server" Value='<%# Eval("open_amount")+Eval("applied_amt")-Eval("reversal_amt") %>' />
                                                            <asp:HiddenField ID="hfItemIndex" runat="server" />
                                                            <asp:HiddenField ID="hfOpenAmt" runat="server" Value='<%# Eval("open_amount") %>' />
                                                        </ItemTemplate>
                                                        <HeaderStyle Font-Bold="true" HorizontalAlign="Center" Width="110px" />
                                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Right" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridBoundColumn DataField="GL_DATE" FilterControlAltText="Filter column column"
                                                        FilterControlWidth="70px" HeaderText="GL Date" SortExpression="GL_DATE" UniqueName="GL_DATE"
                                                        AutoPostBackOnFilter="true" DataType="System.DateTime">
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="110px" />
                                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridTemplateColumn HeaderText="Cons?" UniqueName="CONS_FLAG" AllowFiltering="false">
                                                        <ItemTemplate>
                                                            <asp:CheckBox ID="cbConsFlag" runat="server" Enabled="false" Checked='<%# IIF(Eval("cons_flag")>0,"TRUE","FALSE") %>' />
                                                        </ItemTemplate>
                                                        <HeaderStyle Font-Bold="true" HorizontalAlign="Center" Width="50px" />
                                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridBoundColumn DataField="BIL_TYP_CODE" FilterControlAltText="Filter column column"
                                                        AutoPostBackOnFilter="true" HeaderText="Type" SortExpression="BIL_TYP_CODE" UniqueName="BIL_TYP_CODE"
                                                        FilterControlWidth="60px">
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="100px" />
                                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="CR_BILL_NUM" FilterControlAltText="Filter column column"
                                                        FilterControlWidth="70px" HeaderText="CR for" SortExpression="CR_BILL_NUM" UniqueName="CR_BILL_NUM"
                                                        AutoPostBackOnFilter="true">
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="110px" />
                                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="BIL_PERIOD_START_DATE" FilterControlAltText="Filter column column"
                                                        AutoPostBackOnFilter="true" HeaderText="Start Date" SortExpression="bil_period_start_date"
                                                        UniqueName="BILL_PERIOD_START_DATE" FilterControlWidth="70px" DataType="System.DateTime">
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="110px" />
                                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="BIL_PERIOD_END_DATE" FilterControlAltText="Filter column column"
                                                        AutoPostBackOnFilter="true" HeaderText="End Date" SortExpression="bil_period_end_date"
                                                        UniqueName="BILL_PERIOD_END_DATE" FilterControlWidth="70px" DataType="System.DateTime">
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="110px" />
                                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" />
                                                    </telerik:GridBoundColumn>
                                                </Columns>
                                            </MasterTableView>
                                        </telerik:RadGrid>
                                        <asp:SqlDataSource ID="sdsOpenBills" runat="server" ProviderName="System.Data.OracleClient"
                                            SelectCommand=" SELECT                                                                                                                 
                                                            bh.bil_hdr_id
                                                            ,bh.bill_num
                                                            ,TO_CHAR(bh.bill_date,'MM-dd-yyyy') bill_date
                                                            ,rct_pkg.bil_amt(bh.bil_hdr_id) amount
                                                            ,NVL(rct_pkg.bil_unapplied_amt(bh.bil_hdr_id),0) open_amount                                                           
                                                            ,TO_CHAR(bh.gl_date,'MM-dd-yyyy') gl_date
                                                            ,bt.bil_typ_code
                                                            ,bh2.bill_num cr_bill_num
                                                            ,TO_CHAR(bh.bil_period_start_date,'MM-dd-yyyy') bil_period_start_date
                                                            ,TO_CHAR(bh.bil_period_end_date,'MM-dd-yyyy') bil_period_end_date
                                                            ,(SELECT 
                                                                count(*) 
                                                              FROM 
                                                                bill_details bd
                                                                JOIN plan_fee_types pft ON(pft.fee_typ_id=bd.fee_typ_id AND pft.pln_id=bd.pln_id)
                                                                JOIN plans p ON(p.pln_id=pft.pln_id)
                                                                JOIN plan_carriers pc ON(pc.pln_id=p.pln_id)
                                                                JOIN carrier_premium_payments cpp ON(cpp.carrier_pty_id=pc.pty_id AND cpp.grp_id=p.grp_id)
                                                              WHERE
                                                                bd.bil_hdr_id=bh.bil_hdr_id
                                                                AND pft.payable_to_carrier_flag='Y') cons_flag                                                            
                                                            , NVL(rct_pkg.bil_rec_applied_amt(bh.bil_hdr_id,:P_REC_HDR_ID), 0)  applied_amt
                                                            , NVL(rct_pkg.bil_rec_reversal_amt(bh.bil_hdr_id,:P_REC_HDR_ID), 0) reversal_amt
                                                        FROM
                                                            bill_hdrs bh
                                                            JOIN bill_types bt ON(bt.bil_typ_id=bh.bil_typ_id)
                                                            LEFT JOIN bill_hdrs bh2 ON(bh2.bil_hdr_id=bh.cr_for_bil_hdr_id)                                                            
                                                        WHERE
                                                            bh.rep_loc_id=:P_REP_LOC_ID                                                                                                                 
                                                            AND bh.bil_sta_id=:P_BIL_STAT_ID
                                                            AND bh.bill_date &gt; TO_DATE('31-DEC-04','DD-MON-RR')
                                                            AND EXISTS
                                                                (SELECT
                                                                    1
                                                                 FROM
                                                                    bill_details bd
                                                                 WHERE
                                                                    bd.bil_hdr_id=bh.bil_hdr_id
                                                                    AND bd.bil_receivable_flag='Y'
                                                                    AND bd.bil_amt &lt;&gt; 0                                                                
                                                            AND (
                                                                NOT EXISTS(
                                                                 SELECT
                                                                    1 
                                                                 FROM                                                                    
                                                                    bill_applications ba
                                                                 WHERE
                                                                    ba.bil_dtl_id=bd.bil_dtl_id                                                                   
                                                                    )
                                                                OR
                                                                EXISTS(
                                                                    SELECT
                                                                        1
                                                                    FROM                                                                         
                                                                        bill_applications ba
                                                                    WHERE
                                                                        bd.bil_dtl_id=ba.bil_dtl_id                                                                        
                                                                        AND ba.exp_bch_id IS NULL
                                                                      )
                                                                OR
                                                                    (
                                                                    SELECT
                                                                        SUM(bd.bil_amt)
                                                                    FROM
                                                                        bill_details bd
                                                                    WHERE
                                                                        bd.bil_hdr_id=bh.bil_hdr_id
                                                                        AND bd.bil_receivable_flag='Y'
                                                                    )
                                                                    &lt;&gt;
                                                                    (
                                                                    SELECT
                                                                        NVL(SUM(NVL(ba.amount,0) * DECODE(bh.bil_typ_id,:P_BIL_TYP_ID,
                                                                        DECODE(ba.paid_from_bil_dtl_id,NULL,1,-1),1)),0)
                                                                    FROM
                                                                        bill_details bd
                                                                        LEFT JOIN bill_applications ba ON(ba.bil_dtl_id=bd.bil_dtl_id)
                                                                    WHERE
                                                                        bd.bil_hdr_id=bh.bil_hdr_id
                                                                        AND bd.bil_receivable_flag='Y'
                                                                    )
                                                                )
                                                            )
                                                         ORDER BY 
                                                                bh.gl_date,bh.bill_date">
                                            <SelectParameters>
                                                <asp:ControlParameter ControlID="hfRepLocID" Name="P_REP_LOC_ID" PropertyName="Value" />
                                                <asp:ControlParameter ControlID="hfRecHdrID" Name="P_REC_HDR_ID" PropertyName="Value" />
                                                <asp:ControlParameter ControlID="hfBillStatID" Name="P_BIL_STAT_ID" PropertyName="Value" />
                                                <asp:ControlParameter ControlID="hfBillTypID" Name="P_BIL_TYP_ID" PropertyName="Value" />
                                            </SelectParameters>
                                        </asp:SqlDataSource>
                                        <asp:HiddenField ID="hfPreAppAmt" runat="server" Value="0" />
                                        <asp:HiddenField ID="hfBillStatID" runat="server" Value="0" />
                                        <asp:HiddenField ID="hfBillTypID" runat="server" Value="0" />
                                    </td>
                                </tr>
                                <tr align="center">
                                    <td style="text-align: right;">
                                        <telerik:RadButton ID="rbApplyAll" runat="server" Text="Apply All" Width="100px"
                                            OnClientClicking="rbApplyAll_OnClientClicking" AutoPostBack="true">
                                        </telerik:RadButton>
                                        <telerik:RadButton ID="rbSaveBillApp" runat="server" Text="Save" Width="100px" OnClientClicking="rbSaveBillApp_OnClientClicking"
                                            AutoPostBack="true">
                                        </telerik:RadButton>
                                    </td>
                                    <td style="text-align: left;">
                                        <telerik:RadButton ID="rbCancel" runat="server" Text="Cancel" Width="100px" OnClientClicking="rbCancel_OnClientClicking"
                                            AutoPostBack="true">
                                        </telerik:RadButton>
                                        <telerik:RadButton ID="rbHiddenForRefresh" runat="server" Style="display: none;"
                                            Width="0px">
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
                                                <ClientEvents OnGridCreated="rgBatches_OnGridCreated" />
                                            </ClientSettings>
                                            <MasterTableView DataKeyNames="REC_HDR_ID" TableLayout="Fixed">
                                                <Columns>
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
                                                    <telerik:GridBoundColumn DataField="REC_BCH_DATE" FilterControlAltText="Filter column column"
                                                        HeaderText="Date" UniqueName="REC_BCH_DATE">
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="100px" />
                                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="REC_BCH_GL_DATE" FilterControlAltText="Filter column column"
                                                        HeaderText="GL Date" UniqueName="REC_BCH_GL_DATE">
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" />
                                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" />
                                                    </telerik:GridBoundColumn>
                                                </Columns>
                                            </MasterTableView>
                                        </telerik:RadGrid>
                                        <asp:SqlDataSource ID="sdsQryReceipts" runat="server" ProviderName="System.Data.OracleClient"
                                            SelectCommand=" SELECT
                                                             rhv.rec_hdr_id
                                                            ,rhv.grp_num
                                                            ,rhv.rep_loc_code
                                                            ,rhv.document_num
                                                            ,rhv.amount
                                                            ,TO_CHAR(rhv.rec_bch_date,'MM-dd-yyyy') rec_bch_date
                                                            ,TO_CHAR(rhv.rec_bch_gl_date,'MM-dd-yyyy') rec_bch_gl_date                                                            
                                                        FROM
                                                            receipt_hdrs_view rhv                                                           
                                                        WHERE
                                                            rhv.rec_hdr_id=:P_REC_HDR_ID                                                           
                                                            ">
                                            <SelectParameters>
                                                <asp:ControlParameter ControlID="hfQryRecHdrID" Name="P_REC_HDR_ID" DefaultValue="0"
                                                    PropertyName="Value" />
                                            </SelectParameters>
                                        </asp:SqlDataSource>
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
                                        <telerik:RadGrid ID="rgAppliedBills" runat="server" Width="880px" AutoGenerateColumns="False"
                                            AllowFilteringByColumn="false" AllowSorting="true" GroupPanelPosition="Top" ResolvedRenderMode="Classic">
                                            <GroupingSettings CaseSensitive="false" />
                                            <ClientSettings EnablePostBackOnRowClick="true">
                                                <Scrolling FrozenColumnsCount="3" AllowScroll="true" UseStaticHeaders="true" />
                                                <Selecting AllowRowSelect="true" />
                                                <ClientEvents OnGridCreated="rgBatches_OnGridCreated" />
                                            </ClientSettings>
                                            <MasterTableView DataKeyNames="BIL_HDR_ID" TableLayout="Fixed" AllowMultiColumnSorting="true"
                                                CommandItemDisplay="Top">
                                                <NoRecordsTemplate>
                                                    No records to display.
                                                </NoRecordsTemplate>
                                                <CommandItemTemplate>
                                                    <table width="100%">
                                                        <tr>
                                                            <td>
                                                            </td>
                                                            <td style="width: 70px" align="right">
                                                                <asp:LinkButton ID="lbClearFilterAppBills" runat="server" Text="Clear Filter" CommandName="ClearFilter"></asp:LinkButton>
                                                            </td>
                                                            <td style="width: 65px" align="right">
                                                                <asp:LinkButton ID="lbAppBillsFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"></asp:LinkButton>
                                                            </td>
                                                            <td style="width: 20px" align="right">
                                                                <asp:ImageButton ID="ibRefreshButton" runat="server" ToolTip="Refresh" ImageUrl="~\Picture\Refresh.png" />
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </CommandItemTemplate>
                                                <Columns>
                                                    <telerik:GridBoundColumn DataField="BILL_NUM" FilterControlAltText="Filter column column"
                                                        FilterControlWidth="70px" HeaderText="Bill Num" UniqueName="BILL_NUM" AutoPostBackOnFilter="true">
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="110px" />
                                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="BIL_TYP_CODE" FilterControlAltText="Filter column column"
                                                        FilterControlWidth="70px" HeaderText="Type" UniqueName="BIL_TYP_CODE" AutoPostBackOnFilter="true">
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="110px" />
                                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="BILL_DATE" FilterControlAltText="Filter column column"
                                                        FilterControlWidth="70px" HeaderText="Bill Date" UniqueName="BILL_DATE" AutoPostBackOnFilter="true"
                                                        DataType="System.DateTime">
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="110px" />
                                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="BILL_AMOUNT" FilterControlAltText="Filter column column"
                                                        FilterControlWidth="70px" DataFormatString="{0:N}" HeaderText="Bill Amt" UniqueName="BILL_AMOUNT"
                                                        AutoPostBackOnFilter="true">
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="110px" />
                                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Right" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="APPLIED_AMOUNT" FilterControlAltText="Filter column column"
                                                        FilterControlWidth="70px" DataFormatString="{0:N}" HeaderText="Applied Amt" UniqueName="APPLIED_AMOUNT"
                                                        AutoPostBackOnFilter="true">
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="110px" />
                                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Right" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="BIL_PERIOD_START_DATE" FilterControlAltText="Filter column column"
                                                        FilterControlWidth="70px" HeaderText="Start Date" UniqueName="BIL_PERIOD_START_DATE"
                                                        AutoPostBackOnFilter="true" DataType="System.DateTime">
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="110px" />
                                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="BIL_PERIOD_END_DATE" FilterControlAltText="Filter column column"
                                                        FilterControlWidth="70px" HeaderText="End Date" UniqueName="BIL_PERIOD_END_DATE"
                                                        AutoPostBackOnFilter="true" DataType="System.DateTime">
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="110px" />
                                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="GL_DATE" FilterControlAltText="Filter column column"
                                                        FilterControlWidth="70px" HeaderText="GL Date" UniqueName="GL_DATE" AutoPostBackOnFilter="true"
                                                        DataType="System.DateTime">
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="110px" />
                                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" />
                                                    </telerik:GridBoundColumn>
                                                </Columns>
                                            </MasterTableView>
                                        </telerik:RadGrid>
                                        <asp:SqlDataSource ID="sdsAppliedBills" runat="server" ProviderName="System.Data.OracleClient"
                                            SelectCommand=" SELECT
                                                             abv.bil_hdr_id
                                                            ,bh.bill_num
                                                            ,TO_CHAR(bh.bill_date,'MM-dd-yyyy') bill_date
                                                            ,abv.applied_amount
                                                            ,TO_CHAR(bh.bil_period_start_date,'MM-dd-yyyy') bil_period_start_date
                                                            ,TO_CHAR(bh.bil_period_end_date,'MM-dd-yyyy') bil_period_end_date
                                                            ,TO_CHAR(bh.gl_date,'MM-dd-yyyy') gl_date     
                                                            ,bt.bil_typ_code            
                                                            ,rct_pkg.bil_amt(abv.bil_hdr_id) bill_amount                                            
                                                        FROM
                                                            applied_bills_view abv
                                                            JOIN bill_hdrs bh ON(bh.bil_hdr_id=abv.bil_hdr_id)
                                                            JOIN bill_types bt ON(bt.bil_typ_id=bh.bil_typ_id)                                                           
                                                        WHERE
                                                            abv.rec_hdr_id=:P_REC_HDR_ID                                                           
                                                            ">
                                            <SelectParameters>
                                                <asp:ControlParameter ControlID="hfQryRecHdrID" Name="P_REC_HDR_ID" DefaultValue="0"
                                                    PropertyName="Value" />
                                            </SelectParameters>
                                        </asp:SqlDataSource>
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
                                                <ClientEvents OnGridCreated="rgBatches_OnGridCreated" />
                                            </ClientSettings>
                                            <MasterTableView TableLayout="Fixed">
                                                <NoRecordsTemplate>
                                                    No records to display
                                                </NoRecordsTemplate>
                                                <Columns>
                                                    <telerik:GridBoundColumn DataField="GL_DATE" FilterControlAltText="Filter column column"
                                                        HeaderText="Date" UniqueName="GL_DATE">
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="100px" />
                                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="APPLIED_AMOUNT" FilterControlAltText="Filter column column"
                                                        DataFormatString="{0:N}" HeaderText="Applied Amount" UniqueName="APPLIED_AMOUNT">
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="100px" />
                                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Right" />
                                                    </telerik:GridBoundColumn>
                                                </Columns>
                                            </MasterTableView>
                                        </telerik:RadGrid>
                                        <asp:SqlDataSource ID="sdsQryBillDet" runat="server" ProviderName="System.Data.OracleClient"
                                            SelectCommand=" SELECT
                                                             TO_CHAR(abdv.gl_date,'MM-dd-yyyy') gl_date
                                                             ,abdv.applied_amount                                                       
                                                        FROM
                                                            app_bills_rct_dt_view abdv                                                          
                                                        WHERE
                                                            abdv.rec_hdr_id=:P_REC_HDR_ID      
                                                            AND abdv.bil_hdr_id=:P_BIL_HDR_ID      
                                                        ORDER BY
                                                            abdv.gl_date                                               
                                                            ">
                                            <SelectParameters>
                                                <asp:ControlParameter ControlID="hfQryRecHdrID" Name="P_REC_HDR_ID" DefaultValue="0"
                                                    PropertyName="Value" />
                                                <asp:ControlParameter ControlID="rgAppliedBills" Name="P_BIL_HDR_ID" DefaultValue="0"
                                                    PropertyName="SelectedValue" />
                                            </SelectParameters>
                                        </asp:SqlDataSource>
                                    </td>
                                </tr>
                            </table>
                        </telerik:RadPageView>
                        <telerik:RadPageView ID="rpvQueryBills" runat="server" Width="100%">
                            <table id="tblQryBills" runat="server" width="100%">
                                <tr>
                                    <td style="width: 930px;">
                                        <UC:ucBillHdrsView ID="ucBillHdrsView" runat="server" />
                                        <asp:HiddenField ID="hfQryBilHdrID" runat="server" Value="0" />
                                        <telerik:RadButton ID="rbHiddenButton" runat="server" AutoPostBack="true" Style="display: none;">
                                        </telerik:RadButton>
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
                                            AllowSorting="true" GroupPanelPosition="Top" ResolvedRenderMode="Classic" AllowFilteringByColumn="false">
                                            <ClientSettings EnablePostBackOnRowClick="true">
                                                <Scrolling FrozenColumnsCount="3" AllowScroll="true" UseStaticHeaders="true" />
                                                <Selecting AllowRowSelect="true" />
                                                <ClientEvents OnGridCreated="rgBatches_OnGridCreated" />
                                            </ClientSettings>
                                            <GroupingSettings CaseSensitive="false" />
                                            <MasterTableView DataKeyNames="REC_HDR_ID" TableLayout="Fixed" AllowMultiColumnSorting="true"
                                                CommandItemDisplay="Top">
                                                <NoRecordsTemplate>
                                                    No records to display.
                                                </NoRecordsTemplate>
                                                <CommandItemTemplate>
                                                    <table width="100%">
                                                        <tr>
                                                            <td>
                                                            </td>
                                                            <td style="width: 70px" align="right">
                                                                <asp:LinkButton ID="lbClearFilterAppRec" runat="server" Text="Clear Filter" CommandName="ClearFilter"></asp:LinkButton>
                                                            </td>
                                                            <td style="width: 65px" align="right">
                                                                <asp:LinkButton ID="lbAppRecFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"></asp:LinkButton>
                                                            </td>
                                                            <td style="width: 20px" align="right">
                                                                <asp:ImageButton ID="ibRefreshButton" runat="server" ToolTip="Refresh" ImageUrl="~\Picture\Refresh.png" />
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </CommandItemTemplate>
                                                <Columns>
                                                    <telerik:GridBoundColumn DataField="DOCUMENT_NUM" FilterControlAltText="Filter column column"
                                                        HeaderText="Doc Num" UniqueName="DOCUMENT_NUM" AutoPostBackOnFilter="true">
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="100px" />
                                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="REC_BCH_DATE" FilterControlAltText="Filter column column"
                                                        HeaderText="Recd Date" UniqueName="REC_BCH_DATE" AutoPostBackOnFilter="true"
                                                        DataType="System.DateTime">
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="100px" />
                                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="AMOUNT" FilterControlAltText="Filter column column"
                                                        HeaderText="Recd Amt" UniqueName="AMOUNT" DataFormatString="{0:N}" AutoPostBackOnFilter="true">
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="100px" />
                                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Right" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="APPLIED_AMOUNT" FilterControlAltText="Filter column column"
                                                        AutoPostBackOnFilter="true" DataFormatString="{0:N}" HeaderText="Applied Amt"
                                                        UniqueName="APPLIED_AMOUNT">
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="100px" />
                                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Right" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="GL_DATE" FilterControlAltText="Filter column column"
                                                        AutoPostBackOnFilter="true" HeaderText="GL Date" UniqueName="GL_DATE" DataType="System.DateTime">
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="100px" />
                                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="PAYMENT_TYPE" FilterControlAltText="Filter column column"
                                                        AutoPostBackOnFilter="true" HeaderText="Payment Type" UniqueName="PAYMENT_TYPE">
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="100px" />
                                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" />
                                                    </telerik:GridBoundColumn>
                                                </Columns>
                                            </MasterTableView>
                                        </telerik:RadGrid>
                                        <asp:SqlDataSource ID="sdsAppliedRec" runat="server" ProviderName="System.Data.OracleClient"
                                            SelectCommand=" SELECT
                                                             abv.rec_hdr_id
                                                            ,abv.bil_hdr_id
                                                            ,abv.applied_amount                                                           
                                                            ,rh.document_num
                                                            ,TO_CHAR(rb.rec_bch_date,'MM-dd-yyyy') rec_bch_date
                                                            ,NVL(rh.amount,0) amount                                                            
                                                            ,TO_CHAR(rb.gl_date,'MM-dd-yyyy') gl_date
                                                            ,rh.payment_type                                    
                                                        FROM
                                                            applied_bills_view abv
                                                            JOIN receipt_hdrs rh ON(rh.rec_hdr_id=abv.rec_hdr_id)
                                                            JOIN receipt_batches rb ON(rb.rec_bch_id=rh.rec_bch_id)                                                           
                                                        WHERE
                                                            abv.bil_hdr_id=:P_BIL_HDR_ID                                                           
                                                            ">
                                            <SelectParameters>
                                                <asp:ControlParameter ControlID="hfQryBilHdrID" Name="P_BIL_HDR_ID" DefaultValue="0"
                                                    PropertyName="Value" />
                                            </SelectParameters>
                                        </asp:SqlDataSource>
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
                                                <ClientEvents OnGridCreated="rgBatches_OnGridCreated" />
                                            </ClientSettings>
                                            <MasterTableView TableLayout="Fixed">
                                                <NoRecordsTemplate>
                                                    No records to display.
                                                </NoRecordsTemplate>
                                                <Columns>
                                                    <telerik:GridBoundColumn DataField="GL_DATE" FilterControlAltText="Filter column column"
                                                        HeaderText="Date" UniqueName="GL_DATE">
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="100px" />
                                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="APPLIED_AMOUNT" FilterControlAltText="Filter column column"
                                                        DataFormatString="{0:N}" HeaderText="Applied Amount" UniqueName="APPLIED_AMOUNT">
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="100px" />
                                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Right" />
                                                    </telerik:GridBoundColumn>
                                                </Columns>
                                            </MasterTableView>
                                        </telerik:RadGrid>
                                        <asp:SqlDataSource ID="sdsQryBilRecDet" runat="server" ProviderName="System.Data.OracleClient"
                                            SelectCommand=" SELECT
                                                             TO_CHAR(abdv.gl_date,'MM-dd-yyyy') gl_date
                                                             ,abdv.applied_amount                                                       
                                                        FROM
                                                            app_bills_rct_dt_view abdv                                                          
                                                        WHERE
                                                            abdv.rec_hdr_id=:P_REC_HDR_ID      
                                                            AND abdv.bil_hdr_id=:P_BIL_HDR_ID                                                     
                                                            ">
                                            <SelectParameters>
                                                <asp:ControlParameter ControlID="hfQryBilHdrID" Name="P_BIL_HDR_ID" DefaultValue="0"
                                                    PropertyName="Value" />
                                                <asp:ControlParameter ControlID="rgAppliedReceipts" Name="P_REC_HDR_ID" DefaultValue="0"
                                                    PropertyName="SelectedValue" />
                                            </SelectParameters>
                                        </asp:SqlDataSource>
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
                                                <ClientEvents OnGridCreated="rgBatches_OnGridCreated" />
                                            </ClientSettings>
                                            <MasterTableView DataKeyNames="REC_HDR_ID" TableLayout="Fixed">
                                                <Columns>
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
                                                    <telerik:GridBoundColumn DataField="REC_BCH_DATE" FilterControlAltText="Filter column column"
                                                        HeaderText="Date" UniqueName="REC_BCH_DATE">
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="100px" />
                                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="GL_DATE" FilterControlAltText="Filter column column"
                                                        HeaderText="GL Date" UniqueName="REC_BCH_GL_DATE">
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" />
                                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" />
                                                    </telerik:GridBoundColumn>
                                                </Columns>
                                            </MasterTableView>
                                        </telerik:RadGrid>
                                        <asp:SqlDataSource ID="sdsReverseRec" runat="server" ProviderName="System.Data.OracleClient"
                                            SelectCommand=" SELECT
                                                             rh.document_num
                                                            ,NVL(rh.amount,0) amount
                                                            ,rh.rec_hdr_id
                                                            ,TO_CHAR(rb.rec_bch_date,'MM-dd-yyyy') rec_bch_date
                                                            ,TO_CHAR(rb.gl_date,'MM-dd-yyyy') gl_date
                                                            ,rl.rep_loc_code      
                                                            ,g.grp_num                                                                                                            
                                                        FROM
                                                            receipt_hdrs rh      
                                                            JOIN receipt_batches rb ON(rb.rec_bch_id=rh.rec_bch_id)
                                                            JOIN reporting_locations rl ON(rl.rep_loc_id=rh.rep_loc_id)
                                                            JOIN groups g ON(g.grp_id=rl.grp_id)                                                     
                                                        WHERE
                                                            rh.rec_hdr_id=:P_REC_HDR_ID     
                                                            AND rh.reversal_rec_hdr_id IS NULL 
                                                            AND EXISTS (select 1 from bill_applications ba where ba.rec_hdr_id=rh.rec_hdr_id and ba.exp_bch_id is not null)
                                                            ">
                                            <SelectParameters>
                                                <asp:ControlParameter ControlID="hfRevRecHdrID" Name="P_REC_HDR_ID" DefaultValue="0"
                                                    PropertyName="Value" />
                                            </SelectParameters>
                                        </asp:SqlDataSource>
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
                                        <telerik:RadGrid ID="rgExpBillApp" runat="server" Width="880px" AutoGenerateColumns="False"
                                            AllowSorting="true" GroupPanelPosition="Top" AllowFilteringByColumn="false" ResolvedRenderMode="Classic">
                                            <ClientSettings>
                                                <Scrolling FrozenColumnsCount="3" AllowScroll="true" UseStaticHeaders="true" />
                                                <Selecting AllowRowSelect="true" />
                                                <ClientEvents OnGridCreated="rgBatches_OnGridCreated" />
                                            </ClientSettings>
                                            <GroupingSettings CaseSensitive="false" />
                                            <MasterTableView DataKeyNames="BIL_HDR_ID" TableLayout="Fixed" AllowMultiColumnSorting="true"
                                                CommandItemDisplay="Top">
                                                <NoRecordsTemplate>
                                                    No records to display.
                                                </NoRecordsTemplate>
                                                <CommandItemTemplate>
                                                    <table width="100%">
                                                        <tr>
                                                            <td>
                                                            </td>
                                                            <td style="width: 70px" align="right">
                                                                <asp:LinkButton ID="lbClearFilterRevRec" runat="server" Text="Clear Filter" CommandName="ClearFilter"></asp:LinkButton>
                                                            </td>
                                                            <td style="width: 65px" align="right">
                                                                <asp:LinkButton ID="lbRevRecFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"></asp:LinkButton>
                                                            </td>
                                                            <td style="width: 20px" align="right">
                                                                <asp:ImageButton ID="ibRefreshButton" runat="server" ToolTip="Refresh" ImageUrl="~\Picture\Refresh.png" />
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </CommandItemTemplate>
                                                <Columns>
                                                    <telerik:GridBoundColumn DataField="BILL_NUM" FilterControlAltText="Filter column column"
                                                        HeaderText="Bill Num" UniqueName="BILL_NUM" AutoPostBackOnFilter="true" FilterControlWidth="70px">
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="110px" />
                                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="BIL_TYP_CODE" FilterControlAltText="Filter column column"
                                                        HeaderText="Type" UniqueName="BIL_TYP_CODE" AutoPostBackOnFilter="true" FilterControlWidth="60px">
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="100px" />
                                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="BILL_DATE" FilterControlAltText="Filter column column"
                                                        DataType="System.DateTime" HeaderText="Bill Date" UniqueName="BILL_DATE" AutoPostBackOnFilter="true"
                                                        FilterControlWidth="70px">
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="110px" />
                                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="BILL_AMOUNT" FilterControlAltText="Filter column column"
                                                        FilterControlWidth="70px" DataFormatString="{0:N}" HeaderText="Bill Amt" UniqueName="BILL_AMOUNT"
                                                        AutoPostBackOnFilter="true">
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="110px" />
                                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Right" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="APPLIED_AMT" FilterControlAltText="Filter column column"
                                                        FilterControlWidth="70px" DataFormatString="{0:N}" HeaderText="Applied Amt" UniqueName="APPLIED_AMT"
                                                        AutoPostBackOnFilter="true">
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="110px" />
                                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Right" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="BIL_PERIOD_START_DATE" FilterControlAltText="Filter column column"
                                                        DataType="System.DateTime" HeaderText="Start Date" UniqueName="BIL_PERIOD_START_DATE"
                                                        AutoPostBackOnFilter="true" FilterControlWidth="70px">
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="110px" />
                                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="BIL_PERIOD_END_DATE" FilterControlAltText="Filter column column"
                                                        DataType="System.DateTime" HeaderText="End Date" UniqueName="BIL_PERIOD_END_DATE"
                                                        AutoPostBackOnFilter="true" FilterControlWidth="70px">
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="110px" />
                                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="GL_DATE" FilterControlAltText="Filter column column"
                                                        DataType="System.DateTime" HeaderText="GL Date" UniqueName="GL_DATE" AutoPostBackOnFilter="true"
                                                        FilterControlWidth="70px">
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="110px" />
                                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" />
                                                    </telerik:GridBoundColumn>
                                                </Columns>
                                            </MasterTableView>
                                        </telerik:RadGrid>
                                        <asp:SqlDataSource ID="sdsExpBillApp" runat="server" ProviderName="System.Data.OracleClient"
                                            SelectCommand=" SELECT
                                                             erbv.bil_hdr_id
                                                            ,bh.bill_num
                                                            ,TO_CHAR(bh.bill_date,'MM-dd-yyyy') bill_date
                                                            ,erbv.applied_amt
                                                            ,TO_CHAR(bh.bil_period_start_date,'MM-dd-yyyy') bil_period_start_date
                                                            ,TO_CHAR(bh.bil_period_end_date,'MM-dd-yyyy') bil_period_end_date
                                                            ,TO_CHAR(bh.gl_date,'MM-dd-yyyy') gl_date     
                                                            ,bt.bil_typ_code            
                                                            ,rct_pkg.bil_amt(erbv.bil_hdr_id) bill_amount
                                                        FROM
                                                            exported_rct_bil_app_view erbv
                                                            JOIN bill_hdrs bh ON(bh.bil_hdr_id=erbv.bil_hdr_id)
                                                            JOIN bill_types bt ON(bt.bil_typ_id=bh.bil_typ_id)                                                           
                                                        WHERE
                                                            erbv.rec_hdr_id=:P_REC_HDR_ID                                                           
                                                            ">
                                            <SelectParameters>
                                                <asp:ControlParameter ControlID="hfRevRecHdrID" Name="P_REC_HDR_ID" DefaultValue="0"
                                                    PropertyName="Value" />
                                            </SelectParameters>
                                        </asp:SqlDataSource>
                                    </td>
                                </tr>
                                <tr align="center">
                                    <td>
                                        <telerik:RadButton ID="rbReverseRec" runat="server" Text="Reverse" Width="100px"
                                            OnClientClicking="rbReverseRec_OnClientClicking">
                                        </telerik:RadButton>
                                    </td>
                                </tr>
                            </table>
                        </telerik:RadPageView>
                        <telerik:RadPageView ID="rpvUnapplyReceipt" runat="server" Width="100%">
                            <table id="tblUnappRec" runat="server" width="100%" style="table-layout:fixed;">
                                <tr>
                                    <td>
                                        <asp:Label ID="lblUnappRec" runat="server" Text="Unapply Receipt"></asp:Label>
                                        <asp:ImageButton ID="ibUnappRec" runat="server" ImageUrl="~/Picture/FindImage.jpg"
                                            ToolTip="Search Receipt" ImageAlign="Bottom" Width="18px" Height="18px" OnClientClick="return ibUnappRec_OnClientClick(this);" />
                                    </td>
                                </tr>
                                <tr>
                                    <td>
                                        <telerik:RadGrid ID="rgUnappRec" runat="server" Width="640px" AutoGenerateColumns="False"
                                            AllowSorting="false" GroupPanelPosition="Top" ResolvedRenderMode="Classic">
                                            <ClientSettings>
                                                <Scrolling FrozenColumnsCount="3" AllowScroll="true" UseStaticHeaders="true" />
                                                <ClientEvents OnGridCreated="rgBatches_OnGridCreated" />
                                            </ClientSettings>
                                            <MasterTableView DataKeyNames="REC_HDR_ID" TableLayout="Fixed">
                                                <Columns>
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
                                        <asp:SqlDataSource ID="sdsUnappRec" runat="server" ProviderName="System.Data.OracleClient"
                                            SelectCommand=" SELECT
                                                             rh.document_num
                                                            ,NVL(rh.amount,0) amount
                                                            ,rh.rec_hdr_id
                                                            ,TO_CHAR(rb.rec_bch_date,'MM-dd-yyyy') rec_bch_date
                                                            ,TO_CHAR(rb.gl_date,'MM-dd-yyyy') gl_date
                                                            ,rl.rep_loc_code      
                                                            ,g.grp_num                                                                                                            
                                                        FROM
                                                            receipt_hdrs rh      
                                                            JOIN receipt_batches rb ON(rb.rec_bch_id=rh.rec_bch_id)
                                                            JOIN reporting_locations rl ON(rl.rep_loc_id=rh.rep_loc_id)
                                                            JOIN groups g ON(g.grp_id=rl.grp_id)                                                     
                                                        WHERE
                                                            rh.rec_hdr_id=:P_REC_HDR_ID     
                                                            AND rh.reversal_rec_hdr_id IS NULL                                                             
                                                            ">
                                            <SelectParameters>
                                                <asp:ControlParameter ControlID="hfUnappRecHdrID" Name="P_REC_HDR_ID" DefaultValue="0"
                                                    PropertyName="Value" />
                                            </SelectParameters>
                                        </asp:SqlDataSource>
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
                                        <telerik:RadGrid ID="rgBillsToUnapp" runat="server" Width="100%" AutoGenerateColumns="False" AllowPaging="true" PageSize="50"
                                            AllowSorting="true" GroupPanelPosition="Top" AllowFilteringByColumn="false" ResolvedRenderMode="Classic">
                                            <GroupingSettings CaseSensitive="false" />
                                            <ClientSettings AllowKeyboardNavigation="true">
                                                <Scrolling FrozenColumnsCount="3" AllowScroll="true" UseStaticHeaders="true" />
                                                <Selecting AllowRowSelect="true" />
                                                <ClientEvents OnGridCreated="rgBillsToUnapp_OnGridCreated" />
                                                <KeyboardNavigationSettings EnableKeyboardShortcuts="true" MoveDownKey="DownArrow" MoveUpKey="UpArrow" />
                                            </ClientSettings>
                                            <MasterTableView DataKeyNames="BIL_HDR_ID" ClientDataKeyNames="BIL_HDR_ID" TableLayout="Fixed"
                                                AllowMultiColumnSorting="true" CommandItemDisplay="Top">
                                                <CommandItemTemplate>
                                                    <table width="100%">
                                                        <tr>
                                                            <td>
                                                            </td>
                                                            <td style="width: 70px" align="right">
                                                                <asp:LinkButton ID="lbClearFilterUnappBil" runat="server" Text="Clear Filter" CommandName="ClearFilter"></asp:LinkButton>
                                                            </td>
                                                            <td style="width: 65px" align="right">
                                                                <asp:LinkButton ID="lbUnappBilFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"></asp:LinkButton>
                                                            </td>
                                                            <td style="width: 20px" align="right">
                                                                <asp:ImageButton ID="ibRefreshButton" runat="server" ToolTip="Refresh" ImageUrl="~\Picture\Refresh.png" />
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </CommandItemTemplate>
                                                <Columns>
                                                    <telerik:GridTemplateColumn UniqueName="Unapply" AllowFiltering="false">
                                                        <ItemTemplate>
                                                            <telerik:RadButton ID="rbUnappBill" runat="server" Text="Unapply" OnClientClicking="rbUnappBill_OnClientClicking"
                                                                OnClick="UnapplyBill">
                                                            </telerik:RadButton>
                                                        </ItemTemplate>
                                                        <HeaderStyle Font-Bold="true" HorizontalAlign="Center" Width="80px" />
                                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridBoundColumn DataField="BILL_NUM" FilterControlAltText="Filter column column"
                                                        HeaderText="Bill Num" UniqueName="BILL_NUM" AutoPostBackOnFilter="true" FilterControlWidth="70px">
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="110px" />
                                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="BIL_TYP_CODE" FilterControlAltText="Filter column column"
                                                        HeaderText="Type" UniqueName="BIL_TYP_CODE" AutoPostBackOnFilter="true" FilterControlWidth="60px">
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="100px" />
                                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="BILL_DATE" FilterControlAltText="Filter column column"
                                                        DataType="System.DateTime" HeaderText="Bill Date" UniqueName="BILL_DATE" AutoPostBackOnFilter="true"
                                                        FilterControlWidth="70px">
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="110px" />
                                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="BILL_AMOUNT" FilterControlAltText="Filter column column"
                                                        FilterControlWidth="70px" DataFormatString="{0:N}" HeaderText="Bill Amt" UniqueName="BILL_AMOUNT"
                                                        AutoPostBackOnFilter="true">
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="110px" />
                                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Right" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="APPLIED_AMT" FilterControlAltText="Filter column column"
                                                        FilterControlWidth="70px" DataFormatString="{0:N}" HeaderText="Applied Amt" UniqueName="APPLIED_AMT"
                                                        AutoPostBackOnFilter="true">
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="110px" />
                                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Right" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="BIL_PERIOD_START_DATE" FilterControlAltText="Filter column column"
                                                        DataType="System.DateTime" HeaderText="Start Date" UniqueName="BIL_PERIOD_START_DATE"
                                                        AutoPostBackOnFilter="true" FilterControlWidth="70px">
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="110px" />
                                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="BIL_PERIOD_END_DATE" FilterControlAltText="Filter column column"
                                                        DataType="System.DateTime" HeaderText="End Date" UniqueName="BIL_PERIOD_END_DATE"
                                                        AutoPostBackOnFilter="true" FilterControlWidth="70px">
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="110px" />
                                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="GL_DATE" FilterControlAltText="Filter column column"
                                                        FilterControlWidth="70px" HeaderText="GL Date" UniqueName="GL_DATE" AutoPostBackOnFilter="true"
                                                        DataType="System.DateTime">
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="110px" />
                                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" />
                                                    </telerik:GridBoundColumn>
                                                </Columns>
                                            </MasterTableView>
                                        </telerik:RadGrid>
                                        <asp:SqlDataSource ID="sdsBillsToUnapp" runat="server" ProviderName="System.Data.OracleClient"
                                            SelectCommand=" SELECT
                                                             erbv.bil_hdr_id
                                                            ,bh.bill_num
                                                            ,TO_CHAR(bh.bill_date,'MM-dd-yyyy') bill_date
                                                            ,erbv.applied_amt
                                                            ,TO_CHAR(bh.bil_period_start_date,'MM-dd-yyyy') bil_period_start_date
                                                            ,TO_CHAR(bh.bil_period_end_date,'MM-dd-yyyy') bil_period_end_date
                                                            ,TO_CHAR(bh.gl_date,'MM-dd-yyyy') gl_date     
                                                            ,bt.bil_typ_code            
                                                            ,rct_pkg.bil_amt(erbv.bil_hdr_id) bill_amount
                                                        FROM
                                                            exported_rct_bil_app_view erbv
                                                            JOIN bill_hdrs bh ON(bh.bil_hdr_id=erbv.bil_hdr_id)
                                                            JOIN bill_types bt ON(bt.bil_typ_id=bh.bil_typ_id)                                                           
                                                        WHERE
                                                            erbv.rec_hdr_id=:P_REC_HDR_ID                                                           
                                                            ">
                                            <SelectParameters>
                                                <asp:ControlParameter ControlID="hfUnappRecHdrID" Name="P_REC_HDR_ID" DefaultValue="0"
                                                    PropertyName="Value" />
                                            </SelectParameters>
                                        </asp:SqlDataSource>
                                    </td>
                                </tr>
                            </table>
                        </telerik:RadPageView>
                    </telerik:RadMultiPage>
                </td>
            </tr>
        </table>
        <table id="tblListBox" runat="server" width="100%">
            <tr>
                <td>
                    <telerik:RadListBox ID="rlbDocNumValClient" runat="server" AutoPostBackOnTransfer="true"
                        Style="display: none;">
                    </telerik:RadListBox>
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
                            <telerik:RadTextBox ID="rtbGLDate" runat="server" MaxLength="10" TabIndex="1" Width="74px">
                                <ClientEvents OnBlur="rtbGLDate_OnBlur" />
                            </telerik:RadTextBox>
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
                            <asp:Label ID="lblBatchDate" runat="server" Text="Batch Date"></asp:Label>
                        </td>
                        <td style="width: 110px;">                            
                            <telerik:RadTextBox ID="rtbBatchDate" runat="server" MaxLength="10" TabIndex="3" Width="74px">
                                <ClientEvents OnBlur="rtbBatchDate_OnBlur" />
                            </telerik:RadTextBox>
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
                            <telerik:RadGrid ID="rgBatches" runat="server" AutoGenerateColumns="false" Width="100%"
                                AllowSorting="true" AllowPaging="true" PageSize="100">
                                <ClientSettings EnablePostBackOnRowClick="true">
                                    <Selecting AllowRowSelect="true" />
                                    <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                    <ClientEvents OnCommand="rgBatches_OnCommand" OnRowSelected="rgBatches_OnRowSelected"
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
                        <td style="width: 35px;">
                        </td>
                        <td style="width: 50px; padding-left: 20px;">
                            <asp:Label ID="lblGrpNum" runat="server" Text="Grp Num"></asp:Label>
                        </td>
                        <td style="width: 110px;">
                            <telerik:RadTextBox ID="rtbGrpNum" runat="server" Width="100px">
                            </telerik:RadTextBox>
                        </td>
                        <td style="width: 65px;">
                            <asp:Label ID="lblGrpName" runat="server" Text="Name"></asp:Label>
                        </td>
                        <td style="width: 210px;">
                            <telerik:RadTextBox ID="rtbName" runat="server" Width="200px">
                            </telerik:RadTextBox>
                        </td>
                    </tr>
                    <tr>
                        <td>
                        </td>
                        <td style="width: 50px; padding-left: 20px;">
                            <asp:Label ID="lblLocation" runat="server" Text="Location"></asp:Label>
                        </td>
                        <td style="width: 110px;">
                            <telerik:RadTextBox ID="rtbLocation" runat="server" Width="100px">
                            </telerik:RadTextBox>
                        </td>
                        <td style="width: 65px;">
                            <asp:Label ID="lblDesc" runat="server" Text="Description"></asp:Label>
                        </td>
                        <td style="width: 210px;">
                            <telerik:RadTextBox ID="rtbDescription" runat="server" Width="200px">
                            </telerik:RadTextBox>
                        </td>
                    </tr>
                    <tr align="center">
                        <td colspan="5">
                            <telerik:RadButton ID="rbFindRepLoc" runat="server" Text="Find" AutoPostBack="false"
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
                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" />
                                        </telerik:GridBoundColumn>
                                        <telerik:GridBoundColumn DataField="GrpNum" FilterControlAltText="Filter column column"
                                            HeaderText="Group Num" UniqueName="GrpNum" SortExpression="grp_num">
                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="110px" />
                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" />
                                        </telerik:GridBoundColumn>
                                        <telerik:GridBoundColumn DataField="GrpName" FilterControlAltText="Filter column column"
                                            HeaderText="Name" UniqueName="GrpName" SortExpression="name">
                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="250px" />
                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" />
                                        </telerik:GridBoundColumn>
                                        <telerik:GridBoundColumn DataField="RepLocCode" FilterControlAltText="Filter column column"
                                            HeaderText="Location" SortExpression="rep_loc_code" UniqueName="RepLocCode">
                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="100px" />
                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" />
                                        </telerik:GridBoundColumn>
                                        <telerik:GridBoundColumn DataField="Description" FilterControlAltText="Filter column column"
                                            HeaderText="Description" SortExpression="Description" UniqueName="description">
                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" />
                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" />
                                        </telerik:GridBoundColumn>
                                    </Columns>
                                </MasterTableView>
                            </telerik:RadGrid>
                        </td>
                    </tr>
                </table>
            </ContentTemplate>
        </telerik:RadWindow>
        <telerik:RadWindow ID="rwOpenReceiptsList" runat="server" Behaviors="Close,Move"
            EnableShadow="true" Modal="true" VisibleStatusbar="false" Opacity="100" Width="550px">
            <ContentTemplate>
                <table id="tblOpenReceiptsList" runat="server" width="100%" style="table-layout: fixed;">
                    <tr>
                        <td>
                            <telerik:RadGrid ID="rgOpenReceiptsList" runat="server" AutoGenerateColumns="false"
                                Width="100%" AllowSorting="true">
                                <ClientSettings EnablePostBackOnRowClick="true">
                                    <Selecting AllowRowSelect="true" />
                                    <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                    <ClientEvents OnCommand="rgOpenReceiptsList_OnCommand" OnRowSelected="rgOpenReceiptsList_OnRowSelected"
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
                                        <telerik:GridBoundColumn DataField="RecHdrID" FilterControlAltText="Filter column column"
                                            HeaderText="RecHdr ID" UniqueName="RecHdrID" SortExpression="rec_hdr_id">
                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="0px" />
                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" />
                                        </telerik:GridBoundColumn>
                                        <telerik:GridBoundColumn DataField="DocumentNum" FilterControlAltText="Filter column column"
                                            HeaderText="Doc #" UniqueName="DocumentNum" SortExpression="document_num">
                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="90px" />
                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" />
                                        </telerik:GridBoundColumn>
                                        <telerik:GridBoundColumn DataField="Amount" FilterControlAltText="Filter column column"
                                            HeaderText="Amount" UniqueName="Amount" SortExpression="amount">
                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="90px" />
                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Right" />
                                        </telerik:GridBoundColumn>
                                        <telerik:GridBoundColumn DataField="RecBchDate" FilterControlAltText="Filter column column"
                                            HeaderText="Date" SortExpression="rec_bch_date" UniqueName="RecBchDate">
                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="80px" />
                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" />
                                        </telerik:GridBoundColumn>
                                        <telerik:GridBoundColumn DataField="UnappAmt" FilterControlAltText="Filter column column"
                                            HeaderText="Open Amount" SortExpression="unapp_amt" UniqueName="UnappAmt">
                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="90px" />
                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Right" />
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
                                    <ClientEvents OnCommand="rgBillDetails_OnCommand" OnRowSelected="rgBillDetails_OnRowSelected"
                                        OnRowDeselected="rgBillDetails_OnRowDeSelected" OnGridCreated="rgBillDetails_OnGridCreated"
                                        OnRowDataBound="rgBillDetails_OnRowDataBound" />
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
                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" />
                                        </telerik:GridBoundColumn>
                                        <telerik:GridBoundColumn DataField="BilAmt" FilterControlAltText="Filter column column"
                                            HeaderText="Bil Amt" UniqueName="bil_amt" SortExpression="BilAmt" FilterControlWidth="70px"
                                            DataType="System.Decimal" AutoPostBackOnFilter="true">
                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="110px" />
                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Right" />
                                        </telerik:GridBoundColumn>
                                        <telerik:GridBoundColumn DataField="OpenAmt" FilterControlAltText="Filter column column"
                                            HeaderText="Open Amt" UniqueName="open_amt" SortExpression="OpenAmt" FilterControlWidth="70px"
                                            DataType="System.Decimal" AutoPostBackOnFilter="true">
                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="110px" />
                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Right" />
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
                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Right" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridBoundColumn DataField="PtyName" FilterControlAltText="Filter column column"
                                            HeaderText="Name" UniqueName="pty_name" SortExpression="PtyName" FilterControlWidth="160px"
                                            AutoPostBackOnFilter="true">
                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="200px" />
                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" />
                                        </telerik:GridBoundColumn>
                                        <telerik:GridBoundColumn DataField="FeeCode" FilterControlAltText="Filter column column"
                                            HeaderText="Fee Code" SortExpression="FeeCode" UniqueName="fee_code" FilterControlWidth="60px"
                                            AutoPostBackOnFilter="true">
                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" />
                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" />
                                        </telerik:GridBoundColumn>
                                        <telerik:GridBoundColumn DataField="BilHdrId" FilterControlAltText="Filter column column"
                                            HeaderText="Bill Hdr Id" SortExpression="bil_hdr_id" UniqueName="bil_hdr_id">
                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="0px" />
                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Right" />
                                        </telerik:GridBoundColumn>
                                        <telerik:GridBoundColumn DataField="BilDtlId" FilterControlAltText="Filter column column"
                                            HeaderText="Bill Dtl Id" SortExpression="bil_dtl_id" UniqueName="bil_dtl_id">
                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="0px" />
                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Right" />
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
                            <telerik:RadButton ID="rbBack" Text="Back" runat="server" Width="100px" OnClientClicked="rbBack_OnClientClicked"
                                AutoPostBack="false">
                            </telerik:RadButton>
                        </td>
                    </tr>
                </table>
            </ContentTemplate>
        </telerik:RadWindow>
        <telerik:RadWindow ID="rwQryReceiptsList" runat="server" Behaviors="Close,Move" EnableShadow="true"
            Modal="true" VisibleStatusbar="false" Opacity="100" Width="550px">
            <ContentTemplate>
                <table id="tblQryReceiptsList" runat="server" width="100%" style="table-layout: fixed;">
                    <tr>
                        <td style="width: 40px;">
                        </td>
                        <td style="width: 60px; padding-left: 20px;">
                            <asp:Label ID="lblGrpNumQry" runat="server" Text="Grp Num"></asp:Label>
                        </td>
                        <td style="width: 120px;">
                            <telerik:RadTextBox ID="rtbGrpNumQry" runat="server" Width="100px" TabIndex="1">
                            </telerik:RadTextBox>
                        </td>
                        <td style="width: 65px;">
                            <asp:Label ID="lblRepLocCodeQry" runat="server" Text="Location"></asp:Label>
                        </td>
                        <td>
                            <telerik:RadTextBox ID="rtbRepLocCodeQry" runat="server" Width="100px" TabIndex="2">
                            </telerik:RadTextBox>
                        </td>
                    </tr>
                    <tr>
                        <td style="width: 40px;">
                        </td>
                        <td style="width: 60px; padding-left: 20px;">
                            <asp:Label ID="lblDocNumQry" runat="server" Text="Doc Num"></asp:Label>
                        </td>
                        <td style="width: 120px;">
                            <telerik:RadTextBox ID="rtbDocNumQry" runat="server" Width="100px" TabIndex="3">
                            </telerik:RadTextBox>
                        </td>
                        <td style="width: 65px;">
                            <asp:Label ID="lblRecBchDateQry" runat="server" Text="Date"></asp:Label>
                        </td>
                        <td>
                            <telerik:RadDatePicker ID="rdpRecBchDateQry" runat="server" Width="100px">
                                <DateInput TabIndex="4" runat="server" DateFormat="MM-dd-yyyy">
                                </DateInput>
                            </telerik:RadDatePicker>
                        </td>
                    </tr>
                    <tr>
                    <td style="width: 40px;">
                        </td>
                    <td style="width:60px;  padding-left: 20px;">
                        <asp:Label ID="IblAmountQry" runat="server" Text="Amount"></asp:Label>
                    </td>
                    <td style="width:120px;">
                        <telerik:RadNumericTextBox  ID="rtbAmountQry" runat="server" Width="100px" TabIndex="4">
                        </telerik:RadNumericTextBox>
                    </td>
                    </tr>
                    <tr align="center">
                        <td colspan="5">
                            <telerik:RadButton ID="rbFindQryRec" runat="server" Text="Find" AutoPostBack="false"
                                TabIndex="5" OnClientClicked="rbFindQryRec_OnClientClicked">
                            </telerik:RadButton>
                        </td>
                    </tr>
                    <tr>
                        <td colspan="5">
                            <telerik:RadGrid ID="rgQryReceiptsList" runat="server" AutoGenerateColumns="false"
                                Width="100%" AllowSorting="true">
                                <ClientSettings EnablePostBackOnRowClick="true">
                                    <Selecting AllowRowSelect="true" />
                                    <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                    <ClientEvents OnCommand="rgQryReceiptsList_OnCommand" OnRowSelected="rgQryReceiptsList_OnRowSelected"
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
                                        <telerik:GridBoundColumn DataField="RecHdrId" FilterControlAltText="Filter column column"
                                            HeaderText="RecHdr ID" UniqueName="RecHdrId" SortExpression="RecHdrId">
                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="0px" />
                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" />
                                        </telerik:GridBoundColumn>
                                        <telerik:GridBoundColumn DataField="GrpNum" FilterControlAltText="Filter column column"
                                            HeaderText="Grp Num" UniqueName="GrpNum" SortExpression="grp_num">
                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="90px" />
                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" />
                                        </telerik:GridBoundColumn>
                                        <telerik:GridBoundColumn DataField="Location" FilterControlAltText="Filter column column"
                                            HeaderText="Rep Loc Code" UniqueName="Location" SortExpression="rep_loc_code">
                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="90px" />
                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" />
                                        </telerik:GridBoundColumn>
                                        <telerik:GridBoundColumn DataField="DocumentNum" FilterControlAltText="Filter column column"
                                            HeaderText="Doc #" UniqueName="DocumentNum" SortExpression="document_num">
                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="90px" />
                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" />
                                        </telerik:GridBoundColumn>
                                        <telerik:GridBoundColumn DataField="Amount" FilterControlAltText="Filter column column"
                                            HeaderText="Amount" UniqueName="Amount" SortExpression="Amount">
                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="90px" />
                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Right" />
                                        </telerik:GridBoundColumn>
                                        <telerik:GridBoundColumn DataField="RecBchDate" FilterControlAltText="Filter column column"
                                            HeaderText="Rec Bch Date" SortExpression="rec_bch_date" UniqueName="RecBchDate">
                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" />
                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" />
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
    </form>
</body>
</html>
