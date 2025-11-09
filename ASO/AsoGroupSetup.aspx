<%@ Page Language="VB" AutoEventWireup="false" CodeFile="AsoGroupSetup.aspx.vb"
    Inherits="ASO_AsoGroupSetup" %>

<%@ Register Src="~/Tools/ucSearchGroup.ascx" TagName="ucSearchGroup" TagPrefix="UC" %>
<%@ Register Src="~/Tools/ucGroupForGrid.ascx" TagPrefix="UC" TagName="ucGroupForGrid" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
    <style type="text/css">
        .SmallCheckbox input
        {
            width: 18px;
            height: 12px;
        }
    </style>
</head>
<body>
    <form id="frmAsoGroupSetup" runat="server">
    <telerik:RadScriptManager ID="rsmAsoSetupGrooup" runat="server" EnablePageMethods="true">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
            </asp:ScriptReference>
        </Scripts>
    </telerik:RadScriptManager>
    <telerik:RadAjaxLoadingPanel ID="ralpAsoGroupSetup" runat="server">
    </telerik:RadAjaxLoadingPanel>
    <div>
        <telerik:RadScriptBlock ID="rsbAsoGroupSetup" runat="server">
            <script type="text/javascript" language="javascript">
                var browserWinHeight;
                var alertFlag = "YES";
                var PayServiceXML;
                var AsoServiceXML;
                var ScheduleXML;
                var PayLeftClick = "N";
                var AsoLeftClick = "N";
                var alertRecipientFlag = "N";

                function pageLoad() {
                    $find("<%= rgPayCycle.ClientID %>").get_masterTableView().hideFilterItem();
                    $telerik.findElement($find("<%= rgPayCycle.ClientID %>").get_element(), "lnkClearFilter").style.display = "none";
                    $find("<%= rgAsoServices.ClientID %>").get_masterTableView().hideFilterItem();
                    $telerik.findElement($find("<%= rgAsoServices.ClientID %>").get_element(), "lnkAsoClearFilter").style.display = "none";
                    BindEmpPayServices();
                    BindEmptyAsoServices();
                    $(document).ready(function () { $("input").attr("autocomplete", "off"); });
                }

                document.oncontextmenu = function () {
                    return false;
                }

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

                function RestrictDecimalEnterKey(sender, args) {
                    if (args.get_keyCode() == 13 || args.get_keyCode() == 46) {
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
                        if ((args.get_domEvent().keyCode == "9") || (args.get_domEvent().keyCode == "13")) {
                            sender.set_value(sender.get_highlightedItem().get_value());
                        }
                    }
                }

                function OnClientItemsRequested(sender, args) {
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

                function ibFind_OnClientClick(sender, args) {
                    if ($find("<%= rgPayCycle.ClientID %>").get_masterTableView().get_dataItems().length != 0) {
                        if (($find("rgPayCycle").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) || ($find("<%= rgPayCycle.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgPayCycle.ClientID %>").get_masterTableView()) == true)) {
                            alert("Please save or cancel changes.");
                            return false;
                        }
                    }
                    if ($find("<%= rgAsoServices.ClientID %>").get_masterTableView().get_dataItems().length != 0) {
                        if (($find("<%= rgAsoServices.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) || ($find("<%= rgAsoServices.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgAsoServices.ClientID %>").get_masterTableView()) == true)) {
                            alert("Please save or cancel changes.");
                            return false;
                        }
                    }
                    ucSearchGroup("", "N");
                    return false;
                }

                function ucSearchGroupResult(GrpNum, GrpID, ACA_REPORT_BASIS, grpname, context) {
                    document.getElementById("<%= hfAsoGroupID.ClientID %>").value = GrpID;
                    $find("<%= ucGroupForGrid.ClientID %>" + "_rcbGroup").set_text(GrpNum);
                    $find("<%= ucGroupForGrid.ClientID %>" + "_rcbGroup").commitChanges();
                    $find("<%= rtbGrpName.clientID %>").set_value(grpname);
                    BindPayServices();
                }

                function rcbASOGrp_DropDownOpening(sender, args) {
                    if ($find("<%= rgPayCycle.ClientID %>").get_masterTableView().get_dataItems().length != 0) {
                        if (($find("rgPayCycle").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) || ($find("<%= rgPayCycle.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgPayCycle.ClientID %>").get_masterTableView()) == true)) {
                            alert("Please save or cancel changes.");
                            args.set_cancel(true);
                        }
                    }
                    if ($find("<%= rgAsoServices.ClientID %>").get_masterTableView().get_dataItems().length != 0) {
                        if (($find("<%= rgAsoServices.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) || ($find("<%= rgAsoServices.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgAsoServices.ClientID %>").get_masterTableView()) == true)) {
                            alert("Please save or cancel changes.");
                            args.set_cancel(true);
                        }
                    }
                }

                function rcbASOGrp_SelectedIndexChanged(sender, args) {
                    if (sender.get_value() != "") {
                        document.getElementById("<%= hfAsoGroupID.ClientID %>").value = sender.get_value();
                        $find("<%= rtbGrpName.clientID %>").set_value(args.get_item().get_attributes().getAttribute("name"));
                        BindPayServices();
                    }
                }

                function rcbASOGrp_OnClientDropDownClosed(sender, args) {
                    if (sender.get_value() == "") {
                        document.getElementById("<%=hfAsoGroupID.ClientID %>").value = "";
                        $find("<%= rtbGrpName.clientID %>").set_value("");
                        BindEmpPayServices();
                        BindEmptyAsoServices();
                        rgAsoServices_OnGridCreated($find("<%= rgPayCycle.ClientID %>"), '');
                        rgPayCycle_OnGridCreated($find("<%= rgAsoServices.ClientID %>"), '');
                    }
                }

                function rgAsoServices_OnGridCreated(sender, args) {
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

                    if ($telerik.findElement($find("<%= rgAsoServices.ClientID%>").get_element(), "lnkAsoShowHideFilter").innerHTML == "Show Filter") {
                        decidedHt = browserWinHeight * 0.23;
                    }
                    else {
                        decidedHt = browserWinHeight - 36;
                        decidedHt = decidedHt * 0.15;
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
                                if ($find("rgAsoServices").GridDataDiv.clientWidth > 1000) {
                                    frozenScroll.scrollLeft = thisScrollLeft + scrollLeftOffset + 400;
                                }
                                else {
                                    frozenScroll.scrollLeft = thisScrollLeft + scrollLeftOffset + 330;
                                }

                            }
                            scrollLeftOffset = 0;
                        }
                    }
                }

                function rgPayCycle_OnGridCreated(sender, args) {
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
                    if ($telerik.findElement($find("<%= rgPayCycle.ClientID%>").get_element(), "lnkPayShowHideFilter").innerHTML == "Show Filter") {
                        decidedHt = browserWinHeight * 0.23;
                    }
                    else {
                        decidedHt = browserWinHeight - 36;
                        decidedHt = decidedHt * 0.15;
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
                                if ($find("rgPayCycle").GridDataDiv.clientWidth > 1000) {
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

                //rgPayCycle Start

                function rgPayCycle_OnCommand(sender, args) {
                    args.set_cancel(true);
                    var rgPayCycle = $find("<%= rgPayCycle.ClientID %>");
                    var filterRow = $telerik.$(rgPayCycle.get_element()).find(".rgFilterRow");
                    var eff_date = $telerik.findElement(filterRow[0], "eff_date");
                    var term_date = $telerik.findElement(filterRow[0], "term_date");

                    if (args.get_commandName() == "Filter" || args.get_commandName() == "Sort" || args.get_commandName() == "Page" || args.get_commandName() == "PageSize") {
                        if (($find("<%= rgPayCycle.ClientID %>").get_masterTableView().get_dataItems().length != 0)) {
                            if (($find("<%= rgPayCycle.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) || ($find("<%= rgPayCycle.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgPayCycle.ClientID %>").get_masterTableView()) == true)) {
                                alert("Please save or cancel the changes");
                                args.set_cancel(true);
                                return false;
                            }
                        }
                        if ($find("<%= rgAsoServices.ClientID %>").get_masterTableView().get_dataItems().length != 0) {
                            if (($find("<%= rgAsoServices.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) || ($find("<%= rgAsoServices.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgAsoServices.ClientID %>").get_masterTableView()) == true)) {
                                alert("Please save or cancel the changes");
                                args.set_cancel(true);
                                return false;
                            }
                        }
                        if (document.getElementById("<%= hfAsoGroupID.ClientID %>").value != "") {
                            if (eff_date.value.indexOf("%") < 0 && eff_date.value.indexOf("-") < 0) {
                                if (eff_date.value.length >= 6) {
                                    eff_date.value = eff_date.value.substring(0, 2) + "-" + eff_date.value.substring(2, 4) + "-" + eff_date.value.substring(4);
                                }
                                if (term_date.value.indexOf("%") < 0 && term_date.value.indexOf("-") < 0) {
                                    if (term_date.value.length >= 6) {
                                        term_date.value = term_date.value.substring(0, 2) + "-" + term_date.value.substring(2, 4) + "-" + term_date.value.substring(4);
                                    }
                                }
                            }
                            BindPayServices();
                        }
                        else
                            BindEmpPayServices();
                    }
                }

                function rgPayCycle_OnRowDataBound(sender, args) {
                    var lblDayOfWeek = args.get_item().findElement("lblDayOfWeek");
                    var lblDayOfMonth = args.get_item().findElement("lblDayOfMonth");
                    var lblDayOfSemiMonth = args.get_item().findElement("lblDayOfSemiMonth");
                    var lblItTermDate = args.get_item().findElement("lblItTermDate");

                    if (args.get_item().get_dataItem().day_of_week != null)
                        lblDayOfWeek.innerHTML = args.get_dataItem()["day_of_week"];
                    else
                        lblDayOfWeek.innerHTML = "";

                    if (args.get_item().get_dataItem().day_of_month != null)
                        lblDayOfMonth.innerHTML = args.get_dataItem()["day_of_month"];
                    else
                        lblDayOfMonth.innerHTML = "";

                    if (args.get_item().get_dataItem().day_of_month_semi != null)
                        lblDayOfSemiMonth.innerHTML = args.get_dataItem()["day_of_month_semi"];
                    else
                        lblDayOfSemiMonth.innerHTML = "";

                    if (args.get_item().get_dataItem().term_date != null)
                        lblItTermDate.innerHTML = args.get_dataItem()["term_date"];
                    else
                        lblItTermDate.innerHTML = "";

                    if (args.get_item().findElement("PayrollDelCmdClmn") != null) {
                        args.get_item().findElement("PayrollDelCmdClmn").setAttribute("grp_aso_pay_id", args.get_dataItem()["grp_aso_pay_id"]);
                        args.get_item().findElement("PayrollDelCmdClmn").setAttribute("cyc_typ_code", args.get_dataItem()["cyc_typ_code"]);
                        args.get_item().findElement("PayrollDelCmdClmn").setAttribute("onclick", "javascript:return DeletePayServicesRecord(this);");
                    }
                }

                function rgPayCycle_OnRowSelecting(sender, args) {
                    if ((sender.get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) || (sender.get_batchEditingManager().hasChanges(sender.get_masterTableView()))) {
                        sender.ClientSettings.EnablePostBackOnRowClick = false;
                        args.set_cancel(true);
                    }
                }

                function rgPayCycle_OnRowSelected(sender, args) {
                    BindAsoServices();
                }

                function rgPayCycle_OnRowDeselecting(sender, args) {
                    if (($find("<%= rgAsoServices.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgAsoServices.ClientID %>").get_masterTableView())) == true) {
                        args.set_cancel(true);
                    }
                }

                function rgPayCycle_OnBatchEditOpening(sender, args) {
                    if ($find("<%= rgAsoServices.ClientID %>").get_masterTableView().get_dataItems().length != 0) {
                        if (($find("<%= rgAsoServices.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) || ($find("<%= rgAsoServices.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgAsoServices.ClientID %>").get_masterTableView())) == true) {
                            if (args.get_columnUniqueName() == "cyc_typ_code") {
                                alert("Please save or cancel changes.");
                            }
                            args.set_cancel(true);
                            return false;
                        }
                    }
                    if (PayLeftClick == "N") {
                        if (window.event != null) {
                            if (window.event.which != undefined) {
                                if (window.event.which == 1 && args.get_row().id.split("__")[1] >= 0)
                                    args.set_cancel(true);
                            } else {
                                if (window.event.button == 1 && args.get_row().id.split("__")[1] >= 0)
                                    args.set_cancel(true);
                            }
                        }
                    }
                }

                function rgPayCycle_OnBatchEditOpened(sender, args) {
                    if (args.get_row().id.split("__")[1] <= -1) {
                        if (args.get_columnUniqueName() == "head_percent") {
                            var rntbPercentage = $telerik.findControl(args.get_cell(), "rntbPercentage");
                            if (rntbPercentage.get_value() == "")
                                rntbPercentage.set_value("0");
                        }
                        if (args.get_columnUniqueName() == "edas_fee_method") {
                            var rcbEdasFeeMethodE = $telerik.findControl(args.get_cell(), "rcbEdasFeeMethodE");
                            if (rcbEdasFeeMethodE.get_value() == "") {
                                rcbEdasFeeMethodE.set_text("HEADCOUNT");
                                rcbEdasFeeMethodE.set_value("HEADCOUNT");
                            }
                        }
                    }
                }

                function rgPayCycle_OnBatchEditCellValueChanged(sender, args) {
                    if (args.get_row().id.toString().indexOf("-") == -1) {
                        if (args.get_columnUniqueName() == "cyc_typ_id" || args.get_columnUniqueName() == "bnk_acc_id" || args.get_columnUniqueName() == "pay_pty_id" || args.get_columnUniqueName() == "day_of_week" || args.get_columnUniqueName() == "day_of_month" || args.get_columnUniqueName() == "day_of_month_semi" || args.get_columnUniqueName() == "edas_fee_method" || args.get_columnUniqueName() == "head_percent" || args.get_columnUniqueName() == "eff_date" || args.get_columnUniqueName() == "term_date" || args.get_columnUniqueName() == "grp_bnk_name" || args.get_columnUniqueName() == "acc_numb" || args.get_columnUniqueName() == "aba_rout_numb") {
                            var dataItem = args.get_row().control;
                            var grp_aso_pay_id = dataItem.getDataKeyValue("grp_aso_pay_id");
                            var OldCycTypId = dataItem.getDataKeyValue("cyc_typ_id");
                            var OldBnkAccId = dataItem.getDataKeyValue("bnk_acc_id");
                            var OldPayPtyId = dataItem.getDataKeyValue("pay_pty_id");
                            var OldDayOfWeek = "";
                            var OldDayOfMonth = "";
                            var OldDayOfMonthSemi = "";
                            var OldEdasFeeMethod = dataItem.getDataKeyValue("edas_fee_method");
                            var OldHeadPercent = dataItem.getDataKeyValue("head_percent");
                            var OldEffDate = "";
                            var OldTermDate = "";
                            var OldGrpBnkName = dataItem.getDataKeyValue("grp_bnk_name");
                            var OldAccnumb = dataItem.getDataKeyValue("acc_numb");
                            var OldAbaRoutNumb = dataItem.getDataKeyValue("aba_rout_numb");

                            if (dataItem.getDataKeyValue("day_of_week") != null)
                                OldDayOfWeek = dataItem.getDataKeyValue("day_of_week");

                            if (dataItem.getDataKeyValue("day_of_month") != null)
                                OldDayOfMonth = dataItem.getDataKeyValue("day_of_month");

                            if (dataItem.getDataKeyValue("day_of_month_semi") != null)
                                OldDayOfMonthSemi = dataItem.getDataKeyValue("day_of_month_semi");

                            if (dataItem.getDataKeyValue("eff_date") != null)
                                OldEffDate = new Date(dataItem.getDataKeyValue("eff_date")).format("MM-dd-yyyy");

                            if (dataItem.getDataKeyValue("term_date") != null)
                                OldTermDate = new Date(dataItem.getDataKeyValue("term_date")).format("MM-dd-yyyy");

                            //cyc_typ_id
                            if (args.get_columnUniqueName() == "cyc_typ_id") {
                                var NewCycTypId = args.get_editorValue().toUpperCase();
                                var NewBnkAccId = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "bnk_acc_id"));
                                var NewPayPtyId = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "pay_pty_id"));
                                var NewDayOfWeek = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "day_of_week"));
                                var NewDayOfMonth = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "day_of_month"));
                                var NewDayOfMonthSemi = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "day_of_month_semi"));
                                var NewEdasFeeMethod = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "edas_fee_method"));
                                var NewHeadPercent = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "head_percent"));
                                var NewEffDate = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "eff_date"));
                                var NewTermDate = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "term_date"));
                                var NewGrpBnkName = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "grp_bnk_name"));
                                var NewAccnumb = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "acc_numb"));
                                var NewAbaRoutNumb = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "aba_rout_numb"));
                            }

                            //bnk_acc_id
                            if (args.get_columnUniqueName() == "bnk_acc_id") {
                                var NewCycTypId = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "cyc_typ_id"))
                                var NewBnkAccId = args.get_editorValue().toUpperCase();
                                var NewPayPtyId = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "pay_pty_id"));
                                var NewDayOfWeek = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "day_of_week"));
                                var NewDayOfMonth = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "day_of_month"));
                                var NewDayOfMonthSemi = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "day_of_month_semi"));
                                var NewEdasFeeMethod = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "edas_fee_method"));
                                var NewHeadPercent = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "head_percent"));
                                var NewEffDate = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "eff_date"));
                                var NewTermDate = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "term_date"));
                                var NewGrpBnkName = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "grp_bnk_name"));
                                var NewAccnumb = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "acc_numb"));
                                var NewAbaRoutNumb = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "aba_rout_numb"));
                            }

                            //pay_pty_id
                            if (args.get_columnUniqueName() == "pay_pty_id") {
                                var NewCycTypId = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "cyc_typ_id"))
                                var NewBnkAccId = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "bnk_acc_id"));
                                var NewPayPtyId = args.get_editorValue().toUpperCase();
                                var NewDayOfWeek = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "day_of_week"));
                                var NewDayOfMonth = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "day_of_month"));
                                var NewDayOfMonthSemi = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "day_of_month_semi"));
                                var NewEdasFeeMethod = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "edas_fee_method"));
                                var NewHeadPercent = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "head_percent"));
                                var NewEffDate = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "eff_date"));
                                var NewTermDate = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "term_date"));
                                var NewGrpBnkName = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "grp_bnk_name"));
                                var NewAccnumb = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "acc_numb"));
                                var NewAbaRoutNumb = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "aba_rout_numb"));
                            }

                            //day_of_week
                            if (args.get_columnUniqueName() == "day_of_week") {
                                var NewCycTypId = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "cyc_typ_id"))
                                var NewBnkAccId = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "bnk_acc_id"));
                                var NewPayPtyId = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "pay_pty_id"));
                                var NewDayOfWeek = args.get_editorValue();
                                var NewDayOfMonth = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "day_of_month"));
                                var NewDayOfMonthSemi = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "day_of_month_semi"));
                                var NewEdasFeeMethod = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "edas_fee_method"));
                                var NewHeadPercent = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "head_percent"));
                                var NewEffDate = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "eff_date"));
                                var NewTermDate = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "term_date"));
                                var NewGrpBnkName = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "grp_bnk_name"));
                                var NewAccnumb = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "acc_numb"));
                                var NewAbaRoutNumb = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "aba_rout_numb"));
                            }

                            //day_of_month
                            if (args.get_columnUniqueName() == "day_of_month") {
                                var NewCycTypId = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "cyc_typ_id"))
                                var NewBnkAccId = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "bnk_acc_id"));
                                var NewPayPtyId = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "pay_pty_id"));
                                var NewDayOfWeek = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "day_of_week"));
                                var NewDayOfMonth = args.get_editorValue().toUpperCase();
                                var NewDayOfMonthSemi = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "day_of_month_semi"));
                                var NewEdasFeeMethod = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "edas_fee_method"));
                                var NewHeadPercent = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "head_percent"));
                                var NewEffDate = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "eff_date"));
                                var NewTermDate = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "term_date"));
                                var NewGrpBnkName = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "grp_bnk_name"));
                                var NewAccnumb = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "acc_numb"));
                                var NewAbaRoutNumb = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "aba_rout_numb"));
                            }

                            //day_of_month_semi
                            if (args.get_columnUniqueName() == "day_of_month_semi") {
                                var NewCycTypId = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "cyc_typ_id"))
                                var NewBnkAccId = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "bnk_acc_id"));
                                var NewPayPtyId = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "pay_pty_id"));
                                var NewDayOfWeek = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "day_of_week"));
                                var NewDayOfMonth = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "day_of_month"));
                                var NewDayOfMonthSemi = args.get_editorValue().toUpperCase();
                                var NewEdasFeeMethod = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "edas_fee_method"));
                                var NewHeadPercent = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "head_percent"));
                                var NewEffDate = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "eff_date"));
                                var NewTermDate = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "term_date"));
                                var NewGrpBnkName = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "grp_bnk_name"));
                                var NewAccnumb = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "acc_numb"));
                                var NewAbaRoutNumb = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "aba_rout_numb"));
                            }

                            //edas_fee_method
                            if (args.get_columnUniqueName() == "edas_fee_method") {
                                var NewCycTypId = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "cyc_typ_id"))
                                var NewBnkAccId = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "bnk_acc_id"));
                                var NewPayPtyId = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "pay_pty_id"));
                                var NewDayOfWeek = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "day_of_week"));
                                var NewDayOfMonth = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "day_of_month"));
                                var NewDayOfMonthSemi = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "day_of_month_semi"));
                                var NewEdasFeeMethod = args.get_editorValue().toUpperCase();
                                var NewHeadPercent = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "head_percent"));
                                var NewEffDate = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "eff_date"));
                                var NewTermDate = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "term_date"));
                                var NewGrpBnkName = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "grp_bnk_name"));
                                var NewAccnumb = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "acc_numb"));
                                var NewAbaRoutNumb = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "aba_rout_numb"));
                            }

                            //head_percent
                            if (args.get_columnUniqueName() == "head_percent") {
                                var NewCycTypId = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "cyc_typ_id"))
                                var NewBnkAccId = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "bnk_acc_id"));
                                var NewPayPtyId = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "pay_pty_id"));
                                var NewDayOfWeek = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "day_of_week"));
                                var NewDayOfMonth = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "day_of_month"));
                                var NewDayOfMonthSemi = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "day_of_month_semi"));
                                var NewEdasFeeMethod = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "edas_fee_method"));
                                var NewHeadPercent = args.get_editorValue().toUpperCase();
                                var NewEffDate = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "eff_date"));
                                var NewTermDate = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "term_date"));
                                var NewGrpBnkName = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "grp_bnk_name"));
                                var NewAccnumb = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "acc_numb"));
                                var NewAbaRoutNumb = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "aba_rout_numb"));
                            }

                            //eff_date
                            if (args.get_columnUniqueName() == "eff_date") {
                                var NewCycTypId = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "cyc_typ_id"))
                                var NewBnkAccId = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "bnk_acc_id"));
                                var NewPayPtyId = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "pay_pty_id"));
                                var NewDayOfWeek = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "day_of_week"));
                                var NewDayOfMonth = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "day_of_month"));
                                var NewDayOfMonthSemi = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "day_of_month_semi"));
                                var NewEdasFeeMethod = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "edas_fee_method"));
                                var NewHeadPercent = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "head_percent"));
                                var NewEffDate = args.get_editorValue().toUpperCase();
                                var NewTermDate = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "term_date"));
                                var NewGrpBnkName = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "grp_bnk_name"));
                                var NewAccnumb = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "acc_numb"));
                                var NewAbaRoutNumb = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "aba_rout_numb"));
                            }

                            //term_date
                            if (args.get_columnUniqueName() == "term_date") {
                                var NewCycTypId = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "cyc_typ_id"))
                                var NewBnkAccId = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "bnk_acc_id"));
                                var NewPayPtyId = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "pay_pty_id"));
                                var NewDayOfWeek = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "day_of_week"));
                                var NewDayOfMonth = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "day_of_month"));
                                var NewDayOfMonthSemi = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "day_of_month_semi"));
                                var NewEdasFeeMethod = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "edas_fee_method"));
                                var NewHeadPercent = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "head_percent"));
                                var NewEffDate = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "eff_date"));
                                var NewTermDate = args.get_editorValue().toUpperCase();
                                var NewGrpBnkName = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "grp_bnk_name"));
                                var NewAccnumb = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "acc_numb"));
                                var NewAbaRoutNumb = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "aba_rout_numb"));
                            }

                            //grp_bnk_name
                            if (args.get_columnUniqueName() == "grp_bnk_name") {
                                var NewCycTypId = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "cyc_typ_id"))
                                var NewBnkAccId = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "bnk_acc_id"));
                                var NewPayPtyId = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "pay_pty_id"));
                                var NewDayOfWeek = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "day_of_week"));
                                var NewDayOfMonth = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "day_of_month"));
                                var NewDayOfMonthSemi = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "day_of_month_semi"));
                                var NewEdasFeeMethod = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "edas_fee_method"));
                                var NewHeadPercent = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "head_percent"));
                                var NewEffDate = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "eff_date"));
                                var NewTermDate = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "term_date"));
                                var NewGrpBnkName = args.get_editorValue().toUpperCase();
                                var NewAccnumb = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "acc_numb"));
                                var NewAbaRoutNumb = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "aba_rout_numb"));
                            }

                            //acc_numb
                            if (args.get_columnUniqueName() == "acc_numb") {
                                var NewCycTypId = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "cyc_typ_id"))
                                var NewBnkAccId = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "bnk_acc_id"));
                                var NewPayPtyId = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "pay_pty_id"));
                                var NewDayOfWeek = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "day_of_week"));
                                var NewDayOfMonth = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "day_of_month"));
                                var NewDayOfMonthSemi = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "day_of_month_semi"));
                                var NewEdasFeeMethod = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "edas_fee_method"));
                                var NewHeadPercent = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "head_percent"));
                                var NewEffDate = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "eff_date"));
                                var NewTermDate = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "term_date"));
                                var NewGrpBnkName = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "grp_bnk_name"));
                                var NewAccnumb = args.get_editorValue().toUpperCase();
                                var NewAbaRoutNumb = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "aba_rout_numb"));
                            }

                            //aba_rout_numb
                            if (args.get_columnUniqueName() == "acc_numb") {
                                var NewCycTypId = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "cyc_typ_id"))
                                var NewBnkAccId = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "bnk_acc_id"));
                                var NewPayPtyId = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "pay_pty_id"));
                                var NewDayOfWeek = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "day_of_week"));
                                var NewDayOfMonth = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "day_of_month"));
                                var NewDayOfMonthSemi = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "day_of_month_semi"));
                                var NewEdasFeeMethod = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "edas_fee_method"));
                                var NewHeadPercent = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "head_percent"));
                                var NewEffDate = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "eff_date"));
                                var NewTermDate = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "term_date"));
                                var NewGrpBnkName = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "grp_bnk_name"));
                                var NewAccnumb = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "acc_numb"));
                                var NewAbaRoutNumb = args.get_editorValue().toUpperCase();
                            }

                            if (NewDayOfMonth == null)
                                NewDayOfMonth = "";

                            if (NewDayOfMonthSemi == null)
                                NewDayOfMonthSemi = "";

                            var rlbPayServices = $find("<%= rlbPayServices.ClientID %>");
                            var matchItem = rlbPayServices.findItemByValue(grp_aso_pay_id);
                            if (matchItem == null) {
                                var item = new Telerik.Web.UI.RadListBoxItem();
                                item.set_text(NewCycTypId + "|" + NewBnkAccId + "|" + NewPayPtyId + "|" + NewDayOfWeek + "|" + NewDayOfMonth + "|" + NewDayOfMonthSemi + "|" + NewEdasFeeMethod + "|" + NewHeadPercent + "|" + NewEffDate + "|" + NewTermDate + "|" + NewGrpBnkName + "|" + NewAccnumb + "|" + NewAbaRoutNumb);
                                item.set_value(grp_aso_pay_id);
                                rlbPayServices.trackChanges();
                                rlbPayServices.get_items().add(item);
                                rlbPayServices.commitChanges();
                            }
                            else {
                                if (NewCycTypId != OldCycTypId || NewBnkAccId != OldBnkAccId || NewPayPtyId != OldPayPtyId || NewDayOfWeek != OldDayOfWeek || NewDayOfMonth != OldDayOfMonth || NewDayOfMonthSemi != OldDayOfMonthSemi || NewEdasFeeMethod != OldEdasFeeMethod || NewHeadPercent != OldHeadPercent || NewEffDate != OldEffDate || NewTermDate != OldTermDate || NewGrpBnkName != OldGrpBnkName || NewAccnumb != OldAccnumb || NewAbaRoutNumb != OldAbaRoutNumb) {
                                    matchItem.set_text(NewCycTypId + "|" + NewBnkAccId + "|" + NewPayPtyId + "|" + NewDayOfWeek + "|" + NewDayOfMonth + "|" + NewDayOfMonthSemi + "|" + NewEdasFeeMethod + "|" + NewHeadPercent + "|" + NewEffDate + "|" + NewTermDate + "|" + NewGrpBnkName + "|" + NewAccnumb + "|" + NewAbaRoutNumb);
                                }
                                else {
                                    rlbPayServices.trackChanges();
                                    rlbPayServices.get_items().remove(matchItem);
                                    rlbPayServices.commitChanges();
                                }
                            }
                        }
                    }
                }

                function rgPayServiceAddNewRecordButton_OnClientClick(sender, args) {
                    if (document.getElementById("<%= hfAsoGroupID.ClientID %>").value == "") {
                        alert("Please select Group");
                        return false;
                    }
                    if ($find("<%= rgAsoServices.ClientID %>").get_masterTableView().get_dataItems().length != 0) {
                        if (($find("<%= rgAsoServices.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) || ($find("<%= rgAsoServices.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgAsoServices.ClientID %>").get_masterTableView()) == true)) {
                            alert("Please save or cancel changes.");
                            return false;
                        }
                    }
                    PayLeftClick = "Y";
                    $find("<%= rgPayCycle.ClientID %>").clearSelectedItems();
                    $find("<%= rgPayCycle.ClientID %>").ClientSettings.AllowRowSelect = false;
                    BindEmptyAsoServices();
                    $find("<%= rgPayCycle.ClientID %>").get_batchEditingManager().addNewRecord($find("<%= rgPayCycle.ClientID %>").get_masterTableView());
                    PayLeftClick = "N";
                    $get($find("<%= rgPayCycle.ClientID %>").get_id() + "_Frozen").scrollLeft = 0;
                    $find("<%= rgPayCycle.ClientID %>").ClientSettings.AllowRowSelect = false;
                    $find("<%= rgPayCycle.ClientID %>").ClientSettings.EnablePostBackOnRowClick = false;
                    return false;
                }

                function ibPaySaveChanges_OnClientClick(sender, args) {
                    if ($find("<%= rgAsoServices.ClientID %>").get_masterTableView().get_dataItems().length != 0) {
                        if (($find("<%= rgAsoServices.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) || ($find("<%= rgAsoServices.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgAsoServices.ClientID %>").get_masterTableView()) == true)) {
                            alert("Please save or cancel changes.");
                            return false;
                        }
                    }
                    if ($find("<%= rgPayCycle.ClientID %>").get_batchEditingManager().get_currentlyEditedRow() != null) {
                        return false;
                    }
                    if (!$find("<%= rgPayCycle.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgPayCycle.ClientID %>").get_masterTableView())) {
                        alert("No changes to save.");
                        return false;
                    }
                    else {
                        if ($find("<%= rgPayCycle.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgPayCycle.ClientID %>").get_masterTableView()) == true) {
                            if (FormPayServicesXML() == false) {
                                return false;
                            }
                            $find("<%= ralpAsoGroupSetup.ClientID  %>").show("<%= tblAsoGroupSetup.ClientID %>");
                            PageMethods.InsUpDelPayServices("<pay_recs>" + PayServiceXML + "</pay_recs>", InsUpDelPayServiceSuccess, InsUpDelPayServiceFailure);
                            return false;
                        }
                    }
                }

                function InsUpDelPayServiceSuccess(result) {
                    if (result == "SUCCESS") {
                        ClearBatchEditingChanges($find("<%= rgPayCycle.ClientID %>"));
                        $find("<%= ralpAsoGroupSetup.ClientID  %>").hide("<%= tblAsoGroupSetup.ClientID %>");
                        BindPayServices();
                    }
                    else {
                        $find("<%= ralpAsoGroupSetup.ClientID  %>").hide("<%= tblAsoGroupSetup.ClientID %>");
                        alert(result);
                    }
                }

                function InsUpDelPayServiceFailure(result) {
                    $find("<%= ralpAsoGroupSetup.ClientID  %>").hide("<%= tblAsoGroupSetup.ClientID %>");
                    alert(result.get_message());
                }

                function ibPayCancelChanges_OnClientClick(sender, args) {
                    if ($find("<%= rgAsoServices.ClientID %>").get_masterTableView().get_dataItems().length != 0) {
                        if (($find("<%= rgAsoServices.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) || ($find("<%= rgAsoServices.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgAsoServices.ClientID %>").get_masterTableView()) == true)) {
                            alert("Please save or cancel changes.");
                            return false;
                        }
                    }
                    if ($find("<%= rgPayCycle.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgPayCycle.ClientID %>").get_masterTableView()) == true) {
                        if (!confirm("There are unsaved changes. Are you sure you want to continue?")) {
                            return false;
                        }
                    }
                    ClearBatchEditingChanges($find("<%= rgPayCycle.ClientID %>"));
                    DeleteNegativeIndexItem($find("<%= rgPayCycle.ClientID %>"));
                    BindPayServices();
                    return false;
                }

                function FormPayServicesXML() {
                    PayServiceXML = "";
                    var ReplaceSpecialChars = { "<": "~CHR(60)~", ">": "~CHR(62)~", "&": "~CHR(38)~", '"': "~CHR(34)~", "'": "~CHR(39)~" };
                    //Update Items
                    var rlbPayServices = $find("<%= rlbPayServices.ClientID %>");
                    var listBoxItemCnt = rlbPayServices.get_items().get_count();
                    for (listItemIndex = 0; listItemIndex < listBoxItemCnt; listItemIndex++) {
                        var item = rlbPayServices.getItem(listItemIndex);
                        AppendPayServiceXML(item.get_value(), item.get_text().split("|")[2], item.get_text().split("|")[3], item.get_text().split("|")[4], item.get_text().split("|")[5], item.get_text().split("|")[6], item.get_text().split("|")[7].replace(",", ''), item.get_text().split("|")[8], item.get_text().split("|")[9], document.getElementById("<%= hfAsoGroupID.ClientID %>").value, item.get_text().split("|")[10], item.get_text().split("|")[0], item.get_text().split("|")[1], item.get_text().split("|")[11], item.get_text().split("|")[12], 'UPDATE');
                    }
                    //Insert Items
                    var masterTableView = $find("<%= rgPayCycle.ClientID %>").get_masterTableView();
                    var rgPayCycle = $find("<%= rgPayCycle.ClientID %>");
                    var dataItemCount = masterTableView.get_dataItems().length;
                    for (var itemIndex = 0; itemIndex < dataItemCount; itemIndex++) {
                        var dataItem = masterTableView.get_dataItems()[itemIndex];
                        if (dataItem.get_itemIndexHierarchical() < 0) {
                            var cyc_typ_id, bnk_acc_id, pay_pty_id, day_of_week, day_of_month, day_of_month_semi, edas_fee_method, head_percent, eff_date, term_date, grp_bnk_name, acc_numb, aba_rout_numb;
                            var cyc_typ_id_cell, bnk_acc_id_cell, pay_pty_id_cell, day_of_week_cell, day_of_month_cell, day_of_month_semi_cell, edas_fee_method_cell, head_percent_cell, eff_date_cell, term_date_cell, grp_bnk_name_cell, acc_numb_cell, aba_rout_numb_cell;
                            cyc_typ_id_cell = dataItem.get_cell("cyc_typ_id");
                            cyc_typ_id = rgPayCycle.get_batchEditingManager().getCellValue(cyc_typ_id_cell);
                            bnk_acc_id_cell = dataItem.get_cell("bnk_acc_id");
                            bnk_acc_id = rgPayCycle.get_batchEditingManager().getCellValue(bnk_acc_id_cell);
                            pay_pty_id_cell = dataItem.get_cell("pay_pty_id");
                            pay_pty_id = rgPayCycle.get_batchEditingManager().getCellValue(pay_pty_id_cell);
                            day_of_week_cell = dataItem.get_cell("day_of_week");
                            day_of_week = rgPayCycle.get_batchEditingManager().getCellValue(day_of_week_cell);
                            day_of_month_cell = dataItem.get_cell("day_of_month");
                            day_of_month = rgPayCycle.get_batchEditingManager().getCellValue(day_of_month_cell);
                            day_of_month_semi_cell = dataItem.get_cell("day_of_month_semi");
                            day_of_month_semi = rgPayCycle.get_batchEditingManager().getCellValue(day_of_month_semi_cell);
                            edas_fee_method_cell = dataItem.get_cell("edas_fee_method");
                            edas_fee_method = rgPayCycle.get_batchEditingManager().getCellValue(edas_fee_method_cell);
                            head_percent_cell = dataItem.get_cell("head_percent");
                            head_percent = rgPayCycle.get_batchEditingManager().getCellValue(head_percent_cell).replace(",", '');
                            eff_date_cell = dataItem.get_cell("eff_date");
                            eff_date = rgPayCycle.get_batchEditingManager().getCellValue(eff_date_cell);
                            term_date_cell = dataItem.get_cell("term_date");
                            term_date = rgPayCycle.get_batchEditingManager().getCellValue(term_date_cell);
                            grp_bnk_name_cell = dataItem.get_cell("grp_bnk_name");
                            grp_bnk_name = rgPayCycle.get_batchEditingManager().getCellValue(grp_bnk_name_cell).replace(/<|>|&|"|'/g, function (match) { return ReplaceSpecialChars[match] }); ;
                            acc_numb_cell = dataItem.get_cell("acc_numb");
                            acc_numb = rgPayCycle.get_batchEditingManager().getCellValue(acc_numb_cell).replace(/<|>|&|"|'/g, function (match) { return ReplaceSpecialChars[match] }); ;
                            aba_rout_numb_cell = dataItem.get_cell("aba_rout_numb");
                            aba_rout_numb = rgPayCycle.get_batchEditingManager().getCellValue(aba_rout_numb_cell).replace(/<|>|&|"|'/g, function (match) { return ReplaceSpecialChars[match] }); ;

                            AppendPayServiceXML("", pay_pty_id, day_of_week, day_of_month, day_of_month_semi, edas_fee_method, head_percent, eff_date, term_date, document.getElementById("<%= hfAsoGroupID.ClientID %>").value, grp_bnk_name, cyc_typ_id, bnk_acc_id, acc_numb, aba_rout_numb, 'INSERT')
                        }
                        else
                            break;
                    }
                }

                function AppendPayServiceXML(grp_aso_pay_id, pay_pty_id, day_of_week, day_of_month, day_of_month_semi, edas_fee_method, head_percent, eff_date, term_date, grp_id, grp_bnk_name, cyc_typ_id, bnk_acc_id, acc_numb, aba_rout_numb, mode) {
                    if (eff_date != "")
                        eff_date = new Date(eff_date).format("dd-MMM-yyyy");
                    if (term_date != "")
                        term_date = new Date(term_date).format("dd-MMM-yyyy");
                    PayServiceXML = PayServiceXML + "<pay_rec><mode>" + mode + "</mode>";
                    PayServiceXML = PayServiceXML + "<grp_aso_pay_id>" + grp_aso_pay_id + "</grp_aso_pay_id>";
                    PayServiceXML = PayServiceXML + "<payroll_pty_id>" + pay_pty_id + "</payroll_pty_id>";
                    PayServiceXML = PayServiceXML + "<day_of_week>" + day_of_week + "</day_of_week>";
                    PayServiceXML = PayServiceXML + "<day_of_month>" + day_of_month + "</day_of_month>";
                    PayServiceXML = PayServiceXML + "<day_of_month_semi>" + day_of_month_semi + "</day_of_month_semi>";
                    PayServiceXML = PayServiceXML + "<edas_fee_method>" + edas_fee_method + "</edas_fee_method>";
                    PayServiceXML = PayServiceXML + "<hc_perc>" + head_percent + "</hc_perc>";
                    PayServiceXML = PayServiceXML + "<eff_date>" + eff_date + "</eff_date>";
                    PayServiceXML = PayServiceXML + "<term_date>" + term_date + "</term_date>";
                    PayServiceXML = PayServiceXML + "<grp_id>" + grp_id + "</grp_id>";
                    PayServiceXML = PayServiceXML + "<grp_bank_name>" + grp_bnk_name + "</grp_bank_name>";
                    PayServiceXML = PayServiceXML + "<cyc_typ_id>" + cyc_typ_id + "</cyc_typ_id>";
                    PayServiceXML = PayServiceXML + "<bnk_acc_id>" + bnk_acc_id + "</bnk_acc_id>";
                    PayServiceXML = PayServiceXML + "<acc_num>" + acc_numb + "</acc_num>";
                    PayServiceXML = PayServiceXML + "<aba_routing_num>" + aba_rout_numb + "</aba_routing_num></pay_rec>";
                }

                function DeletePayServicesRecord(sender) {
                    var grp_aso_pay_id = sender.getAttribute("grp_aso_pay_id");
                    var cyc_typ_code = sender.getAttribute("cyc_typ_code");
                    var rgPayCycle = $find("<%= rgPayCycle.ClientID %>");
                    if ($find("<%= rgAsoServices.ClientID %>").get_masterTableView().get_dataItems().length != 0) {
                        if (($find("<%= rgAsoServices.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) || ($find("<%= rgAsoServices.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgAsoServices.ClientID %>").get_masterTableView()) == true)) {
                            alert("Please save or cancel changes.");
                            return false;
                        }
                    }
                    if (confirm("Are you sure you want to delete the Pay Cycle - " + cyc_typ_code + "?")) {
                        if (rgPayCycle.get_batchEditingManager().hasChanges(rgPayCycle.get_masterTableView()) == false) {
                            PayServiceXML = "";
                            AppendPayServiceXML(grp_aso_pay_id, '', '', '', '', '', '', '', '', '', '', '', '', '', '', 'DELETE');
                            PageMethods.InsUpDelPayServices("<pay_recs>" + PayServiceXML + "</pay_recs>", InsUpDelPayServiceSuccess, InsUpDelPayServiceFailure);
                        }
                        else {
                            alert("Please save or cancel the changes");
                        }
                    }

                    return false;
                }

                function lnkPayShowHideFilter_OnClientClick(sender) {
                    if (($find("<%= rgPayCycle.ClientID %>").get_masterTableView().get_dataItems().length != 0)) {
                        if (($find("<%= rgPayCycle.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) || ($find("<%= rgPayCycle.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgPayCycle.ClientID %>").get_masterTableView()) == true)) {
                            alert("Please save or cancel changes.");
                            return false;
                        }
                    }
                    if ($find("<%= rgAsoServices.ClientID %>").get_masterTableView().get_dataItems().length != 0) {
                        if (($find("<%= rgAsoServices.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) || ($find("<%= rgAsoServices.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgAsoServices.ClientID %>").get_masterTableView()) == true)) {
                            alert("Please save or cancel changes.");
                            return false;
                        }
                    }
                    if (sender.innerHTML == "Show Filter") {
                        $find("<%= rgPayCycle.ClientID %>").get_masterTableView().showFilterItem();
                        sender.innerHTML = "Hide Filter";
                        $telerik.findElement($find("<%= rgPayCycle.ClientID %>").get_element(), "lnkClearFilter").style.display = "";
                        rgPayCycle_OnGridCreated($find("<%= rgPayCycle.ClientID %>"), '');
                    }
                    else {
                        $find("<%= rgPayCycle.ClientID %>").get_masterTableView().hideFilterItem();
                        sender.innerHTML = "Show Filter";
                        $telerik.findElement($find("<%= rgPayCycle.ClientID %>").get_element(), "lnkClearFilter").style.display = "none";
                        ClearPayservices();
                    }
                    return false;
                }

                function lnkClearFilter_OnClientClick(sender) {
                    if (($find("<%= rgPayCycle.ClientID %>").get_masterTableView().get_dataItems().length != 0)) {
                        if (($find("<%= rgPayCycle.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) || ($find("<%= rgPayCycle.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgPayCycle.ClientID %>").get_masterTableView()) == true)) {
                            alert("Please save or cancel changes.");
                            return false;
                        }
                        else
                            ClearPayservices();
                    }
                    else if ($find("<%= rgAsoServices.ClientID %>").get_masterTableView().get_dataItems().length != 0) {
                        if (($find("<%= rgAsoServices.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) || ($find("<%= rgAsoServices.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgAsoServices.ClientID %>").get_masterTableView()) == true)) {
                            alert("Please save or cancel changes.");
                            return false;
                        }
                        else
                            ClearPayservices();
                    }
                    else
                        ClearPayservices();
                    return false;
                }

                function ClearPayservices() {
                    var rgPayCycle = $find("<%= rgPayCycle.ClientID%>");
                    var filterRow = $telerik.$(rgPayCycle.get_element()).find(".rgFilterRow");
                    $telerik.findElement(filterRow[0], "grp_aso_pay_id").value = "";
                    $telerik.findElement(filterRow[0], "cyc_typ_id").value = "";
                    $telerik.findElement(filterRow[0], "bnk_acc_id").value = "";
                    $telerik.findElement(filterRow[0], "pay_pty_id").value = "";
                    $telerik.findElement(filterRow[0], "cyc_typ_code").value = "";
                    $telerik.findElement(filterRow[0], "day_of_week").value = "";
                    $telerik.findElement(filterRow[0], "day_of_month").value = "";
                    $telerik.findElement(filterRow[0], "day_of_month_semi").value = "";
                    $telerik.findElement(filterRow[0], "pty_num").value = "";
                    $telerik.findElement(filterRow[0], "bnk_acc_code").value = "";
                    $telerik.findControl(filterRow[0], "rcbEdasFeeMethodF").set_text("All");
                    $telerik.findElement(filterRow[0], "head_percent").value = "";
                    $telerik.findElement(filterRow[0], "eff_date").value = "";
                    $telerik.findElement(filterRow[0], "term_date").value = "";
                    $telerik.findElement(filterRow[0], "grp_bnk_name").value = "";
                    $telerik.findElement(filterRow[0], "acc_numb").value = "";
                    $telerik.findElement(filterRow[0], "aba_rout_numb").value = "";

                    rgPayCycle.get_masterTableView().get_filterExpressions().clear();
                    BindPayServices();
                }

                function imgPayRefresh_OnClientClick(sender, args) {
                    if (($find("<%= rgPayCycle.ClientID %>").get_masterTableView().get_dataItems().length != 0)) {
                        if (($find("<%= rgPayCycle.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) || ($find("<%= rgPayCycle.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgPayCycle.ClientID %>").get_masterTableView()) == true)) {
                            alert("Please save or cancel the changes");
                            return false;
                        }
                    }
                    if ($find("<%= rgAsoServices.ClientID %>").get_masterTableView().get_dataItems().length != 0) {
                        if (($find("<%= rgAsoServices.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) || ($find("<%= rgAsoServices.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgAsoServices.ClientID %>").get_masterTableView()) == true)) {
                            alert("Please save or cancel the changes");
                            return false;
                        }
                    }
                    if (document.getElementById("<%= hfAsoGroupID.ClientID %>").value == "")
                        BindEmpPayServices();
                    else
                        BindPayServices();
                    return false;
                }

                function rcbCycleCode_OnClientDropDownClosed(sender, args) {
                    if (sender.get_value() == "" || sender.get_text() == "") {
                        sender.set_text("");
                        $find(sender.get_id().replace("cyc_typ_code_rcbCycleCode", "cyc_typ_id_rtbCycTypID")).set_value("");
                    }
                    else {
                        $find(sender.get_id().replace("cyc_typ_code_Insert_rcbCycleCode", "cyc_typ_id_rtbCycTypID")).set_value(sender.get_value());
                    }
                }

                function rcbPartyNum_OnClientDropDownClosed(sender, args) {
                    if (sender.get_value() == "" || sender.get_text() == "") {
                        sender.set_text("");
                        $find(sender.get_id().replace("pty_num_rcbPartyNum", "pay_pty_id_rtbPtyID")).set_value("");
                    }
                    else {
                        $find(sender.get_id().replace("pty_num_Insert_rcbPartyNum", "pay_pty_id_rtbPtyID")).set_value(sender.get_value());
                    }
                }

                function rcbBankCode_OnClientDropDownClosed(sender, args) {
                    if (sender.get_value() == "" || sender.get_text() == "") {
                        sender.set_text("");
                        $find(sender.get_id().replace("bnk_acc_code_rcbBankCode", "bnk_acc_id_rtbBankAccID")).set_value("");
                    }
                    else {
                        $find(sender.get_id().replace("bnk_acc_code_Insert_rcbBankCode", "bnk_acc_id_rtbBankAccID")).set_value(sender.get_value());
                    }
                }

                function BindPayServices() {
                    if (document.getElementById("<%= hfAsoGroupID.ClientID %>").value != "") {
                        $find("<%= ralpAsoGroupSetup.ClientID  %>").show("<%= tblAsoGroupSetup.ClientID %>");
                        var rgPayCycle = $find("<%= rgPayCycle.ClientID %>").get_masterTableView();
                        DeleteNegativeIndexItem($find("<%= rgPayCycle.ClientID %>"));
                        PageMethods.GetPayServices(document.getElementById("<%= hfAsoGroupID.ClientID %>").value
                                                , rgPayCycle.get_currentPageIndex(), rgPayCycle.get_pageSize()
                                                , rgPayCycle.get_filterExpressions().toString()
                                                , rgPayCycle.get_sortExpressions().toString()
                                                , rgPayCycle.get_filterExpressions().toList(), GetPayServiceSuccess, GetPayServiceFailure);
                        return false;
                    }
                }

                function GetPayServiceSuccess(result) {
                    var rgPayCycle = $find("<%= rgPayCycle.ClientID %>").get_masterTableView();
                    if (result.length > 0) {
                        if (result[0].ErrMsg == "SUCCESS") {
                            rgPayCycle.set_virtualItemCount(result[0].RowCount);
                            rgPayCycle.set_dataSource(result);
                            rgPayCycle.clearSelectedItems();
                            rgPayCycle.dataBind();
                            rgPayCycle_OnGridCreated($find("<%= rgPayCycle.ClientID %>"), '');
                            if (rgPayCycle.get_selectedItems().length == 0)
                                rgPayCycle.selectItem(rgPayCycle.get_dataItems()[0].get_element());
                        }
                        else
                            alert(result[0].ErrMsg);
                    }
                    else {
                        BindEmpPayServices();
                        BindEmptyAsoServices();
                        $find("<%= ralpAsoGroupSetup.ClientID  %>").hide("<%= tblAsoGroupSetup.ClientID %>");
                        return false;
                    }
                    $find("<%= ralpAsoGroupSetup.ClientID  %>").hide("<%= tblAsoGroupSetup.ClientID %>");
                }

                function GetPayServiceFailure(result) {
                    $find("<%= ralpAsoGroupSetup.ClientID  %>").hide("<%= tblAsoGroupSetup.ClientID %>");
                    alert(result.get_message());
                }

                function BindEmpPayServices() {
                    var rgPayCycle = $find("<%= rgPayCycle.ClientID %>").get_masterTableView();
                    rgPayCycle.clearSelectedItems();
                    rgPayCycle.set_virtualItemCount(0);
                    rgPayCycle.set_dataSource(new Array());
                    rgPayCycle.dataBind();
                    rgPayCycle_OnGridCreated($find("<%= rgPayCycle.ClientID %>"), '');
                }

                //rgPayCycle End                

                //rgAsoService Start

                function rgAsoServices_OnCommand(sender, args) {
                    args.set_cancel(true);
                    var rgAsoServices = $find("<%= rgAsoServices.ClientID %>");
                    var filterRow = $telerik.$(rgAsoServices.get_element()).find(".rgFilterRow");
                    var eff_date = $telerik.findElement(filterRow[0], "eff_date");
                    var term_date = $telerik.findElement(filterRow[0], "term_date");
                    if (args.get_commandName() == "Filter" || args.get_commandName() == "Sort" || args.get_commandName() == "Page" || args.get_commandName() == "PageSize") {
                        if ($find("<%= rgAsoServices.ClientID %>").get_masterTableView().get_dataItems().length != 0) {
                            if (($find("<%= rgAsoServices.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) || ($find("<%= rgAsoServices.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgAsoServices.ClientID %>").get_masterTableView()) == true)) {
                                alert("Please save or cancel the changes");
                                args.set_cancel(true);
                                return false;
                            }
                        }
                        if ($find("<%= rgPayCycle.ClientID %>").get_masterTableView().get_dataItems().length != 0) {
                            if (($find("<%= rgPayCycle.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) || ($find("<%= rgPayCycle.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgPayCycle.ClientID %>").get_masterTableView()) == true)) {
                                alert("Please save or cancel the changes");
                                args.set_cancel(true);
                                return false;
                            }
                        }
                        if ($find("<%= rgPayCycle.ClientID %>").get_masterTableView().get_selectedItems().length != 0) {
                            if (eff_date.value.indexOf("%") < 0 && eff_date.value.indexOf("-") < 0) {
                                if (eff_date.value.length >= 6) {
                                    eff_date.value = eff_date.value.substring(0, 2) + "-" + eff_date.value.substring(2, 4) + "-" + eff_date.value.substring(4);
                                }
                                if (term_date.value.indexOf("%") < 0 && term_date.value.indexOf("-") < 0) {
                                    if (term_date.value.length >= 6) {
                                        term_date.value = term_date.value.substring(0, 2) + "-" + term_date.value.substring(2, 4) + "-" + term_date.value.substring(4);
                                    }
                                }
                            }
                            BindAsoServices();
                        }
                        else
                            BindEmptyAsoServices();
                        return false;
                    }
                }

                function rgAsoServices_OnRowDataBound(sender, args) {
                    var lblAsoItTermDate = args.get_item().findElement("lblAsoItTermDate");
                    var cbASODraft = args.get_item().findElement("cbASODraft");
                    var cbPayDrafttE = args.get_item().findElement("cbPayDrafttE");
                    var cbSupport = args.get_item().findElement("cbSupport");
                    var cbPaidOut = args.get_item().findElement("cbPaidOut");
                    var lblPty_numIT = args.get_item().findElement("lblPty_numIT");
                    var lblRecppName = args.get_item().findElement("lblRecppName");
                    var lbladdressIT = args.get_item().findElement("lbladdressIT");
                    var cbFeeCalc = args.get_item().findElement("cbFeeCalc");
                    var lblRemarksIt = args.get_item().findElement("lblRemarksIt");
                    var lblDesc = args.get_item().findElement("lblDesc");
                    var lblrecepient_pty_id = args.get_item().findElement("lblrecepient_pty_id");
                    var lblrecepient_add_id = args.get_item().findElement("lblrecepient_add_id");

                    if (args.get_item().get_dataItem().term_date != null)
                        lblAsoItTermDate.innerHTML = args.get_dataItem()["term_date"];
                    else
                        lblAsoItTermDate.innerHTML = "";

                    if (args.get_item().get_dataItem().draft_by_edas == "Y")
                        cbASODraft.checked = true;
                    else
                        cbASODraft.checked = false;

                    if (args.get_item().get_dataItem().draft_by_payroll_prov == "Y")
                        cbPayDrafttE.checked = true;
                    else
                        cbPayDrafttE.checked = false;

                    if (args.get_item().get_dataItem().supp_doc_req == "Y")
                        cbSupport.checked = true;
                    else
                        cbSupport.checked = false;

                    if (args.get_item().get_dataItem().paid_out == "Y")
                        cbPaidOut.checked = true;
                    else
                        cbPaidOut.checked = false;

                    if (args.get_item().get_dataItem().pty_num != null)
                        lblPty_numIT.innerHTML = args.get_dataItem()["pty_num"];
                    else
                        lblPty_numIT.innerHTML = "";

                    if (args.get_item().get_dataItem().pty_name != null)
                        lblRecppName.innerHTML = args.get_dataItem()["pty_name"];
                    else
                        lblRecppName.innerHTML = "";

                    if (args.get_item().get_dataItem().address != null)
                        lbladdressIT.innerHTML = args.get_dataItem()["address"];
                    else
                        lbladdressIT.innerHTML = "";

                    if (args.get_item().get_dataItem().include_for_fee_calc == "Y")
                        cbFeeCalc.checked = true;
                    else
                        cbFeeCalc.checked = false;

                    if (args.get_item().get_dataItem().remarks != null)
                        lblRemarksIt.innerHTML = args.get_dataItem()["remarks"];
                    else
                        lblRemarksIt.innerHTML = "";

                    if (args.get_item().get_dataItem().description != null)
                        lblDesc.innerHTML = args.get_dataItem()["description"];
                    else
                        lblDesc.innerHTML = "";

                    if (args.get_item().get_dataItem().recepient_pty_id != null)
                        lblrecepient_pty_id.innerHTML = args.get_dataItem()["recepient_pty_id"];
                    else
                        lblrecepient_pty_id.innerHTML = "";

                    if (args.get_item().get_dataItem().recepient_add_id != null)
                        lblrecepient_add_id.innerHTML = args.get_dataItem()["recepient_add_id"];
                    else
                        lblrecepient_add_id.innerHTML = "";

                    if (args.get_item().findElement("ASOServicesDelCmdClmn") != null) {
                        args.get_item().findElement("ASOServicesDelCmdClmn").setAttribute("grp_aso_id", args.get_dataItem()["grp_aso_id"]);
                        args.get_item().findElement("ASOServicesDelCmdClmn").setAttribute("aso_code", args.get_dataItem()["aso_code"]);
                        args.get_item().findElement("ASOServicesDelCmdClmn").setAttribute("onclick", "javascript:return DeleteAsoServicesRecord(this);");
                    }
                }

                function rgAsoServices_OnBatchEditOpening(sender, args) {
                    if (($find("<%= rgPayCycle.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) || ($find("<%= rgPayCycle.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgPayCycle.ClientID %>").get_masterTableView()) == true)) {
                        if (args.get_columnUniqueName() == "address")
                            alert("Please save or cancel changes.");
                        args.set_cancel(true);
                        return false;
                    }
                    var NewRecLength = $find("<%= rgAsoServices.ClientID %>").get_masterTableView().get_dataItems().length;
                    var TotRec = NewRecLength - document.getElementById("<%= hfSelRecord.ClientID %>").value;
                    if (args.get_row().id.split("__")[1] >= 0) {
                        IsInsert = false;
                        if (args.get_columnUniqueName() == "aso_code") {
                            $find("rgAsoServices").clearSelectedItems();
                            $find("<%= rgAsoServices.ClientID %>").get_masterTableView().get_dataItems()[parseInt(args.get_row().control.get_itemIndexHierarchical()) + parseInt(TotRec)].set_selected(true);
                        }
                        if (args.get_columnUniqueName() == "aso_code" || args.get_columnUniqueName() == "ast_id" || args.get_columnUniqueName() == "eff_date") {
                            args.set_cancel(true);
                        }
                    }

                    if (AsoLeftClick == "N") {
                        if (window.event != null) {
                            if (window.event.which != undefined) {
                                if (window.event.which == 1 && args.get_row().id.split("__")[1] >= 0)
                                    args.set_cancel(true);
                            } else {
                                if (window.event.button == 1 && args.get_row().id.split("__")[1] >= 0)
                                    args.set_cancel(true);
                            }
                        }
                    }
                }

                function rgAsoServices_OnBatchEditOpened(sender, args) {
                    if (args.get_row().id.split("__")[1] <= -1) {
                        if (args.get_columnUniqueName() == "adv_draft_days") {
                            var rntbadvancedDraftDays = $telerik.findControl(args.get_cell(), "rntbadvancedDraftDays");
                            if (rntbadvancedDraftDays.get_value() == "")
                                rntbadvancedDraftDays.set_value("0");
                        }
                        if (args.get_columnUniqueName() == "pay_sch_days") {
                            var rntbPaySchDays = $telerik.findControl(args.get_cell(), "rntbPaySchDays");
                            if (rntbPaySchDays.get_value() == "")
                                rntbPaySchDays.set_value("0");
                        }
                        if (args.get_columnUniqueName() == "eff_date") {
                            var rdpAsoEffDate = $telerik.findControl(args.get_cell(), "rdpAsoEffDate");
                            if (rdpAsoEffDate.get_selectedDate() == null)
                                rdpAsoEffDate.set_selectedDate(new Date($find("<%= rgPayCycle.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("eff_date")));
                        }
                        if (args.get_columnUniqueName() == "draft_by_edas") {
                            if (args.get_cell().getElementsByTagName("div")[0].childNodes[1] == undefined) {
                                var element = document.createElement("input");
                                element.setAttribute("type", "checkbox");
                                element.setAttribute("disabled", "true");
                                element.style.textAlign = "center";
                                args.get_cell().getElementsByTagName("div")[0].appendChild(element);
                                args.get_cell().getElementsByTagName("div")[0].style.textAlign = "center";
                            }
                        }
                        if (args.get_columnUniqueName() == "draft_by_payroll_prov") {
                            if (args.get_cell().getElementsByTagName("div")[0].childNodes[1] == undefined) {
                                var element = document.createElement("input");
                                element.setAttribute("type", "checkbox");
                                element.setAttribute("disabled", "true");
                                element.style.textAlign = "center";
                                args.get_cell().getElementsByTagName("div")[0].appendChild(element);
                                args.get_cell().getElementsByTagName("div")[0].style.textAlign = "center";
                            }
                        }
                        if (args.get_columnUniqueName() == "supp_doc_req") {
                            if (args.get_cell().getElementsByTagName("div")[0].childNodes[1] == undefined) {
                                var element = document.createElement("input");
                                element.setAttribute("type", "checkbox");
                                element.setAttribute("disabled", "true");
                                element.style.textAlign = "center";
                                args.get_cell().getElementsByTagName("div")[0].appendChild(element);
                                args.get_cell().getElementsByTagName("div")[0].style.textAlign = "center";
                            }
                        }
                        if (args.get_columnUniqueName() == "paid_out") {
                            if (args.get_cell().getElementsByTagName("div")[0].childNodes[1] == undefined) {
                                var element = document.createElement("input");
                                element.setAttribute("type", "checkbox");
                                element.setAttribute("disabled", "true");
                                element.style.textAlign = "center";
                                args.get_cell().getElementsByTagName("div")[0].appendChild(element);
                                args.get_cell().getElementsByTagName("div")[0].style.textAlign = "center";
                            }
                        }
                        if (args.get_columnUniqueName() == "include_for_fee_calc") {
                            if (args.get_cell().getElementsByTagName("div")[0].childNodes[1] == undefined) {
                                var element = document.createElement("input");
                                element.setAttribute("type", "checkbox");
                                element.setAttribute("disabled", "true");
                                element.style.textAlign = "center";
                                args.get_cell().getElementsByTagName("div")[0].appendChild(element);
                                args.get_cell().getElementsByTagName("div")[0].style.textAlign = "center";
                            }
                        }
                    }
                    if (args.get_columnUniqueName() == "pty_num") {
                        var rcbPTYNUM = $telerik.findControl(args.get_cell(), "rcbPTYNUM");
                        if (rcbPTYNUM != null) {
                            if (rcbPTYNUM.get_value() == "")
                                rcbPTYNUM.clearItems();
                        }
                    }
                    if (alertRecipientFlag == "Y") {
                        if (args.get_columnUniqueName() == "recepient_pty_id") {
                            if ($telerik.findControl(args.get_row(), "rtbrecepient_pty_id").get_value() == "") {
                                setTimeout(function () { $telerik.findControl(args.get_row(), "rcbPTYNUM").get_inputDomElement().focus(); }, 400);
                                return false;
                            }
                            else if (args.get_columnUniqueName() == "recepient_add_id") {
                                if ($telerik.findControl(args.get_row(), "rtbrecepient_add_id").get_value() == "") {
                                    setTimeout(function () { $telerik.findControl(args.get_row(), "rcbAddress").get_inputDomElement().focus(); }, 200);
                                    return false;
                                }
                            }
                        }
                    }
                }

                function rgAsoServices_OnBatchEditCellValueChanged(sender, args) {
                    if (args.get_row().id.toString().indexOf("-") == -1) {
                        if (args.get_columnUniqueName() == "ast_id" || args.get_columnUniqueName() == "seq_numb" || args.get_columnUniqueName() == "eff_date" || args.get_columnUniqueName() == "term_date" || args.get_columnUniqueName() == "draft_by_edas" || args.get_columnUniqueName() == "adv_draft_days" || args.get_columnUniqueName() == "draft_by_payroll_prov" || args.get_columnUniqueName() == "supp_doc_req" || args.get_columnUniqueName() == "paid_out" || args.get_columnUniqueName() == "recepient_pty_id" || args.get_columnUniqueName() == "recepient_add_id" || args.get_columnUniqueName() == "pay_sch_days" || args.get_columnUniqueName() == "pay_methods" || args.get_columnUniqueName() == "include_for_fee_calc" || args.get_columnUniqueName() == "remarks") {
                            var dataItem = args.get_row().control;
                            var grp_aso_id = dataItem.getDataKeyValue("grp_aso_id");
                            var OldAst_id = "";
                            var OldSeq_numb = dataItem.getDataKeyValue("seq_numb");
                            var OldEffDate = "";
                            var OldTermDate = "";
                            var OldDraft_By_Edas = dataItem.getDataKeyValue("draft_by_edas");
                            var OldAdv_Draft_Days = dataItem.getDataKeyValue("adv_draft_days");
                            var OldDraft_By_Payroll_Prov = dataItem.getDataKeyValue("draft_by_payroll_prov");
                            var OldSupp_Doc_Req = dataItem.getDataKeyValue("supp_doc_req");
                            var OldPaidOut = dataItem.getDataKeyValue("paid_out");
                            var OldRecepient_Pty_Id = "";
                            var OldRecepient_Add_Id = "";
                            var OldPay_Sch_Days = dataItem.getDataKeyValue("pay_sch_days");
                            var OldPay_Methods = dataItem.getDataKeyValue("pay_methods");
                            var OldInclude_For_Fee_Calc = dataItem.getDataKeyValue("include_for_fee_calc");
                            var OldRemarks = "";

                            if (dataItem.getDataKeyValue("ast_id") != null)
                                OldAst_id = dataItem.getDataKeyValue("ast_id");

                            if (dataItem.getDataKeyValue("eff_date") != null)
                                OldEffDate = new Date(dataItem.getDataKeyValue("eff_date")).format("MM-dd-yyyy");

                            if (dataItem.getDataKeyValue("term_date") != null)
                                OldTermDate = new Date(dataItem.getDataKeyValue("term_date")).format("MM-dd-yyyy");

                            if (dataItem.getDataKeyValue("recepient_pty_id") != null)
                                OldRecepient_Pty_Id = dataItem.getDataKeyValue("recepient_pty_id");

                            if (dataItem.getDataKeyValue("recepient_add_id") != null)
                                OldRecepient_Add_Id = dataItem.getDataKeyValue("recepient_add_id");

                            if (dataItem.getDataKeyValue("remarks") != null)
                                OldRemarks = dataItem.getDataKeyValue("remarks");

                            //ast_id
                            if (args.get_columnUniqueName() == "ast_id") {
                                var NewAst_id = args.get_editorValue().toUpperCase();
                                var NewSeq_numb = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "seq_numb"));
                                var NewEffDate = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "eff_date"));
                                var NewTermDate = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "term_date"));
                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "draft_by_edas")) == true)
                                    NewDraft_By_Edas = "Y";
                                else
                                    NewDraft_By_Edas = "N";

                                var NewAdv_Draft_Days = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "adv_draft_days"))
                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "draft_by_payroll_prov")) == true)
                                    NewDraft_By_Payroll_Prov = "Y";
                                else
                                    NewDraft_By_Payroll_Prov = "N";

                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "supp_doc_req")) == true)
                                    NewSupp_Doc_Req = "Y";
                                else
                                    NewSupp_Doc_Req = "N";

                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "paid_out")) == true)
                                    NewPaid_Out = "Y";
                                else
                                    NewPaid_Out = "N";

                                var NewRecepient_Pty_Id = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "recepient_pty_id"));
                                var NewRecepient_Add_Id = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "recepient_add_id"));
                                var NewPay_Sch_Days = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "pay_sch_days"));
                                var NewPay_Methods = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "pay_methods"));

                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "include_for_fee_calc")) == true)
                                    NewInclude_For_Fee_Calc = "Y";
                                else
                                    NewInclude_For_Fee_Calc = "N";
                                var NewRemarks = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "remarks"));
                            }

                            //seq_numb
                            if (args.get_columnUniqueName() == "seq_numb") {
                                var NewAst_id = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "ast_id"));
                                var NewSeq_numb = args.get_editorValue().toUpperCase();
                                var NewEffDate = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "eff_date"));
                                var NewTermDate = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "term_date"));
                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "draft_by_edas")) == true)
                                    NewDraft_By_Edas = "Y";
                                else
                                    NewDraft_By_Edas = "N";

                                var NewAdv_Draft_Days = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "adv_draft_days"))
                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "draft_by_payroll_prov")) == true)
                                    NewDraft_By_Payroll_Prov = "Y";
                                else
                                    NewDraft_By_Payroll_Prov = "N";

                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "supp_doc_req")) == true)
                                    NewSupp_Doc_Req = "Y";
                                else
                                    NewSupp_Doc_Req = "N";

                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "paid_out")) == true)
                                    NewPaid_Out = "Y";
                                else
                                    NewPaid_Out = "N";

                                var NewRecepient_Pty_Id = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "recepient_pty_id"));
                                var NewRecepient_Add_Id = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "recepient_add_id"));
                                var NewPay_Sch_Days = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "pay_sch_days"));
                                var NewPay_Methods = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "pay_methods"));

                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "include_for_fee_calc")) == true)
                                    NewInclude_For_Fee_Calc = "Y";
                                else
                                    NewInclude_For_Fee_Calc = "N";
                                var NewRemarks = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "remarks"));
                            }

                            //eff_date
                            if (args.get_columnUniqueName() == "eff_date") {
                                var NewAst_id = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "ast_id"));
                                var NewSeq_numb = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "seq_numb"));
                                var NewEffDate = args.get_editorValue().toUpperCase();
                                var NewTermDate = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "term_date"));
                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "draft_by_edas")) == true)
                                    NewDraft_By_Edas = "Y";
                                else
                                    NewDraft_By_Edas = "N";

                                var NewAdv_Draft_Days = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "adv_draft_days"))
                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "draft_by_payroll_prov")) == true)
                                    NewDraft_By_Payroll_Prov = "Y";
                                else
                                    NewDraft_By_Payroll_Prov = "N";

                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "supp_doc_req")) == true)
                                    NewSupp_Doc_Req = "Y";
                                else
                                    NewSupp_Doc_Req = "N";

                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "paid_out")) == true)
                                    NewPaid_Out = "Y";
                                else
                                    NewPaid_Out = "N";

                                var NewRecepient_Pty_Id = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "recepient_pty_id"));
                                var NewRecepient_Add_Id = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "recepient_add_id"));
                                var NewPay_Sch_Days = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "pay_sch_days"));
                                var NewPay_Methods = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "pay_methods"));

                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "include_for_fee_calc")) == true)
                                    NewInclude_For_Fee_Calc = "Y";
                                else
                                    NewInclude_For_Fee_Calc = "N";
                                var NewRemarks = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "remarks"));
                            }

                            //term_date
                            if (args.get_columnUniqueName() == "term_date") {
                                var NewAst_id = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "ast_id"));
                                var NewSeq_numb = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "seq_numb"));
                                var NewEffDate = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "eff_date"));
                                var NewTermDate = args.get_editorValue().toUpperCase();
                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "draft_by_edas")) == true)
                                    NewDraft_By_Edas = "Y";
                                else
                                    NewDraft_By_Edas = "N";

                                var NewAdv_Draft_Days = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "adv_draft_days"))
                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "draft_by_payroll_prov")) == true)
                                    NewDraft_By_Payroll_Prov = "Y";
                                else
                                    NewDraft_By_Payroll_Prov = "N";

                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "supp_doc_req")) == true)
                                    NewSupp_Doc_Req = "Y";
                                else
                                    NewSupp_Doc_Req = "N";

                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "paid_out")) == true)
                                    NewPaid_Out = "Y";
                                else
                                    NewPaid_Out = "N";

                                var NewRecepient_Pty_Id = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "recepient_pty_id"));
                                var NewRecepient_Add_Id = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "recepient_add_id"));
                                var NewPay_Sch_Days = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "pay_sch_days"));
                                var NewPay_Methods = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "pay_methods"));

                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "include_for_fee_calc")) == true)
                                    NewInclude_For_Fee_Calc = "Y";
                                else
                                    NewInclude_For_Fee_Calc = "N";
                                var NewRemarks = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "remarks"));
                            }

                            //draft_by_edas
                            if (args.get_columnUniqueName() == "draft_by_edas") {
                                var NewAst_id = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "ast_id"));
                                var NewSeq_numb = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "seq_numb"));
                                var NewEffDate = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "eff_date"));
                                var NewTermDate = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "term_date"));
                                if (args.get_editorValue() == true)
                                    NewDraft_By_Edas = "Y";
                                else
                                    NewDraft_By_Edas = "N";

                                var NewAdv_Draft_Days = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "adv_draft_days"))
                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "draft_by_payroll_prov")) == true)
                                    NewDraft_By_Payroll_Prov = "Y";
                                else
                                    NewDraft_By_Payroll_Prov = "N";

                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "supp_doc_req")) == true)
                                    NewSupp_Doc_Req = "Y";
                                else
                                    NewSupp_Doc_Req = "N";

                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "paid_out")) == true)
                                    NewPaid_Out = "Y";
                                else
                                    NewPaid_Out = "N";

                                var NewRecepient_Pty_Id = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "recepient_pty_id"));
                                var NewRecepient_Add_Id = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "recepient_add_id"));
                                var NewPay_Sch_Days = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "pay_sch_days"));
                                var NewPay_Methods = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "pay_methods"));

                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "include_for_fee_calc")) == true)
                                    NewInclude_For_Fee_Calc = "Y";
                                else
                                    NewInclude_For_Fee_Calc = "N";
                                var NewRemarks = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "remarks"));
                            }

                            //adv_draft_days
                            if (args.get_columnUniqueName() == "adv_draft_days") {
                                var NewAst_id = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "ast_id"));
                                var NewSeq_numb = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "seq_numb"));
                                var NewEffDate = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "eff_date"));
                                var NewTermDate = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "term_date"));
                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "draft_by_edas")) == true)
                                    NewDraft_By_Edas = "Y";
                                else
                                    NewDraft_By_Edas = "N";

                                var NewAdv_Draft_Days = args.get_editorValue().toUpperCase();
                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "draft_by_payroll_prov")) == true)
                                    NewDraft_By_Payroll_Prov = "Y";
                                else
                                    NewDraft_By_Payroll_Prov = "N";

                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "supp_doc_req")) == true)
                                    NewSupp_Doc_Req = "Y";
                                else
                                    NewSupp_Doc_Req = "N";

                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "paid_out")) == true)
                                    NewPaid_Out = "Y";
                                else
                                    NewPaid_Out = "N";

                                var NewRecepient_Pty_Id = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "recepient_pty_id"));
                                var NewRecepient_Add_Id = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "recepient_add_id"));
                                var NewPay_Sch_Days = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "pay_sch_days"));
                                var NewPay_Methods = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "pay_methods"));

                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "include_for_fee_calc")) == true)
                                    NewInclude_For_Fee_Calc = "Y";
                                else
                                    NewInclude_For_Fee_Calc = "N";
                                var NewRemarks = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "remarks"));
                            }

                            //draft_by_payroll_prov
                            if (args.get_columnUniqueName() == "draft_by_payroll_prov") {
                                var NewAst_id = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "ast_id"));
                                var NewSeq_numb = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "seq_numb"));
                                var NewEffDate = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "eff_date"));
                                var NewTermDate = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "term_date"));
                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "draft_by_edas")) == true)
                                    NewDraft_By_Edas = "Y";
                                else
                                    NewDraft_By_Edas = "N";

                                var NewAdv_Draft_Days = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "adv_draft_days"))
                                if (args.get_editorValue() == true)
                                    NewDraft_By_Payroll_Prov = "Y";
                                else
                                    NewDraft_By_Payroll_Prov = "N";

                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "supp_doc_req")) == true)
                                    NewSupp_Doc_Req = "Y";
                                else
                                    NewSupp_Doc_Req = "N";

                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "paid_out")) == true)
                                    NewPaid_Out = "Y";
                                else
                                    NewPaid_Out = "N";

                                var NewRecepient_Pty_Id = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "recepient_pty_id"));
                                var NewRecepient_Add_Id = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "recepient_add_id"));
                                var NewPay_Sch_Days = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "pay_sch_days"));
                                var NewPay_Methods = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "pay_methods"));

                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "include_for_fee_calc")) == true)
                                    NewInclude_For_Fee_Calc = "Y";
                                else
                                    NewInclude_For_Fee_Calc = "N";
                                var NewRemarks = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "remarks"));
                            }

                            //supp_doc_req
                            if (args.get_columnUniqueName() == "supp_doc_req") {
                                var NewAst_id = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "ast_id"));
                                var NewSeq_numb = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "seq_numb"));
                                var NewEffDate = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "eff_date"));
                                var NewTermDate = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "term_date"));
                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "draft_by_edas")) == true)
                                    NewDraft_By_Edas = "Y";
                                else
                                    NewDraft_By_Edas = "N";

                                var NewAdv_Draft_Days = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "adv_draft_days"))
                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "draft_by_payroll_prov")) == true)
                                    NewDraft_By_Payroll_Prov = "Y";
                                else
                                    NewDraft_By_Payroll_Prov = "N";

                                if (args.get_editorValue() == true)
                                    NewSupp_Doc_Req = "Y";
                                else
                                    NewSupp_Doc_Req = "N";

                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "paid_out")) == true)
                                    NewPaid_Out = "Y";
                                else
                                    NewPaid_Out = "N";

                                var NewRecepient_Pty_Id = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "recepient_pty_id"));
                                var NewRecepient_Add_Id = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "recepient_add_id"));
                                var NewPay_Sch_Days = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "pay_sch_days"));
                                var NewPay_Methods = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "pay_methods"));

                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "include_for_fee_calc")) == true)
                                    NewInclude_For_Fee_Calc = "Y";
                                else
                                    NewInclude_For_Fee_Calc = "N";
                                var NewRemarks = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "remarks"));
                            }

                            //paid_out
                            if (args.get_columnUniqueName() == "paid_out") {
                                var NewAst_id = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "ast_id"));
                                var NewSeq_numb = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "seq_numb"));
                                var NewEffDate = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "eff_date"));
                                var NewTermDate = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "term_date"));
                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "draft_by_edas")) == true)
                                    NewDraft_By_Edas = "Y";
                                else
                                    NewDraft_By_Edas = "N";

                                var NewAdv_Draft_Days = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "adv_draft_days"))
                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "draft_by_payroll_prov")) == true)
                                    NewDraft_By_Payroll_Prov = "Y";
                                else
                                    NewDraft_By_Payroll_Prov = "N";

                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "supp_doc_req")) == true)
                                    NewSupp_Doc_Req = "Y";
                                else
                                    NewSupp_Doc_Req = "N";

                                if (args.get_editorValue() == true)
                                    NewPaid_Out = "Y";
                                else
                                    NewPaid_Out = "N";

                                var NewRecepient_Pty_Id = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "recepient_pty_id"));
                                var NewRecepient_Add_Id = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "recepient_add_id"));
                                var NewPay_Sch_Days = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "pay_sch_days"));
                                var NewPay_Methods = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "pay_methods"));

                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "include_for_fee_calc")) == true)
                                    NewInclude_For_Fee_Calc = "Y";
                                else
                                    NewInclude_For_Fee_Calc = "N";
                                var NewRemarks = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "remarks"));
                            }

                            //recepient_pty_id
                            if (args.get_columnUniqueName() == "recepient_pty_id") {
                                var NewAst_id = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "ast_id"));
                                var NewSeq_numb = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "seq_numb"));
                                var NewEffDate = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "eff_date"));
                                var NewTermDate = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "term_date"));
                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "draft_by_edas")) == true)
                                    NewDraft_By_Edas = "Y";
                                else
                                    NewDraft_By_Edas = "N";

                                var NewAdv_Draft_Days = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "adv_draft_days"))
                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "draft_by_payroll_prov")) == true)
                                    NewDraft_By_Payroll_Prov = "Y";
                                else
                                    NewDraft_By_Payroll_Prov = "N";

                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "supp_doc_req")) == true)
                                    NewSupp_Doc_Req = "Y";
                                else
                                    NewSupp_Doc_Req = "N";

                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "paid_out")) == true)
                                    NewPaid_Out = "Y";
                                else
                                    NewPaid_Out = "N";

                                var NewRecepient_Pty_Id = args.get_editorValue().toUpperCase();
                                var NewRecepient_Add_Id = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "recepient_add_id"));
                                var NewPay_Sch_Days = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "pay_sch_days"));
                                var NewPay_Methods = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "pay_methods"));

                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "include_for_fee_calc")) == true)
                                    NewInclude_For_Fee_Calc = "Y";
                                else
                                    NewInclude_For_Fee_Calc = "N";
                                var NewRemarks = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "remarks"));
                            }

                            //recepient_add_id
                            if (args.get_columnUniqueName() == "recepient_add_id") {
                                var NewAst_id = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "ast_id"));
                                var NewSeq_numb = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "seq_numb"));
                                var NewEffDate = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "eff_date"));
                                var NewTermDate = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "term_date"));
                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "draft_by_edas")) == true)
                                    NewDraft_By_Edas = "Y";
                                else
                                    NewDraft_By_Edas = "N";

                                var NewAdv_Draft_Days = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "adv_draft_days"))
                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "draft_by_payroll_prov")) == true)
                                    NewDraft_By_Payroll_Prov = "Y";
                                else
                                    NewDraft_By_Payroll_Prov = "N";

                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "supp_doc_req")) == true)
                                    NewSupp_Doc_Req = "Y";
                                else
                                    NewSupp_Doc_Req = "N";

                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "paid_out")) == true)
                                    NewPaid_Out = "Y";
                                else
                                    NewPaid_Out = "N";

                                var NewRecepient_Pty_Id = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "recepient_pty_id"));
                                var NewRecepient_Add_Id = args.get_editorValue().toUpperCase();
                                var NewPay_Sch_Days = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "pay_sch_days"));
                                var NewPay_Methods = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "pay_methods"));

                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "include_for_fee_calc")) == true)
                                    NewInclude_For_Fee_Calc = "Y";
                                else
                                    NewInclude_For_Fee_Calc = "N";
                                var NewRemarks = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "remarks"));
                            }

                            //pay_sch_days
                            if (args.get_columnUniqueName() == "pay_sch_days") {
                                var NewAst_id = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "ast_id"));
                                var NewSeq_numb = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "seq_numb"));
                                var NewEffDate = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "eff_date"));
                                var NewTermDate = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "term_date"));
                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "draft_by_edas")) == true)
                                    NewDraft_By_Edas = "Y";
                                else
                                    NewDraft_By_Edas = "N";

                                var NewAdv_Draft_Days = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "adv_draft_days"))
                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "draft_by_payroll_prov")) == true)
                                    NewDraft_By_Payroll_Prov = "Y";
                                else
                                    NewDraft_By_Payroll_Prov = "N";

                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "supp_doc_req")) == true)
                                    NewSupp_Doc_Req = "Y";
                                else
                                    NewSupp_Doc_Req = "N";

                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "paid_out")) == true)
                                    NewPaid_Out = "Y";
                                else
                                    NewPaid_Out = "N";

                                var NewRecepient_Pty_Id = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "recepient_pty_id"));
                                var NewRecepient_Add_Id = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "recepient_add_id"));
                                var NewPay_Sch_Days = args.get_editorValue().toUpperCase();
                                var NewPay_Methods = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "pay_methods"));

                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "include_for_fee_calc")) == true)
                                    NewInclude_For_Fee_Calc = "Y";
                                else
                                    NewInclude_For_Fee_Calc = "N";
                                var NewRemarks = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "remarks"));
                            }

                            //pay_methods
                            if (args.get_columnUniqueName() == "pay_methods") {
                                var NewAst_id = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "ast_id"));
                                var NewSeq_numb = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "seq_numb"));
                                var NewEffDate = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "eff_date"));
                                var NewTermDate = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "term_date"));
                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "draft_by_edas")) == true)
                                    NewDraft_By_Edas = "Y";
                                else
                                    NewDraft_By_Edas = "N";

                                var NewAdv_Draft_Days = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "adv_draft_days"))
                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "draft_by_payroll_prov")) == true)
                                    NewDraft_By_Payroll_Prov = "Y";
                                else
                                    NewDraft_By_Payroll_Prov = "N";

                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "supp_doc_req")) == true)
                                    NewSupp_Doc_Req = "Y";
                                else
                                    NewSupp_Doc_Req = "N";

                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "paid_out")) == true)
                                    NewPaid_Out = "Y";
                                else
                                    NewPaid_Out = "N";

                                var NewRecepient_Pty_Id = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "recepient_pty_id"));
                                var NewRecepient_Add_Id = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "recepient_add_id"));
                                var NewPay_Sch_Days = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "pay_sch_days"));
                                var NewPay_Methods = args.get_editorValue().toUpperCase();

                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "include_for_fee_calc")) == true)
                                    NewInclude_For_Fee_Calc = "Y";
                                else
                                    NewInclude_For_Fee_Calc = "N";
                                var NewRemarks = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "remarks"));
                            }

                            //include_for_fee_calc
                            if (args.get_columnUniqueName() == "include_for_fee_calc") {
                                var NewAst_id = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "ast_id"));
                                var NewSeq_numb = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "seq_numb"));
                                var NewEffDate = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "eff_date"));
                                var NewTermDate = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "term_date"));
                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "draft_by_edas")) == true)
                                    NewDraft_By_Edas = "Y";
                                else
                                    NewDraft_By_Edas = "N";

                                var NewAdv_Draft_Days = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "adv_draft_days"))
                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "draft_by_payroll_prov")) == true)
                                    NewDraft_By_Payroll_Prov = "Y";
                                else
                                    NewDraft_By_Payroll_Prov = "N";

                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "supp_doc_req")) == true)
                                    NewSupp_Doc_Req = "Y";
                                else
                                    NewSupp_Doc_Req = "N";

                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "paid_out")) == true)
                                    NewPaid_Out = "Y";
                                else
                                    NewPaid_Out = "N";

                                var NewRecepient_Pty_Id = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "recepient_pty_id"));
                                var NewRecepient_Add_Id = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "recepient_add_id"));
                                var NewPay_Sch_Days = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "pay_sch_days"));
                                var NewPay_Methods = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "pay_methods"));

                                if (args.get_editorValue() == true)
                                    NewInclude_For_Fee_Calc = "Y";
                                else
                                    NewInclude_For_Fee_Calc = "N";
                                var NewRemarks = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "remarks"));
                            }

                            //remarks
                            if (args.get_columnUniqueName() == "remarks") {
                                var NewAst_id = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "ast_id"));
                                var NewSeq_numb = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "seq_numb"));
                                var NewEffDate = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "eff_date"));
                                var NewTermDate = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "term_date"));
                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "draft_by_edas")) == true)
                                    NewDraft_By_Edas = "Y";
                                else
                                    NewDraft_By_Edas = "N";

                                var NewAdv_Draft_Days = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "adv_draft_days"))
                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "draft_by_payroll_prov")) == true)
                                    NewDraft_By_Payroll_Prov = "Y";
                                else
                                    NewDraft_By_Payroll_Prov = "N";

                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "supp_doc_req")) == true)
                                    NewSupp_Doc_Req = "Y";
                                else
                                    NewSupp_Doc_Req = "N";

                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "paid_out")) == true)
                                    NewPaid_Out = "Y";
                                else
                                    NewPaid_Out = "N";

                                var NewRecepient_Pty_Id = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "recepient_pty_id"));
                                var NewRecepient_Add_Id = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "recepient_add_id"));
                                var NewPay_Sch_Days = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "pay_sch_days"));
                                var NewPay_Methods = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "pay_methods"));

                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "include_for_fee_calc")) == true)
                                    NewInclude_For_Fee_Calc = "Y";
                                else
                                    NewInclude_For_Fee_Calc = "N";
                                var NewRemarks = args.get_editorValue().toUpperCase();
                            }

                            if (NewAst_id == null)
                                NewAst_id = "";

                            if (NewRecepient_Pty_Id == null)
                                NewRecepient_Pty_Id = "";

                            if (NewRecepient_Add_Id == null)
                                NewRecepient_Add_Id = "";

                            var rlbAsoServices = $find("<%= rlbAsoServices.ClientID  %>");
                            var matchItem = rlbAsoServices.findItemByValue(grp_aso_id);
                            if (matchItem == null) {
                                var item = new Telerik.Web.UI.RadListBoxItem();
                                item.set_text(NewAst_id + "|" + NewSeq_numb + "|" + NewEffDate + "|" + NewTermDate + "|" + NewDraft_By_Edas + "|" + NewAdv_Draft_Days + "|" + NewDraft_By_Payroll_Prov + "|" + NewSupp_Doc_Req + "|" + NewPaid_Out + "|" + NewRecepient_Pty_Id + "|" + NewRecepient_Add_Id + "|" + NewPay_Sch_Days + "|" + NewPay_Methods + "|" + NewInclude_For_Fee_Calc + "|" + NewRemarks)
                                item.set_value(grp_aso_id);
                                rlbAsoServices.trackChanges();
                                rlbAsoServices.get_items().add(item);
                                rlbAsoServices.commitChanges();
                            }
                            else {
                                if (NewAst_id != OldAst_id || NewSeq_numb != OldSeq_numb || NewEffDate != OldEffDate || NewTermDate != OldTermDate || NewDraft_By_Edas != OldDraft_By_Edas || NewAdv_Draft_Days != OldAdv_Draft_Days || NewDraft_By_Payroll_Prov != OldDraft_By_Payroll_Prov || NewSupp_Doc_Req != OldSupp_Doc_Req || NewPaid_Out != OldPaidOut || NewRecepient_Pty_Id != OldRecepient_Pty_Id || NewRecepient_Add_Id != OldRecepient_Add_Id || NewPay_Sch_Days != OldPay_Sch_Days || NewPay_Methods != OldPay_Methods || NewInclude_For_Fee_Calc != OldInclude_For_Fee_Calc || NewRemarks != OldRemarks) {
                                    matchItem.set_text(NewAst_id + "|" + NewSeq_numb + "|" + NewEffDate + "|" + NewTermDate + "|" + NewDraft_By_Edas + "|" + NewAdv_Draft_Days + "|" + NewDraft_By_Payroll_Prov + "|" + NewSupp_Doc_Req + "|" + NewPaid_Out + "|" + NewRecepient_Pty_Id + "|" + NewRecepient_Add_Id + "|" + NewPay_Sch_Days + "|" + NewPay_Methods + "|" + NewInclude_For_Fee_Calc + "|" + NewRemarks)
                                }
                                else {
                                    rlbAsoServices.trackChanges();
                                    rlbAsoServices.get_items().remove(matchItem);
                                    rlbAsoServices.commitChanges();
                                }
                            }
                        }
                    }
                    else { }
                }

                function rgAsoServices_OnBatchEditClosed(sender, args) {
                    var rowIndex = args.get_row().control.get_itemIndexHierarchical();

                    if (args.get_columnUniqueName() == "recepient_add_id") {
                        var cbPaidOut = $find("rgAsoServices").get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(args.get_row().control, "paid_out"));
                        var rtbrecepient_pty_id = $find("rgAsoServices").get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(args.get_row().control, "recepient_pty_id"));
                        var rtbrecepient_add_id = $find("rgAsoServices").get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(args.get_row().control, "recepient_add_id"));
                        if (cbPaidOut == true) {
                            if (rtbrecepient_pty_id == "" || rtbrecepient_add_id == "") {
                                alert("Please enter recipient information");
                                alertRecipientFlag = "Y";
                                setTimeout(function () {
                                    $find("<%= rgAsoServices.ClientID%>").get_batchEditingManager().openRowForEdit(args.get_row());
                                }, 110);
                            }
                        }
                        else
                            alertRecipientFlag = "N";

                    }
                    rgAsoServices_OnGridCreated($find("<%= rgAsoServices.ClientID %>"), '');
                }

                function rgAsoServicesAddNewButton_OnClientClick(sender, args) {
                    if (document.getElementById("<%= hfAsoGroupID.ClientID %>").value == "") {
                        alert("Please select Group");
                        return false;
                    }
                    if ($find("<%= rgPayCycle.ClientID %>").get_masterTableView().get_dataItems().length != 0) {
                        if (($find("<%= rgPayCycle.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) || ($find("<%= rgPayCycle.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgPayCycle.ClientID %>").get_masterTableView()) == true)) {
                            alert("Please save or cancel the changes");
                            return false;
                        }
                    }
                    if ($find("rgPayCycle").get_selectedItems().length == 0) {
                        alert("Please select Payroll Record");
                        return false;
                    }
                    AsoLeftClick = "Y";
                    $find("<%= rgAsoServices.ClientID %>").get_batchEditingManager().addNewRecord($find("<%= rgAsoServices.ClientID %>").get_masterTableView());
                    AsoLeftClick = "N";
                    $get($find("<%= rgAsoServices.ClientID %>").get_id() + "_Frozen").scrollLeft = 0
                    return false;
                }

                function ibAsoSaveChanges_OnClientClick(sender, args) {
                    if ($find("<%= rgPayCycle.ClientID %>").get_masterTableView().get_dataItems().length != 0) {
                        if (($find("<%= rgPayCycle.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) || ($find("<%= rgPayCycle.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgPayCycle.ClientID %>").get_masterTableView()) == true)) {
                            alert("Please save or cancel the changes");
                            return false;
                        }
                    }
                    var rgAsoServices = $find("<%= rgAsoServices.ClientID %>");
                    if (rgAsoServices.get_batchEditingManager().get_currentlyEditedRow() != null) {
                        return false;
                    }
                    if (!rgAsoServices.get_batchEditingManager().hasChanges(rgAsoServices.get_masterTableView())) {
                        alert("No changes to save.");
                        return false;
                    }
                    else {
                        if (rgAsoServices.get_batchEditingManager().hasChanges(rgAsoServices.get_masterTableView()) == true) {
                            if (FormAsoServiceXML() == false) {
                                return false;
                            }
                            $find("<%= ralpAsoGroupSetup.ClientID  %>").show("<%= tblAsoGroupSetup.ClientID %>");
                            PageMethods.InsUpDelAsoServices("<ser_recs>" + AsoServiceXML + "</ser_recs>", InsUpDelAsoServiceSuccess, InsUpDelAsoServiceFailure);
                        }
                        return false;
                    }
                }

                function InsUpDelAsoServiceSuccess(result) {
                    if (result == "SUCCESS") {
                        ClearBatchEditingChanges($find("<%= rgAsoServices.ClientID %>"));
                        $find("<%= ralpAsoGroupSetup.ClientID  %>").hide("<%= tblAsoGroupSetup.ClientID %>");
                        BindAsoServices();
                    }
                    else {
                        $find("<%= ralpAsoGroupSetup.ClientID  %>").hide("<%= tblAsoGroupSetup.ClientID %>");
                        alert(result);
                    }
                }

                function InsUpDelAsoServiceFailure(result) {
                    $find("<%= ralpAsoGroupSetup.ClientID  %>").hide("<%= tblAsoGroupSetup.ClientID %>");
                    alert(result.get_message());
                }

                function ibAsoCancelChanges_OnClientClick(sender, args) {
                    if ($find("<%= rgPayCycle.ClientID %>").get_masterTableView().get_dataItems().length != 0) {
                        if (($find("<%= rgPayCycle.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) || ($find("<%= rgPayCycle.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgPayCycle.ClientID %>").get_masterTableView()) == true)) {
                            alert("Please save or cancel the changes");
                            return false;
                        }
                    }
                    if ($find("<%= rgAsoServices.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgAsoServices.ClientID %>").get_masterTableView()) == true) {
                        if (!confirm("There are unsaved changes. Are you sure you want to continue?")) {
                            return false;
                        }
                    }
                    ClearBatchEditingChanges($find("<%= rgAsoServices.ClientID %>"));
                    DeleteNegativeIndexItem($find("<%= rgAsoServices.ClientID %>"));
                    BindAsoServices();
                    return false;
                }

                function FormAsoServiceXML() {
                    AsoServiceXML = "";
                    //Update Items
                    var rlbAsoServices = $find("<%= rlbAsoServices.ClientID %>");
                    var listBoxItemCnt = rlbAsoServices.get_items().get_count();
                    for (listItemIndex = 0; listItemIndex < listBoxItemCnt; listItemIndex++) {
                        var item = rlbAsoServices.getItem(listItemIndex);
                        AppendAsoServiceXML(item.get_value(), item.get_text().split("|")[1], item.get_text().split("|")[2], item.get_text().split("|")[3], item.get_text().split("|")[4], item.get_text().split("|")[5], item.get_text().split("|")[6], item.get_text().split("|")[7], item.get_text().split("|")[8], item.get_text().split("|")[9], item.get_text().split("|")[11], item.get_text().split("|")[12], item.get_text().split("|")[13], item.get_text().split("|")[14], item.get_text().split("|")[0], item.get_text().split("|")[10], 'UPDATE');
                    }
                    //Insert Items
                    var masterTableView = $find("<%= rgAsoServices.ClientID %>").get_masterTableView();
                    var rgAsoServices = $find("<%= rgAsoServices.ClientID %>");
                    var dataItemCount = masterTableView.get_dataItems().length;
                    for (var itemIndex = 0; itemIndex < dataItemCount; itemIndex++) {
                        var dataItem = masterTableView.get_dataItems()[itemIndex];
                        if (dataItem.get_itemIndexHierarchical() < 0) {
                            var ast_id, seq_numb, eff_date, term_date, draft_by_edas, adv_draft_days, draft_by_payroll_prov, supp_doc_req, paid_out, recepient_pty_id, recepient_add_id, pay_sch_days, pay_methods, include_for_fee_calc, remarks;
                            var ast_id_cell, seq_numb_cell, eff_date_cell, term_date_cell, draft_by_edas_cell, adv_draft_days_cell, draft_by_payroll_prov_cell, supp_doc_req_cell, paid_out_cell, recepient_pty_id_cell, recepient_add_id_cell, pay_sch_days_cell, pay_methods_cell, include_for_fee_calc_cell, remarks_cell;
                            ast_id_cell = dataItem.get_cell("ast_id");
                            ast_id = rgAsoServices.get_batchEditingManager().getCellValue(ast_id_cell);
                            seq_numb_cell = dataItem.get_cell("seq_numb");
                            seq_numb = rgAsoServices.get_batchEditingManager().getCellValue(seq_numb_cell);
                            eff_date_cell = dataItem.get_cell("eff_date");
                            eff_date = rgAsoServices.get_batchEditingManager().getCellValue(eff_date_cell);
                            term_date_cell = dataItem.get_cell("term_date");
                            term_date = rgAsoServices.get_batchEditingManager().getCellValue(term_date_cell);
                            draft_by_edas_cell = dataItem.get_cell("draft_by_edas");
                            if (rgAsoServices.get_batchEditingManager().getCellValue(draft_by_edas_cell) == true)
                                draft_by_edas = "Y";
                            else
                                draft_by_edas = "N";
                            adv_draft_days_cell = dataItem.get_cell("adv_draft_days");
                            adv_draft_days = rgAsoServices.get_batchEditingManager().getCellValue(adv_draft_days_cell);
                            draft_by_payroll_prov_cell = dataItem.get_cell("draft_by_payroll_prov");
                            if (rgAsoServices.get_batchEditingManager().getCellValue(draft_by_payroll_prov_cell) == true)
                                draft_by_payroll_prov = "Y";
                            else
                                draft_by_payroll_prov = "N";
                            supp_doc_req_cell = dataItem.get_cell("supp_doc_req");
                            if (rgAsoServices.get_batchEditingManager().getCellValue(supp_doc_req_cell) == true)
                                supp_doc_req = "Y";
                            else
                                supp_doc_req = "N";
                            paid_out_cell = dataItem.get_cell("paid_out");
                            if (rgAsoServices.get_batchEditingManager().getCellValue(paid_out_cell) == true)
                                paid_out = "Y";
                            else
                                paid_out = "N";
                            recepient_pty_id_cell = dataItem.get_cell("recepient_pty_id");
                            recepient_pty_id = rgAsoServices.get_batchEditingManager().getCellValue(recepient_pty_id_cell);
                            recepient_add_id_cell = dataItem.get_cell("recepient_add_id");
                            recepient_add_id = rgAsoServices.get_batchEditingManager().getCellValue(recepient_add_id_cell);
                            pay_sch_days_cell = dataItem.get_cell("pay_sch_days");
                            pay_sch_days = rgAsoServices.get_batchEditingManager().getCellValue(pay_sch_days_cell);
                            pay_methods_cell = dataItem.get_cell("pay_methods");
                            pay_methods = rgAsoServices.get_batchEditingManager().getCellValue(pay_methods_cell);
                            include_for_fee_calc_cell = dataItem.get_cell("include_for_fee_calc");
                            if (rgAsoServices.get_batchEditingManager().getCellValue(include_for_fee_calc_cell) == true)
                                include_for_fee_calc = "Y";
                            else
                                include_for_fee_calc = "N";
                            remarks_cell = dataItem.get_cell("remarks");
                            remarks = rgAsoServices.get_batchEditingManager().getCellValue(remarks_cell);

                            AppendAsoServiceXML("", seq_numb, eff_date, term_date, draft_by_edas, adv_draft_days, draft_by_payroll_prov, supp_doc_req, paid_out, recepient_pty_id, pay_sch_days, pay_methods, include_for_fee_calc, remarks, ast_id, recepient_add_id, 'INSERT')
                        }
                        else
                            break;
                    }
                }

                function AppendAsoServiceXML(grp_aso_id, seq_num, eff_date, term_date, draft_by_edas, adv_draft_days, draft_by_pay_prov, sup_doc_req, paid_out, rec_pty_id, pay_sch_days, pay_methods, inc_for_fee_calc, remarks, ast_id, recp_add_id, mode) {
                    if (eff_date != "")
                        eff_date = new Date(eff_date).format("dd-MMM-yyyy");
                    if (term_date != "")
                        term_date = new Date(term_date).format("dd-MMM-yyyy");
                    AsoServiceXML = AsoServiceXML + "<ser_rec><mode>" + mode + "</mode>";
                    AsoServiceXML = AsoServiceXML + "<grp_aso_id>" + grp_aso_id + "</grp_aso_id>";
                    AsoServiceXML = AsoServiceXML + "<grp_aso_pay_id>" + $find("<%= rgPayCycle.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("grp_aso_pay_id") + "</grp_aso_pay_id>";
                    AsoServiceXML = AsoServiceXML + "<seq_num>" + seq_num + "</seq_num>";
                    AsoServiceXML = AsoServiceXML + "<eff_date>" + eff_date + "</eff_date>";
                    AsoServiceXML = AsoServiceXML + "<term_date>" + term_date + "</term_date>";
                    AsoServiceXML = AsoServiceXML + "<draft_by_edas>" + draft_by_edas + "</draft_by_edas>";
                    AsoServiceXML = AsoServiceXML + "<adv_dft_days>" + adv_draft_days + "</adv_dft_days>";
                    AsoServiceXML = AsoServiceXML + "<dft_by_pay_prov>" + draft_by_pay_prov + "</dft_by_pay_prov>";
                    AsoServiceXML = AsoServiceXML + "<supp_doc_req>" + sup_doc_req + "</supp_doc_req>";
                    AsoServiceXML = AsoServiceXML + "<paid_out>" + paid_out + "</paid_out>";
                    AsoServiceXML = AsoServiceXML + "<recepient_pty_id>" + rec_pty_id + "</recepient_pty_id>";
                    AsoServiceXML = AsoServiceXML + "<paymt_sch_days>" + pay_sch_days + "</paymt_sch_days>";
                    AsoServiceXML = AsoServiceXML + "<paymt_method>" + pay_methods + "</paymt_method>";
                    AsoServiceXML = AsoServiceXML + "<incl_for_fee_calc>" + inc_for_fee_calc + "</incl_for_fee_calc>";
                    AsoServiceXML = AsoServiceXML + "<remarks>" + remarks + "</remarks>";
                    AsoServiceXML = AsoServiceXML + "<ast_id>" + ast_id + "</ast_id>";
                    AsoServiceXML = AsoServiceXML + "<recepient_add_id>" + recp_add_id + "</recepient_add_id></ser_rec>";
                }

                function DeleteAsoServicesRecord(sender) {
                    var grp_aso_id = sender.getAttribute("grp_aso_id");
                    var aso_code = sender.getAttribute("aso_code");
                    var rgAsoServices = $find("<%= rgAsoServices.ClientID %>");
                    if (confirm("Are you sure you want to delete the ASO Service - " + aso_code + "?")) {
                        if (rgAsoServices.get_batchEditingManager().hasChanges(rgAsoServices.get_masterTableView()) == false) {
                            AsoServiceXML = "";
                            AppendAsoServiceXML(grp_aso_id, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 'DELETE');
                            PageMethods.InsUpDelAsoServices("<ser_recs>" + AsoServiceXML + "</ser_recs>", InsUpDelAsoServiceSuccess, InsUpDelAsoServiceFailure);
                        }
                        else {
                            alert("Please save or cancel the changes");
                        }
                    }
                    return false;
                }

                function lnkAsoShowHideFilter_OnClientClick(sender) {
                    if ($find("<%= rgAsoServices.ClientID %>").get_masterTableView().get_dataItems().length != 0) {
                        if (($find("<%= rgAsoServices.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) || ($find("<%= rgAsoServices.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgAsoServices.ClientID %>").get_masterTableView()) == true)) {
                            alert("Please save or cancel changes.");
                            return false;
                        }
                    }
                    if ($find("<%= rgPayCycle.ClientID %>").get_masterTableView().get_dataItems().length != 0) {
                        if (($find("rgPayCycle").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) || ($find("<%= rgPayCycle.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgPayCycle.ClientID %>").get_masterTableView()) == true)) {
                            alert("Please save or cancel changes.");
                            return false;
                        }
                    }
                    if (sender.innerHTML == "Show Filter") {
                        $find("<%= rgAsoServices.ClientID%>").get_masterTableView().showFilterItem();
                        sender.innerHTML = "Hide Filter";
                        $telerik.findElement($find("<%= rgAsoServices.ClientID%>").get_element(), "lnkAsoClearFilter").style.display = "";
                        rgAsoServices_OnGridCreated($find("<%= rgAsoServices.ClientID %>"), '');
                    }
                    else {
                        $find("<%= rgAsoServices.ClientID%>").get_masterTableView().hideFilterItem();
                        sender.innerHTML = "Show Filter";
                        $telerik.findElement($find("<%= rgAsoServices.ClientID%>").get_element(), "lnkAsoClearFilter").style.display = "none";
                        ClearAsoServices();
                    }
                    return false;
                }

                function lnkAsoClearFilter_OnClientClick(sender) {
                    if ($find("<%= rgAsoServices.ClientID %>").get_masterTableView().get_dataItems().length != 0) {
                        if (($find("<%= rgAsoServices.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) || ($find("<%= rgAsoServices.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgAsoServices.ClientID %>").get_masterTableView()) == true)) {
                            alert("Please save or cancel changes.");
                            return false;
                        }
                        else
                            ClearAsoServices();
                    }
                    else if ($find("<%= rgPayCycle.ClientID %>").get_masterTableView().get_dataItems().length != 0) {
                        if (($find("rgPayCycle").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) || ($find("<%= rgPayCycle.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgPayCycle.ClientID %>").get_masterTableView()) == true)) {
                            alert("Please save or cancel changes.");
                            return false;
                        }
                        else
                            ClearAsoServices();
                    }
                    else
                        ClearAsoServices();
                    return false;
                }

                function ClearAsoServices() {
                    var rgAsoServices = $find("<%= rgAsoServices.ClientID%>");
                    var filterRow = $telerik.$(rgAsoServices.get_element()).find(".rgFilterRow");
                    $telerik.findElement(filterRow[0], "aso_code").value = "";
                    $telerik.findElement(filterRow[0], "seq_numb").value = "";
                    $telerik.findElement(filterRow[0], "eff_date").value = "";
                    $telerik.findElement(filterRow[0], "term_date").value = "";
                    $telerik.findControl(filterRow[0], "rcbASODraft").set_text("All");
                    $telerik.findElement(filterRow[0], "adv_draft_days").value = "";
                    $telerik.findControl(filterRow[0], "rcbPayDraft").set_text("All");
                    $telerik.findControl(filterRow[0], "rcbSupport").set_text("All");
                    $telerik.findControl(filterRow[0], "rcbPaidOut").set_text("All");
                    $telerik.findElement(filterRow[0], "pty_num").value = "";
                    $telerik.findElement(filterRow[0], "pty_name").value = "";
                    $telerik.findElement(filterRow[0], "pay_sch_days").value = "";
                    $telerik.findControl(filterRow[0], "rcbPaymentMethod").set_text("All");
                    $telerik.findControl(filterRow[0], "rcbFeeCalc").set_text("All");
                    $telerik.findElement(filterRow[0], "remarks").value = "";
                    $telerik.findElement(filterRow[0], "gl_account").value = "";
                    $telerik.findElement(filterRow[0], "description").value = "";
                    $telerik.findElement(filterRow[0], "grp_aso_id").value = "";
                    rgAsoServices.get_masterTableView().get_filterExpressions().clear();
                    BindAsoServices();
                }

                function imgASoRefresh_OnClientClick(sender, args) {
                    if ($find("<%= rgAsoServices.ClientID %>").get_masterTableView().get_dataItems().length != 0) {
                        if (($find("<%= rgAsoServices.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) || ($find("<%= rgAsoServices.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgAsoServices.ClientID %>").get_masterTableView()) == true)) {
                            alert("Please save or cancel changes.");
                            return false;
                        }
                    }
                    if ($find("<%= rgPayCycle.ClientID %>").get_masterTableView().get_dataItems().length != 0) {
                        if (($find("rgPayCycle").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) || ($find("<%= rgPayCycle.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgPayCycle.ClientID %>").get_masterTableView()) == true)) {
                            alert("Please save or cancel changes.");
                            return false;
                        }
                    }
                    if ($find("<%= rgPayCycle.ClientID %>").get_masterTableView().get_selectedItems().length != 0)
                        BindAsoServices();
                    else
                        BindEmptyAsoServices();
                    return false;
                }

                function BindAsoServices() {
                    if ($find("<%= rgPayCycle.ClientID %>").get_masterTableView().get_selectedItems().length != 0) {
                        $find("<%= ralpAsoGroupSetup.ClientID  %>").show("<%= tblAsoGroupSetup.ClientID %>");
                        var rgAsoServices = $find("<%= rgAsoServices.ClientID %>").get_masterTableView();
                        var grp_aso_pay_id = $find("<%= rgPayCycle.ClientID  %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("grp_aso_pay_id");
                        DeleteNegativeIndexItem($find("<%= rgAsoServices.ClientID %>"));
                        PageMethods.GetAsoServices(grp_aso_pay_id, rgAsoServices.get_currentPageIndex(),
                                                rgAsoServices.get_pageSize(), rgAsoServices.get_filterExpressions().toString(), rgAsoServices.get_sortExpressions().toString(),
                                                rgAsoServices.get_filterExpressions().toList(), GetAsoServicesSuccess, GetAsoServicesFailure);
                        return false;
                    }
                }

                function GetAsoServicesSuccess(result) {
                    var rgAsoServices = $find("<%= rgAsoServices.ClientID %>").get_masterTableView();
                    if (result.length > 0) {
                        if (result[0].ErrMsg == "SUCCESS") {
                            document.getElementById("<%= hfSelRecord.ClientID %>").value = result[0].RowCount;
                            rgAsoServices.set_virtualItemCount(result[0].RowCount);
                            rgAsoServices.set_dataSource(result);
                            rgAsoServices.clearSelectedItems();
                            rgAsoServices.dataBind();
                            rgAsoServices_OnGridCreated($find("<%= rgAsoServices.ClientID %>"), '');
                            if (rgAsoServices.get_selectedItems().length == 0)
                                rgAsoServices.selectItem(rgAsoServices.get_dataItems()[0].get_element());
                        }
                        else {
                            alert(result[0].ErrMsg);
                        }
                    }
                    else {
                        BindEmptyAsoServices();
                        $find("<%= ralpAsoGroupSetup.ClientID  %>").hide("<%= tblAsoGroupSetup.ClientID %>");
                        return false;
                    }
                    $find("<%= ralpAsoGroupSetup.ClientID  %>").hide("<%= tblAsoGroupSetup.ClientID %>");
                }

                function GetAsoServicesFailure(result) {
                    $find("<%= ralpAsoGroupSetup.ClientID  %>").hide("<%= tblAsoGroupSetup.ClientID %>");
                    alert(result.get_message());
                }

                function BindEmptyAsoServices() {
                    var rgAsoServices = $find("<%= rgAsoServices.ClientID %>").get_masterTableView();
                    rgAsoServices.clearSelectedItems();
                    rgAsoServices.set_virtualItemCount(0);
                    rgAsoServices.set_dataSource(new Array());
                    rgAsoServices.dataBind();
                    rgAsoServices_OnGridCreated($find("<%= rgAsoServices.ClientID %>"), '');
                }

                function rcbAsoCode_OnClientDropDownClosed(sender, args) {
                    if (sender.get_value() == "") {
                        sender.set_text("");
                        $find(sender.get_id().replace("aso_code_rcbAsoCode", "ast_id_rtbast_id")).set_value("");
                        $find(sender.get_id().replace("aso_code_rcbAsoCode", "seq_numb_rntbSeqNumber")).set_value("");
                        document.getElementById(sender.get_id().replace("aso_code_rcbAsoCode", "draft_by_edas_cbASODraft")).checked = false;
                        document.getElementById(sender.get_id().replace("aso_code_rcbAsoCode", "draft_by_payroll_prov_cbPayDrafttE")).checked = false;
                        document.getElementById(sender.get_id().replace("aso_code_rcbAsoCode", "paid_out_cbPaidOut")).checked = false;
                        document.getElementById(sender.get_id().replace("aso_code_rcbAsoCode", "supp_doc_req_cbSupport")).checked = false;
                        $find(sender.get_id().replace("aso_code_rcbAsoCode", "adv_draft_days_rntbadvancedDraftDays")).set_value("");
                        var PayItem = $find(sender.get_id().replace("aso_code_rcbAsoCode", "pay_methods_rcbPayMethod")).findItemByText("");
                        document.getElementById(sender.get_id().replace("aso_code_rcbAsoCode", "gl_account_lblGlAcc")).innerHTML = "";
                        document.getElementById(sender.get_id().replace("aso_code_rcbAsoCode", "description_lblDesc")).innerHTML = "";
                    }
                    else {
                        if (sender.get_value() != "") {
                            $find(sender.get_id().replace("aso_code_rcbAsoCode", "ast_id_rtbast_id")).set_value(sender.get_value());
                            $find(sender.get_id().replace("aso_code_rcbAsoCode", "seq_numb_rntbSeqNumber")).set_value(sender.get_highlightedItem().get_attributes().getAttribute("def_seq_num"));
                            if (sender.get_highlightedItem().get_attributes().getAttribute("def_draft_by_edas") == "Y")
                                document.getElementById(sender.get_id().replace("aso_code_rcbAsoCode", "draft_by_edas_cbASODraft")).checked = true;
                            else
                                document.getElementById(sender.get_id().replace("aso_code_rcbAsoCode", "draft_by_edas_cbASODraft")).checked = false;

                            if (sender.get_highlightedItem().get_attributes().getAttribute("def_draft_by_payroll_provider") == "Y")
                                document.getElementById(sender.get_id().replace("aso_code_rcbAsoCode", "draft_by_payroll_prov_cbPayDrafttE")).checked = true;
                            else
                                document.getElementById(sender.get_id().replace("aso_code_rcbAsoCode", "draft_by_payroll_prov_cbPayDrafttE")).checked = false;

                            if (sender.get_highlightedItem().get_attributes().getAttribute("def_paid_out") == "Y")
                                document.getElementById(sender.get_id().replace("aso_code_rcbAsoCode", "paid_out_cbPaidOut")).checked = true;
                            else
                                document.getElementById(sender.get_id().replace("aso_code_rcbAsoCode", "paid_out_cbPaidOut")).checked = false;

                            if (sender.get_highlightedItem().get_attributes().getAttribute("def_document_required") == "Y")
                                document.getElementById(sender.get_id().replace("aso_code_rcbAsoCode", "supp_doc_req_cbSupport")).checked = true;
                            else
                                document.getElementById(sender.get_id().replace("aso_code_rcbAsoCode", "supp_doc_req_cbSupport")).checked = false;

                            $find(sender.get_id().replace("aso_code_rcbAsoCode", "adv_draft_days_rntbadvancedDraftDays")).set_value(sender.get_highlightedItem().get_attributes().getAttribute("def_advance_draft_days"));
                            $find(sender.get_id().replace("aso_code_rcbAsoCode", "pay_methods_rcbPayMethod")).findItemByText(sender.get_highlightedItem().get_attributes().getAttribute("def_payment_method")).select();
                            document.getElementById(sender.get_id().replace("aso_code_rcbAsoCode", "gl_account_lblGlAcc")).innerHTML = sender.get_highlightedItem().get_attributes().getAttribute("gl_account")
                            document.getElementById(sender.get_id().replace("aso_code_rcbAsoCode", "description_lblDesc")).innerHTML = sender.get_highlightedItem().get_attributes().getAttribute("gl_description")
                        }
                    }
                }

                function rcbPTYNUM_OnClientDropDownOpening(sender, args) {
                    if (sender.get_text() != "") {
                        sender.get_items().clear();
                        sender.requestItems(sender.get_text());
                    }
                    else
                        sender.get_items().clear();
                }

                function rcbPTYNUM_OnClientItemsRequesting(sender, args) {
                    args.get_context()["matchStr"] = sender.get_text();
                }

                function rcbPTYNUM_OnClientDropDownClosed(sender, eventArgs) {
                    if (sender.get_value() == "") {
                        sender.set_text("");
                        $find(sender.get_id().replace("pty_num_rcbPTYNUM", "recepient_pty_id_rtbrecepient_pty_id")).set_value("");
                        $find(sender.get_id().replace("pty_num_rcbPTYNUM", "recepient_add_id_rtbrecepient_add_id")).set_value("");
                        $find(sender.get_id().replace("pty_num_rcbPTYNUM", "address_rcbAddress")).set_text("");
                        $find(sender.get_id().replace("pty_num_rcbPTYNUM", "address_rcbAddress")).clearSelection();
                        $find(sender.get_id().replace("pty_num_rcbPTYNUM", "address_rcbAddress")).get_items().clear();
                        document.getElementById(sender.get_id().replace("pty_num_rcbPTYNUM", "pty_name_lblRecppName")).innerHTML = "";
                    }
                    else {
                        if (sender.get_value() != "") {
                            if (sender.get_value() == sender.get_highlightedItem().get_value()) {
                                if (sender.get_value() != $find(sender.get_id().replace("pty_num_rcbPTYNUM", "recepient_pty_id_rtbrecepient_pty_id")).get_value()) {
                                    $find(sender.get_id().replace("pty_num_rcbPTYNUM", "recepient_pty_id_rtbrecepient_pty_id")).set_value(sender.get_value());
                                    document.getElementById(sender.get_id().replace("pty_num_rcbPTYNUM", "pty_name_lblRecppName")).innerHTML = sender.get_highlightedItem().get_attributes().getAttribute("name");
                                    $find(sender.get_id().replace("pty_num_rcbPTYNUM", "recepient_add_id_rtbrecepient_add_id")).set_value("");
                                    $find(sender.get_id().replace("pty_num_rcbPTYNUM", "address_rcbAddress")).set_text("");
                                    $find(sender.get_id().replace("pty_num_rcbPTYNUM", "address_rcbAddress")).clearSelection();
                                    $find(sender.get_id().replace("pty_num_rcbPTYNUM", "address_rcbAddress")).get_items().clear();
                                }
                            }
                        }
                    }
                }

                function rdpSchDate_OnValueChanged(sender, args) {
                    if (sender.get_selectedDate() != null) {
                        if (sender.get_selectedDate().format("MM-dd-yyyy") != new Date($find("<%= rgSchedule.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("schedule_date")).format("MM-dd-yyyy")) {
                            $telerik.findElement(document, "lblitDay").innerText = sender.get_selectedDate().format("dddd");
                        }
                    }
                    else {
                        $telerik.findElement(document, "lblitDay").innerText = "";
                    }
                }

                function rcbAddress_OnClientItemsRequesting(sender, args) {
                    sender.trackChanges();
                    args.get_context()["pty_id"] = $find(sender.get_id().replace("address_rcbAddress", "recepient_pty_id_rtbrecepient_pty_id")).get_value();
                    args.get_context()["matchStr"] = sender.get_text();
                }

                function rcbAddress_OnClientDropDownOpening(sender, args) {
                    sender.requestItems(sender.get_text());
                }

                function rcbAddress_OnClientDropDownClosed(sender, args) {
                    if (sender.get_value() == "" || sender.get_highlightedItem().get_value() == "") {
                        sender.set_text("");
                        $find(sender.get_id().replace("address_rcbAddress", "recepient_add_id_rtbrecepient_add_id")).set_value("");
                    }
                    else {
                        if (sender.get_value() != "") {
                            $find(sender.get_id().replace("address_rcbAddress", "recepient_add_id_rtbrecepient_add_id")).set_value(sender.get_value());
                        }
                    }
                }

                //rgAsoService End

                function ClearBatchEditingChanges(sender) {
                    $find("<%= rlbPayServices.ClientID %>").get_items().clear();
                    $find("<%= rlbAsoServices.ClientID %>").get_items().clear();
                    sender.get_batchEditingManager()._changes = {};
                    $('#' + sender.get_id() + ' td.rgBatchChanged').removeClass('rgBatchChanged')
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

                //rgSchedule Start

                function rwSchedule_OnClientShow(sender, args) {
                    rgSchedule_OnGridCreated($find("<%= rgSchedule.ClientID %>"), '');
                    $find("<%= rwSchedule.ClientID %>").set_height(document.getElementById("<%= tblSchedule.ClientID %>").clientHeight + 40);
                }

                function rbSchedule_OnClientClicking(sender, args) {
                    if ($find("<%= rgPayCycle.ClientID %>").get_masterTableView().get_dataItems().length != 0) {
                        if (($find("rgPayCycle").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) || ($find("<%= rgPayCycle.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgPayCycle.ClientID %>").get_masterTableView()) == true)) {
                            alert("Please save or cancel changes.");
                            args.set_cancel(true);
                            return false;
                        }
                    }
                    if ($find("<%= rgAsoServices.ClientID %>").get_masterTableView().get_dataItems().length != 0) {
                        if (($find("<%= rgAsoServices.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) || ($find("<%= rgAsoServices.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgAsoServices.ClientID %>").get_masterTableView()) == true)) {
                            alert("Please save or cancel changes.");
                            args.set_cancel(true);
                            return false;
                        }
                    }
                }

                function rbSchedule_OnClientClicked(sender, args) {
                    if (document.getElementById("<%= hfAsoGroupID.ClientID %>").value == "") {
                        alert("Please select Group");
                        return false;
                    }
                    if ($find("rgPayCycle").get_selectedItems().length == 0) {
                        alert("Please select Payroll Record");
                        return false;
                    }
                    $find("<%= rwSchedule.ClientID %>").show();
                    rgSchedule_OnGridCreated($find("<%= rgSchedule.ClientID %>"), '');
                    $find("<%= rwSchedule.ClientID %>").set_height(document.getElementById("<%= tblSchedule.ClientID %>").clientHeight + 40);
                    BindSchedules();
                }

                function rwSchedule_OnClientBeforeClose(sender, args) {
                    if (($find("<%= rgSchedule.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgSchedule.ClientID %>").get_masterTableView())) == true) {
                        alert("Please save or cancel the changes");
                        args.set_cancel(true);
                    }

                }

                function rgSchedule_OnGridCreated(sender, args) {
                    var scrollArea = $find("<%= rgSchedule.ClientID %>").GridDataDiv;
                    var provdecidedHt = browserWinHeight * 0.6;

                    if (scrollArea != null) {
                        var dataHeight = $find("<%= rgSchedule.ClientID %>").get_masterTableView().get_element().clientHeight;
                        if (provdecidedHt > dataHeight) {
                            scrollArea.style.height = dataHeight + 17 + "px";
                        }
                        else {
                            scrollArea.style.height = provdecidedHt + "px";
                        }
                    }
                }

                function rgSchedule_OnCommand(sender, args) {
                    args.set_cancel(true);
                    if (args.get_commandName() == "Sort" || args.get_commandName() == "Page" || args.get_commandName() == "PageSize") {
                        if (($find("<%= rgSchedule.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgSchedule.ClientID %>").get_masterTableView())) == true)
                            alert("Please save or cancel the changes");
                        else
                            BindSchedules();
                        return false;
                    }
                }

                function rgSchedule_OnBatchEditCellValueChanged(sender, args) {
                    if (args.get_columnUniqueName() == "schedule_date") {
                        var dataItem = args.get_row().control;
                        var aso_pay_sch_id = dataItem.getDataKeyValue("aso_pay_sch_id");
                        var OldSchDate;
                        if (dataItem.getDataKeyValue("schedule_date") != "")
                            OldSchDate = new Date(dataItem.getDataKeyValue("schedule_date")).format("MM-dd-yyyy");
                        else
                            OldSchDate = "";
                        var NewSchDate = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "schedule_date"));

                        var rlbSchedule = $find("<%= rlbSchedule.ClientID %>");
                        var matchItem = rlbSchedule.findItemByValue(aso_pay_sch_id);
                        if (matchItem == null) {
                            var item = new Telerik.Web.UI.RadListBoxItem();
                            item.set_text(NewSchDate);
                            item.set_value(aso_pay_sch_id);
                            rlbSchedule.trackChanges();
                            rlbSchedule.get_items().add(item);
                            rlbSchedule.commitChanges();
                        }
                        else {
                            if (NewSchDate != OldSchDate) {
                                matchItem.set_text(NewSchDate);
                            }
                            else {
                                rlbSchedule.trackChanges();
                                rlbSchedule.get_items().remove(matchItem);
                                rlbSchedule.commitChanges();
                            }
                        }
                    }
                }

                function ibSaveChanges_OnClientClick(sender, args) {
                    var rgSchedule = $find("<%= rgSchedule.ClientID %>");
                    if (rgSchedule.get_batchEditingManager().get_currentlyEditedRow() != null) {
                        return false;
                    }
                    if (!rgSchedule.get_batchEditingManager().hasChanges(rgSchedule.get_masterTableView())) {
                        alert("No Changes to save.");
                        return false;
                    }
                    if (rgSchedule.get_batchEditingManager().hasChanges(rgSchedule.get_masterTableView()) == true) {
                        if (FormUpdScheduleXML() == false)
                            return false;
                        $find("<%= ralpAsoGroupSetup.ClientID  %>").show("<%= rgSchedule.ClientID %>");
                        PageMethods.UpdSchedule("<GRP_ASO_PAY_SCH>" + ScheduleXML + "</GRP_ASO_PAY_SCH>", UpdScheduleSuccess, UpdScheduleFailure);
                        return false;
                    }
                }

                function UpdScheduleSuccess(result) {
                    if (result == "SUCCESS") {
                        ClearBatchEditingChanges($find("<%= rgSchedule.ClientID %>"));
                        $find("<%= ralpAsoGroupSetup.ClientID  %>").hide("<%= rgSchedule.ClientID %>");
                        BindSchedules();
                    }
                    else {
                        $find("<%= ralpAsoGroupSetup.ClientID  %>").hide("<%= rgSchedule.ClientID %>");
                        alert(result);
                    }

                }

                function UpdScheduleFailure(result) {
                    $find("<%= ralpAsoGroupSetup.ClientID  %>").hide("<%= rgSchedule.ClientID %>");
                    alert(result.get_message());
                }

                function FormUpdScheduleXML() {
                    ScheduleXML = "";
                    //Update Items
                    var rlbSchedule = $find("<%= rlbSchedule.ClientID %>");
                    var listBoxItemCount = rlbSchedule.get_items().get_count();
                    for (var listItemIndex = 0; listItemIndex < listBoxItemCount; listItemIndex++) {
                        var item = rlbSchedule.getItem(listItemIndex);
                        AppendUpdSchedule(item.get_value(), item.get_text().split("|")[0]);
                    }
                }

                function AppendUpdSchedule(aso_pay_sch_id, sch_date) {
                    if (sch_date != "")
                        sch_date = new Date(sch_date).format("dd-MMM-yy");
                    ScheduleXML = ScheduleXML + "<ASO_PAY_SCH><ASO_PAY_SCH_ID>" + aso_pay_sch_id + "</ASO_PAY_SCH_ID>";
                    ScheduleXML = ScheduleXML + "<SCHEDULE_DATE>" + sch_date + "</SCHEDULE_DATE></ASO_PAY_SCH>";
                }

                function ibCancelChanges_OnClientClick(sender, args) {
                    var rgSchedule = $find("<%= rgSchedule.ClientID %>");
                    if (rgSchedule.get_batchEditingManager().hasChanges(rgSchedule.get_masterTableView()) == true) {
                        if (!confirm("There are Unsaved Changes. Are you sure you want to continue?")) {
                            return false;
                        }
                    }
                    ClearBatchEditingChangesSch(rgSchedule);
                    BindSchedules();
                    return false;
                }

                function ClearBatchEditingChangesSch(sender) {
                    $find("<%= rlbSchedule.ClientID %>").get_items().clear();
                    ScheduleXML = "";
                    sender.get_batchEditingManager()._changes = {};
                    $('#' + sender.get_id() + ' td.rgBatchChanged').removeClass('rgBatchChanged');
                    sender.repaint();
                    return false;
                }

                function imgScheduleRefresh_OnClientClick(sender, args) {
                    if (($find("<%= rgSchedule.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgSchedule.ClientID %>").get_masterTableView())) == true) {
                        alert("Please save or cancel the changes");
                    }
                    else
                        BindSchedules();
                    return false;
                }

                function BindSchedules() {
                    $find("<%= ralpAsoGroupSetup.ClientID  %>").show("<%= rgSchedule.ClientID %>");
                    ClearBatchEditingChangesSch($find("<%= rgSchedule.ClientID %>"))
                    var rgSchedule = $find("<%= rgSchedule.ClientID %>").get_masterTableView();
                    var grp_aso_pay_id = $find("<%= rgPayCycle.ClientID  %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("grp_aso_pay_id");
                    PageMethods.GetSchedules(grp_aso_pay_id, rgSchedule.get_currentPageIndex(),
                                                rgSchedule.get_pageSize(), rgSchedule.get_sortExpressions().toString(), GetSchedulesSuccess, GetSchedulesFailure);
                    return false;
                }

                function GetSchedulesSuccess(result) {
                    var rgSchedule = $find("<%= rgSchedule.ClientID %>").get_masterTableView();
                    if (result.length > 0) {
                        if (result[0].ErrMsg == "SUCCESS") {
                            rgSchedule.set_virtualItemCount(result[0].RowCount);
                            rgSchedule.set_dataSource(result);
                            rgSchedule.clearSelectedItems();
                            rgSchedule.dataBind();
                            rgSchedule_OnGridCreated($find("<%= rgSchedule.ClientID %>"), '');
                            if (rgSchedule.get_selectedItems().length == 0)
                                rgSchedule.selectItem(rgSchedule.get_dataItems()[0].get_element());
                        }
                        else {
                            alert(result[0].ErrMsg);
                        }
                    }
                    else {
                        BindEmptySchedules();
                        $find("<%= ralpAsoGroupSetup.ClientID  %>").hide("<%= rgSchedule.ClientID %>");
                        return false;
                    }
                    $find("<%= ralpAsoGroupSetup.ClientID  %>").hide("<%= rgSchedule.ClientID %>");
                }

                function GetSchedulesFailure(result) {
                    $find("<%= ralpAsoGroupSetup.ClientID  %>").hide("<%= rgSchedule.ClientID %>");
                    alert(result.get_message());
                }

                function BindEmptySchedules() {
                    var rgSchedule = $find("<%= rgSchedule.ClientID %>").get_masterTableView();
                    rgSchedule.clearSelectedItems();
                    rgSchedule.set_virtualItemCount(0);
                    rgSchedule.set_dataSource(new Array());
                    rgSchedule.dataBind();
                    rgSchedule_OnGridCreated($find("<%= rgSchedule.ClientID %>"), '');
                }

                //rgSchedule End                
            </script>
        </telerik:RadScriptBlock>
        <table id="tblAsoGroupSetup" runat="server" width="100%">
            <tr>
                <td>
                    <table>
                        <tr>
                            <td style="white-space: nowrap;">
                                <asp:ImageButton ID="ibFind" runat="server" Height="20px" Width="20px" ImageUrl="~/Picture/FindImage.jpg"
                                    ToolTip="Search Groups" OnClientClick="return ibFind_OnClientClick(this);" />
                            </td>
                            <td>
                                <asp:Label ID="lblgrpNum" runat="server" Text="Group Num"> </asp:Label>
                            </td>
                            <td>
                                <UC:ucGroupForGrid ID="ucGroupForGrid" runat="server" />
                            </td>
                            <td width="5px">
                            </td>
                            <td style="white-space: nowrap;">
                                <asp:Label ID="lblGrpName" runat="server" Text="Name"> </asp:Label>
                            </td>
                            <td>
                                <telerik:RadTextBox ID="rtbGrpName" runat="server" ReadOnly="true" Width="300px"
                                    ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                </telerik:RadTextBox>
                            </td>
                            <td>
                                <telerik:RadButton ID="rbSchedule" runat="server" Text="Schedule" Width="120px" OnClientClicked="rbSchedule_OnClientClicked"
                                    AutoPostBack="false" Style="text-align: center;" OnClientClicking="rbSchedule_OnClientClicking">
                                </telerik:RadButton>
                            </td>
                        </tr>
                        <tr>
                            <td>
                                <UC:ucSearchGroup ID="ucSearchGroup" runat="server" />
                            </td>
                        </tr>
                    </table>
                    <table id="tblGroupAsoPayroll" runat="server" width="100%" style="table-layout: fixed;">
                        <tr>
                            <td>
                                <telerik:RadGrid ID="rgPayCycle" runat="server" GridLines="None" AllowSorting="True"
                                    ResolvedRenderMode="Classic" AllowPaging="true" PagerStyle-AlwaysVisible="true"
                                    PageSize="100" AllowFilteringByColumn="true">
                                    <ValidationSettings ValidationGroup="vgPayroll" />
                                    <ClientSettings>
                                        <ClientEvents OnGridCreated="rgPayCycle_OnGridCreated" OnCommand="rgPayCycle_OnCommand"
                                            OnRowSelected="rgPayCycle_OnRowSelected" OnRowSelecting="rgPayCycle_OnRowSelecting"
                                            OnRowDeselecting="rgPayCycle_OnRowDeselecting" OnBatchEditOpened="rgPayCycle_OnBatchEditOpened"
                                            OnRowDataBound="rgPayCycle_OnRowDataBound" OnBatchEditCellValueChanged="rgPayCycle_OnBatchEditCellValueChanged"
                                            OnBatchEditOpening="rgPayCycle_OnBatchEditOpening" />
                                        <Scrolling AllowScroll="true" UseStaticHeaders="true" FrozenColumnsCount="1" />
                                        <Selecting AllowRowSelect="true" />
                                    </ClientSettings>
                                    <MasterTableView AutoGenerateColumns="False" CommandItemDisplay="Top" AllowMultiColumnSorting="true"
                                        BatchEditingSettings-OpenEditingEvent="MouseUp" EditMode="Batch" BatchEditingSettings-EditType="Row"
                                        ClientDataKeyNames="grp_aso_pay_id,cyc_typ_id,grp_id,bnk_acc_id,pay_pty_id,day_of_week,day_of_month,day_of_month_semi,edas_fee_method
                                        ,head_percent,eff_date,term_date,grp_bnk_name,aba_rout_numb,acc_numb,cyc_typ_code">
                                        <NoRecordsTemplate>
                                            <div style="text-align: center">
                                                No records to display
                                            </div>
                                        </NoRecordsTemplate>
                                        <CommandItemTemplate>
                                            <table width="100%">
                                                <tr>
                                                    <td style="width: 20px;">
                                                        <asp:ImageButton ID="rgPayServiceAddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                            OnClientClick="return rgPayServiceAddNewRecordButton_OnClientClick(this);" CommandName="InitInsert"
                                                            ToolTip="Add Payroll Record" />
                                                    </td>
                                                    <td style="white-space: nowrap; width: 105px">
                                                        <asp:LinkButton ID="lnkPayCycle" runat="server" Text="Add Payroll Record" CommandName="InitInsert"
                                                            OnClientClick="return rgPayServiceAddNewRecordButton_OnClientClick(this);" SkinID="NoBold"></asp:LinkButton>
                                                    </td>
                                                    <td style="white-space: nowrap; width: 20px">
                                                        <asp:ImageButton ID="ibPaySaveChanges" runat="server" ImageUrl="~/Picture/Save.gif"
                                                            ToolTip="Save changes" OnClientClick="return ibPaySaveChanges_OnClientClick(this);" />
                                                    </td>
                                                    <td style="white-space: nowrap; width: 75px">
                                                        <asp:LinkButton ID="lbPaySaveChanges" runat="server" Text="Save changes" OnClientClick="return ibPaySaveChanges_OnClientClick(this);"></asp:LinkButton>
                                                    </td>
                                                    <td style="white-space: nowrap; width: 20px">
                                                        <asp:ImageButton ID="ibPayCancelChanges" runat="server" ImageUrl="~/Picture/Cancel.gif"
                                                            ToolTip="Cancel changes" OnClientClick="return ibPayCancelChanges_OnClientClick(this);" />
                                                    </td>
                                                    <td style="white-space: nowrap;">
                                                        <asp:LinkButton ID="lbPayCancelChanges" runat="server" Text="Cancel changes" OnClientClick="return ibPayCancelChanges_OnClientClick(this);"></asp:LinkButton>
                                                    </td>
                                                    <td align="right" style="white-space: nowrap; width: 70px;">
                                                        <asp:LinkButton ID="lnkClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                            OnClientClick="return lnkClearFilter_OnClientClick(this);">
                                                        </asp:LinkButton>
                                                    </td>
                                                    <td align="right" style="white-space: nowrap; width: 63px;">
                                                        <asp:LinkButton ID="lnkPayShowHideFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"
                                                            OnClientClick="return lnkPayShowHideFilter_OnClientClick(this);">
                                                        </asp:LinkButton>
                                                    </td>
                                                    <td align="right" width="20px" style="white-space: nowrap;">
                                                        <asp:ImageButton ID="imgPayRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                            Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" OnClientClick="return imgPayRefresh_OnClientClick(this);" />
                                                    </td>
                                                </tr>
                                            </table>
                                        </CommandItemTemplate>
                                        <Columns>
                                            <telerik:GridTemplateColumn DataField="cyc_typ_code" FilterControlAltText="Filter cyc_typ_code column"
                                                HeaderText="Pay Cycle" SortExpression="cyc_typ_code" UniqueName="cyc_typ_code"
                                                CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" FilterControlWidth="70%">
                                                <InsertItemTemplate>
                                                    <telerik:RadComboBox ID="rcbCycleCode" runat="server" Width="90%" ChangeTextOnKeyBoardNavigation="true"
                                                        TabIndex="1" EnableLoadOnDemand="true" MarkFirstMatch="true" Filter="StartsWith"
                                                        OnClientItemsRequested="OnClientItemsRequested" OnClientKeyPressing="OnClientKeyPressing"
                                                        DataTextField="cyc_typ_code" DataValueField="cyc_typ_id" EmptyMessage="Select"
                                                        OnClientDropDownClosed="rcbCycleCode_OnClientDropDownClosed" DropDownWidth="350px"
                                                        HighlightTemplatedItems="true">
                                                        <HeaderTemplate>
                                                            <table>
                                                                <tr>
                                                                    <td align="left" style="width: 100px; vertical-align: top">
                                                                        <asp:Label ID="lblCycleTypeHdr" runat="server" Text="Cycle Type"></asp:Label>
                                                                    </td>
                                                                    <td align="left" style="vertical-align: top">
                                                                        <asp:Label ID="lblDescHdr" runat="server" Text="CycDescription"></asp:Label>
                                                                    </td>
                                                                </tr>
                                                            </table>
                                                        </HeaderTemplate>
                                                        <ClientItemTemplate>
                                                            <table>
                                                                <tr>
                                                                    <td align="left" valign="top" style="width: 100px">
                                                                        #= Text #
                                                                    </td>
                                                                    <td align="left" valign="top">
                                                                        #= Attributes.description # 
                                                                    </td>
                                                                </tr>
                                                            </table>
                                                        </ClientItemTemplate>
                                                        <WebServiceSettings Path="AsoGroupSetup.aspx" Method="GetCycleTypes">
                                                        </WebServiceSettings>
                                                    </telerik:RadComboBox>
                                                    <asp:Label ID="lblCodeStar" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                                    <asp:RequiredFieldValidator ID="rfvCycTypCode" runat="server" ControlToValidate="rcbCycleCode"
                                                        ValidationGroup="vgPayroll" Display="Dynamic" ErrorMessage="Please select Pay Cycle"
                                                        ForeColor="Red"></asp:RequiredFieldValidator>
                                                </InsertItemTemplate>
                                                <EditItemTemplate>
                                                    <asp:Label ID="lblPayCycleE" runat="server" SkinID="NoBold"></asp:Label>
                                                </EditItemTemplate>
                                                <ClientItemTemplate>
                                                    #= cyc_typ_code #
                                                </ClientItemTemplate>
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                    Width="130px" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="130px" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="cyc_typ_id" HeaderText="" SortExpression="cyc_typ_id"
                                                UniqueName="cyc_typ_id">
                                                <EditItemTemplate>
                                                    <telerik:RadTextBox ID="rtbCycTypID" runat="server" Width="50px">
                                                    </telerik:RadTextBox>
                                                </EditItemTemplate>
                                                <ClientItemTemplate>
                                                    #= cyc_typ_id #
                                                </ClientItemTemplate>
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="False"
                                                    Width="0px" />
                                                <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="0px" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="day_of_week" FilterControlAltText="Filter day_of_week column"
                                                HeaderText="Day" SortExpression="day_of_week" UniqueName="day_of_week" FilterControlWidth="70%"
                                                CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                <EditItemTemplate>
                                                    <telerik:RadComboBox ID="rcbDayOfWeek" TabIndex="2" Filter="StartsWith" MarkFirstMatch="true"
                                                        ChangeTextOnKeyBoardNavigation="true" OnClientKeyPressing="OnClientKeyPressing"
                                                        runat="server" Width="90%">
                                                        <Items>
                                                            <telerik:RadComboBoxItem runat="server" Text="" Value="" />
                                                            <telerik:RadComboBoxItem runat="server" Text="Monday" Value="Monday" />
                                                            <telerik:RadComboBoxItem runat="server" Text="Tuesday" Value="Tuesday" />
                                                            <telerik:RadComboBoxItem runat="server" Text="Wednesday" Value="Wednesday" />
                                                            <telerik:RadComboBoxItem runat="server" Text="Thursday" Value="Thursday" />
                                                            <telerik:RadComboBoxItem runat="server" Text="Friday" Value="Friday" />
                                                        </Items>
                                                    </telerik:RadComboBox>
                                                </EditItemTemplate>
                                                <ItemTemplate>
                                                    <asp:Label ID="lblDayOfWeek" runat="server" SkinID="NoBold"></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Width="130px" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="130px" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="day_of_month" FilterControlAltText="Filter day_of_month column"
                                                HeaderText="Day 1 (Month)" SortExpression="day_of_month" UniqueName="day_of_month"
                                                CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true" FilterControlWidth="70%"
                                                DataType="System.Decimal">
                                                <InsertItemTemplate>
                                                    <telerik:RadNumericTextBox ID="rntbDayOFMonth" NumberFormat-DecimalDigits="0" runat="server"
                                                        TabIndex="3" MaxLength="3" EnabledStyle-HorizontalAlign="Right" ClientEvents-OnKeyPress="RestrictDecimalEnterKey"
                                                        Width="80%">
                                                    </telerik:RadNumericTextBox>
                                                    <asp:RangeValidator ID="rvDayOfMonth" runat="server" MinimumValue="-99" MaximumValue="99"
                                                        ControlToValidate="rntbDayOFMonth" ValidationGroup="vgPayroll" ForeColor="Red"
                                                        Display="Dynamic" Type="Currency" Text="<br />Must be in range -99 to 99"></asp:RangeValidator>
                                                </InsertItemTemplate>
                                                <EditItemTemplate>
                                                    <asp:Label ID="lblEDayOfMonth" runat="server" SkinID="NoBold"></asp:Label>
                                                </EditItemTemplate>
                                                <ItemTemplate>
                                                    <asp:Label ID="lblDayOfMonth" runat="server" SkinID="NoBold"></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                    Width="100px" />
                                                <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="100px" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="day_of_month_semi" FilterControlAltText="Filter day_of_month_semi column"
                                                HeaderText="Day 2 (Semi Mon)" SortExpression="day_of_month_semi" UniqueName="day_of_month_semi"
                                                CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true" FilterControlWidth="70%"
                                                DataType="System.Decimal">
                                                <InsertItemTemplate>
                                                    <telerik:RadNumericTextBox ID="rntbDayOFSemi" NumberFormat-DecimalDigits="0" runat="server"
                                                        TabIndex="4" MaxLength="3" EnabledStyle-HorizontalAlign="Right" ClientEvents-OnKeyPress="RestrictDecimalEnterKey"
                                                        Width="80%">
                                                    </telerik:RadNumericTextBox>
                                                    <asp:RangeValidator ID="rvDayOfSemi" runat="server" MinimumValue="-99" MaximumValue="99"
                                                        ControlToValidate="rntbDayOFSemi" ValidationGroup="vgPayroll" ForeColor="Red"
                                                        Display="Dynamic" Type="Currency" Text="<br />Must be in range -99 to 99"></asp:RangeValidator>
                                                </InsertItemTemplate>
                                                <EditItemTemplate>
                                                    <asp:Label ID="lblEDayOfSemiMonth" runat="server" SkinID="NoBold"></asp:Label>
                                                </EditItemTemplate>
                                                <ItemTemplate>
                                                    <asp:Label ID="lblDayOfSemiMonth" runat="server" SkinID="NoBold"></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                    Width="150px" />
                                                <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="150px" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="pty_num" FilterControlAltText="Filter pty_num column"
                                                CurrentFilterFunction="StartsWith" HeaderText="Payroll Company" SortExpression="pty_num"
                                                UniqueName="pty_num" AutoPostBackOnFilter="true" FilterControlWidth="70%">
                                                <InsertItemTemplate>
                                                    <telerik:RadComboBox ID="rcbPartyNum" runat="server" Width="85%" OnClientItemsRequested="OnClientItemsRequested"
                                                        OnClientDropDownClosed="rcbPartyNum_OnClientDropDownClosed" ChangeTextOnKeyBoardNavigation="true"
                                                        TabIndex="5" EnableLoadOnDemand="true" MarkFirstMatch="true" Filter="StartsWith"
                                                        DataTextField="pty_num" DataValueField="pay_pty_id" EmptyMessage="Select" OnClientKeyPressing="OnClientKeyPressing"
                                                        DropDownWidth="350px" HighlightTemplatedItems="true">
                                                        <HeaderTemplate>
                                                            <table>
                                                                <tr>
                                                                    <td align="left" style="width: 110px; vertical-align: top">
                                                                        <asp:Label ID="lblPartyNum" runat="server" Text="Party Num"></asp:Label>
                                                                    </td>
                                                                    <td align="left" style="vertical-align: top">
                                                                        <asp:Label ID="lblName" runat="server" Text="Name"></asp:Label>
                                                                    </td>
                                                                </tr>
                                                            </table>
                                                        </HeaderTemplate>
                                                        <ClientItemTemplate>
                                                            <table>
                                                                <tr>
                                                                    <td align="left" valign="top" style="width: 110px">
                                                                        #= Text #
                                                                    </td>
                                                                    <td align="left" valign="top">
                                                                        #= Attributes.name # 
                                                                    </td>
                                                                </tr>
                                                            </table>
                                                        </ClientItemTemplate>
                                                        <WebServiceSettings Path="AsoGroupSetup.aspx" Method="GetParties">
                                                        </WebServiceSettings>
                                                    </telerik:RadComboBox>
                                                    <asp:Label ID="lblPartyStar" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                                    <asp:RequiredFieldValidator ID="rfvParty" runat="server" ControlToValidate="rcbPartyNum"
                                                        ValidationGroup="vgPayroll" Display="Dynamic" ErrorMessage="Please select Payroll Company"
                                                        ForeColor="Red"></asp:RequiredFieldValidator>
                                                </InsertItemTemplate>
                                                <EditItemTemplate>
                                                    <asp:Label ID="lblPtyNumE" runat="server" SkinID="NoBold"></asp:Label>
                                                </EditItemTemplate>
                                                <ClientItemTemplate>
                                                    #= pty_num #
                                                </ClientItemTemplate>
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                    Width="170px" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="170px" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="pay_pty_id" HeaderText="" SortExpression="pay_pty_id"
                                                UniqueName="pay_pty_id">
                                                <ClientItemTemplate>
                                                    #= pay_pty_id #
                                                </ClientItemTemplate>
                                                <EditItemTemplate>
                                                    <telerik:RadTextBox ID="rtbPtyID" runat="server" Width="50px">
                                                    </telerik:RadTextBox>
                                                </EditItemTemplate>
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="False"
                                                    Width="0px" />
                                                <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="0px" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="bnk_acc_code" FilterControlAltText="Filter bnk_acc_code column"
                                                HeaderText="Bank Acc" SortExpression="bnk_acc_code" UniqueName="bnk_acc_code"
                                                CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" FilterControlWidth="70%">
                                                <InsertItemTemplate>
                                                    <telerik:RadComboBox ID="rcbBankCode" runat="server" Width="80%" OnClientItemsRequested="OnClientItemsRequested"
                                                        OnClientDropDownClosed="rcbBankCode_OnClientDropDownClosed" ChangeTextOnKeyBoardNavigation="true"
                                                        OnClientKeyPressing="OnClientKeyPressing" TabIndex="6" EnableLoadOnDemand="true"
                                                        MarkFirstMatch="true" Filter="StartsWith" DataTextField="bnk_acc_code" DataValueField="bnk_acc_id"
                                                        EmptyMessage="Select" DropDownWidth="500px" HighlightTemplatedItems="true">
                                                        <HeaderTemplate>
                                                            <table>
                                                                <tr>
                                                                    <td align="left" style="width: 100px; vertical-align: top">
                                                                        <asp:Label ID="lblBankAcc" runat="server" Text="Bank Account"></asp:Label>
                                                                    </td>
                                                                    <td align="left" style="width: 140px; vertical-align: top">
                                                                        <asp:Label ID="lblAccNum" runat="server" Text="Account Num"></asp:Label>
                                                                    </td>
                                                                    <td align="left" style="vertical-align: top">
                                                                        <asp:Label ID="lblDescHdr" runat="server" Text="BnkCodeDescription"></asp:Label>
                                                                    </td>
                                                                </tr>
                                                            </table>
                                                        </HeaderTemplate>
                                                        <ClientItemTemplate>
                                                            <table>
                                                                <tr>
                                                                    <td align="left" valign="top" style="width: 100px">
                                                                        #= Text #
                                                                    </td>
                                                                    <td align="left" valign="top" style="width: 140px">
                                                                         #= Attributes.bnk_acc_num # 
                                                                    </td>
                                                                    <td align="left" valign="top">
                                                                        #= Attributes.description # 
                                                                    </td>
                                                                </tr>
                                                            </table>
                                                        </ClientItemTemplate>
                                                        <WebServiceSettings Method="GetBankAccounts" Path="AsoGroupSetup.aspx">
                                                        </WebServiceSettings>
                                                    </telerik:RadComboBox>
                                                    <asp:Label ID="lblBankStar" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                                    <asp:RequiredFieldValidator ID="rfvBankAccount" runat="server" ControlToValidate="rcbBankCode"
                                                        ValidationGroup="vgPayroll" Display="Dynamic" ErrorMessage="Please select Bank Acc"
                                                        ForeColor="Red"></asp:RequiredFieldValidator>
                                                </InsertItemTemplate>
                                                <EditItemTemplate>
                                                    <asp:Label ID="lblBankAccE" runat="server" SkinID="NoBold"></asp:Label>
                                                </EditItemTemplate>
                                                <ClientItemTemplate>
                                                    #= bnk_acc_code #
                                                </ClientItemTemplate>
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                    Width="170px" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="170px" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="bnk_acc_id" HeaderText="" SortExpression="bnk_acc_id"
                                                UniqueName="bnk_acc_id">
                                                <ClientItemTemplate>
                                                    #= bnk_acc_id #
                                                </ClientItemTemplate>
                                                <EditItemTemplate>
                                                    <telerik:RadTextBox ID="rtbBankAccID" runat="server" Width="50px">
                                                    </telerik:RadTextBox>
                                                </EditItemTemplate>
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="False"
                                                    Width="0px" />
                                                <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="0px" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="edas_fee_method" FilterControlAltText="Filter edas_fee_method column"
                                                HeaderText="ASO Fee Method" SortExpression="edas_fee_method" UniqueName="edas_fee_method"
                                                CurrentFilterFunction="StartsWith">
                                                <FilterTemplate>
                                                    <telerik:RadComboBox ID="rcbEdasFeeMethodF" runat="server" Filter="StartsWith" OnClientKeyPressing="OnClientKeyPressing"
                                                        MarkFirstMatch="true" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("edas_fee_method").CurrentFilterValue %>'
                                                        Width="90%" OnClientSelectedIndexChanged="rcbEdasFeeMethodF_OnClientSelectedIndexChanged"
                                                        ChangeTextOnKeyBoardNavigation="true">
                                                        <Items>
                                                            <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                            <telerik:RadComboBoxItem runat="server" Text="HEADCOUNT" Value="HEADCOUNT" />
                                                            <telerik:RadComboBoxItem runat="server" Text="PERCENTAGE" Value="PERCENTAGE" />
                                                        </Items>
                                                    </telerik:RadComboBox>
                                                    <telerik:RadScriptBlock ID="rsbdasFeeMethod" runat="server">
                                                        <script type="text/javascript">
                                                            function rcbEdasFeeMethodF_OnClientSelectedIndexChanged(sender, args) {
                                                                var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                if (args.get_item().get_value() != "All")
                                                                    tableView.filter("edas_fee_method", args.get_item().get_value(), "EqualTo");
                                                                else
                                                                    tableView.filter("edas_fee_method", args.get_item().get_value(), "NoFilter");
                                                            }
                                                        </script>
                                                    </telerik:RadScriptBlock>
                                                </FilterTemplate>
                                                <InsertItemTemplate>
                                                    <telerik:RadComboBox ID="rcbEdasFeeMethodE" OnClientKeyPressing="OnClientKeyPressing"
                                                        TabIndex="7" HighlightTemplatedItems="true" Filter="StartsWith" MarkFirstMatch="true"
                                                        ChangeTextOnKeyBoardNavigation="true" runat="server" Width="87%">
                                                        <Items>
                                                            <telerik:RadComboBoxItem runat="server" Text="HEADCOUNT" Value="HEADCOUNT" />
                                                            <telerik:RadComboBoxItem runat="server" Text="PERCENTAGE" Value="PERCENTAGE" />
                                                        </Items>
                                                    </telerik:RadComboBox>
                                                    <asp:Label ID="lblEdasFeeMethodStar" runat="server" Text="*" ForeColor="Red"></asp:Label><br />
                                                    <asp:RequiredFieldValidator ID="rfvEdasFeeMethod" runat="server" ControlToValidate="rcbEdasFeeMethodE"
                                                        ValidationGroup="vgPayroll" Display="Dynamic" ErrorMessage="Please select ASO Fee Method"
                                                        ForeColor="Red"></asp:RequiredFieldValidator>
                                                </InsertItemTemplate>
                                                <EditItemTemplate>
                                                    <asp:Label ID="lblEdasFeeMethodE" runat="server" SkinID="NoBold" Text='<%# Bind("EDAS_FEE_METHOD") %>'></asp:Label>
                                                </EditItemTemplate>
                                                <ClientItemTemplate>
                                                    #= edas_fee_method #
                                                </ClientItemTemplate>
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                    Width="140px" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="140px" Wrap="true" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="head_percent" DataType="System.Decimal" FilterControlAltText="Filter head_percent column"
                                                HeaderText="Rate/Percentage" SortExpression="head_percent" UniqueName="head_percent"
                                                CurrentFilterFunction="EqualTo" FilterControlWidth="70%" AutoPostBackOnFilter="true">
                                                <EditItemTemplate>
                                                    <telerik:RadNumericTextBox ID="rntbPercentage" NumberFormat-DecimalDigits="2" runat="server"
                                                        MaxLength="13" TabIndex="8" ClientEvents-OnKeyPress="RestrictEnterKey" EnabledStyle-HorizontalAlign="Right"
                                                        Width="80%">
                                                    </telerik:RadNumericTextBox>
                                                    <asp:Label ID="lblPercentageStar" runat="server" Text="*" ForeColor="Red"></asp:Label><br />
                                                    <asp:RequiredFieldValidator ID="rfvInPercentage" runat="server" ControlToValidate="rntbPercentage"
                                                        ValidationGroup="vgPayroll" Display="Dynamic" ErrorMessage="Please enter Rate/Percentage"
                                                        ForeColor="Red"></asp:RequiredFieldValidator>
                                                    <asp:RangeValidator ID="rvPercentage" runat="server" MinimumValue="-999999.99" MaximumValue="999999.99"
                                                        ControlToValidate="rntbPercentage" ValidationGroup="vgPayroll" ForeColor="Red"
                                                        Display="Dynamic" Type="Currency" Text="Field must be of form 999999.99"></asp:RangeValidator>
                                                </EditItemTemplate>
                                                <ClientItemTemplate>
                                                    #= head_percent #
                                                </ClientItemTemplate>
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="False"
                                                    Width="120px" />
                                                <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="120px" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="eff_date" FilterControlAltText="Filter eff_date column"
                                                HeaderText="Eff Date" SortExpression="eff_date" UniqueName="eff_date" AutoPostBackOnFilter="true"
                                                FilterControlWidth="70%" DataType="System.DateTime" CurrentFilterFunction="EqualTo">
                                                <InsertItemTemplate>
                                                    <telerik:RadDatePicker ID="rdpEffDate" runat="server" Width="90%">
                                                        <DateInput ID="diEffDate" runat="server" DateFormat="MM-dd-yyyy" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                            TabIndex="9" MinDate="01-01-1900" MaxDate="01-01-3000">
                                                        </DateInput>
                                                    </telerik:RadDatePicker>
                                                    <asp:Label ID="lblEFFDatestar" runat="server" Text="*" ForeColor="Red"></asp:Label><br />
                                                    <asp:RequiredFieldValidator ID="rfvDate" runat="server" ControlToValidate="rdpEffDate"
                                                        ValidationGroup="vgPayroll" Display="Dynamic" ErrorMessage="Please select Eff Date"
                                                        ForeColor="Red"></asp:RequiredFieldValidator>
                                                </InsertItemTemplate>
                                                <ClientItemTemplate>
                                                    #= eff_date #
                                                </ClientItemTemplate>
                                                <EditItemTemplate>
                                                    <asp:Label ID="lblMEffdate" runat="server" SkinID="NoBold"></asp:Label>
                                                </EditItemTemplate>
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                    Width="140px" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="140px" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="term_date" FilterControlAltText="Filter term_date column"
                                                HeaderText="Term Date" SortExpression="term_date" UniqueName="term_date" AutoPostBackOnFilter="true"
                                                FilterControlWidth="70%" DataType="System.DateTime" CurrentFilterFunction="EqualTo">
                                                <ItemTemplate>
                                                    <asp:Label ID="lblItTermDate" runat="server" SkinID="NoBold"></asp:Label>
                                                </ItemTemplate>
                                                <EditItemTemplate>
                                                    <telerik:RadDatePicker ID="rdpTermDate" runat="server" Width="93%">
                                                        <DateInput ID="diTermDate" runat="server" DateFormat="MM-dd-yyyy" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                            TabIndex="10" MinDate="01-01-1900" MaxDate="01-01-3000">
                                                        </DateInput>
                                                    </telerik:RadDatePicker>
                                                </EditItemTemplate>
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                    Width="140px" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="140px" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="grp_bnk_name" FilterControlAltText="Filter grp_bnk_name column"
                                                HeaderText="Group Bank Name" SortExpression="grp_bnk_name" UniqueName="grp_bnk_name"
                                                AutoPostBackOnFilter="true" FilterControlWidth="70%" CurrentFilterFunction="StartsWith">
                                                <EditItemTemplate>
                                                    <asp:Label ID="lblGroupBankNameE" runat="server" SkinID="NoBold"></asp:Label>
                                                </EditItemTemplate>
                                                <InsertItemTemplate>
                                                    <telerik:RadTextBox ID="rtbGroupBankName" runat="server" Width="90%" MaxLength="80"
                                                        ClientEvents-OnKeyPress="RestrictEnterKey" TabIndex="11" Style="text-transform: uppercase">
                                                    </telerik:RadTextBox>
                                                    <asp:Label ID="lblGroupBankNamestar" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                    <asp:RequiredFieldValidator ID="rfvGroupBankName" runat="server" ControlToValidate="rtbGroupBankName"
                                                        ValidationGroup="vgPayroll" Display="Dynamic" ErrorMessage="<br />Please enter Group Bank Name"
                                                        ForeColor="Red"></asp:RequiredFieldValidator>
                                                </InsertItemTemplate>
                                                <ClientItemTemplate>
                                                    #= grp_bnk_name #
                                                </ClientItemTemplate>
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                    Width="350px" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="350px" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="acc_numb" FilterControlAltText="Filter acc_numb column"
                                                HeaderText="Account Num" SortExpression="acc_numb" UniqueName="acc_numb" AutoPostBackOnFilter="true"
                                                FilterControlWidth="70%" CurrentFilterFunction="StartsWith">
                                                <EditItemTemplate>
                                                    <asp:Label ID="lblAccoutnNumberE" runat="server" SkinID="NoBold"></asp:Label>
                                                </EditItemTemplate>
                                                <InsertItemTemplate>
                                                    <telerik:RadTextBox ID="rtbAccoutnNumber" runat="server" Width="86%" MaxLength="20"
                                                        ClientEvents-OnKeyPress="RestrictEnterKey" TabIndex="12" Style="text-transform: uppercase">
                                                    </telerik:RadTextBox>
                                                    <asp:Label ID="lblAccoutnNumberstar" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                    <asp:RequiredFieldValidator ID="rfvAccoutnNumber" runat="server" ControlToValidate="rtbAccoutnNumber"
                                                        ValidationGroup="vgPayroll" Display="Dynamic" ErrorMessage="<br />Please enter Account Num"
                                                        ForeColor="Red"></asp:RequiredFieldValidator>
                                                </InsertItemTemplate>
                                                <ClientItemTemplate>
                                                    #= acc_numb #
                                                </ClientItemTemplate>
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                    Width="180px" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="180px" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="aba_rout_numb" FilterControlAltText="Filter aba_rout_numb column"
                                                HeaderText="ABA Routing Num" SortExpression="aba_rout_numb" UniqueName="aba_rout_numb"
                                                AutoPostBackOnFilter="true" FilterControlWidth="70%" CurrentFilterFunction="StartsWith">
                                                <EditItemTemplate>
                                                    <asp:Label ID="lblAbaRoutingNumE" runat="server" SkinID="NoBold"></asp:Label>
                                                </EditItemTemplate>
                                                <InsertItemTemplate>
                                                    <telerik:RadTextBox ID="rtbAbaRoutingNum" runat="server" Width="86%" MaxLength="15"
                                                        ClientEvents-OnKeyPress="RestrictEnterKey" Style="text-transform: uppercase"
                                                        TabIndex="13">
                                                    </telerik:RadTextBox>
                                                    <asp:Label ID="lblAbaRoutingNumstar" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                    <asp:RequiredFieldValidator ID="rfvAbaRoutingNum" runat="server" ControlToValidate="rtbAbaRoutingNum"
                                                        ValidationGroup="vgPayroll" Display="Dynamic" ErrorMessage="<br />Please enter ABA Routing Num"
                                                        ForeColor="Red"></asp:RequiredFieldValidator>
                                                </InsertItemTemplate>
                                                <ClientItemTemplate>
                                                    #= aba_rout_numb #
                                                </ClientItemTemplate>
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                    Width="180px" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="180px" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="grp_aso_pay_id" HeaderText="" SortExpression="grp_aso_pay_id"
                                                UniqueName="grp_aso_pay_id">
                                                <ClientItemTemplate>
                                                    #= grp_aso_pay_id #
                                                </ClientItemTemplate>
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="False" Width="0px" />
                                                <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="0px" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" UniqueName="PayrollDelCmdClmn">
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="True" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="True" />
                                            </telerik:GridButtonColumn>
                                        </Columns>
                                    </MasterTableView>
                                </telerik:RadGrid>
                                <telerik:RadListBox ID="rlbPayServices" runat="server" Style="display: none;">
                                </telerik:RadListBox>
                            </td>
                        </tr>
                        <tr>
                            <td align="center" style="padding-left: 80%">
                                <table>
                                </table>
                            </td>
                        </tr>
                    </table>
                    <table id="tblAsoServices" runat="server" style="table-layout: fixed;" width="100%">
                        <tr>
                            <td>
                                <telerik:RadGrid ID="rgAsoServices" runat="server" GridLines="None" AllowSorting="True"
                                    AllowPaging="true" PagerStyle-AlwaysVisible="true" PageSize="100" AllowFilteringByColumn="true">
                                    <ValidationSettings ValidationGroup="vgAsoServices" />
                                    <ClientSettings>
                                        <ClientEvents OnGridCreated="rgAsoServices_OnGridCreated" OnCommand="rgAsoServices_OnCommand"
                                            OnRowDataBound="rgAsoServices_OnRowDataBound" OnBatchEditOpening="rgAsoServices_OnBatchEditOpening"
                                            OnBatchEditOpened="rgAsoServices_OnBatchEditOpened" OnBatchEditClosed="rgAsoServices_OnBatchEditClosed"
                                            OnBatchEditCellValueChanged="rgAsoServices_OnBatchEditCellValueChanged" />
                                        <Scrolling AllowScroll="true" UseStaticHeaders="true" FrozenColumnsCount="3" />
                                        <Selecting AllowRowSelect="true" />
                                    </ClientSettings>
                                    <MasterTableView AutoGenerateColumns="False" CommandItemDisplay="Top" AllowMultiColumnSorting="true"
                                        ClientDataKeyNames="grp_aso_id,grp_aso_pay_id,ast_id,seq_numb,eff_date,term_date,draft_by_edas,adv_draft_days,draft_by_payroll_prov,supp_doc_req,paid_out,recepient_pty_id,recepient_add_id,pay_sch_days,pay_methods,include_for_fee_calc,remarks,aso_code"
                                        DataKeyNames="grp_aso_id" EditMode="Batch" BatchEditingSettings-EditType="Row"
                                        BatchEditingSettings-OpenEditingEvent="MouseUp">
                                        <NoRecordsTemplate>
                                            <div style="text-align: center">
                                                No records to display
                                            </div>
                                        </NoRecordsTemplate>
                                        <CommandItemTemplate>
                                            <table width="100%">
                                                <tr>
                                                    <td style="width: 20px;">
                                                        <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                            OnClientClick="return rgAsoServicesAddNewButton_OnClientClick(this);" CommandName="InitInsert"
                                                            ToolTip="Add ASO Service" />
                                                    </td>
                                                    <td style="white-space: nowrap; width: 95px">
                                                        <asp:LinkButton ID="lnkAsoServices" runat="server" Text="Add ASO Service" CommandName="InitInsert"
                                                            OnClientClick="return rgAsoServicesAddNewButton_OnClientClick(this);" SkinID="NoBold"></asp:LinkButton>
                                                    </td>
                                                    <td style="white-space: nowrap; width: 20px">
                                                        <asp:ImageButton ID="ibAsoSaveChanges" runat="server" ImageUrl="~/Picture/Save.gif"
                                                            ToolTip="Save changes" OnClientClick="return ibAsoSaveChanges_OnClientClick(this);" />
                                                    </td>
                                                    <td style="white-space: nowrap; width: 75px">
                                                        <asp:LinkButton ID="lbAsoSaveChanges" runat="server" Text="Save changes" OnClientClick="return ibAsoSaveChanges_OnClientClick(this);"></asp:LinkButton>
                                                    </td>
                                                    <td style="white-space: nowrap; width: 20px">
                                                        <asp:ImageButton ID="ibAsoCancelChanges" runat="server" ImageUrl="~/Picture/Cancel.gif"
                                                            ToolTip="Cancel changes" OnClientClick="return ibAsoCancelChanges_OnClientClick(this);" />
                                                    </td>
                                                    <td style="white-space: nowrap;">
                                                        <asp:LinkButton ID="lbAsoCancelChanges" runat="server" Text="Cancel changes" OnClientClick="return ibAsoCancelChanges_OnClientClick(this);"></asp:LinkButton>
                                                    </td>
                                                    <td align="right" style="white-space: nowrap; width: 70px;">
                                                        <asp:LinkButton ID="lnkAsoClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                            OnClientClick="return lnkAsoClearFilter_OnClientClick(this);">
                                                        </asp:LinkButton>
                                                    </td>
                                                    <td align="right" style="white-space: nowrap; width: 63px;">
                                                        <asp:LinkButton ID="lnkAsoShowHideFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"
                                                            OnClientClick="return lnkAsoShowHideFilter_OnClientClick(this);">
                                                        </asp:LinkButton>
                                                    </td>
                                                    <td align="right" width="20px" style="white-space: nowrap;">
                                                        <asp:ImageButton ID="imgASoRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                            Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" OnClientClick="return imgASoRefresh_OnClientClick(this);" />
                                                    </td>
                                                </tr>
                                            </table>
                                        </CommandItemTemplate>
                                        <Columns>
                                            <telerik:GridTemplateColumn DataField="aso_code" FilterControlAltText="Filter aso_code column"
                                                HeaderText="ASO Service" SortExpression="aso_code" UniqueName="aso_code" AutoPostBackOnFilter="true"
                                                FilterControlWidth="70%" CurrentFilterFunction="StartsWith">
                                                <EditItemTemplate>
                                                    <telerik:RadComboBox ID="rcbAsoCode" runat="server" Width="85%" ChangeTextOnKeyBoardNavigation="true"
                                                        EnableLoadOnDemand="true" MarkFirstMatch="true" Filter="StartsWith" DataTextField="aso_code"
                                                        DataValueField="ast_id" EmptyMessage="Select" DropDownWidth="500px" HighlightTemplatedItems="true"
                                                        TabIndex="1" OnClientKeyPressing="OnClientKeyPressing" OnClientDropDownClosed="rcbAsoCode_OnClientDropDownClosed"
                                                        OnClientItemsRequested="OnClientItemsRequested">
                                                        <HeaderTemplate>
                                                            <table>
                                                                <tr>
                                                                    <td align="left" style="width: 130px; vertical-align: top">
                                                                        <asp:Label ID="lblAsoCode" runat="server" Text="ASO Service"></asp:Label>
                                                                    </td>
                                                                    <td align="left" style="width: 250px; vertical-align: top">
                                                                        <asp:Label ID="lblDesc" runat="server" Text="AsoCodeDescription"></asp:Label>
                                                                    </td>
                                                                    <td align="left" style="vertical-align: top">
                                                                        <asp:Label ID="lblSeq" runat="server" Text="Seq"></asp:Label>
                                                                    </td>
                                                                </tr>
                                                            </table>
                                                        </HeaderTemplate>
                                                        <ClientItemTemplate>
                                                            <table>
                                                                <tr>
                                                                    <td align="left" style="width: 130px; vertical-align: top">
                                                                        #= Text #
                                                                    </td>
                                                                    <td align="left" style="width: 250px; vertical-align: top">
                                                                        #= Attributes.description #
                                                                    </td>
                                                                    <td align="left" style="vertical-align: top">
                                                                        #= Attributes.def_seq_num #
                                                                    </td>
                                                                </tr>
                                                            </table>
                                                        </ClientItemTemplate>
                                                        <WebServiceSettings Method="GetServiceTypes" Path="AsoGroupSetup.aspx">
                                                        </WebServiceSettings>
                                                    </telerik:RadComboBox>
                                                    <asp:Label ID="lblPartyStar" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                                    <asp:RequiredFieldValidator ID="rfvParty" runat="server" ControlToValidate="rcbAsoCode"
                                                        ValidationGroup="vgAsoServices" Display="Dynamic" ErrorMessage="Please select ASO Service"
                                                        ForeColor="Red"></asp:RequiredFieldValidator>
                                                </EditItemTemplate>
                                                <ClientItemTemplate>
                                                #= aso_code#
                                                </ClientItemTemplate>
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                    Width="170px" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="170px" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="ast_id" HeaderText="" SortExpression="ast_id"
                                                UniqueName="ast_id">
                                                <ClientItemTemplate>
                                                    #= ast_id #
                                                </ClientItemTemplate>
                                                <EditItemTemplate>
                                                    <telerik:RadTextBox ID="rtbast_id" runat="server">
                                                    </telerik:RadTextBox>
                                                </EditItemTemplate>
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="False" Width="0px" />
                                                <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="0px" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="seq_numb" FilterControlAltText="Filter seq_numb column"
                                                HeaderText="Seq" SortExpression="seq_numb" UniqueName="seq_numb" AutoPostBackOnFilter="true"
                                                FilterControlWidth="67%" CurrentFilterFunction="EqualTo" DataType="System.Decimal">
                                                <EditItemTemplate>
                                                    <telerik:RadNumericTextBox ID="rntbSeqNumber" runat="server" NumberFormat-DecimalDigits="0"
                                                        TabIndex="2" MaxLength="4" EnabledStyle-HorizontalAlign="Right" ClientEvents-OnKeyPress="RestrictDecimalEnterKey"
                                                        Width="80%">
                                                    </telerik:RadNumericTextBox>
                                                    <asp:Label ID="lblReqSeq" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                                    <asp:RequiredFieldValidator ID="rfvSeq" runat="server" ControlToValidate="rntbSeqNumber"
                                                        ValidationGroup="vgAsoServices" Display="Dynamic" ErrorMessage="Please enter Seq"
                                                        ForeColor="Red"></asp:RequiredFieldValidator>
                                                    <asp:RangeValidator ID="rvSeqNumber" runat="server" MinimumValue="-999" MaximumValue="999"
                                                        ControlToValidate="rntbSeqNumber" ValidationGroup="vgAsoServices" ForeColor="Red"
                                                        Display="Dynamic" Type="Currency" Text="Must be in range -999 to 999"></asp:RangeValidator>
                                                </EditItemTemplate>
                                                <ClientItemTemplate>
                                                    #= seq_numb #
                                                </ClientItemTemplate>
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                    Width="80px" />
                                                <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="80px" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="eff_date" FilterControlAltText="Filter eff_date column"
                                                HeaderText="Eff Date" SortExpression="eff_date" UniqueName="eff_date" AutoPostBackOnFilter="true"
                                                FilterControlWidth="70%" DataType="System.DateTime" CurrentFilterFunction="EqualTo">
                                                <EditItemTemplate>
                                                    <telerik:RadDatePicker ID="rdpAsoEffDate" runat="server" Width="90%">
                                                        <DateInput ID="diAsoEffDate" runat="server" DateFormat="MM-dd-yyyy" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                            TabIndex="3" MinDate="01-01-1900" MaxDate="01-01-3000">
                                                        </DateInput>
                                                    </telerik:RadDatePicker>
                                                    <asp:Label ID="lblEFFDatestar" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                    <asp:RequiredFieldValidator ID="rfvDate" runat="server" ControlToValidate="rdpAsoEffDate"
                                                        ValidationGroup="vgAsoServices" Display="Dynamic" ErrorMessage="Please select Eff Date"
                                                        ForeColor="Red"></asp:RequiredFieldValidator>
                                                </EditItemTemplate>
                                                <ClientItemTemplate>
                                                    #= eff_date #
                                                </ClientItemTemplate>
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                    Width="150px" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="150px" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="term_date" FilterControlAltText="Filter term_date column"
                                                HeaderText="Term Date" SortExpression="term_date" UniqueName="term_date" AutoPostBackOnFilter="true"
                                                FilterControlWidth="70%" DataType="System.DateTime" CurrentFilterFunction="EqualTo">
                                                <ItemTemplate>
                                                    <asp:Label ID="lblAsoItTermDate" runat="server" SkinID="NoBold"></asp:Label>
                                                </ItemTemplate>
                                                <EditItemTemplate>
                                                    <telerik:RadDatePicker ID="rdpTermEDate" runat="server" Width="90%">
                                                        <DateInput ID="diAsoTermEDate" runat="server" DateFormat="MM-dd-yyyy" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                            TabIndex="4" MinDate="01-01-1900" MaxDate="01-01-3000">
                                                        </DateInput>
                                                    </telerik:RadDatePicker>
                                                </EditItemTemplate>
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                    Width="150px" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="150px" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="draft_by_edas" FilterControlAltText="Filter draft_by_edas column"
                                                HeaderText="ASO Draft?" SortExpression="draft_by_edas" UniqueName="draft_by_edas"
                                                AutoPostBackOnFilter="true">
                                                <FilterTemplate>
                                                    <telerik:RadComboBox ID="rcbASODraft" runat="server" Width="75%" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("draft_by_edas").CurrentFilterValue %>'
                                                        OnClientSelectedIndexChanged="rcbASODraft_OnClientSelectedIndexChanged" Filter="StartsWith"
                                                        OnClientKeyPressing="OnClientKeyPressing" MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true">
                                                        <Items>
                                                            <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                            <telerik:RadComboBoxItem runat="server" Text="Yes " Value="Y" />
                                                            <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                                        </Items>
                                                    </telerik:RadComboBox>
                                                    <telerik:RadScriptBlock ID="rsbDraftByEdas" runat="server">
                                                        <script type="text/javascript">
                                                            function rcbASODraft_OnClientSelectedIndexChanged(sender, args) {
                                                                var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                if (args.get_item().get_value() == "All")
                                                                    tableView.filter("draft_by_edas", args.get_item().get_value(), "NoFilter");
                                                                else
                                                                    tableView.filter("draft_by_edas", args.get_item().get_value(), "EqualTo");
                                                            }
                                                        </script>
                                                    </telerik:RadScriptBlock>
                                                </FilterTemplate>
                                                <EditItemTemplate>
                                                    <asp:CheckBox ID="cbASODraft" runat="server" TabIndex="5" CssClass="SmallCheckbox" />
                                                </EditItemTemplate>
                                                <ItemTemplate>
                                                    <asp:CheckBox ID="cbASODraft" runat="server" Enabled="false" CssClass="SmallCheckbox" />
                                                </ItemTemplate>
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Width="80px"
                                                    Wrap="True" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="80px" Wrap="True" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="adv_draft_days" FilterControlAltText="Filter adv_draft_days column"
                                                HeaderText="Draft Days" SortExpression="adv_draft_days" UniqueName="adv_draft_days"
                                                AutoPostBackOnFilter="true" FilterControlWidth="67%">
                                                <EditItemTemplate>
                                                    <telerik:RadNumericTextBox ID="rntbadvancedDraftDays" NumberFormat-DecimalDigits="0"
                                                        TabIndex="6" runat="server" MaxLength="3" EnabledStyle-HorizontalAlign="Right"
                                                        ClientEvents-OnKeyPress="RestrictEnterKey" Width="80%">
                                                    </telerik:RadNumericTextBox>
                                                    <asp:Label ID="lbladvancedDraftDaystar" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                    <asp:RequiredFieldValidator ID="rfvadvancedDraftDays" runat="server" ControlToValidate="rntbadvancedDraftDays"
                                                        ValidationGroup="vgAsoServices" Display="Dynamic" ErrorMessage="Please enter Draft Days"
                                                        ForeColor="Red"></asp:RequiredFieldValidator>
                                                    <asp:RangeValidator ID="rvAdvDraftDays" runat="server" MinimumValue="-99" MaximumValue="99"
                                                        Display="Dynamic" ControlToValidate="rntbadvancedDraftDays" ValidationGroup="vgAsoServices"
                                                        ForeColor="Red" Type="Currency" Text="Must be in range -99 to 99"></asp:RangeValidator>
                                                </EditItemTemplate>
                                                <ClientItemTemplate>
                                                    #= adv_draft_days #
                                                </ClientItemTemplate>
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                    Width="80px" />
                                                <ItemStyle HorizontalAlign="right" VerticalAlign="Top" Width="80px" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="draft_by_payroll_prov" FilterControlAltText="Filter draft_by_payroll_prov column"
                                                HeaderText="Pay Draft?" SortExpression="draft_by_payroll_prov" UniqueName="draft_by_payroll_prov"
                                                AutoPostBackOnFilter="true">
                                                <FilterTemplate>
                                                    <telerik:RadComboBox ID="rcbPayDraft" runat="server" Width="75%" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("draft_by_payroll_prov").CurrentFilterValue %>'
                                                        OnClientSelectedIndexChanged="rcbPayDraft_OnClientSelectedIndexChanged" Filter="StartsWith"
                                                        OnClientKeyPressing="OnClientKeyPressing" MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true">
                                                        <Items>
                                                            <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                            <telerik:RadComboBoxItem runat="server" Text="Yes " Value="Y" />
                                                            <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                                        </Items>
                                                    </telerik:RadComboBox>
                                                    <telerik:RadScriptBlock ID="rsbPayDraftt" runat="server">
                                                        <script type="text/javascript">
                                                            function rcbPayDraft_OnClientSelectedIndexChanged(sender, args) {
                                                                var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                if (args.get_item().get_value() == "All")
                                                                    tableView.filter("draft_by_payroll_prov", args.get_item().get_value(), "NoFilter");
                                                                else
                                                                    tableView.filter("draft_by_payroll_prov", args.get_item().get_value(), "EqualTo");
                                                            }
                                                        </script>
                                                    </telerik:RadScriptBlock>
                                                </FilterTemplate>
                                                <EditItemTemplate>
                                                    <asp:CheckBox ID="cbPayDrafttE" runat="server" TabIndex="7" SkinID="NoBold" CssClass="SmallCheckbox" />
                                                </EditItemTemplate>
                                                <ItemTemplate>
                                                    <asp:CheckBox ID="cbPayDrafttE" runat="server" Enabled="false" CssClass="SmallCheckbox" />
                                                </ItemTemplate>
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Width="80px"
                                                    Wrap="True" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="80px" Wrap="True" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="supp_doc_req" FilterControlAltText="Filter supp_doc_req column"
                                                HeaderText="Doc Req?" SortExpression="supp_doc_req" UniqueName="supp_doc_req"
                                                AutoPostBackOnFilter="true">
                                                <FilterTemplate>
                                                    <telerik:RadComboBox ID="rcbSupport" runat="server" Width="75%" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("supp_doc_req").CurrentFilterValue %>'
                                                        OnClientSelectedIndexChanged="rcbSupport_OnClientSelectedIndexChanged" Filter="StartsWith"
                                                        OnClientKeyPressing="OnClientKeyPressing" MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true">
                                                        <Items>
                                                            <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                            <telerik:RadComboBoxItem runat="server" Text="Yes " Value="Y" />
                                                            <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                                        </Items>
                                                    </telerik:RadComboBox>
                                                    <telerik:RadScriptBlock ID="rsbSupportReq" runat="server">
                                                        <script type="text/javascript">
                                                            function rcbSupport_OnClientSelectedIndexChanged(sender, args) {
                                                                var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                if (args.get_item().get_value() == "All")
                                                                    tableView.filter("supp_doc_req", args.get_item().get_value(), "NoFilter");
                                                                else
                                                                    tableView.filter("supp_doc_req", args.get_item().get_value(), "EqualTo");
                                                            }
                                                        </script>
                                                    </telerik:RadScriptBlock>
                                                </FilterTemplate>
                                                <EditItemTemplate>
                                                    <asp:CheckBox ID="cbSupport" runat="server" TabIndex="8" SkinID="NoBold" CssClass="SmallCheckbox" />
                                                </EditItemTemplate>
                                                <ItemTemplate>
                                                    <asp:CheckBox ID="cbSupport" runat="server" Enabled="false" CssClass="SmallCheckbox" />
                                                </ItemTemplate>
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Width="80px"
                                                    Wrap="True" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="80px" Wrap="True" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="paid_out" FilterControlAltText="Filter paid_out column"
                                                HeaderText="Paid Out?" SortExpression="paid_out" UniqueName="paid_out" AutoPostBackOnFilter="true">
                                                <FilterTemplate>
                                                    <telerik:RadComboBox ID="rcbPaidOut" runat="server" Width="75%" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("paid_out").CurrentFilterValue %>'
                                                        OnClientSelectedIndexChanged="rcbPaidOut_OnClientSelectedIndexChanged" Filter="StartsWith"
                                                        OnClientKeyPressing="OnClientKeyPressing" MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true">
                                                        <Items>
                                                            <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                            <telerik:RadComboBoxItem runat="server" Text="Yes " Value="Y" />
                                                            <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                                        </Items>
                                                    </telerik:RadComboBox>
                                                    <telerik:RadScriptBlock ID="rsbPaidOut" runat="server">
                                                        <script type="text/javascript">
                                                            function rcbPaidOut_OnClientSelectedIndexChanged(sender, args) {
                                                                var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                if (args.get_item().get_value() == "All")
                                                                    tableView.filter("paid_out", args.get_item().get_value(), "NoFilter");
                                                                else
                                                                    tableView.filter("paid_out", args.get_item().get_value(), "EqualTo");
                                                            }
                                                        </script>
                                                    </telerik:RadScriptBlock>
                                                </FilterTemplate>
                                                <EditItemTemplate>
                                                    <asp:CheckBox ID="cbPaidOut" runat="server" TabIndex="9" SkinID="NoBold" CssClass="SmallCheckbox" />
                                                </EditItemTemplate>
                                                <ItemTemplate>
                                                    <asp:CheckBox ID="cbPaidOut" runat="server" Enabled="false" CssClass="SmallCheckbox" />
                                                </ItemTemplate>
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Width="80px"
                                                    Wrap="True" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="80px" Wrap="True" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="pty_num" FilterControlAltText="Filter pty_num column"
                                                HeaderText="Recipient" SortExpression="pty_num" UniqueName="pty_num" AutoPostBackOnFilter="true"
                                                FilterControlWidth="75%" CurrentFilterFunction="StartsWith">
                                                <EditItemTemplate>
                                                    <telerik:RadComboBox ID="rcbPTYNUM" runat="server" Width="80%" ChangeTextOnKeyBoardNavigation="true"
                                                        MarkFirstMatch="true" Filter="StartsWith" TabIndex="10" OnClientKeyPressing="OnClientKeyPressing"
                                                        DataTextField="pty_num" OnClientDropDownOpening="rcbPTYNUM_OnClientDropDownOpening"
                                                        AppendDataBoundItems="true" EnableLoadOnDemand="true" EmptyMessage="" OnClientDropDownClosed="rcbPTYNUM_OnClientDropDownClosed"
                                                        OnClientItemsRequesting="rcbPTYNUM_OnClientItemsRequesting" OnClientItemsRequested="OnClientItemsRequested"
                                                        DataValueField="recepient_pty_id" DropDownWidth="350px" HighlightTemplatedItems="true">
                                                        <HeaderTemplate>
                                                            <table>
                                                                <tr>
                                                                    <td align="left" style="width: 100px; vertical-align: top">
                                                                        <asp:Label ID="lblPTYNUM" runat="server" Text="Party Num"></asp:Label>
                                                                    </td>
                                                                    <td align="left" style="vertical-align: top">
                                                                        <asp:Label ID="lblDescName" runat="server" Text="Name"></asp:Label>
                                                                    </td>
                                                                </tr>
                                                            </table>
                                                        </HeaderTemplate>
                                                        <ClientItemTemplate>
                                                            <table>
                                                                <tr>
                                                                    <td align="left" valign="top" style="width: 100px;">
                                                                     #= Text #
                                                                    </td>
                                                                    <td align="left" valign="top">
                                                                     #= Attributes.name #
                                                                    </td>                                                                    
                                                                </tr>
                                                            </table>
                                                        </ClientItemTemplate>
                                                        <WebServiceSettings Path="AsoGroupSetup.aspx" Method="GetPartyNum">
                                                        </WebServiceSettings>
                                                    </telerik:RadComboBox>
                                                </EditItemTemplate>
                                                <ItemTemplate>
                                                    <asp:Label ID="lblPty_numIT" runat="server" SkinID="NoBold"></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                    Width="200px" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="200px" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="recepient_pty_id" HeaderText="" SortExpression="recepient_pty_id"
                                                UniqueName="recepient_pty_id">
                                                <ItemTemplate>
                                                    <asp:Label ID="lblrecepient_pty_id" runat="server" SkinID="NoBold"></asp:Label>
                                                </ItemTemplate>
                                                <EditItemTemplate>
                                                    <telerik:RadTextBox ID="rtbrecepient_pty_id" runat="server">
                                                    </telerik:RadTextBox>
                                                </EditItemTemplate>
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="False" Width="0px" />
                                                <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="0px" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="pty_name" FilterControlAltText="Filter pty_name column"
                                                HeaderText="Recipient Name" SortExpression="pty_name" UniqueName="pty_name" FilterControlWidth="75%"
                                                AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                                <EditItemTemplate>
                                                    <asp:Label ID="lblRecppName" runat="server" SkinID="NoBold"></asp:Label>
                                                </EditItemTemplate>
                                                <ItemTemplate>
                                                    <asp:Label ID="lblRecppName" runat="server" SkinID="NoBold" />
                                                </ItemTemplate>
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Width="350px" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="350px" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="address" HeaderText="Recipient Address" SortExpression="address"
                                                UniqueName="address" AllowSorting="true" FilterControlWidth="75%" AllowFiltering="false">
                                                <EditItemTemplate>
                                                    <telerik:RadComboBox ID="rcbAddress" runat="server" Width="95%" ChangeTextOnKeyBoardNavigation="true"
                                                        EnableLoadOnDemand="true" TabIndex="11" MarkFirstMatch="true" Filter="StartsWith"
                                                        DataTextField="Address" DataValueField="recepient_add_id" OnClientItemsRequesting="rcbAddress_OnClientItemsRequesting"
                                                        OnClientItemsRequested="OnClientItemsRequested" OnClientDropDownClosed="rcbAddress_OnClientDropDownClosed"
                                                        OnClientDropDownOpening="rcbAddress_OnClientDropDownOpening" OnClientKeyPressing="OnClientKeyPressing"
                                                        DropDownWidth="920px" HighlightTemplatedItems="true">
                                                        <HeaderTemplate>
                                                            <table>
                                                                <tr>
                                                                    <td align="left" style="width: 150px; vertical-align: top">
                                                                        <asp:Label ID="lblProvider" runat="server" Text="Provider"></asp:Label>
                                                                    </td>
                                                                    <td align="left" style="width: 350px; vertical-align: top">
                                                                        <asp:Label ID="lbladdress" runat="server" Text="Address"></asp:Label>
                                                                    </td>
                                                                    <td align="left" style="width: 100px; vertical-align: top">
                                                                        <asp:Label ID="lblEffDate" runat="server" Text="Eff Date"></asp:Label>
                                                                    </td>
                                                                    <td align="left" style="width: 100px; vertical-align: top">
                                                                        <asp:Label ID="lblTermDate" runat="server" Text="Term Date"></asp:Label>
                                                                    </td>
                                                                    <td align="left" style="width: 170px; vertical-align: top">
                                                                        <asp:Label ID="lbltin" runat="server" Text="TIN"></asp:Label>
                                                                    </td>
                                                                    <td align="left" style="vertical-align: top">
                                                                        <asp:Label ID="lblAddTpeIt" runat="server" Text="Address Type"></asp:Label>
                                                                    </td>
                                                                </tr>
                                                            </table>
                                                        </HeaderTemplate>
                                                        <ClientItemTemplate>
                                                            <table>
                                                                <tr>
                                                                    <td align="left" style="width: 150px"  valign="top" >
                                                                        #= Attributes.PROVIDER #  
                                                                    </td>
                                                                    <td align="left" style="width: 350px"  valign="top">
                                                                        #= Text #
                                                                    </td>
                                                                    <td align="left" style="width: 100px"  valign="top">
                                                                          #= Attributes.effective_date #  
                                                                    </td>
                                                                    <td align="left" style="width: 100px"  valign="top">
                                                                        #= Attributes.termination_date #  
                                                                    </td>
                                                                    <td align="left" style="width: 170px"  valign="top">
                                                                        #= Attributes.fid_ssn #  
                                                                    </td>
                                                                    <td align="left" valign="top">
                                                                        #= Attributes.add_type_code #  
                                                                    </td>
                                                                </tr>
                                                            </table>
                                                        </ClientItemTemplate>
                                                        <WebServiceSettings Path="AsoGroupSetup.aspx" Method="GetAddressRecipient">
                                                        </WebServiceSettings>
                                                    </telerik:RadComboBox>
                                                </EditItemTemplate>
                                                <ItemTemplate>
                                                    <asp:Label ID="lbladdressIT" runat="server" SkinID="NoBold"></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                    Width="600px" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="600px" Wrap="true" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="recepient_add_id" HeaderText="" SortExpression="recepient_add_id"
                                                UniqueName="recepient_add_id">
                                                <ItemTemplate>
                                                    <asp:Label ID="lblrecepient_add_id" runat="server" SkinID="NoBold"></asp:Label>
                                                </ItemTemplate>
                                                <EditItemTemplate>
                                                    <telerik:RadTextBox ID="rtbrecepient_add_id" runat="server">
                                                    </telerik:RadTextBox>
                                                </EditItemTemplate>
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="False" Width="0px" />
                                                <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="0px" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="pay_sch_days" FilterControlAltText="Filter pay_sch_days column"
                                                HeaderText="Pay Sch Days" SortExpression="pay_sch_days" UniqueName="pay_sch_days"
                                                AutoPostBackOnFilter="true" FilterControlWidth="70%" DataType="System.Decimal"
                                                CurrentFilterFunction="EqualTo">
                                                <EditItemTemplate>
                                                    <telerik:RadNumericTextBox ID="rntbPaySchDays" NumberFormat-DecimalDigits="0" runat="server"
                                                        TabIndex="12" MaxLength="3" EnabledStyle-HorizontalAlign="Right" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                        Width="80%">
                                                    </telerik:RadNumericTextBox>
                                                    <asp:Label ID="lblPaySchDays" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                    <br />
                                                    <asp:RequiredFieldValidator ID="rfvPaySchDays" runat="server" ControlToValidate="rntbPaySchDays"
                                                        ValidationGroup="vgAsoServices" Display="Dynamic" ErrorMessage="Please enter Pay Sch Days"
                                                        ForeColor="Red"></asp:RequiredFieldValidator>
                                                    <asp:RangeValidator ID="rvPaySchDays" runat="server" MinimumValue="-99" MaximumValue="99"
                                                        ControlToValidate="rntbPaySchDays" ValidationGroup="vgAsoServices" ForeColor="Red"
                                                        Display="Dynamic" Type="Currency" Text="Must be in range -99 to 99"></asp:RangeValidator>
                                                </EditItemTemplate>
                                                <ClientItemTemplate>
                                                    #= pay_sch_days #
                                                </ClientItemTemplate>
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                    Width="100px" />
                                                <ItemStyle HorizontalAlign="right" VerticalAlign="Top" Width="100px" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="pay_methods" FilterControlAltText="Filter pay_methods column"
                                                HeaderText="Payment Method" SortExpression="pay_methods" UniqueName="pay_methods"
                                                AutoPostBackOnFilter="true">
                                                <FilterTemplate>
                                                    <telerik:RadComboBox ID="rcbPaymentMethod" runat="server" Filter="StartsWith" OnClientKeyPressing="OnClientKeyPressing"
                                                        MarkFirstMatch="true" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("pay_methods").CurrentFilterValue %>'
                                                        Width="90%" OnClientSelectedIndexChanged="rcbPaymentMethod_OnClientSelectedIndexChanged"
                                                        ChangeTextOnKeyBoardNavigation="true">
                                                        <Items>
                                                            <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                            <telerik:RadComboBoxItem runat="server" Text="NONE" Value="NONE" />
                                                            <telerik:RadComboBoxItem runat="server" Text="CHECK" Value="CHECK" />
                                                            <telerik:RadComboBoxItem runat="server" Text="WIRE" Value="WIRE" />
                                                            <telerik:RadComboBoxItem runat="server" Text="ACH" Value="ACH" />
                                                            <telerik:RadComboBoxItem runat="server" Text="TRANSFER" Value="TRANSFER" />
                                                        </Items>
                                                    </telerik:RadComboBox>
                                                    <telerik:RadScriptBlock ID="rsbdasFeeMethod" runat="server">
                                                        <script type="text/javascript">
                                                            function rcbPaymentMethod_OnClientSelectedIndexChanged(sender, args) {
                                                                var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                if (args.get_item().get_value() != "All")
                                                                    tableView.filter("pay_methods", args.get_item().get_value(), "EqualTo");
                                                                else
                                                                    tableView.filter("pay_methods", args.get_item().get_value(), "NoFilter");
                                                            }
                                                        </script>
                                                    </telerik:RadScriptBlock>
                                                </FilterTemplate>
                                                <EditItemTemplate>
                                                    <telerik:RadComboBox ID="rcbPayMethod" EmptyMessage="Select" Filter="StartsWith"
                                                        TabIndex="13" OnClientKeyPressing="OnClientKeyPressing" MarkFirstMatch="true"
                                                        ChangeTextOnKeyBoardNavigation="true" runat="server" Width="80%">
                                                        <Items>
                                                            <telerik:RadComboBoxItem runat="server" Text="NONE" Value="NONE" />
                                                            <telerik:RadComboBoxItem runat="server" Text="CHECK" Value="CHECK" />
                                                            <telerik:RadComboBoxItem runat="server" Text="WIRE" Value="WIRE" />
                                                            <telerik:RadComboBoxItem runat="server" Text="ACH" Value="ACH" />
                                                            <telerik:RadComboBoxItem runat="server" Text="TRANSFER" Value="TRANSFER" />
                                                        </Items>
                                                    </telerik:RadComboBox>
                                                    <asp:Label ID="lblPayMethodStar" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                    <br />
                                                    <asp:RequiredFieldValidator ID="rfvPayMethod" runat="server" ControlToValidate="rcbPayMethod"
                                                        ValidationGroup="vgAsoServices" Display="Dynamic" ErrorMessage="Please select Payment Method"
                                                        ForeColor="Red"></asp:RequiredFieldValidator>
                                                </EditItemTemplate>
                                                <ClientItemTemplate>
                                                    #= pay_methods #
                                                </ClientItemTemplate>
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                    Width="130px" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="130px" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="include_for_fee_calc" FilterControlAltText="Filter include_for_fee_calc column"
                                                HeaderText="Fee Calc?" SortExpression="include_for_fee_calc" UniqueName="include_for_fee_calc"
                                                AutoPostBackOnFilter="true">
                                                <FilterTemplate>
                                                    <telerik:RadComboBox ID="rcbFeeCalc" runat="server" Width="75%" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("include_for_fee_calc").CurrentFilterValue %>'
                                                        OnClientSelectedIndexChanged="rcbFeeCalc_OnClientSelectedIndexChanged" Filter="StartsWith"
                                                        OnClientKeyPressing="OnClientKeyPressing" MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true">
                                                        <Items>
                                                            <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                            <telerik:RadComboBoxItem runat="server" Text="Yes " Value="Y" />
                                                            <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                                        </Items>
                                                    </telerik:RadComboBox>
                                                    <telerik:RadScriptBlock ID="rsbFeeCalc" runat="server">
                                                        <script type="text/javascript">
                                                            function rcbFeeCalc_OnClientSelectedIndexChanged(sender, args) {
                                                                var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                if (args.get_item().get_value() == "All")
                                                                    tableView.filter("include_for_fee_calc", args.get_item().get_value(), "NoFilter");
                                                                else
                                                                    tableView.filter("include_for_fee_calc", args.get_item().get_value(), "EqualTo");
                                                            }
                                                        </script>
                                                    </telerik:RadScriptBlock>
                                                </FilterTemplate>
                                                <EditItemTemplate>
                                                    <asp:CheckBox ID="cbFeeCalc" runat="server" TabIndex="14" Enabled="false" CssClass="SmallCheckbox" />
                                                </EditItemTemplate>
                                                <InsertItemTemplate>
                                                    <asp:CheckBox ID="cbFeeCalc" runat="server" TabIndex="14" CssClass="SmallCheckbox" />
                                                </InsertItemTemplate>
                                                <ItemTemplate>
                                                    <asp:CheckBox ID="cbFeeCalc" runat="server" Enabled="false" CssClass="SmallCheckbox" />
                                                </ItemTemplate>
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Width="80px"
                                                    Wrap="True" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="80px" Wrap="True" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="remarks" FilterControlAltText="Filter remarks column"
                                                HeaderText="Remarks" SortExpression="remarks" UniqueName="remarks" AutoPostBackOnFilter="true"
                                                FilterControlWidth="75%" CurrentFilterFunction="StartsWith">
                                                <EditItemTemplate>
                                                    <telerik:RadTextBox ID="rtbremarks" runat="server" Width="86%" MaxLength="255" TabIndex="15"
                                                        ClientEvents-OnKeyPress="RestrictEnterKey" Style="text-transform: uppercase">
                                                    </telerik:RadTextBox>
                                                </EditItemTemplate>
                                                <ItemTemplate>
                                                    <asp:Label ID="lblRemarksIt" runat="server" SkinID="NoBold"></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                    Width="300px" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="300px" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="gl_account" FilterControlAltText="Filter gl_account column"
                                                HeaderText="GL Account" SortExpression="gl_account" UniqueName="gl_account" FilterControlWidth="70%"
                                                AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                                <EditItemTemplate>
                                                    <asp:Label ID="lblGlAcc" runat="server" SkinID="NoBold"></asp:Label>
                                                </EditItemTemplate>
                                                <ClientItemTemplate>
                                                    #= gl_account #
                                                </ClientItemTemplate>
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="False"
                                                    Width="150px" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="150px" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="description" FilterControlAltText="Filter description column"
                                                HeaderText="Description" SortExpression="description" UniqueName="description"
                                                FilterControlWidth="75%" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                                <EditItemTemplate>
                                                    <asp:Label ID="lblDesc" runat="server" SkinID="NoBold"></asp:Label>
                                                </EditItemTemplate>
                                                <ItemTemplate>
                                                    <asp:Label ID="lblDesc" runat="server" SkinID="NoBold"></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="False"
                                                    Width="220px" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="220px" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="grp_aso_id" HeaderText="" SortExpression="grp_aso_id"
                                                UniqueName="grp_aso_id">
                                                <ClientItemTemplate>
                                                    #= grp_aso_id #
                                                </ClientItemTemplate>
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="False" Width="0px" />
                                                <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="0px" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" UniqueName="ASOServicesDelCmdClmn">
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="30px" Wrap="True" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="30px" Wrap="True" />
                                            </telerik:GridButtonColumn>
                                        </Columns>
                                    </MasterTableView>
                                </telerik:RadGrid>
                                <telerik:RadListBox ID="rlbAsoServices" runat="server" Style="display: none">
                                </telerik:RadListBox>
                            </td>
                        </tr>
                    </table>
                    <table>
                        <tr>
                            <td>
                                <asp:HiddenField ID="hfAsoGroupID" runat="server" />
                                <asp:HiddenField ID="hfSelRecord" runat="server" />
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
        </table>
        <table id="tblSch" runat="server" style="table-layout: fixed;">
            <tr>
                <td>
                    <telerik:RadWindow ID="rwSchedule" runat="server" Title="Payroll Schedules" VisibleOnPageLoad="false"
                        AutoSize="true" OnClientBeforeShow="rwSchedule_OnClientShow" Behaviors="Close, Move"
                        OnClientBeforeClose="rwSchedule_OnClientBeforeClose" Modal="true" VisibleStatusbar="false"
                        DestroyOnClose="true" KeepInScreenBounds="true" Width="500px">
                        <ContentTemplate>
                            <table id="tblSchedule" runat="server" style="table-layout: fixed;">
                                <tr>
                                    <td>
                                        <telerik:RadGrid ID="rgSchedule" runat="server" GroupPanelPosition="Top" GridLines="None"
                                            AllowSorting="true" AllowFilteringByColumn="false" PageSize="100" PagerStyle-AlwaysVisible="false"
                                            ResolvedRenderMode="Classic" Width="400px">
                                            <ValidationSettings ValidationGroup="vgSchedule" />
                                            <ClientSettings>
                                                <Selecting AllowRowSelect="true" />
                                                <Scrolling UseStaticHeaders="true" AllowScroll="true" />
                                                <ClientEvents OnGridCreated="rgSchedule_OnGridCreated" OnCommand="rgSchedule_OnCommand"
                                                    OnBatchEditCellValueChanged="rgSchedule_OnBatchEditCellValueChanged" />
                                            </ClientSettings>
                                            <MasterTableView EditMode="Batch" AutoGenerateColumns="false" ClientDataKeyNames="aso_pay_id,aso_pay_sch_id,schedule_date"
                                                CommandItemDisplay="Top" AllowMultiColumnSorting="true" BatchEditingSettings-EditType="Row">
                                                <CommandItemSettings ShowAddNewRecordButton="false" RefreshText="" />
                                                <NoRecordsTemplate>
                                                    <div style="text-align: center">
                                                        No records to display
                                                    </div>
                                                </NoRecordsTemplate>
                                                <CommandItemTemplate>
                                                    <table width="100%">
                                                        <tr>
                                                            <td style="white-space: nowrap; width: 5px">
                                                                <asp:ImageButton ID="ibSaveChanges" runat="server" ImageUrl="~/Picture/Save.gif"
                                                                    OnClientClick="return ibSaveChanges_OnClientClick(this)" ToolTip="Save changes" />
                                                            </td>
                                                            <td style="white-space: nowrap; width: 8px">
                                                                <asp:LinkButton ID="lbSaveChanges" runat="server" Text="Save changes" OnClientClick="return ibSaveChanges_OnClientClick(this)"></asp:LinkButton>
                                                            </td>
                                                            <td style="white-space: nowrap; width: 5px">
                                                                <asp:ImageButton ID="ibCancelChanges" runat="server" ImageUrl="~/Picture/Cancel.gif"
                                                                    OnClientClick="return ibCancelChanges_OnClientClick(this);" ToolTip="Cancel changes" />
                                                            </td>
                                                            <td style="white-space: nowrap;">
                                                                <asp:LinkButton ID="lbCancelChanges" runat="server" Text="Cancel changes" OnClientClick="return ibCancelChanges_OnClientClick(this);"></asp:LinkButton>
                                                            </td>
                                                            <td align="right" width="20px" style="white-space: nowrap;">
                                                                <asp:ImageButton ID="imgScheduleRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                    Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" OnClientClick="return imgScheduleRefresh_OnClientClick(this);" />
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </CommandItemTemplate>
                                                <Columns>
                                                    <telerik:GridTemplateColumn DataField="aso_pay_id" FilterControlAltText="Filter aso_pay_id column"
                                                        HeaderText="Grp Aso Pay Id" SortExpression="aso_pay_id" UniqueName="aso_pay_id"
                                                        Display="false">
                                                        <ClientItemTemplate>
                                                            #= aso_pay_id #
                                                        </ClientItemTemplate>
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="False"
                                                            Width="0px" />
                                                        <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="0px" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="aso_pay_sch_id" FilterControlAltText="Filter aso_pay_sch_id column"
                                                        HeaderText="Aso Pay Sch Id" SortExpression="aso_pay_sch_id" UniqueName="aso_pay_sch_id"
                                                        Display="false">
                                                        <ClientItemTemplate>
                                                            #= aso_pay_sch_id #
                                                        </ClientItemTemplate>
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="False"
                                                            Width="0px" />
                                                        <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="0px" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="schedule_seq" HeaderText="Seq" SortExpression="schedule_seq"
                                                        UniqueName="schedule_seq">
                                                        <EditItemTemplate>
                                                            <asp:Label ID="lblSeqSch" runat="server" SkinID="NoBold"></asp:Label>
                                                        </EditItemTemplate>
                                                        <ClientItemTemplate>
                                                            #= schedule_seq #
                                                        </ClientItemTemplate>
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                            Width="80px" />
                                                        <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="80px" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="schedule_date" HeaderText="Schedule Date"
                                                        SortExpression="schedule_date" UniqueName="schedule_date" DataType="System.DateTime">
                                                        <ClientItemTemplate>
                                                            #= schedule_date #
                                                        </ClientItemTemplate>
                                                        <EditItemTemplate>
                                                            <telerik:RadDatePicker ID="rdpSchDate" TabIndex="6" runat="server" Width="80%" MinDate="01-01-1900"
                                                                MaxDate="01-01-3000">
                                                                <DateInput ID="diDate" runat="server" DateFormat="MM-dd-yyyy" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                                    TabIndex="1" ClientEvents-OnValueChanged="rdpSchDate_OnValueChanged">
                                                                </DateInput>
                                                            </telerik:RadDatePicker>
                                                            <asp:Label ID="lblSchDatestar" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                            <asp:RequiredFieldValidator ID="rfvSchDate" runat="server" ControlToValidate="rdpSchDate"
                                                                Display="Dynamic" ValidationGroup="vgSchedule" ErrorMessage="Please select Schedule Date"
                                                                ForeColor="Red"></asp:RequiredFieldValidator>
                                                        </EditItemTemplate>
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                            Width="150px" />
                                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="150px" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="day" HeaderText="Day" SortExpression="day"
                                                        UniqueName="day" AllowFiltering="False" DataType="System.DateTime" AllowSorting="true">
                                                        <ClientItemTemplate>
                                                            #= day #
                                                        </ClientItemTemplate>
                                                        <EditItemTemplate>
                                                            <asp:Label ID="lblitDay" runat="server" SkinID="NoBold"></asp:Label>
                                                        </EditItemTemplate>
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                            Width="90px" />
                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="90px" />
                                                    </telerik:GridTemplateColumn>
                                                </Columns>
                                            </MasterTableView>
                                        </telerik:RadGrid>
                                        <telerik:RadListBox ID="rlbSchedule" runat="server" Style="display: none">
                                        </telerik:RadListBox>
                                    </td>
                                </tr>
                            </table>
                        </ContentTemplate>
                    </telerik:RadWindow>
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
