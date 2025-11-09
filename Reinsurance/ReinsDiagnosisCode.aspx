<%@ Page Language="VB" AutoEventWireup="false" CodeFile="ReinsDiagnosisCode.aspx.vb"
    Inherits="Reinsurance_ReinsDiagnosisCode" %>

<%@ Register Src="~/Tools/ucHotKeys.ascx" TagName="ucHotKeys" TagPrefix="UC" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="fmReinsDiagnosisCode" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmReinsDiagnosisCode" runat="server" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
                </asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpReinsDiagnosisCodes" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="ramReinsDiagnosisCodes" runat="server">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblReinsDiagnosisCodes">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblReinsDiagnosisCodes" LoadingPanelID="ralpReinsDiagnosisCodes" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="rbSave">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblSelectedCurrRec" LoadingPanelID="ralpReinsDiagnosisCodes" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbReinsDiagnosisCodes" runat="server">
            <script type="text/javascript" language="javascript">
                var IsInsert = false;
                var Diagnosis_XML = "";

                function pageLoad() {
                    $(document).ready(function () { $("input").attr("autocomplete", "off"); });
                    BindDiagnosisCode();
                    $find("<%= rgReinsDiagnosisCodes.ClientID %>").get_masterTableView().hideFilterItem();
                    $telerik.findElement($find("<%= rgReinsDiagnosisCodes.ClientID %>").get_element(), "lnkDiagClearFilter").style.display = "none";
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

                function RestrictEnterKey(sender, args) {
                    if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13)) {
                        args.set_cancel(true);
                    }
                }


                document.oncontextmenu = function () {
                    return false;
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

                function OnClientKeyPressing(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        if (args.get_domEvent().keyCode == "9" || args.get_domEvent().keyCode == "13") {
                            sender.set_value(sender.get_highlightedItem().get_value());
                        }
                    }
                }

                function rgReinsDiagnosisCodes_OnCommand(sender, args) {
                    args.set_cancel(true);
                    if (args.get_commandName() == "Filter" || args.get_commandName() == "Sort") {
                        var rgReinsDiagnosisCodes = $find("<%= rgReinsDiagnosisCodes.ClientID %>");
                        if (rgReinsDiagnosisCodes.get_batchEditingManager().hasChanges(rgReinsDiagnosisCodes.get_masterTableView()) == true) {
                            alert("Please save or cancel the changes.");
                            args.set_cancel(true);
                        }
                        else {
                            BindDiagnosisCode();
                        }
                    }
                }

                function rgReinsDiagnosisCodes_OnGridCreated(sender, args) {
                    var decideHt;
                    if (typeof (window.innerWidth) == 'number') {
                        //Non-IE
                        browserWinHeight = window.innerHeight;
                        browserWinWidth = window.innerWidth;
                    } else if (document.documentElement && (document.documentElement.clientWidth || document.documentElement.clientHeight)) {
                        //IE 6+ in 'standards compliant mode'                   
                        browserWinHeight = document.documentElement.clientHeight;
                        browserWinWidth = document.documentElement.clientWidth;
                    } else if (document.body && (document.body.clientWidth || document.body.clientHeight)) {
                        //IE 4 compatible                  
                        browserWinHeight = document.body.clientHeight;
                        browserWinWidth = document.body.clientWidth;
                    }
                    var otherCtrolHt = 195;
                    var decidedHt = (browserWinHeight - otherCtrolHt);
                    if ($find("<%= rgReinsDiagnosisCodes.ClientID %>") != null) {
                        var scrollArea = sender.GridDataDiv;
                        var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                        if (scrollArea != null) {
                            if (decidedHt > dataHeight) {
                                scrollArea.style.height = dataHeight + 17 + "px";
                                $find("<%= rgReinsDiagnosisCodes.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                                $find("<%= rgReinsDiagnosisCodes.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                            }
                            else {
                                scrollArea.style.height = decidedHt + "px";
                                $find("<%= rgReinsDiagnosisCodes.ClientID %>").GridHeaderDiv.style.marginRight = "17px";
                                $find("<%= rgReinsDiagnosisCodes.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                            }
                        }
                    }
                    if ($find("<%= rgReinsDiagnosisCodes.ClientID%>").get_masterTableView().get_selectedItems().length > 0) {
                        scrollArea.scrollTop = $find("<%= rgReinsDiagnosisCodes.ClientID%>").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                    }
                }

                function rgReinsDiagnosisCodes_OnBatchEditOpened(sender, args) {
                    if (args.get_row().id.split("__")[1] <= -1) {
                        IsInsert = true;
                        if (args.get_columnUniqueName() == "icd_type") {
                            $telerik.findControl(args.get_row(), "rcbICDType").findItemByValue("ICD09").select();
                        }
                    }
                }

                function rgReinsDiagnosisCodes_OnBatchEditOpening(sender, args) {
                    var NewRecLength = $find("<%= rgReinsDiagnosisCodes.ClientID %>").get_masterTableView().get_dataItems().length;
                    var TotRec = NewRecLength - document.getElementById("<%= hfRowCount.ClientID %>").value;
                    if (args.get_row().id.split("__")[1] >= 0) {
                        IsInsert = false;
                        if (args.get_columnUniqueName() == "icd_type") {
                            $find("rgReinsDiagnosisCodes").clearSelectedItems();
                            $find("<%= rgReinsDiagnosisCodes.ClientID %>").get_masterTableView().get_dataItems()[parseInt(args.get_row().control.get_itemIndexHierarchical()) + parseInt(TotRec)].set_selected(true);
                        }
                    }
                }

                function AddNewRecordButton_OnClientClick() {
                    var rgReinsDiagnosisCodes = $find("<%= rgReinsDiagnosisCodes.ClientID %>");
                    var lnkDiagShowFilter = $telerik.findElement($find("<%= rgReinsDiagnosisCodes.ClientID %>").get_element(), "lnkDiagShowFilter");
                    if (lnkDiagShowFilter.innerHTML == "Hide Filter") {
                        alert("Please Hide Filter");
                        return false;
                    }
                    else {
                        IsInsert = true;
                        rgReinsDiagnosisCodes.get_batchEditingManager().addNewRecord(rgReinsDiagnosisCodes.get_masterTableView());
                        return false;
                    }
                }

                function imgCommCancelChanges_OnClientClick(sender, args) {
                    var rgReinsDiagnosisCodes = $find("<%= rgReinsDiagnosisCodes.ClientID %>");
                    if (rgReinsDiagnosisCodes.get_batchEditingManager().hasChanges(rgReinsDiagnosisCodes.get_masterTableView())) {
                        if (!confirm("There are Unsaved changes. Are you sure you want to continue?")) {
                            IsInsert = false;
                            return false;
                        }
                    }
                    ClearBatchEditingChanges($find("<%= rgReinsDiagnosisCodes.ClientID %>"));
                    DeleteNegativeIndexItem($find("<%= rgReinsDiagnosisCodes.ClientID %>"));
                    BindDiagnosisCode();
                    return false;
                }

                // F3 option Start
                function rtbRangeFrom_onkeydown(sender, args) {
                    var selIndex = $find("rgReinsDiagnosisCodes")._selectedIndexes;
                    var rgReinsDiagnosisCodes = $find("<%= rgReinsDiagnosisCodes.ClientID %>");
                    if (args.keyCode == '<%= Resources.ShortCutKeys.CopyField %>') {
                        if (IsInsert) {
                            if (selIndex >= 0) {                                     // Insert                            
                                $find(sender.id.replace("rtbRangeFrom", "rtbRangeFrom")).set_value($find("rgReinsDiagnosisCodes").get_masterTableView().getCellByColumnUniqueName($find("rgReinsDiagnosisCodes").get_masterTableView().get_selectedItems()[0], "dx_range_from").getElementsByTagName("span")[0].innerHTML);
                            }
                            else {
                                alert("No selected record to copy value from.");
                            }
                        }
                        else {
                            if (rgReinsDiagnosisCodes.get_masterTableView().get_selectedItems()[0].get_itemIndex() > 0) {
                                var rowIndex = Telerik.Web.UI.Grid.GetFirstParentByTagName(sender.parentNode, "tr").rowIndex;
                                var prevRangeFrom = rgReinsDiagnosisCodes.get_masterTableView().get_dataItems()[rowIndex - 2].findElement("lblRangeFrom");
                                $find(sender.id.replace("rtbRangeFrom", "rtbRangeFrom")).set_value(prevRangeFrom.innerText);
                            }
                            else {
                                alert("No selected record to copy value from.");
                            }
                        }
                        args.preventDefault();
                    }
                    PreventBackSpaceTemp(sender, args);
                }

                function rtbRangeTo_onkeydown(sender, args) {
                    var selIndex = $find("rgReinsDiagnosisCodes")._selectedIndexes;
                    var rgReinsDiagnosisCodes = $find("<%= rgReinsDiagnosisCodes.ClientID %>");
                    if (args.keyCode == '<%= Resources.ShortCutKeys.CopyField %>') {
                        if (IsInsert) {
                            if (selIndex >= 0) {                                    // Insert                               
                                $find(sender.id.replace("rtbRangeFrom", "rtbRangeFrom")).set_value($find("rgReinsDiagnosisCodes").get_masterTableView().getCellByColumnUniqueName($find("rgReinsDiagnosisCodes").get_masterTableView().get_selectedItems()[0], "dx_range_to").getElementsByTagName("span")[0].innerHTML);
                            }
                            else {
                                alert("No selected record to copy value from.");
                            }
                        }
                        else {
                            if ($find("<%= rgReinsDiagnosisCodes.ClientID%>").get_masterTableView().get_selectedItems()[0].get_itemIndex() > 0) {
                                var rowIndex = Telerik.Web.UI.Grid.GetFirstParentByTagName(sender.parentNode, "tr").rowIndex;
                                var prevRangeFrom = rgReinsDiagnosisCodes.get_masterTableView().get_dataItems()[rowIndex - 2].findElement("lblRangeTo");
                                $find(sender.id.replace("rtbRangeTo", "rtbRangeTo")).set_value(prevRangeFrom.innerText);
                            }
                            else {
                                alert("No selected record to copy value from.");
                            }
                        }
                        args.preventDefault();
                    }
                    PreventBackSpaceTemp(sender, args);
                }

                function rcbICDType_onkeydown(sender, args) {
                    if (IsInsert) {
                        var selIndex = $find("rgReinsDiagnosisCodes")._selectedIndexes;
                        var rgReinsDiagnosisCodes = $find("<%= rgReinsDiagnosisCodes.ClientID %>");
                        if (args.keyCode == '<%= Resources.ShortCutKeys.CopyField %>') {
                            if (selIndex >= 0) {                                    // Insert                                                               
                                $find(sender.id.replace("rcbICDType", "rcbICDType")).set_value($find("rgReinsDiagnosisCodes").get_masterTableView().getCellByColumnUniqueName($find("rgReinsDiagnosisCodes").get_masterTableView().get_selectedItems()[0], "icd_type").getElementsByTagName("span")[0].innerHTML.trim());
                            }
                            else {
                                alert("No selected record to copy value from.");
                            }
                            args.preventDefault();
                        }
                    }
                    PreventBackSpaceTemp(sender, args);
                }

                // F3 option End

                // F4 option - Copy All Column values in selected row

                function gridKeyDown(sender, args) {
                    if (IsInsert) {
                    }
                    else if (IsInsert == false) {
                        var rgReinsDiagnosisCodes = $find("<%= rgReinsDiagnosisCodes.ClientID %>");
                        rgReinsDiagnosisCodes.get_batchEditingManager()._tryClosedEdits;
                        if (!rgReinsDiagnosisCodes.get_batchEditingManager().get_currentlyEditedRow() && !rgReinsDiagnosisCodes.get_batchEditingManager().hasChanges($find("<%= rgReinsDiagnosisCodes.ClientID %>").get_masterTableView()) == true) {
                            if (args.keyCode == '<%= Resources.ShortCutKeys.CopyAllField %>') {
                                rgReinsDiagnosisCodes.get_masterTableView().fireCommand("InitInsert", "");
                                $telerik.findControl(document, "rcbICDType").set_text(rgReinsDiagnosisCodes.get_masterTableView().get_selectedItems()[0].getDataKeyValue("icd_type"));
                                $telerik.findControl(document, "rtbRangeFrom").set_value(rgReinsDiagnosisCodes.get_masterTableView().get_selectedItems()[0].getDataKeyValue("dx_range_from"));
                                $telerik.findControl(document, "rtbRangeTo").set_value(rgReinsDiagnosisCodes.get_masterTableView().get_selectedItems()[0].getDataKeyValue("dx_range_to"));
                                args.preventDefault();
                            }
                        }
                        else if ((args.keyCode == '<%= Resources.ShortCutKeys.CopyAllField %>') && (rgReinsDiagnosisCodes.get_batchEditingManager().hasChanges($find("<%= rgReinsDiagnosisCodes.ClientID %>").get_masterTableView()) == true)) {
                            var rgReinsDiagnosisCodes = $find("<%= rgReinsDiagnosisCodes.ClientID %>");
                            if (rgReinsDiagnosisCodes.get_batchEditingManager().hasChanges(rgReinsDiagnosisCodes.get_masterTableView())) {
                                alert("There are Unsaved Changes. Please save and continue.");
                                args.preventDefault;
                                return false;
                            }
                        }
                    }
                    return false;
                }

                // Right click open row in rgBilRecDetails-hide browser window
                //                document.oncontextmenu = function () {
                //                    return false;
                //                }

                function BindrgReinsDiagnosisCodesEmptyGrid() {
                    $find("<%= rgReinsDiagnosisCodes.ClientID %>").get_masterTableView().set_virtualItemCount(0);
                    $find("<%= rgReinsDiagnosisCodes.ClientID %>").get_masterTableView().set_dataSource(new Array());
                    $find("<%= rgReinsDiagnosisCodes.ClientID %>").get_masterTableView().dataBind();
                    $find("<%= rgReinsDiagnosisCodes.ClientID %>").GridDataDiv.style.height = "25px"
                }


                function BindDiagnosisCode() {
                    $find("<%=ralpReinsDiagnosisCodes.ClientID %>").show("<%=tblReinsDiagnosisCodes.ClientID %>");
                    var rgReinsDiagnosisCodes = $find("<%= rgReinsDiagnosisCodes.ClientID %>").get_masterTableView();
                    var DiagCodeGrid_HasChanges = $find("<%= rgReinsDiagnosisCodes.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgReinsDiagnosisCodes.ClientID %>").get_masterTableView());
                    if (rgReinsDiagnosisCodes.get_dataItems().length > 0) {
                        if (DiagCodeGrid_HasChanges == true) {
                            ClearBatchEditingChanges($find("<%= rgReinsDiagnosisCodes.ClientID %>"));
                            DeleteNegativeIndexItem($find("<%= rgReinsDiagnosisCodes.ClientID %>"));
                        }
                        PageMethods.BindDiagnosisCode(rgReinsDiagnosisCodes.get_sortExpressions().toString(), rgReinsDiagnosisCodes.get_filterExpressions().toList(), BindDiagnosisCodeSuccess, BindDiagnosisCodeFailure);
                        return false;
                    }
                    else {
                        $find("<%=ralpReinsDiagnosisCodes.ClientID %>").hide("<%=tblReinsDiagnosisCodes.ClientID %>");
                        BindrgReinsDiagnosisCodesEmptyGrid();

                    }
                    return false;
                }

                function BindDiagnosisCodeSuccess(DiagnosisCodeList) {
                    var rgReinsDiagnosisCodes = $find("<%= rgReinsDiagnosisCodes.ClientID%>").get_masterTableView();
                    if (DiagnosisCodeList.length > 0) {
                        if (DiagnosisCodeList[0].ErrMsg == "SUCCESS") {
                            document.getElementById("<%= hfRowCount.ClientID %>").value = DiagnosisCodeList[0].RowCount;
                            rgReinsDiagnosisCodes.set_dataSource(DiagnosisCodeList);
                            rgReinsDiagnosisCodes.dataBind();
                            rgReinsDiagnosisCodes_OnGridCreated($find("<%= rgReinsDiagnosisCodes.ClientID %>"), '');
                            rgReinsDiagnosisCodes.get_dataItems()[0].set_selected(true);
                        }
                        else {
                            alert(DiagnosisCodeList[0].ErrMsg);
                        }
                    }
                    else {
                        BindrgReinsDiagnosisCodesEmptyGrid();
                    }
                    $find("<%=ralpReinsDiagnosisCodes.ClientID %>").hide("<%=tblReinsDiagnosisCodes.ClientID %>");
                }

                function BindDiagnosisCodeFailure(AggreegateList) {
                    $find("<%=ralpReinsDiagnosisCodes.ClientID %>").hide("<%=tblReinsDiagnosisCodes.ClientID %>");
                    alert(DiagnosisCodeList.get_message());
                }

                function lnkDiagShowFilter_OnClientClick(sender) {
                    if (sender.innerHTML == "Show Filter") {
                        $find("<%= rgReinsDiagnosisCodes.ClientID %>").get_masterTableView().showFilterItem();
                        sender.innerHTML = "Hide Filter";
                        $telerik.findElement($find("<%= rgReinsDiagnosisCodes.ClientID %>").get_element(), "lnkDiagClearFilter").style.display = "";
                        rgReinsDiagnosisCodes_OnGridCreated($find("<%= rgReinsDiagnosisCodes.ClientID %>"), '');
                    }
                    else {
                        $find("<%= rgReinsDiagnosisCodes.ClientID %>").get_masterTableView().hideFilterItem();
                        sender.innerHTML = "Show Filter";
                        $telerik.findElement($find("<%= rgReinsDiagnosisCodes.ClientID %>").get_element(), "lnkDiagClearFilter").style.display = "none";
                        ClearFilter();
                    }
                    return false;
                }

                function lnkDiagClearFilter_OnClientClick(sender) {
                    ClearFilter();
                    return false;
                }

                function ClearFilter() {
                    var rgReinsDiagnosisCodes = $find("<%= rgReinsDiagnosisCodes.ClientID %>");
                    var filterRow = $telerik.$(rgReinsDiagnosisCodes.get_element()).find(".rgFilterRow");
                    rgReinsDiagnosisCodes.get_masterTableView().get_filterExpressions().clear();
                    var dx_range_from = $telerik.findElement(filterRow[0], "dx_range_from").value = "";
                    var dx_range_to = $telerik.findElement(filterRow[0], "dx_range_to").value = "";
                    var rcbFICDType = $telerik.findControl(filterRow[0], "rcbFICDType");
                    if (rcbFICDType.get_value() != "All") {
                        rcbFICDType.findItemByValue("All").select();
                    }
                    BindDiagnosisCode();
                }

                function imgRefresh_OnClientClick(sender) {
                    BindDiagnosisCode();
                    return false;
                }


                function rgReinsDiagnosisCodes_OnBatchEditCellValueChanged(sender, args) {
                    if (sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1].getDataKeyValue("uw_reins_id") != null) {
                        if (args.get_columnUniqueName() == "dx_range_to" || args.get_columnUniqueName() == "dx_range_from" || args.get_columnUniqueName() == "icd_type") {
                            var dataItem = sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1];
                            var old_uw_reins_id = dataItem.getDataKeyValue("uw_reins_id");
                            var old_dx_range_to = dataItem.getDataKeyValue("dx_range_to");
                            var old_dx_range_from = dataItem.getDataKeyValue("dx_range_from");
                            var old_icd_type = dataItem.getDataKeyValue("icd_type");

                            if (args.get_columnUniqueName() == "dx_range_to") {
                                var dx_range_to = args.get_editorValue();
                                var dx_range_from = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "dx_range_from"));
                                var icd_type = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "icd_type"));
                            }
                            else if (args.get_columnUniqueName() == "dx_range_from") {
                                var dx_range_to = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "dx_range_to"));
                                var dx_range_from = args.get_editorValue();
                                var icd_type = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "icd_type"));
                            }
                            else {
                                var icd_type = args.get_editorValue();
                                var dx_range_to = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "dx_range_to"));
                                var dx_range_from = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "dx_range_from"));
                            }

                            var rlbDiagnosisCode = $find("<%= rlbDiagnosisCode.ClientID %>");
                            var uw_reins_id = dataItem.getDataKeyValue("uw_reins_id");
                            var matchItem = rlbDiagnosisCode.findItemByValue(old_uw_reins_id);

                            if (matchItem == null) {
                                var item = new Telerik.Web.UI.RadListBoxItem();
                                item.set_text(dx_range_from + "|" + dx_range_to + "|" + icd_type);
                                item.set_value(old_uw_reins_id);
                                rlbDiagnosisCode.trackChanges();
                                rlbDiagnosisCode.get_items().add(item);
                                rlbDiagnosisCode.commitChanges();
                            }
                            else {
                                if (dx_range_to != old_dx_range_to || dx_range_from != old_dx_range_from || icd_type != old_icd_type) {
                                    matchItem.set_text(dx_range_from + "|" + dx_range_to + "|" + icd_type);
                                }
                                else {
                                    rlbDiagnosisCode.trackChanges();
                                    rlbDiagnosisCode.get_items().remove(matchItem);
                                    rlbDiagnosisCode.commitChanges();
                                }
                            }
                        }
                    }
                }

                function imgSaveCommChanges_Click(sender, args) {
                    var rgReinsDiagnosisCodes = $find("<%= rgReinsDiagnosisCodes.ClientID %>");
                    if (!rgReinsDiagnosisCodes.get_batchEditingManager().hasChanges(rgReinsDiagnosisCodes.get_masterTableView())) {
                        alert("No Changes to save");
                        return false;
                    }
                    else {
                        $find("<%=ralpReinsDiagnosisCodes.ClientID %>").show("<%=tblReinsDiagnosisCodes.ClientID %>");
                        FormReinsDiagXML();
                        PageMethods.InsUptDelDiagCode("<del_diag>" + Diagnosis_XML + "</del_diag>", InsUptDelDiagCodeSuccess, InsUptDelDiagCodeFailure);
                        return false;
                    }
                }

                function FormReinsDiagXML() {
                    Diagnosis_XML = "";
                    var ReplaceSpecialChars = { "<": "~CHR(60)~", ">": "~CHR(62)~", "&": "~CHR(38)~", '"': "~CHR(34)~", "'": "~CHR(39)~" };
                    //update items
                    var rlbDiagnosisCode = $find("<%=rlbDiagnosisCode.ClientID %>");
                    var ListBoxItemCount = rlbDiagnosisCode.get_items().get_count();
                    if (ListBoxItemCount > 0) {
                        for (var ListItemIndex = 0; ListItemIndex < ListBoxItemCount; ListItemIndex++) {
                            var item = rlbDiagnosisCode.getItem(ListItemIndex);
                            AppendReinsDiagXML(item.get_value(), item.get_text().split("|")[0], item.get_text().split("|")[1], item.get_text().split("|")[2], "UPDATE");
                        }
                    }
                    var masterTableView = $find("<%= rgReinsDiagnosisCodes.ClientID %>").get_masterTableView();
                    var rgReinsDiagnosisCodes = $find("<%= rgReinsDiagnosisCodes.ClientID %>");
                    var dataItemCount = masterTableView.get_dataItems().length;
                    for (var ItemIndex = 0; ItemIndex < dataItemCount; ItemIndex++) {
                        var dataItem = masterTableView.get_dataItems()[ItemIndex];
                        if (dataItem.get_itemIndexHierarchical() < 0) {
                            var uw_reins_id, dx_range_to, dx_range_from, icd_type;
                            uw_reins_id = rgReinsDiagnosisCodes.get_batchEditingManager().getCellValue(dataItem.get_cell("uw_reins_id"));
                            dx_range_to = rgReinsDiagnosisCodes.get_batchEditingManager().getCellValue(dataItem.get_cell("dx_range_to"));
                            dx_range_from = rgReinsDiagnosisCodes.get_batchEditingManager().getCellValue(dataItem.get_cell("dx_range_from"));
                            icd_type = rgReinsDiagnosisCodes.get_batchEditingManager().getCellValue(dataItem.get_cell("icd_type"));
                            AppendReinsDiagXML("", dx_range_from, dx_range_to, icd_type, "INSERT");
                        }
                    }
                }

                function AppendReinsDiagXML(uw_reins_id, dx_range_from, dx_range_to, icd_type, dia_mode) {
                    Diagnosis_XML = Diagnosis_XML + "<Dia_Code><uw_reins_id>" + uw_reins_id + "</uw_reins_id>";
                    Diagnosis_XML = Diagnosis_XML + "<dx_range_from>" + dx_range_from + "</dx_range_from>";
                    Diagnosis_XML = Diagnosis_XML + "<dx_range_to>" + dx_range_to + "</dx_range_to>";
                    Diagnosis_XML = Diagnosis_XML + "<icd_type>" + icd_type + "</icd_type>";
                    Diagnosis_XML = Diagnosis_XML + "<dia_mode>" + dia_mode + "</dia_mode></Dia_Code>";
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

                function ClearBatchEditingChanges(sender) {
                    $find("<%=rlbDiagnosisCode .ClientID%>").get_items().clear();
                    sender.get_batchEditingManager()._changes = {};
                    $('#' + sender.get_id() + ' td.rgBatchChanged').removeClass('rgBatchChanged')
                    sender.repaint();
                    return false;
                }

                function InsUptDelDiagCodeSuccess(returnvalue) {
                    var rgReinsDiagnosisCodes = $find("<%= rgReinsDiagnosisCodes.ClientID%>").get_masterTableView();
                    if (returnvalue.length > 0) {
                        if (returnvalue.split("|")[0] == "SUCCESS") {
                            document.getElementById("<%=hfreinsID.ClientID %>").value = returnvalue.split("|")[2];
                            BindDiagnosisCode();
                        }
                        else {
                            alert(returnvalue[0].ErrMsg);
                        }
                    }
                    else {
                        BindrgReinsDiagnosisCodesEmptyGrid();
                    }
                    rgReinsDiagnosisCodes_OnGridCreated($find("<%= rgReinsDiagnosisCodes.ClientID %>"), '');
                    $find("<%=ralpReinsDiagnosisCodes.ClientID %>").hide("<%=tblReinsDiagnosisCodes.ClientID %>");
                }

                function InsUptDelDiagCodeFailure(returnvalue) {
                    $find("<%=ralpReinsDiagnosisCodes.ClientID %>").hide("<%=tblReinsDiagnosisCodes.ClientID %>");
                    alert(returnvalue.get_message());
                }

                function rgReinsDiagnosisCodes_OnRowDataBound(sender, args) {
                    if (document.getElementById("<%=hfreinsID.ClientID %>").value == args.get_dataItem()["uw_reins_id"]) {
                        sender.get_masterTableView().selectItem(args.get_item().get_element());
                    }

                    var lblRangeFrom = args.get_item().findElement("lblRangeFrom")
                    if (args.get_dataItem()["dx_range_from"] != null) {
                        lblRangeFrom.innerHTML = args.get_dataItem()["dx_range_from"];
                    }
                    var lblRangeTo = args.get_item().findElement("lblRangeTo")
                    if (args.get_dataItem()["dx_range_to"] != null) {
                        lblRangeTo.innerHTML = args.get_dataItem()["dx_range_to"];
                    }

                    if (args.get_item().findElement("Delete") != null) {
                        args.get_item().findElement("Delete").setAttribute("uw_reins_id", args.get_dataItem()["uw_reins_id"]);
                        args.get_item().findElement("Delete").setAttribute("icd_type", args.get_dataItem()["icd_type"]);
                        args.get_item().findElement("Delete").setAttribute("onclick", "javascript:return DeleteDiagnosis(this);");
                    }
                }

                function DeleteDiagnosis(sender) {
                    var uw_reins_id = sender.getAttribute("uw_reins_id");
                    var icd_type = sender.getAttribute("icd_type");
                    var rgReinsDiagnosisCodes = $find("<%= rgReinsDiagnosisCodes.ClientID %>");
                    if (confirm("Are you sure you want to delete the Diagnosis Code - " + icd_type + "?")) {
                        var rgReinsDiagnosisCodes = $find("<%= rgReinsDiagnosisCodes.ClientID %>");
                        if (rgReinsDiagnosisCodes.get_batchEditingManager().hasChanges(rgReinsDiagnosisCodes.get_masterTableView()) == false) {
                            Diagnosis_XML = "";
                            AppendReinsDiagXML(uw_reins_id, '', '', '', 'DELETE');
                            PageMethods.InsUptDelDiagCode("<del_diag>" + Diagnosis_XML + "</del_diag>", InsUptDelDiagCodeSuccess, InsUptDelDiagCodeFailure);
                        }
                        else {
                            alert("Please save or cancel the changes");
                        }
                    }
                    return false;
                }

                function alertMessage(sender, args) {
                    var rgReinsDiagnosisCodes = $find("<%= rgReinsDiagnosisCodes.ClientID %>");
                    if (rgReinsDiagnosisCodes.get_batchEditingManager().hasChanges(rgReinsDiagnosisCodes.get_masterTableView()) == true) {
                        alert("Please save or cancel the changes.");
                        return false;
                    }
                }

                function imgHotKeys_OnMouseOver(sender, args) {
                    var radToolTip = $find("ucHotKeys" + "_rtHotKey");
                    radToolTip.show();
                    $telerik.findControl(document, "rtHotKey").set_targetControlID(sender.id);
                    ShowHideHotKeys('N', 'Y', 'Y', 'N', 'N', 'N', 'N');
                }

              

            </script>
        </telerik:RadScriptBlock>
        <table id="tblReinsDiagnosisCodes" runat="server" style="table-layout: fixed">
            <tr>
                <td>
                    <telerik:RadGrid ID="rgReinsDiagnosisCodes" runat="server" CellSpacing="0" GridLines="None"
                        AllowFilteringByColumn="true" PageSize="500" onkeyDown="gridKeyDown(this, event);"
                        Width="570px" HeaderStyle-Font-Bold="true" AllowSorting="true">
                        <ValidationSettings ValidationGroup="VgReinsDiagnosisCodes" />
                        <ClientSettings>
                            <Selecting AllowRowSelect="true" />
                            <ClientEvents OnGridCreated="rgReinsDiagnosisCodes_OnGridCreated" OnBatchEditOpened="rgReinsDiagnosisCodes_OnBatchEditOpened"
                                OnCommand="rgReinsDiagnosisCodes_OnCommand" OnBatchEditOpening="rgReinsDiagnosisCodes_OnBatchEditOpening"
                                OnBatchEditCellValueChanged="rgReinsDiagnosisCodes_OnBatchEditCellValueChanged"
                                OnRowDataBound="rgReinsDiagnosisCodes_OnRowDataBound" />
                            <Scrolling AllowScroll="true" UseStaticHeaders="true" SaveScrollPosition="true" />
                        </ClientSettings>
                        <MasterTableView AutoGenerateColumns="False" InsertItemDisplay="Top" AllowMultiColumnSorting="true"
                            CommandItemDisplay="Top" ClientDataKeyNames="uw_reins_id,dx_range_to,dx_range_from,icd_type"
                            EditMode="Batch">
                            <BatchEditingSettings EditType="Row" OpenEditingEvent="Click" />
                            <CommandItemSettings AddNewRecordText="Add Reinsurance Diagnosis Code" />
                            <CommandItemTemplate>
                                <table id="tblDiagItmTmplte" runat="server" width="100%">
                                    <tr>
                                        <td style="width: 20px">
                                            <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                ToolTip="Add Reinsurance Diagnosis Code" CommandName="InitInsert" OnClientClick="return AddNewRecordButton_OnClientClick(this);" />
                                        </td>
                                        <td style="white-space: nowrap; width: 110px">
                                            <asp:LinkButton ID="lnkDiagCmdItmTxt" CommandName="InitInsert" runat="server" Text="Add Diagnosis Code"
                                                OnClientClick="return AddNewRecordButton_OnClientClick(this);" SkinID="NoBold"></asp:LinkButton>
                                        </td>
                                        <td valign="top" style="width: 20px; white-space: nowrap;">
                                            <asp:ImageButton ID="imgSaveCommChanges" runat="server" ImageUrl="~/Picture/Save.gif"
                                                ToolTip="Save changes" OnClientClick="return imgSaveCommChanges_Click(this);" />
                                        </td>
                                        <td style="white-space: nowrap; width: 75px" valign="top">
                                            <asp:LinkButton ID="lbSaveCommChanges" runat="server" Text="Save changes" OnClientClick="return imgSaveCommChanges_Click(this);"></asp:LinkButton>
                                        </td>
                                        <td style="white-space: nowrap; width: 20px" valign="top">
                                            <asp:ImageButton ID="imgCommCancelChanges" runat="server" ImageUrl="~/Picture/Cancel.gif"
                                                OnClientClick="return imgCommCancelChanges_OnClientClick(this);" ToolTip="Cancel changes" />
                                        </td>
                                        <td style="white-space: nowrap;" valign="top">
                                            <asp:LinkButton ID="lbCancelChanges" runat="server" Text="Cancel changes" OnClientClick="return imgCommCancelChanges_OnClientClick(this);"></asp:LinkButton>
                                        </td>
                                        <td align="right" style="white-space: nowrap; width: 70px">
                                            <asp:LinkButton ID="lnkDiagClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                OnClientClick="return lnkDiagClearFilter_OnClientClick(this);">
                                            </asp:LinkButton>
                                        </td>
                                        <td align="right" style="white-space: nowrap; width: 63px;">
                                            <asp:LinkButton ID="lnkDiagShowFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"
                                                OnClientClick="return lnkDiagShowFilter_OnClientClick(this);">
                                            </asp:LinkButton>
                                        </td>
                                        <td align="right" style="white-space: nowrap; width: 25px">
                                            <asp:ImageButton ID="imgHotKeys" runat="server" OnClientClick="return false" OnMouseOver="return imgHotKeys_OnMouseOver(this);"
                                                ImageUrl="~/Picture/HotKeys.png" Height="18px" Width="18px" />
                                        </td>
                                        <td align="right" width="20px" style="white-space: nowrap;">
                                            <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" OnClientClick="return imgRefresh_OnClientClick(this);" />
                                        </td>
                                    </tr>
                                </table>
                            </CommandItemTemplate>
                            <Columns>
                                <telerik:GridTemplateColumn DataField="icd_type" DataType="System.String" HeaderText="Icd Type"
                                    AutoPostBackOnFilter="true" SortExpression="icd_type" UniqueName="icd_type" FilterControlWidth="60%">
                                    <InsertItemTemplate>
                                        <telerik:RadComboBox ID="rcbICDType" runat="server" MarkFirstMatch="true" DataTextField="icd_type"
                                            DataValueField="icd_type" Width="80px" OnClientKeyPressing="OnClientKeyPressing"
                                            AutoPostBack="false" Filter="StartsWith" ChangeTextOnKeyBoardNavigation="true"
                                            onkeydown="rcbICDType_onkeydown(this, event);" TabIndex="1">
                                            <Items>
                                                <telerik:RadComboBoxItem Text="ICD09" Value="ICD09" Selected="true" />
                                                <telerik:RadComboBoxItem Text="ICD10" Value="ICD10" />
                                            </Items>
                                        </telerik:RadComboBox>
                                        <asp:Label ID="lblrfICDType" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                        <asp:RequiredFieldValidator ID="rfvICDType" runat="server" ControlToValidate="rcbICDType"
                                            Display="Dynamic" ErrorMessage="Please select ICD Type" ForeColor="Red" ValidationGroup="VgReinsDiagnosisCodes"></asp:RequiredFieldValidator>
                                    </InsertItemTemplate>
                                    <EditItemTemplate>
                                        <asp:Label ID="lblEdICDType" runat="server" Text='<%# Bind("icd_type") %>' SkinID="NoBold"></asp:Label>
                                    </EditItemTemplate>
                                    <ClientItemTemplate>
                                      #= icd_type # 
                                    </ClientItemTemplate>
                                    <FilterTemplate>
                                        <telerik:RadComboBox ID="rcbFICDType" runat="server" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("icd_type").CurrentFilterValue %>'
                                            OnClientSelectedIndexChanged="FilterICDTypeIndexChanged" Width="80px" MarkFirstMatch="true"
                                            Filter="StartsWith" ChangeTextOnKeyBoardNavigation="true" OnClientKeyPressing="OnClientKeyPressing">
                                            <Items>
                                                <telerik:RadComboBoxItem Text="All" Value="All" />
                                                <telerik:RadComboBoxItem Text="ICD09" Value="ICD09" />
                                                <telerik:RadComboBoxItem Text="ICD10" Value="ICD10" />
                                            </Items>
                                        </telerik:RadComboBox>
                                        <telerik:RadScriptBlock ID="rsbAddType" runat="server">
                                            <script type="text/javascript">
                                                function FilterICDTypeIndexChanged(sender, args) {
                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                    if (args.get_item().get_value() == "All")
                                                        tableView.filter("icd_type", args.get_item().get_value(), "NoFilter");
                                                    else
                                                        tableView.filter("icd_type", args.get_item().get_value(), "EqualTo");
                                                }
                                            </script>
                                        </telerik:RadScriptBlock>
                                    </FilterTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="20px" Wrap="false" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="20px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="dx_range_from" FilterControlAltText="Filter dx_range_from column"
                                    AutoPostBackOnFilter="true" HeaderText="Code From" SortExpression="dx_range_from"
                                    UniqueName="dx_range_from" FilterControlWidth="80%" CurrentFilterFunction="StartsWith">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbRangeFrom" runat="server" MaxLength="10" TabIndex="2"
                                            Style="text-transform: uppercase;" Width="85%" Text='<%# Bind("dx_range_from") %>'
                                            onkeydown="return rtbRangeFrom_onkeydown(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblrfRangeFrom" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                        <asp:RequiredFieldValidator ID="rfvRangeFrom" runat="server" ControlToValidate="rtbRangeFrom"
                                            Display="Dynamic" ErrorMessage="Please enter Code From" ForeColor="Red" ValidationGroup="VgReinsDiagnosisCodes"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblRangeFrom" runat="server" SkinID="custom" Style="text-transform: uppercase"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="False" Width="20px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="False" Width="20px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="dx_range_to" FilterControlAltText="Filter dx_range_to column"
                                    AutoPostBackOnFilter="true" HeaderText="Code To" SortExpression="dx_range_to"
                                    UniqueName="dx_range_to" FilterControlWidth="80%" CurrentFilterFunction="StartsWith">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbRangeTo" runat="server" MaxLength="10" TabIndex="3" Width="85%"
                                            Style="text-transform: uppercase;" Text='<%# Bind("dx_range_to") %>' onkeydown="return rtbRangeTo_onkeydown(this, event);"
                                            ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblrfRangeTo" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                        <asp:RequiredFieldValidator ID="rfvRangeTo" runat="server" ControlToValidate="rtbRangeTo"
                                            Display="Dynamic" ErrorMessage="Please enter Code To" ForeColor="Red" ValidationGroup="VgReinsDiagnosisCodes"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblRangeTo" runat="server" SkinID="custom" Style="text-transform: uppercase"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="False" Width="20px" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="False" Width="20px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" UniqueName="Delete">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="False" Width="5px" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="5px" />
                                </telerik:GridButtonColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                    <telerik:RadListBox ID="rlbDiagnosisCode" runat="server" Style="display: none;">
                    </telerik:RadListBox>
                </td>
            </tr>
            <tr>
                <td>
                    <asp:HiddenField ID="hfRowCount" runat="server" />
                    <asp:HiddenField ID="hfreinsID" runat="server" />
                    <UC:ucHotKeys ID="ucHotKeys" runat="server" />
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
