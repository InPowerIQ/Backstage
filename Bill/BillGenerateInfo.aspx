<%@ Page Language="VB" AutoEventWireup="false" CodeFile="BillGenerateInfo.aspx.vb"
    Inherits="Bill_BillGenerateInfo" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head id="Head1" runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
    <style type="text/css">
        .SmallCheckbox input
        {
            width: 18px;
            height: 10px;
        }
    </style>
</head>
<body>
    <form id="form1" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmGenerateBill" runat="server" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
                </asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpGenerateBill" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="ramGenerateBill" runat="server">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblGenerateBill">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblGenerateBill" LoadingPanelID="ralpGenerateBill" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsBillGenerate" runat="server">
            <script type="text/javascript">
                var gridCmdName = "";
                var alertFlag = "YES";

                function pageLoad() {
                    $(document).ready(function () { $("input").attr("autocomplete", "off"); });
                    if ($telerik.findElement($find("<%= rgGenerateBill.ClientID %>").get_element(), "lnkShowHideFilter").innerHTML == "Hide Filter")
                        $telerik.findElement($find("<%= rgGenerateBill.ClientID %>").get_element(), "lnkShowHideFilter").click();
                    BindrgGenerateBill();
                }

                //Welcome Screen
                function RedirectToWelcomeScreen() {
                    var url = location.href;
                    var urlparts = url.split("/");
                    var refloc = '';
                    if (urlparts[2].substr(9, 1) == ":") {
                        refloc = "/" + urlparts[3];
                    }
                    window.top.location.href = urlparts[0] + "//" + urlparts[2] + refloc + "/WelcomeScreen.aspx";
                }

                // To assign empty Grid
                function BindrgGenerateBillEmpGrid() {
                    var rgGenerateBill = $find("<%= rgGenerateBill.ClientID %>").get_masterTableView();
                    rgGenerateBill.clearSelectedItems();
                    rgGenerateBill.set_virtualItemCount(0);
                    rgGenerateBill.set_dataSource(new Array());
                    rgGenerateBill.dataBind();
                    rgGenerateBill_OnGridCreated($find("<%= rgGenerateBill.ClientID %>"), '');
                    return false;
                }
                //RestrictEnterKey
                function RestrictEnterKey(sender, args) {
                    if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13) || (args.get_keyCode == 8) || (args.get_keyCode == 46)) {
                        args.set_cancel(true);
                    }
                }
                //KeyPressing
                function rcbDescription_OnClientKeyPressing(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        if ((args.get_domEvent().keycode == "9") || (args.get_domEvent().keycode == "13")) {
                            sender.set_value(sender.get_highlightedItem().get_value());
                        }
                    }
                }

                function rgGenerateBill_OnCommand(sender, args) {
                    args.set_cancel(true);
                    var rgGenerateBill = $find("<%=rgGenerateBill.ClientID %>");
                    var masterTableView = $find("<%= rgGenerateBill.ClientID %>").get_masterTableView();
                    if (args.get_commandName() == "Filter" || args.get_commandName() == "Sort" || args.get_commandName() == "PageSize" || args.get_commandName() == "Page") {
                        if (rgGenerateBill.get_batchEditingManager().hasChanges(masterTableView) == false) {
                            BindrgGenerateBill();
                        }
                        else {
                            alert("Please save or cancel changes");
                            return false;
                        }
                        BindrgGenerateBill();
                    }
                }

                //Window ReSize
                function rgGenerateBill_OnGridCreated(sender, args) {
                    if (typeof (window.innerWidth) == 'number') {
                        browserWinHeight = window.innerHeight;
                    } else if (document.documentElement && (document.documentElement.clientWidth || document.documentElement.clientHeight)) {
                        browserWinHeight = document.documentElement.clientHeight;
                    } else if (document.body && (document.body.clientWidth || document.body.clientHeight)) {
                        browserWinHeight = document.body.clientHeight;
                    }

                    var scrollArea = $find("<%= rgGenerateBill.ClientID %>").GridDataDiv;
                    var GenerateBillHeight = browserWinHeight - 150;
                    if (scrollArea != null) {
                        var dataHeight = $find("<%= rgGenerateBill.ClientID %>").get_masterTableView().get_element().clientHeight;
                        if (GenerateBillHeight > dataHeight) {
                            scrollArea.style.height = dataHeight + 17 + "px";
                        }
                        else {
                            scrollArea.style.height = GenerateBillHeight + "px";
                        }
                    }
                }

                window.onresize = function () {
                    rgGenerateBill_OnGridCreated($find("<%= rgGenerateBill.ClientID %>"), '');
                }

                // Grid Binding
                function BindrgGenerateBill() {
                    $find("<%=ralpGenerateBill.ClientID %>").show("<%=tblGenerateBill.ClientID %>");
                    if ($find("<%=rgGenerateBill.ClientID%>").get_batchEditingManager().hasChanges($find("<%=rgGenerateBill.ClientID%>").get_masterTableView()) == true) {
                        ClearBatchEditingChanges($find("<%= rgGenerateBill.ClientID%>"));
                        DeleteNegativeIndexItem($find("<%= rgGenerateBill.ClientID%>"));
                    }
                    PageMethods.BillGenInfo($find("<%=rgGenerateBill.ClientID%>").get_masterTableView().get_currentPageIndex(),
                                        $find("<%=rgGenerateBill.ClientID%>").get_masterTableView().get_pageSize(),
                                        $find("<%=rgGenerateBill.ClientID%>").get_masterTableView().get_sortExpressions().toString(),
                                        $find("<%=rgGenerateBill.ClientID%>").get_masterTableView().get_filterExpressions().toList(),
                                        BillGenInfoSuccess, BillGenInfoFailure);
                    return false;
                }

                function BillGenInfoSuccess(GetBill) {
                    var rgGenerateBill = $find("<%= rgGenerateBill.ClientID%>").get_masterTableView();
                    if (GetBill.length > 0) {
                        if (GetBill[0].ErrMsg == "SUCCESS") {
                            rgGenerateBill.set_virtualItemCount(GetBill[0].RowCount);
                            rgGenerateBill.set_dataSource(GetBill);
                            rgGenerateBill.clearSelectedItems();
                            rgGenerateBill.dataBind();
                            if (rgGenerateBill.get_selectedItems().length == 0)
                                rgGenerateBill.selectItem(rgGenerateBill.get_dataItems()[0].get_element());
                        }
                        else {
                            alert(GetBill[0].ErrMsg);
                        }
                    }
                    else {
                        BindrgGenerateBillEmpGrid();
                    }
                    ClearBatchEditingChanges($find("<%= rgGenerateBill.ClientID%>"));
                    rgGenerateBill_OnGridCreated($find("<%= rgGenerateBill.ClientID%>"), '');
                    $find("<%=ralpGenerateBill.ClientID %>").hide("<%=tblGenerateBill.ClientID %>");
                }

                function BillGenInfoFailure(result) {
                    alert(result.get_message());
                    $find("<%=ralpGenerateBill.ClientID %>").hide("<%=tblGenerateBill.ClientID %>");
                }

                function rgGenerateBill_OnRowDataBound(sender, args) {
                    var lblBilgeninfoid = args.get_item().findElement("lblBilgeninfoid");
                    if (lblBilgeninfoid != null) {
                        if (args.get_dataItem()["bil_gen_info_id"] != null)
                            lblBilgeninfoid.innerHTML = args.get_dataItem()["bil_gen_info_id"];
                        else
                            lblBilgeninfoid.innerHTML = "";
                    }

                    var lblLocationDescription = args.get_item().findElement("lblLocationDescription");
                    if (lblLocationDescription != null) {
                        if (args.get_dataItem()["LocationDescription"] != null)
                            lblLocationDescription.innerHTML = args.get_dataItem()["LocationDescription"];
                        else
                            lblLocationDescription.innerHTML = "";
                    }
                    var lblGenday = args.get_item().findElement("lblGenday");
                    if (lblGenday != null) {
                        if (args.get_dataItem()["GenDay"] != null)
                            lblGenday.innerHTML = args.get_dataItem()["GenDay"];
                        else
                            lblGenday.innerHTML = "";
                    }
                    var Gen = args.get_dataItem()["Gen"];
                    var cbGen = args.get_item().findElement("cbGen");
                    if (cbGen != null) {
                        if (Gen == "Y")
                            cbGen.checked = true;
                        else
                            cbGen.checked = false;
                    }
                    var Batch = args.get_dataItem()["Batch"];
                    var cbBatch = args.get_item().findElement("cbBatch");
                    if (cbBatch != null) {
                        if (Batch == "Y")
                            cbBatch.checked = true;
                        else
                            cbBatch.checked = false;
                    }

                    if (args.get_item().findElement("DeleteColumn") != null) {
                        document.getElementById(args.get_item().findElement("DeleteColumn").id).setAttribute("bil_gen_info_id", args.get_dataItem()["bil_gen_info_id"]);
                        document.getElementById(args.get_item().findElement("DeleteColumn").id).setAttribute("LocationDescription", args.get_dataItem()["LocationDescription"]);
                        document.getElementById(args.get_item().findElement("DeleteColumn").id).setAttribute("onclick", "javascript:return DeleteLocationDescription(this);");
                    }
                }
                function DeleteLocationDescription(sender) {
                    var bil_gen_info_id = sender.getAttribute("bil_gen_info_id");
                    var LocationDescription = sender.getAttribute("LocationDescription");
                    rgGenerateBill = $find("<%= rgGenerateBill.ClientID%>");
                    if (confirm("Are you sure you want to delete the Location Description - " + LocationDescription + "?")) {
                        if (rgGenerateBill.get_batchEditingManager().hasChanges(rgGenerateBill.get_masterTableView()) == false) {
                            BillGenInfoXML = "";
                            GenerateBill_XMLForm(bil_gen_info_id, '', '', '', '', 'DELETE');
                            PageMethods.ManageBillGenInfoXML("<bil_gen_info>" + BillGenInfoXML + "</bil_gen_info>", ManageBillGenInfoXMLSuccess, ManageBillGenInfoXMLFailure);
                        }
                        else {
                            alert("Please save or cancel the changes");
                        }
                    }
                    return false;
                }

                function ManageBillGenInfoXMLSuccess(result) {
                    if (result.split("|")[0] == "ERROR") {
                        alert(result.split("|")[1]);
                    }
                    else {
                        BindrgGenerateBill();
                    }
                }

                function ManageBillGenInfoXMLFailure(result) {
                    alert(result.get_message());
                }

                function clearFilter() {
                    var rgGenerateBill = $find("<%= rgGenerateBill.ClientID %>");
                    var filterRow = $telerik.$(rgGenerateBill.get_element()).find(".rgFilterRow");
                    var Grp_num = $telerik.findElement(filterRow[0], "Grp_num");
                    var LocationDescription = $telerik.findElement(filterRow[0], "LocationDescription");
                    var GenDay = $telerik.findElement(filterRow[0], "GenDay");
                    var rcbBillGenFlag = $telerik.findControl(filterRow[0], "rcbBillGenFlag");
                    var rcbBillBatchFlag = $telerik.findControl(filterRow[0], "rcbBillBatchFlag");
                    var GroupName = $telerik.findElement(filterRow[0], "GroupName");
                    var Location = $telerik.findElement(filterRow[0], "Location");

                    rgGenerateBill.get_masterTableView().get_filterExpressions().clear();

                    if (Grp_num.value != "" || LocationDescription.value != "" || GenDay.value != "" || rcbBillGenFlag.get_value() != "All" || rcbBillBatchFlag.get_value() != "All" ||
                        GroupName.value != "" || Location.value != "") {
                        BindrgGenerateBill();
                    }

                    Grp_num.value = "";
                    LocationDescription.value = "";
                    GenDay.value = "";
                    GroupName.value = "";
                    Location.value = "";
                    rcbBillGenFlag.set_text("All")
                    rcbBillBatchFlag.set_text("All")
                }

                function lnkShowHideFilter_OnClientClick(sender) {
                    if (sender.innerHTML == "Show Filter") {
                        var rgGenerateBill = $find("<%=rgGenerateBill.ClientID %>");
                        if (rgGenerateBill.get_batchEditingManager().hasChanges(rgGenerateBill.get_masterTableView()) == true) {
                            if (confirm("There are unsaved changes.Are you sure you want to continue?") == false) {
                                return false;
                            }
                            else {
                                BindrgGenerateBill();
                            }
                        }
                        $find("<%= rgGenerateBill.ClientID %>").get_masterTableView().showFilterItem();
                        sender.innerHTML = "Hide Filter";
                        $telerik.findElement($find("<%= rgGenerateBill.ClientID %>").get_element(), "lnkClearFilter").style.display = "";
                    }
                    else {
                        $find("<%= rgGenerateBill.ClientID %>").get_masterTableView().hideFilterItem();
                        sender.innerHTML = "Show Filter";
                        $telerik.findElement($find("<%= rgGenerateBill.ClientID %>").get_element(), "lnkClearFilter").style.display = "none";
                        clearFilter();
                    }

                    return false;
                }

                function lnkClearFilter_OnClientClick(sender) {
                    clearFilter();
                    return false;
                }

                function imgRefresh_OnClientClick(sender) {
                    var rgGenerateBill = $find("<%=rgGenerateBill.ClientID %>");
                    var masterTableView = $find("<%= rgGenerateBill.ClientID %>").get_masterTableView();
                    if (rgGenerateBill.get_batchEditingManager().hasChanges(masterTableView) == false) {
                        BindrgGenerateBill();
                    }
                    else {
                        alert("Please save or cancel changes");
                    }
                    return false;
                }

                // Drop Down for LocationDescription
                function rcbDescription_OnClientItemsRequesting(sender, args) {
                    sender.trackChanges();
                    args.get_context()["Mode"] = gridCmdName;
                    args.get_context()["match"] = sender.get_text();
                }

                function rcbDescription_OnClientItemsRequested(sender, args) {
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

                function rcbDescription_OnClientDropDownClosed(sender, args) {
                    var lblEdGrp = document.getElementById(sender.get_id().replace("LocationDescription_rcbDescription", "Grp_num_lblEdGrp"));
                    var lblEdGrpName = document.getElementById(sender.get_id().replace("LocationDescription_rcbDescription", "GroupName_lblEdGroupName"));
                    var lblEdLocation = document.getElementById(sender.get_id().replace("LocationDescription_rcbDescription", "Location_lblEdLocation"));
                    var rtbLocId = $find(sender.get_id().replace("LocationDescription_rcbDescription", "rep_loc_id_rtbLocId"));
                    if (sender.get_highlightedItem() != null) {
                        lblEdGrp.innerHTML = sender.get_highlightedItem().get_attributes().getAttribute("grp_num");
                        lblEdGrpName.innerHTML = sender.get_highlightedItem().get_attributes().getAttribute("name");
                        lblEdLocation.innerHTML = sender.get_highlightedItem().get_attributes().getAttribute("rep_loc_code");
                        sender.set_text(sender.get_highlightedItem().get_attributes().getAttribute("description"));
                        rtbLocId.set_value(sender.get_highlightedItem().get_value());
                    }
                    else {
                        lblEdGrp.innerHTML = "";
                        lblEdGrpName.innerHTML = "";
                        lblEdLocation.innerHTML = "";
                        sender.set_text("");
                        rtbLocId.set_value("");
                    }
                }

                //Adding new record
                function lnkAddButton_OnClientClick(sender) {
                    if ($find("<%= rgGenerateBill.ClientID %>").get_masterTableView().get_dataItems().length > 0) {
                        var rgGenerateBill = $find("<%= rgGenerateBill.ClientID%>");
                        if ($telerik.findElement(rgGenerateBill.get_element(), "lnkShowHideFilter").innerHTML.trim() == "Hide Filter") {
                            alert("Please hide filter");
                            return false;
                        }
                        rgGenerateBill.get_batchEditingManager().addNewRecord(rgGenerateBill.get_masterTableView());
                    }
                    else {
                        alert("Please select Location Description");
                    }
                    return false;
                }
                //Saving Changes
                function ibDescSaveChanges_OnClientClick(sender) {
                    var rgGenerateBill = $find("<%=rgGenerateBill.ClientID %>");
                    var masterTableView = $find("<%= rgGenerateBill.ClientID %>").get_masterTableView();
                    var result;
                    if (rgGenerateBill.get_batchEditingManager().hasChanges(masterTableView) == true) {
                        result = FormBillGenInfoXML();
                        if (result == false) {
                            return false;
                        }
                        PageMethods.ManageBillGenInfoXML("<bil_gen_info>" + BillGenInfoXML + "</bil_gen_info>", ManageBillGenInfoXMLSuccess, ManageBillGenInfoXMLFailure);
                    }
                    else {
                        alert("No changes to save");
                    }
                    return false;
                }
                //Canceling Changes
                function ibDescCancelChanges_OnClientClick(sender) {
                    var rgGenerateBill = $find("<%=rgGenerateBill.ClientID %>");
                    if (rgGenerateBill.get_batchEditingManager().hasChanges(rgGenerateBill.get_masterTableView()) == true) {
                        if (confirm("There are unsaved changes.Are you sure you want to continue?") == false) {
                            return false;
                        }
                        else {
                            BindrgGenerateBill();
                            return false; ;
                        }
                    }
                    else {
                        DeleteNegativeIndexItem(rgGenerateBill);
                        BindrgGenerateBill();
                        return false;
                    }
                }

                //To remove red mark in changes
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

                function ClearBatchEditingChanges(sender) {
                    $find("<%=rlbGenerateBill.ClientID %>").get_items().clear();
                    sender.get_batchEditingManager()._changes = {};
                    $('#' + sender.get_id() + ' td.rgBatchChanged').removeClass('rgBatchChanged');
                    sender.repaint();
                    return false;
                }

                //XML 
                function FormBillGenInfoXML() {
                    BillGenInfoXML = "";
                    //Inserting
                    var masterTableView = $find("<%= rgGenerateBill.ClientID %>").get_masterTableView();
                    var rgGenerateBill = $find("<%= rgGenerateBill.ClientID %>");
                    var dataItemCount = masterTableView.get_dataItems().length;
                    for (itemIndex = 0; itemIndex < dataItemCount; itemIndex++) {
                        var dataItem = masterTableView.get_dataItems()[itemIndex];
                        if (dataItem.get_itemIndexHierarchical() < 0) {
                            var bil_gen_day, bil_gen_flag, bil_batch_flag, rep_loc_id;
                            bil_gen_day = rgGenerateBill.get_batchEditingManager().getCellValue(dataItem.get_cell("GenDay"));
                            bil_gen_flag = rgGenerateBill.get_batchEditingManager().getCellValue(dataItem.get_cell("Gen"));
                            bil_batch_flag = rgGenerateBill.get_batchEditingManager().getCellValue(dataItem.get_cell("Batch"));
                            rep_loc_id = rgGenerateBill.get_batchEditingManager().getCellValue(dataItem.get_cell("rep_loc_id"));
                            if (bil_gen_flag == true)
                                bil_gen_flag = "Y";
                            else
                                bil_gen_flag = "N";

                            if (bil_batch_flag == true)
                                bil_batch_flag = "Y";
                            else
                                bil_batch_flag = "N";

                            GenerateBill_XMLForm("", bil_gen_day, bil_gen_flag, bil_batch_flag, rep_loc_id, "INSERT");
                        }
                        else
                            break;
                    }
                    //updating
                    var rlbGenerateBill = $find("<%=rlbGenerateBill.ClientID %>");
                    var listBoxItemCount = rlbGenerateBill.get_items().get_count();
                    for (listItemIndex = 0; listItemIndex < listBoxItemCount; listItemIndex++) {
                        var item = rlbGenerateBill.getItem(listItemIndex);
                        GenerateBill_XMLForm(item.get_value(), item.get_text().split("|")[0], item.get_text().split("|")[1], item.get_text().split("|")[2], item.get_text().split("|")[3], "UPDATE");
                    }
                }

                function GenerateBill_XMLForm(bil_gen_info_id, bil_gen_day, bil_gen_flag, bil_batch_flag, rep_loc_id, Mode) {
                    BillGenInfoXML = BillGenInfoXML + "<bil_gen><bil_gen_info_id>" + bil_gen_info_id + "</bil_gen_info_id>";
                    BillGenInfoXML = BillGenInfoXML + "<bil_gen_day>" + bil_gen_day + "</bil_gen_day>";
                    BillGenInfoXML = BillGenInfoXML + "<bil_gen_flag>" + bil_gen_flag + "</bil_gen_flag>";
                    BillGenInfoXML = BillGenInfoXML + "<bil_batch_flag>" + bil_batch_flag + "</bil_batch_flag>";
                    BillGenInfoXML = BillGenInfoXML + "<rep_loc_id>" + rep_loc_id + "</rep_loc_id>";
                    BillGenInfoXML = BillGenInfoXML + "<gen_mode>" + Mode + "</gen_mode></bil_gen>"

                }

                function rgGenerateBill_OnBatchEditOpened(sender, args) {
                    //Given for getting the checkbox value as tick mark, otherwise TRUE/FALSE will appear
                    if (args.get_columnUniqueName() == "Gen" || args.get_columnUniqueName() == "Batch") {
                        if (args.get_cell().getElementsByTagName("div")[0].childNodes[1] == undefined) {
                            var element = document.createElement("input");
                            element.setAttribute("type", "checkbox");
                            element.setAttribute("disabled", "true");
                            element.style.textAlign = "center";
                            args.get_cell().getElementsByTagName("div")[0].appendChild(element);
                            args.get_cell().getElementsByTagName("div")[0].style.textAlign = "center";
                        }
                    }
                    //To give focus for LocationDescription when adding new record
                    if (args.get_columnUniqueName() == "LocationDescription") {
                        $telerik.findControl(args.get_cell(), "rcbDescription").get_inputDomElement().focus();
                    }
                }

                function rgGenerateBill_OnBatchEditCellValueChanged(sender, args) {
                    if (args.get_row().id.toString().indexOf("-") == -1) {
                        if (args.get_columnUniqueName() == "GenDay" || args.get_columnUniqueName() == "Gen" || args.get_columnUniqueName() == "Batch" || args.get_columnUniqueName() == "rep_loc_id") {
                            var dataItem = args.get_row().control;
                            var bil_gen_info_id = dataItem.getDataKeyValue("bil_gen_info_id");
                            var old_bil_gen_day = dataItem.getDataKeyValue("bil_gen_day");
                            var old_bil_gen_flag = dataItem.getDataKeyValue("bil_gen_flag");
                            var old_bil_batch_flag = dataItem.getDataKeyValue("bil_batch_flag");
                            var old_rep_loc_id = dataItem.getDataKeyValue("rep_loc_id");
                            var Gen, Batch;
                            //Gen_day
                            if (args.get_columnUniqueName() == "GenDay") {
                                var GenDay = args.get_editorValue();
                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "Gen")) == true) {
                                    Gen = "Y";
                                }
                                else {
                                    Gen = "N";
                                }
                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "Batch")) == true) {
                                    Batch = "Y";
                                }
                                else {
                                    Batch = "N";
                                }
                                var rep_loc_id = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "rep_loc_id"));
                            }
                            //Gen_flag
                            else if (args.get_columnUniqueName() == "Gen") {
                                var Gen;
                                if (args.get_editorValue() == true)
                                    Gen = "Y";
                                else
                                    Gen = "N";
                                var GenDay = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "GenDay"));
                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "Batch")) == true) {
                                    Batch = "Y";
                                }
                                else {
                                    Batch = "N";
                                }
                                var rep_loc_id = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "rep_loc_id"));
                            }
                            //Batch_flag
                            else if (args.get_columnUniqueName() == "Batch") {
                                var Batch;
                                if (args.get_editorValue() == true)
                                    Batch = "Y";
                                else
                                    Batch = "N";
                                var GenDay = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "GenDay"));
                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "Gen")) == true) {
                                    Gen = "Y";
                                }
                                else {
                                    Gen = "N";
                                }
                                var rep_loc_id = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "rep_loc_id"));
                            }
                            //Rep_loc_id
                            else if (args.get_columnUniqueName() == "rep_loc_id") {
                                var GenDay = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "GenDay"));
                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "Gen")) == true) {
                                    Gen = "Y";
                                }
                                else {
                                    Gen = "N";
                                }
                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "Batch")) == true) {
                                    Batch = "Y";
                                }
                                else {
                                    Batch = "N";
                                }
                                var rep_loc_id = args.get_editorValue();
                            }
                            var rlbGenerateBill = $find("<%= rlbGenerateBill.ClientID %>");
                            var matchItem = rlbGenerateBill.findItemByValue(bil_gen_info_id);

                            if (matchItem == null) {
                                var item = new Telerik.Web.UI.RadListBoxItem();
                                item.set_text(GenDay + "|" + Gen + "|" + Batch + "|" + rep_loc_id);
                                item.set_value(bil_gen_info_id);
                                rlbGenerateBill.trackChanges();
                                rlbGenerateBill.get_items().add(item);
                                rlbGenerateBill.commitChanges();

                            }
                            else {
                                if (GenDay != old_bil_gen_day || Gen != old_bil_gen_flag || Batch != old_bil_batch_flag || rep_loc_id != old_rep_loc_id) {
                                    matchItem.set_text(GenDay + "|" + Gen + "|" + Batch + "|" + rep_loc_id);
                                }
                                else {
                                    rlbGenerateBill.trackChanges();
                                    rlbGenerateBill.get_items().remove(matchItem);
                                    rlbGenerateBill.commitChanges();
                                }
                            }
                        }
                    }
                }

                function rgGenerateBill_OnBatchEditClosed(sender, args) {
                    if (args.get_columnUniqueName() == "bil_gen_info_id") {
                        rgGenerateBill_OnGridCreated($find("<%= rgGenerateBill.ClientID %>"), '');
                    }
                }
            </script>
        </telerik:RadScriptBlock>
        <table id="tblGenerateBill" runat="server" width="100%" style="table-layout: fixed">
            <tr>
                <td>
                    <telerik:RadGrid ID="rgGenerateBill" runat="server" AutoGenerateColumns="false" AllowSorting="true"
                        AllowPaging="true" PageSize="50" GroupPanelPosition="Top" GridLines="None" HeaderStyle-HorizontalAlign="Center"
                        HeaderStyle-Font-Bold="true" AllowFilteringByColumn="true" Width="100%" AllowMultiColumnSorting="true">
                        <ValidationSettings ValidationGroup="vgGenerateBill" />
                        <ClientSettings>
                            <ClientEvents OnGridCreated="rgGenerateBill_OnGridCreated" OnCommand="rgGenerateBill_OnCommand"
                                OnRowDataBound="rgGenerateBill_OnRowDataBound" OnBatchEditOpened="rgGenerateBill_OnBatchEditOpened"
                                OnBatchEditClosed="rgGenerateBill_OnBatchEditClosed" OnBatchEditCellValueChanged="rgGenerateBill_OnBatchEditCellValueChanged" />
                            <Scrolling UseStaticHeaders="true" AllowScroll="true" ScrollHeight="120px" />
                            <Selecting AllowRowSelect="true" />
                        </ClientSettings>
                        <MasterTableView AllowMultiColumnSorting="true" AutoGenerateColumns="false" InsertItemPageIndexAction="ShowItemOnCurrentPage"
                            Width="100%" EditMode="Batch" CommandItemDisplay="Top" ClientDataKeyNames="bil_gen_info_id, GenDay, Gen, Bacth, rep_loc_id">
                            <BatchEditingSettings EditType="Row" OpenEditingEvent="Click" />
                            <CommandItemSettings AddNewRecordText=" Add GenerateBill" RefreshText="" />
                            <CommandItemTemplate>
                                <table width="100%" runat="server" id="tblCmdItemTemplate">
                                    <tr>
                                        <td style="width: 20px;">
                                            <asp:ImageButton ID="imgAddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                CommandName="InitInsert" Visible="true" ToolTip="Add Generate Bill" OnClientClick="return lnkAddButton_OnClientClick(this);">
                                            </asp:ImageButton>
                                        </td>
                                        <td style="width: 57px; white-space: nowrap">
                                            <asp:LinkButton ID="lnkAddButton" runat="server" Text="Add Generate Bill" CommandName="InitInsert"
                                                SkinID="NoBold" Visible="true" OnClientClick="return lnkAddButton_OnClientClick(this);">
                                            </asp:LinkButton>
                                        </td>
                                        <td style="width: 20px; white-space: nowrap">
                                            <asp:ImageButton ID="DescSaveChanges" runat="server" ImageUrl="~/Picture/Update.gif"
                                                ToolTip="Save Changes" OnClientClick="return ibDescSaveChanges_OnClientClick(this)" />
                                        </td>
                                        <td style="width: 75px; white-space: nowrap">
                                            <asp:LinkButton ID="lnkDescSaveChanges" runat="server" Text="Save Changes" OnClientClick="return ibDescSaveChanges_OnClientClick(this)">
                                            </asp:LinkButton>
                                        </td>
                                        <td style="width: 20px">
                                            <asp:ImageButton ID="DescCancelChanges" runat="server" ImageUrl="~/Picture/Cancel.gif"
                                                ToolTip="Cancel Changes" OnClientClick="return ibDescCancelChanges_OnClientClick(this)" />
                                        </td>
                                        <td align="left" style="white-space: nowrap">
                                            <asp:LinkButton ID="lnkDescCancelChanges" runat="server" Text="Cancel Changes" OnClientClick="return ibDescCancelChanges_OnClientClick(this)">
                                            </asp:LinkButton>
                                        </td>
                                        <td align="right" width="70px" style="white-space: nowrap">
                                            <asp:LinkButton ID="lnkClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                OnClientClick="return lnkClearFilter_OnClientClick(this);">
                                            </asp:LinkButton>
                                        </td>
                                        <td align="right" width="63px" style="white-space: nowrap">
                                            <asp:LinkButton ID="lnkShowHideFilter" runat="server" Text="Hide Filter" CommandName="ShowFilter"
                                                OnClientClick="return lnkShowHideFilter_OnClientClick(this);">
                                            </asp:LinkButton>
                                        </td>
                                        <td align="right" style="white-space: nowrap;" width="20px">
                                            <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                Width="18px" Height="18px" ToolTip="Refresh" OnClientClick="return imgRefresh_OnClientClick(this)" />
                                        </td>
                                    </tr>
                                </table>
                            </CommandItemTemplate>
                            <Columns>
                                <telerik:GridTemplateColumn DataField="bil_gen_info_id" FilterControlAltText="Filter bil_gen_info_id column"
                                    HeaderText="" UniqueName="bil_gen_info_id" Display="false">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbbilgeninfoid" runat="server" Width="0px">
                                        </telerik:RadTextBox>
                                    </EditItemTemplate>
                                    <ClientItemTemplate>
                                        #= bil_gen_info_id #
                                    </ClientItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblBilgeninfoid" runat="server" SkinID="NoBold">
                                        </asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" Width="0px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="0px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="Grp_num" HeaderText="Group" FilterControlWidth="60px"
                                    CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" UniqueName="Grp_num"
                                    FilterControlAltText="Filter Grp_num  column" SortExpression="Grp_num">
                                    <EditItemTemplate>
                                        <asp:Label ID="lblEdGrp" runat="server" SkinID="NoBold"></asp:Label>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblGrp" runat="server" SkinID="NoBold">
                                        </asp:Label>
                                    </ItemTemplate>
                                    <ClientItemTemplate>
                                          #= Grp_num #
                                    </ClientItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" Font-Bold="true"
                                        Wrap="false" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="100px" Wrap="false" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="rep_loc_id" UniqueName="rep_loc_id" DataType="System.Int32"
                                    HeaderText="">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbLocId" runat="server" Width="50px" Enabled="false">
                                        </telerik:RadTextBox>
                                    </EditItemTemplate>
                                    <ClientItemTemplate>
                                                #= rep_loc_id#
                                    </ClientItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblLocId" runat="server">
                                        </asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" Width="0px" Wrap="false" />
                                    <ItemStyle VerticalAlign="Top" Width="0px" Wrap="false" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="LocationDescription " HeaderText="Location Description"
                                    FilterControlWidth="85%" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true"
                                    UniqueName="LocationDescription" FilterControlAltText="Filter LocationDescription  column"
                                    SortExpression="LocationDescription">
                                    <EditItemTemplate>
                                        <telerik:RadComboBox ID="rcbDescription" runat="server" EnableLoadOnDemand="true"
                                            MaxLength="60" AppendDataBoundItems="true" DropDownWidth="450px" EmptyMessage="Select"
                                            AutoPostBack="false" OnClientItemsRequesting="rcbDescription_OnClientItemsRequesting"
                                            OnClientItemsRequested="rcbDescription_OnClientItemsRequested" TabIndex="1" Width="230px"
                                            DataTextField="description" DataValueField="rep_loc_id" MarkFirstMatch="true"
                                            HighlightTemplatedItems="true" Filter="StartsWith" OnClientDropDownClosed="rcbDescription_OnClientDropDownClosed"
                                            ChangeTextOnKeyBoardNavigation="true" OnClientKeyPressing="rcbDescription_OnClientKeyPressing">
                                            <HeaderTemplate>
                                                <table>
                                                    <tr>
                                                        <td style="width: 220px; vertical-align: top" align="left">
                                                            <asp:Label ID="lblHdrDescription" runat="server" Text="Description">
                                                            </asp:Label>
                                                        </td>
                                                        <td style="width: 130px; vertical-align: top" align="left">
                                                            <asp:Label ID="lblHdrGroup" runat="server" Text="Group">
                                                            </asp:Label>
                                                        </td>
                                                        <td style="width: 10px; vertical-align: top" align="left">
                                                            <asp:Label ID="lblHdrLocation" runat="server" Text="Location">
                                                            </asp:Label>
                                                        </td>
                                                    </tr>
                                                </table>
                                            </HeaderTemplate>
                                            <ClientItemTemplate> 
                                             <table>
                                                        <tr>
                                                            <td align="left" style="width: 220px; vertical-align:top" >
                                                                 #= Text #
                                                            </td>
                                                            <td ID="tdGrpNum" runat="server" align="left" style="width: 130px; vertical-align:top" >
                                                                 #= Attributes.grp_num #       
                                                            </td>
                                                             <td align="left" style="vertical-align:top" >
                                                                #= Attributes.rep_loc_code #       
                                                            </td>
                                                        </tr>
                                                </table>
                                            </ClientItemTemplate>
                                            <WebServiceSettings Path="../wsBackStage.asmx" Method="GetBillGenerate">
                                            </WebServiceSettings>
                                        </telerik:RadComboBox>
                                        <asp:Label ID="lblDescriptionstar" runat="server" ForeColor="Red" Text="*">
                                        </asp:Label>
                                        <asp:RequiredFieldValidator ID="rfvDescription" runat="server" ControlToValidate="rcbDescription"
                                            Display="Dynamic" ErrorMessage="<br/>Please select Location Description" ForeColor="Red"
                                            ValidationGroup="vgGenerateBill">
                                        </asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ClientItemTemplate>
                                    #= LocationDescription #
                                    </ClientItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblLocationDescription" runat="server" SkinID="NoBold">
                                        </asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="250px" Font-Bold="true"
                                        Wrap="false" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="250px" Wrap="false" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="GenDay " HeaderText="Gen Day" FilterControlWidth="70%"
                                    AutoPostBackOnFilter="true" UniqueName="GenDay" FilterControlAltText="Filter GenDay  column"
                                    SortExpression="GenDay" CurrentFilterFunction="StartsWith">
                                    <EditItemTemplate>
                                        <telerik:RadNumericTextBox ID="rntnGenDay" runat="server" NumberFormat-GroupSeparator=""
                                            NumberFormat-DecimalDigits="0" MaxLength="2" TabIndex="2" Width="70%" Style="text-align: right;"
                                            ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </telerik:RadNumericTextBox>
                                        <asp:Label ID="lblGenDay" runat="server" ForeColor="Red" Text="*">
                                        </asp:Label>
                                        <asp:RequiredFieldValidator ID="rfvGenDay" runat="server" ControlToValidate="rntnGenDay"
                                            Display="Dynamic" ErrorMessage="<br/>Please enter Gen Day " ForeColor="Red" ValidationGroup="vgGenerateBill">
                                        </asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblGenday" runat="server" SkinID="NoBold">
                                        </asp:Label>
                                    </ItemTemplate>
                                    <ClientItemTemplate>
                                         #= GenDay #
                                    </ClientItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" Width="100px" VerticalAlign="Top" Font-Bold="true"
                                        Wrap="false" />
                                    <ItemStyle HorizontalAlign="Right" Width="100px" VerticalAlign="Top" Wrap="true" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="Gen" HeaderText="Gen?" FilterControlWidth="60%"
                                    AutoPostBackOnFilter="true" UniqueName="Gen" FilterControlAltText="Filter Gen  column"
                                    SortExpression="Gen">
                                    <FilterTemplate>
                                        <telerik:RadComboBox ID="rcbBillGenFlag" runat="server" MaxLength="5" Filter="StartsWith"
                                            AutoPostBack="false" MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true"
                                            OnClientSelectedIndexChanged="rcbBillGenFlag_OnClientSelectedIndexChanged" Width="50px"
                                            SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("Gen").CurrentFilterValue %>'>
                                            <Items>
                                                <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                <telerik:RadComboBoxItem runat="server" Text="Yes" Value="Y" />
                                                <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                            </Items>
                                        </telerik:RadComboBox>
                                        <telerik:RadScriptBlock ID="rsGenFlag" runat="server">
                                            <script type="text/javascript">
                                                function rcbBillGenFlag_OnClientSelectedIndexChanged(sender, args) {
                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                    if (args.get_item().get_value() == "All")
                                                        tableView.filter("Gen", args.get_item().get_value(), "NoFilter");
                                                    else
                                                        tableView.filter("Gen", args.get_item().get_value(), "EqualTo");
                                                }
                                            </script>
                                        </telerik:RadScriptBlock>
                                    </FilterTemplate>
                                    <EditItemTemplate>
                                        <asp:CheckBox ID="cbGen" runat="server" TabIndex="3" CssClass="SmallCheckbox" />
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:CheckBox ID="cbGen" runat="server" Enabled="false" CssClass="SmallCheckbox" />
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" Width="70px" VerticalAlign="Top" Font-Bold="true"
                                        Wrap="true" />
                                    <ItemStyle HorizontalAlign="Center" Width="70px" VerticalAlign="Top" Wrap="true" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="Batch" HeaderText="Batch?" FilterControlWidth="60%"
                                    AutoPostBackOnFilter="true" FilterControlAltText="Filter Batch  column" UniqueName="Batch"
                                    SortExpression="Batch">
                                    <FilterTemplate>
                                        <telerik:RadComboBox ID="rcbBillBatchFlag" runat="server" MaxLength="5" Filter="StartsWith"
                                            AutoPostBack="false" MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true"
                                            OnClientSelectedIndexChanged="rcbBillBatchFlag_OnClientSelectedIndexChanged"
                                            Width="50px" SelectedValue='<%# TryCast(Container, GridItem).OwnerTableView.GetColumn("Batch").CurrentFilterValue %>'>
                                            <Items>
                                                <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                <telerik:RadComboBoxItem runat="server" Text="Yes" Value="Y" />
                                                <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                            </Items>
                                        </telerik:RadComboBox>
                                        <telerik:RadScriptBlock ID="rsBatchFlag" runat="server">
                                            <script type="text/javascript">
                                                function rcbBillBatchFlag_OnClientSelectedIndexChanged(sender, args) {
                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                    if (args.get_item().get_value() == "All")
                                                        tableView.filter("Batch", args.get_item().get_value(), "NoFilter");
                                                    else
                                                        tableView.filter("Batch", args.get_item().get_value(), "EqualTo");
                                                }
                                            </script>
                                        </telerik:RadScriptBlock>
                                    </FilterTemplate>
                                    <EditItemTemplate>
                                        <asp:CheckBox ID="cbBatch" runat="server" TabIndex="4" CssClass="SmallCheckbox" />
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:CheckBox ID="cbBatch" runat="server" Enabled="false" CssClass="SmallCheckbox" />
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" Width="70px" VerticalAlign="Top" Font-Bold="true"
                                        Wrap="true" />
                                    <ItemStyle HorizontalAlign="Center" Width="70px" VerticalAlign="Top" Wrap="true" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="GroupName " HeaderText="Group Name" FilterControlWidth="310px"
                                    AutoPostBackOnFilter="true" FilterControlAltText="Filter GroupName  column" UniqueName="GroupName"
                                    SortExpression="GroupName" CurrentFilterFunction="StartsWith">
                                    <EditItemTemplate>
                                        <asp:Label ID="lblEdGroupName" runat="server" SkinID="NoBold">
                                        </asp:Label>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblGrpName" runat="server" SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <ClientItemTemplate>
                                         #= GroupName #
                                    </ClientItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" Width="350px" VerticalAlign="Top" Font-Bold="true"
                                        Wrap="true" />
                                    <ItemStyle HorizontalAlign="left" Width="350px" VerticalAlign="Top" Wrap="false" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="Location" HeaderText="Location" FilterControlWidth="110px"
                                    CurrentFilterFunction="StartsWith" UniqueName="Location" FilterControlAltText="Filter Location  column"
                                    SortExpression="Location" AutoPostBackOnFilter="true">
                                    <EditItemTemplate>
                                        <asp:Label ID="lblEdLocation" runat="server" SkinID="NoBold">
                                        </asp:Label>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblLocation" runat="server" SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <ClientItemTemplate>
                                         #= Location #
                                    </ClientItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" Width="150px" VerticalAlign="Top" Font-Bold="true"
                                        Wrap="true" />
                                    <ItemStyle HorizontalAlign="left" Width="150px" VerticalAlign="Top" Wrap="false" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" UniqueName="DeleteColumn"
                                    FilterControlAltText="Filter column column">
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="true" />
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="true" />
                                </telerik:GridButtonColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                    <telerik:RadListBox ID="rlbGenerateBill" runat="server" Style="display: none;">
                    </telerik:RadListBox>
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
