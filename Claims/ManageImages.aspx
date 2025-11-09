<%@ Page Language="VB" AutoEventWireup="false" CodeFile="ManageImages.aspx.vb" Inherits="Claims_ManageImages" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmImages" runat="server">
    <telerik:RadScriptManager ID="rsmManageImages" runat="server" EnablePageMethods="true">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js" />
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js" />
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js" />
        </Scripts>
    </telerik:RadScriptManager>
    <telerik:RadAjaxLoadingPanel ID="ralpManageImages" runat="server">
    </telerik:RadAjaxLoadingPanel>
    <telerik:RadScriptBlock ID="rsbManageImages" runat="server">
        <script type="text/javascript">
            var alertflag = 'YES';
            var ManageImagesXML = "";

            function pageLoad() {
                if ($telerik.findElement($find("<%= rgManageImages.ClientID %>").get_element(), "lnkShowFilter").innerHTML == "Hide Filter") {
                    ($telerik.findElement($find("<%=rgManageImages.ClientID %>").get_element(), "lnkShowFilter").click());
                }
                $(document).ready(function () { $("input").attr("autocomplete", "off"); });
            }

            function RedirectToWelcomeScreen() {
                var url = location.href;
                var urlparts = url.split("/");
                var refloc = '';
                if (urlparts[2].substr(9, 1) == ":") {
                    refloc = "/" + urlparts[3];
                }
                window.top.location.href = urlparts[0] + refloc + "/WelcomeScreen.aspx";
            }

            function GetManageImagesSuccess(result) {
                var rgManageImages = $find("<%= rgManageImages.ClientID %>").get_masterTableView()
                if (result.length > 0) {
                    if (result[0].ErrMsg == "SUCCESS") {
                        rgManageImages.set_virtualItemCount(result[0].RowCount);
                        rgManageImages.set_dataSource(result);
                        rgManageImages.clearSelectedItems();
                        rgManageImages.dataBind();
                        rgManageImages_OnGridCreated($find("<%= rgManageImages.ClientID %>"), '');
                        rgManageImages.selectItem(rgManageImages.get_dataItems()[0].get_element());
                    }
                    else
                        alert(result[0].ErrMsg);
                }
                else {
                    BindEmptyManageImages();
                    $find("<%= ralpManageImages.ClientID %>").hide("<%= tblmanageimages.ClientID %>");
                    return false;
                }
                $find("<%= ralpManageImages.ClientID %>").hide("<%= tblmanageimages.ClientID %>");
            }

            function rgManageImages_OnCommand(sender, args) {
                args.set_cancel(true);
                if (args.get_commandName() == "Filter" || args.get_commandName() == "Sort" || args.get_commandName() == "Page" || args.get_commandName() == "PageSize") {
                    if ($find("<%= rgManageImages.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgManageImages.ClientID %>").get_masterTableView()) == true) {
                        alert("Please save or cancel changes.");
                        args.set_cancel(true);
                    }
                    else {
                        BindManageImages();
                    }
                }
            }

            function rgManageImages_OnGridCreated(sender, args) {
                var browserWinHeight;
                if (typeof (window.innerWidth) == 'number') {
                    browserWinHeight = window.innerHeight;
                }
                else if (document.documentElement && (document.documentElement.clientWidth || document.documentElement.clientHeight)) {

                    browserWinHeight = document.documentElement.clientHeight;
                } else if (document.body && (document.body.clientWidth || document.body.clientHeight)) {

                    browserWinHeight = document.body.clientHeight;
                }
                var otherCtrlHt = 200;
                var usableHt = browserWinHeight - otherCtrlHt;
                if ($find("<%= rgManageImages.ClientID %>") != null) {
                    var rgManageImages = $find("<%= rgManageImages.ClientID %>").GridDataDiv;
                    var dhImages = $find("<%= rgManageImages.ClientID %>").get_masterTableView().get_element().clientHeight;
                    var ImagesDecidedHt = usableHt * 0.75;

                    if (ImagesDecidedHt > dhImages) {
                        rgManageImages.style.height = dhImages + "px";
                    }
                    else {
                        rgManageImages.style.height = ImagesDecidedHt + "px";
                    }
                }
                if ($find("<%= rgHistory.ClientID %>") != null) {
                    var rgHistory = $find("<%= rgHistory.ClientID %>").GridDataDiv;
                    var dhHistory = $find("<%= rgHistory.ClientID %>").get_masterTableView().get_element().clientHeight;
                    var HistoryDecidedHt = usableHt * 0.50;

                    if (HistoryDecidedHt > dhHistory) {
                        rgHistory.style.height = dhHistory + "px";
                    }
                    else {
                        rgHistory.style.height = HistoryDecidedHt + "px";
                    }
                }
            }

            function BindManageImages() {
                var CancelFlag;
                var rgManageImages = $find("<%= rgManageImages.ClientID %>").get_masterTableView();
                var GridHasChanges = $find("<%=rgManageImages.ClientID %>").get_batchEditingManager().hasChanges($find("<%=rgManageImages.ClientID %>").get_masterTableView());
                if (GridHasChanges == true) {
                    ClearBatchEditingChanges($find("<%= rgManageImages.ClientID %>"));
                    DeleteNegativeIndexItem($find("<%= rgManageImages.ClientID %>"));
                }
                if (document.getElementById("<%= cbShowCancel.ClientID %>").checked)
                    CancelFlag = "Y"
                else
                    CancelFlag = "N"
                $find("<%= ralpManageImages.ClientID %>").show("<%= tblmanageimages.ClientID %>");
                PageMethods.GetManageImages(CancelFlag, rgManageImages.get_currentPageIndex(), rgManageImages.get_pageSize(), rgManageImages.get_sortExpressions().toString(), rgManageImages.get_filterExpressions().toList(), GetManageImagesSuccess, GetManageImagesFailure);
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

            function GetManageImagesFailure(result) {
                $find("<%= ralpManageImages.ClientID %>").hide("<%= tblmanageimages.ClientID %>");
                alert(result.get_message());
            }

            function BindEmptyManageImages() {
                var rgManageImages = $find("<%= rgManageImages.ClientID %>").get_masterTableView();
                rgManageImages.clearSelectedItems();
                rgManageImages.set_virtualItemCount(0);
                rgManageImages.set_dataSource(new Array());
                rgManageImages.dataBind();
                rgManageImages_OnGridCreated($find("<%= rgManageImages.ClientID %>"), '');
            }

            function ibSaveChanges_OnClientClick(sender, args) {
                var rgManageImages = $find("<%= rgManageImages.ClientID %>");
                if (!rgManageImages.get_batchEditingManager().hasChanges(rgManageImages.get_masterTableView())) {
                    alert("No changes to save");
                    return false;
                }
                var result;
                if (rgManageImages.get_batchEditingManager().hasChanges(rgManageImages.get_masterTableView()) == true) {
                    result = FormManageImagesXML();
                    if (result == false) {
                        return false;
                    }
                    $find("<%= ralpManageImages.ClientID %>").show("<%= tblmanageimages.ClientID %>");
                    PageMethods.UpdateImages("<man_recs>" + ManageImagesXML + "</man_recs>", ManageImagesSuccess, ManageImagesFailure);
                }
                return false;
            }

            function ManageImagesSuccess(result) {
                if (result == "SUCCESS") {
                    BindManageImages();
                }
                else {
                    alert(result);
                }
                $find("<%= ralpManageImages.ClientID %>").hide("<%= tblmanageimages.ClientID %>");
            }

            function ManageImagesFailure(result) {
                alert(result.get_message());
            }

            function FormManageImagesXML() {
                ManageImagesXML = "";
                var ReplaceSpecialChars = { "<": "~CHR(60)~", ">": "~CHR(62)~", "&": "~CHR(38)~", '"': "~CHR(34)~", "'": "~CHR(39)~" };
                //update
                var rlbManageImages = $find("<%= rlbManageImages.ClientID %>");
                var listBoxItemCount = rlbManageImages.get_items().get_count();
                for (var listItemIndex = 0; listItemIndex < listBoxItemCount; listItemIndex++) {
                    var item = rlbManageImages.getItem(listItemIndex);
                    if (item.get_text().split("|")[0] == "") {
                        return false;
                    }
                    var FormatAttComment = item.get_text().split("|")[3].replace(/<|>|&|"|'/g, function (match) { return ReplaceSpecialChars[match] });
                    AppendManageImages(item.get_value(), item.get_text().split("|")[0], item.get_text().split("|")[1], item.get_text().split("|")[2], FormatAttComment, 'UPDATE');
                }
            }

            function AppendManageImages(att_id, stage_status, att_rej_id, rejected_grp_id, att_comment, mode) {
                ManageImagesXML = ManageImagesXML + "<man_rec><mode>" + mode + "</mode>";
                ManageImagesXML = ManageImagesXML + "<att_id>" + att_id + "</att_id>";
                ManageImagesXML = ManageImagesXML + "<stage_status>" + stage_status + "</stage_status>";
                ManageImagesXML = ManageImagesXML + "<att_rej_id>" + att_rej_id + "</att_rej_id>";
                ManageImagesXML = ManageImagesXML + "<rejected_grp_id>" + rejected_grp_id + "</rejected_grp_id>";
                ManageImagesXML = ManageImagesXML + "<att_comment>" + att_comment + "</att_comment></man_rec>";
            }

            function ibCancelChanges_OnClientClick() {
                var rgManageImages = $find("<%= rgManageImages.ClientID %>");
                if (rgManageImages.get_batchEditingManager().hasChanges(rgManageImages.get_masterTableView()) == true) {
                    if (!confirm("There are unsaved changes. Are you sure you want to continue?")) {
                        return false;
                    }
                }

                BindManageImages();
                return false;
            }

            function ClearBatchEditingChanges(sender) {
                $find("<%= rlbManageImages.ClientID %>").get_items().clear();
                ManageImagesXML = "";
                sender.get_batchEditingManager()._changes = {};
                $('#' + sender.get_id() + ' td.rgBatchChanged').removeClass('rgBatchChanged')
                sender.repaint();
                return false;
            }

            function ShowCancelled_OnClick() {
                BindManageImages();
            }

            function lnkClearFilter_OnClientClick(sender, args) {
                if ($find("<%= rgManageImages.ClientID %>").get_masterTableView().get_dataItems().length != 0) {
                    if ($find("<%= rgManageImages.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgManageImages.ClientID %>").get_masterTableView()) == true)
                        alert("Please save or cancel changes.");
                    else
                        ClearFilterManageImages();
                }
                else
                    ClearFilterManageImages();
                return false;
            }

            function ClearFilterManageImages() {
                var rgManageImages = $find("<%= rgManageImages.ClientID %>");
                var filterRow = $telerik.$(rgManageImages.get_element()).find(".rgFilterRow");
                $telerik.findElement(filterRow[0], "doc_type").value = "";
                $telerik.findElement(filterRow[0], "stage_status").value = "";
                $telerik.findElement(filterRow[0], "received_date").value = "";
                $telerik.findElement(filterRow[0], "att_rej_code").value = "";
                $telerik.findElement(filterRow[0], "grp_num").value = "";
                $telerik.findElement(filterRow[0], "att_comment").value = "";
                $telerik.findElement(filterRow[0], "description").value = "";
                $telerik.findElement(filterRow[0], "stage_bat_id").value = "";
                $telerik.findElement(filterRow[0], "stage_type").value = "";
                $telerik.findElement(filterRow[0], "creation_date").value = "";
                $telerik.findElement(filterRow[0], "created_by").value = "";
                $telerik.findElement(filterRow[0], "att_id").value = "";
                rgManageImages.get_masterTableView().get_filterExpressions().clear();
                BindManageImages();
            }

            function lnkShowFilter_OnClientClick(sender, args) {
                if ($find("<%= rgManageImages.ClientID %>").get_masterTableView().get_dataItems().length != 0) {
                    if ($find("<%= rgManageImages.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgManageImages.ClientID %>").get_masterTableView()) == true) {
                        alert("Please save or cancel changes.");
                        return false;
                    }
                }
                if (sender.innerHTML == "Show Filter") {
                    $find("<%= rgManageImages.ClientID %>").get_masterTableView().showFilterItem();
                    sender.innerHTML = "Hide Filter";
                    $telerik.findElement($find("<%= rgManageImages.ClientID %>").get_element(), "lnkClearFilter").style.display = "";
                    rgManageImages_OnGridCreated($find("<%= rgManageImages.ClientID %>"), '');
                }
                else {
                    $find("<%= rgManageImages.ClientID %>").get_masterTableView().hideFilterItem();
                    sender.innerHTML = "Show Filter";
                    $telerik.findElement($find("<%= rgManageImages.ClientID %>").get_element(), "lnkClearFilter").style.display = "none";
                    ClearFilterManageImages();
                }
                return false;
            }

            function imgRefresh_OnClientClick(sender, args) {
                if ($find("<%= rgManageImages.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgManageImages.ClientID %>").get_masterTableView()) == true)
                    alert("Please save or cancel changes.");
                else
                    BindManageImages();
                return false;
            }

            function rcbAttRejCode_OnClientDropDownClosed(sender, args) {
                if (sender.get_value() == "" || sender.get_highlightedItem().get_value() == "") {
                    document.getElementById(sender.get_id().replace("att_rej_code_rcbAttRejCode", "description_lblEReason")).innerHTML = "";
                }
                else {
                    document.getElementById(sender.get_id().replace("att_rej_code_rcbAttRejCode", "description_lblEReason")).innerHTML = sender.get_highlightedItem().get_attributes().getAttribute("description");
                }
                document.getElementById(sender.get_id().replace("att_rej_code_rcbAttRejCode", "att_rej_id_hfatt_id")).value = sender.get_value();
            }

            function rgManageImages_OnClientKeyPressing(sender, args) {
                if (sender.get_highlightedItem() != null) {
                    if ((args.get_domEvent().keyCode == "9") || (args.get_domEvent().keyCode == "13")) {
                        sender.set_value(sender.get_highlightedItem().get_value());
                    }
                }
            }

            function rcbAttRejCode_OnClientItemsRequesting(sender, args) {
                args.get_context()["matchStr"] = sender.get_text();
            }

            function rgManageImages_OnClientItemsRequested(sender, args) {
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

            function rcbGrpNum_OnClientDropDownClosed(sender, args) {
                var rtbRejectedGrpId = $find(sender.get_id().replace("grp_num_rcbGrpNum", "rejected_grp_id_rtbRejectedGrpId"));
                if (sender.get_highlightedItem() != null) {
                    rtbRejectedGrpId.set_value(sender.get_highlightedItem().get_value());
                }
                else {
                    rtbRejectedGrpId.set_value("");
                }
            }

            function rcbGrpNum_OnClientItemsRequesting(sender, args) {
                args.get_context()["matchStr"] = sender.get_text();
            }

            function imgAttachment_OnClientClick(sender) {
                $find("<%= ralpManageImages.ClientID %>").show("<%= tblmanageimages.ClientID %>");
                var rgManageImages = $find("<%= rgManageImages.ClientID %>");
                rgManageImages.clearSelectedItems();
                rgManageImages.get_masterTableView().selectItem(sender.parentNode.parentNode.rowIndex - 1);
                wsClaims.GetAttachmentImage($find("<%= rgManageImages.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("att_id"), RunAttachmentSuccess, RunAttachmentFailure);
                function RunAttachmentSuccess(retval) {
                    if (retval.split("|")[0] == "SUCCESS") {
                        document.getElementById("<%= hfReportName.ClientID %>").value = retval.split("|")[1];
                        $find("<%= rbFile.ClientID %>").click();
                    }
                    else {
                        alert(retval.split("|")[0]);
                    }
                    $find("<%= ralpManageImages.ClientID %>").hide("<%= tblmanageimages.ClientID %>");
                    return false;
                }
                function RunAttachmentFailure(retval) {
                    $find("<%= ralpManageImages.ClientID %>").hide("<%= tblmanageimages.ClientID %>");
                    alert(retval.get_message());
                }
                return false;
            }

            function rgManageImages_OnBatchEditOpened(sender, args) {
                if (args.get_columnUniqueName() == "doc_type") {
                    rgManageImages_OnGridCreated($find("<%= rgManageImages.ClientID %>"), '');
                }
            }

            function rgManageImages_OnBatchEditClosed(sender, args) {
                if (args.get_columnUniqueName() == "doc_type") {
                    rgManageImages_OnGridCreated($find("<%= rgManageImages.ClientID %>"), '');
                }
            }

            function rwImageHistory_OnClientShow(sender, args) {
                rgManageImages_OnGridCreated($find("<%= rgHistory.ClientID %>"), '');
                $find("<%= rwImageHistory.ClientID %>").set_height(document.getElementById("<%= tblHistory.ClientID %>").clientHeight + 65 + "px");
            }

            function rgHistory_OnCommand(sender, args) {
                args.set_cancel(true);
                if (args.get_commandName() == "Sort") {
                    BindHistory();
                }
            }

            function GetHistorySuccess(ImageHistoryList) {
                var rgHistory = $find("<%= rgHistory.ClientID %>").get_masterTableView();
                if (ImageHistoryList.length > 0) {
                    if (ImageHistoryList[0].ErrMsg == "SUCCESS") {
                        rgHistory.set_dataSource(ImageHistoryList);
                        rgHistory.dataBind();
                        rgHistory.selectItem(rgHistory.get_dataItems()[0].get_element());
                    }
                    else {
                        alert(ImageHistoryList[0].ErrMsg);
                    }
                }
                else {
                    rgHistory.set_dataSource(new Array());
                    rgHistory.dataBind();
                }
                $find("<%= ralpManageImages.ClientID %>").hide("<%= tblHistory.ClientID %>");
                $find("<%= rwImageHistory.ClientID %>").show();
            }

            function GetHistoryFailure(ImageHistoryList) {
                alert(ImageHistoryList.get_message());
                $find("<%= ralpManageImages.ClientID %>").hide("<%= tblHistory.ClientID %>");
            }

            function imgbtnHistory_OnClientClick(sender) {
                var rgManageImages = $find("<%= rgManageImages.ClientID %>");
                rgManageImages.clearSelectedItems();
                rgManageImages.get_masterTableView().selectItem(sender.parentNode.parentNode.rowIndex - 1);
                BindHistory();
                return false;
            }

            function BindHistory() {
                $find("<%= ralpManageImages.ClientID %>").show("<%= tblHistory.ClientID %>");
                PageMethods.GetHistory($find("<%= rgManageImages.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("att_id"), $find("rwImageHistory_C_rgHistory").get_masterTableView().get_sortExpressions().toString(), GetHistorySuccess, GetHistoryFailure);
            }

            function rgManageImages_OnBatchEditCellValueChanged(sender, args) {
                if (args.get_row().id.toString().indexOf('-') == -1) {
                    if (args.get_columnUniqueName() == "stage_status" || args.get_columnUniqueName() == "att_rej_id" || args.get_columnUniqueName() == "rejected_grp_id" || args.get_columnUniqueName() == "att_comment") {
                        var dataItem = args.get_row().control;
                        var oldatt_id = dataItem.getDataKeyValue("att_id");
                        var oldstage_status = dataItem.getDataKeyValue("stage_status");
                        var oldatt_rej_id = dataItem.getDataKeyValue("att_rej_id");
                        var oldrejected_grp_id = dataItem.getDataKeyValue("rejected_grp_id");
                        var oldatt_comment = dataItem.getDataKeyValue("att_comment");
                        if (args.get_columnUniqueName() == "stage_status") {
                            var Newstage_status = args.get_editorValue();
                            var Newatt_rej_id = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "att_rej_id"));
                            var Newrejected_grp_id = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "rejected_grp_id"));
                            var Newatt_comment = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "att_comment"));
                        }
                        if (args.get_columnUniqueName() == "att_rej_id") {
                            var Newatt_rej_id = args.get_editorValue();
                            var Newstage_status = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "stage_status"));
                            var Newrejected_grp_id = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "rejected_grp_id"));
                            var Newatt_comment = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "att_comment"));
                        }
                        if (args.get_columnUniqueName() == "rejected_grp_id") {
                            var Newrejected_grp_id = args.get_editorValue();
                            var Newstage_status = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "stage_status"));
                            var Newatt_rej_id = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "att_rej_id"));
                            var Newatt_comment = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "att_comment"));
                        }
                        if (args.get_columnUniqueName() == "att_comment") {
                            var Newatt_comment = args.get_editorValue();
                            var Newstage_status = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "stage_status"));
                            var Newatt_rej_id = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "att_rej_id"));
                            var Newrejected_grp_id = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "rejected_grp_id"));
                        }
                        var rlbManageImages = $find("<%= rlbManageImages.ClientID %>");
                        var matchItem = rlbManageImages.findItemByValue(oldatt_id);
                        if (matchItem == null) {
                            var item = new Telerik.Web.UI.RadListBoxItem();
                            item.set_text(Newstage_status + "|" + Newatt_rej_id + "|" + Newrejected_grp_id + "|" + Newatt_comment);
                            item.set_value(oldatt_id);
                            rlbManageImages.trackChanges();
                            rlbManageImages.get_items().add(item);
                            rlbManageImages.commitChanges();
                        }
                        else {
                            if (Newstage_status != oldstage_status || Newatt_rej_id != oldatt_rej_id || Newrejected_grp_id != oldrejected_grp_id || Newatt_comment != oldatt_comment) {
                                matchItem.set_text(Newstage_status + "|" + Newatt_rej_id + "|" + Newrejected_grp_id + "|" + Newatt_comment);
                            }
                            else {
                                rlbManageImages.trackchanges();
                                rlbManageImages.get_items().remove(matchItem);
                                rlbManageImages.commitchanges();
                            }
                        }
                    }
                }
            }

        </script>
    </telerik:RadScriptBlock>
    <table id="tblmanageimages" runat="server" width="100%" cellpadding="0" cellspacing="0"
        style="table-layout: fixed;">
        <tr>
            <td>
                <asp:CheckBox ID="cbShowCancel" runat="server" AutoPostBack="false" Text="Show Cancelled?"
                    Onclick="return ShowCancelled_OnClick(this);" />
            </td>
        </tr>
        <tr>
            <td>
                <asp:Label ID="lblImages" runat="server" Text="Images"></asp:Label>
            </td>
        </tr>
        <tr>
            <td>
                <telerik:RadGrid ID="rgManageImages" runat="server" TableLayout="Fixed" AllowPaging="True"
                    PagerStyle-AlwaysVisible="True" AutoGenerateColumns="false" AllowCustomPaging="True"
                    AllowSorting="True" AllowFilteringByColumn="true" PageSize="50" GroupPanelPosition="Top">
                    <ClientSettings>
                        <ClientEvents OnCommand="rgManageImages_OnCommand" OnGridCreated="rgManageImages_OnGridCreated"
                            OnBatchEditOpened="rgManageImages_OnBatchEditOpened" OnBatchEditClosed="rgManageImages_OnBatchEditClosed"
                            OnBatchEditCellValueChanged="rgManageImages_OnBatchEditCellValueChanged" />
                        <Selecting AllowRowSelect="true" />
                        <Scrolling AllowScroll="true" UseStaticHeaders="True" ScrollHeight="160px" FrozenColumnsCount="5"
                            SaveScrollPosition="true" />
                    </ClientSettings>
                    <MasterTableView AutoGenerateColumns="false" ClientDataKeyNames="att_id,stage_status,att_rej_id,rejected_grp_id,att_comment"
                        EditMode="Batch" CommandItemDisplay="Top" AllowMultiColumnSorting="true" HeaderStyle-Wrap="false">
                        <BatchEditingSettings EditType="Row" OpenEditingEvent="Click"></BatchEditingSettings>
                        <CommandItemSettings AddNewRecordText="Add Manage Images" />
                        <CommandItemTemplate>
                            <table id="tblCommandReceipts" runat="server" width="100%">
                                <tr>
                                    <td style="white-space: nowrap; width: 20px; display: none">
                                        <asp:ImageButton ID="AddNewRecordButton" runat="server" />
                                    </td>
                                    <td style="white-space: nowrap; width: 0px;">
                                        <asp:LinkButton ID="lnkAddBtn" runat="server"></asp:LinkButton>
                                    </td>
                                    <td style="white-space: nowrap; width: 20px;">
                                        <asp:ImageButton ID="ibSaveChanges" runat="server" ImageUrl="~/Picture/Save.gif"
                                            ToolTip="Save Changes" OnClientClick="return ibSaveChanges_OnClientClick(this);" />
                                    </td>
                                    <td style="white-space: nowrap; width: 75px">
                                        <asp:LinkButton ID="lbSaveChanges" runat="server" Text="Save Changes" OnClientClick="return ibSaveChanges_OnClientClick(this);"></asp:LinkButton>
                                    </td>
                                    <td style="white-space: nowrap; width: 20px">
                                        <asp:ImageButton ID="ibCancelCahnges" runat="server" ImageUrl="~/Picture/Cancel.gif"
                                            ToolTip="Cancel Changes" OnClientClick="return ibCancelChanges_OnClientClick(this);" />
                                    </td>
                                    <td style="white-space: nowrap; width: 5000px;" align="left">
                                        <asp:LinkButton ID="lbCancelChanges" runat="server" Text="Cancel Changes" OnClientClick="return ibCancelChanges_OnClientClick(this);"></asp:LinkButton>
                                    </td>
                                    <td align="right" style="white-space: nowrap; width: 70px">
                                        <asp:LinkButton ID="lnkClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                            OnClientClick="return lnkClearFilter_OnClientClick(this);">
                                        </asp:LinkButton>
                                    </td>
                                    <td align="right" style="white-space: nowrap; width: 63px">
                                        <asp:LinkButton ID="lnkShowFilter" runat="server" Text="Hide Filter" CommandName="ShowFilter"
                                            OnClientClick="return lnkShowFilter_OnClientClick(this);">
                                        </asp:LinkButton>
                                    </td>
                                    <td align="right" width="20px" style="white-space: nowrap;">
                                        <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                            Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" OnClientClick="return imgRefresh_OnClientClick(this);" />
                                    </td>
                                </tr>
                            </table>
                        </CommandItemTemplate>
                        <Columns>
                            <telerik:GridTemplateColumn HeaderText="" ItemStyle-VerticalAlign="Top" UniqueName="Attachment"
                                AllowFiltering="false">
                                <ItemTemplate>
                                    <asp:ImageButton ID="imgAttachment" runat="server" ToolTip="View the Image" ImageUrl="~/Picture/ViewIcon.png"
                                        CommandName="Attachment" Width="18px" Height="18px" OnClientClick="return imgAttachment_OnClientClick(this);" />
                                </ItemTemplate>
                                <HeaderStyle VerticalAlign="Top" Wrap="false" Width="50px"></HeaderStyle>
                                <ItemStyle HorizontalAlign="Center" Wrap="false" Width="50px" />
                            </telerik:GridTemplateColumn>
                            <telerik:GridTemplateColumn DataField="doc_type" FilterControlAltText="Filter doc_type column"
                                FilterControlWidth="80%" AutoPostBackOnFilter="true" DataType="System.String"
                                HeaderText="Doc Type" SortExpression="doc_type" UniqueName="doc_type" HeaderStyle-Width="120px"
                                CurrentFilterFunction="StartsWith">
                                <ClientItemTemplate>
                                            #=doc_type#
                                </ClientItemTemplate>
                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" />
                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" />
                            </telerik:GridTemplateColumn>
                            <telerik:GridTemplateColumn DataField="stage_status" FilterControlAltText="Filter stage_status Column"
                                FilterControlWidth="80%" AutoPostBackOnFilter="true" DataType="System.String"
                                HeaderText="Stage Status" SortExpression="stage_status" UniqueName="stage_status"
                                HeaderStyle-Width="120px" CurrentFilterFunction="StartsWith">
                                <EditItemTemplate>
                                    <telerik:RadComboBox ID="rcbStageStatus" Filter="StartsWith" runat="server" DataTextField="stage_status"
                                        Width="95px" DropDownWidth="100px" AutoPostBack="false" TabIndex="1">
                                        <Items>
                                            <telerik:RadComboBoxItem runat="server" Value="QUEUE" Text="QUEUE" />
                                            <telerik:RadComboBoxItem runat="server" Value="PRIORITY" Text="PRIORITY" />
                                            <telerik:RadComboBoxItem runat="server" Value="REJECT" Text="REJECT" />
                                            <telerik:RadComboBoxItem runat="server" Value="CANCEL" Text="CANCEL" />
                                        </Items>
                                    </telerik:RadComboBox>
                                </EditItemTemplate>
                                <ClientItemTemplate>
                                            #= stage_status#
                                </ClientItemTemplate>
                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" />
                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" />
                            </telerik:GridTemplateColumn>
                            <telerik:GridDateTimeColumn DataField="received_date" DataFormatString="{0:MM-dd-yyyy}"
                                PickerType="None" FilterDateFormat="MM-dd-yyyy" FilterControlWidth="75%" AutoPostBackOnFilter="true"
                                DataType="System.DateTime" HeaderText="Recv Date" SortExpression="received_date"
                                FilterControlAltText="Filter received_date Column" UniqueName="received_date"
                                HeaderStyle-Width="120px" CurrentFilterFunction="EqualTo" ReadOnly="true">
                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" />
                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" />
                            </telerik:GridDateTimeColumn>
                            <telerik:GridTemplateColumn DataField="att_rej_code" UniqueName="att_rej_code" HeaderText="Reason Code"
                                FilterControlWidth="80%" AutoPostBackOnFilter="true" SortExpression="att_rej_code"
                                HeaderStyle-Width="150px" CurrentFilterFunction="StartsWith">
                                <EditItemTemplate>
                                    <telerik:RadComboBox ID="rcbAttRejCode" Filter="StartsWith" runat="server" DataTextField="att_rej_code"
                                        Width="130px" DropDownWidth="300px" AutoPostBack="false" OnClientDropDownClosed="rcbAttRejCode_OnClientDropDownClosed"
                                        OnClientKeyPressing="rgManageImages_OnClientKeyPressing" OnClientItemsRequested="rgManageImages_OnClientItemsRequested"
                                        OnClientItemsRequesting="rcbAttRejCode_OnClientItemsRequesting" MarkFirstMatch="true"
                                        ChangeTextOnKeyBoardNavigation="true" AppendDataBoundItems="true" TabIndex="2"
                                        EnableLoadOnDemand="true">
                                        <HeaderTemplate>
                                            <table>
                                                <tr>
                                                    <td style="width: 120px;" align="left">
                                                        <asp:Label ID="lblHeaderCode" runat="server" Text="Code"></asp:Label>
                                                    </td>
                                                    <td style="width: 180px;" align="left">
                                                        <asp:Label ID="lblHeaderDescription" runat="server" Text="Description"></asp:Label>
                                                    </td>
                                                </tr>
                                            </table>
                                        </HeaderTemplate>
                                        <ClientItemTemplate>
                                                 <table>
                                                    <tr>
                                                        <td align="left" style="width: 120px;vertical-align:top">
                                                                #= Text #
                                                        </td>
                                                            <td align="left" style="width: 180px;vertical-align:top">
                                                                #= Attributes.description #
                                                        </td>
                                                    </tr>
                                               </table>
                                        </ClientItemTemplate>
                                        <WebServiceSettings Path="../wsClaims.asmx" Method="GetRejectionCodes">
                                        </WebServiceSettings>
                                    </telerik:RadComboBox>
                                </EditItemTemplate>
                                <ClientItemTemplate>
                                            #= att_rej_code #
                                </ClientItemTemplate>
                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" />
                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" />
                            </telerik:GridTemplateColumn>
                            <telerik:GridTemplateColumn DataField="grp_num" UniqueName="grp_num" HeaderText="Group Num"
                                FilterControlWidth="80%" AutoPostBackOnFilter="true" HeaderStyle-Width="120px"
                                SortExpression="grp_num" CurrentFilterFunction="StartsWith">
                                <EditItemTemplate>
                                    <telerik:RadComboBox ID="rcbGrpNum" Filter="StartsWith" runat="server" DataTextField="grp_num"
                                        Width="95px" DropDownWidth="520px" OnClientItemsRequested="rgManageImages_OnClientItemsRequested"
                                        OnClientDropDownClosed="rcbGrpNum_OnClientDropDownClosed" OnClientKeyPressing="rgManageImages_OnClientKeyPressing"
                                        OnClientItemsRequesting="rcbGrpNum_OnClientItemsRequesting" MarkFirstMatch="true"
                                        ChangeTextOnKeyBoardNavigation="true" AppendDataBoundItems="true" TabIndex="3"
                                        EnableLoadOnDemand="true">
                                        <HeaderTemplate>
                                            <table>
                                                <tr>
                                                    <td style="width: 150px;" align="left">
                                                        <asp:Label ID="lblHeaderGroupNum" runat="server" Width="100px" Text="Group Num"></asp:Label>
                                                    </td>
                                                    <td style="width: 350px;" align="left">
                                                        <asp:Label ID="lblHeaderName" runat="server" Width="100px" Text="Name"></asp:Label>
                                                    </td>
                                                </tr>
                                            </table>
                                        </HeaderTemplate>
                                        <ClientItemTemplate>
                                                <table style="width: 505px">
                                                    <tr>
                                                        <td style="width: 150px;">
                                                            #= Text #
                                                        </td>
                                                        <td style="width: 350px;">
                                                             #= Attributes.name # 
                                                        </td>
                                                    </tr>
                                                </table>
                                        </ClientItemTemplate>
                                        <WebServiceSettings Path="../wsClaims.asmx" Method="GetrcbGetGrp">
                                        </WebServiceSettings>
                                    </telerik:RadComboBox>
                                </EditItemTemplate>
                                <ClientItemTemplate>
                                            #= grp_num #
                                </ClientItemTemplate>
                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" />
                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" />
                            </telerik:GridTemplateColumn>
                            <telerik:GridTemplateColumn DataField="att_comment" FilterControlAltText="Filter att_comment column"
                                HeaderText="Att Comment" SortExpression="att_comment" UniqueName="att_comment"
                                FilterControlWidth="80%" AutoPostBackOnFilter="true" HeaderStyle-Width="200px"
                                CurrentFilterFunction="StartsWith">
                                <EditItemTemplate>
                                    <telerik:RadTextBox ID="rtbComment" runat="server" MaxLength="80" SkinID="NoBold"
                                        TabIndex="4" Style="text-transform: uppercase">
                                    </telerik:RadTextBox>
                                </EditItemTemplate>
                                <ClientItemTemplate>
                                            #=att_comment#
                                </ClientItemTemplate>
                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" />
                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" />
                            </telerik:GridTemplateColumn>
                            <telerik:GridTemplateColumn DataField="description" UniqueName="description" HeaderText="Reason"
                                FilterControlWidth="80%" AutoPostBackOnFilter="true" HeaderStyle-Width="200px"
                                SortExpression="description" CurrentFilterFunction="StartsWith">
                                <EditItemTemplate>
                                    <asp:Label ID="lblEReason" runat="server" SkinID="NoBold"></asp:Label>
                                </EditItemTemplate>
                                <ClientItemTemplate>
                                            #=description#
                                </ClientItemTemplate>
                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" />
                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" />
                            </telerik:GridTemplateColumn>
                            <telerik:GridTemplateColumn DataField="stage_bat_id" DataType="System.Int32" FilterControlAltText="Filter stage_bat_id column"
                                HeaderText="Batch" SortExpression="stage_bat_id" UniqueName="stage_bat_id" HeaderStyle-Width="100px"
                                AutoPostBackOnFilter="true" FilterControlWidth="75%" CurrentFilterFunction="EqualTo">
                                <ClientItemTemplate>
                                            #=stage_bat_id#
                                </ClientItemTemplate>
                                <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" />
                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" />
                            </telerik:GridTemplateColumn>
                            <telerik:GridTemplateColumn DataField="stage_type" FilterControlAltText="Filter stage_type column"
                                HeaderText="Stage Type" SortExpression="stage_type" UniqueName="stage_type" FilterControlWidth="75%"
                                AutoPostBackOnFilter="true" HeaderStyle-Width="100px" CurrentFilterFunction="StartsWith">
                                <ClientItemTemplate>
                                            #=stage_type#
                                </ClientItemTemplate>
                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" />
                                <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" />
                            </telerik:GridTemplateColumn>
                            <telerik:GridDateTimeColumn DataField="creation_date" DataType="System.DateTime"
                                DataFormatString="{0:MM-dd-yyyy}" PickerType="None" FilterControlAltText="Filter creation_date Column"
                                HeaderText="Scan Date" SortExpression="creation_date" UniqueName="creation_date"
                                FilterDateFormat="MM-dd-yyyy" FilterControlWidth="75%" HeaderStyle-Width="120px"
                                AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo" ReadOnly="true">
                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" />
                                <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" />
                            </telerik:GridDateTimeColumn>
                            <telerik:GridTemplateColumn DataField="created_by" FilterControlAltText="Filter created_by column"
                                HeaderText="Created By" SortExpression="created_by" UniqueName="created_by" FilterControlWidth="75%"
                                AutoPostBackOnFilter="true" HeaderStyle-Width="100px" CurrentFilterFunction="StartsWith">
                                <ClientItemTemplate>
                                            #=created_by#
                                </ClientItemTemplate>
                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" />
                                <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" />
                            </telerik:GridTemplateColumn>
                            <telerik:GridTemplateColumn DataField="att_id" DataType="System.Int32" FilterControlAltText="Filter att_id Column"
                                HeaderText="Image ID" SortExpression="att_id" UniqueName="att_id" FilterControlWidth="70%"
                                AutoPostBackOnFilter="true" HeaderStyle-Width="90px" CurrentFilterFunction="EqualTo">
                                <ClientItemTemplate>
                                            #=att_id#
                                </ClientItemTemplate>
                                <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" />
                                <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" />
                            </telerik:GridTemplateColumn>
                            <telerik:GridTemplateColumn HeaderText="" ItemStyle-VerticalAlign="Top" Display="true"
                                AllowFiltering="false" AllowSorting="false">
                                <ItemTemplate>
                                    <asp:ImageButton ID="imgbtnHistory" runat="server" ToolTip="History" ImageUrl="~/Picture/History.jpg"
                                        Width="20px" Height="20px" OnClientClick="return imgbtnHistory_OnClientClick(this);" />
                                </ItemTemplate>
                                <HeaderStyle Width="50px" />
                                <ItemStyle HorizontalAlign="Center" Width="50px" VerticalAlign="Top" />
                            </telerik:GridTemplateColumn>
                            <telerik:GridTemplateColumn DataField="rejected_grp_id" AllowFiltering="false" UniqueName="rejected_grp_id">
                                <EditItemTemplate>
                                    <telerik:RadTextBox ID="rtbRejectedGrpId" runat="server" Width="50px">
                                    </telerik:RadTextBox>
                                </EditItemTemplate>
                                <ClientItemTemplate>
                                 #= rejected_grp_id #
                                </ClientItemTemplate>
                                <HeaderStyle Width="0px" VerticalAlign="Top" HorizontalAlign="Center" />
                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" />
                            </telerik:GridTemplateColumn>
                            <telerik:GridTemplateColumn DataField="att_rej_id" AllowFiltering="false" UniqueName="att_rej_id">
                                <EditItemTemplate>
                                    <asp:HiddenField ID="hfatt_id" runat="server" />
                                </EditItemTemplate>
                                <ClientItemTemplate>
                                  #= att_rej_id #
                                </ClientItemTemplate>
                                <HeaderStyle Width="0px" VerticalAlign="Top" HorizontalAlign="Center" />
                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" />
                            </telerik:GridTemplateColumn>
                        </Columns>
                    </MasterTableView>
                </telerik:RadGrid>
            </td>
        </tr>
        <tr>
            <td>
                <asp:HiddenField ID="hfReportName" runat="server" />
                <telerik:RadButton ID="rbFile" runat="server" Style="display: none;">
                </telerik:RadButton>
            </td>
        </tr>
    </table>
    <telerik:RadWindow ID="rwImageHistory" runat="server" Behaviors="Close, Move, Resize"
        DestroyOnClose="true" VisibleStatusbar="false" Title="History" Modal="true" Width="1050px"
        OnClientShow="rwImageHistory_OnClientShow">
        <ContentTemplate>
            <table id="tblHistory" runat="server" width="100%">
                <tr>
                    <td>
                        <telerik:RadGrid ID="rgHistory" runat="server" GroupPanelPosition="Top" Width="1020px"
                            AllowSorting="true">
                            <ClientSettings Selecting-AllowRowSelect="true">
                                <Scrolling AllowScroll="True" FrozenColumnsCount="3" UseStaticHeaders="true" SaveScrollPosition="true" />
                                <ClientEvents OnGridCreated="rgManageImages_OnGridCreated" OnCommand="rgHistory_OnCommand" />
                            </ClientSettings>
                            <MasterTableView AutoGenerateColumns="False" AllowMultiColumnSorting="true">
                                <Columns>
                                    <telerik:GridBoundColumn DataField="action" HeaderText="Action" SortExpression="action"
                                        UniqueName="action" HeaderStyle-Width="50px">
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" />
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn DataField="stage_status" HeaderText="Status" SortExpression="stage_status"
                                        UniqueName="stage_status" HeaderStyle-Width="70px">
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" />
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn DataField="created_by" HeaderText="User" SortExpression="created_by"
                                        UniqueName="created_by" HeaderStyle-Width="60px">
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn DataField="timestamp" HeaderText="User" SortExpression="timestamp"
                                        UniqueName="timestamp" HeaderStyle-Width="120px">
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn DataField="att_rej_code" UniqueName="att_rej_code" HeaderText="Reason Code"
                                        HeaderStyle-Width="80px">
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" />
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn DataField="grp_num" UniqueName="grp_num" HeaderText="Group"
                                        HeaderStyle-Width="70px">
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" />
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn DataField="att_comment" HeaderText="Comment" SortExpression="att_comment"
                                        UniqueName="att_comment" HeaderStyle-Width="150px">
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" />
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn DataField="claim_ref" UniqueName="claim_ref" HeaderText="Claim Ref"
                                        HeaderStyle-Width="60px">
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" />
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" />
                                    </telerik:GridBoundColumn>
                                </Columns>
                            </MasterTableView>
                        </telerik:RadGrid>
                    </td>
                </tr>
            </table>
        </ContentTemplate>
    </telerik:RadWindow>
    <telerik:RadListBox ID="rlbManageImages" runat="server" Style="display: none">
    </telerik:RadListBox>
    </form>
</body>
</html>
