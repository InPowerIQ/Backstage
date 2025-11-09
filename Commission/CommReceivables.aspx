<%@ Page Language="VB" AutoEventWireup="false" CodeFile="CommReceivables.aspx.vb"
    Inherits="CommReceivables" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<%@ Register Src="~/Tools/ucCommGroupForGrid.ascx" TagName="ucCommGroupForGrid" TagPrefix="UC" %>
<%@ Register Src="~/Tools/ucSearchCommGroups.ascx" TagName="ucSearchCommGroups" TagPrefix="UC" %>
<%@ Register Src="~/Tools/ucHotKeys.ascx" TagName="ucHotKeys" TagPrefix="uc" %>
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
    <style type="text/css">
        #rgCommReceivables .rgBatchCurrent
        {
            vertical-align: top !important;
        }
        .RadGrid .rgBatchChanged
        {
            text-transform: uppercase !important;
        }
         .SmallCheckbox input
        {
            width: 18px;
            height: 12px;
        }
    </style>
</head>
<body>
    <form id="frmCommReceivableClient" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmCommRecClient" runat="server" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
                </asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxManager ID="ramCommRecClient" runat="server">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblCommRecClient">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblCommReceivableClient" LoadingPanelID="ralpCommRecClient" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadAjaxLoadingPanel ID="ralpCommRecClient" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadScriptBlock ID="rsbCommRecClient" runat="server">
            <script type="text/javascript">
                var alertFlag = "YES";
                var isCancelled = false;
                var populateRecFlag = "N";
                $(document).ready(function () { $("input").attr("autocomplete", "off"); });

                function pageLoad() {
                    var rgCommReceivableClient = $find("<%= rgCommReceivableClient.ClientID %>");
                    rgCommReceivableClient.get_masterTableView().hideFilterItem();
                    $telerik.findElement(rgCommReceivableClient.get_element(), "lnkCRClearFilter").style.display = "none";
                    BindCommRecClient();
                }

                function rgCommReceivableClient_OnGridCreated(sender, args) {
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
                    var lnkCRShowFilter = $telerik.findElement($find("<% =rgCommReceivableClient.ClientID %>").get_element(), "lnkCRShowFilter")
                    var otherCtrlHt = 200;
                    var usableHt = browserWinHeight - otherCtrlHt;
                    if ($find("<%= rgCommReceivableClient.ClientID %>") != null) {
                        var rgCommRec = $find("<%= rgCommReceivableClient.ClientID %>").GridDataDiv;
                        var dhCommRec = $find("<%= rgCommReceivableClient.ClientID %>").get_masterTableView().get_element().clientHeight;
                        var ImagesDecidedHt = usableHt * 1.00;

                        if (ImagesDecidedHt > dhCommRec) {
                            rgCommRec.style.height = dhCommRec + "px";
                        }
                        else {
                            if (lnkCRShowFilter.innerHTML == "Hide Filter") {
                                rgCommRec.style.height = (ImagesDecidedHt - 34) + "px";
                            }
                            else {

                                rgCommRec.style.height = ImagesDecidedHt + "px";
                            }
                        }
                    }
                    if (sender.get_id() == "rgCommReceivableClient") {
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
                                    if ($find("rgCommReceivableClient").GridDataDiv.clientWidth > 1000) {
                                        frozenScroll.scrollLeft = thisScrollLeft + scrollLeftOffset + 200;
                                    }
                                    else {
                                        frozenScroll.scrollLeft = thisScrollLeft + scrollLeftOffset + 330;
                                    }
                                }
                                scrollLeftOffset = 0;
                            }
                        }
                    }
                }

                function imgFind_OnClientClicked(sender, args) {
                    if ($find("<%= rgCommReceivableClient.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgCommReceivableClient.ClientID %>").get_masterTableView()) || $find("<%= rlbCommRecDelete.ClientID %>").get_items().get_count() > 0) {
                        var res = confirm("There are unsaved changes. Are you sure you want to continue?");
                        if (res == false)
                            return false;
                    }
                    ucSearchCommGroup();
                    return false;
                }

                function ucSearchCommGroupResult(CommGrpID, Name, ReceivableType, GrpID) {
                    document.getElementById("<%= hfCommGrpID.ClientID %>").value = CommGrpID;
                    $find("<%= ucCommGroupForGrid.ClientID %>" + "_rcbCommGroups").set_text(Name);
                    $find("<%= ucCommGroupForGrid.ClientID %>" + "_rcbCommGroups").commitChanges();
                    $find("<%= rtbReceType.ClientID %>").set_value(ReceivableType);
                    BindCommRecClient();
                    return false;
                }

                function RestrictEnterKey(sender, args) {
                    if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13)) {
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

                function rcbCommGroups_OnClientSelectedIndexChanged(sender, args) {
                    if (sender.get_value() != "") {
                        document.getElementById("<%= hfCommGrpID.ClientID %>").value = sender.get_value();
                        $find("<%= rtbReceType.ClientID %>").set_value(args.get_item().get_attributes().getAttribute("ReceivableType"));
                        BindCommRecClient();
                    }
                    return false;
                }

                function rcbCommGroups_OnClientTextChange(sender, args) {
                    if (sender.get_value() == "") {
                        $find("<%= rtbReceType.ClientID %>").set_value("");
                        document.getElementById("<%=hfCommGrpID.ClientID %>").value = "";
                        BindEmptyCommRecClient();
                    }
                }

                function rcbCommGroups_OnClientDropDownOpening(sender, args) {
                    if ($find("<%= rgCommReceivableClient.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgCommReceivableClient.ClientID %>").get_masterTableView()) || $find("<%= rlbCommRecDelete.ClientID %>").get_items().get_count() > 0) {
                        var res = confirm("There are unsaved changes. Are you sure you want to continue?");
                        if (res == false)
                            args.set_cancel(true);
                    }
                }

                function BindCommRecClient() {
                    $find("<%= ralpCommRecClient.ClientID%>").show("<%= tblCommReceivableClient.ClientID%>");
                    var masterTableView = $find("<%=rgCommReceivableClient.ClientID %>").get_masterTableView();
                    var CommRecClient_HasChanges = $find("<%=rgCommReceivableClient.ClientID%>").get_batchEditingManager().hasChanges($find("<%=rgCommReceivableClient.ClientID%>").get_masterTableView());
                    if (CommRecClient_HasChanges == true) {
                        ClearBatchEditingChanges($find("<%=rgCommReceivableClient.ClientID%>"));
                    }
                    DeleteNegativeIndexItem($find("<%=rgCommReceivableClient.ClientID%>"));
                    PageMethods.GetCommRec(document.getElementById("<%= hfCommGrpID.ClientID %>").value, masterTableView.get_currentPageIndex(), masterTableView.get_sortExpressions().toString(), getFilterExpressionQuery(), masterTableView.get_pageSize(), GetCommRecSuccess, GetCommRecFailure);
                    return false;
                }

                function ClearBatchEditingChanges(sender) {
                    $find("<%= rlbCommRecClient.ClientID %>").get_items().clear();
                    $find("<%= rlbCommRecDelete.ClientID %>").get_items().clear();
                    sender.get_batchEditingManager()._changes = {};
                    $('#' + sender.get_id() + ' td.rgBatchChanged').removeClass('rgBatchChanged');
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

                    var itemCount = masterTableView.get_dataItems().length;
                    if (itemCount > 0) {
                        for (var itemIndex = 0; itemIndex < itemCount; itemIndex++) {
                            masterTableView.get_dataItems()[itemIndex].get_element().style.textDecoration = "";
                            masterTableView.get_dataItems()[itemIndex].get_element().style.color = "";
                        }
                    }
                }

                function GetCommRecSuccess(Result) {
                    var masterTableView = $find("<%= rgCommReceivableClient.ClientID %>").get_masterTableView();
                    if (Result.length > 0) {
                        if (Result[0].ErrMsg == "SUCCESS") {
                            masterTableView.set_virtualItemCount(Result[0].CommRecClientRowCount);
                            masterTableView.set_dataSource(Result);
                            masterTableView.dataBind();
                            rgCommReceivableClient_OnGridCreated($find("<%= rgCommReceivableClient.ClientID %>"), '');
                            if (masterTableView.get_selectedItems().length == 0)
                                masterTableView.selectItem(masterTableView.get_dataItems()[0].get_element());
                        }
                        else {
                            alert(Result[0].ErrMsg);
                        }
                    }
                    else {
                        BindEmptyCommRecClient();
                    }
                    ClearBatchEditingChanges($find("<%= rgCommReceivableClient.ClientID %>"));
                    rgCommReceivableClient_OnGridCreated($find("<%= rgCommReceivableClient.ClientID %>"), '');
                    $find("<%= ralpCommRecClient.ClientID %>").hide("<%= tblCommReceivableClient.ClientID %>");
                    return false;
                }

                function GetCommRecFailure(result) {
                    $find("<%= ralpCommRecClient.ClientID %>").hide("<%= tblCommReceivableClient.ClientID %>");
                    alert(result.get_message());
                    return false;
                }

                function BindEmptyCommRecClient() {
                    var masterTableView = $find("<%= rgCommReceivableClient.ClientID %>").get_masterTableView();
                    masterTableView.clearSelectedItems();
                    masterTableView.set_virtualItemCount(0);
                    masterTableView.set_dataSource(new Array());
                    masterTableView.dataBind();
                    rgCommReceivableClient_OnGridCreated($find("<%= rgCommReceivableClient.ClientID %>"), '');
                    return false;
                }

                function rgCommReceivableClient_OnCommand(sender, args) {
                    args.set_cancel(true);
                    if (document.getElementById("<%= hfCommGrpID.ClientID %>").value == "") {
                        alert("Please select a group");
                        args.set_cancel(true);
                        return false;
                    }

                    if (args.get_commandName() == "Sort" || args.get_commandName() == "Page" || args.get_commandName() == "PageSize") {
                        if (sender.get_batchEditingManager().hasChanges(sender.get_masterTableView()) == true || $find("<%= rlbCommRecDelete.ClientID %>").get_items().get_count() > 0) {
                            alert("Please save or cancel the changes");
                            return false;
                        }
                        else
                            BindCommRecClient();
                    }
                    return false;
                }

                function rgCommReceivableClient_OnRowDataBound(sender, args) {
                    var cbflag = args.get_item().findElement("cbflag");
                    if (cbflag != null) {
                        if (args.get_dataItem()["Autoflag"] == "Y")
                            cbflag.checked = true;
                        else
                            cbflag.checked = false;
                    }

                    if (args.get_item().findElement("DelCmdClmn") != null) {
                        document.getElementById(args.get_item().findElement("DelCmdClmn").id).setAttribute("comm_rcv_id", args.get_dataItem()["comm_rcv_id"]);
                        document.getElementById(args.get_item().findElement("DelCmdClmn").id).setAttribute("Policy", args.get_dataItem()["Policy"]);
                        document.getElementById(args.get_item().findElement("DelCmdClmn").id).setAttribute("ActualCommAmt", args.get_dataItem()["ActualCommAmt"]);
                        document.getElementById(args.get_item().findElement("DelCmdClmn").id).setAttribute("INDEX", args.get_item().get_itemIndexHierarchical());
                        document.getElementById(args.get_item().findElement("DelCmdClmn").id).setAttribute("onclick", "javascript:return DeletePolicy(this);");
                    }
                }

                function DeletePolicy(sender) {
                    var masterTableView = $find("<%=rgCommReceivableClient.ClientID %>").get_masterTableView();
                    var comm_rcv_id = sender.getAttribute("comm_rcv_id");
                    var Policy = sender.getAttribute("Policy");
                    var ActualCommAmt = sender.getAttribute("ActualCommAmt");
                    var rgCommReceivableClient = $find("<%= rgCommReceivableClient.ClientID%>");

                    if (GetAddedRecordCount() != 0) {
                        masterTableView.selectItem(masterTableView.get_dataItems()[parseInt(sender.getAttribute("INDEX")) + GetAddedRecordCount()].get_element());
                    }
                    else {
                        masterTableView.selectItem(masterTableView.get_dataItems()[sender.getAttribute("INDEX")].get_element());
                    }

                    if (ActualCommAmt != 0) {
                        alert("You can not delete this record. Please unapply the amount");
                        return false;
                    }
                    else {
                        if (GetAddedRecordCount() != 0) {
                            masterTableView.get_dataItems()[parseInt(sender.getAttribute("INDEX")) + GetAddedRecordCount()].get_element().style.textDecoration = "line-through";
                            masterTableView.get_dataItems()[parseInt(sender.getAttribute("INDEX")) + GetAddedRecordCount()].get_element().style.color = "red";
                        }
                        else {
                            masterTableView.get_dataItems()[sender.getAttribute("INDEX")].get_element().style.textDecoration = "line-through";
                            masterTableView.get_dataItems()[sender.getAttribute("INDEX")].get_element().style.color = "red";
                        }
                        var rlbCommRecDelete = $find("<%= rlbCommRecDelete.ClientID %>");
                        var matchItem = rlbCommRecDelete.findItemByValue(comm_rcv_id);
                        if (matchItem == null) {
                            var item = new Telerik.Web.UI.RadListBoxItem();
                            item.set_text(comm_rcv_id);
                            item.set_value(comm_rcv_id);
                            rlbCommRecDelete.trackChanges();
                            rlbCommRecDelete.get_items().add(item);
                            rlbCommRecDelete.commitChanges();
                        }
                    }
                    return false;
                }

                function imgRefresh_OnClientClick(sender) {
                    if (document.getElementById("<%= hfCommGrpID.ClientID %>").value == "") {
                        alert("Please select a group");
                        return false;
                    }
                    var rgCommReceivableClient = $find("<%=rgCommReceivableClient.ClientID %>");
                    var masterTableView = $find("<%=rgCommReceivableClient.ClientID %>").get_masterTableView();
                    var GridHasChanges = rgCommReceivableClient.get_batchEditingManager().hasChanges(masterTableView);
                    if (GridHasChanges == true || $find("<%= rlbCommRecDelete.ClientID %>").get_items().get_count() > 0) {
                        alert("Please save or cancel changes");
                    }
                    else {
                        BindCommRecClient();
                    }
                    return false;
                }

                function lnkCRShowFilter_OnClientClick(sender) {
                    if (document.getElementById("<%= hfCommGrpID.ClientID %>").value == "") {
                        alert("Please select a group");
                        return false;
                    }
                    if ($find("<%= rgCommReceivableClient.ClientID %>").get_masterTableView().get_dataItems().length != 0) {
                        if (($find("<%= rgCommReceivableClient.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgCommReceivableClient.ClientID %>").get_masterTableView())) == true || $find("<%= rlbCommRecDelete.ClientID %>").get_items().get_count() > 0) {                            
                            alert("Please save or cancel changes.");
                            return false;
                        }
                    }
                    if (sender.innerHTML == "Show Filter") {
                        $find("<%= rgCommReceivableClient.ClientID %>").get_masterTableView().showFilterItem();
                        sender.innerHTML = "Hide Filter";
                        $telerik.findElement($find("<%= rgCommReceivableClient.ClientID %>").get_element(), "lnkCRClearFilter").style.display = "";
                    }
                    else {
                        $find("<%= rgCommReceivableClient.ClientID %>").get_masterTableView().hideFilterItem();
                        sender.innerHTML = "Show Filter";
                        $telerik.findElement($find("<%= rgCommReceivableClient.ClientID %>").get_element(), "lnkCRClearFilter").style.display = "none";
                        clearFilterCommissionRec();
                    }
                    rgCommReceivableClient_OnGridCreated($find("<%= rgCommReceivableClient.ClientID %>"), "");
                    return false;
                }

                function lnkCRClearFilter_OnClientClick(sender) {
                    clearFilterCommissionRec();
                    return false;
                }

                function clearFilterCommissionRec() {
                    var rgCommReceivableClient = $find("<%= rgCommReceivableClient.ClientID %>");
                    var filterRow = $telerik.$(rgCommReceivableClient.get_element()).find(".rgFilterRow");
                    if ($telerik.findControl(filterRow[0], "rcbFilterCommPlan").get_text != "") {
                        $telerik.findControl(filterRow[0], "rcbFilterCommPlan").set_text("");
                        $telerik.findControl(filterRow[0], "rcbFilterCommPlan").set_value("");
                        $telerik.findControl(filterRow[0], "rcbFilterCommPlan").clearItems();
                    }
                    $telerik.findElement(filterRow[0], "CarrierNum").value = ""
                    $telerik.findElement(filterRow[0], "PlanCode").value = ""
                    $telerik.findElement(filterRow[0], "DueFromDate").value = ""
                    $telerik.findElement(filterRow[0], "DueEndDate").value = ""
                    $telerik.findElement(filterRow[0], "RecdDate").value = ""
                    var rcbAutoflag = $telerik.findControl(filterRow[0], "rcbAutoflag");
                    if (rcbAutoflag.get_value() != "All") {
                        rcbAutoflag.findItemByText("All").select();
                    }
                    $telerik.findElement(filterRow[0], "comm_pln_id").value = ""
                    $telerik.findElement(filterRow[0], "ProductType").value = ""
                    $telerik.findElement(filterRow[0], "ActualCommAmt").value = ""
                    $telerik.findElement(filterRow[0], "ActualCommPer").value = ""
                    $telerik.findElement(filterRow[0], "ActualHeadcount").value = ""
                    $telerik.findElement(filterRow[0], "ActualPremiumAmt").value = ""
                    $telerik.findElement(filterRow[0], "Remarks").value = ""
                    $telerik.findElement(filterRow[0], "CarrierName").value = ""
                    rgCommReceivableClient.get_masterTableView().get_filterExpressions().clear();
                    BindCommRecClient();
                    return false;
                }

                function lnkAddRec_OnClientClick(sender) {
                    if (document.getElementById("<%= hfCommGrpID.ClientID %>").value == "") {
                        alert("Please select a group");
                        return false;
                    }
                    var rgCommReceivableClient = $find("<%= rgCommReceivableClient.ClientID %>");

                    if ($telerik.findElement(rgCommReceivableClient.get_element(), "lnkCRShowFilter").innerHTML.trim() == "Hide Filter") {
                        $telerik.findElement(rgCommReceivableClient.get_element(), "lnkCRShowFilter").click();
                    }
                    if ($telerik.findElement(rgCommReceivableClient.get_element(), "lnkCRShowFilter").innerHTML.trim() == "Show Filter") {

                        var rgCommReceivableClient = $find("<%=rgCommReceivableClient.ClientID %>");
                        rgCommReceivableClient.clearSelectedItems();
                        rgCommReceivableClient.ClientSettings.AllowRowSelect = false;
                        $get($find("<%= rgCommReceivableClient.ClientID %>").get_id() + "_Frozen").scrollLeft = 0;
                        $find('<%= rgCommReceivableClient.ClientID%>').get_batchEditingManager().addNewRecord($find('<%= rgCommReceivableClient.ClientID%>').get_masterTableView());
                    }
                    rgCommReceivableClient_OnGridCreated($find("<%= rgCommReceivableClient.ClientID%>"), '');
                    return false;
                }

                function lbCancelChanges_OnClientClick() {
                    var rgCommReceivableClient = $find("<%= rgCommReceivableClient.ClientID %>");
                    if (rgCommReceivableClient.get_batchEditingManager().hasChanges(rgCommReceivableClient.get_masterTableView()) == true) {
                        if (!confirm("There are unsaved changes. Are you sure you want to continue?")) {
                            return false;
                        }
                    }
                    DeleteNegativeIndexItem(rgCommReceivableClient);
                    BindCommRecClient();
                    return false;
                }

                function rgCommReceivableClient_OnBatchEditOpened(sender, args) {

                    if (args.get_columnUniqueName() == "Policy") {
                        var rcbCommPlan = $telerik.findControl(args.get_cell(), "rcbCommPlan");
                        rcbCommPlan.get_items().clear();
                    }

                    if (args.get_columnUniqueName() == "ActualCommAmt") {
                        var rntbActCommAmt = $telerik.findControl(args.get_cell(), "rntbActCommAmt");
                        if (rntbActCommAmt != null) {
                            if (rntbActCommAmt.get_value() == "")
                                rntbActCommAmt.set_value(".00");
                        }
                    }

                    if (args.get_columnUniqueName() == "ActualCommPer") {
                        var rntbActCommPer = $telerik.findControl(args.get_cell(), "rntbActCommPer");
                        if (rntbActCommPer != null) {
                            if (rntbActCommPer.get_value() == "")
                                rntbActCommPer.set_value(".00");
                        }
                    }

                    if (args.get_columnUniqueName() == "ActualHeadcount") {
                        var rntbActHeadCount = $telerik.findControl(args.get_cell(), "rntbActHeadCount");
                        if (rntbActHeadCount != null) {
                            if (rntbActHeadCount.get_value() == "")
                                rntbActHeadCount.set_value("0");
                        }
                    }

                    if (args.get_columnUniqueName() == "Autoflag") {
                        if (args.get_cell().getElementsByTagName("div")[0].childNodes[1] == undefined) {
                            var element = document.createElement("input");
                            element.setAttribute("type", "checkbox");
                            element.setAttribute("disabled", "true");
                            element.style.textAlign = "center";
                            args.get_cell().getElementsByTagName("div")[0].appendChild(element);
                            args.get_cell().getElementsByTagName("div")[0].style.textAlign = "center";
                        }
                    }
                    if (args.get_columnUniqueName() == "ActualPremiumAmt") {
                        var rntbActPreAmt = $telerik.findControl(args.get_cell(), "rntbActPreAmt");
                        if (rntbActPreAmt != null) {
                            if (rntbActPreAmt.get_value() == "")
                                rntbActPreAmt.set_value("0");
                        }
                        rgCommReceivableClient_OnGridCreated($find("<%= rgCommReceivableClient.ClientID %>"), '');
                    }
                    if (populateRecFlag == "Y") {
                        var selectedItemToCopy = sender.get_masterTableView().get_selectedItems()[0];
                        var masterTableView = sender.get_masterTableView();
                        $get($find("<%= rgCommReceivableClient.ClientID %>").get_id() + "_Frozen").scrollLeft = 0;

                        if (args.get_columnUniqueName() == "comm_rcv_id") {
                            var comm_rcv_id = masterTableView.getCellByColumnUniqueName(selectedItemToCopy, "comm_rcv_id").children[0].innerHTML;
                            $telerik.findControl(args.get_cell(), "rtbcmmrcvid").set_value(comm_rcv_id.trim());
                        }
                        if (args.get_columnUniqueName() == "comm_pln_id") {
                            var comm_pln_id = masterTableView.getCellByColumnUniqueName(selectedItemToCopy, "comm_pln_id").children[0].innerHTML;
                            $telerik.findControl(args.get_cell(), "rtbPlnID").set_value(comm_pln_id.trim());
                        }

                        if (args.get_columnUniqueName() == "Policy") {
                            var Policy = masterTableView.getCellByColumnUniqueName(selectedItemToCopy, "Policy").children[0].innerHTML;
                            $telerik.findControl(args.get_cell(), "rcbCommPlan").get_items().clear();
                            $telerik.findControl(args.get_cell(), "rcbCommPlan").clearSelection();
                            $telerik.findControl(args.get_cell(), "rcbCommPlan").set_text(Policy.trim());
                            $telerik.findControl(args.get_cell(), "rcbCommPlan").set_value(masterTableView.getCellByColumnUniqueName(selectedItemToCopy, "comm_pln_id").children[0].innerHTML.trim());
                        }

                        if (args.get_columnUniqueName() == "DueFromDate") {
                            var DueFromDate = masterTableView.getCellByColumnUniqueName(selectedItemToCopy, "DueFromDate").children[0].innerText.trim();
                            $telerik.findControl(args.get_cell(), "rdpStartDate").set_selectedDate(new Date(DueFromDate));
                        }
                        if (args.get_columnUniqueName() == "DueEndDate") {
                            var DueEndDate = masterTableView.getCellByColumnUniqueName(selectedItemToCopy, "DueEndDate").children[0].innerText.trim();
                            $telerik.findControl(args.get_cell(), "rdpEndDate").set_selectedDate(new Date(DueEndDate));
                        }

                        if (args.get_columnUniqueName() == "ProductType") {
                            var ProductType = masterTableView.getCellByColumnUniqueName(selectedItemToCopy, "ProductType").children[0].innerHTML;
                            $telerik.findElement(args.get_cell(), "lblProduct").innerHTML = ProductType;
                        }
                        if (args.get_columnUniqueName() == "Remarks") {
                            var Remarks = masterTableView.getCellByColumnUniqueName(selectedItemToCopy, "Remarks").children[0].innerText.trim();
                            $telerik.findControl(args.get_cell(), "rtbRemarks").set_value(Remarks.trim());
                        }
                        if (args.get_columnUniqueName() == "CarrierName") {
                            var CarrierName = masterTableView.getCellByColumnUniqueName(selectedItemToCopy, "CarrierName").children[0].innerHTML;
                            $telerik.findElement(args.get_cell(), "lblEdCarrierName").innerHTML = CarrierName;
                        }
                        if (args.get_columnUniqueName() == "PlanCode") {
                            var PlanCode = masterTableView.getCellByColumnUniqueName(selectedItemToCopy, "PlanCode").children[0].innerHTML;
                            $telerik.findElement(args.get_cell(), "lblEdPlan").innerHTML = PlanCode;
                        }
                        if (args.get_columnUniqueName() == "CarrierNum") {
                            var CarrierNum = masterTableView.getCellByColumnUniqueName(selectedItemToCopy, "CarrierNum").children[0].innerHTML;
                            $telerik.findElement(args.get_cell(), "lblEdPtyNum").innerHTML = CarrierNum;
                        }
                    }
                }

                function rgCommReceivableClient_OnBatchEditClosed(sender, args) {
                    if (args.get_columnUniqueName() == "comm_rcv_id") {
                        rgCommReceivableClient_OnGridCreated($find("<%= rgCommReceivableClient.ClientID %>"), '');
                    }
                }

                function rgCommReceivableClient_OnBatchEditOpening(sender, args) {
                    if (args.get_row().id.indexOf("-") == -1) {
                        if (isCancelled == false) {
                            if (sender.get_masterTableView().get_selectedItems()[0].getDataKeyValue("ActualCommAmt") != null) {
                                if (sender.get_masterTableView().get_selectedItems()[0].getDataKeyValue("ActualCommAmt") != 0) {
                                    isCancelled = true;
                                    args.set_cancel(true);
                                    alert("You can not update this record.  Please unapply the amount");
                                    return false;
                                }
                            }
                        }
                        else {
                            args.set_cancel(true);
                            return false;
                        }
                    }
                }

                function rcbCommPlan_OnClientItemsRequesting(sender, args) {
                    args.get_context()["comm_grp_id"] = document.getElementById("<%= hfCommGrpID.ClientID %>").value;
                    args.get_context()["comm_pln_id"] = "";
                    args.get_context()["matchStr"] = sender.get_text();
                }

                function rcbCommplan_OnClientDropDownClosed(sender, args) {

                    if (sender.get_value() != "") {
                        var lblEdPtyNum = document.getElementById(sender.get_id().replace("Policy_rcbCommPlan", "CarrierNum_lblEdPtyNum"));
                        var lblEdPlan = document.getElementById(sender.get_id().replace("Policy_rcbCommPlan", "PlanCode_lblEdPlan"));
                        var lblProduct = document.getElementById(sender.get_id().replace("Policy_rcbCommPlan", "ProductType_lblProduct"));
                        var lblEdCarrierName = document.getElementById(sender.get_id().replace("Policy_rcbCommPlan", "CarrierName_lblEdCarrierName"));
                        var rtbPlnID = $find(sender.get_id().replace("Policy_rcbCommPlan", "comm_pln_id_rtbPlnID"));

                        if (sender.get_highlightedItem() != null) {
                            lblEdPtyNum.innerHTML = sender.get_highlightedItem().get_attributes().getAttribute("Carrier");
                            lblEdPlan.innerHTML = sender.get_highlightedItem().get_attributes().getAttribute("Plan");
                            lblProduct.innerHTML = sender.get_highlightedItem().get_attributes().getAttribute("Product");
                            lblEdCarrierName.innerHTML = sender.get_highlightedItem().get_attributes().getAttribute("CarrierName");
                            rtbPlnID.set_value(sender.get_highlightedItem().get_value());
                        }
                    }
                    else {
                        document.getElementById(sender.get_id().replace("Policy_rcbCommPlan", "CarrierNum_lblEdPtyNum")).innerHTML = "";
                        document.getElementById(sender.get_id().replace("Policy_rcbCommPlan", "PlanCode_lblEdPlan")).innerHTML = "";
                        document.getElementById(sender.get_id().replace("Policy_rcbCommPlan", "ProductType_lblProduct")).innerHTML = "";
                        document.getElementById(sender.get_id().replace("Policy_rcbCommPlan", "CarrierName_lblEdCarrierName")).innerHTML = "";
                        document.getElementById(sender.get_id().replace("rcbCommPlan", "cvPolicy")).innerHTML = "Please select Policy"
                        sender.set_text("");
                        $find(sender.get_id().replace("Policy_rcbCommPlan", "comm_pln_id_rtbPlnID")).set_value("");

                    }
                    return false;
                }

                function cvPolicy_ClientValidationFunction(sender, args) {
                    var rtbPlnID = $find(sender.id.replace("Policy_cvPolicy", "comm_pln_id_rtbPlnID"));
                    if (rtbPlnID.get_value() == "") {
                        args.IsValid = false;
                    }
                    else {
                        args.IsValid = true;
                    }
                }

                function rcbCommPlan_OnClientItemsRequested(sender, args) {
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

                function rgCommReceivableClient_OnRowClick(sender, args) {
                    isCancelled = false;
                }

                function getFilterExpressionQuery() {
                    var FilterExpressionQuery = "";
                    var l_filterExpression = "";

                    var rgCommReceivableClient = $find("<%= rgCommReceivableClient.ClientID%>");
                    var filterRow = $telerik.$(rgCommReceivableClient.get_element()).find(".rgFilterRow");
                    if (filterRow.length >= 1) {
                        var Policy = $telerik.findControl(filterRow[0], "rcbFilterCommPlan").get_text();
                        var CarrierNum = $telerik.findElement(filterRow[0], "CarrierNum");
                        var PlanCode = $telerik.findElement(filterRow[0], "PlanCode");
                        var DueFromDate = $telerik.findElement(filterRow[0], "DueFromDate");
                        var DueEndDate = $telerik.findElement(filterRow[0], "DueEndDate");
                        var RecdDate = $telerik.findElement(filterRow[0], "RecdDate");
                        var comm_pln_id = $telerik.findElement(filterRow[0], "comm_pln_id");
                        var ProductType = $telerik.findElement(filterRow[0], "ProductType");
                        var ActualCommAmt = $telerik.findElement(filterRow[0], "ActualCommAmt");
                        var ActualCommPer = $telerik.findElement(filterRow[0], "ActualCommPer");
                        var ActualHeadcount = $telerik.findElement(filterRow[0], "ActualHeadcount");
                        var ActualPremiumAmt = $telerik.findElement(filterRow[0], "ActualPremiumAmt");
                        var Remarks = $telerik.findElement(filterRow[0], "Remarks");
                        var CarrierName = $telerik.findElement(filterRow[0], "CarrierName");
                        var rcbAutoflag = $telerik.findControl(filterRow[0], "rcbAutoflag");

                        if (Policy != "") {
                            FilterExpressionQuery = getFilterQuery("Policy", Policy, rgCommReceivableClient.get_masterTableView().getColumnByUniqueName("Policy").get_filterFunction());
                            if (FilterExpressionQuery != "") {
                                l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                            }
                        }

                        if (CarrierNum.value != "") {
                            FilterExpressionQuery = getFilterQuery("CarrierNum", CarrierNum.value, rgCommReceivableClient.get_masterTableView().getColumnByUniqueName("CarrierNum").get_filterFunction());
                            if (FilterExpressionQuery != "") {
                                l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                            }
                        }

                        if (PlanCode.value != "") {
                            FilterExpressionQuery = getFilterQuery("PlanCode", PlanCode.value, rgCommReceivableClient.get_masterTableView().getColumnByUniqueName("PlanCode").get_filterFunction());
                            if (FilterExpressionQuery != "") {
                                l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                            }
                        }

                        if (DueFromDate.value != "") {
                            if ((DueFromDate.value.trim().indexOf(" ") != -1 || DueFromDate.value.indexOf("-") < 0) && (rgCommReceivableClient.get_masterTableView().getColumnByUniqueName("DueFromDate").get_filterFunction() == "Between" || rgCommReceivableClient.get_masterTableView().getColumnByUniqueName("DueFromDate").get_filterFunction() == "NotBetween")) {
                                var fromDate = DueFromDate.value.trim().split(" ");
                                var fromDateOne = fromDate[0];
                                var fromDateTwo = fromDate[1];

                                if (fromDateTwo != undefined) {
                                    if (fromDateOne.indexOf("-") < 0) {
                                        if (fromDateOne.length >= 6) {
                                            fromDateOne = fromDateOne.substring(0, 2) + "-" + fromDateOne.substring(2, 4) + "-" + fromDateOne.substring(4);
                                        }
                                    }
                                    if (fromDateTwo.indexOf("-") < 0) {
                                        if (fromDateTwo.length >= 6) {
                                            fromDateTwo = fromDateTwo.substring(0, 2) + "-" + fromDateTwo.substring(2, 4) + "-" + fromDateTwo.substring(4);
                                        }
                                    }

                                    DueFromDate.value = fromDateOne + " " + fromDateTwo;

                                    if (fromDateOne.split("-")[2].length == 2) {
                                        fromDateOne = new Date(fromDateOne).format("dd-MMM-yy");
                                    }
                                    else {
                                        fromDateOne = new Date(fromDateOne).format("dd-MMM-yyyy");
                                    }
                                    if (fromDateTwo.split("-")[2].length == 2) {
                                        fromDateTwo = new Date(fromDateTwo).format("dd-MMM-yy");
                                    }
                                    else {
                                        fromDateTwo = new Date(fromDateTwo).format("dd-MMM-yyyy");
                                    }

                                    FilterExpressionQuery = getFilterQuery("DueFromDate", fromDateOne + " " + fromDateTwo, rgCommReceivableClient.get_masterTableView().getColumnByUniqueName("DueFromDate").get_filterFunction());                                   
                                }
                            }
                            else {
                                if (DueFromDate.value.indexOf("-") < 0) {
                                    if (DueFromDate.value.length >= 6)
                                        DueFromDate.value = DueFromDate.value.substring(0, 2) + "-" + DueFromDate.value.substring(2, 4) + "-" + DueFromDate.value.substring(4);
                                }
                                if (DueFromDate.value.split("-")[2].length == 2) {
                                    FilterExpressionQuery = getFilterQuery("DueFromDate", new Date(DueFromDate.value).format("dd-MMM-yy"), rgCommReceivableClient.get_masterTableView().getColumnByUniqueName("DueFromDate").get_filterFunction());
                                }
                                else {
                                    FilterExpressionQuery = getFilterQuery("DueFromDate", new Date(DueFromDate.value).format("dd-MMM-yyyy"), rgCommReceivableClient.get_masterTableView().getColumnByUniqueName("DueFromDate").get_filterFunction());
                                }
                            }
                            if (FilterExpressionQuery != "") {
                                l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                            }
                        }
                        else if (rgCommReceivableClient.get_masterTableView().getColumnByUniqueName("DueFromDate").get_filterFunction() == "IsNull" || rgCommReceivableClient.get_masterTableView().getColumnByUniqueName("DueFromDate").get_filterFunction() == "NotIsNull") {
                            FilterExpressionQuery = getFilterQuery("DueFromDate", '', rgCommReceivableClient.get_masterTableView().getColumnByUniqueName("DueFromDate").get_filterFunction());
                            if (FilterExpressionQuery != "") {
                                l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                            }
                        }



                        if (DueEndDate.value != "") {
                            
                            if ((DueEndDate.value.trim().indexOf(" ") != -1 || DueEndDate.value.indexOf("-") < 0) && (rgCommReceivableClient.get_masterTableView().getColumnByUniqueName("DueEndDate").get_filterFunction() == "Between" || rgCommReceivableClient.get_masterTableView().getColumnByUniqueName("DueEndDate").get_filterFunction() == "NotBetween")) {
                                var EndDate = DueEndDate.value.trim().split(" ");
                                var endDateOne = EndDate[0];
                                var endDateTwo = EndDate[1];
                                if (endDateTwo != undefined) {
                                    if (endDateOne.indexOf("-") < 0) {
                                        if (endDateOne.length >= 6) {
                                            endDateOne = endDateOne.substring(0, 2) + "-" + endDateOne.substring(2, 4) + "-" + endDateOne.substring(4);
                                        }
                                    }
                                    if (endDateTwo.indexOf("-") < 0) {
                                        if (endDateTwo.length >= 6) {
                                            endDateTwo = endDateTwo.substring(0, 2) + "-" + endDateTwo.substring(2, 4) + "-" + endDateTwo.substring(4);
                                        }
                                    }

                                    DueEndDate.value = endDateOne + " " + endDateTwo;

                                    if (endDateOne.split("-")[2].length == 2) {
                                        endDateOne = new Date(endDateOne).format("dd-MMM-yy");
                                    }
                                    else {
                                        endDateOne = new Date(endDateOne).format("dd-MMM-yyyy");
                                    }
                                    if (endDateTwo.split("-")[2].length == 2) {
                                        endDateTwo = new Date(endDateTwo).format("dd-MMM-yy");
                                    }
                                    else {
                                        endDateTwo = new Date(endDateTwo).format("dd-MMM-yyyy");
                                    }
                                    FilterExpressionQuery = getFilterQuery("DueEndDate", endDateOne + " " + endDateTwo, rgCommReceivableClient.get_masterTableView().getColumnByUniqueName("DueEndDate").get_filterFunction());
                                }
                            }
                            else {                               
                                if (DueEndDate.value.indexOf("-") < 0) {
                                    if (DueEndDate.value.length >= 6)                                        
                                        DueEndDate.value = DueEndDate.value.substring(0, 2) + "-" + DueEndDate.value.substring(2, 4) + "-" + DueEndDate.value.substring(4);                                    
                                }
                                if (DueEndDate.value.split("-")[2].length == 2) {                                    
                                    FilterExpressionQuery = getFilterQuery("DueEndDate", new Date(DueEndDate.value).format("dd-MMM-yy"), rgCommReceivableClient.get_masterTableView().getColumnByUniqueName("DueEndDate").get_filterFunction());
                                }
                                else {
                                    FilterExpressionQuery = getFilterQuery("DueEndDate", new Date(DueEndDate.value).format("dd-MMM-yyyy"), rgCommReceivableClient.get_masterTableView().getColumnByUniqueName("DueEndDate").get_filterFunction());
                                }
                            }
//                            FilterExpressionQuery = "trunc(" + FilterExpressionQuery.split("=")[0] + ")=" + FilterExpressionQuery.split("=")[1];
                            if (FilterExpressionQuery != "") {
                                l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                            }
                        }
                        else if (rgCommReceivableClient.get_masterTableView().getColumnByUniqueName("DueEndDate").get_filterFunction() == "IsNull" || rgCommReceivableClient.get_masterTableView().getColumnByUniqueName("DueEndDate").get_filterFunction() == "NotIsNull") {
                            FilterExpressionQuery = getFilterQuery("DueEndDate", '', rgCommReceivableClient.get_masterTableView().getColumnByUniqueName("DueEndDate").get_filterFunction());
                            if (FilterExpressionQuery != "") {
                                l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                            }
                        }


                        if (RecdDate.value != "") {
                            if ((RecdDate.value.trim().indexOf(" ") != -1 || RecdDate.value.indexOf("-") < 0) && (rgCommReceivableClient.get_masterTableView().getColumnByUniqueName("RecdDate").get_filterFunction() == "Between" || rgCommReceivableClient.get_masterTableView().getColumnByUniqueName("RecdDate").get_filterFunction() == "NotBetween")) {
                                var RecDate = RecdDate.value.trim().split(" ");
                                var recDateOne = RecDate[0];
                                var recDateTwo = RecDate[1];

                                if (recDateTwo != undefined) {
                                    if (recDateOne.indexOf("-") < 0) {
                                        if (recDateOne.length >= 6) {
                                            recDateOne = recDateOne.substring(0, 2) + "-" + recDateOne.substring(2, 4) + "-" + recDateOne.substring(4);
                                        }
                                    }

                                    if (recDateTwo.indexOf("-") < 0) {
                                        if (recDateTwo.length >= 6) {
                                            recDateTwo = recDateTwo.substring(0, 2) + "-" + recDateTwo.substring(2, 4) + "-" + recDateTwo.substring(4);
                                        }
                                    }

                                    RecdDate.value = recDateOne + " " + recDateTwo;

                                    if (recDateOne.split("-")[2].length == 2) {
                                        recDateOne = new Date(recDateOne).format("dd-MMM-yy");
                                    }
                                    else {
                                        recDateOne = new Date(recDateOne).format("dd-MMM-yyyy");
                                    }
                                    if (recDateTwo.split("-")[2].length == 2) {
                                        recDateTwo = new Date(recDateTwo).format("dd-MMM-yy");
                                    }
                                    else {
                                        recDateTwo = new Date(recDateTwo).format("dd-MMM-yyyy");
                                    }

                                    FilterExpressionQuery = getFilterQuery("RecdDate", recDateOne + " " + recDateTwo, rgCommReceivableClient.get_masterTableView().getColumnByUniqueName("RecdDate").get_filterFunction());
                                }
                            }
                            else {
                                if (RecdDate.value.indexOf("-") < 0) {
                                    if (RecdDate.value.length >= 6)
                                        RecdDate.value = RecdDate.value.substring(0, 2) + "-" + RecdDate.value.substring(2, 4) + "-" + RecdDate.value.substring(4);
                                }
                                if (RecdDate.value.split("-")[2].length == 2) {
                                    FilterExpressionQuery = getFilterQuery("RecdDate", new Date(RecdDate.value).format("dd-MMM-yy"), rgCommReceivableClient.get_masterTableView().getColumnByUniqueName("RecdDate").get_filterFunction());
                                }
                                else {
                                    FilterExpressionQuery = getFilterQuery("RecdDate", new Date(RecdDate.value).format("dd-MMM-yyyy"), rgCommReceivableClient.get_masterTableView().getColumnByUniqueName("RecdDate").get_filterFunction());
                                }
                            }
                            if (FilterExpressionQuery != "") {
                                l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                            }
                        }
                        else if (rgCommReceivableClient.get_masterTableView().getColumnByUniqueName("RecdDate").get_filterFunction() == "IsNull" || rgCommReceivableClient.get_masterTableView().getColumnByUniqueName("RecdDate").get_filterFunction() == "NotIsNull") {
                            FilterExpressionQuery = getFilterQuery("RecdDate", '', rgCommReceivableClient.get_masterTableView().getColumnByUniqueName("RecdDate").get_filterFunction());
                            if (FilterExpressionQuery != "") {
                                l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                            }
                        } 
                        
                        if (rcbAutoflag.get_value() != "") {
                            var FilterFunction = "";
                            if (rcbAutoflag.get_value() == "All") {
                                FilterFunction = "NoFilter";
                            }
                            else {
                                FilterFunction = "EqualTo";
                            }
                            FilterExpressionQuery = getFilterQuery("Autoflag", rcbAutoflag.get_value(), FilterFunction);
                            if (FilterExpressionQuery != "") {
                                l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                            }
                        }

                        if (comm_pln_id.value != "") {
                            FilterExpressionQuery = getFilterQuery("comm_pln_id", comm_pln_id.value, rgCommReceivableClient.get_masterTableView().getColumnByUniqueName("comm_pln_id").get_filterFunction());
                            if (FilterExpressionQuery != "") {
                                l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                            }
                        }
                        if (ProductType.value != "") {
                            FilterExpressionQuery = getFilterQuery("ProductType", ProductType.value, rgCommReceivableClient.get_masterTableView().getColumnByUniqueName("ProductType").get_filterFunction());
                            if (FilterExpressionQuery != "") {
                                l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                            }
                        }
                        if (ActualCommAmt.value != "") {
                            FilterExpressionQuery = getFilterQuery("ActualCommAmt", ActualCommAmt.value, rgCommReceivableClient.get_masterTableView().getColumnByUniqueName("ActualCommAmt").get_filterFunction());
                            if (FilterExpressionQuery != "") {
                                l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                            }
                        }
                        if (ActualCommPer.value != "") {
                            FilterExpressionQuery = getFilterQuery("ActualCommPer", ActualCommPer.value, rgCommReceivableClient.get_masterTableView().getColumnByUniqueName("ActualCommPer").get_filterFunction());
                            if (FilterExpressionQuery != "") {
                                l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                            }
                        }
                        if (ActualHeadcount.value != "") {
                            FilterExpressionQuery = getFilterQuery("ActualHeadcount", ActualHeadcount.value, rgCommReceivableClient.get_masterTableView().getColumnByUniqueName("ActualHeadcount").get_filterFunction());
                            if (FilterExpressionQuery != "") {
                                l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                            }
                        }
                        if (ActualPremiumAmt.value != "") {
                            FilterExpressionQuery = getFilterQuery("ActualPremiumAmt", ActualPremiumAmt.value, rgCommReceivableClient.get_masterTableView().getColumnByUniqueName("ActualPremiumAmt").get_filterFunction());
                            if (FilterExpressionQuery != "") {
                                l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                            }
                        }
                        if (Remarks.value != "") {
                            FilterExpressionQuery = getFilterQuery("Remarks", Remarks.value, rgCommReceivableClient.get_masterTableView().getColumnByUniqueName("Remarks").get_filterFunction());
                            if (FilterExpressionQuery != "") {
                                l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                            }
                        }
                        if (CarrierName.value != "") {
                            FilterExpressionQuery = getFilterQuery("CarrierName", CarrierName.value, rgCommReceivableClient.get_masterTableView().getColumnByUniqueName("CarrierName").get_filterFunction());
                            if (FilterExpressionQuery != "") {
                                l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                            }
                        }
                        return l_filterExpression;
                    }
                    else
                        return l_filterExpression;
                }

                function getFilterQuery(fieldName, FieldValue, filterFunction) {
                    var FilterExpressionVal = "";
                    var strExpression;
                    switch (filterFunction) {
                        case "NoFilter":
                            FilterExpressionVal = " 1 = 1";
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
                            if (FieldValue != "") {
                                FilterExpressionVal = String.format(" {0} IS NULL ", fieldName);
                                break;
                            }
                        case "NotIsNull":
                            if (FieldValue != "") {
                                FilterExpressionVal = String.format(" NOT {0} IS NULL ", fieldName);
                                break;
                            }
                    }
                    return FilterExpressionVal;
                }

                function rbCommRecClient_OnClientClicking(sender, args) {
                    var rgCommReceivableClient = $find("<%= rgCommReceivableClient.ClientID %>");
                    var filterRow = $telerik.$(rgCommReceivableClient.get_element()).find(".rgFilterRow");
                    var Policy = $telerik.findElement(filterRow[0], "rcbFilterCommPlan");
                    var CarrierNum = $telerik.findElement(filterRow[0], "CarrierNum");
                    var PlanCode = $telerik.findElement(filterRow[0], "PlanCode");
                    var DueFromDate = $telerik.findElement(filterRow[0], "DueFromDate");
                    var DueEndDate = $telerik.findElement(filterRow[0], "DueEndDate");
                    var RecdDate = $telerik.findElement(filterRow[0], "RecdDate");
                    var Autoflag = $telerik.findControl(filterRow[0], "rcbAutoflag");
                    var comm_pln_id = $telerik.findElement(filterRow[0], "comm_pln_id");
                    var ProductType = $telerik.findElement(filterRow[0], "ProductType");
                    var ActualCommAmt = $telerik.findElement(filterRow[0], "ActualCommAmt");
                    var ActualCommPer = $telerik.findElement(filterRow[0], "ActualCommPer");
                    var ActualHeadcount = $telerik.findElement(filterRow[0], "ActualHeadcount");
                    var ActualPremiumAmt = $telerik.findElement(filterRow[0], "ActualPremiumAmt");
                    var Remarks = $telerik.findElement(filterRow[0], "Remarks");
                    var CarrierName = $telerik.findElement(filterRow[0], "CarrierName");
                    if (Policy.value == "" && CarrierNum.value == "" && PlanCode.value == "" && DueFromDate.value == "" && DueEndDate.value == "" && RecdDate.value == "" && Autoflag.get_value() == "" && comm_pln_id.value == "" && ProductType.value == "" && ActualCommAmt.value == "" && ActualCommPer.value == "" && ActualHeadcount.value == "" && ActualPremiumAmt.value == "" && Remarks.value == "" && CarrierName.value == "") {
                        alert("Please enter any one filter citeria");
                        args.set_cancel(true);
                    }
                    else {
                        if ($find("<%= rgCommReceivableClient.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgCommReceivableClient.ClientID %>").get_masterTableView()) || $find("<%= rlbCommRecDelete.ClientID %>").get_items().get_count() > 0) {
                            var res = confirm("There are unsaved changes. Are you sure you want to continue?");
                            if (res == false)
                                return false;
                        }
                        else {
                            BindCommRecClient();
                        }
                    }
                    return false;
                }

                function rgCommReceivableClient_OnKeyDown(sender, event) {
                    // F8 Shortcut
                    if (event.keyCode == 119) {
                        $telerik.findElement($find("<% =rgCommReceivableClient.ClientID %>").get_element(), "rbCommRecClient").click();
                        return false;
                    }
                    // F6 Shortcut
                    else if (event.keyCode == '<%= Resources.ShortCutKeys.AddNewRecord %>') {
                        event.preventDefault();
                        if ($find("<%= rgCommReceivableClient.ClientID %>").get_masterTableView().get_dataItems().length > 0) {
                            var rgCommReceivableClient = $find("<%= rgCommReceivableClient.ClientID %>");
                            rgCommReceivableClient.clearSelectedItems();
                            $get($find("<%= rgCommReceivableClient.ClientID %>").get_id() + "_Frozen").scrollLeft = 0;
                            rgCommReceivableClient.ClientSettings.AllowRowSelect = false;
                            var rgCommReceivableClient = $find("<%= rgCommReceivableClient.ClientID %>");
                            if ($telerik.findElement(rgCommReceivableClient.get_element(), "lnkCRShowFilter").innerHTML.trim() == "Hide Filter") {
                                $telerik.findElement(rgCommReceivableClient.get_element(), "lnkCRShowFilter").click();
                            }
                            if ($telerik.findElement(rgCommReceivableClient.get_element(), "lnkCRShowFilter").innerHTML.trim() == "Show Filter") {
                                var rgCommReceivableClient = $find("<%=rgCommReceivableClient.ClientID %>");
                                rgCommReceivableClient.clearSelectedItems();
                                rgCommReceivableClient.ClientSettings.AllowRowSelect = false;
                                $get($find("<%= rgCommReceivableClient.ClientID %>").get_id() + "_Frozen").scrollLeft = 0;
                                $find('<%= rgCommReceivableClient.ClientID%>').get_batchEditingManager().addNewRecord($find('<%= rgCommReceivableClient.ClientID%>').get_masterTableView());
                            }
                        }
                        rgCommReceivableClient_OnGridCreated($find("<%= rgCommReceivableClient.ClientID%>"), '');
                    }
                    // F4 Shortcut
                    else if (event.keyCode == '<%= Resources.ShortCutKeys.CopyAllField %>') {
                        event.preventDefault();
                        var rgCommReceivableClient = $find("<%= rgCommReceivableClient.ClientID %>");
                        rgCommReceivableClient.get_batchEditingManager()._tryClosedEdits;
                        if (rgCommReceivableClient.get_masterTableView().get_selectedItems().length == 0) {
                            alert("Please select a record to copy");
                            return false;
                        }
                        populateRecFlag = "Y";
                        rgCommReceivableClient.get_masterTableView().fireCommand("InitInsert", "");
                        populateRecFlag = "N";
                    }
                    rgCommReceivableClient_OnGridCreated($find("<%= rgCommReceivableClient.ClientID%>"), '');
                }

                function imgHotKeys_OnMouseOver(sender, args) {
                    var grid = sender.id.split("_")[0];
                    var radToolTip = $find("<%= ucHotKeys.ClientID %>" + "_rtHotKey");
                    radToolTip.show();
                    $telerik.findControl(document, "rtHotKey").set_targetControlID(sender.id);
                    if (grid == "rgCommReceivableClient") {
                        ShowHideHotKeys('N', 'Y', 'Y', 'Y', 'N', 'N', 'N', 'N', 'N', 'N', 'N');
                    }
                }

                function CommRece_XMLForm(comm_rcv_id, start_date, end_date, comm_pln_id, remarks, Mode) {

                    CommReceXML = CommReceXML + "<comm_rec><comm_rcv_id>" + comm_rcv_id + "</comm_rcv_id>";
                    CommReceXML = CommReceXML + "<start_date>" + new Date(start_date).format("dd-MMM-yyyy") + "</start_date>";
                    CommReceXML = CommReceXML + "<end_date>" + new Date(end_date).format("dd-MMM-yyyy") + "</end_date>";
                    CommReceXML = CommReceXML + "<comm_pln_id>" + comm_pln_id + "</comm_pln_id>";
                    CommReceXML = CommReceXML + "<remarks>" + remarks + "</remarks>";
                    CommReceXML = CommReceXML + "<opmode>" + Mode + "</opmode></comm_rec>";
                }

                function FormCommReceXML() {
                    CommReceXML = "";

                    var masterTableView = $find("<%=rgCommReceivableClient.ClientID %>").get_masterTableView();
                    var rgCommReceivableClient = $find("<%=rgCommReceivableClient.ClientID %>");
                    var dataItemCount = masterTableView.get_dataItems().length;
                    for (itemIndex = 0; itemIndex < dataItemCount; itemIndex++) {
                        var dataItem = masterTableView.get_dataItems()[itemIndex];
                        if (dataItem.get_itemIndexHierarchical() < 0) {
                            var start_date = rgCommReceivableClient.get_batchEditingManager().getCellValue(dataItem.get_cell("DueFromDate"));
                            var end_date = rgCommReceivableClient.get_batchEditingManager().getCellValue(dataItem.get_cell("DueEndDate"));
                            var comm_pln_id = rgCommReceivableClient.get_batchEditingManager().getCellValue(dataItem.get_cell("comm_pln_id"));
                            var remarks = rgCommReceivableClient.get_batchEditingManager().getCellValue(dataItem.get_cell("Remarks"));
                            CommRece_XMLForm("", start_date, end_date, comm_pln_id, remarks, "INSERT");
                        }
                        else {
                            break;
                        }
                    }
                    var rlbCommRecClient = $find("<%= rlbCommRecClient.ClientID %>");
                    var listBoxItemCount = rlbCommRecClient.get_items().get_count();
                    for (listItemIndex = 0; listItemIndex < listBoxItemCount; listItemIndex++) {
                        var item = rlbCommRecClient.getItem(listItemIndex);
                        CommRece_XMLForm(item.get_value(), item.get_text().split("|")[1], item.get_text().split("|")[2], item.get_text().split("|")[0], item.get_text().split("|")[3], "UPDATE");
                    }

                    var rlbCommRecDelete = $find("<%= rlbCommRecDelete.ClientID %>");
                    if (rlbCommRecDelete.get_items().get_count() > 0) {
                        var listBoxItemCount = rlbCommRecDelete.get_items().get_count();
                        for (listItemIndex = 0; listItemIndex < listBoxItemCount; listItemIndex++) {
                            var item = rlbCommRecDelete.getItem(listItemIndex);
                            CommRece_XMLForm(item.get_value(), "", "", "", "", "DELETE");
                        }
                    }
                }


                function ibSaveChanges_OnClientClick(sender) {
                    var currEditRow;
                    currEditRow = $find("<%= rgCommReceivableClient.ClientID %>").get_batchEditingManager().get_currentlyEditedRow();
                    if (currEditRow == null) {
                        var rgCommReceivableClient = $find("<%= rgCommReceivableClient.ClientID %>");
                        var masterTableView = $find("<%= rgCommReceivableClient.ClientID %>").get_masterTableView();
                        var result;
                        var GridHasChanges = rgCommReceivableClient.get_batchEditingManager().hasChanges(masterTableView);
                        if ((GridHasChanges == true) || ($find("<%= rlbCommRecDelete.ClientID %>").get_items().get_count() > 0)) {
                            $find("<%= ralpCommRecClient.ClientID%>").show("<%= tblCommReceivableClient.ClientID%>");
                            result = FormCommReceXML();
                            if (result == false) {
                                return false;
                            }
                            PageMethods.ManageCommReceXML("<comm_receivables>" + CommReceXML + "</comm_receivables>", ManageCommReceXMLSuccess, ManageCommReceXMLFailure);
                        }
                        else {
                            alert("No changes to save");
                        }
                        return false;
                    }
                    else {
                        return false;
                    }
                }

                function ManageCommReceXMLSuccess(result) {
                    if (result.split("|")[0] == "ERROR") {
                        alert(result.split("|")[1]);
                    }
                    else {
                        BindCommRecClient();
                    }
                    $find("<%= ralpCommRecClient.ClientID%>").hide("<%= tblCommReceivableClient.ClientID%>");
                }

                function ManageCommReceXMLFailure(result) {
                    $find("<%= ralpCommRecClient.ClientID%>").hide("<%= tblCommReceivableClient.ClientID%>");
                    alert(result.get_message());
                }

                function rgCommReceivableClient_OnBatchEditCellValueChanged(sender, args) {
                    if (args.get_row().id.toString().indexOf("-") == -1) {
                        if (args.get_columnUniqueName() == "DueFromDate" || args.get_columnUniqueName() == "DueEndDate" || args.get_columnUniqueName() == "Remarks" || args.get_columnUniqueName() == "comm_pln_id") {
                            var dataItem = args.get_row().control;
                            if (dataItem.getDataKeyValue("DueFromDate") != null) {
                                var old_start_date = new Date(dataItem.getDataKeyValue("DueFromDate")).format("MM-dd-yyyy");

                            }
                            if (dataItem.getDataKeyValue("DueEndDate") != null) {
                                var old_end_date = new Date(dataItem.getDataKeyValue("DueEndDate")).format("MM-dd-yyyy");

                            }
                            var old_remarks = dataItem.getDataKeyValue("Remarks");
                            var old_comm_pln_id = dataItem.getDataKeyValue("comm_pln_id");
                            var comm_rcv_id = dataItem.getDataKeyValue("comm_rcv_id");

                            if (args.get_columnUniqueName() == "comm_pln_id") {
                                var comm_pln_id = args.get_editorValue();
                                var start_date = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "DueFromDate"));
                                var end_date = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "DueEndDate"));
                                var remarks = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "Remarks"));
                                var comm_pln_id = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "comm_pln_id"));
                            }
                            if (args.get_columnUniqueName() == "DueFromDate") {
                                var start_date = args.get_editorValue();
                                var comm_pln_id = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "comm_pln_id"));
                                var end_date = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "DueEndDate"));
                                var remarks = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "Remarks"));
                                var start_date = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "DueFromDate"));
                            }
                            if (args.get_columnUniqueName() == "DueEndDate") {
                                var end_date = args.get_editorValue();
                                var comm_pln_id = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "comm_pln_id"));
                                var start_date = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "DueFromDate"));
                                var remarks = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "Remarks"));
                                var end_date = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "DueEndDate"));
                            }
                            if (args.get_columnUniqueName() == "Remarks") {
                                var remarks = args.get_editorValue();
                                var comm_pln_id = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "comm_pln_id"));
                                var start_date = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "DueFromDate"));
                                var end_date = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "DueEndDate"));
                                var remarks = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "Remarks"));
                            }

                            var rlbCommRecClient = $find("<%= rlbCommRecClient.ClientID %>");
                            var matchItem = rlbCommRecClient.findItemByValue(comm_rcv_id);
                            if (matchItem == null) {
                                var item = new Telerik.Web.UI.RadListBoxItem();
                                item.set_text(comm_pln_id + "|" + start_date + "|" + end_date + "|" + remarks);
                                item.set_value(comm_rcv_id);
                                rlbCommRecClient.trackChanges();
                                rlbCommRecClient.get_items().add(item);
                                rlbCommRecClient.commitChanges();
                            }
                            else {
                                if (old_comm_pln_id != comm_pln_id || old_start_date != start_date || old_end_date != end_date || old_remarks != remarks) {
                                    matchItem.set_text(comm_pln_id + "|" + start_date + "|" + end_date + "|" + remarks);
                                }
                                else {
                                    rlbCommRecClient.trackChanges();
                                    rlbCommRecClient.get_items().remove(matchItem); ;
                                    rlbCommRecClient.commitChanges();
                                }
                            }
                        }
                    }
                }

                function GetSelectedItem() {
                    var masterTableView = $find("<%= rgCommReceivableClient.ClientID %>").get_masterTableView();
                    var currentRecIndex = $find("<%= rgCommReceivableClient.ClientID %>").get_batchEditingManager().get_currentlyEditedRow().id.split("__")[1];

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
                    var totItemCount = $find("<%= rgCommReceivableClient.ClientID %>").get_masterTableView().get_dataItems().length;
                    for (itemIndex = 0; itemIndex < totItemCount; itemIndex++) {
                        if ($find("<%= rgCommReceivableClient.ClientID %>").get_masterTableView().get_dataItems()[itemIndex].get_itemIndexHierarchical() < 0)
                            count++;
                        else
                            break;
                    }
                    return count;
                }

                function rcbCommPlan_OnKeyDown(sender, event) {
                    if (event.keyCode == '<%= Resources.ShortCutKeys.CopyField %>') {
                        event.preventDefault();
                        var masterTableView = $find("<%= rgCommReceivableClient.ClientID %>").get_masterTableView();
                        var lblEdPtyNum = "";
                        var lblEdPlan = "";
                        var lblProduct = "";
                        var lblEdCarrierName = "";
                        var rtbPlnID = "";
                        if (GetSelectedItem() == false)
                            return false;

                        lblEdPtyNum = masterTableView.getCellByColumnUniqueName(selectedItem, "CarrierNum").children[0].innerHTML.trim();
                        lblEdPlan = masterTableView.getCellByColumnUniqueName(selectedItem, "PlanCode").children[0].innerHTML.trim();
                        lblProduct = masterTableView.getCellByColumnUniqueName(selectedItem, "ProductType").children[0].innerHTML.trim();
                        lblEdCarrierName = masterTableView.getCellByColumnUniqueName(selectedItem, "CarrierName").children[0].innerHTML.trim();
                        rtbPlnID = masterTableView.getCellByColumnUniqueName(selectedItem, "comm_pln_id").children[0].innerHTML.trim();
                        sender.control.get_items().clear();
                        sender.control.clearSelection();
                        sender.control.set_text(masterTableView.getCellByColumnUniqueName(selectedItem, "Policy").children[0].innerHTML.trim());
                        sender.control.set_value(rtbPlnID.trim());
                        document.getElementById(sender.control.get_id().replace("Policy_rcbCommPlan", "CarrierNum_lblEdPtyNum")).innerHTML = lblEdPtyNum.trim();
                        document.getElementById(sender.control.get_id().replace("Policy_rcbCommPlan", "PlanCode_lblEdPlan")).innerHTML = lblEdPlan.trim();
                        document.getElementById(sender.control.get_id().replace("Policy_rcbCommPlan", "ProductType_lblProduct")).innerHTML = lblProduct.trim();
                        document.getElementById(sender.control.get_id().replace("Policy_rcbCommPlan", "CarrierName_lblEdCarrierName")).innerHTML = lblEdCarrierName.trim();
                        $find(sender.control.get_id().replace("Policy_rcbCommPlan", "comm_pln_id_rtbPlnID")).set_value(rtbPlnID.trim());
                    }
                }

                function rdpStartDate_OnKeyDown(sender, event) {
                    if (event.keyCode == '<%= Resources.ShortCutKeys.CopyField %>') {
                        event.preventDefault();
                        var masterTableView = $find("<%= rgCommReceivableClient.ClientID %>").get_masterTableView();
                        var DueFromDate = "";

                        if (GetSelectedItem() == false)
                            return false;
                        DueFromDate = masterTableView.getCellByColumnUniqueName(selectedItem, "DueFromDate").children[0].innerText.trim();
                        sender.control.set_selectedDate(new Date(DueFromDate));
                    }
                }

                function rdpEndDate_OnKeyDown(sender, event) {
                    if (event.keyCode == '<%= Resources.ShortCutKeys.CopyField %>') {
                        event.preventDefault();
                        var masterTableView = $find("<%= rgCommReceivableClient.ClientID %>").get_masterTableView();
                        var DueEndDate = "";

                        if (GetSelectedItem() == false)
                            return false;
                        DueEndDate = masterTableView.getCellByColumnUniqueName(selectedItem, "DueEndDate").children[0].innerText.trim();
                        sender.control.set_selectedDate(new Date(DueEndDate));
                    }
                }

                function rtbRemarks_OnKeyDown(sender, event) {
                    if (event.keyCode == '<%= Resources.ShortCutKeys.CopyField %>') {
                        event.preventDefault();
                        var masterTableView = $find("<%= rgCommReceivableClient.ClientID %>").get_masterTableView();
                        var Remarks = "";

                        if (GetSelectedItem() == false)
                            return false;
                        Remarks = masterTableView.getCellByColumnUniqueName(selectedItem, "Remarks").children[0].innerText.trim();
                        sender.control.set_value(Remarks.trim());
                    }
                }                

                function rcbCommPlan_OnClientKeyPressing(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        if (args.get_domEvent().keyCode == "9" || args.get_domEvent().keyCode == "13") {
                            sender.set_value(sender.get_highlightedItem().get_value());
                        }
                    }
                }
            </script>
        </telerik:RadScriptBlock>
        <uc:ucHotKeys ID="ucHotKeys" runat="server" />
        <table id="tblCommReceivableClient" runat="server" width="100%" style="table-layout: fixed;">
            <tr>
                <td>
                    <table>
                        <tr>
                            <td style="white-space: nowrap;">
                                <asp:ImageButton ID="imgFind" runat="server" Height="20px" Width="20px" ImageUrl="~/Picture/FindImage.jpg"
                                    ToolTip="Search Commission Groups" OnClientClick="return imgFind_OnClientClicked(this);" />
                            </td>
                            <td style="width: 50px;">
                                <asp:Label ID="lblGrpName" runat="server" Text="Name"></asp:Label>
                            </td>
                            <td>
                                <uc:ucCommGroupForGrid ID="ucCommGroupForGrid" runat="server" />
                            </td>
                            <td width="10px">
                            </td>
                            <td style="width: 110px;">
                                <asp:Label ID="lblReceType" runat="server" Text="Receivable Type"></asp:Label>
                            </td>
                            <td>
                                <telerik:RadTextBox ID="rtbReceType" runat="server" ReadOnly="true" onkeydown="PreventBackSpaceTemp(this, event);"
                                    ClientEvents-OnKeyPress="RestrictEnterKey" AutoPostBack="false">
                                </telerik:RadTextBox>
                            </td>
                        </tr>
                    </table>
                    <table id="tblCommReceivableClientMain" runat="server" width="100%" style="table-layout: fixed;">
                        <tr>
                            <td colspan="4">
                                <telerik:RadGrid ID="rgCommReceivableClient" runat="server" AllowMultiColumnSorting="true"
                                    PageSize="100" GroupPanelPosition="Top" AllowPaging="true" Width="100%" AutoGenerateColumns="false"
                                    AllowFilteringByColumn="true" AllowSorting="true" PagerStyle-AlwaysVisible="true"
                                    GridLines="None" HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true"
                                    OnKeyDown="rgCommReceivableClient_OnKeyDown(this,event);">
                                    <ClientSettings>
                                        <ClientEvents OnGridCreated="rgCommReceivableClient_OnGridCreated" OnCommand="rgCommReceivableClient_OnCommand"
                                            OnRowDataBound="rgCommReceivableClient_OnRowDataBound" OnBatchEditOpening="rgCommReceivableClient_OnBatchEditOpening"
                                            OnBatchEditClosed="rgCommReceivableClient_OnBatchEditClosed" OnRowClick="rgCommReceivableClient_OnRowClick"
                                            OnBatchEditOpened="rgCommReceivableClient_OnBatchEditOpened" OnBatchEditCellValueChanged="rgCommReceivableClient_OnBatchEditCellValueChanged" />
                                        <Scrolling AllowScroll="true" UseStaticHeaders="true" FrozenColumnsCount="6" />
                                        <Selecting AllowRowSelect="true" />
                                    </ClientSettings>
                                    <ValidationSettings ValidationGroup="vgCommReceivableClient" />
                                    <MasterTableView AutoGenerateColumns="false" AllowMultiColumnSorting="true" CommandItemDisplay="Top"
                                        InsertItemDisplay="Bottom" EditMode="Batch" Width="100%" ClientDataKeyNames="ActualCommAmt,comm_rcv_id,DueFromDate,DueEndDate,comm_pln_id,Remarks,Autoflag">
                                        <BatchEditingSettings EditType="Row" OpenEditingEvent="Click" />
                                        <NoRecordsTemplate>
                                            <left>
                                            No records to display.</left>
                                        </NoRecordsTemplate>
                                        <CommandItemTemplate>
                                            <table id="tblCommRecClientGrid" runat="server" width="100%">
                                                <tr>
                                                    <td style="white-space: nowrap; width: 10px">
                                                        <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                            ToolTip="Add Receivables" OnClientClick="return lnkAddRec_OnClientClick(this);" />
                                                    </td>
                                                    <td style="white-space: nowrap; width: 90px">
                                                        <asp:LinkButton ID="lnkAddRec" runat="server" Text="Add Receivables" OnClientClick="return lnkAddRec_OnClientClick(this);"
                                                            CommandName="InitInsert" SkinID="NoBold"></asp:LinkButton>
                                                    </td>
                                                    <td style="width: 10px; white-space: nowrap;">
                                                        <asp:ImageButton ID="ibSaveChanges" runat="server" CausesValidation="true" ImageUrl="~\Picture\Save.gif"
                                                            ToolTip="Save changes" OnClientClick="return ibSaveChanges_OnClientClick(this)" />
                                                    </td>
                                                    <td style="white-space: nowrap; width: 75px;">
                                                        <asp:LinkButton ID="lbSaveChanges" runat="server" Text="Save changes" OnClientClick="return ibSaveChanges_OnClientClick(this)"></asp:LinkButton>
                                                    </td>
                                                    <td style="width: 10px; white-space: nowrap;">
                                                        <asp:ImageButton ID="ibCancelChanges" runat="server" ImageUrl="~\Picture\Cancel.gif"
                                                            ToolTip="Cancel changes" OnClientClick="return lbCancelChanges_OnClientClick(this)" />
                                                    </td>
                                                    <td align="left" style="white-space: nowrap;">
                                                        <asp:LinkButton ID="lbCancelChanges" runat="server" Text="Cancel changes" OnClientClick="return lbCancelChanges_OnClientClick(this)"></asp:LinkButton>
                                                        &nbsp;
                                                        <telerik:RadButton ID="rbCommRecClient" runat="server" Text="Get Commision Receivables(F8)"
                                                            OnClientClicking="rbCommRecClient_OnClientClicking" AutoPostBack="false">
                                                        </telerik:RadButton>
                                                    </td>
                                                    <td align="right" style="width: 70px; white-space: nowrap;">
                                                        <asp:LinkButton ID="lnkCRClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                            Visible="true" OnClientClick="return lnkCRClearFilter_OnClientClick(this);">
                                                        </asp:LinkButton>
                                                    </td>
                                                    <td align="right" style="width: 63px; white-space: nowrap;">
                                                        <asp:LinkButton ID="lnkCRShowFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"
                                                            OnClientClick="return lnkCRShowFilter_OnClientClick(this);" Visible="true">
                                                        </asp:LinkButton>
                                                    </td>
                                                    <td align="right" style="white-space: nowrap; width: 25px">
                                                        <asp:ImageButton ID="imgHotKeys" runat="server" OnClientClick="return false" OnMouseOver="return imgHotKeys_OnMouseOver(this);"
                                                            ImageUrl="~/Picture/HotKeys.png" Height="18px" Width="18px" />
                                                    </td>
                                                    <td align="right" width="20px" style="white-space: nowrap;">
                                                        <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                            Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" OnClientClick="return imgRefresh_OnClientClick(this)" />
                                                    </td>
                                                </tr>
                                            </table>
                                        </CommandItemTemplate>
                                        <Columns>
                                            <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" UniqueName="DelCmdClmn">
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="True" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="True" />
                                            </telerik:GridButtonColumn>
                                            <telerik:GridTemplateColumn DataField="Policy" HeaderText="Policy" UniqueName="Policy"
                                                SortExpression="Policy" FilterControlAltText="Filter Policy column" FilterControlWidth="140px"
                                                CurrentFilterFunction="EqualTo">
                                                <FilterTemplate>
                                                    <telerik:RadComboBox ID="rcbFilterCommPlan" runat="server" EmptyMessage="" Width="88%"
                                                        MarkFirstMatch="true" DataValueField="comm_pln_id" DropDownWidth="870px" EnableLoadOnDemand="true"
                                                        ChangeTextOnKeyBoardNavigation="true" OnClientItemsRequesting="rcbCommPlan_OnClientItemsRequesting"
                                                        OnClientItemsRequested="rcbCommPlan_OnClientItemsRequested" HighlightTemplatedItems="true"
                                                        AutoPostBack="false" Filter="StartsWith" OnClientKeyPressing="rcbCommPlan_OnClientKeyPressing">
                                                        <HeaderTemplate>
                                                            <table width="100%" cellpadding="0" cellspacing="0" style="table-layout: fixed;">
                                                                <tr>
                                                                    <td align="left" style="width: 15%" valign="top">
                                                                        <asp:Label ID="lblPolicy" runat="server" Text="Policy">
                                                                        </asp:Label>
                                                                    </td>
                                                                    <td align="left" style="width: 27%;" valign="top">
                                                                        <asp:Label ID="lblCarrier" runat="server" Text="Carrier">
                                                                        </asp:Label>
                                                                    </td>
                                                                    <td align="left" style="width: 9%" valign="top">
                                                                        <asp:Label ID="lblPlan" runat="server" Text="Plan">
                                                                        </asp:Label>
                                                                    </td>
                                                                    <td align="left" style="width: 11%" valign="top">
                                                                        <asp:Label ID="lblProduct" runat="server" Text="Product">
                                                                        </asp:Label>
                                                                    </td>
                                                                    <td align="left" style="width: 10%" valign="top">
                                                                        <asp:Label ID="lblEffDate" runat="server" Text="Eff Date">
                                                                        </asp:Label>
                                                                    </td>
                                                                    <td align="left" style="width: 12%" valign="top">
                                                                        <asp:Label ID="lblRenewalDate" runat="server" Text="Renewal Date">
                                                                        </asp:Label>
                                                                    </td>
                                                                    <td align="left" style="width: 10%" valign="top">
                                                                        <asp:Label ID="lblTermDate" runat="server" Text="Term Date">
                                                                        </asp:Label>
                                                                    </td>
                                                                    <td align="left" style="width: 10%" valign="top">
                                                                        <asp:Label ID="lblProjComm" runat="server" Text="Proj Comm">
                                                                        </asp:Label>
                                                                    </td>
                                                                    <td align="left" style="width: 13%" valign="top">
                                                                        <asp:Label ID="lblProjCommPer" runat="server" Text="Proj Comm %">
                                                                        </asp:Label>
                                                                    </td>
                                                                    <td align="left" style="width: 0px; display: none" valign="top">
                                                                        <asp:Label ID="lblPolicyID" runat="server" Text="">
                                                                        </asp:Label>
                                                                    </td>
                                                                </tr>
                                                            </table>
                                                        </HeaderTemplate>
                                                        <ClientItemTemplate>
                                                         
                                       <table valign="top"  cellpadding="0" cellspacing="0" style="table-layout: fixed;">
                                         <tr >
                                            <td align="left" style="width: 11%; " valign="top">
                                                #= Text #
                                              </td>
                                              <td align="left" style="width: 23%" valign="top">
                                                    #= Attributes.CarrierName #     
                                               </td>
                                              <td align="left" style="width: 8%" valign="top">
                                                    #= Attributes.Plan #     
                                               </td>
                                              <td align="left" style="width: 8%" valign="top">
                                                    #= Attributes.Product #     
                                               </td>
                                              <td align="center" style="width: 10%" valign="top">
                                                    #= Attributes.EffDate #     
                                               </td>
                                              <td align="left" style="width: 10%" valign="top">
                                                    #= Attributes.RenewalDate #     
                                               </td>
                                              <td align="left" style="width: 10%" valign="top">
                                                    #= Attributes.TermDate #     
                                               </td>
                                              <td align="right" style="width: 6%" valign="top">
                                                    #= Attributes.ProjComm #     
                                               </td>
                                              <td align="center" style="width: 12%" valign="top">
                                                    #= Attributes.ProjCommPercent #     
                                               </td>
                                               <td align="center" style="width: 0px; display:none" valign="top" >
                                                     #= Attributes.CommPlanID #     
                                               </td>
                                       </tr>
                                 </table>
                                                        </ClientItemTemplate>
                                                        <WebServiceSettings Path="CommReceivables.aspx" Method="GetCommPlans">
                                                        </WebServiceSettings>
                                                    </telerik:RadComboBox>
                                                </FilterTemplate>
                                                <EditItemTemplate>
                                                    <telerik:RadComboBox ID="rcbCommPlan" runat="server" EmptyMessage="" Width="120px" MarkFirstMatch="true"
                                                        AutoPostBack="false" DataValueField="comm_pln_id" DropDownWidth="870px" EnableLoadOnDemand="true" Filter="StartsWith"
                                                        HighlightTemplatedItems="true" TabIndex="1" OnClientItemsRequesting="rcbCommPlan_OnClientItemsRequesting"
                                                        OnClientItemsRequested="rcbCommPlan_OnClientItemsRequested" OnClientDropDownClosed="rcbCommplan_OnClientDropDownClosed"
                                                        ChangeTextOnKeyBoardNavigation="true" OnKeyDown="return rcbCommPlan_OnKeyDown(this,event);"
                                                        OnClientKeyPressing="rcbCommPlan_OnClientKeyPressing">
                                                        <HeaderTemplate>
                                                            <table width="100%" cellpadding="0" cellspacing="0" style="table-layout: fixed;">
                                                                <tr>
                                                                    <td align="left" style="width: 15%" valign="top">
                                                                        <asp:Label ID="lblPolicy" runat="server" Text="Policy">
                                                                        </asp:Label>
                                                                    </td>
                                                                    <td align="left" style="width: 27%;" valign="top">
                                                                        <asp:Label ID="lblCarrier" runat="server" Text="Carrier">
                                                                        </asp:Label>
                                                                    </td>
                                                                    <td align="left" style="width: 9%" valign="top">
                                                                        <asp:Label ID="lblPlan" runat="server" Text="Plan">
                                                                        </asp:Label>
                                                                    </td>
                                                                    <td align="left" style="width: 11%" valign="top">
                                                                        <asp:Label ID="lblProduct" runat="server" Text="Product">
                                                                        </asp:Label>
                                                                    </td>
                                                                    <td align="left" style="width: 10%" valign="top">
                                                                        <asp:Label ID="lblEffDate" runat="server" Text="Eff Date">
                                                                        </asp:Label>
                                                                    </td>
                                                                    <td align="left" style="width: 12%" valign="top">
                                                                        <asp:Label ID="lblRenewalDate" runat="server" Text="Renewal Date">
                                                                        </asp:Label>
                                                                    </td>
                                                                    <td align="left" style="width: 10%" valign="top">
                                                                        <asp:Label ID="lblTermDate" runat="server" Text="Term Date">
                                                                        </asp:Label>
                                                                    </td>
                                                                    <td align="left" style="width: 10%" valign="top">
                                                                        <asp:Label ID="lblProjComm" runat="server" Text="Proj Comm">
                                                                        </asp:Label>
                                                                    </td>
                                                                    <td align="left" style="width: 13%" valign="top">
                                                                        <asp:Label ID="lblProjCommPer" runat="server" Text="Proj Comm %">
                                                                        </asp:Label>
                                                                    </td>
                                                                    <td align="left" style="width: 0px; display: none" valign="top">
                                                                        <asp:Label ID="lblPolicyID" runat="server" Text="">
                                                                        </asp:Label>
                                                                    </td>
                                                                </tr>
                                                            </table>
                                                        </HeaderTemplate>
                                                        <ClientItemTemplate>
                                                    <table valign="top" cellpadding="0" cellspacing="0" style="table-layout: fixed;">
                                                        <tr>
                                                            <td align="left" style="width: 11%; " valign="top">
                                                                 #= Text #
                                                            </td>
                                                             <td align="left" style="width: 23%" valign="top">
                                                                #= Attributes.CarrierName #     
                                                            </td>
                                                            <td align="left" style="width: 8%" valign="top">
                                                                #= Attributes.Plan #     
                                                             </td>
                                                            <td align="left" style="width: 8%" valign="top">
                                                                #= Attributes.Product #     
                                                             </td>
                                                            <td align="center" style="width: 10%" valign="top">
                                                                #= Attributes.EffDate #     
                                                            </td>
                                                            <td align="left" style="width: 10%" valign="top">
                                                                #= Attributes.RenewalDate #     
                                                            </td>
                                                            <td align="left" style="width: 10%" valign="top">
                                                                #= Attributes.TermDate #     
                                                            </td>
                                                            <td align="right" style="width: 6%" valign="top">
                                                                #= Attributes.ProjComm #     
                                                            </td>
                                                            <td align="center" style="width: 12%" valign="top">
                                                                #= Attributes.ProjCommPercent #     
                                                            </td>
                                                            <td align="center" style="width: 0px; display:none" valign="top" >
                                                                #= Attributes.CommPlanID #     
                                                            </td>
                                                         </tr>
                                                        </table>
                                                        </ClientItemTemplate>
                                                        <WebServiceSettings Path="CommReceivables.aspx" Method="GetCommPlans">
                                                        </WebServiceSettings>
                                                    </telerik:RadComboBox>
                                                    <asp:Label ID="lblStarPolicy" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                    <br />
                                                    <asp:CustomValidator ID="cvPolicy" runat="server" ControlToValidate="rcbCommPlan"
                                                        Display="Dynamic" ValidateEmptyText="true" ErrorMessage="Please select Policy"
                                                        ValidationGroup="vgCommReceivables" ForeColor="Red" ClientValidationFunction="cvPolicy_ClientValidationFunction">
                                                    </asp:CustomValidator>
                                                </EditItemTemplate>
                                                <ClientItemTemplate>
                                                    #= Policy #
                                                </ClientItemTemplate>
                                                <ItemStyle Width="200px" VerticalAlign="Top" Wrap="false" />
                                                <HeaderStyle Width="200px" Font-Bold="True" Wrap="false" VerticalAlign="Top" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="CarrierNum" FilterControlAltText="Filter CarrierNum column"
                                                HeaderText="Carrier" SortExpression="CarrierNum" UniqueName="CarrierNum" AutoPostBackOnFilter="false"
                                                FilterControlWidth="70px" CurrentFilterFunction="StartsWith">
                                                <EditItemTemplate>
                                                    <asp:Label ID="lblEdPtyNum" runat="server" SkinID="NoBold">
                                                    </asp:Label>
                                                </EditItemTemplate>
                                                <ClientItemTemplate>
                                                    #= CarrierNum #
                                                </ClientItemTemplate>
                                                <HeaderStyle Font-Bold="true" HorizontalAlign="Center" Width="110px" Wrap="false"
                                                    VerticalAlign="Top" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="110px" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="PlanCode" FilterControlAltText="Filter PlanCode column"
                                                HeaderText="Plan" SortExpression="PlanCode" UniqueName="PlanCode" AutoPostBackOnFilter="false"
                                                FilterControlWidth="70px" CurrentFilterFunction="StartsWith">
                                                <EditItemTemplate>
                                                    <asp:Label ID="lblEdPlan" runat="server" SkinID="NoBold">
                                                    </asp:Label>
                                                </EditItemTemplate>
                                                <ClientItemTemplate>
                                                    #= PlanCode #
                                                </ClientItemTemplate>
                                                <HeaderStyle Font-Bold="true" HorizontalAlign="Center" Width="110px" Wrap="false"
                                                    VerticalAlign="Top" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="110px" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="DueFromDate" FilterControlAltText="Filter DueFromDate column"
                                                HeaderText="Due From Date" SortExpression="DueFromDate" UniqueName="DueFromDate"
                                                AutoPostBackOnFilter="false" FilterControlWidth="110px" CurrentFilterFunction="EqualTo">
                                                <EditItemTemplate>
                                                    <telerik:RadDatePicker ID="rdpStartDate" runat="server" Width="100px">
                                                        <DateInput ID="diDOB" runat="server" DateFormat="MM-dd-yyyy" TabIndex="2" Width="5px"
                                                            OnKeyDown="rdpStartDate_OnKeyDown(this,event);">
                                                        </DateInput>
                                                    </telerik:RadDatePicker>
                                                    <asp:Label ID="lblStarStartDate" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                    <br />
                                                    <asp:RequiredFieldValidator ID="rfvStartDate" runat="server" ControlToValidate="rdpStartDate"
                                                        ValidationGroup="vgCommReceivableClient" ForeColor="Red" ErrorMessage="Please select Due From Date"
                                                        Display="Dynamic"></asp:RequiredFieldValidator>
                                                </EditItemTemplate>
                                                <ClientItemTemplate>
                                                    #= DueFromDate #
                                                </ClientItemTemplate>
                                                <ItemStyle HorizontalAlign="Center" Width="150px" VerticalAlign="Top" />
                                                <HeaderStyle Width="150px" Font-Bold="True" Wrap="false" VerticalAlign="Top" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="DueEndDate" FilterControlAltText="Filter DueEndDate column"
                                                HeaderText="Due End Date" SortExpression="DueEndDate" UniqueName="DueEndDate"
                                                AutoPostBackOnFilter="false" FilterControlWidth="100px" CurrentFilterFunction="EqualTo">
                                                <EditItemTemplate>
                                                    <telerik:RadDatePicker ID="rdpEndDate" runat="server" Width="100px">
                                                        <DateInput ID="diDOB" runat="server" DateFormat="MM-dd-yyyy" TabIndex="2" Width="5px"
                                                            OnKeyDown="return rdpEndDate_OnKeyDown(this,event);">
                                                        </DateInput>
                                                    </telerik:RadDatePicker>
                                                    <asp:Label ID="lblStarEndtDate" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                    <br />
                                                    <asp:RequiredFieldValidator ID="rfvEndDate" runat="server" ControlToValidate="rdpEndDate"
                                                        ValidationGroup="vgCommReceivableClient" ForeColor="Red" ErrorMessage="Please select Due End Date"
                                                        Display="Dynamic"></asp:RequiredFieldValidator>
                                                </EditItemTemplate>
                                                <ClientItemTemplate>
                                                    #= DueEndDate #
                                                </ClientItemTemplate>
                                                <ItemStyle HorizontalAlign="Center" Width="150px" VerticalAlign="Top" />
                                                <HeaderStyle Width="150px" Font-Bold="True" Wrap="false" VerticalAlign="Top" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="RecdDate" HeaderText="Recd Date" FilterControlAltText="Filter RecdDate column"
                                                AutoPostBackOnFilter="false" FilterControlWidth="80px" SortExpression="RecdDate"
                                                UniqueName="RecdDate" CurrentFilterFunction="EqualTo">
                                                <ClientItemTemplate>
                                                    #= RecdDate #
                                                </ClientItemTemplate>
                                                <ItemStyle HorizontalAlign="Center" Width="120px" VerticalAlign="Top" />
                                                <HeaderStyle Width="120px" Font-Bold="True" Wrap="false" VerticalAlign="Top" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="Autoflag" FilterControlAltText="Filter Autoflag column"
                                                HeaderText="Auto?" SortExpression="Autoflag" UniqueName="Autoflag" AutoPostBackOnFilter="false"
                                                FilterControlWidth="110px">
                                                <EditItemTemplate>
                                                    <asp:CheckBox ID="cbflag" runat="server" Enabled="false"  CssClass="SmallCheckbox"/>
                                                </EditItemTemplate>
                                                <ItemTemplate>
                                                    <asp:CheckBox ID="cbflag" runat="server" Enabled="false" Height="10px"  CssClass="SmallCheckbox"/>
                                                </ItemTemplate>
                                                <FilterTemplate>
                                                    <telerik:RadComboBox ID="rcbAutoflag" runat="server" Width="40px" Filter="StartsWith"
                                                        MarkFirstMatch="true" AutoPostBack="false" AutoPostbackOnFilter="false" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("Autoflag").CurrentFilterValue %>'>
                                                        <Items>
                                                            <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                            <telerik:RadComboBoxItem runat="server" Text="Yes " Value="Y" />
                                                            <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                                        </Items>
                                                    </telerik:RadComboBox>
                                                </FilterTemplate>
                                                <ItemStyle Width="60px" HorizontalAlign="Center" VerticalAlign="Top" />
                                                <HeaderStyle Width="60px" Font-Bold="True" Wrap="false" VerticalAlign="Top" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="comm_pln_id" HeaderText="comm_pln_id" UniqueName="comm_pln_id"
                                                FilterControlAltText="Filter COMM_PLN_ID column" FilterControlWidth="305px" AutoPostBackOnFilter="false"
                                                SortExpression="comm_pln_id" CurrentFilterFunction="StartsWith">
                                                <EditItemTemplate>
                                                    <telerik:RadTextBox ID="rtbPlnID" runat="server" SkinID="NoBold" Width="120px">
                                                    </telerik:RadTextBox>
                                                    <asp:Label ID="lblPlnID" runat="server" Text="*" ForeColor="Red"> </asp:Label>
                                                    </br>
                                                </EditItemTemplate>
                                                <ClientItemTemplate>
                                                            #= comm_pln_id #
                                                </ClientItemTemplate>
                                                <HeaderStyle Font-Bold="true" HorizontalAlign="Center" Width="0px" VerticalAlign="Top" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="0px" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="ProductType" FilterControlAltText="Filter ProductType column"
                                                HeaderText="Product" SortExpression="ProductType" UniqueName="ProductType" AutoPostBackOnFilter="false"
                                                FilterControlWidth="70px" CurrentFilterFunction="StartsWith">
                                                <EditItemTemplate>
                                                    <asp:Label ID="lblProduct" runat="server" SkinID="NoBold">
                                                    </asp:Label>
                                                </EditItemTemplate>
                                                <ClientItemTemplate>
                                                    #= ProductType #
                                                </ClientItemTemplate>
                                                <HeaderStyle Font-Bold="true" HorizontalAlign="Center" Width="110px" Wrap="false"
                                                    VerticalAlign="Top" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="110px" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="ActualCommAmt" FilterControlAltText="Filter ActualCommAmt column"
                                                HeaderText="Actual Comm Amt" SortExpression="ActualCommAmt" UniqueName="ActualCommAmt"
                                                AutoPostBackOnFilter="false" FilterControlWidth="100px" CurrentFilterFunction="StartsWith">
                                                <EditItemTemplate>
                                                    <telerik:RadNumericTextBox ID="rntbActCommAmt" NumberFormat-DecimalDigits="2" runat="server"
                                                        Enabled="false" EnabledStyle-HorizontalAlign="Right" Width="120px">
                                                    </telerik:RadNumericTextBox>
                                                </EditItemTemplate>
                                                <ClientItemTemplate>
                                                    #= ActualCommAmt #
                                                </ClientItemTemplate>
                                                <ItemStyle HorizontalAlign="Right" Width="150px" VerticalAlign="Top" />
                                                <HeaderStyle Width="150px" Font-Bold="True" Wrap="false" VerticalAlign="Top" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="ActualCommPer" FilterControlAltText="Filter ActualCommPer column"
                                                HeaderText="Actual Comm%" SortExpression="ActualCommPer" UniqueName="ActualCommPer"
                                                AutoPostBackOnFilter="false" FilterControlWidth="100px" CurrentFilterFunction="StartsWith">
                                                <EditItemTemplate>
                                                    <telerik:RadNumericTextBox ID="rntbActCommPer" NumberFormat-DecimalDigits="2" runat="server"
                                                        Enabled="false" EnabledStyle-HorizontalAlign="Right" Width="120px">
                                                    </telerik:RadNumericTextBox>
                                                </EditItemTemplate>
                                                <ClientItemTemplate>
                                                    #= ActualCommPer #
                                                </ClientItemTemplate>
                                                <ItemStyle HorizontalAlign="Right" Width="150px" VerticalAlign="Top" />
                                                <HeaderStyle Width="150px" Font-Bold="True" Wrap="false" VerticalAlign="Top" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="ActualHeadcount" FilterControlAltText="Filter ActualHeadcount column"
                                                HeaderText="Actual HeadCount" SortExpression="ActualHeadcount" UniqueName="ActualHeadcount"
                                                AutoPostBackOnFilter="false" FilterControlWidth="100px" CurrentFilterFunction="StartsWith">
                                                <EditItemTemplate>
                                                    <telerik:RadNumericTextBox ID="rntbActHeadCount" NumberFormat-DecimalDigits="2" runat="server"
                                                        Enabled="false" EnabledStyle-HorizontalAlign="Right" Width="120px">
                                                    </telerik:RadNumericTextBox>
                                                </EditItemTemplate>
                                                <ClientItemTemplate>
                                                    #= ActualHeadcount #
                                                </ClientItemTemplate>
                                                <ItemStyle HorizontalAlign="Right" Width="150px" VerticalAlign="Top" />
                                                <HeaderStyle Width="150px" Font-Bold="True" Wrap="false" VerticalAlign="Top" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="ActualPremiumAmt" FilterControlAltText="Filter ActualPremiumAmt column"
                                                HeaderText="Actual Premium Amt" SortExpression="ActualPremiumAmt" UniqueName="ActualPremiumAmt"
                                                AutoPostBackOnFilter="false" FilterControlWidth="100px" CurrentFilterFunction="StartsWith">
                                                <EditItemTemplate>
                                                    <telerik:RadNumericTextBox ID="rntbActPreAmt" NumberFormat-DecimalDigits="2" runat="server"
                                                        Enabled="false" EnabledStyle-HorizontalAlign="Right" Width="120px">
                                                    </telerik:RadNumericTextBox>
                                                </EditItemTemplate>
                                                <ClientItemTemplate>
                                                    #= ActualPremiumAmt #
                                                </ClientItemTemplate>
                                                <ItemStyle HorizontalAlign="Right" Width="150px" VerticalAlign="Top" />
                                                <HeaderStyle Width="150px" Font-Bold="True" Wrap="false" VerticalAlign="Top" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="Remarks" FilterControlAltText="Filter Remarks column"
                                                HeaderText="Remarks" SortExpression="Remarks" UniqueName="Remarks" AutoPostBackOnFilter="false"
                                                FilterControlWidth="80px" CurrentFilterFunction="StartsWith">
                                                <EditItemTemplate>
                                                    <telerik:RadTextBox ID="rtbRemarks" runat="server" TextMode="MultiLine" MaxLength="512"
                                                        Width="100px" TabIndex="4" OnKeyDown="return rtbRemarks_OnKeyDown(this,event);"
                                                        Style="text-transform: uppercase;">
                                                    </telerik:RadTextBox>
                                                </EditItemTemplate>
                                                <ClientItemTemplate>
                                                    #= Remarks #
                                                </ClientItemTemplate>
                                                <ItemStyle HorizontalAlign="Left" Width="120px" VerticalAlign="Top" />
                                                <HeaderStyle Width="120px" Font-Bold="True" Wrap="false" VerticalAlign="Top" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="CarrierName" FilterControlAltText="Filter CarrierName column"
                                                HeaderText="Carrier Name" SortExpression="CarrierName" UniqueName="CarrierName"
                                                AutoPostBackOnFilter="false" FilterControlWidth="100px" CurrentFilterFunction="StartsWith">
                                                <EditItemTemplate>
                                                    <asp:Label ID="lblEdCarrierName" runat="server" SkinID="NoBold">
                                                    </asp:Label>
                                                </EditItemTemplate>
                                                <ClientItemTemplate>
                                                    #= CarrierName #
                                                </ClientItemTemplate>
                                                <HeaderStyle Font-Bold="true" HorizontalAlign="Center" Width="150px" Wrap="false"
                                                    VerticalAlign="Top" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="150px" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="comm_rcv_id" FilterControlAltText="Filter comm_rcv_id column"
                                                HeaderText="" UniqueName="comm_rcv_id" Display="false">
                                                <EditItemTemplate>
                                                    <telerik:RadTextBox ID="rtbcommrcvid" runat="server" Width="0px">
                                                    </telerik:RadTextBox>
                                                </EditItemTemplate>
                                                <ClientItemTemplate>
                                                #= comm_rcv_id #
                                                </ClientItemTemplate>
                                                <HeaderStyle Font-Bold="true" HorizontalAlign="Center" Width="0px" Wrap="false" VerticalAlign="Top" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="0px" />
                                            </telerik:GridTemplateColumn>
                                        </Columns>
                                    </MasterTableView>
                                </telerik:RadGrid>
                                <telerik:RadListBox ID="rlbCommRecClient" runat="server" Style="display: none;">
                                </telerik:RadListBox>
                                <telerik:RadListBox ID="rlbCommRecDelete" runat="server" Style="display: none;">
                                </telerik:RadListBox>
                                <asp:HiddenField ID="hfCommGrpID" runat="server" />
                            </td>
                        </tr>
                        <tr>
                            <td>
                                <uc:ucSearchCommGroups ID="ucSearchCommGroups" runat="server" />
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
