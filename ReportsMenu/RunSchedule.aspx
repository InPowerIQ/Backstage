<%@ Page Language="VB" AutoEventWireup="false" CodeFile="RunSchedule.aspx.vb" Inherits="ReportsMenu_RunSchedule" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="fmRunSchedule" runat="server">
        <telerik:RadAjaxLoadingPanel ID="ralpRunSchedule" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadScriptManager ID="rsmRunSchedule" runat="server" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js"></asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js"></asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js"></asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadScriptBlock ID="rsbRunSchedule" runat="server">
            <script type="text/javascript">
                var alertFlag = "YES";

                $(document).ready(function () { $("input").attr("autocomplete", "off"); });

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
                var browserWinHeight = "";
                var browserWinWidth = "";

                function rgRunSchedule_OnGridCreated(sender, args) {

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

                    var GridControlHt = (browserWinHeight - 240);
                    var GridScrollArea = sender.GridDataDiv;
                    var GriddataHeight = sender.get_masterTableView().get_element().clientHeight;

                    if (GridControlHt > GriddataHeight) {
                        GridScrollArea.style.height = GriddataHeight + 17 + "px";
                    }
                    else {
                        GridScrollArea.style.height = GridControlHt + "px";
                    }
                }

                function pageLoad() {
                    BindRunSchedule();
                    $telerik.findElement($find("<%= rgRunSchedule.ClientID %>").get_element(), "lnkRunSchFilter").click();
                }

                var CurrentPanel = "";

                function BindRunSchedule() {
                    if (CurrentPanel == "") {
                        CurrentPanel = "<%= tblRunSchedule.ClientID %>";
                        $find("<%= ralpRunSchedule.ClientID %>").show(CurrentPanel);
                    }

                    var rgRunSchedule = $find("<%= rgRunSchedule.ClientID %>").get_masterTableView()
                    var SortExp = rgRunSchedule.get_sortExpressions().toString();
                    var FilterExp = rgRunSchedule.get_filterExpressions().toList();
                    var CurrPageIndex = rgRunSchedule.get_currentPageIndex();
                    var PageSize = rgRunSchedule.get_pageSize();
                    PageMethods.GetScheduleReports(CurrPageIndex, PageSize, SortExp, FilterExp, GetScheduleReportsSuccess, GetScheduleReportsFailure)

                    function GetScheduleReportsSuccess(Result) {
                        if (Result.length > 0) {
                            if (Result[0].ErrMsg == "SUCCESS") {
                                var rgRunSchedule = $find("<%= rgRunSchedule.ClientID %>").get_masterTableView()
                                rgRunSchedule.set_virtualItemCount(Result[0].RowCount);
                                rgRunSchedule.set_dataSource(Result)
                                rgRunSchedule.dataBind();
                            }
                            else {
                                alert(Result[0].ErrMsg);
                            }
                        }
                        else {
                            BindEmptyRunSchedule()
                        }
                        rgRunSchedule_OnGridCreated($find("<%= rgRunSchedule.ClientID %>"), '')
                        if (CurrentPanel != "") {
                            $find("<%= ralpRunSchedule.ClientID %>").hide(CurrentPanel);
                            CurrentPanel = "";
                        }
                    }


                    function GetScheduleReportsFailure(Result) {
                        if (CurrentPanel != "") {
                            $find("<%= ralpRunSchedule.ClientID %>").hide(CurrentPanel);
                            CurrentPanel = "";
                        }
                        alert(Result.get_message());
                    }
                }

                function BindEmptyRunSchedule() {
                    var rgRunSchedule = $find("<%= rgRunSchedule.ClientID %>").get_masterTableView()
                    rgRunSchedule.set_virtualItemCount(0);
                    rgRunSchedule.set_dataSource(new Array())
                    rgRunSchedule.dataBind();
                }


                var ScheduleMode = "";

                function rgRunSchedule_OnCommand(sender, args) {
                    args.set_cancel(true);

                    if (args.get_commandName() == "Edit") {
                        sender.clearSelectedItems()
                        sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].set_selected(true);
                        $find("<%= rwRunSchSave.ClientID %>" + "_C_rcbGroup").clearItems();
                        $find("<%= rwRunSchSave.ClientID %>" + "_C_rcbGroup").clearSelection();
                        $find("<%= rwRunSchSave.ClientID %>" + "_C_rcbOutputType").clearItems();
                        $find("<%= rwRunSchSave.ClientID %>" + "_C_rcbOutputType").clearSelection();
                        $find("<%= rwRunSchSave.ClientID %>" + "_C_rcbReportName").clearItems();
                        $find("<%= rwRunSchSave.ClientID %>" + "_C_rcbReportName").clearSelection();
                        var schRptId = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("sch_rep_id");
                        PageMethods.GetEditSchedule(schRptId, GetEditScheduleSuccess, GetEditScheduleFailure)
                    }

                    if ((args.get_commandName() == "Sort") || (args.get_commandName() == "Filter") || (args.get_commandName() == "Page") || (args.get_commandName() == "PageSize")) {
                        BindRunSchedule();
                    }

                }

                function GetEditScheduleFailure(Result) {
                    alert(Result.get_message());
                }

                function GetEditScheduleSuccess(Result) {
                    if (Result.length > 0) {
                        if (Result[0].ErrMsg == "SUCCESS") {
                            var rcbReportName = $find("<%= rwRunSchSave.ClientID %>" + "_C_rcbReportName");
                            var rcbOutputType = $find("<%= rwRunSchSave.ClientID %>" + "_C_rcbOutputType");
                            var rcbDestType = $find("<%= rwRunSchSave.ClientID %>" + "_C_rcbDestType");
                            var rcbGroup = $find("<%= rwRunSchSave.ClientID %>" + "_C_rcbGroup");

                            if ((Result[0].grp_num != null) && (Result[0].con_con_id != null)) {
                                rcbGroup.set_text(Result[0].grp_num);
                                rcbGroup.set_value(Result[0].con_con_id);
                            }
                            else {
                                rcbGroup.clearSelection();
                            }

                            if (Result[0].rep_loc_code != null) {
                                $find("<%= rwRunSchSave.ClientID %>" + "_C_rtbRepLoc").set_value(Result[0].rep_loc_code);
                            }
                            else {
                                $find("<%= rwRunSchSave.ClientID %>" + "_C_rtbRepLoc").clear();
                            }

                            if ((Result[0].report_code != null) && (Result[0].report_id != null)) {
                                rcbReportName.set_text(Result[0].report_code);
                                rcbReportName.set_value(Result[0].report_id);
                            }
                            else {
                                rcbReportName.clearItems();
                                rcbReportName.clearSelection();
                            }
                            if (Result[0].info != null) {
                                $find("<%= rwRunSchSave.ClientID %>" + "_C_rtbContactinfo").set_value(Result[0].info);
                            }
                            else {
                                $find("<%= rwRunSchSave.ClientID %>" + "_C_rtbContactinfo").clear();
                            }
                            if (Result[0].pty_name != null) {
                                $find("<%= rwRunSchSave.ClientID %>" + "_C_rtbReceipientName").set_value(Result[0].pty_name);
                            }
                            else {
                                $find("<%= rwRunSchSave.ClientID %>" + "_C_rtbReceipientName").clear();
                            }

                            if ((Result[0].rep_des_code != null) && (Result[0].des_id != null)) {
                                rcbDestType.set_text(Result[0].rep_des_code);
                                rcbDestType.set_value(Result[0].des_id);
                            }
                            else {
                                rcbDestType.clearItems();
                                rcbDestType.clearSelection();
                            }

                            if ((Result[0].fmt_code != null) && (Result[0].fmt_id != null)) {
                                rcbOutputType.set_text(Result[0].fmt_code);
                                rcbOutputType.set_value(Result[0].fmt_id);
                                document.getElementById("<% =hfAllowPdf.ClientID%>").value = Result[0].allow_pdf_flag;
                                document.getElementById("<% =hfAllowExcel.ClientID%>").value = Result[0].allow_excel_flag;
                            }
                            else {
                                rcbOutputType.clearItems();
                                rcbOutputType.clearSelection();
                            }

                            if (Result[0].con_typ_code != null) {
                                $find("<%= rwRunSchSave.ClientID %>" + "_C_rtbContactType").set_value(Result[0].con_typ_code);
                            }
                            else {
                                $find("<%= rwRunSchSave.ClientID %>" + "_C_rtbContactType").clear();
                            }

                            if (Result[0].inf_typ_code != null) {
                                $find("<%= rwRunSchSave.ClientID %>" + "_C_rtbContactMethod").set_value(Result[0].inf_typ_code);
                            }
                            else {
                                $find("<%= rwRunSchSave.ClientID %>" + "_C_rtbContactMethod").clear();
                            }

                            if (Result[0].effective_date != null) {
                                $find("<%= rwRunSchSave.ClientID %>" + "_C_rdpEffDate").set_selectedDate(new Date(Result[0].effective_date));
                            }
                            else {
                                $find("<%= rwRunSchSave.ClientID %>" + "_C_rdpEffDate").clear();
                            }

                            if (Result[0].termination_date != null) {
                                $find("<%= rwRunSchSave.ClientID %>" + "_C_rdpTermDate").set_selectedDate(new Date(Result[0].termination_date));
                            }
                            else {
                                $find("<%= rwRunSchSave.ClientID %>" + "_C_rdpTermDate").clear();
                            }

                            if (Result[0].sent_by != null) {
                                $find("<%= rwRunSchSave.ClientID %>" + "_C_rtbSentBy").set_value(Result[0].sent_by);
                            }
                            else {
                                $find("<%= rwRunSchSave.ClientID %>" + "_C_rtbSentBy").clear();
                            }

                            if (Result[0].send_on_date != null) {
                                $find("<%= rwRunSchSave.ClientID %>" + "_C_rtbSendOnDate").set_value(Result[0].send_on_date);
                            }
                            else {
                                $find("<%= rwRunSchSave.ClientID %>" + "_C_rtbSendOnDate").clear();
                            }


                            if (Result[0].name != null) {
                                $find("<%= rwRunSchSave.ClientID %>" + "_C_rtbGroup").set_value(Result[0].name);
                            }
                            else {
                                $find("<%= rwRunSchSave.ClientID %>" + "_C_rtbGroup").clear();
                            }

                            if (Result[0].description != null) {
                                $find("<%= rwRunSchSave.ClientID %>" + "_C_rtbReportingLocation").set_value(Result[0].description);
                            }
                            else {
                                $find("<%= rwRunSchSave.ClientID %>" + "_C_rtbReportingLocation").clear();
                            }

                            ScheduleMode = "UPDATE";
                            ValidatorEnable(document.getElementById("<%= rfvReportCode.ClientID %>"), false);
                            ValidatorEnable(document.getElementById("<%= rfvDestType.ClientID %>"), false);
                            ValidatorEnable(document.getElementById("<%= rfvOutputType.ClientID %>"), false);
                            ValidatorEnable(document.getElementById("<%= rfvSentBy.ClientID %>"), false);
                            ValidatorEnable(document.getElementById("<%= rfvEffDate.ClientID %>"), false);
                            if (Result[0].grp_num != null) {
                                $find("<%= rwRunSchSave.ClientID %>").set_title("Edit Schedule Group No: " + Result[0].grp_num);
                            }
                            else {
                                $find("<%= rwRunSchSave.ClientID %>").set_title("Edit Schedule Group No: ");
                            }
                            $find("<%= rwRunSchSave.ClientID %>").show();
                            var rcbGrpInput = rcbGroup.get_inputDomElement();
                            rcbGrpInput.focus();

                        }
                        else {
                            alert(Result[0].ErrMsg);
                        }
                    }

                }


                function rcbDestType_OnClientItemsRequesting(sender, args) {
                    args.get_context()["matchStr"] = sender.get_text();
                }


                function rcbOutputType_OnClientItemsRequesting(sender, args) {
                    args.get_context()["matchStr"] = sender.get_text();
                    args.get_context()["allow_pdf_flag"] = document.getElementById("<% =hfAllowPdf.ClientID%>").value;
                    args.get_context()["allow_excel_flag"] = document.getElementById("<% =hfAllowExcel.ClientID%>").value;
                }

                function rcbReportName_OnClientItemsRequesting(sender, args) {
                    args.get_context()["matchStr"] = sender.get_text();
                }

                function rcbGroup_OnClientItemsRequesting(sender, args) {
                    args.get_context()["matchStr"] = sender.get_text();
                }

                function rcbGroup_OnClientDropDownClosed(sender, args) {
                    if (sender.get_value() == "") {
                        $find("<%= rwRunSchSave.ClientID %>" + "_C_rtbRepLoc").set_value("");
                        $find("<%= rwRunSchSave.ClientID %>" + "_C_rtbContactinfo").set_value("");
                        $find("<%= rwRunSchSave.ClientID %>" + "_C_rtbReceipientName").set_value("");
                        $find("<%= rwRunSchSave.ClientID %>" + "_C_rtbContactType").set_value("");
                        $find("<%= rwRunSchSave.ClientID %>" + "_C_rtbContactMethod").set_value("");
                        $find("<%= rwRunSchSave.ClientID %>" + "_C_rtbGroup").set_value("");
                        $find("<%= rwRunSchSave.ClientID %>" + "_C_rtbReportingLocation").set_value("");
                        sender.clearSelection();
                        sender.get_items().clear();
                    }
                }

                function rcbCombo_OnClientKeyPressing(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        if ((args.get_domEvent().keyCode == "9") || (args.get_domEvent().keyCode == "13")) {
                            sender.set_value(sender.get_highlightedItem().get_value());
                        }
                    }
                }

                function rcbCombo_OnClientItemsRequested(sender, args) {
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

                function rcbGroup_OnClientSelectedIndexChanged(sender, args) {
                    if (sender.get_value() != "") {
                        $find("<%= rwRunSchSave.ClientID %>" + "_C_rtbRepLoc").set_value(sender.get_selectedItem().get_attributes().getAttribute("rep_loc_code"));
                        $find("<%= rwRunSchSave.ClientID %>" + "_C_rtbContactinfo").set_value(sender.get_selectedItem().get_attributes().getAttribute("info"));
                        $find("<%= rwRunSchSave.ClientID %>" + "_C_rtbReceipientName").set_value(sender.get_selectedItem().get_attributes().getAttribute("FullName"));
                        $find("<%= rwRunSchSave.ClientID %>" + "_C_rtbContactType").set_value(sender.get_selectedItem().get_attributes().getAttribute("con_typ_code"));
                        $find("<%= rwRunSchSave.ClientID %>" + "_C_rtbContactMethod").set_value(sender.get_selectedItem().get_attributes().getAttribute("inf_typ_code"));
                        $find("<%= rwRunSchSave.ClientID %>" + "_C_rtbGroup").set_value(sender.get_selectedItem().get_attributes().getAttribute("GrpName"));
                        $find("<%= rwRunSchSave.ClientID %>" + "_C_rtbReportingLocation").set_value(sender.get_selectedItem().get_attributes().getAttribute("RepDesc"));
                    }
                }

                function rbSchCancel_OnClientClicked(sender, args) {
                    $find("<%= rwRunSchSave.ClientID %>").close();
                }

                function rbSchSave_OnClientClicking(sender, args) {
                    ValidatorEnable(document.getElementById("<%= rfvReportCode.ClientID %>"), true);
                    ValidatorEnable(document.getElementById("<%= rfvDestType.ClientID %>"), true);
                    ValidatorEnable(document.getElementById("<%= rfvOutputType.ClientID %>"), true);
                    ValidatorEnable(document.getElementById("<%= rfvSentBy.ClientID %>"), true);
                    ValidatorEnable(document.getElementById("<%= rfvEffDate.ClientID %>"), true);

                    if (!Page_ClientValidate("VgSetupSchedule")) {
                        args.set_cancel(true);
                    }
                }


                function rbSchSave_OnClientClicked(sender, args) {
                    var Mode = "UPDATE";
                    var Sch_rpt_id = "";
                    var TermDate = "";
                    var Send_by = "";
                    var Sent_on_date = "";
                    var con_inf_id = "";

                    var rgRunSchedule = $find("<%= rgRunSchedule.ClientID %>").get_masterTableView();

                    Sch_rpt_id = rgRunSchedule.get_selectedItems()[0].getDataKeyValue("sch_rep_id");

                    var EffDate = $find("<%= rwRunSchSave.ClientID %>" + "_C_rdpEffDate").get_selectedDate().format("MM-dd-yyyy");

                    if ($find("<%= rwRunSchSave.ClientID %>" + "_C_rdpTermDate").get_selectedDate() != null) {
                        TermDate = $find("<%= rwRunSchSave.ClientID %>" + "_C_rdpTermDate").get_selectedDate().format("MM-dd-yyyy");
                    }
                    else {
                        TermDate = "";
                    }

                    if ($find("<%= rwRunSchSave.ClientID %>" + "_C_rtbSentBy").get_value() != "") {
                        Send_by = $find("<%= rwRunSchSave.ClientID %>" + "_C_rtbSentBy").get_value();
                    }
                    else {
                        Send_by = "";
                    }
                    if ($find("<%= rwRunSchSave.ClientID %>" + "_C_rtbSendOnDate").get_value() != "") {
                        Sent_on_date = $find("<%= rwRunSchSave.ClientID %>" + "_C_rtbSendOnDate").get_value();
                    }
                    else {
                        Sent_on_date = "";
                    }
                    var Report_id = $find("<%= rwRunSchSave.ClientID %>" + "_C_rcbReportName").get_value();
                    var Fmt_id = $find("<%= rwRunSchSave.ClientID %>" + "_C_rcbOutputType").get_value();
                    var con_con_id = $find("<%= rwRunSchSave.ClientID %>" + "_C_rcbGroup").get_value();
                    var Des_id = $find("<%= rwRunSchSave.ClientID %>" + "_C_rcbDestType").get_value();
                    document.getElementById("<%= hfSchSelID.ClientID %>").value = "";
                    PageMethods.ManageSetupSch(Mode, Sch_rpt_id, EffDate, TermDate, Send_by, Sent_on_date, Report_id, Fmt_id, con_con_id, Des_id, con_inf_id, ManageSetupSchSuccess, ManageSetupSchFailure);
                    return false;
                }

                function ManageSetupSchSuccess(Result) {
                    if (Result.split("|")[0] == "SUCCESS") {
                        $find("<%= rwRunSchSave.ClientID %>").close();
                        document.getElementById("<%= hfSchSelID.ClientID %>").value = Result.split("|")[1];
                        BindRunSchedule();
                    }
                    else {
                        alert(Result.split("|")[1]);
                    }
                }

                function ManageSetupSchFailure(Result) {
                    alert(Result.get_message());
                }


                function imgRefresh_OnClientClick(sender) {
                    BindRunSchedule();
                    return false;
                }

                var StatusPannel = "";

                function rgRunSchedule_OnRowDataBound(sender, args) {
                    if (args.get_dataItem()["sch_rep_id"] == document.getElementById("<%= hfSchSelID.ClientID %>").value) {
                        var masterTableView = sender.get_masterTableView();
                        masterTableView.selectItem(args.get_item().get_element());
                        document.getElementById("<%= hfSchSelID.ClientID %>").value = "";
                    }
                }


                function lnkRunSchClearFilter_OnClientClick(sender, args) {
                    ClearRunScheduleFilter();
                    return false;
                }


                function lnkRunSchFilter_OnClientClick(sender) {
                    if (sender.innerHTML == "Show Filter") {
                        $find('<%=rgRunSchedule.ClientID %>').get_masterTableView().showFilterItem();
                        sender.innerHTML = "Hide Filter";
                        $telerik.findElement($find("<%= rgRunSchedule.ClientID %>").get_element(), "lnkRunSchClearFilter").style.display = "";
                    }
                    else {
                        $find('<%=rgRunSchedule.ClientID %>').get_masterTableView().hideFilterItem();
                        sender.innerHTML = "Show Filter";
                        $telerik.findElement($find("<%= rgRunSchedule.ClientID %>").get_element(), "lnkRunSchClearFilter").style.display = "none";
                        ClearRunScheduleFilter();
                    }
                    return false;
                }

                function ClearRunScheduleFilter() {
                    var grid = $find("<%= rgRunSchedule.ClientID %>");
                    var filterRow = $telerik.$(grid.get_element()).find(".rgFilterRow");
                    grid.get_masterTableView().get_filterExpressions().clear();
                    $telerik.findElement(filterRow[0], "grp_num").value = "";
                    $telerik.findElement(filterRow[0], "effective_date").value = "";
                    $telerik.findElement(filterRow[0], "termination_date").value = "";
                    $telerik.findElement(filterRow[0], "rep_loc_code").value = "";
                    $telerik.findElement(filterRow[0], "report_code").value = "";
                    $telerik.findElement(filterRow[0], "info").value = "";
                    $telerik.findElement(filterRow[0], "pty_name").value = "";
                    $telerik.findElement(filterRow[0], "rep_des_code").value = "";
                    $telerik.findElement(filterRow[0], "fmt_code").value = "";
                    $telerik.findElement(filterRow[0], "con_typ_code").value = "";
                    $telerik.findElement(filterRow[0], "inf_typ_code").value = "";
                    $telerik.findElement(filterRow[0], "sent_by").value = "";
                    $telerik.findElement(filterRow[0], "send_on_date").value = "";
                    $telerik.findElement(filterRow[0], "GrpName").value = "";
                    $telerik.findElement(filterRow[0], "description").value = "";
                    BindRunSchedule();
                    return false;
                }


                function rbRunSchedule_OnClientClicking(sender, args) {
                    var itemIndex;
                    var SchRptId = "";
                    var SelectedSchRptId = "";
                    if (confirm("This will run for all selected Scheduled jobs. Do you want to continue?")) {
                        if ($find("<%= rgRunSchedule.ClientID %>").get_masterTableView().get_selectedItems().length > 0) {
                            if (CurrentPanel == "") {
                                CurrentPanel = "<%= tblRunSchedule.ClientID %>";
                                $find("<%= ralpRunSchedule.ClientID %>").show(CurrentPanel);
                            }
                            var SelectedItemLength = $find("<%= rgRunSchedule.ClientID %>").get_masterTableView().get_selectedItems().length;
                            for (itemIndex = 0; itemIndex < SelectedItemLength; itemIndex++) {
                                SelectedSchRptId = $find("<%= rgRunSchedule.ClientID %>").get_masterTableView().get_selectedItems()[itemIndex].getDataKeyValue("sch_rep_id");
                                if (SchRptId != "") {
                                    SchRptId += ",";
                                }
                                SchRptId += SelectedSchRptId;
                            }
                            PageMethods.RunSchedule(SchRptId, RunScheduleSuccess, RunScheduleFailure);
                        }
                    }
                }

                function RunScheduleSuccess(result) {
                    $find("<%= ralpRunSchedule.ClientID %>").hide(CurrentPanel);
                    CurrentPanel = "";
                    alert(result.split("|")[1]);
                }

                function RunScheduleFailure(result) {
                    $find("<%= ralpRunSchedule.ClientID %>").hide(CurrentPanel);
                    CurrentPanel = "";
                    alert(result.get_message());
                }

                function rcbReportName_OnClientSelectedIndexChanged(sender, args) {
                    if (sender.get_value() != "") {
                        $find("<%= rwRunSchSave.ClientID %>" + "_C_rcbOutputType").clearSelection();
                        $find("<%= rwRunSchSave.ClientID %>" + "_C_rcbOutputType").clearItems();
                    }
                }

                function rcbReportName_OnClientDropDownClosed(sender, args) {
                    if (sender.get_value() == "") {
                        $find("<%= rwRunSchSave.ClientID %>" + "_C_rcbOutputType").clearSelection();
                        $find("<%= rwRunSchSave.ClientID %>" + "_C_rcbOutputType").clearItems();
                        document.getElementById("<%= hfAllowPdf.ClientID %>").value = "";
                        document.getElementById("<%= hfAllowExcel.ClientID %>").value = "";
                        sender.set_text("");
                    }
                    else {
                        document.getElementById("<%= hfAllowPdf.ClientID %>").value = sender.get_selectedItem().get_attributes().getAttribute("allow_pdf_flag");
                        document.getElementById("<%= hfAllowExcel.ClientID %>").value = sender.get_selectedItem().get_attributes().getAttribute("allow_excel_flag");
                    }
                }

            </script>
        </telerik:RadScriptBlock>
        <div>
            <table id="tblRunSchedule" runat="server" width="100%" style="table-layout: fixed">
                <tr>
                    <td>
                        <telerik:RadGrid ID="rgRunSchedule" runat="server" Width="100%" AllowSorting="true"
                            PagerStyle-AlwaysVisible="true" AllowPaging="true" PageSize="20" AllowFilteringByColumn="true"
                            AllowMultiRowSelection="true">
                            <ClientSettings>
                                <Scrolling AllowScroll="true" UseStaticHeaders="true" FrozenColumnsCount="3" />
                                <Selecting AllowRowSelect="true" />
                                <ClientEvents OnCommand="rgRunSchedule_OnCommand" OnRowDataBound="rgRunSchedule_OnRowDataBound" />
                            </ClientSettings>
                            <MasterTableView AutoGenerateColumns="False" CommandItemDisplay="Top" EditMode="InPlace"
                                ClientDataKeyNames="sch_rep_id" AllowMultiColumnSorting="true">
                                <CommandItemSettings AddNewRecordText="" RefreshText="" />
                                <CommandItemTemplate>
                                    <table id="tblRunSchedule" runat="server" width="100%" style="white-space: nowrap">
                                        <tr>
                                            <td style="white-space: nowrap;">
                                                <asp:LinkButton ID="InitInsertButton" OnClientClick="return false;" ToolTip="Run Schedule"
                                                    runat="server" Text="Run Schedule" SkinID="NoBold"></asp:LinkButton>
                                            </td>
                                            <td align="right" width="70px" style="white-space: nowrap;">
                                                <asp:LinkButton ID="lnkRunSchClearFilter" runat="server" Text="Clear Filter" OnClientClick="return lnkRunSchClearFilter_OnClientClick(this)">
                                                </asp:LinkButton>
                                            </td>
                                            <td align="right" style="width: 63px; white-space: nowrap;">
                                                <asp:LinkButton ID="lnkRunSchFilter" runat="server" Text="Show Filter" Visible="true"
                                                    OnClientClick="return lnkRunSchFilter_OnClientClick(this)">
                                                </asp:LinkButton>
                                            </td>
                                            <td align="right" width="20px" style="white-space: nowrap;">
                                                <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                    OnClientClick="return imgRefresh_OnClientClick(this);" Width="18px" Height="18px"
                                                    ToolTip="Refresh" />
                                            </td>
                                        </tr>
                                    </table>
                                </CommandItemTemplate>
                                <Columns>
                                    <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="SetupSchEditColumn">
                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                                    </telerik:GridEditCommandColumn>
                                    <telerik:GridClientSelectColumn UniqueName="Select">
                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                                    </telerik:GridClientSelectColumn>
                                    <telerik:GridBoundColumn DataField="grp_num" DataType="System.String" FilterControlAltText="Filter grp_num column"
                                        HeaderText="Group No." SortExpression="grp_num" UniqueName="grp_num" FilterControlWidth="75%"
                                        CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="120px" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="120px" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn DataField="rep_loc_code" DataType="System.Int32" FilterControlAltText="Filter rep_loc_code column"
                                        HeaderText="Location" SortExpression="rep_loc_code" UniqueName="rep_loc_code"
                                        FilterControlWidth="80%" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="130px" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="130px" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn DataField="report_code" DataType="System.String" FilterControlAltText="Filter report_code column"
                                        FilterControlWidth="75%" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true"
                                        HeaderText="Report" SortExpression="report_code" UniqueName="report_code">
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="120px" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="120px" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn DataField="info" DataType="System.String" FilterControlAltText="Filter info column"
                                        HeaderText="Contact Info" SortExpression="info" UniqueName="info" FilterControlWidth="80%"
                                        CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="200px" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="200px" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn DataField="pty_name" DataType="System.String" FilterControlAltText="Filter pty_name column"
                                        HeaderText="Recipient" SortExpression="pty_name" UniqueName="pty_name" FilterControlWidth="80%"
                                        CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="200px" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="200px" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn DataField="rep_des_code" DataType="System.String" FilterControlAltText="Filter rep_des_code column"
                                        HeaderText="Dest Type" SortExpression="rep_des_code" UniqueName="rep_des_code"
                                        FilterControlWidth="75%" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="110px" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="110px" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn DataField="fmt_code" DataType="System.String" FilterControlAltText="Filter fmt_code column"
                                        HeaderText="Output Type" SortExpression="fmt_code" UniqueName="fmt_code" FilterControlWidth="75%"
                                        CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="110px" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="110px" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn DataField="con_typ_code" DataType="System.String" FilterControlAltText="Filter con_typ_code column"
                                        HeaderText="Contact Type" SortExpression="con_typ_code" UniqueName="con_typ_code"
                                        FilterControlWidth="75%" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="130px" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="130px" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn DataField="inf_typ_code" DataType="System.String" FilterControlAltText="Filter inf_typ_code column"
                                        HeaderText="Contact Method" SortExpression="inf_typ_code" UniqueName="inf_typ_code"
                                        FilterControlWidth="80%" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="130px" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="130px" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn DataField="effective_date" DataType="System.DateTime" FilterControlAltText="Filter effective_date column"
                                        DataFormatString="{0:MM-dd-yyyy}" HeaderText="Effective Date" SortExpression="effective_date"
                                        UniqueName="effective_date" FilterControlWidth="80%" CurrentFilterFunction="StartsWith"
                                        AutoPostBackOnFilter="true">
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="120px" />
                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="120px" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn DataField="termination_date" DataType="System.DateTime"
                                        FilterControlAltText="Filter termination_date column" HeaderText="Termination Date"
                                        SortExpression="termination_date" UniqueName="termination_date" FilterControlWidth="80%"
                                        CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" DataFormatString="{0:MM-dd-yyyy}">
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="120px" />
                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="120px" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn DataField="sent_by" FilterControlAltText="Filter sent_by column"
                                        HeaderText="Sent by" SortExpression="sent_by" UniqueName="sent_by" FilterControlWidth="75%"
                                        CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="170px" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="170px" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn DataField="send_on_date" FilterControlAltText="Filter send_on_date column"
                                        HeaderText="Send On Date" SortExpression="send_on_date" UniqueName="send_on_date"
                                        FilterControlWidth="75%" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                        <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="100px" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn DataField="name" FilterControlAltText="Filter name column"
                                        HeaderText="Group Name" DataType="System.String" SortExpression="name" UniqueName="GrpName"
                                        FilterControlWidth="80%" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="200px" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="200px" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn DataField="description" FilterControlAltText="Filter description column"
                                        HeaderText="Reporting Location" SortExpression="description" UniqueName="description"
                                        DataType="System.String" FilterControlWidth="80%" CurrentFilterFunction="StartsWith"
                                        AutoPostBackOnFilter="true">
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="170px" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="170px" />
                                    </telerik:GridBoundColumn>
                                </Columns>
                            </MasterTableView>
                        </telerik:RadGrid>
                        <asp:HiddenField ID="hfSchSelID" runat="server" />
                    </td>
                </tr>
                <tr>
                    <td align="right">
                        <telerik:RadButton ID="rbRunSchedule" runat="server" AutoPostBack="false" Text="Run Schedule"
                            OnClientClicking="rbRunSchedule_OnClientClicking">
                        </telerik:RadButton>
                    </td>
                </tr>
                <tr>
                    <td>
                        <telerik:RadWindow ID="rwRunSchSave" runat="server" Behaviors="Close,Resize,Move"
                            Localization-Close="Esc" Modal="true" Width="850px" Height="330px" VisibleStatusbar="false"
                            Title="Add Schedule">
                            <ContentTemplate>
                                <table id="tblEditSchedule" runat="server" width="100%" style="table-layout: fixed">
                                    <tr>
                                        <td>
                                            <table>
                                                <tr>
                                                    <td valign="top" style="width: 100px;">
                                                        <asp:Label ID="lblGroup" runat="server" Text="Group No:"></asp:Label>
                                                    </td>
                                                    <td valign="top" style="width: 160px;">
                                                        <telerik:RadComboBox ID="rcbGroup" runat="server" EmptyMessage="Select" Width="120px"
                                                            TabIndex="1" DropDownWidth="930px" AutoPostBack="false" EnableLoadOnDemand="true"
                                                            OnClientItemsRequested="rcbCombo_OnClientItemsRequested" Filter="StartsWith"
                                                            OnClientDropDownClosed="rcbGroup_OnClientDropDownClosed" HighlightTemplatedItems="true"
                                                            OnClientItemsRequesting="rcbGroup_OnClientItemsRequesting" MarkFirstMatch="true"
                                                            OnClientSelectedIndexChanged="rcbGroup_OnClientSelectedIndexChanged" OnClientKeyPressing="rcbCombo_OnClientKeyPressing">
                                                            <WebServiceSettings Path="../wsReportClaims.asmx" Method="GetGroupName">
                                                            </WebServiceSettings>
                                                            <HeaderTemplate>
                                                                <table>
                                                                    <tr>
                                                                        <td style="width: 100px; min-width: 100px; max-width: 100px;">
                                                                            <asp:Label ID="lblGroup" runat="server" Text="Group Num"></asp:Label>
                                                                        </td>
                                                                        <td style="width: 100px; min-width: 100px; max-width: 100px;">
                                                                            <asp:Label ID="lblHdrLoc" runat="server" Text="Location"></asp:Label>
                                                                        </td>
                                                                        <td style="width: 120px; min-width: 120px; max-width: 120px;">
                                                                            <asp:Label ID="lblSSN" runat="server" Text="SSN"></asp:Label>
                                                                        </td>
                                                                        <td style="width: 170px; min-width: 170px; max-width: 170px;">
                                                                            <asp:Label ID="lblPtyName" runat="server" Text="Name"></asp:Label>
                                                                        </td>
                                                                        <td style="width: 110px; min-width: 110px; max-width: 110px;">
                                                                            <asp:Label ID="lblContactType" runat="server" Text="Contact Type"></asp:Label>
                                                                        </td>
                                                                        <td style="width: 120px; min-width: 120px; max-width: 120px;">
                                                                            <asp:Label ID="lblMethod" runat="server" Text="Method"></asp:Label>
                                                                        </td>
                                                                        <td>
                                                                            <asp:Label ID="lblType" runat="server" Text="Type"></asp:Label>
                                                                        </td>
                                                                    </tr>
                                                                </table>
                                                            </HeaderTemplate>
                                                            <ClientItemTemplate>
                                                            <table>
                                                                <tr>
                                                                    <td valign="top" align="left" style="width: 100px; min-width: 100px; max-width: 100px;">
                                                                       #= Text #
                                                                    </td>
                                                                    <td valign="top" align="left" style="width: 100px; min-width: 100px; max-width: 100px;">
                                                                       #=  Attributes.rep_loc_code #
                                                                    </td>
                                                                    <td valign="top" align="left" style="width: 120px; min-width: 120px; max-width: 120px;">
                                                                       #= Attributes.fid_ssn #
                                                                    </td>
                                                                    <td valign="top" align="left" style="width: 170px; min-width: 170px; max-width: 170px;">
                                                                       #= Attributes.FullName #
                                                                    </td>
                                                                     <td valign="top" align="left" style="width: 110px; min-width: 110px; max-width: 110px;">
                                                                       #= Attributes.con_typ_code #
                                                                    </td>
                                                                     <td valign="top" align="left" style="width: 120px; min-width: 120px; max-width: 120px;">
                                                                       #= Attributes.inf_typ_code #
                                                                    </td>
                                                                    <td valign="top" align="left">
                                                                       #= Attributes.info #
                                                                    </td>
                                                                </tr>
                                                           </table>
                                                            </ClientItemTemplate>
                                                        </telerik:RadComboBox>
                                                    </td>
                                                    <td valign="top" style="width: 120px">
                                                        <asp:Label ID="lblloc" runat="server" Text="Location:"></asp:Label>
                                                    </td>
                                                    <td colspan="4" valign="top" style="width: 150px;">
                                                        <telerik:RadTextBox ID="rtbRepLoc" runat="server" Width="130px" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                            ReadOnly="true" onkeydown="PreventBackSpaceTemp(this, event);">
                                                        </telerik:RadTextBox>
                                                    </td>
                                                    <td valign="top" style="width: 100px; white-space: nowrap;">
                                                        <asp:Label ID="lblRepname" runat="server" Text="Report: "></asp:Label>
                                                    </td>
                                                    <td valign="top" style="width: 160px;">
                                                        <telerik:RadComboBox ID="rcbReportName" runat="server" TabIndex="2" MarkFirstMatch="true"
                                                            OnClientItemsRequested="rcbCombo_OnClientItemsRequested" Filter="StartsWith"
                                                            HighlightTemplatedItems="true" Width="120px" AutoPostBack="false" OnClientItemsRequesting="rcbReportName_OnClientItemsRequesting"
                                                            OnClientKeyPressing="rcbCombo_OnClientKeyPressing" DropDownWidth="780px" EnableLoadOnDemand="true"
                                                            OnClientSelectedIndexChanged="rcbReportName_OnClientSelectedIndexChanged"
                                                            OnClientDropDownClosed="rcbReportName_OnClientDropDownClosed">
                                                            <WebServiceSettings Path="../wsReportClaims.asmx" Method="GetReportName">
                                                            </WebServiceSettings>
                                                            <HeaderTemplate>
                                                                <table width="920px">
                                                                    <tr>
                                                                        <td style="width: 150px; min-width: 150px; max-width: 150px;">
                                                                            <asp:Label ID="lblHdrDesc" runat="server" Text="Report Code"></asp:Label>
                                                                        </td>
                                                                        <td style="width: 210px; min-width: 210px; max-width: 210px;">
                                                                            <asp:Label ID="lblRepName" runat="server" Text="Report Name"></asp:Label>
                                                                        </td>
                                                                        <td style="width: 200px; min-width: 200px; max-width: 200px;">
                                                                            <asp:Label ID="lblFailMail" runat="server" Text="Failure Email To"></asp:Label>
                                                                        </td>
                                                                        <td style="width: 360px; min-width: 360px; max-width: 360px;">
                                                                            <asp:Label ID="lblFailMsg" runat="server" Text="Failure Message"></asp:Label>
                                                                        </td>
                                                                    </tr>
                                                                </table>
                                                            </HeaderTemplate>
                                                            <ClientItemTemplate>
                                                            <table width="920px">
                                                                <tr>
                                                                    <td valign="top" align="left" style="width: 150px; min-width: 150px; max-width: 150px;">
                                                                       #= Text #
                                                                    </td>
                                                                    <td valign="top" align="left" style="width: 210px; min-width: 210px; max-width: 210px;">
                                                                       #=  Attributes.report_name #
                                                                    </td>
                                                                    <td valign="top" align="left" style="width: 200px; min-width: 200px; max-width: 200px;">
                                                                       #= Attributes.failure_email_to #
                                                                    </td>
                                                                    <td valign="top" align="left" style="width: 360px; min-width: 360px; max-width: 360px;">
                                                                       #= Attributes.failure_message #
                                                                    </td>
                                                                </tr>
                                                           </table>
                                                            </ClientItemTemplate>
                                                        </telerik:RadComboBox>
                                                        <asp:Label ID="lblReqRepcode" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                        <br />
                                                        <asp:RequiredFieldValidator ID="rfvReportCode" runat="server" ControlToValidate="rcbReportName"
                                                            InitialValue="" Display="Dynamic" ErrorMessage="Please select Report Name" ForeColor="Red"
                                                            ValidationGroup="VgSetupSchedule"></asp:RequiredFieldValidator>
                                                    </td>
                                                </tr>
                                            </table>
                                            <table>
                                                <tr>
                                                    <td valign="top" style="width: 100px; white-space: nowrap;">
                                                        <asp:Label ID="lblDestType" runat="server" Text="Dest Type: "></asp:Label>
                                                    </td>
                                                    <td valign="top" style="width: 160px;">
                                                        <telerik:RadComboBox ID="rcbDestType" runat="server" TabIndex="4" MarkFirstMatch="true"
                                                            OnClientItemsRequested="rcbCombo_OnClientItemsRequested" HighlightTemplatedItems="true"
                                                            OnClientKeyPressing="rcbCombo_OnClientKeyPressing" Filter="StartsWith" Width="120px"
                                                            AutoPostBack="false" OnClientItemsRequesting="rcbDestType_OnClientItemsRequesting"
                                                            DropDownWidth="180px" EnableLoadOnDemand="true">
                                                            <WebServiceSettings Path="../wsReportClaims.asmx" Method="GetReportDestType">
                                                            </WebServiceSettings>
                                                            <HeaderTemplate>
                                                                <table width="150px">
                                                                    <tr>
                                                                        <td style="width: 130px; min-width: 130px; max-width: 130px;">
                                                                            <asp:Label ID="lblHdrDesc" runat="server" Text="Description"></asp:Label>
                                                                        </td>
                                                                    </tr>
                                                                </table>
                                                            </HeaderTemplate>
                                                            <ClientItemTemplate>
                                                            <table width="150px">
                                                                <tr>
                                                                    <td align="left" style="width: 130px; min-width: 130px; max-width: 130px;">
                                                                       #= Text #
                                                                    </td>
                                                                </tr>
                                                           </table>
                                                            </ClientItemTemplate>
                                                        </telerik:RadComboBox>
                                                        <asp:Label ID="lblReqDest" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                        <br />
                                                        <asp:RequiredFieldValidator ID="rfvDestType" runat="server" ControlToValidate="rcbDestType"
                                                            Display="Dynamic" ErrorMessage="Please select Dest Type" ForeColor="Red" ValidationGroup="VgSetupSchedule"></asp:RequiredFieldValidator>
                                                    </td>
                                                    <td valign="top" style="width: 120px;">
                                                        <asp:Label ID="lblOutType" runat="server" Text="Output Type: "></asp:Label>
                                                    </td>
                                                    <td valign="top" style="width: 150px;">
                                                        <telerik:RadComboBox ID="rcbOutputType" runat="server" Width="120px" TabIndex="5"
                                                            OnClientItemsRequested="rcbCombo_OnClientItemsRequested" Filter="StartsWith"
                                                            EnableLoadOnDemand="true" HighlightTemplatedItems="true" DropDownWidth="220px"
                                                            OnClientKeyPressing="rcbCombo_OnClientKeyPressing" AutoPostBack="false" MarkFirstMatch="true"
                                                            OnClientItemsRequesting="rcbOutputType_OnClientItemsRequesting">
                                                            <WebServiceSettings Path="../wsReportClaims.asmx" Method="GetReportFormat">
                                                            </WebServiceSettings>
                                                            <HeaderTemplate>
                                                                <table width="140px">
                                                                    <tr>
                                                                        <td style="width: 70px; min-width: 70px; max-width: 70px;">
                                                                            <asp:Label ID="lblHdrDesc" runat="server" Text="Fmt Code"></asp:Label>
                                                                        </td>
                                                                        <td style="width: 130px; min-width: 130px; max-width: 130px;">
                                                                            <asp:Label ID="lblDesc" runat="server" Text="Description"></asp:Label>
                                                                        </td>
                                                                    </tr>
                                                                </table>
                                                            </HeaderTemplate>
                                                            <ClientItemTemplate>
                                                            <table width="140px">
                                                                <tr>
                                                                    <td align="left" style="width: 70px; min-width: 70px; max-width: 70px;">
                                                                       #= Text #
                                                                    </td>
                                                                      <td align="left" style="width: 130px; min-width: 130px; max-width: 130px;">
                                                                        #= Attributes.description #
                                                                    </td>
                                                                </tr>
                                                           </table>
                                                            </ClientItemTemplate>
                                                        </telerik:RadComboBox>
                                                        <asp:Label ID="lblReqOutput" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                        <br />
                                                        <asp:RequiredFieldValidator ID="rfvOutputType" runat="server" ControlToValidate="rcbOutputType"
                                                            Display="Dynamic" ErrorMessage="Please select Output Type" ForeColor="Red" ValidationGroup="VgSetupSchedule"></asp:RequiredFieldValidator>
                                                    </td>
                                                    <td valign="top" style="width: 100px;">
                                                        <asp:Label ID="lblSentBy" runat="server" Text="Sent by: "></asp:Label>
                                                    </td>
                                                    <td valign="top" style="width: 160px;">
                                                        <telerik:RadTextBox ID="rtbSentBy" runat="server" MaxLength="60" Width="130px" TabIndex="6"
                                                            ClientEvents-OnKeyPress="RestrictEnterKey" Style="text-transform: uppercase">
                                                        </telerik:RadTextBox>
                                                        <asp:Label ID="lblReqSentBy" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                        <br />
                                                        <asp:RequiredFieldValidator ID="rfvSentBy" runat="server" ControlToValidate="rtbSentBy"
                                                            Display="Dynamic" ErrorMessage="Please enter Sent By" ForeColor="Red" ValidationGroup="VgSetupSchedule"></asp:RequiredFieldValidator>
                                                    </td>
                                                </tr>
                                            </table>
                                            <table>
                                                <tr>
                                                    <td valign="top" style="width: 100px;">
                                                        <asp:Label ID="lblConType" runat="server" Text="Contact Type: "></asp:Label>
                                                    </td>
                                                    <td valign="top" style="width: 160px;">
                                                        <telerik:RadTextBox ID="rtbContactType" runat="server" MaxLength="12" Width="120px"
                                                            ClientEvents-OnKeyPress="RestrictEnterKey" ReadOnly="true" onkeydown="PreventBackSpaceTemp(this, event);">
                                                        </telerik:RadTextBox>
                                                    </td>
                                                    <td valign="top" style="width: 120px;">
                                                        <asp:Label ID="lblContactMethod" runat="server" Text="Contact Method: "></asp:Label>
                                                    </td>
                                                    <td valign="top" style="width: 150px;">
                                                        <telerik:RadTextBox ID="rtbContactMethod" runat="server" MaxLength="12" Width="130px"
                                                            ClientEvents-OnKeyPress="RestrictEnterKey" ReadOnly="true" onkeydown="PreventBackSpaceTemp(this, event);">
                                                        </telerik:RadTextBox>
                                                    </td>
                                                    <td valign="top" style="width: 100px;">
                                                        <asp:Label ID="lblSendOnDate" runat="server" Text="Send On Date: "></asp:Label>
                                                    </td>
                                                    <td valign="top" style="width: 160px;">
                                                        <telerik:RadTextBox ID="rtbSendOnDate" runat="server" MaxLength="4" Width="130px"
                                                            TabIndex="7" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                        </telerik:RadTextBox>
                                                    </td>
                                                </tr>
                                            </table>
                                            <table>
                                                <tr>
                                                    <td valign="top" style="width: 100px;">
                                                        <asp:Label ID="lblEffDate" runat="server" Text="Effective Date: "></asp:Label>
                                                    </td>
                                                    <td valign="top" style="width: 160px;">
                                                        <telerik:RadDatePicker ID="rdpEffDate" runat="server" Width="120px" MinDate="01-01-1900"
                                                            MaxDate="01-01-3000">
                                                            <DateInput ID="diEffDate" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                                                                TabIndex="8" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                            </DateInput>
                                                        </telerik:RadDatePicker>
                                                        <asp:Label ID="lblReqEffDate" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                        <br />
                                                        <asp:RequiredFieldValidator ID="rfvEffDate" runat="server" ControlToValidate="rdpEffDate"
                                                            Display="Dynamic" ErrorMessage="Please enter Effective Date" ForeColor="Red"
                                                            ValidationGroup="VgSetupSchedule"></asp:RequiredFieldValidator>
                                                    </td>
                                                    <td valign="top" style="width: 120px;">
                                                        <asp:Label ID="lblTermDate" runat="server" Text="Termination Date: "></asp:Label>
                                                    </td>
                                                    <td valign="top" style="width: 150px;">
                                                        <telerik:RadDatePicker ID="rdpTermDate" runat="server" Width="120px" MinDate="01-01-1900"
                                                            MaxDate="01-01-3000">
                                                            <DateInput ID="diTermDate" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                                                                TabIndex="9" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                            </DateInput>
                                                        </telerik:RadDatePicker>
                                                    </td>
                                                </tr>
                                            </table>
                                            <table>
                                                <tr>
                                                    <td valign="top" style="width: 100px;">
                                                        <asp:Label ID="lblContactInfo" runat="server" Text="Contact Info: "></asp:Label>
                                                    </td>
                                                    <td valign="top" style="width: 280px;">
                                                        <telerik:RadTextBox ID="rtbContactinfo" runat="server" MaxLength="40" Style="text-transform: uppercase"
                                                            Width="250px" ClientEvents-OnKeyPress="RestrictEnterKey" ReadOnly="true" onkeydown="PreventBackSpaceTemp(this, event);">
                                                        </telerik:RadTextBox>
                                                    </td>
                                                    <td colspan="2" valign="top" style="width: 150px;">
                                                        <asp:Label ID="lblRecpName" runat="server" Text="Recipient:"></asp:Label>
                                                    </td>
                                                    <td valign="top" style="width: 260px;">
                                                        <telerik:RadTextBox ID="rtbReceipientName" runat="server" MaxLength="12" Width="250px"
                                                            ClientEvents-OnKeyPress="RestrictEnterKey" ReadOnly="true" onkeydown="PreventBackSpaceTemp(this, event);">
                                                        </telerik:RadTextBox>
                                                    </td>
                                                </tr>
                                            </table>
                                            <table>
                                                <tr>
                                                    <td valign="top" style="width: 100px;">
                                                        <asp:Label ID="lblGroupName" runat="server" Text="Group Name: "></asp:Label>
                                                    </td>
                                                    <td valign="top" style="width: 280px;">
                                                        <telerik:RadTextBox ID="rtbGroup" runat="server" MaxLength="12" Width="250px" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                            ReadOnly="true" onkeydown="PreventBackSpaceTemp(this, event);">
                                                        </telerik:RadTextBox>
                                                    </td>
                                                    <td valign="top" style="width: 150px;">
                                                        <asp:Label ID="lblLocDesc" runat="server" Text="Reporting Location: "></asp:Label>
                                                    </td>
                                                    <td valign="top" style="width: 260px;">
                                                        <telerik:RadTextBox ID="rtbReportingLocation" runat="server" MaxLength="12" Width="250px"
                                                            ClientEvents-OnKeyPress="RestrictEnterKey" ReadOnly="true" onkeydown="PreventBackSpaceTemp(this, event);">
                                                        </telerik:RadTextBox>
                                                    </td>
                                                </tr>
                                            </table>
                                            <table>
                                                <tr align="center">
                                                    <td width="280px"></td>
                                                    <td colspan="7" align="center" valign="top">
                                                        <telerik:RadButton ID="rbSchSave" runat="server" Text="Save" AutoPostBack="false"
                                                            TabIndex="15" Width="100px" ValidationGroup="VgSetupSchedule" OnClientClicking="rbSchSave_OnClientClicking"
                                                            OnClientClicked="rbSchSave_OnClientClicked">
                                                        </telerik:RadButton>
                                                        <telerik:RadButton ID="rbSchCancel" runat="server" Text="Cancel" AutoPostBack="false"
                                                            TabIndex="16" Width="100px" CausesValidation="false" OnClientClicked="rbSchCancel_OnClientClicked">
                                                        </telerik:RadButton>
                                                    </td>
                                                </tr>
                                            </table>
                                        </td>
                                    </tr>
                                </table>
                            </ContentTemplate>
                        </telerik:RadWindow>
                    </td>
                </tr>
            </table>
            <asp:HiddenField ID="hfAllowPdf" runat="server" Value="" />
            <asp:HiddenField ID="hfAllowExcel" runat="server" Value="" />
        </div>
    </form>
</body>
</html>
