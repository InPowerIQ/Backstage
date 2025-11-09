<%@ Page Language="VB" AutoEventWireup="false" CodeFile="ReinsAdjustments.aspx.vb"
    Inherits="Reinsurance_ReinsAdjustments" %>

<%@ Register Src="~/Tools/ucGroupForGrid.ascx" TagName="ucGroupForGrid" TagPrefix="uc" %>
<%@ Register Src="~/Tools/ucSearchGroup.ascx" TagName="ucSearchGroup" TagPrefix="uc" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmReinsAdjust" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmCardReprintTxn" runat="server" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
                </asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpReinAdjust" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadScriptBlock ID="rsbReinsAdjust" runat="server">
            <script type="text/jscript">
                var AttachPointXML = "";
                var EndDateFlag = "N";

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

                function pageLoad(sender, args) {
                    $(document).ready(function () { $("input").attr("autocomplete", "off"); });
                    var rgReinsAgree = $find("<%= rgReinsAgree.ClientID %>");
                    rgReinsAgree.get_masterTableView().hideFilterItem();
                    $telerik.findElement(rgReinsAgree.get_element(), "lnkAgreeClearFilter").style.display = "none";
                    var rgAttachPoint = $find("<%= rgAttachPoint.ClientID %>");
                    rgAttachPoint.get_masterTableView().hideFilterItem();
                    $telerik.findElement(rgAttachPoint.get_element(), "lnkAttPointClearFilter").style.display = "none";
                    BindEmptyReinsAgg();
                    BindEmptyAttachPoint();
                }

                function RestrictEnterKey(sender, args) {
                    if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13)) {
                        args.set_cancel(true);
                    }
                }

                function FilterRestrictEnterKey(sender, args) {
                    if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13)) {
                        if (document.activeElement.className == "riTextBox riFocused riHover")
                            document.activeElement.blur();
                        args.set_cancel(true);
                    }
                }

                function PreventBackSpaceTemp(sender, e) {
                    if (sender.readOnly) {
                        var evt = e || window.event;
                        if (evt) {
                            var keyCode = evt.charcode || evt.keyCode;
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

                function rgReinsAgree_OnGridCreated(sender, args) {
                    var browserWinHeight, decidedHt;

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
                    if ($telerik.findElement($find("<%= rgReinsAgree.ClientID%>").get_element(), "lnkAgreeShowFilter").innerHTML == "Show Filter") {
                        decidedHt = browserWinHeight * 0.25;
                    }
                    else {
                        decidedHt = browserWinHeight - 36;
                        decidedHt = decidedHt * 0.22;
                    }
                    if (decidedHt < 50)
                        decidedHt = 50;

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

                function rgAttachPoint_OnGridCreated(sender, args) {
                    var browserWinHeight, decidedHt;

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
                    if ($telerik.findElement($find("<%= rgAttachPoint.ClientID%>").get_element(), "lnkAttPointShowFilter").innerHTML == "Show Filter") {
                        decidedHt = browserWinHeight * 0.25;
                    }
                    else {
                        decidedHt = browserWinHeight - 36;
                        decidedHt = decidedHt * 0.22;
                    }
                    if (decidedHt < 50)
                        decidedHt = 50;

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

                function rbFind_OnClientClick(sender, args) {
                    if ($find("<%= rgAttachPoint.ClientID %>").get_masterTableView().get_dataItems().length != 0) {
                        if (($find("<%= rgAttachPoint.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) || ($find("<%= rgAttachPoint.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgAttachPoint.ClientID %>").get_masterTableView()) == true)) {
                            alert("Please save or cancel the changes.");
                            return false;
                        }
                    }
                    ucSearchGroup("", "N");
                    return false;
                }

                function ucSearchGroupResult(GrpNum, GrpID, ACA_REPORT_BASIS, grpname, context) {
                    document.getElementById("<%= hfGroupId.ClientID %>").value = GrpID;
                    $find("<%= GroupForGrid.clientID %>" + "_rcbGroup").set_text(GrpNum);
                    $find("<%= rtbGrpName.ClientID %>").set_value(grpname);
                    BindReinsAgg();
                }

                function rcbGroupClientSelectedIndexChanged(sender, args) {
                    if (sender.get_selectedItem() != null) {
                        document.getElementById("<%= hfGroupId.ClientID %>").value = sender.get_selectedItem().get_value();
                        $find("<%= rtbGrpName.ClientID %>").set_value(args.get_item().get_attributes().getAttribute("name"));
                        BindReinsAgg();
                    }
                }

                function rcbGroup_ClientDropDownOpening(sender, args) {
                    if ($find("<%= rgAttachPoint.ClientID %>").get_masterTableView().get_dataItems().length != 0) {
                        if (($find("<%= rgAttachPoint.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) || ($find("<%= rgAttachPoint.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgAttachPoint.ClientID %>").get_masterTableView()) == true)) {
                            alert("Please save or cancel the changes.");
                            args.set_cancel(true);
                        }
                    }
                }

                function rcbGroup_ClientDropDownClosed(sender, args) {
                    if (sender.get_value() == "") {
                        var rtbGrpName = $find("<%= rtbGrpName.ClientID %>").set_value("");
                        document.getElementById("<%= hfGroupId.ClientID%>").value = "";
                        BindEmptyReinsAgg();
                        BindEmptyAttachPoint();
                    }
                }

                //rgReinsAgree

                function rgReinsAgree_OnCommand(sender, args) {
                    args.set_cancel(true);
                    if (args.get_commandName() == "Filter" || args.get_commandName() == "Sort" || args.get_commandName() == "Page" || args.get_commandName() == "PageSize") {
                        if ($find("<%= rgAttachPoint.ClientID %>").get_masterTableView().get_dataItems().length != 0) {
                            if (($find("<%= rgAttachPoint.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) || ($find("<%= rgAttachPoint.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgAttachPoint.ClientID %>").get_masterTableView()) == true)) {
                                alert("Please save or cancel the changes.");
                                return false;
                            }
                        }
                        if (document.getElementById("<%= hfGroupId.ClientID %>").value == "") {
                            BindEmptyReinsAgg();
                            BindEmptyAttachPoint();
                        }
                        else {
                            BindReinsAgg();
                        }
                    }
                }

                function rgReinsAgree_OnRowSelecting(sender, args) {
                    if ($find("<%= rgAttachPoint.ClientID %>").get_masterTableView().get_dataItems().length != 0) {
                        if (($find("<%= rgAttachPoint.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) || ($find("<%= rgAttachPoint.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgAttachPoint.ClientID %>").get_masterTableView()) == true)) {
                            alert("Please save or cancel changes");
                            args.set_cancel(true);
                        }
                    }
                }

                function rgReinsAgree_OnRowSelected(sender, args) {
                    BindAttachPoint();
                }

                function rgReinsAgree_OnRowDeselecting(sender, args) {
                    if ($find("<%= rgAttachPoint.ClientID %>").get_masterTableView().get_dataItems().length != 0) {
                        if (($find("<%= rgAttachPoint.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) || ($find("<%= rgAttachPoint.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgAttachPoint.ClientID %>").get_masterTableView()) == true)) {
                            alert("Please save or cancel changes.");
                            args.set_cancel(true);
                        }
                    }
                }

                function lnkAgreeClearFilter_OnClientClick(sender, args) {
                    if ($find("<%= rgAttachPoint.ClientID %>").get_masterTableView().get_dataItems().length != 0) {
                        if (($find("<%= rgAttachPoint.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) || ($find("<%= rgAttachPoint.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgAttachPoint.ClientID %>").get_masterTableView()) == true)) {
                            alert("Please save or cancel Changes.");
                        }
                        else
                            ClearFilter();
                    }
                    else
                        ClearFilter();
                    return false;
                }

                function ClearFilter() {
                    var rgReinsAgree = $find("<%= rgReinsAgree.ClientID %>");
                    var filterRow = $telerik.$(rgReinsAgree.get_element()).find(".rgFilterRow");
                    $telerik.findElement(filterRow[0], "policy_num").value = "";
                    $telerik.findElement(filterRow[0], "incurred_effective_date").value = "";
                    $telerik.findElement(filterRow[0], "incurred_term_date").value = "";
                    $telerik.findElement(filterRow[0], "paid_effective_date").value = "";
                    $telerik.findElement(filterRow[0], "paid_term_date").value = "";
                    $telerik.findElement(filterRow[0], "eff_date").value = "";
                    $telerik.findElement(filterRow[0], "termi_date").value = "";
                    $telerik.findElement(filterRow[0], "description").value = "";
                    $telerik.findElement(filterRow[0], "carriername").value = "";

                    rgReinsAgree.get_masterTableView().get_filterExpressions().clear();
                    BindReinsAgg();
                    return false;
                }

                function lnkAgreeShowFilter_OnClientClick(sender, args) {
                    if ($find("<%= rgAttachPoint.ClientID %>").get_masterTableView().get_dataItems().length != 0) {
                        if (($find("<%= rgAttachPoint.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) || ($find("<%= rgAttachPoint.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgAttachPoint.ClientID %>").get_masterTableView()) == true)) {
                            alert("Please save or cancel Changes.");
                            return false;
                        }
                    }
                    if (sender.innerHTML == "Show Filter") {
                        $find("<%= rgReinsAgree.ClientID %>").get_masterTableView().showFilterItem();
                        sender.innerHTML = "Hide Filter";
                        $telerik.findElement($find("<%= rgReinsAgree.ClientID %>").get_element(), "lnkAgreeClearFilter").style.display = "";
                        rgReinsAgree_OnGridCreated($find("<%= rgReinsAgree.ClientID %>"), '');
                    }
                    else {
                        $find("<%= rgReinsAgree.ClientID %>").get_masterTableView().hideFilterItem();
                        sender.innerHTML = "Show Filter";
                        $telerik.findElement($find("<%= rgReinsAgree.ClientID %>").get_element(), "lnkAgreeClearFilter").style.display = "none";
                        ClearFilter();
                    }
                    return false;
                }

                function imgAggRefresh_OnClientClick(sender, args) {
                    if ($find("<%= rgAttachPoint.ClientID %>").get_masterTableView().get_dataItems().length != 0) {
                        if (($find("<%= rgAttachPoint.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) || ($find("<%= rgAttachPoint.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgAttachPoint.ClientID %>").get_masterTableView()) == true)) {
                            alert("Please save or cancel Changes.");
                            return false;
                        }
                    }
                    if (document.getElementById("<%= hfGroupId.ClientID %>").value == "")
                        BindEmptyReinsAgg();
                    else
                        BindReinsAgg();
                    return false;
                }

                function BindReinsAgg() {
                    if (document.getElementById("<%= hfGroupId.ClientID %>").value != "") {
                        $find("<%= ralpReinAdjust.ClientID %>").show("<%= tblReinsAdj.ClientID %>");
                        var rgReinsAgree = $find("<%= rgReinsAgree.ClientID %>").get_masterTableView();
                        PageMethods.GetReinsAgg(document.getElementById("<%= hfGroupId.ClientID %>").value, rgReinsAgree.get_currentPageIndex(), rgReinsAgree.get_pageSize(),
                                            rgReinsAgree.get_filterExpressions().toString(), rgReinsAgree.get_sortExpressions().toString(), rgReinsAgree.get_filterExpressions().toList(),
                                            GetReinsAggSuccess, GetReinsAggFailure);
                        return false;
                    }
                }

                function GetReinsAggSuccess(result) {
                    var rgReinsAgree = $find("<%= rgReinsAgree.CLientID %>").get_masterTableView();
                    if (result.length > 0) {
                        if (result[0].ErrMsg == "SUCCESS") {
                            rgReinsAgree.set_virtualItemCount(result[0].RowCount);
                            rgReinsAgree.set_dataSource(result);
                            rgReinsAgree.clearSelectedItems();
                            rgReinsAgree.dataBind();
                            rgReinsAgree_OnGridCreated($find("<%= rgReinsAgree.ClientID %>"), '');
                            if (rgReinsAgree.get_selectedItems().length == 0)
                                rgReinsAgree.selectItem(rgReinsAgree.get_dataItems()[0].get_element());
                        }
                        else
                            alert(result[0].ErrMsg);
                    }
                    else {
                        BindEmptyReinsAgg();
                        BindEmptyAttachPoint();
                        $find("<%= ralpReinAdjust.ClientID %>").hide("<%= tblReinsAdj.ClientID %>");
                        return false;
                    }
                    $find("<%= ralpReinAdjust.ClientID %>").hide("<%= tblReinsAdj.ClientID %>");
                }

                function GetReinsAggFailure(result) {
                    $find("<%= ralpReinAdjust.ClientID %>").hide("<%= tblReinsAdj.ClientID %>");
                    alert(result.get_message());
                }

                function BindEmptyReinsAgg() {
                    var rgReinsAgree = $find("<%= rgReinsAgree.ClientID %>").get_masterTableView();
                    rgReinsAgree.clearSelectedItems();
                    rgReinsAgree.set_virtualItemCount(0);
                    rgReinsAgree.set_dataSource(new Array());
                    rgReinsAgree.dataBind();
                    rgReinsAgree_OnGridCreated($find("<%= rgReinsAgree.ClientID %>"), '');
                }

                //rgAttachPoint

                function rgAttachPoint_OnCommand(sender, args) {
                    args.set_cancel(true);
                    if (args.get_commandName() == "Filter" || args.get_commandName() == "Sort" || args.get_commandName() == "Page" || args.get_commandName() == "PageSize") {
                        if ($find("<%= rgAttachPoint.ClientID %>").get_masterTableView().get_dataItems().length != 0) {
                            if (($find("<%= rgAttachPoint.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) || ($find("<%= rgAttachPoint.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgAttachPoint.ClientID %>").get_masterTableView()) == true)) {
                                alert("Please save or cancel the changes.");
                                return false;
                            }
                        }
                        if ($find("<%= rgAttachPoint.ClientID %>").get_masterTableView().get_selectedItems().length == 0) {
                            BindEmptyAttachPoint();
                        }
                        else {
                            BindAttachPoint();
                        }
                    }
                }

                function rgAttachPoint_OnRowDataBound(sender, args) {
                    var lblReLocID = args.get_item().findElement("lblReLocID");
                    if (args.get_item().get_dataItem().rep_loc_id != null)
                        lblReLocID.innerHTML = args.get_dataItem()["rep_loc_id"];
                    else
                        lblReLocID.innerHTML = "";

                    if (args.get_item().findElement("Delete") != null) {
                        args.get_item().findElement("Delete").setAttribute("rapa_id", args.get_dataItem()["rapa_id"]);
                        args.get_item().findElement("Delete").setAttribute("rep_loc_code", args.get_dataItem()["rep_loc_code"]);
                        args.get_item().findElement("Delete").setAttribute("onclick", "javascript:return DeleteAttachPoint(this);");
                    }
                }

                function rgAttachPoint_OnBatchEditOpened(sender, args) {
                    if (args.get_row().id.split("__")[1] < 0) {
                        if (args.get_columnUniqueName() == "bil_period_end_date") {
                            EndDateFlag = "Y";
                            if ($telerik.findControl(args.get_cell(), "rdpBilEndDate").get_selectedDate() == null) {
                                $telerik.findControl(args.get_cell(), "rdpBilEndDate").set_selectedDate("");
                            }
                        }
                        if (args.get_columnUniqueName() == "memo") {
                            if ($telerik.findControl(args.get_cell(), "rtbMemo").get_value() == "") {
                                $telerik.findControl(args.get_cell(), "rtbMemo").set_value("BILL NOT IN ECS");
                            }
                        }
                        if (args.get_columnUniqueName() == "amount") {
                            if ($telerik.findControl(args.get_cell(), "rntAmount").get_value() == "") {
                                $telerik.findControl(args.get_cell(), "rntAmount").set_value("0");
                            }
                        }
                    }
                    rgAttachPoint_OnGridCreated($find("<%= rgAttachPoint.ClientID %>"), '');
                }

                function rgAttachPoint_OnBatchEditClosed(sender, args) {
                    rgAttachPoint_OnGridCreated($find("<%= rgAttachPoint.ClientID %>"), '');
                }

                function rgAttachPoint_OnBatchEditCellValueChanged(sender, args) {
                    if (args.get_row().id.toString().indexOf("-") == -1) {
                        if (args.get_columnUniqueName() == "rep_loc_id" || args.get_columnUniqueName() == "bil_period_start_date" || args.get_columnUniqueName() == "bil_period_end_date" || args.get_columnUniqueName() == "amount" || args.get_columnUniqueName() == "memo" || args.get_columnUniqueName() == "rag_id") {
                            var dataItem = args.get_row().control;
                            var rapa_id = dataItem.getDataKeyValue("rapa_id");
                            var OldRepLocId = dataItem.getDataKeyValue("rep_loc_id");
                            var OldStartDate = "";
                            var OldEndDate = "";
                            var OldAmount = dataItem.getDataKeyValue("amount");
                            var OldMemo = dataItem.getDataKeyValue("memo");
                            var OldRagId = dataItem.getDataKeyValue("rag_id");

                            if (dataItem.getDataKeyValue("bil_period_start_date") != null)
                                OldStartDate = new Date(dataItem.getDataKeyValue("bil_period_start_date")).format("MM-dd-yyyy");

                            if (dataItem.getDataKeyValue("bil_period_end_date") != null)
                                OldEndDate = new Date(dataItem.getDataKeyValue("bil_period_end_date")).format("MM-dd-yyyy");

                            //rep_loc_id
                            if (args.get_columnUniqueName() == "rep_loc_id") {
                                var NewRepLocId = args.get_editorValue().toUpperCase();
                                var NewStartDate = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "bil_period_start_date"));
                                var NewEndDate = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "bil_period_end_date"));
                                var NewAmount = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "amount"));
                                var NewMemo = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "memo"));
                                var NewRagId = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "rag_id"));
                            }

                            //bil_period_start_date
                            if (args.get_columnUniqueName() == "bil_period_start_date") {
                                var NewRepLocId = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "rep_loc_id"));
                                var NewStartDate = args.get_editorValue().toUpperCase();
                                var NewEndDate = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "bil_period_end_date"));
                                var NewAmount = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "amount"));
                                var NewMemo = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "memo"));
                                var NewRagId = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "rag_id"));
                            }

                            //bil_period_end_date
                            if (args.get_columnUniqueName() == "bil_period_end_date") {
                                var NewRepLocId = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "rep_loc_id"));
                                var NewStartDate = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "bil_period_start_date"));
                                var NewEndDate = args.get_editorValue().toUpperCase();
                                var NewAmount = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "amount"));
                                var NewMemo = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "memo"));
                                var NewRagId = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "rag_id"));
                            }

                            //amount
                            if (args.get_columnUniqueName() == "amount") {
                                var NewRepLocId = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "rep_loc_id"));
                                var NewStartDate = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "bil_period_start_date"));
                                var NewEndDate = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "bil_period_end_date"));
                                var NewAmount = args.get_editorValue().toUpperCase();
                                var NewMemo = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "memo"));
                                var NewRagId = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "rag_id"));
                            }

                            //memo
                            if (args.get_columnUniqueName() == "memo") {
                                var NewRepLocId = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "rep_loc_id"));
                                var NewStartDate = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "bil_period_start_date"));
                                var NewEndDate = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "bil_period_end_date"));
                                var NewAmount = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "amount"));
                                var NewMemo = args.get_editorValue().toUpperCase();
                                var NewRagId = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "rag_id"));
                            }

                            //rag_id
                            if (args.get_columnUniqueName() == "rag_id") {
                                var NewRepLocId = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "rep_loc_id"));
                                var NewStartDate = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "bil_period_start_date"));
                                var NewEndDate = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "bil_period_end_date"));
                                var NewAmount = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "amount"));
                                var NewMemo = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "memo"));
                                var NewRagId = args.get_editorValue().toUpperCase();
                            }

                            var rlbAttachPoint = $find("<%= rlbAttachPoint.ClientID %>");
                            var matchItem = rlbAttachPoint.findItemByValue(rapa_id);
                            if (matchItem == null) {
                                var item = new Telerik.Web.UI.RadListBoxItem();
                                item.set_text(NewRepLocId + "|" + NewStartDate + "|" + NewEndDate + "|" + NewAmount + "|" + NewMemo + "|" + NewRagId);
                                item.set_value(rapa_id);
                                rlbAttachPoint.trackChanges();
                                rlbAttachPoint.get_items().add(item);
                                rlbAttachPoint.commitChanges();
                            }
                            else {
                                if (NewRepLocId != OldRepLocId || NewStartDate != OldStartDate || NewEndDate != OldEndDate || NewAmount != OldAmount || NewMemo != OldMemo || NewRagId != OldRagId) {
                                    matchItem.set_text(NewRepLocId != OldRepLocId || NewStartDate != OldStartDate || NewEndDate != OldEndDate || NewAmount != OldAmount || NewMemo != OldMemo || NewRagId != OldRagId);
                                }
                                else {
                                    rlbAttachPoint.trackChanges();
                                    rlbAttachPoint.get_items().remove(matchItem);
                                    rlbAttachPoint.commitChanges();
                                }
                            }
                        }
                    }
                }

                function rcbRepLoc_OnClientItemsRequesting(sender, args) {
                    args.get_context()["grp_id"] = document.getElementById("<%= hfGroupId.ClientID %>").value
                }

                function rcbRepLoc_OnClientKeyPressing(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        if (args.get_domEvent().keyCode == "9" || args.get_domEvent().keyCode == "13") {
                            sender.set_value(sender.get_highlightedItem().get_value());
                        }
                    }
                }

                function rcbRepLoc_OnClientItemsRequested(sender, args) {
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
                                sender.get_items().clear();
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

                function rcbRepLoc_OnClientDropDownClosed(sender, args) {
                    if (sender.get_value() == "" || sender.get_text() == "") {
                        sender.set_text("");
                        $find(sender.get_id().replace("rep_loc_code_rcbRepLoc", "rep_loc_id_rtbRepLocID")).set_value(""); ;
                        document.getElementById(sender.get_id().replace("rep_loc_code_rcbRepLoc", "description_lblRepDescription")).innerHTML = "";
                    }
                    else {
                        if (sender.get_value() != "") {
                            if (sender.get_value() == sender.get_highlightedItem().get_value()) {
                                if (sender.get_value() != $find(sender.get_id().replace("rep_loc_code_rcbRepLoc", "rep_loc_id_rtbRepLocID")).get_value()) {
                                    $find(sender.get_id().replace("rep_loc_code_rcbRepLoc", "rep_loc_id_rtbRepLocID")).set_value(sender.get_value()); ;
                                    document.getElementById(sender.get_id().replace("rep_loc_code_rcbRepLoc", "description_lblRepDescription")).innerHTML = sender.get_highlightedItem().get_attributes().getAttribute("description")
                                }
                            }
                        }
                    }
                }

                function rdpBilStartDate_OnValueChanged(sender, args) {
                    if (sender.get_selectedDate() != null) {
                        if (EndDateFlag == "Y") {                          
                                var BilStartDate = sender.get_selectedDate();
                                var rdpBilEndDate = $find(sender.get_id().replace("bil_period_start_date_rdpBilStartDate_dateInput", "bil_period_end_date_rdpBilEndDate_dateInput"));
                                PageMethods.GetBillEndDate(new Date(BilStartDate).format("dd-MMM-yyyy"), function GetBillEndDateSuccess(result) {
                                    if (result.split("|")[0] == "SUCCESS") {
                                        rdpBilEndDate.set_selectedDate(new Date(result.split("|")[1]));
                                    }
                                    else if (result.split("|")[0] == "ERROR") {
                                        alert(result.split("|")[1]);
                                    }
                                }, function GetBillEndDatefailure(result) {
                                    alert(result.get_message());
                                });
                        }
                    }
                    else
                        EndDateFlag = "N";
                }

                function rdpBilEndDate_OnValueChanged(sender, args) {
                    if (sender.get_selectedDate() != null) {
                            Page_ClientValidate('vgAttachPoint');
                        }
                }

                function cvBilEndDate_ClientValidationFunction(sender, args) {
                    var BilStartDate = $find(sender.id.replace("bil_period_end_date_cvBilEndDate", "bil_period_start_date_rdpBilStartDate")).get_selectedDate();
                    var BilEndDate = $find(sender.id.replace("bil_period_end_date_cvBilEndDate", "bil_period_end_date_rdpBilEndDate")).get_selectedDate();
                    if (BilStartDate <= BilEndDate) {
                        args.IsValid = true;
                    }
                    else {
                        args.IsValid = false;
                    }
                }

                function AttachAddNewRecordButton_OnClientClick(sender) {
                    var rgReinsAgree = $find("<%= rgReinsAgree.ClientID %>");
                    var rgAttachPoint = $find("<%= rgAttachPoint.ClientID %>");
                    var lnkAttPointShowFilter = $telerik.findElement($find("<%= rgAttachPoint.ClientID %>").get_element(), "lnkAttPointShowFilter");
                    if (rgReinsAgree.get_masterTableView().get_selectedItems().length == 0)
                        alert("Insert of Previous Bills Attachment Point must be in context of Reins Agreements.");                    
                    else if (lnkAttPointShowFilter.innerHTML == "Hide Filter")
                        alert("Please Hide Filter");
                    else
                        rgAttachPoint.get_batchEditingManager().addNewRecord(rgAttachPoint.get_masterTableView());
                    return false;
                }

                function lnkAttPointShowFilter_OnClientClick(sender, args) {
                    if ($find("<%= rgAttachPoint.ClientID %>").get_masterTableView().get_dataItems().length != 0) {
                        if (($find("<%= rgAttachPoint.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) || ($find("<%= rgAttachPoint.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgAttachPoint.ClientID %>").get_masterTableView()) == true)) {
                            alert("Please save or cancel Changes.");
                            return false;
                        }
                    }
                    if (sender.innerHTML == "Show Filter") {
                        $find("<%= rgAttachPoint.ClientID %>").get_masterTableView().showFilterItem();
                        sender.innerHTML = "Hide Filter";
                        $telerik.findElement($find("<%= rgAttachPoint.ClientID %>").get_element(), "lnkAttPointClearFilter").style.display = "";
                        rgAttachPoint_OnGridCreated($find("<%= rgAttachPoint.ClientID %>"), '');
                    }
                    else {
                        $find("<%= rgAttachPoint.ClientID %>").get_masterTableView().hideFilterItem();
                        sender.innerHTML = "Show Filter";
                        $telerik.findElement($find("<%= rgAttachPoint.ClientID %>").get_element(), "lnkAttPointClearFilter").style.display = "none";
                        ClearAttachPointFilter();
                    }
                    return false;
                }

                function lnkAttPointClearFilter_OnClientClick(sender, args) {
                    if ($find("<%= rgAttachPoint.ClientID %>").get_masterTableView().get_dataItems().length != 0) {
                        if (($find("<%= rgAttachPoint.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) || ($find("<%= rgAttachPoint.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgAttachPoint.ClientID %>").get_masterTableView()) == true)) {
                            alert("Please save or cancel Changes.");
                        }
                        else
                            ClearAttachPointFilter();
                    }
                    else
                        ClearAttachPointFilter();
                    return false;
                }

                function ClearAttachPointFilter() {
                    var rgAttachPoint = $find("<%= rgAttachPoint.ClientID %>");
                    var filterRow = $telerik.$(rgAttachPoint.get_element()).find(".rgFilterRow");
                    $telerik.findElement(filterRow[0], "rep_loc_code").value = "";
                    $telerik.findElement(filterRow[0], "description").value = "";
                    $telerik.findControl(filterRow[0], "rdpfilBilStartDate").clear();
                    $telerik.findControl(filterRow[0], "rdpfilBilEndDate").clear();
                    $telerik.findElement(filterRow[0], "amount").value = "";
                    $telerik.findElement(filterRow[0], "memo").value = "";

                    rgAttachPoint.get_masterTableView().get_filterExpressions().clear();
                    BindAttachPoint();
                    return false;
                }

                function imgAttachPointRefresh_OnClientClick(sender, args) {
                    if ($find("<%= rgAttachPoint.ClientID %>").get_masterTableView().get_dataItems().length != 0) {
                        if (($find("<%= rgAttachPoint.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) || ($find("<%= rgAttachPoint.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgAttachPoint.ClientID %>").get_masterTableView()) == true)) {
                            alert("Please save or cancel Changes.");
                        }
                        else
                            BindAttachPoint();
                    }
                    else
                        BindAttachPoint();
                    return false;
                }

                function BindAttachPoint() {
                    if ($find("<%= rgReinsAgree.ClientID %>").get_masterTableView().get_selectedItems().length != 0) {
                        $find("<%= ralpReinAdjust.ClientID %>").show("<%= tblReinsAdj.ClientID %>");
                        var Rag_Id = $find("<%= rgReinsAgree.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("rag_id");
                        var rgAttachPoint = $find("<%= rgAttachPoint.ClientID %>").get_masterTableView();
                        DeleteNegativeIndexItem($find("<%= rgAttachPoint.ClientID %>"));
                        PageMethods.GetAttachPoint(Rag_Id, rgAttachPoint.get_currentPageIndex(), rgAttachPoint.get_pageSize(),
                                            rgAttachPoint.get_filterExpressions().toString(), rgAttachPoint.get_sortExpressions().toString(), rgAttachPoint.get_filterExpressions().toList(),
                                            GetAttachPointSuccess, GetAttachPointFailure);
                        return false;
                    }
                }

                function GetAttachPointSuccess(result) {
                    var rgAttachPoint = $find("<%= rgAttachPoint.CLientID %>").get_masterTableView();
                    if (result.length > 0) {
                        if (result[0].ErrMsg == "SUCCESS") {
                            rgAttachPoint.set_virtualItemCount(result[0].RowCount);
                            rgAttachPoint.set_dataSource(result);
                            rgAttachPoint.clearSelectedItems();
                            rgAttachPoint.dataBind();
                            rgAttachPoint_OnGridCreated($find("<%= rgAttachPoint.ClientID %>"), '');
                            if (rgAttachPoint.get_selectedItems().length == 0)
                                rgAttachPoint.selectItem(rgAttachPoint.get_dataItems()[0].get_element());
                        }
                        else
                            alert(result[0].ErrMsg);
                    }
                    else {
                        BindEmptyAttachPoint();
                        $find("<%= ralpReinAdjust.ClientID %>").hide("<%= tblReinsAdj.ClientID %>");
                        return false;
                    }
                    $find("<%= ralpReinAdjust.ClientID %>").hide("<%= tblReinsAdj.ClientID %>");
                }

                function GetAttachPointFailure(result) {
                    $find("<%= ralpReinAdjust.ClientID %>").hide("<%= tblReinsAdj.ClientID %>");
                    alert(result.get_message());
                }

                function BindEmptyAttachPoint() {
                    var rgAttachPoint = $find("<%= rgAttachPoint.ClientID %>").get_masterTableView();
                    rgAttachPoint.clearSelectedItems();
                    rgAttachPoint.set_virtualItemCount(0);
                    rgAttachPoint.set_dataSource(new Array());
                    rgAttachPoint.dataBind();
                    rgAttachPoint_OnGridCreated($find("<%= rgAttachPoint.ClientID %>"), '');
                }

                function ibSaveChange_OnClientClick() {
                    var rgAttachPoint = $find("<%= rgAttachPoint.ClientID %>");
                    if (!rgAttachPoint.get_batchEditingManager().hasChanges(rgAttachPoint.get_masterTableView())) {
                        alert("No changes to save.");
                        return false;
                    }
                    else {
                        if (rgAttachPoint.get_batchEditingManager().hasChanges(rgAttachPoint.get_masterTableView()) == true) {
                            FormAttachPointXML();
                            PageMethods.InsUpdDelAttachPoint("<reins_adj>" + AttachPointXML + "</reins_adj>", InsUpdDelAttachPointSuccess, InsUpdDelAttachPointFailure);
                            return false;
                        }
                    }
                }

                function InsUpdDelAttachPointSuccess(result) {
                    if (result == "SUCCESS") {
                        ClearBatchEditingChanges($find("<%= rgAttachPoint.ClientID %>"));
                        BindAttachPoint();
                    }
                    else {
                        alert(result);
                    }
                }

                function InsUpdDelAttachPointFailure(result) {
                    alert(result.get_message());
                }

                function FormAttachPointXML() {
                    AttachPointXML = "";
                    var ReplaceSpecialChars = { "<": "~CHR(60)~", ">": "~CHR(62)~", "&": "~CHR(38)~", '"': "~CHR(34)~", "'": "~CHR(39)~" };
                    //Update Items
                    var rlbAttachPoint = $find("<%= rlbAttachPoint.ClientID %>");
                    var listBoxItemCount = rlbAttachPoint.get_items().get_count();
                    for (var listItemIndex = 0; listItemIndex < listBoxItemCount; listItemIndex++) {
                        var item = rlbAttachPoint.getItem(listItemIndex);
                        AppendAttachPointXML(item.get_value(), item.get_text().split("|")[0], item.get_text().split("|")[1], item.get_text().split("|")[2], item.get_text().split("|")[3].replace(",", ''), item.get_text().split("|")[4].replace(/<|>|&|"|'/g, function (match) { return ReplaceSpecialChars[match] }), 'UPDATE');
                    }
                    //Insert Items
                    var masterTableView = $find("<%= rgAttachPoint.ClientID %>").get_masterTableView();
                    var rgAttachPoint = $find("<%= rgAttachPoint.ClientID %>");
                    var dataItemCount = masterTableView.get_dataItems().length;
                    for (var ItemIndex = 0; ItemIndex < dataItemCount; ItemIndex++) {
                        var dataItem = masterTableView.get_dataItems()[ItemIndex];
                        if (dataItem.get_itemIndexHierarchical() < 0) {
                            var rep_loc_id, StartDate, EndDate, Amount, Memo;
                            var rep_loc_id_cell, StartDate_cell, EndDate_cell, Amount_cell, Memo_cell;
                            rep_loc_id_cell = dataItem.get_cell("rep_loc_id");
                            rep_loc_id = rgAttachPoint.get_batchEditingManager().getCellValue(rep_loc_id_cell);
                            StartDate_cell = dataItem.get_cell("bil_period_start_date");
                            StartDate = rgAttachPoint.get_batchEditingManager().getCellValue(StartDate_cell);
                            EndDate_cell = dataItem.get_cell("bil_period_end_date");
                            EndDate = rgAttachPoint.get_batchEditingManager().getCellValue(EndDate_cell);
                            Amount_cell = dataItem.get_cell("amount");
                            Amount = rgAttachPoint.get_batchEditingManager().getCellValue(Amount_cell).replace(",", '');
                            Memo_cell = dataItem.get_cell("memo");
                            Memo = rgAttachPoint.get_batchEditingManager().getCellValue(Memo_cell).replace(/<|>|&|"|'/g, function (match) { return ReplaceSpecialChars[match] });

                            AppendAttachPointXML("", rep_loc_id, StartDate, EndDate, Amount, Memo, 'INSERT');
                        }
                        else
                            break;
                    }
                }

                function AppendAttachPointXML(rapa_id, rep_loc_id, startdate, enddate, amount, memo, mode) {
                    if (startdate != "")
                        startdate = new Date(startdate).format("dd-MMM-yy");
                    if (enddate != "")
                        enddate = new Date(enddate).format("dd-MMM-yy");
                    AttachPointXML = AttachPointXML + "<reins_agr><rein_mode>" + mode + "</rein_mode>";
                    AttachPointXML = AttachPointXML + "<rapa_id>" + rapa_id + "</rapa_id>";
                    AttachPointXML = AttachPointXML + "<bill_period_start_date>" + startdate + "</bill_period_start_date>";
                    AttachPointXML = AttachPointXML + "<bill_period_end_date>" + enddate + "</bill_period_end_date>";
                    AttachPointXML = AttachPointXML + "<amount>" + amount + "</amount>";
                    AttachPointXML = AttachPointXML + "<memo>" + memo + "</memo>";
                    AttachPointXML = AttachPointXML + "<rep_loc_id>" + rep_loc_id + "</rep_loc_id>";
                    AttachPointXML = AttachPointXML + "<rag_id>" + $find("<%= rgReinsAgree.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("rag_id") + "</rag_id></reins_agr>";
                }

                function ibCancelChange_OnClientClick() {
                    var rgAttachPoint = $find("<%= rgAttachPoint.ClientID %>");
                    if (rgAttachPoint.get_batchEditingManager().hasChanges(rgAttachPoint.get_masterTableView()) == true) {
                        if (!confirm("There are unsaved changes. Are you sure you want to continue?")) {
                            return false;
                        }
                    }
                    ClearBatchEditingChanges(rgAttachPoint);
                    DeleteNegativeIndexItem(rgAttachPoint);
                    BindAttachPoint();
                    return false;
                }

                function ClearBatchEditingChanges(sender) {
                    $find("<%= rlbAttachPoint.ClientId %>").get_items().clear();
                    AttachPointXML = "";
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
                        }
                    }
                }

                function DeleteAttachPoint(sender) {
                    var rapa_id = sender.getAttribute("rapa_id");
                    var rep_loc_code = sender.getAttribute("rep_loc_code");
                    var rgAttachPoint = $find("<%= rgAttachPoint.ClientID %>");
                    if (confirm("Are you sure you want to delete the Group - " + rep_loc_code + "?")) {
                        if (rgAttachPoint.get_batchEditingManager().hasChanges(rgAttachPoint.get_masterTableView()) == false) {
                            AttachPointXML = "";
                            AppendAttachPointXML(rapa_id, '', '', '', '', '', 'DELETE');
                            PageMethods.InsUpdDelAttachPoint("<reins_adj>" + AttachPointXML + "</reins_adj>", InsUpdDelAttachPointSuccess, InsUpdDelAttachPointFailure);
                        }
                        else {
                            alert("Please save or cancel the changes");
                        }
                    }
                    return false;
                }                
            </script>
        </telerik:RadScriptBlock>
        <table id="tblReinsAdj" runat="server" width="100%" style="table-layout: fixed">
            <tr>
                <td>
                    <table>
                        <tr>
                            <td style="padding-left: 12px">
                                <asp:ImageButton ID="imgFind" runat="server" Height="20px" Width="20px" ImageUrl="~/Picture/FindImage.jpg"
                                    ToolTip="Search Group" OnClientClick="return rbFind_OnClientClick(this);" />
                            </td>
                            <td style="padding-left: 10px">
                                <asp:Label ID="lblGrpNum" runat="server" Text="Group Num "></asp:Label>
                            </td>
                            <td style="padding: 5px">
                                <uc:ucGroupForGrid ID="GroupForGrid" runat="server" />
                            </td>
                            <td style="padding-left: 30px">
                                <asp:Label ID="lblGrpName" runat="server" Text="Name"></asp:Label>
                            </td>
                            <td style="padding: 5px; width: 60%">
                                <telerik:RadTextBox ID="rtbGrpName" runat="server" ReadOnly="true" Width="90%" ClientEvents-OnKeyPress="RestrictEnterKey"
                                    onkeydown="PreventBackSpaceTemp(this, event);">
                                </telerik:RadTextBox>
                            </td>
                            <td valign="top">
                                <uc:ucSearchGroup ID="ucSearchGroup" runat="server" />
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
            <tr>
                <td>
                    <table runat="server" width="100%" style="table-layout: fixed">
                        <tr>
                            <td>
                                <telerik:RadGrid ID="rgReinsAgree" runat="server" AutoGenerateColumns="false" AllowSorting="true"
                                    AllowFilteringByColumn="true" AllowPaging="true" PagerStyle-AlwaysVisible="true"
                                    PageSize="50">
                                    <GroupingSettings CaseSensitive="false" />
                                    <ClientSettings>
                                        <ClientEvents OnGridCreated="rgReinsAgree_OnGridCreated" OnRowSelecting="rgReinsAgree_OnRowSelecting"
                                            OnRowDeselecting="rgReinsAgree_OnRowDeselecting" OnRowSelected="rgReinsAgree_OnRowSelected"
                                            OnCommand="rgReinsAgree_OnCommand" />
                                        <Scrolling AllowScroll="true" UseStaticHeaders="true" FrozenColumnsCount="4" />
                                        <Selecting AllowRowSelect="true" />
                                    </ClientSettings>
                                    <MasterTableView AllowMultiColumnSorting="true" CommandItemDisplay="Top" ClientDataKeyNames="description,carriername,eff_date,termi_date,rag_id">
                                        <CommandItemSettings ShowAddNewRecordButton="false" RefreshText="" />
                                        <CommandItemTemplate>
                                            <table width="100%">
                                                <tr>
                                                    <td style="width: 20px; white-space: nowrap">
                                                        <asp:Label ID="lblReinsAgree" runat="server" Text="Reinsurance Agreement" SkinID="NoBold"></asp:Label>
                                                    </td>
                                                    <td>
                                                    </td>
                                                    <td align="right" style="white-space: nowrap; width: 70px;">
                                                        <asp:LinkButton ID="lnkAgreeClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                            OnClientClick="return lnkAgreeClearFilter_OnClientClick(this);"></asp:LinkButton>
                                                    </td>
                                                    <td align="right" style="white-space: nowrap; width: 63px;">
                                                        <asp:LinkButton ID="lnkAgreeShowFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"
                                                            OnClientClick="return lnkAgreeShowFilter_OnClientClick(this);"></asp:LinkButton>
                                                    </td>
                                                    <td align="right" width="20px" style="white-space: nowrap;">
                                                        <asp:ImageButton ID="imgAggRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                            Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" OnClientClick="return imgAggRefresh_OnClientClick(this);" />
                                                    </td>
                                                </tr>
                                            </table>
                                        </CommandItemTemplate>
                                        <Columns>
                                            <telerik:GridDateTimeColumn DataField="incurred_effective_date" DataType="System.DateTime"
                                                FilterControlAltText="Filter incurred_effective_date column" HeaderText="Incurred Eff"
                                                SortExpression="incurred_effective_date" UniqueName="incurred_effective_date"
                                                CurrentFilterFunction="EqualTo" PickerType="None" FilterDateFormat="MM-dd-yyyy"
                                                AutoPostBackOnFilter="true" FilterControlWidth="75%" EnableTimeIndependentFiltering="true">
                                                <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="75px"
                                                    Wrap="false" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="75px" Wrap="false" />
                                            </telerik:GridDateTimeColumn>
                                            <telerik:GridDateTimeColumn DataField="incurred_term_date" DataType="System.DateTime"
                                                FilterControlAltText="Filter incurred_term_date column" HeaderText="Incurred Term"
                                                SortExpression="incurred_term_date" UniqueName="incurred_term_date" CurrentFilterFunction="EqualTo"
                                                PickerType="None" FilterDateFormat="MM-dd-yyyy" AutoPostBackOnFilter="true" FilterControlWidth="75%"
                                                EnableTimeIndependentFiltering="true">
                                                <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="75px"
                                                    Wrap="true" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="75px" Wrap="false" />
                                            </telerik:GridDateTimeColumn>
                                            <telerik:GridDateTimeColumn DataField="paid_effective_date" DataType="System.DateTime"
                                                FilterControlAltText="Filter paid_effective_date column" HeaderText="Paid Eff"
                                                SortExpression="paid_effective_date" UniqueName="paid_effective_date" CurrentFilterFunction="EqualTo"
                                                PickerType="None" FilterDateFormat="MM-dd-yyyy" AutoPostBackOnFilter="true" FilterControlWidth="75%"
                                                EnableTimeIndependentFiltering="true">
                                                <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="75px"
                                                    Wrap="false" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="75px" Wrap="false" />
                                            </telerik:GridDateTimeColumn>
                                            <telerik:GridDateTimeColumn DataField="paid_term_date" DataType="System.DateTime"
                                                FilterControlAltText="Filter paid_term_date column" HeaderText="Paid Term" SortExpression="paid_term_date"
                                                UniqueName="paid_term_date" CurrentFilterFunction="EqualTo" PickerType="None"
                                                FilterDateFormat="MM-dd-yyyy" AutoPostBackOnFilter="true" FilterControlWidth="75%"
                                                EnableTimeIndependentFiltering="true">
                                                <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="75px"
                                                    Wrap="false" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="75px" Wrap="false" />
                                            </telerik:GridDateTimeColumn>
                                            <telerik:GridBoundColumn DataField="description" HeaderText="Description" HeaderStyle-HorizontalAlign="Center"
                                                ItemStyle-HorizontalAlign="Left" HeaderStyle-Width="200px" ItemStyle-Width="200px"
                                                HeaderStyle-Wrap="false" HeaderStyle-VerticalAlign="Top" FilterControlAltText="Filter description column"
                                                HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top" AutoPostBackOnFilter="true"
                                                FilterControlWidth="80%" CurrentFilterFunction="StartsWith">
                                            </telerik:GridBoundColumn>
                                            <telerik:GridDateTimeColumn DataField="eff_date" DataType="System.DateTime" FilterControlAltText="Filter eff_date column"
                                                HeaderText="Eff Date" SortExpression="eff_date" UniqueName="eff_date" CurrentFilterFunction="EqualTo"
                                                PickerType="None" FilterDateFormat="MM-dd-yyyy" AutoPostBackOnFilter="true" FilterControlWidth="75%"
                                                EnableTimeIndependentFiltering="true">
                                                <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="75px"
                                                    Wrap="false" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="75px" Wrap="false" />
                                            </telerik:GridDateTimeColumn>
                                            <telerik:GridDateTimeColumn DataField="termi_date" DataType="System.DateTime" FilterControlAltText="Filter termi_date column"
                                                HeaderText="Term Date" SortExpression="termi_date" UniqueName="termi_date" CurrentFilterFunction="EqualTo"
                                                PickerType="None" FilterDateFormat="MM-dd-yyyy" AutoPostBackOnFilter="true" FilterControlWidth="75%"
                                                EnableTimeIndependentFiltering="true">
                                                <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="75px"
                                                    Wrap="false" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="75px" Wrap="false" />
                                            </telerik:GridDateTimeColumn>
                                            <telerik:GridBoundColumn DataField="policy_num" HeaderText="Policy Num" HeaderStyle-HorizontalAlign="Center"
                                                ItemStyle-HorizontalAlign="Right" HeaderStyle-Width="80px" ItemStyle-Width="80px"
                                                HeaderStyle-Wrap="false" HeaderStyle-VerticalAlign="Top" FilterControlAltText="Filter policy_num column"
                                                HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top" AutoPostBackOnFilter="true"
                                                FilterControlWidth="70%" CurrentFilterFunction="StartsWith">
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="carriername" HeaderText="Carrier Name" HeaderStyle-HorizontalAlign="Center"
                                                ItemStyle-HorizontalAlign="Left" HeaderStyle-Width="200px" ItemStyle-Width="200px"
                                                HeaderStyle-Wrap="false" HeaderStyle-VerticalAlign="Top" FilterControlAltText="Filter carriername column"
                                                HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top" AutoPostBackOnFilter="true"
                                                FilterControlWidth="80%" CurrentFilterFunction="StartsWith">
                                            </telerik:GridBoundColumn>
                                        </Columns>
                                    </MasterTableView>
                                </telerik:RadGrid>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
            <tr>
                <td>
                    <telerik:RadGrid ID="rgAttachPoint" runat="server" AllowPaging="true" PagerStyle-AlwaysVisible="true"
                        GroupPanelPosition="Top" ResolvedRenderMode="Classic" AllowFilteringByColumn="true"
                        PageSize="50" AllowSorting="true">
                        <ValidationSettings ValidationGroup="vgAttachPoint" />
                        <ClientSettings>
                            <Selecting AllowRowSelect="true" />
                            <Scrolling AllowScroll="true" UseStaticHeaders="true" FrozenColumnsCount="5" />
                            <ClientEvents OnCommand="rgAttachPoint_OnCommand" OnGridCreated="rgAttachPoint_OnGridCreated"
                                OnRowDataBound="rgAttachPoint_OnRowDataBound" OnBatchEditOpened="rgAttachPoint_OnBatchEditOpened"
                                OnBatchEditClosed="rgAttachPoint_OnBatchEditClosed" OnBatchEditCellValueChanged="rgAttachPoint_OnBatchEditCellValueChanged" />
                        </ClientSettings>
                        <MasterTableView AutoGenerateColumns="False" CommandItemDisplay="Top" ClientDataKeyNames="bil_period_start_date,bil_period_end_date,rep_loc_id,rapa_id,memo,description,amount,rag_id"
                            AllowMultiColumnSorting="true" EditMode="Batch">
                            <BatchEditingSettings EditType="Row" OpenEditingEvent="Click" />
                            <CommandItemTemplate>
                                <table id="tblEduCmdTemp" runat="server" width="100%">
                                    <tr>
                                        <td style="width: 20px">
                                            <asp:ImageButton ID="AttachAddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                ToolTip="Add Aggregate Attach Point" OnClientClick="return AttachAddNewRecordButton_OnClientClick(this);" />
                                        </td>
                                        <td style="white-space: nowrap; width: 160px;">
                                            <asp:LinkButton ID="InitInsertButton" runat="server" Text="Add Aggregate Attach Point"
                                                SkinID="NoBold" OnClientClick="return AttachAddNewRecordButton_OnClientClick(this);"></asp:LinkButton>
                                        </td>
                                        <td style="width: 20px; white-space: nowrap;">
                                            <asp:ImageButton ID="ibSaveChange" runat="server" ImageUrl="~/Picture/Save.gif" OnClientClick="return ibSaveChange_OnClientClick(this)"
                                                ToolTip="Save Changes" />
                                        </td>
                                        <td style="width: 80px; white-space: nowrap;">
                                            <asp:LinkButton ID="lbSaveChange" runat="server" Text="Save changes" OnClientClick="return ibSaveChange_OnClientClick(this)"
                                                ToolTip="Save Changes"></asp:LinkButton>
                                        </td>
                                        <td style="width: 20px; white-space: nowrap;">
                                            <asp:ImageButton ID="ibCancelChange" runat="server" ImageUrl="~/Picture/Cancel.gif"
                                                OnClientClick="return ibCancelChange_OnClientClick(this)" ToolTip="Cancel Changes" />
                                        </td>
                                        <td style="white-space: nowrap;">
                                            <asp:LinkButton ID="lbCancelChange" runat="server" Text="Cancel changes" OnClientClick="return ibCancelChange_OnClientClick(this)"
                                                ToolTip="Cancel Changes"></asp:LinkButton>
                                        </td>
                                        <td align="right" style="white-space: nowrap; width: 70px;">
                                            <asp:LinkButton ID="lnkAttPointClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                OnClientClick="return lnkAttPointClearFilter_OnClientClick(this);">
                                            </asp:LinkButton>
                                        </td>
                                        <td align="right" style="white-space: nowrap; width: 63px;">
                                            <asp:LinkButton ID="lnkAttPointShowFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"
                                                OnClientClick="return lnkAttPointShowFilter_OnClientClick(this);">
                                            </asp:LinkButton>
                                        </td>
                                        <td align="right" width="20px" style="white-space: nowrap;">
                                            <asp:ImageButton ID="imgAttachPointRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" OnClientClick="return imgAttachPointRefresh_OnClientClick(this);" />
                                        </td>
                                    </tr>
                                </table>
                            </CommandItemTemplate>
                            <Columns>
                                <telerik:GridBoundColumn DataField="rapa_id" DataType="System.Int32" FilterControlAltText="Filter rapa_id column"
                                    HeaderText="" SortExpression="RAPA_ID" UniqueName="rapa_id" Visible="false">
                                </telerik:GridBoundColumn>
                                <telerik:GridTemplateColumn DataField="rep_loc_code" HeaderText="Location" DataType="System.String"
                                    FilterControlAltText="Filter rep_loc_code column" SortExpression="rep_loc_code"
                                    UniqueName="rep_loc_code" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith"
                                    FilterControlWidth="80%">
                                    <EditItemTemplate>
                                        <telerik:RadComboBox ID="rcbRepLoc" runat="server" MarkFirstMatch="true" DataTextField="rep_loc_code"
                                            DataValueField="rep_loc_id" AllowCustomText="true" EnableLoadOnDemand="true"
                                            ChangeTextOnKeyBoardNavigation="true" HighlightTemplatedItems="true" Width="90%"
                                            OnClientItemsRequested="rcbRepLoc_OnClientItemsRequested" TabIndex="1" Filter="StartsWith"
                                            DropDownWidth="750px" OnClientKeyPressing="rcbRepLoc_OnClientKeyPressing" OnClientItemsRequesting="rcbRepLoc_OnClientItemsRequesting"
                                            OnClientDropDownClosed="rcbRepLoc_OnClientDropDownClosed">
                                            <WebServiceSettings Method="GetRepLoc" Path="ReinsAdjustments.aspx">
                                            </WebServiceSettings>
                                            <HeaderTemplate>
                                                <table id="tblhdrRepLoc" runat="server" width="720px">
                                                    <tr>
                                                        <td style="width: 170px" valign="top">
                                                            <asp:Label ID="lblHdrLocat" runat="server" Text="Location"></asp:Label>
                                                        </td>
                                                        <td style="width: 200px" valign="top">
                                                            <asp:Label ID="lblHdrDescrip" runat="server" Text="Description"></asp:Label>
                                                        </td>
                                                        <td style="width: 100px" valign="top">
                                                            <asp:Label ID="lblHdrGroup" runat="server" Text="Group"></asp:Label>
                                                        </td>
                                                        <td style="width: 250px" valign="top">
                                                            <asp:Label ID="lblHdrGrpName" runat="server" Text="Name"></asp:Label>
                                                        </td>
                                                    </tr>
                                                </table>
                                            </HeaderTemplate>
                                            <ClientItemTemplate>
                                                <table id="tblItemRepLoc" width="720px">
                                                    <tr>
                                                        <td style="width: 170px" valign="top">
                                                            #= Text #
                                                        </td>
                                                        <td style="width: 200px" valign="top">
                                                            #= Attributes.description #
                                                        </td>
                                                        <td style="width: 100px" valign="top">
                                                            #= Attributes.grp_num #
                                                        </td>
                                                        <td style="width: 250px" valign="top">
                                                            #= Attributes.name #
                                                        </td>
                                                    </tr>
                                                </table>
                                            </ClientItemTemplate>
                                        </telerik:RadComboBox>
                                        <asp:Label ID="lblManRepLoc" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvRepLoc" runat="server" ForeColor="Red" ControlToValidate="rcbRepLoc"
                                            ErrorMessage="Please select Location" Display="Dynamic" ValidationGroup="vgAttachPoint"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ClientItemTemplate>
                                    #= rep_loc_code #
                                    </ClientItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" VerticalAlign="Top" Width="90px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="90px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="rep_loc_id" HeaderText="" SortExpression="rep_loc_id"
                                    UniqueName="rep_loc_id">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbRepLocID" runat="server" Width="50px" ReadOnly="true">
                                        </telerik:RadTextBox>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblReLocID" runat="server" SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Width="0px" VerticalAlign="Top" HorizontalAlign="Center"></HeaderStyle>
                                    <ItemStyle HorizontalAlign="Center" Width="0px" VerticalAlign="Top" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="description" HeaderText="Description" DataType="System.String"
                                    FilterControlAltText="Filter description column" SortExpression="description"
                                    UniqueName="description" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith"
                                    FilterControlWidth="80%">
                                    <EditItemTemplate>
                                        <asp:Label ID="lblRepDescription" runat="server" SkinID="NoBold"></asp:Label>
                                    </EditItemTemplate>
                                    <ClientItemTemplate>
                                    #= description #
                                    </ClientItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" VerticalAlign="Top" Width="120px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="120px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="bil_period_start_date" DataType="System.DateTime"
                                    FilterControlAltText="Filter bil_period_start_date column" HeaderText="Bill Period Start Date"
                                    SortExpression="bil_period_start_date" UniqueName="bil_period_start_date" AutoPostBackOnFilter="true"
                                    FilterControlWidth="80%">
                                    <EditItemTemplate>
                                        <telerik:RadDatePicker ID="rdpBilStartDate" runat="server" MaxDate="01-01-3000" MinDate="01-01-1800"
                                            Width="100px">
                                            <DateInput ID="diBilStartDate" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                                                IncrementSettings-InterceptArrowKeys="false" IncrementSettings-InterceptMouseWheel="false"
                                                ClientEvents-OnKeyPress="RestrictEnterKey" ClientEvents-OnValueChanged="rdpBilStartDate_OnValueChanged"
                                                TabIndex="2" Style="text-align: left;">
                                            </DateInput>
                                        </telerik:RadDatePicker>
                                        <asp:Label ID="lblManBilStartDate" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvBilStartDate" runat="server" ControlToValidate="rdpBilStartDate"
                                            ErrorMessage="Please enter Bill Period<br>Start Date" ForeColor="Red" Display="Dynamic"
                                            ValidationGroup="vgAttachPoint"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ClientItemTemplate>
                                    #= bil_period_start_date #
                                    </ClientItemTemplate>
                                    <FilterTemplate>
                                        <telerik:RadDatePicker ID="rdpfilBilStartDate" runat="server" Width="110px" DateInput-DateFormat="MM-dd-yyyy"
                                            DatePopupButton-Visible="false">
                                            <DateInput ID="diFilBilStartDate" runat="server" ClientEvents-OnKeyPress="FilterRestrictEnterKey"
                                                ClientEvents-OnBlur="rdpfilBilStartDate_OnBlur">
                                            </DateInput>
                                        </telerik:RadDatePicker>
                                        <script type="text/javascript">
                                            function rdpfilBilStartDate_OnBlur(sender, args) {
                                                if (sender.get_value() != "") {
                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                    var date = sender.get_selectedDate().format("MM-dd-yyyy");
                                                    tableView.filter("bil_period_start_date", date, "EqualTo");
                                                }
                                            }
                                        </script>
                                    </FilterTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="100px"
                                        Wrap="true" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" Wrap="false" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="bil_period_end_date" DataType="System.DateTime"
                                    FilterControlAltText="Filter bil_period_end_date column" HeaderText="Bill Period End Date"
                                    SortExpression="bil_period_end_date" UniqueName="bil_period_end_date" AutoPostBackOnFilter="true"
                                    FilterControlWidth="80%">
                                    <EditItemTemplate>
                                        <telerik:RadDatePicker ID="rdpBilEndDate" runat="server" MaxDate="01-01-3000" MinDate="01-01-1800"
                                            Width="100px">
                                            <DateInput ID="diBilEndDate" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                                                IncrementSettings-InterceptArrowKeys="false" IncrementSettings-InterceptMouseWheel="false"
                                                ClientEvents-OnValueChanged="rdpBilEndDate_OnValueChanged" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                TabIndex="3" Style="text-align: left;">
                                            </DateInput>
                                        </telerik:RadDatePicker>
                                        <asp:Label ID="lblManBilEndDate" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvBilEndDate" runat="server" ControlToValidate="rdpBilEndDate"
                                            ErrorMessage="Please enter Bill Period End Date" ForeColor="Red" Display="Dynamic"
                                            Style="text-align: left;" ValidationGroup="vgAttachPoint"></asp:RequiredFieldValidator>
                                        <asp:CustomValidator ID="cvBilEndDate" runat="server" ClientValidationFunction="cvBilEndDate_ClientValidationFunction"
                                            ErrorMessage="End date should be greater<br/> than Start Date" ControlToValidate="rdpBilEndDate"
                                            Display="Dynamic" ForeColor="Red" ValidationGroup="vgAttachPoint"></asp:CustomValidator>
                                    </EditItemTemplate>
                                    <ClientItemTemplate>
                                    #= bil_period_end_date #
                                    </ClientItemTemplate>
                                    <FilterTemplate>
                                        <telerik:RadDatePicker ID="rdpfilBilEndDate" runat="server" Width="110px" DateInput-DateFormat="MM-dd-yyyy"
                                            DatePopupButton-Visible="false">
                                            <DateInput ID="diFilBilEndDate" runat="server" ClientEvents-OnKeyPress="FilterRestrictEnterKey"
                                                ClientEvents-OnBlur="rdpfilBilEndDate_OnBlur">
                                            </DateInput>
                                        </telerik:RadDatePicker>
                                        <script type="text/javascript">
                                            function rdpfilBilEndDate_OnBlur(sender, args) {
                                                if (sender.get_value() != "") {
                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                    var date = sender.get_selectedDate().format("MM-dd-yyyy");
                                                    tableView.filter("bil_period_end_date", date, "EqualTo");
                                                }
                                            }
                                        </script>
                                    </FilterTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="100px"
                                        Wrap="true" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="amount" DataType="System.Decimal" FilterControlAltText="Filter amount column"
                                    HeaderText="Amount" SortExpression="amount" UniqueName="amount" AutoPostBackOnFilter="true"
                                    CurrentFilterFunction="EqualTo" FilterControlWidth="80%">
                                    <EditItemTemplate>
                                        <telerik:RadNumericTextBox ID="rntAmount" runat="server" NumberFormat-DecimalDigits="2"
                                            onkeydown="PreventBackSpaceTemp(this, event);" IncrementSettings-InterceptArrowKeys="false"
                                            IncrementSettings-InterceptMouseWheel="false" ClientEvents-OnKeyPress="RestrictEnterKey"
                                            MaxLength="12" Width="80%" TabIndex="4" Style="text-align: right;">
                                        </telerik:RadNumericTextBox>
                                        <asp:Label ID="lblManAmt" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvAmount" runat="server" ControlToValidate="rntAmount"
                                            ErrorMessage="Please enter Amount" ForeColor="Red" Display="Dynamic" ValidationGroup="vgAttachPoint"
                                            Font-Bold="false"></asp:RequiredFieldValidator>
                                        <asp:RangeValidator ID="rvAmount" runat="server" MinimumValue="-99999999.99" MaximumValue="99999999.99"
                                            ControlToValidate="rntAmount" Display="Dynamic" ValidationGroup="vgAttachPoint"
                                            ForeColor="Red" Type="Currency" Text="Field must be of form 99G999G999D99" Font-Size="11px"></asp:RangeValidator>
                                    </EditItemTemplate>
                                    <ClientItemTemplate>
                                    #= amount #
                                    </ClientItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="70px" />
                                    <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="70px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="memo" FilterControlAltText="Filter memo column"
                                    HeaderText="Memo" SortExpression="memo" UniqueName="memo" AutoPostBackOnFilter="true"
                                    CurrentFilterFunction="StartsWith" FilterControlWidth="80%">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbMemo" runat="server" MaxLength="80" onkeydown="PreventBackSpaceTemp(this, event);"
                                            ClientEvents-OnKeyPress="RestrictEnterKey" Width="90%" TabIndex="5" Style="text-transform: uppercase;">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblManMemo" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                        <asp:RequiredFieldValidator ID="rfvMemo" runat="server" ControlToValidate="rtbMemo"
                                            Text="Please enter Memo" ErrorMessage="<br>Please enter Memo" ForeColor="Red"
                                            Display="Dynamic" ValidationGroup="vgAttachPoint" Font-Bold="false"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ClientItemTemplate>
                                    #= memo #
                                    </ClientItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="300px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="300px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" FilterControlAltText="Filter Delete column"
                                    UniqueName="Delete">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="20px" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="20px" />
                                </telerik:GridButtonColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                    <telerik:RadListBox ID="rlbAttachPoint" runat="server" Style="display: none;">
                    </telerik:RadListBox>
                </td>
            </tr>
            <tr>
                <td>
                    <asp:HiddenField ID="hfGroupId" runat="server" />
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
